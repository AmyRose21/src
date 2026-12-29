local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remotes = ReplicatedStorage:WaitForChild("remotes")
local standRemote = remotes:FindFirstChild("StandShareRemote") or Instance.new("RemoteEvent")
standRemote.Name = "StandShareRemote"
standRemote.Parent = remotes

local getPlayersFunc = remotes:FindFirstChild("GetStandPlayersList") or Instance.new("RemoteFunction")
getPlayersFunc.Name = "GetStandPlayersList"
getPlayersFunc.Parent = remotes

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local ServerScriptService = game:GetService("ServerScriptService")
local DataStoreService = game:GetService("DataStoreService")
local MessagingService = game:GetService("MessagingService")
local SoundService = game:GetService("SoundService")

local gameFolder = ServerScriptService:WaitForChild("game")
local stunning = require(gameFolder:WaitForChild("stunning"))
local soundEffects = require(gameFolder:WaitForChild("soundEffects"))
-- [S60] motor compartido de los stands (The World total · KC "nota falsa" · GER)
local StandPowers = require(gameFolder:WaitForChild("misc"):WaitForChild("StandPowers"))

local globalFolder = ServerScriptService:WaitForChild("global")
local signals = globalFolder:WaitForChild("signals")
local roundEnded = signals:WaitForChild("roundEnded")

local theWorldRemote = remotes:FindFirstChild("TheWorldRemote")

local StandDS = DataStoreService:GetDataStore("GlobalStandsRegistry_V2")
local GlobalEpochDS = DataStoreService:GetDataStore("StandGlobalEpoch_V2")

local StandStats = {
	["TheWorld"] = { Cooldown = 75, Duration = 8 },
	["KingCrimson"] = { Cooldown = 60, Duration = 8 },
	["GER"] = { Cooldown = 50, Duration = 15 },
	["StickyChaos"] = { Cooldown = 45, Duration = 15 } -- < AÑADIDO
}

local globalEpoch = 0
pcall(function() globalEpoch = GlobalEpochDS:GetAsync("Epoch") or 0 end)

local playerStandCache = {}
local sharedKCErasures = {}
local KC_DELAY = 1.5

local sharedExeHistory = {}
local HISTORY_TICK_RATE = 0.1
local SHARED_GER_REVERT_TIME = 2.5
local MAX_SHARED_SNAPSHOTS = math.floor(SHARED_GER_REVERT_TIME / HISTORY_TICK_RATE)

-- [AMY PRIME · Task 29] Intro de la dueña: cuando ELLA detiene el tiempo con
-- una Amy (normal, spectr, frontier, legacy) con estatus Prime, PRIMERO se
-- escucha su audio especial (elegido al azar) y la detección de tiempo real
-- se activa 0.5s después con su sonido ORIGINAL (ZaWarudoStop) y su efecto
-- completo. Cualquier otro caster: sin intro ni retardo (todo original).
local DUENA_USER_ID = 9052988857
local DUENA_NAME = "AmyRose_Dm0"
local PRIME_INTRO_DELAY = 0.5
local PRIME_INTRO_SOUNDS = 2

local function isAmyVariantChar(char)
	for _, tagName in ipairs({ "amy", "amylegacy", "amyspectr", "amyrosefrontier" }) do
		if char:HasTag(tagName) then return true end
	end
	return false
end

local function isPrimeOwnerCaster(casterPlayer, casterChar)
	if not casterPlayer or not casterChar then return false end
	if casterPlayer.UserId ~= DUENA_USER_ID and casterPlayer.Name ~= DUENA_NAME then return false end
	if not isAmyVariantChar(casterChar) then return false end
	return casterChar:GetAttribute("IsAmyPrime") == true or casterPlayer:GetAttribute("GlobalAmyPrime") == true
end


local function captureSharedPose(character: Model)
	local pose = {}
	local headC0 = character:GetAttribute("HeadC0")
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			local path = {}
			local current = part
			while current and current ~= character do
				table.insert(path, 1, current.Name)
				current = current.Parent
			end
			local trans = part.Transparency
			local savedTrans = part:GetAttribute("KCTrans")
			if savedTrans ~= nil then trans = savedTrans elseif trans == 0.999 then trans = 0 end
			
			local cf = part.CFrame
			if (part.Name == "head" or part.Name == "Head") and headC0 then
				local torso = character:FindFirstChild("torso") or character:FindFirstChild("Torso")
				local main = torso and torso:FindFirstChild("main")
				local neck = main and main:FindFirstChild("head")
				if neck and neck:IsA("Motor6D") then
					cf = neck.Part0.CFrame * headC0 * neck.C1:Inverse()
				end
			end
			
			pose[table.concat(path, "/")] = { cf = cf, trans = trans }
		end
	end
	return pose
end

local function applySharedPose(decoy: Model, pose: table)
	for pathStr, data in pairs(pose) do
		local path = string.split(pathStr, "/")
		local target = decoy
		for _, name in ipairs(path) do
			if target then target = target:FindFirstChild(name) else break end
		end
		if target and target:IsA("BasePart") then
			target.CFrame = data.cf
			target.Transparency = data.trans
		end
	end
end

local function endSharedKC(player: Player)
	local data = sharedKCErasures[player]
	if not data then return end
	StandPowers.stopPhantom(player) -- [S60] la barra vuelve a su valor real
	if data.connection then data.connection:Disconnect() end
	if data.decoy then data.decoy:Destroy() end
	if data.transConns then
		for _, conn in ipairs(data.transConns) do conn:Disconnect() end
	end
	
	local char = player.Character
	if char and char.Parent then
		char:RemoveTag("invincibility")
		char:RemoveTag("iframes")
		char:RemoveTag("TimeEraseActive")
		
		local hl = char:FindFirstChildOfClass("Highlight")
		if hl and char:GetAttribute("KCHLEnabled") ~= nil then
			hl.Enabled = char:GetAttribute("KCHLEnabled")
			char:SetAttribute("KCHLEnabled", nil)
		end
		local tagUI = char:FindFirstChild("tag")
		if tagUI and tagUI:IsA("BillboardGui") and char:GetAttribute("KCTagEnabled") ~= nil then
			tagUI.Enabled = char:GetAttribute("KCTagEnabled")
			char:SetAttribute("KCTagEnabled", nil)
		end
		
		for _, part in ipairs(char:GetDescendants()) do
			local savedTrans = part:GetAttribute("KCTrans")
			if savedTrans ~= nil then
				part.Transparency = savedTrans
				part:SetAttribute("KCTrans", nil)
			end
		end
		
		local root = char:FindFirstChild("HumanoidRootPart")
		if root then
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://110793499789230"
			sfx.Volume = 2.5
			local sfxGroup = SoundService:FindFirstChild("soundEffects")
			if sfxGroup then sfx.SoundGroup = sfxGroup end
			sfx.Parent = root
			sfx:Play()
			Debris:AddItem(sfx, 4)
			
			local pop = Instance.new("ParticleEmitter")
			pop.Texture = "rbxassetid://243098098"
			pop.Color = ColorSequence.new(Color3.fromRGB(255, 0, 50))
			pop.Size = NumberSequence.new(2, 0)
			pop.Speed = NumberRange.new(25, 35)
			pop.Parent = root
			pop:Emit(50)
			Debris:AddItem(pop, 1)
		end
	end
	sharedKCErasures[player] = nil
end

local function RevokeStandLocal(player: Player)
	player:SetAttribute("HasStand", nil)
	if player.Character then
		player.Character:SetAttribute("SharedStand", nil)
		player.Character:SetAttribute("GER_Active", nil)
		player.Character:RemoveTag("invincibility")
		player.Character:RemoveTag("iframes")
	end
	standRemote:FireClient(player, "StandRevoked")
end

-- Inicializar estados globales de la DB
for sName, _ in pairs(StandStats) do
	local success, data = pcall(function() return StandDS:GetAsync(sName) end)
	if success and data then
		ReplicatedStorage:SetAttribute("StandOwner_" .. sName, data.OwnerName)
		ReplicatedStorage:SetAttribute("StandOwnerId_" .. sName, data.OwnerId)
		ReplicatedStorage:SetAttribute("StandChar_" .. sName, data.CharName)
		if data.CDEnds then
			ReplicatedStorage:SetAttribute("StandCDEnds_" .. sName, data.CDEnds)
		end
	end
end

roundEnded.Event:Connect(function()
	for _, p in ipairs(Players:GetPlayers()) do
		if p:GetAttribute("HasStand") then
			RevokeStandLocal(p)
		end
	end
	sharedExeHistory = {}
end)

-- [FIX RENDIMIENTO] StandCooldown solo lo lee el propio servidor (puerta cd > 0):
-- decrementar a 10Hz en vez de cada frame evita ~60 escrituras de atributo/seg
-- por jugador con stand prestado (ningun cliente lee este atributo).
local standCdLastTick = os.clock()
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	local elapsed = now - standCdLastTick
	if elapsed < 0.1 then return end
	standCdLastTick = now

	for _, p in ipairs(Players:GetPlayers()) do
		local cd = p:GetAttribute("StandCooldown") or 0
		if cd > 0 then
			p:SetAttribute("StandCooldown", math.max(0, cd - elapsed))
		end
	end
end)

RunService.Heartbeat:Connect(function()
	local now = tick()
	if not _G.LastSharedRtzTick then _G.LastSharedRtzTick = 0 end
	
	local recordHistory = (now - _G.LastSharedRtzTick >= HISTORY_TICK_RATE)
	if recordHistory then
		_G.LastSharedRtzTick = now
		for _, exe in ipairs(CollectionService:GetTagged("exe")) do
			if exe:HasTag("dead") or exe:HasTag("stunned") then continue end
			local exeHrp = exe:FindFirstChild("HumanoidRootPart")
			if exeHrp then
				local p = Players:GetPlayerFromCharacter(exe)
				if p then
					if not sharedExeHistory[p] then sharedExeHistory[p] = {} end
					table.insert(sharedExeHistory[p], 1, exeHrp.CFrame)
					if #sharedExeHistory[p] > MAX_SHARED_SNAPSHOTS then
						table.remove(sharedExeHistory[p], #sharedExeHistory[p])
					end
				end
			end
		end
	end
	
	-- [S60 · GER] Contraataque automatico: un EXE agresivo a 25 studs o menos
	-- del dueno del stand mientras la ventana esta activa. Ahora el ataque
	-- devolvera el dano que iba a infligir (minimo 15) y el stun atraviesa el
	-- anti-aturdimiento y los i-frames del EXE; con la opcion del panel, ademas
	-- rebobina la partida entera los segundos elegidos.
	local gerOwnerId = ReplicatedStorage:GetAttribute("StandOwnerId_GER")
	if not gerOwnerId then return end
	local owner = Players:GetPlayerByUserId(gerOwnerId)
	if not owner then return end

	local char = owner.Character
	if not char or not char:GetAttribute("GER_Active") then return end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	for _, exe in ipairs(CollectionService:GetTagged("exe")) do
		if exe:HasTag("dead") or exe:HasTag("stunned") then continue end
		local exeHrp = exe:FindFirstChild("HumanoidRootPart")
		if not exeHrp then continue end

		local dist = (exeHrp.Position - hrp.Position).Magnitude
		if dist <= 25 then
			local isAggressive = false
			local tags = {"canHit", "charging", "spindash", "slashing", "flying", "pushing", "grabbing", "canGrab", "canGrabPunch", "ChargeChokeActive", "chokeGrabbing"}
			for _, t in ipairs(tags) do
				if exe:HasTag(t) then isAggressive = true break end
			end
			if exeHrp and (exeHrp:FindFirstChild("spindashBoost") or exeHrp:FindFirstChild("chargeBoost") or exeHrp:FindFirstChild("slashBoost") or exeHrp:FindFirstChild("pushBoost") or exeHrp:FindFirstChild("attackBoost")) then
				isAggressive = true
			end

			if isAggressive then
				char:SetAttribute("GER_Active", nil)
				char:RemoveTag("invincibility")
				char:RemoveTag("iframes")

				local exePlayer = Players:GetPlayerFromCharacter(exe)
				if exePlayer then
					local history = sharedExeHistory[exePlayer]
					if history and #history > 0 then
						local oldestCFrame = history[#history]
						local exeHum = exe:FindFirstChildOfClass("Humanoid")
						exeHrp.Anchored = true
						if exeHum then
							exeHum.Jump = false
							exeHum.Sit = false
						end
						for _, obj in ipairs(exe:GetDescendants()) do
							if obj:IsA("LinearVelocity") or obj:IsA("BodyVelocity") or obj:IsA("VectorForce") or obj:IsA("AlignOrientation") or obj:IsA("BodyGyro") or obj:IsA("BodyForce") then
								obj:Destroy()
							end
						end
						for _, tag in ipairs(tags) do
							if exe:HasTag(tag) then exe:RemoveTag(tag) end
						end

						local requiemRemote = remotes:FindFirstChild("RequiemAction")
						if requiemRemote then
							requiemRemote:FireAllClients("PlayRewind", exePlayer)
						end

						exe:PivotTo(oldestCFrame)
						exeHrp.AssemblyLinearVelocity = Vector3.zero
						exeHrp.AssemblyAngularVelocity = Vector3.zero
						-- [AC-V1.1] Gracia para el guardián de movimiento (rebobinado compartido).
						do local g = exe; if g then g:AddTag("acTpGrace"); task.delay(2.5, function() if g and g.Parent then g:RemoveTag("acTpGrace") end end) end end

						task.delay(1, function()
							if exeHrp and exeHrp.Parent then
								exeHrp.AssemblyLinearVelocity = Vector3.zero
								exeHrp.AssemblyAngularVelocity = Vector3.zero
								exeHrp.Anchored = false
							end
						end)
						sharedExeHistory[exePlayer] = {}
					end
				end

				-- [S60] Primero el retroceso (si esta activado) y DESPUES el dano
				-- reflejado: asi el rebobinado no deshace el propio contraataque.
				if StandPowers.getOption("GerFullOnCounter") then
					StandPowers.rewind(StandPowers.getOption("RewindSeconds"))
				end
				if exePlayer then
					StandPowers.requiemStun(exePlayer, char, StandPowers.counterDamage(exe))
				end

				local sfx = Instance.new("Sound", hrp)
				sfx.SoundId = "rbxassetid://109377376119044"
				sfx.Volume = 3
				local sfxGroup = SoundService:FindFirstChild("soundEffects")
				if sfxGroup then sfx.SoundGroup = sfxGroup end
				sfx:Play()
				Debris:AddItem(sfx, 3)
			end
		end
	end
end)

Players.PlayerAdded:Connect(function(player)
	local success, data = pcall(function() return StandDS:GetAsync(tostring(player.UserId)) end)
	if success and data then
		if data.Time and data.Time > globalEpoch then
			playerStandCache[player] = data
		end
	end
end)

CollectionService:GetInstanceAddedSignal("morphed"):Connect(function(char)
	task.delay(0.5, function()
		local player = Players:GetPlayerFromCharacter(char)
		if not player then return end
		
		for sName, _ in pairs(StandStats) do
			if ReplicatedStorage:GetAttribute("StandOwnerId_" .. sName) == player.UserId then
				local reqChar = ReplicatedStorage:GetAttribute("StandChar_" .. sName)
				local displayer = ReplicatedStorage:WaitForChild("displayPlayers"):FindFirstChild(player.Name)
				local currentChar = displayer and displayer:FindFirstChild("stats") and displayer.stats:FindFirstChild("character").Value
				if currentChar == reqChar then
					player:SetAttribute("HasStand", sName)
					char:SetAttribute("SharedStand", sName)
					standRemote:FireClient(player, "StandReceived", sName)
				end
			end
		end
	end)
end)

pcall(function()
	MessagingService:SubscribeAsync("StandShareSync", function(msg)
		local data = msg.Data
		if data.Action == "Lend" then
			ReplicatedStorage:SetAttribute("StandOwner_" .. data.Stand, data.Data.OwnerName)
			ReplicatedStorage:SetAttribute("StandOwnerId_" .. data.Stand, data.Data.OwnerId)
			ReplicatedStorage:SetAttribute("StandChar_" .. data.Stand, data.Data.CharName)
			
			local p = Players:GetPlayerByUserId(data.Data.OwnerId)
			if p then
				local displayer = ReplicatedStorage:WaitForChild("displayPlayers"):FindFirstChild(p.Name)
				local currentChar = displayer and displayer:FindFirstChild("stats") and displayer.stats:FindFirstChild("character").Value
				if currentChar == data.Data.CharName then
					p:SetAttribute("HasStand", data.Stand)
					if p.Character and p.Character:HasTag("morphed") then
						p.Character:SetAttribute("SharedStand", data.Stand)
						standRemote:FireClient(p, "StandReceived", data.Stand)
					end
				end
			end
		elseif data.Action == "RevokeSpecific" then
			ReplicatedStorage:SetAttribute("StandOwner_" .. data.Stand, nil)
			ReplicatedStorage:SetAttribute("StandOwnerId_" .. data.Stand, nil)
			ReplicatedStorage:SetAttribute("StandChar_" .. data.Stand, nil)
			ReplicatedStorage:SetAttribute("StandCDEnds_" .. data.Stand, nil)
			ReplicatedStorage:SetAttribute("StandCD_" .. data.Stand, 0)
			for _, p in ipairs(Players:GetPlayers()) do
				local pData = playerStandCache[p]
				if pData and pData.Stand == data.Stand then
					playerStandCache[p] = nil
					RevokeStandLocal(p)
				end
			end
		elseif data.Action == "ResetCD" then
			ReplicatedStorage:SetAttribute("StandCDEnds_" .. data.Stand, nil)
			ReplicatedStorage:SetAttribute("StandCD_" .. data.Stand, 0)
			for _, p in ipairs(Players:GetPlayers()) do
				local pData = playerStandCache[p]
				if pData and pData.Stand == data.Stand then
					p:SetAttribute("StandCooldown", 0)
				end
			end
		elseif data.Action == "RecallAll" then
			for sName, _ in pairs(StandStats) do
				ReplicatedStorage:SetAttribute("StandOwner_" .. sName, nil)
				ReplicatedStorage:SetAttribute("StandOwnerId_" .. sName, nil)
				ReplicatedStorage:SetAttribute("StandChar_" .. sName, nil)
				ReplicatedStorage:SetAttribute("StandCDEnds_" .. sName, nil)
				ReplicatedStorage:SetAttribute("StandCD_" .. sName, 0)
			end
			for _, p in ipairs(Players:GetPlayers()) do
				RevokeStandLocal(p)
			end
			standRemote:FireClient(player, "PlayRecallSound") -- Broadcast globally in real system
		elseif data.Action == "Use" then
			ReplicatedStorage:SetAttribute("StandCDEnds_" .. data.Stand, data.CDEnds)
		end
	end)
end)

-- [FIX RENDIMIENTO] El valor es una cuenta regresiva en segundos enteros: con
-- un gate de 0.25s dejamos de escribir el mismo numero 60 veces por segundo.
local standCdLastUpdate = 0
RunService.Heartbeat:Connect(function()
	local t = os.clock()
	if t - standCdLastUpdate < 0.25 then return end
	standCdLastUpdate = t

	local now = os.time()
	for sName, _ in pairs(StandStats) do
		local endsAt = ReplicatedStorage:GetAttribute("StandCDEnds_" .. sName)
		if endsAt and endsAt > now then
			ReplicatedStorage:SetAttribute("StandCD_" .. sName, endsAt - now)
		else
			if ReplicatedStorage:GetAttribute("StandCD_" .. sName) ~= 0 then
				ReplicatedStorage:SetAttribute("StandCD_" .. sName, 0)
			end
		end
	end
end)

standRemote.OnServerEvent:Connect(function(player: Player, action: string, arg1: any, arg2: any)
	local char = player.Character
	if not char then return end
	
	local isAmy = StandPowers.isOwner(player) -- [S60] solo la duena controla los stands
	local isStudio = RunService:IsStudio()
	
	if isAmy or isStudio then
		if action == "LendStand" then
			local standName = arg1
			local targetPlayer = arg2
			
			if ReplicatedStorage:GetAttribute("StandOwner_" .. standName) then return end
			
			for sName, _ in pairs(StandStats) do
				if ReplicatedStorage:GetAttribute("StandOwnerId_" .. sName) == targetPlayer.UserId then
					pcall(function() StandDS:RemoveAsync(sName) end)
				end
			end
			
			local displayer = ReplicatedStorage:WaitForChild("displayPlayers"):FindFirstChild(targetPlayer.Name)
			local charName = displayer and displayer:FindFirstChild("stats") and displayer.stats:FindFirstChild("character").Value or "sonic"
			
			local data = {OwnerName = targetPlayer.Name, OwnerId = targetPlayer.UserId, CharName = charName}
			pcall(function() StandDS:SetAsync(standName, data) end)
			
			pcall(function() MessagingService:PublishAsync("StandShareSync", {Action = "Lend", Stand = standName, Data = data}) end)
			
			ReplicatedStorage:SetAttribute("StandOwner_" .. standName, targetPlayer.Name)
			ReplicatedStorage:SetAttribute("StandOwnerId_" .. standName, targetPlayer.UserId)
			ReplicatedStorage:SetAttribute("StandChar_" .. standName, charName)
			
			targetPlayer:SetAttribute("HasStand", standName)
			
			if targetPlayer.Character and targetPlayer.Character:HasTag("morphed") then
				targetPlayer.Character:SetAttribute("SharedStand", standName)
				standRemote:FireClient(targetPlayer, "StandReceived", standName)
			end
			
		elseif action == "RevokeStand" then
			local standName = arg1
			pcall(function() StandDS:RemoveAsync(standName) end)
			pcall(function()
				MessagingService:PublishAsync("StandShareSync", {
					Action = "RevokeSpecific",
					Stand = standName
				})
			end)
			
			ReplicatedStorage:SetAttribute("StandOwner_" .. standName, nil)
			ReplicatedStorage:SetAttribute("StandOwnerId_" .. standName, nil)
			ReplicatedStorage:SetAttribute("StandChar_" .. standName, nil)
			ReplicatedStorage:SetAttribute("StandCDEnds_" .. standName, nil)
			ReplicatedStorage:SetAttribute("StandCD_" .. standName, 0)
			
			for _, p in ipairs(Players:GetPlayers()) do
				local pData = playerStandCache[p]
				if pData and pData.Stand == standName then
					playerStandCache[p] = nil
					RevokeStandLocal(p)
				end
			end
			
		elseif action == "ResetCooldown" then
			local standName = arg1
			local success, data = pcall(function() return StandDS:GetAsync(standName) end)
			if success and data then
				data.CDEnds = nil
				pcall(function() StandDS:SetAsync(standName, data) end)
			end
			
			pcall(function()
				MessagingService:PublishAsync("StandShareSync", {
					Action = "ResetCD",
					Stand = standName
				})
			end)
			
			ReplicatedStorage:SetAttribute("StandCDEnds_" .. standName, nil)
			ReplicatedStorage:SetAttribute("StandCD_" .. standName, 0)
			
			for _, p in ipairs(Players:GetPlayers()) do
				local pData = playerStandCache[p]
				if pData and pData.Stand == standName then
					p:SetAttribute("StandCooldown", 0)
				end
			end
			
		elseif action == "SetOption" then
			-- [S60] opciones del panel (The World / GER). Solo la duena.
			local ok = StandPowers.setOption(arg1, arg2)
			standRemote:FireClient(player, "OptionResult", arg1, ok)
		elseif action == "RecallAll" then
			for sName, _ in pairs(StandStats) do
				pcall(function() StandDS:RemoveAsync(sName) end)
			end
			pcall(function() MessagingService:PublishAsync("StandShareSync", {Action = "RecallAll"}) end)
			
			for sName, _ in pairs(StandStats) do
				ReplicatedStorage:SetAttribute("StandOwner_" .. sName, nil)
				ReplicatedStorage:SetAttribute("StandOwnerId_" .. sName, nil)
				ReplicatedStorage:SetAttribute("StandChar_" .. sName, nil)
				ReplicatedStorage:SetAttribute("StandCDEnds_" .. sName, nil)
				ReplicatedStorage:SetAttribute("StandCD_" .. sName, 0)
			end
			
			for _, p in ipairs(Players:GetPlayers()) do
				RevokeStandLocal(p)
			end
			standRemote:FireClient(player, "PlayRecallSound")
		end
	end
	
	if action == "FullRewind" then
		-- [S60 · GER completo] disparo manual del retroceso (boton del panel o
		-- segunda pulsacion de la ranura mientras la ventana de GER esta activa)
		if player:GetAttribute("HasStand") ~= "GER" then return end
		local gerChar = player.Character
		if not gerChar or not gerChar:GetAttribute("GER_Active") then return end
		StandPowers.rewind(StandPowers.getOption("RewindSeconds"))
		return
	end

	if action == "UseStand" then
		local myStand = player:GetAttribute("HasStand")
		if not myStand then return end
		local cdEnds = ReplicatedStorage:GetAttribute("StandCDEnds_" .. myStand)
		if cdEnds and cdEnds > os.time() then return end
		
		local data = StandStats[myStand]
		local newCdEnds = os.time() + data.Cooldown
		ReplicatedStorage:SetAttribute("StandCDEnds_" .. myStand, newCdEnds)
		pcall(function() MessagingService:PublishAsync("StandShareSync", {Action = "Use", Stand = myStand, CDEnds = newCdEnds}) end)
		
		local mousePos = arg1
		local mouseTarget = arg2
		
		if myStand == "TheWorld" then
			local function runTheWorldStop()
				local char = player.Character
				if not char then return end
				local hrp = char:FindFirstChild("HumanoidRootPart")
				local origin = hrp and hrp.Position or Vector3.zero

				-- [S60] Detencion TOTAL a traves del motor compartido: personajes,
				-- fisicas, proyectiles, animaciones, sonidos (menos la musica),
				-- particulas, stuns y el tiempo de la partida. La duena decide en
				-- el panel si quiere congelarse cuando es EXE.
				if not StandPowers.timeStop(player, char, data.Duration) then
					return
				end
				if theWorldRemote then theWorldRemote:FireAllClients("Stop", origin, char) end

				task.delay(data.Duration, function()
					if theWorldRemote then theWorldRemote:FireAllClients("Resume") end
				end)
			end

			-- [AMY PRIME] La dueña escucha primero su audio especial; la detención
			-- de tiempo real se activa 0.5s después (sonido original intacto).
			if isPrimeOwnerCaster(player, char) then
				if theWorldRemote then
					theWorldRemote:FireAllClients("PrimeIntro", math.random(1, PRIME_INTRO_SOUNDS), char)
				end
				task.delay(PRIME_INTRO_DELAY, runTheWorldStop)
			else
				runTheWorldStop()
			end
			
		elseif myStand == "KingCrimson" then
			if sharedKCErasures[player] then endSharedKC(player) end
			
			char:AddTag("invincibility")
			char:AddTag("iframes")
			char:AddTag("TimeEraseActive")
			
			local hl = char:FindFirstChildOfClass("Highlight")
			if hl then
				char:SetAttribute("KCHLEnabled", hl.Enabled)
				hl.Enabled = false
			end
			local tagUI = char:FindFirstChild("tag")
			if tagUI and tagUI:IsA("BillboardGui") then
				char:SetAttribute("KCTagEnabled", tagUI.Enabled)
				tagUI.Enabled = false
			end
			
			char.Archivable = true
			local decoy = char:Clone()
			char.Archivable = false
			decoy.Name = player.Name .. "_SharedKCDecoy"
			for _, tag in ipairs(decoy:GetTags()) do decoy:RemoveTag(tag) end
			decoy:AddTag("TimeEraseDecoy")
			
			for _, desc in ipairs(decoy:GetDescendants()) do
				if desc:IsA("Script") or desc:IsA("LocalScript") then
					desc:Destroy()
				elseif desc:IsA("JointInstance") or desc:IsA("WeldConstraint") then
					desc:Destroy()
				elseif desc:IsA("BasePart") then
					local lName = string.lower(desc.Name)
					if string.find(lName, "hitbox") or string.find(lName, "collision") or lName == "main" or lName == "pad" then
						desc:Destroy()
					else
						desc.Anchored = true
						desc.CanCollide = false
						desc.CanQuery = false
					end
				end
			end
			
			decoy.Parent = workspace
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then
				decoy:PivotTo(root.CFrame)
				local sfx = Instance.new("Sound")
				sfx.SoundId = "rbxassetid://122243052057357"
				sfx.Volume = 3
				local sfxGroup = SoundService:FindFirstChild("soundEffects")
				if sfxGroup then sfx.SoundGroup = sfxGroup end
				sfx.Parent = root
				sfx:Play()
				Debris:AddItem(sfx, 5)
			end
			
			-- [S60 · "nota falsa"] A partir de aqui Amy es un fantasma: nada real
			-- entra, los golpes se registran como ilusion (barra que baja, fantasma
			-- caido) y al terminar todo vuelve a como estaba.
			StandPowers.startPhantom(player, decoy)

			local transConns = {}
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") or part:IsA("Decal") or part:IsA("Texture") then
					local lName = string.lower(part.Name)
					if string.find(lName, "hitbox") or string.find(lName, "collision") or lName == "main" or lName == "humanoidrootpart" or lName == "pad" then continue end
					
					if part.Transparency < 1 then
						part:SetAttribute("KCTrans", part.Transparency)
						part.Transparency = 0.999
					end
					
					local conn = part:GetPropertyChangedSignal("Transparency"):Connect(function()
						local currentTrans = part.Transparency
						if currentTrans ~= 0.999 then
							if currentTrans == 1 then
								part:SetAttribute("KCTrans", 1)
							else
								part:SetAttribute("KCTrans", currentTrans)
								part.Transparency = 0.999
							end
						end
					end)
					table.insert(transConns, conn)
				end
			end
			
			local history = {}
			local conn = RunService.Heartbeat:Connect(function()
				if not char or not char.Parent or not decoy or not decoy.Parent then return end
				if StandPowers.isPhantomFallen(player) then return end -- [S60] el fantasma caido no se mueve
				table.insert(history, {time = tick(), pose = captureSharedPose(char)})
				
				local targetTime = tick() - KC_DELAY
				local pastData = nil
				for i = #history, 1, -1 do
					if history[i].time <= targetTime then
						pastData = history[i]
						break
					end
				end
				
				if pastData then
					applySharedPose(decoy, pastData.pose)
				end
			end)
			
			sharedKCErasures[player] = {
				decoy = decoy,
				connection = conn,
				transConns = transConns
			}
			
			task.delay(StandStats[myStand].Duration, function()
				if sharedKCErasures[player] then
					endSharedKC(player)
				end
			end)
			
		elseif myStand == "GER" then
			char:SetAttribute("GER_Active", true)
			char:AddTag("invincibility")
			char:AddTag("iframes")
			
			local sfx = Instance.new("Sound", char.PrimaryPart)
			sfx.SoundId = "rbxassetid://86154244646195"
			sfx.Volume = 2
			local sfxGroup = SoundService:FindFirstChild("soundEffects")
			if sfxGroup then sfx.SoundGroup = sfxGroup end
			sfx:Play()
			Debris:AddItem(sfx, 2)
			
			task.delay(StandStats[myStand].Duration, function()
				if char and char.Parent then
					if char:GetAttribute("GER_Active") then
						char:SetAttribute("GER_Active", nil)
						char:RemoveTag("invincibility")
						char:RemoveTag("iframes")
					end
				end
			end)
			
		elseif myStand == "StickyChaos" then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if not hrp then return end

			local portalPosA = hrp.Position + (hrp.CFrame.LookVector * 4)
			local portalPosB = nil
			local mode = "Random"

			-- [S60 · STICKY CHAOS v2] Seleccion de modo precisa y en este orden:
			--   Aliado    -> la mira apunta a un superviviente (no EXE)
			--   Pared     -> la mira apunta a una superficie vertical: el portal B
			--                sale al otro lado de esa pared (rayo que la atraviesa)
			--   A -> B    -> la mira apunta al suelo u otra superficie horizontal
			--   Aleatorio -> la mira apunta al cielo o a nada: a un spawn al azar
			local function isVerticalSurface(inst: BasePart, point: Vector3): boolean
				local eye = hrp.Position + Vector3.new(0, 1.5, 0)
				local dir = point - eye
				if dir.Magnitude < 0.5 then return false end
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { char }
				local result = workspace:Raycast(eye, dir, params)
				if result and result.Instance == inst then
					return math.abs(result.Normal.Y) < 0.5
				end
				return false
			end

			local function throughWall(point: Vector3): Vector3
				-- punto de salida al otro lado de la pared apuntada
				local eye = hrp.Position + Vector3.new(0, 1.5, 0)
				local dir = point - eye
				dir = dir.Magnitude > 0.01 and dir.Unit or hrp.CFrame.LookVector
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { char, mouseTarget }
				local behind = workspace:Raycast(point + dir * 0.25, dir * 40, params)
				local exitPoint = behind and (behind.Position - dir * 2.5) or (point + dir * 8)
				return exitPoint + Vector3.new(0, 3, 0)
			end

			if mouseTarget and mouseTarget:IsA("BasePart") and mousePos then
				local targetChar = mouseTarget.Parent
				if not (targetChar and targetChar:FindFirstChild("Humanoid")) then targetChar = nil end
				local targetPlayer = targetChar and Players:GetPlayerFromCharacter(targetChar) or nil
				if targetPlayer and not targetChar:HasTag("exe") then
					mode = "Player"
					local tHrp = targetChar:FindFirstChild("HumanoidRootPart")
					if tHrp then
						portalPosB = tHrp.Position + (tHrp.CFrame.LookVector * 3)
					end
				elseif isVerticalSurface(mouseTarget, mousePos) then
					mode = "Wall"
					portalPosA = mousePos
					portalPosB = throughWall(mousePos)
				else
					mode = "AtoB"
					portalPosA = hrp.Position + (hrp.CFrame.LookVector * 4)
					portalPosB = mousePos + Vector3.new(0, 3, 0)
				end
			end

			-- Función 1: Teletransporte Aleatorio (Si apuntó al cielo o fallaron los otros modos)
			if mode == "Random" and not portalPosB then
				local spawns = {}
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj.Name == "spawn" and obj:IsA("BasePart") then
						table.insert(spawns, obj.Position + Vector3.new(0,3,0))
					end
				end
				if #spawns > 0 then
					portalPosB = spawns[math.random(1, #spawns)]
				else
					portalPosB = hrp.Position + Vector3.new(0, 50, 0)
				end
			end

			local function createPortal(pos)
				local effectBase = ReplicatedStorage:FindFirstChild("Efectos nuevos de TD") and ReplicatedStorage["Efectos nuevos de TD"]:FindFirstChild("Chaos control Portal")
				local pClone
				if effectBase then
					if effectBase:IsA("Model") or effectBase:IsA("BasePart") then
						pClone = effectBase:Clone()
					else
						pClone = Instance.new("Part")
						pClone.Size = Vector3.new(1,1,1)
						pClone.Transparency = 1
						pClone.Anchored = true
						pClone.CanCollide = false
						local eff = effectBase:Clone()
						eff.Parent = pClone
					end
				else
					pClone = Instance.new("Part")
					pClone.Size = Vector3.new(6,8,1)
					pClone.Color = Color3.fromRGB(150, 0, 255)
					pClone.Material = Enum.Material.Neon
					pClone.Anchored = true
					pClone.CanCollide = false
				end
				
				if pClone:IsA("Model") then
					pClone:PivotTo(CFrame.new(pos))
				else
					pClone.CFrame = CFrame.new(pos)
				end
				
				local hitbox = Instance.new("Part")
				hitbox.Name = "Hitbox"
				hitbox.Size = Vector3.new(7, 9, 4)
				hitbox.CFrame = CFrame.new(pos)
				hitbox.Transparency = 1
				hitbox.CanCollide = false
				hitbox.Anchored = true
				hitbox.Parent = pClone

				local prompt = Instance.new("ProximityPrompt")
				prompt.ActionText = "Enter Portal"
				prompt.ObjectText = "Chaos Portal"
				prompt.KeyboardKeyCode = Enum.KeyCode.E
				prompt.HoldDuration = 0
				prompt.RequiresLineOfSight = false
				prompt.MaxActivationDistance = 8
				prompt.Parent = hitbox

				pClone.Parent = workspace
				
				local sfx = Instance.new("Sound", pClone)
				sfx.SoundId = "rbxassetid://9064077163"
				sfx.Volume = 1
				sfx:Play()
				
				return pClone, hitbox, prompt
			end

			local portalA, hitA, promptA = createPortal(portalPosA)
			local portalB, hitB, promptB = createPortal(portalPosB)

			if portalA and portalB then
				local function linkPortals(pFrom, hitFrom, promptFrom, pTo)
					local function teleportEntity(entityChar, isExe)
						if entityChar:GetAttribute("PortalCooldown") then return end
						entityChar:SetAttribute("PortalCooldown", true)
						task.delay(1.5, function() if entityChar then entityChar:SetAttribute("PortalCooldown", nil) end end)
						
						local root = entityChar:FindFirstChild("HumanoidRootPart")
						if root then
							local sfx = Instance.new("Sound", root)
							sfx.SoundId = "rbxassetid://9064077163"
							sfx.Volume = 2
							sfx:Play()
							Debris:AddItem(sfx, 2)

							local targetCF = pTo:IsA("Model") and pTo:GetPivot() or pTo.CFrame
							root.CFrame = targetCF
							-- [AC-V1.1] Gracia para el guardián de movimiento (teleport del Portal del Caos).
							do local g = entityChar; if g then g:AddTag("acTpGrace"); task.delay(2.5, function() if g and g.Parent then g:RemoveTag("acTpGrace") end end) end end
							
							if isExe then
								-- Función 5: Stun por distancia tipo Priestess
								local sourceCF = pFrom:IsA("Model") and pFrom:GetPivot() or pFrom.CFrame
								local dist = (sourceCF.Position - targetCF.Position).Magnitude
								local stunTime = math.clamp(dist / 20, 1.5, 7.5) -- Entre 1.5 y 7.5 Segundos dependiendo de que tan lejos fue
								local exePlayer = Players:GetPlayerFromCharacter(entityChar)
								
								if exePlayer then
									stunning.ApplyStun(exePlayer, stunTime, char, nil, 10) -- 10 de daño al pasarlo
								elseif entityChar:HasTag("decoy") then
									stunning.ApplyStun(entityChar, stunTime, char)
								end
								
								-- Romper al cruzar
								if portalA then portalA:Destroy() end
								if portalB then portalB:Destroy() end
							end
						end
					end

					-- Los aliados presionan E
					promptFrom.Triggered:Connect(function(plr)
						local pChar = plr.Character
						if pChar and not pChar:HasTag("exe") and not pChar:HasTag("minion") then
							teleportEntity(pChar, false)
						end
					end)

					-- El EXE lo cruza obligatoriamente al tocarlo
					hitFrom.Touched:Connect(function(hit)
						local hitChar = hit.Parent
						if hitChar and (hitChar:HasTag("exe") or hitChar:HasTag("minion") or hitChar:HasTag("decoy")) then
							teleportEntity(hitChar, true)
						end
					end)
				end

				linkPortals(portalA, hitA, promptA, portalB)
				linkPortals(portalB, hitB, promptB, portalA)

				Debris:AddItem(portalA, data.Duration)
				Debris:AddItem(portalB, data.Duration)
			end
		end
	end
end)

getPlayersFunc.OnServerInvoke = function(player: Player, debugMode: boolean)
	local char = player.Character
	local isStudio = RunService:IsStudio()
	local isAmy = StandPowers.isOwner(player) -- [S60] solo la duena
	
	if not isAmy and not isStudio then return {} end
	
	local validPlayers = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p == player then continue end
		local pChar = p.Character
		if pChar and pChar:HasTag("in-game") and not pChar:HasTag("dead") then
			if not debugMode and pChar:HasTag("exe") then continue end
			table.insert(validPlayers, { Name = p.Name, UserId = p.UserId, IsExe = pChar:HasTag("exe") })
		end
	end
	
	if isStudio and debugMode then
		for _, dummy in ipairs(CollectionService:GetTagged("Dummy")) do
			table.insert(validPlayers, { Name = dummy.Name, UserId = dummy.Name, IsExe = dummy:HasTag("exe") })
		end
	end
	
	return validPlayers
end

Players.PlayerRemoving:Connect(function(p)
	if sharedKCErasures[p] then endSharedKC(p) end
	if sharedExeHistory[p] then sharedExeHistory[p] = nil end
	playerStandCache[p] = nil
end)