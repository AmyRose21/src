--!strict
--[[
    VANILLA · KIT WIRING  (client side)

    Runs once per morph when the local player is the "vanilla" character: abilityBasics/init.luau
    calls setVanillaVariables with the objects the kit needs. This module resolves the single
    "grab" slot (PC and mobile), loads the grab / grabbing / grabPunch animations, hands
    everything to the grab module and registers the cooldown icon through the shortcuts module.

    setVanillaVariables(...) arguments (from the real call site in abilityBasics/init.luau):
      abilitiesGui      Instance         hud.abilities (parent of abilitiesScreen)
      displayPlayers    Folder           ReplicatedStorage.displayPlayers (<player>.cooldowns)
      dataStorage       module           client dataStorage (requestAsset / createAnimation)
      shortcuts         module           abilities/shortcuts (setAbilityCooldowns; re-passed to setGrab)
      userInputService  UserInputService (re-passed to setGrab)
      mobileButtons     module           client mobileButtons (re-passed to setGrab)
      abilitiesRemote   RemoteEvent      remotes.abilities (re-passed to setGrab)
      character         Model            the local player's character (re-passed to setGrab)
      humanoidRootPart  Part             character.HumanoidRootPart (re-passed to setGrab)
      humanoid          Humanoid         character.Humanoid (re-passed to setGrab)
      stats             Folder           PlayerGui.stats (re-passed to setGrab)
      bodyParts         table            { arm1, arm2, leg1, leg2, head, torso } folders (re-passed to setGrab)
]]
local vanilla = {}

function vanilla.setVanillaVariables(abilitiesGui, displayPlayers, dataStorage, shortcuts, userInputService, mobileButtons, abilitiesRemote, character, humanoidRootPart, humanoid, stats, bodyParts)
	local abilitiesScreen = abilitiesGui.abilitiesScreen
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
	grabModule.setGrab(character, humanoidRootPart, humanoid, abilitiesUI, stats, cooldownsFolder, abilitiesRemote, animationsTable, shortcuts, userInputService, mobileButtons, bodyParts)

	shortcuts.setAbilityCooldowns(displayFolder, cooldownsFolder, abilitiesUI, cooldownsConfig, script, nil)
end

return vanilla
