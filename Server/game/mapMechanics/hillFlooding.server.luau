--!strict
--@gameripper665
--@LocalOneX

-- Services
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")

-- Reference
local global = ServerScriptService:FindFirstChild("global")
local signals = global:FindFirstChild("signals")
local remotes = ReplicatedStorage:WaitForChild("remotes")
local roundStarted = signals:FindFirstChild("roundStarted")
local roundEnded = signals:FindFirstChild("roundEnded")
local gameServer = ServerScriptService:FindFirstChild("game")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local unreliableReplication = remotes:FindFirstChild("unreliableReplication")
local R6_BODY_PARTS: { string } = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "HumanoidRootPart", "Torso", "collision" }

-- Dependancies
local maps = require(gameServer.maps)
local rounds = require(gameServer.rounds)
local replication = require(gameServer.replication)

-- Configuration
local FLOOD_START_TIME = 120
local FLOOD_INTERVAL = 10
local FLOOD_HEIGHT = 4
local TWEEN_DURATION = 6
local UPDATE_INTERVAL = 0.1
local DEBUG_ENABLED = true
local DROWN_DELAY_INTERVAL = 17

-- Types
type hill_map = typeof(ServerStorage.maps.hill)
type plr_status = {
	inWater: boolean,
	lastTouchTime: number,
	lastPosition: Vector3,
	isMoving: boolean,
	lastMovementTime: number,
	wasSubmerged: boolean?,
	submergedTime: number?
}

-- Storage
local playersInWater: { [Player]: boolean } = {}
local pendingPlayers: { [Player]: boolean } = {}
local playerWaterStatus: { [Player]: plr_status } = {}
local playersWaterParts: { [Player]: BasePart? } = {}
local currentThreads: { thread } = {}

local function garbageCleanup()
	for _, thread: thread in ipairs(currentThreads) do
		task.cancel(thread)
	end
	
	table.clear(currentThreads)
end

local function initFloodMechanic(currentMap: hill_map)
	local mechanics = currentMap:FindFirstChild("mechanics") :: Configuration
	if not mechanics then
		return 
	end
	
	local ocean = mechanics:FindFirstChild("ocean") :: Part
	if not ocean then 
		return 
	end
	
	local oceanHitbox = mechanics:FindFirstChild("oceanHitbox") :: Part
	if not oceanHitbox then
		return 
	end

	garbageCleanup()
	playersInWater = {}
	pendingPlayers = {}
	playerWaterStatus = {}
	playersWaterParts = {}

	local function updateWaterTagsAndGetStatus(player: Player): boolean
		local char = player.Character
		if not char then 
			return false 
		end

		local oceanSurface = ocean.Position.Y + (ocean.Size.Y / 2)
		local anyPartInWater = false
		local mostSubmergedPart = nil
		local highestSubmersionPercentage = 0
		for _, desc in ipairs(char:GetDescendants()) do
			if desc:IsA("BasePart") and desc:HasTag("water") then
				desc:RemoveTag("water")
			end
		end

		for _, bodyPart: any in ipairs(char:GetDescendants()) do
			if table.find(R6_BODY_PARTS, bodyPart.Name) and (bodyPart:IsA("Part") or bodyPart:IsA("MeshPart")) then
				local partPosition = bodyPart.Position
				local partSize = bodyPart.Size
				local partBottom = partPosition.Y - (partSize.Y / 2)

				if partBottom < oceanSurface then
					local partTop = partPosition.Y + (partSize.Y / 2)
					local submersionDepth = math.min(partTop, oceanSurface) - partBottom
					if submersionDepth > 0 then
						anyPartInWater = true
						local submersionPercentage = math.clamp(submersionDepth / partSize.Y, 0, 1)
						if submersionPercentage > highestSubmersionPercentage then
							highestSubmersionPercentage = submersionPercentage
							mostSubmergedPart = bodyPart
						end
					end
				end
			end
		end

		if mostSubmergedPart then
			mostSubmergedPart:AddTag("water")
			playersWaterParts[player] = mostSubmergedPart
		else
			playersWaterParts[player] = nil
		end

		return anyPartInWater
	end

	local function onOceanTouched(hit: BasePart)
		local char = hit.Parent
		if not char then
			return
		end
		
		local player = Players:GetPlayerFromCharacter(char)
		if not player then
			return 
		end

		if not playersInWater[player] and not pendingPlayers[player] then
			pendingPlayers[player] = true
		end
	end

	oceanHitbox.Touched:Connect(onOceanTouched)

	local function isPlayerMovingInWater(player: Player, status: plr_status): boolean
		local char = player.Character
		if not char then 
			return false 
		end
		
		local humanoidRootPart = char:FindFirstChild("HumanoidRootPart") :: Part
		if not humanoidRootPart then
			return false 
		end
		
		local distance = (humanoidRootPart.Position - status.lastPosition).Magnitude
		status.lastPosition = humanoidRootPart.Position
		
		if distance > 0.5 then
			status.lastMovementTime = tick()
			return true
		end
		return false
	end

	local function isPlayerSubmerged(player: Player): boolean
		local char = player.Character
		if not char then 
			return false 
		end
		
		local head = char:FindFirstChild("Head") :: Part
		if not head then 
			return false
		end
		
		return head.Position.Y < (ocean.Position.Y + (ocean.Size.Y / 2))
	end

	-- Main Loop, end my fucking life
	currentThreads[#currentThreads + 1] = task.spawn(function()
		while task.wait(UPDATE_INTERVAL) do

			for player, _ in pairs(pendingPlayers) do
				local char = player.Character
				if not char or not char.PrimaryPart then
					pendingPlayers[player] = nil
					continue
				end

				if updateWaterTagsAndGetStatus(player) then
					pendingPlayers[player] = nil
					playersInWater[player] = true

					playerWaterStatus[player] = {
						inWater = true,
						lastTouchTime = tick(),
						lastPosition = char.PrimaryPart.Position,
						isMoving = false,
						lastMovementTime = tick()
					}
					print(player.Name .. " entered the ocean")
				end
			end

			for player, status in pairs(playerWaterStatus) do
				local char = player.Character :: Model
				if not updateWaterTagsAndGetStatus(player) then
					print(player.Name .. " left the ocean")
					playersInWater[player] = nil
					playerWaterStatus[player] = nil
				else
					local isSubmerged = isPlayerSubmerged(player)
					local isMoving = isPlayerMovingInWater(player, status)

					if isMoving ~= status.isMoving and tick() - status.lastMovementTime > (isMoving and 0 or 2) then
						status.isMoving = isMoving
						print(player.Name .. (isMoving and " started moving in the water" or " stopped moving in the water"))
					end

					if isSubmerged ~= status.wasSubmerged then
						status.wasSubmerged = isSubmerged
						status.submergedTime = isSubmerged and tick() or nil
						print(player.Name .. (isSubmerged and " is fully submerged in the ocean!" or " surfaced from the ocean"))
					end

					if isSubmerged and status.submergedTime and (tick() - status.submergedTime >= DROWN_DELAY_INTERVAL) then
						local playerDisplayer = displayPlayers:FindFirstChild(player.Name)
						if playerDisplayer and not char:HasTag("exe") then
							local healthVal = playerDisplayer:FindFirstChild("health") :: NumberValue
							if healthVal then
								healthVal.Value = 0
							end
							
							task.wait(0.25)
							
							local bloodValue = playerDisplayer:FindFirstChild("blood") :: NumberValue
							if bloodValue then
								bloodValue.Value = 0 
							end
						end
					end
				end
			end
		end
	end)

	local originalOceanPosition = ocean.Position
	currentThreads[#currentThreads + 1] = task.spawn(function()
		local curFloodCount = 0
		local function updateWaterLevel()
			local newOceanPosition = originalOceanPosition + Vector3.new(0, FLOOD_HEIGHT * curFloodCount, 0)
			local tweenInfo = TweenInfo.new(TWEEN_DURATION, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			TweenService:Create(ocean, tweenInfo, {Position = newOceanPosition}):Play()
			TweenService:Create(oceanHitbox, tweenInfo, {Position = newOceanPosition}):Play()
		end

		while task.wait(FLOOD_INTERVAL) do
			if rounds.getTime() <= FLOOD_START_TIME then
				curFloodCount = curFloodCount + 1
				updateWaterLevel()
			end
		end
	end)
end

roundStarted.Event:Connect(function()
	if maps.getName() == "hill" then
		local currentMap = maps.get(true) :: hill_map
		if not currentMap then return end
		initFloodMechanic(currentMap)
	end
end)

roundEnded.Event:Connect(function()
	garbageCleanup()
	playersInWater = {}
	pendingPlayers = {}
	playerWaterStatus = {}
	playersWaterParts = {}
	print("hill flooding stopped")
end)

unreliableReplication.OnServerEvent:Connect(function(player: Player, replicationType: string, cframe: any)
	local character = player.Character
	if not character then return end
	if replicationType == "waterRipple" then
		replication.handleUnreliableReplication(nil, "replicateWaterRippleEffect", character)
	elseif replicationType == "moveWater" then
		replication.handleUnreliableReplication(nil, "moveWater", character)
	elseif replicationType == "waterSplash" then
		replication.handleUnreliableReplication(nil, "replicateWaterSplashEffect", character, cframe)
	elseif replicationType == "syncTailsBeam" then
		-- Rebota la posición del láser a los demás jugadores
		replication.handleUnreliableReplication(nil, "syncTailsBeam", character, cframe)
	end
end)