
--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local isStudio = RunService:IsStudio()
local remotes = ReplicatedStorage:WaitForChild("remotes")
local modules = ServerScriptService:WaitForChild("modules")

local playerSounds = remotes:WaitForChild("playerSounds")

local playerThrottles = {}
local characterThrottles = {}
local THROTTLE_DELAY = 0.05

playerSounds.OnServerEvent:Connect(function(player: Player, soundType: string, material: Enum): ()
	if not player then
		return
	end

	local character = player.Character
	if not character then
		return
	end
	
	if not character:HasTag("in-game") then
		return
	end

	local currentTime = tick()
	local playerId = player.UserId

	if playerThrottles[playerId] and currentTime - playerThrottles[playerId] < THROTTLE_DELAY then
		return
	end

	if characterThrottles[character] and currentTime - characterThrottles[character] < THROTTLE_DELAY then
		return
	end

	playerThrottles[playerId] = currentTime
	characterThrottles[character] = currentTime
	
	playerSounds:FireAllClients(character, soundType, material)	
	
end)

game:GetService("Players").PlayerRemoving:Connect(function(player)
	if playerThrottles[player.UserId] then
		playerThrottles[player.UserId] = nil
	end
    
    -- Nota: characterThrottles se limpia solo con el GarbageCollector (lua) 
    -- eventualmente, pero podemos forzarlo si guardamos referencia al char.
end)