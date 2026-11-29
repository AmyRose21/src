--!strict
--@localonex

local ReplicatedStorage = game:GetService('ReplicatedStorage');
local Players = game:GetService("Players")
local module = {}

local settingsDisplay = ReplicatedStorage:FindFirstChild('settingsDisplay');

-- this is the permission level of the script, you don't want people with a lower execution level
-- to execute this script, or even see it for that matter
module.permissionLevel = 8

-- execute the command
function module.callback(player: Player)
	assert(typeof(player) == "Instance")
	
	if settingsDisplay.ingameTimer:GetAttribute('StopTimer') then
		settingsDisplay.ingameTimer:SetAttribute('StopTimer', nil)
	else
		settingsDisplay.ingameTimer:SetAttribute('StopTimer', true)
	end
	
	return true, nil
end

return module