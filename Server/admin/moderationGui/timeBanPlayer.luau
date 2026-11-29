--!strict
--@localonex

local Players = game:GetService("Players")
local module = {}

-- this is the permission level of the script, you don't want people with a lower execution level
-- to execute this script, or even see it for that matter
module.permissionLevel = 2

-- execute the command
function module.callback(player: Player, target: Player, duration: number, reason: string)
	reason = reason or ""
	assert(typeof(player) == "Instance")
	assert(typeof(target) == "number")
	assert(typeof(duration) == "number")
	assert(typeof(reason) == "string")
	if reason == "" then
		reason = "Moderation."
	end

	-- [SEGURIDAD P0] Anti-escalada: estaba comentada y además rota (el parámetro
	-- es un UserId aunque se llame "target"). Reescrita: si el objetivo está en
	-- línea y tiene rango igual o superior al tuyo, no se puede banear.
	local onlineTarget = Players:GetPlayerByUserId(target)
	if onlineTarget then
		local actorLevel = player:GetAttribute("RankLevel") or 0
		local targetLevel = onlineTarget:GetAttribute("RankLevel") or 0
		if actorLevel < 999 and targetLevel >= actorLevel then
			return false, "You can't ban staff with the same or higher rank!"
		end
	end

	Players:BanAsync({
		UserIds = {target};
		Duration = duration,
		DisplayReason = `You've been banned for {duration} seconds by @{player.Name}, If you believe this was a mistake please contact our community server discord.gg/tdbegins.\n\nReason: {reason}`;
		PrivateReason = "Moderation"
	})
	return true, nil
end

return module