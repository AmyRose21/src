--!strict

-- Services
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local SoundService = game:GetService("SoundService")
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
local roundEnded = signalsFolder:FindFirstChild("roundEnded")

-- Variables
local isBlackedOut = false
local canBeBlackedOut = true

-- Internal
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
	for _, player in pairs(Players:GetPlayers()) do
		if not player or not player.Parent then
			continue
		end
		
		local character = player.Character
		if character:HasTag("blackout") then
			character:RemoveTag("blackout")
		end
	end

	canBeBlackedOut = true

	--if isStudio then
	--	return
	--end

	task.delay(20.5, function()
		local mapData = mapInfo and mapInfo.mapData
		local currentMap = maps.get(true)
		if not currentMap then
			return
		end

		if mapData.name == "kind and fair" and rounds.inProgress() then
			local roundTimeToTrigger = calculateRoundTime()
			local halfTime = math.round(roundTimeToTrigger / 2)
			local mapMechanics = currentMap:FindFirstChild("mechanics")
			local fuseBoxes = mapMechanics and mapMechanics:FindFirstChild("fuseBoxes")

			-- blackout
			task.spawn(function()
				while true do
					local mapForNow = maps.get(true)
					if not mapForNow then
						return
					end

					if mapForNow.name == "kind and fair" then
						local currentRoundTime = rounds.getTime()
						if currentRoundTime <= 0 then
							break
						end

						if currentRoundTime == halfTime then
							if canBeBlackedOut then
								for _, player in pairs(players) do
									if player and player.Character then
										local character = player.Character
										if character:HasTag("canPlay") then
											if not player:HasTag("blackout") then
												player:AddTag("blackout")
											end
										end
									end
								end

								for _, v in pairs(fuseBoxes:GetChildren()) do
									local prompt = Instance.new("ProximityPrompt")
									prompt.Name = "blackoutProximity"
									prompt.HoldDuration = 1.5
									prompt.Triggered:Once(function(playerWhoTriggered: Player)  
										local triggeredChar = playerWhoTriggered.Character :: Model
										if triggeredChar:HasTag("exe") then
											return
										end

										local openSound = Instance.new("Sound")
										openSound.SoundId = "rbxassetid://" .. 4416840411
										openSound.RollOffMinDistance = 25
										openSound.Volume = 1
										openSound.Parent = prompt.Parent

										task.delay(1, function()
											openSound:Play()
											task.delay(2, function()
												openSound:Stop()
												openSound:Destroy()
											end)
										end)

										for _, player in pairs(players) do
											if player:HasTag("blackout") then
												player:RemoveTag("blackout")
											end
										end

										for _, fuseBox in pairs(fuseBoxes:GetChildren()) do
											local lever = fuseBox:FindFirstChild("lever")
											if lever then
												local existingPrompt = lever:FindFirstChild("blackoutProximity")
												if existingPrompt then
													existingPrompt:Destroy()
												end
											end
										end

										canBeBlackedOut = false
										isBlackedOut = false
									end)
									
									prompt.Parent = v:FindFirstChild("lever")
								end

								isBlackedOut = true
							end
						elseif currentRoundTime == 80 then
							for _, player in pairs(players) do
								if player:HasTag("blackout") then
									player:RemoveTag("blackout")
								end
							end

							for _, v in pairs(fuseBoxes:GetChildren()) do
								local lever = v:FindFirstChild("lever")
								if lever then
									local prompt = lever:FindFirstChild("blackoutProximity")
									if prompt then
										prompt:Destroy()
									end
								end
							end

							canBeBlackedOut = false
							isBlackedOut = false
						end
					end

					task.wait(0.33)
				end
			end)
		end
		return
	end)
end)

roundEnded.Event:Connect(function()
	for _, player in pairs(Players:GetPlayers()) do
		if player:HasTag("blackout") then
			player:RemoveTag("blackout")
		end

		local character = player.Character
		if character:HasTag("blackout") then
			character:RemoveTag("blackout")
		end
	end

	canBeBlackedOut = false
	isBlackedOut = false
end)