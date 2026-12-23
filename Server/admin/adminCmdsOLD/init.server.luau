--!strict

-- Services
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

-- Reference
local isStudio = RunService:IsStudio()

-- Modules
local Commands = require(script:FindFirstChild("Commands"))

-- Variables
local allowedUsers = {
	game.CreatorId, -- OWNER
	9052988857, -- Amy Rose
	7206874776, -- Sonikku
	4437812925 -- EgoDirector (Onex)
}


-- Internal
function TrackPlayer(player: Player)
	player.Chatted:Connect(function(msg: string)
		local args = string.split(msg, " ")
		local prefix = args[1]
		local cmd = args[2]
		local target = args[3]
		
		if prefix ~= "/e" then
			return
		end
		
		local command = Commands[cmd]
		if not command then
			print('unknown command - ',cmd)
			return
		end
		
		if string.lower(target) == "me" then
			target = player.Name
		end
				
		local playerTarget = Players:FindFirstChild(target)
		if playerTarget then
			local success, errMsg = pcall(function()
				return command.callback(player, playerTarget)
			end)
			
			if not success then
				warn(errMsg)
			end
		end
	end)
end

local function onPlayerAdded(player: Player)
	local hasAccess = allowedUsers[player.UserId]
	if not isStudio then
		if not hasAccess then
			return
		end
	end
	
	TrackPlayer(player)
end

-- External
task.spawn(function()
	-- for all players in server
	for _, player in pairs(Players:GetPlayers()) do
		task.delay(0.1, onPlayerAdded, player)
	end

	-- on player added
	Players.PlayerAdded:Connect(onPlayerAdded)
end)