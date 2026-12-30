--[[
    SILVER · KIT WIRING  (client side)

    Runs once when the local player morphs into Silver: abilityBasics/init.luau
    calls setSilverVariables with the framework objects. This module builds the
    tables every Silver ability shares (HUD slots, animations, cooldown list),
    requires the three ability modules (orb, speedRadius, barrier), hands each one
    the objects it needs in its own order and finally registers the cooldown icons
    through the shortcuts module.

    setSilverVariables(...) arguments (from the real call site in abilityBasics/init.luau):
      currentCamera        Camera        workspace.CurrentCamera (only re-passed to setOrb)
      character            Model         the local player's character
      humanoidRootPart     Part          character.HumanoidRootPart (only re-passed to setBarrier)
      humanoid             Humanoid      character.Humanoid (re-passed to setOrb / setBarrier)
      stats                Folder        PlayerGui.stats (re-passed to setOrb / setBarrier)
      mouse                Mouse         (re-passed to setOrb / setBarrier)
      displayPlayers       Folder        ReplicatedStorage.displayPlayers
      runService           RunService    (only re-passed to setBarrier)
      userInputService     UserInputService (only re-passed to setBarrier)
      contextActionService ContextActionService (only re-passed to setBarrier)
      collectionService    CollectionService (only re-passed to setSpeedRadius)
      abilitiesGui         ScreenGui     hud.abilities (parent of abilitiesScreen)
      abilitiesRemote      RemoteEvent   remotes.abilities
      dataStorage          module        client dataStorage (ability animations; re-passed to setOrb / setBarrier)
      mobileButtons        module        client mobileButtons (only re-passed to setOrb)
      crosshair            module        client secondary/crosshair (only re-passed to setOrb)
      clientReplication    ModuleScript  secondary/clientReplication (only re-passed to setOrb)
      shortcuts            module        abilities/shortcuts
      camera               module        client secondary/camera (only re-passed to setOrb / setBarrier)
      secondaryHud         Folder        hud.secondaryHud (only re-passed to setOrb / setBarrier)
      currentMap           Folder        hud.currentMap (re-passed to setOrb / setBarrier)
      localStorage         Folder        PlayerGui.localStorage (only re-passed to setBarrier)
]]
return {
	setSilverVariables = function(currentCamera, character, humanoidRootPart, humanoid, stats, mouse, displayPlayers, runService, userInputService, contextActionService, collectionService, abilitiesGui, abilitiesRemote, dataStorage, mobileButtons, crosshair, clientReplication, shortcuts, camera, secondaryHud, currentMap, localStorage)
		local abilitiesScreen = abilitiesGui.abilitiesScreen
		local regular = abilitiesScreen.regular
		local mobile = abilitiesScreen.mobile

		-- one entry per ability: [1] = PC slot, [2] = mobile slot
		local slots = {
			orb = {
				regular:WaitForChild("orb"),
				mobile:WaitForChild("orb")
			},
			speedRadius = {
				regular:WaitForChild("speedRadius"),
				mobile:WaitForChild("speedRadius")
			},
			barrier = {
				regular:WaitForChild("barrier"),
				mobile:WaitForChild("barrier")
			}
		}
		local animations = {
			holdingOrb = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "silverHoldingOrb")),
			orbThrow = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "silverOrbThrow")),
			barrier = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "silverBarrier")),
			speedRadius = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "silverSpeedRadius"))
		}
		-- ability slot name, cooldown value name: read by shortcuts.setAbilityCooldowns
		local cooldownList = {
			{
				"orb",
				"silverOrbCooldown"
			},
			{
				"speedRadius",
				"silverSpeedRadiusCooldown"
			},
			{
				"barrier",
				"silverBarrierCooldown"
			}
		}
		local displayFolder = displayPlayers:WaitForChild(character.Name)
		local cooldowns = displayFolder:WaitForChild("cooldowns")

		local orbModule = require(script.orb)
		local speedRadiusModule = require(script.speedRadius)
		local barrierModule = require(script.barrier)

		orbModule.setOrb(currentCamera, stats, displayFolder, character, humanoid, mouse, userInputService, contextActionService, collectionService, abilitiesRemote, slots, animations, shortcuts, camera, dataStorage, mobileButtons, crosshair, cooldowns, secondaryHud, clientReplication, currentMap)
		speedRadiusModule.setSpeedRadius(character, cooldowns, collectionService, animations, slots, abilitiesRemote, shortcuts)
		barrierModule.setBarrier(mouse, humanoidRootPart, humanoid, abilitiesRemote, runService, userInputService, contextActionService, shortcuts, camera, dataStorage, cooldowns, stats, animations, slots, secondaryHud, displayFolder, localStorage, currentMap)

		-- the cooldown icons on the slots count down from the values in the cooldowns folder
		shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script, nil)
	end
}
