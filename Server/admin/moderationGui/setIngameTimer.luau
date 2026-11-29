--!strict
--@localonex

local ServerScriptService = game:GetService("ServerScriptService")
local gameServer = ServerScriptService:FindFirstChild("game")
local gui = require(gameServer.gui)
local module = {}

-- this is the permission level of the script, you don't want people with a lower execution level
-- to execute this script, or even see it for that matter
module.permissionLevel = 8

-- execute the command
function module.callback(player: Player, int: number)
	assert(typeof(player) == "Instance")
	assert(typeof(int) == "number")

	game.ReplicatedStorage.settingsDisplay.intermission.Value = int
	return true, nil
end

return module