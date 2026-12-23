--!strict
--@localonex

local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local module = {}

-- this is the permission level of the script, you don't want people with a lower execution level
-- to execute this script, or even see it for that matter
module.permissionLevel = 6

-- execute the command
function module.callback(player: Player, message: string)
	assert(typeof(player) == "Instance")
	assert(typeof(message) == "string") 

	local success, filteredResult = pcall(function()
		return TextService:FilterStringAsync(message, player.UserId):GetNonChatStringForBroadcastAsync()
	end)
	
	if not success or not filteredResult then
		warn(filteredResult)
		return false, filteredResult
	end
	
	ReplicatedStorage.remotes.announcement:FireAllClients({Message = filteredResult, User = player.Name})
	return true, filteredResult
end

return module