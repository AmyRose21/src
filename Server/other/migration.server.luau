--!strict
--[[
	The old one looked a bit weird, so here is a new and improved migration handler.
	Handle player migration when the place is shut down. Main purpose is to relocate the players
	back to this place safely, instead of them having to rejoin! scripted by LocalOnex @ 6/28/2025 
	UPDATE: 7/11/2025 - Integrated a soft shutdown, and made it so players couldn't join a migrated server.
--]]

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local serverAssets = ServerStorage:FindFirstChild("assets")

local migrationGui = serverAssets:FindFirstChild("migration")
local isStudio = RunService:IsStudio()
local placeId = game.PlaceId

local DEFAULT_TIMEOUT_INTERVAL = 15
local STUDIO_TIMEOUT_INTERVAL = 1

-- individually migrate a player to a newer server.
local function migratePlayer(player: Player)
	local playerGui = player:FindFirstChild("PlayerGui")
	if playerGui then
		local localMigrationGui = migrationGui:Clone()
		localMigrationGui.Parent = playerGui
		localMigrationGui.Enabled = true
	end
	
	local success, response = pcall(function() 
		TeleportService:Teleport(placeId, player, { wasMigrated = true }, migrationGui)
	end)

	if not success then
		print("migration failed: ", response)
	end
end

-- task; relocate the players safely once the game shuts down.
local function migratePlayers() 
	for _, player in Players:GetPlayers() do
		task.spawn(migratePlayer, player)
	end
	
	-- you don't want players to join a migrated server.
	-- this will automatically migrate them upon join,
	-- eventually closing this server entirely
	Players.PlayerAdded:Connect(migratePlayer)
	
	-- ensure all teleport requests are processed before shutdown
	task.wait(isStudio and STUDIO_TIMEOUT_INTERVAL or DEFAULT_TIMEOUT_INTERVAL) 
end

game:BindToClose(migratePlayers)