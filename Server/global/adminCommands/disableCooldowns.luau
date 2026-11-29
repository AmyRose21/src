--!strict
--[[
	Remove cooldowns from a player, allowing you to reuse an ability
	multiple times over and over.
--]]

local ServerScriptService = game:GetService("ServerScriptService")
local modules = ServerScriptService:FindFirstChild("modules") 
local cooldowns = require(modules:FindFirstChild("cooldowns"))

return function(executor: Player, player: Player)
	local plrCooldowns = cooldowns.getPlrCooldowns(player)
	if plrCooldowns then
		for cooldownName in plrCooldowns do
			cooldowns.forceEndCooldown(player, cooldownName)
		end
	end 
end