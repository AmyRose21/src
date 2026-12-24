--!strict
-- [PURSUITCORE] Dante — router stub ==========================================
-- WHY THIS EXISTS: the client ability router (abilityBasics/init.luau) does
-- `require(script[baseClass])` unconditionally, so a "dante" child must exist
-- or requiring it would error. Dante's moves are NOT TD ability buttons:
-- they come from the PursuitCore InputControl cloned into his Backpack by
-- pursuitCharacter (server), exactly like in his game of origin. The router
-- dispatches "dante" with a plain return (see abilityBasics/init.luau).
-- ============================================================================

return {
	setDanteVariables = function()
		-- intentionally empty: no TD-side ability wiring for PursuitCore
		-- characters (see header). Kept so any future caller is safe.
		return
	end,
}
