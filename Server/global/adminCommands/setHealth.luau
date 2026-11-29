--!strict 

local ServerScriptService = game:GetService("ServerScriptService")
local gameServer = ServerScriptService:FindFirstChild("game")
local gui = require(gameServer.gui)

return function(executor: Player, walkspeedInt: string) 
	warn(walkspeedInt)
	local walkspeedInt = tonumber(walkspeedInt)
	assert(typeof(walkspeedInt) == "number")
	
	local display = game.ReplicatedStorage.displayPlayers:FindFirstChild(executor.Name)
	if not display then
		return
	end
	
	display.health.Value = walkspeedInt
end