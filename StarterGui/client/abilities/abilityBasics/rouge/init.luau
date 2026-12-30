--[[
    ROUGE THE BAT · KIT WIRING  (client side)

    Runs once when the local player morphs into Rouge: abilityBasics/init.luau calls
    setRougeVariables with the framework objects. This module builds the tables every Rouge
    ability shares (HUD slots, animations, cooldown list), requires the four ability modules,
    hands each one the objects it needs and finally registers the cooldown icons through the
    shortcuts module.

    setRougeVariables(...) arguments (from the real call site in abilityBasics/init.luau;
    the decompiled header dictionary of this file was stale and is not used):
      abilitiesScript       ModuleScript        the abilities script (script); only re-passed to remoteTrap
      debris                Debris              only re-passed to slide, which ignores it and reads game.Debris itself
      character             Model               the local player's character
      humanoid              Humanoid            character.Humanoid
      abilitiesGui          ScreenGui           hud.abilities (parent of abilitiesScreen)
      shortcuts             module              abilities/shortcuts (setAbilityCooldowns)
      dataStorage           module              client dataStorage (createAnimation / requestAsset)
      abilitiesRemote       RemoteEvent         remotes.abilities
      humanoidRootPart      Part                character.HumanoidRootPart
      torso                 Part                bodyParts.torso.torso (carries the "slide" sound)
      displayPlayers        Folder              ReplicatedStorage.displayPlayers
      stats                 Folder              PlayerGui.stats (attribute store)
      contextActionService  ContextActionService only re-passed to remoteTrap (unused there)
      collectionService     CollectionService
      _                     Folder              hud.secondaryHud (not used here)
      _                     Folder              regularSoundEffects (not used here)
      currentMap            Folder              hud.currentMap (flashbang raycast filter)
]]
return {
	-- see the header for the meaning of every positional argument
	setRougeVariables = function(abilitiesScript, debris, character, humanoid, abilitiesGui, shortcuts, dataStorage, abilitiesRemote, humanoidRootPart, torso, displayPlayers, stats, contextActionService, collectionService, _, _, currentMap)
		local abilitiesScreen = abilitiesGui.abilitiesScreen
		local regular = abilitiesScreen.regular
		local mobile = abilitiesScreen.mobile

		-- one entry per ability: [1] = PC slot, [2] = mobile slot
		local slots = {
			slide = { regular:WaitForChild("slide"), mobile:WaitForChild("slide") },
			sensors = { regular:WaitForChild("sensors"), mobile:WaitForChild("sensors") },
			flashbang = { regular:WaitForChild("flashbang"), mobile:WaitForChild("flashbang") },
			remoteTrap = { regular:WaitForChild("remoteTrap"), mobile:WaitForChild("remoteTrap") }
		}

		-- the abilities that play an animation (remoteTrap reuses the "sensor" track)
		local animations = {
			slide = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "rougeSlide")),
			slideUp = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "rougeSlideUp")),
			sensor = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "rougeSensor")),
			flashbang = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "rougeFlashbang"))
		}

		-- ability slot name, cooldown value name: read by shortcuts.setAbilityCooldowns
		local cooldownList = {
			{ "slide", "rougeSlideCooldown" },
			{ "sensors", "rougeSensorCooldown" },
			{ "flashbang", "rougeFlashbangCooldown" },
			{ "remoteTrap", "rougeRemoteTrapCooldown" }
		}

		local displayFolder = displayPlayers:WaitForChild(character.Name)
		local cooldowns = displayFolder:WaitForChild("cooldowns")

		local slideModule = require(script.slide)
		local sensorsModule = require(script.sensors)
		local flashbangModule = require(script.flashbang)
		local remoteTrapModule = require(script.remoteTrap)

		slideModule.setSlide(
			humanoid, humanoidRootPart, torso, debris, displayFolder,
			stats, cooldowns, abilitiesRemote, slots, animations, shortcuts
		)
		sensorsModule.setSensors(
			character, humanoidRootPart, humanoid, collectionService, stats, cooldowns,
			abilitiesRemote, slots, animations, shortcuts
		)
		flashbangModule.setFlashbang(
			character, humanoidRootPart, humanoid, cooldowns, abilitiesRemote, slots, animations, shortcuts, currentMap
		)
		remoteTrapModule.setRemoteTrap(
			abilitiesScript, cooldowns, stats, humanoid, character, humanoidRootPart,
			contextActionService, collectionService, animations, slots, abilitiesRemote, shortcuts
		)

		-- the cooldown icons on the slots count down from the values in the cooldowns folder
		shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script, nil)
	end
}
