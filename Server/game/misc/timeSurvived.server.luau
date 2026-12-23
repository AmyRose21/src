--!strict

-- Services
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")

-- Reference
local remotes = ReplicatedStorage:WaitForChild("remotes")
local actionRemote = remotes:WaitForChild("actions")
local displayPlayersFolder = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")

-- Modules
local roundsModule = require(serverGameFolder:FindFirstChild("rounds"))

-- External
task.spawn(function()
	while true do
		task.wait(1)
		
		if not roundsModule.inProgress() then
			continue
		end

		local alivePlayers = CollectionService:GetTagged("alive")
		if alivePlayers then
			for _, v in ipairs(alivePlayers) do	
				if not v:IsA("Model") then
					continue
				end
				
				local displayPlayer = displayPlayersFolder:FindFirstChild(v.Name)
				if displayPlayer then
					local playerStats = displayPlayer:FindFirstChild("stats")
					if playerStats then
						local timeSurvived = playerStats:FindFirstChild("timeSurvived")
						if timeSurvived then
							timeSurvived.Value = timeSurvived.Value + 1
						end
					end
				end
			end
		end
	end
end)