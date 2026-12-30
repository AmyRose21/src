--[[
    METAL SONIC · KIT WIRING  (client side)

    Runs once when the local player morphs into Metal Sonic: abilityBasics/init.luau
    calls setMetalSonicVariables with the framework objects. This module builds the
    tables every Metal Sonic ability shares (HUD slots, animations, cooldown list),
    requires the three ability modules (grapple, push, selfDestruct), hands each one
    the objects it needs in its own order and finally registers the cooldown icons
    through the shortcuts module.

    setMetalSonicVariables(...) arguments (from the real call site in abilityBasics/init.luau):
      stats                Folder        PlayerGui.stats (re-passed to setGrapple / setPush)
      hitboxes             table         { mainHitbox, secondaryHitbox } hitbox registry (only re-passed to setPush)
      bodyParts            table         { arm1, arm2, leg1, leg2, head, torso } (only re-passed to setPush)
      currentCamera        Camera        workspace.CurrentCamera (re-passed to setGrapple / setPush)
      mouse                Mouse         (only re-passed to setGrapple)
      abilitiesRemote      RemoteEvent   remotes.abilities
      hitRegRemote         RemoteEvent   remotes.hitReg (re-passed to setGrapple, unused there)
      tweenService         TweenService  (only re-passed to setPush)
      collectionService    CollectionService
      userInputService     UserInputService (only re-passed to setGrapple)
      contextActionService ContextActionService (only re-passed to setGrapple)
      debris               Debris        (re-passed to setGrapple (unused) / setPush)
      character            Model         the local player's character
      humanoidRootPart     Part          character.HumanoidRootPart
      humanoid             Humanoid      character.Humanoid
      abilitiesGui         ScreenGui     hud.abilities (parent of abilitiesScreen)
      crosshair            module        client secondary/crosshair (only re-passed to setGrapple)
      dataStorage          module        client dataStorage (ability animations; re-passed to setGrapple)
      shortcuts            module        abilities/shortcuts
      camera               module        client secondary/camera (only re-passed to setGrapple)
      mobileButtons        module        client mobileButtons (only re-passed to setGrapple)
      displayPlayers       Folder        ReplicatedStorage.displayPlayers
      currentMap           Folder        hud.currentMap (only re-passed to setGrapple)
      clientReplication    ModuleScript  secondary/clientReplication (only re-passed to setGrapple)
      secondaryHud         Folder        hud.secondaryHud (only re-passed to setGrapple)
      _                    ModuleScript  the abilities module (script); unused here
]]
return {
	setMetalSonicVariables = function(stats, hitboxes, bodyParts, currentCamera, mouse, abilitiesRemote, hitRegRemote, tweenService, collectionService, userInputService, contextActionService, debris, character, humanoidRootPart, humanoid, abilitiesGui, crosshair, dataStorage, shortcuts, camera, mobileButtons, displayPlayers, currentMap, clientReplication, secondaryHud, _)
		local abilitiesScreen = abilitiesGui.abilitiesScreen
		local regular = abilitiesScreen.regular
		local mobile = abilitiesScreen.mobile

		-- one entry per ability: [1] = PC slot, [2] = mobile slot
		local slots = {
			grapple = {
				regular:WaitForChild("grapple"),
				mobile:WaitForChild("grapple")
			},
			push = {
				regular:WaitForChild("push"),
				mobile:WaitForChild("push")
			},
			selfDestruct = {
				regular:WaitForChild("selfDestruct"),
				mobile:WaitForChild("selfDestruct")
			}
		}
		local animations = {
			push = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "metalsonicPush")),
			grapple = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "tailsCannonShoot")),
			grappleStruggle = dataStorage.createAnimation(129905384227419),
			grappleIdle = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "metalSonicGrappleIdle"))
		}
		-- ability slot name, cooldown value name: read by shortcuts.setAbilityCooldowns
		local cooldownList = {
			{
				"grapple",
				"metalsonicGrappleCooldown"
			},
			{
				"push",
				"metalsonicPushCooldown"
			},
			{
				"selfDestruct",
				"metalsonicSelfDestructCooldown"
			}
		}
		local displayFolder = displayPlayers:WaitForChild(character.Name)
		-- the result is never read; the call stays because WaitForChild waits for the folder (as in the original)
		local health = displayFolder:WaitForChild("health")
		local blood = displayFolder:WaitForChild("blood")
		local cooldowns = displayFolder:WaitForChild("cooldowns")

		local grappleModule = require(script.grapple)
		local pushModule = require(script.push)
		local selfDestructModule = require(script.selfDestruct)

		grappleModule.setGrapple(cooldowns, stats, character, humanoid, humanoidRootPart, currentCamera, mouse, abilitiesRemote, hitRegRemote, userInputService, contextActionService, collectionService, debris, shortcuts, dataStorage, camera, crosshair, mobileButtons, animations, slots, currentMap, clientReplication, secondaryHud, displayFolder)
		pushModule.setPush(character, currentCamera, cooldowns, humanoidRootPart, humanoid, debris, collectionService, tweenService, animations, slots, abilitiesRemote, shortcuts, hitboxes, bodyParts, stats)
		selfDestructModule.setSelfDestruct(character, slots, collectionService, blood, abilitiesRemote)

		-- the cooldown icons on the slots count down from the values in the cooldowns folder
		shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script, nil)
	end
}
