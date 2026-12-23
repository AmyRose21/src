--!strict
--@localonex

local Players = game:GetService("Players")
local module = {}

-- this is the permission level of the script, you don't want people with a lower execution level
-- to execute this script, or even see it for that matter
module.permissionLevel = 0

-- execute the command
function module.callback(player: Player)
	assert(typeof(player) == "Instance")
	print('Hello World!')
	return true, nil
end

return module