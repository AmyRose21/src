--!strict
--@localonex

local Players = game:GetService("Players")
local module = {}

-- this is the permission level of the script, you don't want people with a lower execution level
-- to execute this script, or even see it for that matter
module.permissionLevel = 2

-- execute the command
function module.callback(player: Player, targetID: number)
	assert(typeof(player) == "Instance")
	assert(typeof(targetID) == "number")

	-- [SEGURIDAD P0 · BUG CROSSOVER] Este archivo hacía BanAsync PERMANENTE:
	-- el botón "Kick" del panel permbaneaba de verdad, y el de "Perm ban"
	-- solo kickeaba. Intercambiados a propósito: ahora kick = kick.
	local target = Players:GetPlayerByUserId(targetID)
	if not target then
		return false, "Player is not in the server."
	end

	-- [SEGURIDAD P0] Anti-escalada: ningún staff puede usar esto contra alguien
	-- de su mismo rango o superior (la dueña y co-owner, nivel 999, intocables).
	local actorLevel = player:GetAttribute("RankLevel") or 0
	local targetLevel = target:GetAttribute("RankLevel") or 0
	if actorLevel < 999 and targetLevel >= actorLevel then
		return false, "You can't moderate staff with the same or higher rank!"
	end

	target:Kick("Please Rejoin.")
	return true, nil
end

return module