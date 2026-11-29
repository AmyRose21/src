--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local ServerScriptService = game:GetService("ServerScriptService")

-- [ADMIN] EVENTO CREADO AL PRINCIPIO
local RankingAdminEvent = game:GetService("ServerStorage"):FindFirstChild("RankingAdminAction")
if not RankingAdminEvent then
	RankingAdminEvent = Instance.new("BindableEvent")
	RankingAdminEvent.Name = "RankingAdminAction"
	RankingAdminEvent.Parent = game:GetService("ServerStorage")
end

-- [NUEVO] Usamos OrderedDataStore para permitir el ordenamiento Global
local GlobalScoreDS = DataStoreService:GetOrderedDataStore("GlobalRanking_Score_Ordered_V1")
local GlobalCharDS = DataStoreService:GetDataStore("GlobalRanking_Chars_V1")

local remotes = ReplicatedStorage:WaitForChild("remotes")
local updateRankingRemote = remotes:FindFirstChild("UpdateGlobalRanking")
if not updateRankingRemote then
	updateRankingRemote = Instance.new("RemoteEvent")
	updateRankingRemote.Name = "UpdateGlobalRanking"
	updateRankingRemote.Parent = remotes
end

local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local globalFolder = ServerScriptService:WaitForChild("global")
local signals = globalFolder:WaitForChild("signals")
local roundEnded = signals:WaitForChild("roundEnded")

local sessionData = {}
local offlineCache = {} -- Guarda nombres y personajes de desconectados para no saturar Roblox
local cachedLeaderboard = {}

local function initPlayer(player: Player)
	local pName = player.Name
	if sessionData[pName] then return end
	
	sessionData[pName] = { baseScore = 0, bestChar = "sonic", charCounts = {} }
	
	-- Cargar Score del OrderedDataStore
	local success, savedScore = pcall(function() return GlobalScoreDS:GetAsync(tostring(player.UserId)) end)
	if success and savedScore then 
		sessionData[pName].baseScore = savedScore 
	else
		-- [MIGRACIÓN] Si es su primera vez en el nuevo sistema, pasamos sus puntos del sistema viejo
		local s2, oldScore = pcall(function() return DataStoreService:GetDataStore("GlobalRanking_Score_V1"):GetAsync(tostring(player.UserId)) end)
		if s2 and oldScore then
			sessionData[pName].baseScore = oldScore
			pcall(function() GlobalScoreDS:SetAsync(tostring(player.UserId), oldScore) end)
		end
	end
	
	local successChar, savedChars = pcall(function() return GlobalCharDS:GetAsync(tostring(player.UserId)) end)
	if successChar and type(savedChars) == "table" then
		sessionData[pName].charCounts = savedChars
		local max = -1
		for c, count in pairs(savedChars) do
			if type(count) == "number" and count > max then 
				max = count
				sessionData[pName].bestChar = c 
			end
		end
	end
	
	-- Enviar el ranking global al jugador que acaba de entrar
	if #cachedLeaderboard > 0 then
		updateRankingRemote:FireClient(player, cachedLeaderboard)
	end
end

Players.PlayerAdded:Connect(initPlayer)
for _, p in ipairs(Players:GetPlayers()) do initPlayer(p) end

Players.PlayerRemoving:Connect(function(player: Player)
	local pName = player.Name
	local data = sessionData[pName]
	if data then
		pcall(function() GlobalScoreDS:SetAsync(tostring(player.UserId), data.baseScore) end)
		pcall(function() GlobalCharDS:SetAsync(tostring(player.UserId), data.charCounts) end)
		sessionData[pName] = nil
	end
end)

-- [NUEVO] LA FUNCIÓN QUE OBTIENE EL TOP 10 MUNDIAL
local function refreshGlobalLeaderboard()
	local success, pages = pcall(function()
		return GlobalScoreDS:GetSortedAsync(false, 10) -- False = Mayor a Menor, 10 = Top 10
	end)
	
	if not success or not pages then return end
	
	local dataPage = pages:GetCurrentPage()
	local newLeaderboard = {}
	
	for _, data in ipairs(dataPage) do
		local userId = tonumber(data.key)
		local score = data.value
		
		local pName = "Unknown"
		local bChar = "sonic"
		
		-- ¿El jugador está en este servidor ahora mismo?
		local isOnline = false
		for sName, sData in pairs(sessionData) do
			local p = Players:FindFirstChild(sName)
			if p and p.UserId == userId then
				pName = sName
				bChar = sData.bestChar
				isOnline = true
				offlineCache[userId] = {name = pName, bestChar = bChar}
				break
			end
		end
		
		-- Si no está en el servidor, usamos la caché o buscamos en la base de datos
		if not isOnline then
			if offlineCache[userId] then
				pName = offlineCache[userId].name
				bChar = offlineCache[userId].bestChar
			else
				pcall(function() pName = Players:GetNameFromUserIdAsync(userId) end)
				pcall(function()
					local savedChars = GlobalCharDS:GetAsync(tostring(userId))
					if type(savedChars) == "table" then
						local max = -1
						for c, count in pairs(savedChars) do
							if type(count) == "number" and count > max then
								max = count
								bChar = c
							end
						end
					end
				end)
				offlineCache[userId] = {name = pName, bestChar = bChar}
			end
		end
		
		table.insert(newLeaderboard, {
			name = pName,
			score = score,
			bestChar = bChar
		})
	end
	
	-- [FIX RENDIMIENTO] Solo retransmitir si el top cambio de verdad: antes se
	-- mandaba la misma tabla a todos los clientes en cada refresco.
	local leaderboardChanged = (#newLeaderboard ~= #cachedLeaderboard)
	if not leaderboardChanged then
		for i, entry in ipairs(newLeaderboard) do
			local oldEntry = cachedLeaderboard[i]
			if not oldEntry or oldEntry.name ~= entry.name or oldEntry.score ~= entry.score or oldEntry.bestChar ~= entry.bestChar then
				leaderboardChanged = true
				break
			end
		end
	end
	
	cachedLeaderboard = newLeaderboard
	if leaderboardChanged then
		updateRankingRemote:FireAllClients(cachedLeaderboard)
	end
end

-- RECEPTOR DE COMANDOS DEL CHAT (ADMIN)
RankingAdminEvent.Event:Connect(function(action, targetName, amount)
	local targetId
	local p = Players:FindFirstChild(targetName)
	if p then targetId = p.UserId else
		pcall(function() targetId = Players:GetUserIdFromNameAsync(targetName) end)
	end
	if not targetId then return end

	if action == "setscore" then
		if sessionData[targetName] then sessionData[targetName].baseScore = amount end
		pcall(function() GlobalScoreDS:SetAsync(tostring(targetId), amount) end)
	elseif action == "addscore" then
		if sessionData[targetName] then sessionData[targetName].baseScore += amount end
		pcall(function() 
			local current = GlobalScoreDS:GetAsync(tostring(targetId)) or 0
			GlobalScoreDS:SetAsync(tostring(targetId), current + amount) 
		end)
	elseif action == "removerank" then
		if sessionData[targetName] then sessionData[targetName] = nil end
		pcall(function() 
			GlobalScoreDS:RemoveAsync(tostring(targetId))
			GlobalCharDS:RemoveAsync(tostring(targetId))
		end)
	end
	
	task.wait(1)
	refreshGlobalLeaderboard()
end)

roundEnded.Event:Connect(function()
	for _, player in ipairs(Players:GetPlayers()) do
		local pName = player.Name
		local data = sessionData[pName]
		if not data then continue end
		
		local disp = displayPlayers:FindFirstChild(pName)
		if disp then
			local stats = disp:FindFirstChild("stats")
			if stats then
				local charVal = stats:FindFirstChild("character")
				local charName = charVal and charVal.Value or "sonic"
				local isExe = (charName == "sonicexe" or charName == "tailsdoll" or charName == "kolossos")
				local roundScore = 0
				
				if isExe then
					local damage = stats:FindFirstChild("damage")
					local dmgVal = damage and damage.Value or 0
					roundScore = dmgVal * 12
				else
					local timeSurvived = stats:FindFirstChild("timeSurvived")
					local dangerTime = stats:FindFirstChild("dangerTime")
					local revives = stats:FindFirstChild("revives")
					
					local tVal = timeSurvived and timeSurvived.Value or 0
					local dVal = dangerTime and dangerTime.Value or 0
					local rVal = revives and revives.Value or 0
					
					roundScore = (tVal * 15) + (dVal * 35) + (rVal * 600)
					if disp:FindFirstChild("escaped") then roundScore += 3500 end
					
					local isDead = disp:GetAttribute("isDead") or false
					if isDead then roundScore = math.floor(roundScore * 0.5) end
				end
				
				data.baseScore += roundScore
				data.charCounts[charName] = (data.charCounts[charName] or 0) + 1
				
				local max = -1
				for c, count in pairs(data.charCounts) do
					if type(count) == "number" and count > max then 
						max = count; data.bestChar = c 
					end
				end
				
				-- [NUEVO] Guardamos inmediatamente en la base de datos MUNDIAL
				pcall(function() GlobalScoreDS:SetAsync(tostring(player.UserId), data.baseScore) end)
				pcall(function() GlobalCharDS:SetAsync(tostring(player.UserId), data.charCounts) end)
			end
		end
	end
	
	-- Actualizamos la pantalla de todos los servidores
	refreshGlobalLeaderboard()
end)

-- Bucle de refresco mundial (Se actualiza cada 60 segundos para evitar saturar la base de datos de Roblox)
-- [FIX RENDIMIENTO] Antes eran 15s reales pese al comentario, y refrescaba aun
-- con el servidor vacio (GetSortedAsync cada 15s para nadie). Ahora: 60s y solo con gente.
task.spawn(function()
	while true do
		if #Players:GetPlayers() > 0 then
			refreshGlobalLeaderboard()
		end
		task.wait(60)
	end
end)