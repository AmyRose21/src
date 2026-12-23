--!strict

local ServerScriptService = game:GetService("ServerScriptService")
local modules = ServerScriptService:FindFirstChild("modules")

local cooldowns = require(modules:FindFirstChild("cooldowns"))

local Commands = {
	["Kick"] = {
		name = "Kick",
		callback = function(player: Player, target: Player)
			target:Kick(`Kicked by moderator {player.Name}`)
			return true, nil
		end,
	}
}

--[[
	Disable Cooldowns Command
	removes all cooldowns from a player.
--]]
do 
	local function disableCooldowns(executor: Player, player: Player)
		local plrCooldowns = cooldowns.getPlrCooldowns(player)
		if plrCooldowns then
			for cooldownName in plrCooldowns do
				cooldowns.forceEndCooldown(player, cooldownName)
			end
		end 
	end

	Commands.disableCooldowns = { name = "disableCooldowns", callback = disableCooldowns }
end

return Commands
