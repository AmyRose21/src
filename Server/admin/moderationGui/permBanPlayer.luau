--!strict
--@localonex

local Players = game:GetService("Players")
local module = {}

-- this is the permission level of the script, you don't want people with a lower execution level
-- to execute this script, or even see it for that matter
module.permissionLevel = 2

-- execute the command
function module.callback(player: Player, target: Player)
	assert(typeof(player) == "Instance")
	assert(typeof(target) == "Instance")

	-- [SEGURIDAD P0 · BUG CROSSOVER] Este archivo solo hacía Kick: el botón
	-- "Perm ban" del panel NO baneaba. Intercambiados a propósito: ahora sí
	-- permbanea de verdad (por UserId del objetivo).
	-- [SEGURIDAD P0] Anti-escalada (antes estaba comentada en el otro archivo).
	local actorLevel = player:GetAttribute("RankLevel") or 0
	local targetLevel = target:GetAttribute("RankLevel") or 0
	if actorLevel < 999 and targetLevel >= actorLevel then
		return false, "You can't ban staff with the same or higher rank!"
	end

	Players:BanAsync({
		UserIds = {target.UserId};
		Duration = -1,
		DisplayReason = `You've been banned permanently by @{player.Name}, If you believe this was a mistake please contact our community server discord.gg/tdbegins.`;
		PrivateReason = "Moderation"
	})
	return true, nil
end

return module