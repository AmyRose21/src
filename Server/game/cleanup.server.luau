--!strict

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Reference
local displayStats = ReplicatedStorage:WaitForChild("displayStats")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")

-- External
Players.PlayerRemoving:Connect(function(player: Player): ()
	task.spawn(function()
		local plrStats = displayStats:FindFirstChild(player.Name)
		if plrStats then
			plrStats:Destroy()
		end

		local plrDisplay = displayPlayers:FindFirstChild(player.Name)
		if plrDisplay then
			plrDisplay:Destroy()
		end
	end)
	
	task.spawn(function()
		local character = player.Character
		if character then
			for i, v in pairs(character:GetTags()) do
				character:RemoveTag(v)
			end
		end
	end)
end)