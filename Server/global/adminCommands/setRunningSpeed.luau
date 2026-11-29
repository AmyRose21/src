--!strict
--[[
	Basically the set walkspeed command, but it will work on exe and other morphs.
--]] 

local ServerScriptService = game:GetService("ServerScriptService")
local gameServer = ServerScriptService:FindFirstChild("game")
local gui = require(gameServer.gui)

return function(executor: Player, walkspeedInt: string) 
	local walkspeedInt = tonumber(walkspeedInt)
	assert(typeof(walkspeedInt) == "number")
	
	gui.changePlayerStats(executor, {
		runningSpeed = walkspeedInt
	})
	-- [AC-V1.1] Autorizar la velocidad alta ante el guardián de movimiento
	-- (sin esto, un valor > 160 haría que el anticheat frene al objetivo).
	local playerGuiStats = executor:FindFirstChild("PlayerGui") and executor.PlayerGui:FindFirstChild("stats")
	if playerGuiStats then
		playerGuiStats:SetAttribute("acMaxSpeed", (walkspeedInt > 72) and walkspeedInt or nil)
	end
end