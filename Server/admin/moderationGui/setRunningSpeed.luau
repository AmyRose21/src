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
function module.callback(player: Player, target: Player, walkspeedInt: number)
	assert(typeof(player) == "Instance")
	assert(typeof(target) == "Instance")
	assert(typeof(walkspeedInt) == "number")

	gui.changePlayerStats(target, {
		runningSpeed = walkspeedInt
	})
	-- [AC-V1.1] Autorizar la velocidad alta ante el guardián de movimiento
	-- (sin esto, un valor > 160 haría que el anticheat frene al objetivo).
	local playerGuiStats = target:FindFirstChild("PlayerGui") and target.PlayerGui:FindFirstChild("stats")
	if playerGuiStats then
		playerGuiStats:SetAttribute("acMaxSpeed", (walkspeedInt > 72) and walkspeedInt or nil)
	end
	return true, nil
end

return module