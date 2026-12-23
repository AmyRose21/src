--!strict
--@localonex

local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MessagingService = game:GetService("MessagingService")

local module = {}

-- this is the permission level of the script, you don't want people with a lower execution level
-- to execute this script, or even see it for that matter
module.permissionLevel = 7

-- execute the command
function module.callback(player: Player, message: string)
	assert(typeof(player) == "Instance")
	assert(typeof(message) == "string") 

	local success, filteredResult = pcall(function()
		return TextService:FilterStringAsync(message, player.UserId):GetNonChatStringForBroadcastAsync()
	end)
	
	if not success then
		return false, filteredResult
	end
	
	MessagingService:PublishAsync('announcementGlobal', {Message = filteredResult, User = player.Name})
 	return true, filteredResult
end

task.spawn(function()
	MessagingService:SubscribeAsync("announcementGlobal", function(msg)
		local msgData = msg.Data
		if not msgData then
			return
		end
		
		assert(msgData.Message)
		assert(msgData.User)
		ReplicatedStorage.remotes.announcement:FireAllClients(msgData)
	end)
end)

return module