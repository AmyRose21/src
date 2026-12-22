--!native
--!strict
-- ============================================================
-- [NUEVO: PURSUIT EN TD] StarterGui/client/abilities/abilityBasics/dante/init.luau
-- Router cliente de Dante: registra las 2 habilidades (Quick Swing E /
-- Wingbeat Q) en el HUD de abilities del TD con el patron EXACTO de
-- sonic/init.luau. El router abilityBasics/init.luau hace
-- require(script[baseClass]) con baseClass = "dante" (el morph tag).
--
-- Iconos: los del dump (init.meta.json de Dante en PursuitCore):
--   CharacterIcon 84006223734377 (usado para los tiles)
--   Quick Swing    93128054651045
--   Wingbeat       13456497554
-- ============================================================

local v0 = {}

v0.setDanteVariables = function(character, hrp, humanoid, gui, abilityRemote, shortcuts, dataStorage, debris, stats, displayPlayers)
	local l_abilitiesScreen_0 = gui.abilitiesScreen
	local l_regular_0 = l_abilitiesScreen_0.regular
	local l_mobile_0 = l_abilitiesScreen_0.mobile

	local abilitiesUI = {
		quickSwing = { l_regular_0:WaitForChild("quickSwing"), l_mobile_0:WaitForChild("quickSwing") },
		wingbeat = { l_regular_0:WaitForChild("wingbeat"), l_mobile_0:WaitForChild("wingbeat") }
	}

	local cooldownsConfig = {
		{ "quickSwing", "danteQuickSwingCooldown" },
		{ "wingbeat", "danteWingbeatCooldown" }
	}

	local animations = {
		quickSwing1 = dataStorage.createAnimation(93128054651045, humanoid), -- placeholder: ver nota GUIA_SESION11
		quickSwing2 = dataStorage.createAnimation(93128054651045, humanoid),
		wingbeatPrepare = dataStorage.createAnimation(13456497554, humanoid),
		wingbeatLeap = dataStorage.createAnimation(13456497554, humanoid)
	}

	v0.updateAbilitiesTable = function()
		return abilitiesUI
	end

	local displayFolder = displayPlayers:WaitForChild(character.Name)
	local cooldownsFolder = displayFolder:WaitForChild("cooldowns")

	local quickSwingModule = require(script:WaitForChild("quickSwing"))
	local wingbeatModule = require(script:WaitForChild("wingbeat"))

	-- Iniciar Habilidades (mismo orden de args que sonic/dropDash)
	quickSwingModule.setQuickSwing(character, hrp, humanoid, cooldownsFolder, abilityRemote, abilitiesUI, animations, shortcuts, debris, stats)
	wingbeatModule.setWingbeat(character, hrp, humanoid, cooldownsFolder, abilityRemote, abilitiesUI, animations, shortcuts, debris, stats)

	shortcuts.setAbilityCooldowns(displayFolder, cooldownsFolder, abilitiesUI, cooldownsConfig, script, nil)
end

return v0
