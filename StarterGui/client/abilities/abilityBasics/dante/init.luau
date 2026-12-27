-- [SESION 38 · DANTE NATIVO TD] abilityBasics/dante/init.luau ================
-- PursuitCore FUERA: Dante monta sus 2 moves por el HUD nativo del TD
-- (abilities/init.luau crea los botones quickSwing/E y wingbeat/Q; el
-- motor de input llama a los submodulos quickSwing.luau / wingbeat.luau,
-- igual que knuckles/punch.luau). Este init es el ORQUESTADOR (patron
-- knuckles/init.luau): recibe las variables del router, monta ambos moves
-- y engancha los cooldowns del HUD.
-- El servidor valida todo en Server/game/abilities/dante.luau.
-- ============================================================================

local init = {}

init.setDanteVariables = function(camera, character, hrp, humanoid, stats,
	mouse, displayPlayers, runService, userInputService, contextActionService,
	collectionService, abilityRemote, abilitiesScreen, dataStorage, shortcuts, hitboxes)
	-- igual que knuckles/init.luau: requerir submodulos y montarlos
	local quickSwingModule = require(script.quickSwing)
	local wingbeatModule = require(script.wingbeat)

	quickSwingModule.setQuickSwing(abilityRemote, character, humanoid, runService, shortcuts)
	wingbeatModule.setWingbeat(abilityRemote, character, humanoid, hrp, camera, runService)

	return init
end

return init
