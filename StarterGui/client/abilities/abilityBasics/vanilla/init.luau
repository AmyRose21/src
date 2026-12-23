--!strict
local v0 = {}

v0.setVanillaVariables = function(abilitiesHud, displayPlayers, dataStorage, shortcuts, userInputService, mobileButtons, abilityRemote, character, hrp, humanoid, stats, bodyParts)
	local abilitiesScreen = abilitiesHud.abilitiesScreen
	local regular = abilitiesScreen.regular
	local mobile = abilitiesScreen.mobile

	local abilitiesUI = {
		grab = { regular:WaitForChild("grab"), mobile:WaitForChild("grab") }
	}

	local animationsTable = {
		grab = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosGrab")),
		grabbing = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosGrabbing")),
		grabPunch = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosGrabPunch"))
	}

	local cooldownsConfig = {
		{ "grab", "vanillaGrabCooldown" }
	}

	local localPlayer = game.Players.LocalPlayer
	local displayFolder = displayPlayers:WaitForChild(localPlayer.Name)
	local cooldownsFolder = displayFolder:WaitForChild("cooldowns")

	local grabModule = require(script:WaitForChild("grab"))
	grabModule.setGrab(character, hrp, humanoid, abilitiesUI, stats, cooldownsFolder, abilityRemote, animationsTable, shortcuts, userInputService, mobileButtons, bodyParts)

	shortcuts.setAbilityCooldowns(displayFolder, cooldownsFolder, abilitiesUI, cooldownsConfig, script, nil)
end

return v0