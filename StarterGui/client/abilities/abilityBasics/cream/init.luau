--[[
    CREAM THE RABBIT · KIT WIRING  (client side)

    Runs once when the local player morphs into Cream: abilityBasics/init.luau calls
    setCreamVariables with the framework objects. This module builds the tables both
    abilities share (HUD slots, animations, cooldown list), requires the speedBoost and
    overheal modules, hands each one the objects it needs and finally registers the
    cooldown icons through the shortcuts module.

    setCreamVariables(...) arguments (from the real call site in abilityBasics/init.luau;
    the decompiled header dictionary of this file was stale and is not used):
      particlesStorage      Folder              particle storage (speedBoost clones fastWoosh from it)
      abilitiesGui          ScreenGui           hud.abilities (parent of abilitiesScreen)
      shortcuts             module              abilities/shortcuts (setAbilityCooldowns)
      dataStorage           module              client dataStorage (createAnimation / requestAsset)
      abilitiesRemote       RemoteEvent         remotes.abilities
      currentCamera         Camera              Workspace.CurrentCamera (only re-passed to overheal)
      character             Model               the local player's character
      humanoid              Humanoid            character.Humanoid
      humanoidRootPart      Part                character.HumanoidRootPart
      torso                 Part                bodyParts.torso.torso (only re-passed to speedBoost, unused there)
      _                     TweenService        (not used here)
      debris                Debris              (speedBoost boost lifetime)
      runService            RunService          (only re-passed to overheal)
      collectionService     CollectionService
      localStorage          Folder              PlayerGui.localStorage (only re-passed to overheal)
      displayPlayers        Folder              ReplicatedStorage.displayPlayers
      stats                 Folder              PlayerGui.stats (attribute store)
]]
return {
	-- see the header for the meaning of every positional argument
	setCreamVariables = function(particlesStorage, abilitiesGui, shortcuts, dataStorage, abilitiesRemote, currentCamera, character, humanoid, humanoidRootPart, torso, _, debris, runService, collectionService, localStorage, displayPlayers, stats)
		local abilitiesScreen = abilitiesGui.abilitiesScreen
		local regular = abilitiesScreen.regular
		local mobile = abilitiesScreen.mobile

		-- one entry per ability: [1] = PC slot, [2] = mobile slot
		local slots = {
			speedBoost = { regular:WaitForChild("speedBoost"), mobile:WaitForChild("speedBoost") },
			overheal = { regular:WaitForChild("overheal"), mobile:WaitForChild("overheal") }
		}

		-- the abilities that play an animation
		local animations = {
			boost = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "creamBoosted")),
			heal = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "creamHeal"))
		}

		-- ability slot name, cooldown value name: read by shortcuts.setAbilityCooldowns
		local cooldownList = {
			{ "speedBoost", "creamSpeedBoostCooldown" },
			{ "overheal", "creamOverhealCooldown" }
		}

		local displayFolder = displayPlayers:WaitForChild(character.Name)
		local health = displayFolder:WaitForChild("health")
		local cooldowns = displayFolder:WaitForChild("cooldowns")

		local speedBoostModule = require(script.speedBoost)
		local overhealModule = require(script.overheal)

		speedBoostModule.setSpeedBoost(
			character, humanoid, humanoidRootPart, torso, debris, collectionService, cooldowns,
			abilitiesRemote, slots, animations, particlesStorage, shortcuts
		)
		overhealModule.setOverheal(
			currentCamera, character, humanoid, humanoidRootPart, stats, collectionService, runService,
			displayFolder, displayPlayers, cooldowns, localStorage, animations, slots, abilitiesRemote, shortcuts, health
		)

		-- the cooldown icons on the slots count down from the values in the cooldowns folder
		shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script, nil)
	end
}
