--!strict

-- Services
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

-- Reference
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local assetsFolder = ServerStorage:FindFirstChild("assets")
local globalFolder = ServerScriptService:FindFirstChild("global")
local studioSettings= globalFolder:FindFirstChild("studioSettings")
local signalsFolder = globalFolder:FindFirstChild("signals")
local isStudio = RunService:IsStudio()

-- Modules
local rounds = require(serverGameFolder:FindFirstChild("rounds"))
local maps = require(serverGameFolder:FindFirstChild("maps"))

-- Signals
local roundStarted = signalsFolder:FindFirstChild("roundStarted")

-- Variables
local corpsesToRemove = {
	["..."] = "eggman",
	["base"] = "metalsonic",
	["hide and seek"] = "none",
	["hide and seek act 2"] = "rouge",
	["you can't run"] = "eggmanGroup",
	["hill"] = "tails",
	["kind and fair"] = "cream",
	["not perfect"] = "none",
	["test zone"] = "sonicexe"
}

-- Internal
local function hasBeenCharacterSelected(characterName: string)
	local playingCharacters = {}
	
	for _, player in pairs(Players:GetPlayers()) do
		local character = player.Character
		if not character then
			continue
		end
		
		if character:HasTag("alive") or character:HasTag("exe") or character:HasTag("in-game") then
			table.insert(playingCharacters, character)
		end
	end
	
	for _, character in pairs(playingCharacters) do
		if character:HasTag(characterName) then
			return true
		end
	end
	
	return false
end

local function calculateRoundTime(): number
	local survivorCount = 0
	local hasExe = false

	for _, player in pairs(Players:GetPlayers()) do
		if not player or not player.Character then
			continue
		end

		if player.Character:HasTag("in-game") then
			survivorCount += 1
		end

		if player.Character:HasTag("exe") then
			hasExe = true
		end
	end

	local studioSetTimer = studioSettings:FindFirstChild("ingameTimer")
	if isStudio and studioSetTimer then
		return studioSetTimer.Value or 999
	end

	local calculatedTime
	if survivorCount == 1 then
		calculatedTime = 180
	elseif survivorCount == 2 then
		calculatedTime = 220
	elseif survivorCount == 3 then
		calculatedTime = 280
	elseif survivorCount == 4 then
		calculatedTime = 320
	elseif survivorCount == 5 then
		calculatedTime = 350
	elseif survivorCount == 6 then
		calculatedTime = 400
	elseif survivorCount >= 7 then
		calculatedTime = 400 + (survivorCount - 6) * 50
	else
		calculatedTime = 180
	end

	return calculatedTime
end

-- External
roundStarted.Event:Connect(function(players: { Player }, mapInfo: any): ()	
	--if isStudio then
	--	return
	--end

	task.delay(20.5, function()
		local mapData = mapInfo and mapInfo.mapData
		local currentMap = maps.get(true)
		if not currentMap then
			return
		end

		local mapLayout = currentMap:FindFirstChild("layout")
		local mapDecoration = mapLayout and mapLayout:FindFirstChild("decoration")
		local corpseConfig = mapLayout and mapLayout:FindFirstChild("corpse")
		local foundCorse 
		if corpseConfig then
			for _, v in pairs(corpseConfig:GetChildren()) do
				if mapData.name == "hill" then
					if v:IsA("Folder") and v.Name == "tornado" then
						foundCorse = v
						break
					end
				elseif mapData.name == "kind and fair" then
					if v:IsA("Model") and v.Name == "cream" then
						foundCorse = v
						break
					end
				else
					if (v:IsA("Model") and (string.find(v.Name, "'s body") or string.find(v.Name, "'s corpse"))) then
						foundCorse = v
						break
					end
				end
			end
		end

		if not foundCorse then
			return
		end
		
		local roundTimeToTrigger = calculateRoundTime()
		local halfTime = math.round(roundTimeToTrigger / 2)
		local mapDecoration = mapLayout and mapLayout:FindFirstChild("decoration")
		
		-- animated corpses
		task.spawn(function()
			while true do
				-- [FIX ZOMBIE] La ronda termino antes del half-time: salir del hilo en
				-- vez de quedar girando cada 0.1s para siempre (y disparar en una ronda equivocada).
				if not rounds.inProgress() then break end
				
				local currentRoundTime = rounds.getTime()
				-- [FIX] <= en vez de ==: si el timer se pausa o salta valores (LMS), el
				-- disparo de los corpses animados ya no se pierde.
				if currentRoundTime <= halfTime then
					for currentMapName, toRemove in pairs(corpsesToRemove) do
						if toRemove == "none" then
							continue
						end
						
						if mapData.name == "hill" and toRemove == "tails" then
							if not hasBeenCharacterSelected("tails") then
								local tornadoFolder = corpseConfig and corpseConfig:FindFirstChild("tornado")
								if tornadoFolder then
									tornadoFolder:AddTag("tornado")
								end
							end
							break
						end
						
						if mapData.name == "kind and fair" and toRemove == "cream" then
							if not hasBeenCharacterSelected("cream") then
								local creamNpc = corpseConfig and corpseConfig:FindFirstChild("cream")
								if creamNpc then
									creamNpc:AddTag("creamNpc")
								end
							end
							break
						end
						
						if mapData.name == "you can't run" and toRemove == "eggmanGroup" then
							local eggmanAlive = false
							local metalsonicPresent = false
							local cubotNpc = mapDecoration and mapDecoration:FindFirstChild("cubot")
							local orbotNpc = mapDecoration and mapDecoration:FindFirstChild("orbot")
							local eggmanNpc = mapDecoration and mapDecoration:FindFirstChild("eggman")
							local metalsonicNpc = mapDecoration and mapDecoration:FindFirstChild("metalsonic")
							if #CollectionService:GetTagged("eggman") == 1 then
								eggmanAlive = true
							end
							
							if #CollectionService:GetTagged("metalsonic") == 1 then
								metalsonicPresent = true
							end
							
							if not cubotNpc or not orbotNpc or not eggmanNpc or not metalsonicNpc then
								return
							end
							
							if eggmanAlive and not metalsonicPresent then
								cubotNpc:AddTag("eggmanNpc")
								orbotNpc:AddTag("eggmanNpc")
								eggmanNpc:AddTag("eggmanNpc")
							elseif not eggmanAlive and metalsonicPresent then
								cubotNpc:AddTag("eggmanNpc")
								orbotNpc:AddTag("eggmanNpc")
								metalsonicNpc:AddTag("eggmanNpc")	
							elseif not eggmanAlive and not metalsonicPresent then
								cubotNpc:AddTag("eggmanNpc")
								orbotNpc:AddTag("eggmanNpc")
							else
								cubotNpc:AddTag("eggmanNpc")
								orbotNpc:AddTag("eggmanNpc")
							end
							break
						end
					end
					break
				end
				task.wait(0.1)
			end
		end)
		
		-- normal corpses
		for currentMapName, toRemove in pairs(corpsesToRemove) do
			if toRemove == "none" or toRemove == "tails" or toRemove == "cream" or toRemove == "eggmanGroup" then
				continue
			end

			if currentMapName == mapData.name then
				if string.find(foundCorse.Name, toRemove) and #CollectionService:GetTagged(toRemove) == 1 then
					corpseConfig:Destroy()
					break
				end
			end
		end
	end)
end)