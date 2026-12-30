--[[
    TAILS · KIT WIRING  (client side)

    Runs once when the local player morphs into Tails: abilityBasics/init.luau calls
    setTailsVariables with the framework objects. This module builds the tables the abilities
    share (HUD slots, animations, cooldown list), requires the three ability modules
    (armCannon, glide, turretRepair), hands each one the objects it needs in its own order
    and finally registers the cooldown icons through the shortcuts module.

    setTailsVariables(...) arguments (from the call in abilityBasics/init.luau -- the old
    header dictionary did not match the call site, the roles below do):
      pos  name                   type          role
       1   currentCamera          Camera        Workspace.CurrentCamera (re-passed to armCannon)
       2   mobileButtons          module        client mobileButtons (re-passed to armCannon and glide)
       3   abilitiesGui           ScreenGui     hud.abilities (parent of abilitiesScreen)
       4   shortcuts              module        abilities/shortcuts (re-passed to every ability)
       5   dataStorage            module        client dataStorage (createAnimation / requestAsset)
       6   clientReplication      ModuleScript  secondary/clientReplication folder (re-passed to armCannon)
       7   abilitiesRemote        RemoteEvent   remotes.abilities (re-passed to every ability)
       8   character              Model         the local player's character (its Name finds the display folder)
       9   arm1                   Folder        bodyParts.arm1 (re-passed to armCannon)
      10   humanoid               Humanoid      (re-passed to armCannon, glide and turretRepair)
      11   humanoidRootPart       Part          (re-passed to armCannon, glide and turretRepair)
      12   mouse                  Mouse         (re-passed to armCannon and turretRepair)
      13   torso                  Part          bodyParts.torso.torso (re-passed to armCannon and glide, which ignore it)
      14   userInputService       UserInputService (re-passed to armCannon, glide and turretRepair)
      15   tweenService           TweenService  (re-passed to glide and turretRepair)
      16   debris                 Debris        (re-passed to armCannon)
      17   contextActionService   ContextActionService (re-passed to armCannon, glide and turretRepair)
      18   collectionService      CollectionService (re-passed to armCannon, glide and turretRepair)
      19   runService             RunService    (re-passed to glide and turretRepair)
      20   hitRegRemote           RemoteEvent   remotes.hitReg (re-passed to armCannon)
      21   cameraModule           module        secondary.camera (re-passed to armCannon)
      22   secondaryHud           Folder        hud.secondaryHud (re-passed to every ability)
      23   displayPlayers         Folder        ReplicatedStorage.displayPlayers
      24   stats                  Folder        PlayerGui.stats (re-passed to every ability)
      25   regularSoundEffects    Folder        (re-passed to armCannon)
      26   currentMap             Folder        hud.currentMap (re-passed to armCannon)
      27   crosshair              module        secondary/crosshair (re-passed to armCannon)
      28   localStorage           Folder        PlayerGui.localStorage (re-passed to turretRepair)
      29   abilitiesScript        ModuleScript  abilities/init (re-passed to turretRepair: createAbility)
]]
return {
	-- see the header for the meaning of every positional argument
	setTailsVariables = function(currentCamera, mobileButtons, abilitiesGui, shortcuts, dataStorage, clientReplication, abilitiesRemote, character, arm1, humanoid, humanoidRootPart, mouse, torso, userInputService, tweenService, debris, contextActionService, collectionService, runService, hitRegRemote, cameraModule, secondaryHud, displayPlayers, stats, regularSoundEffects, currentMap, crosshair, localStorage, abilitiesScript)
		local abilitiesScreen = abilitiesGui.abilitiesScreen
		local regular = abilitiesScreen.regular
		local mobile = abilitiesScreen.mobile

		-- one entry per ability: [1] = PC slot, [2] = mobile slot
		local slots = {
			armCannon = {
				regular:WaitForChild("armCannon"),
				mobile:WaitForChild("armCannon")
			},
			glide = {
				regular:WaitForChild("glide"),
				mobile:WaitForChild("glide")
			}
		}
		-- repair / repairing are requested through the "eggmanRepair" / "eggmanRepairing" assets
		local animations = {
			glide = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "tailsGlide")),
			glideUpwards = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "tailsGlideUpwards")),
			cannonIdle = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "tailsCannonIdle")),
			cannonCharge = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "tailsCannonCharge")),
			cannonShoot = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "tailsCannonShoot")),
			cannonAim = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "tailsCannonAim")),
			repair = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "eggmanRepair")),
			repairing = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "eggmanRepairing"))
		}

		-- ability slot name, cooldown value name: read by shortcuts.setAbilityCooldowns
		local cooldownList = {
			{
				"glide",
				"tailsGlideCooldown"
			},
			{
				"armCannon",
				"tailsArmCannonCooldown"
			}
		}
		local displayFolder = displayPlayers:WaitForChild(character.Name)
		local health = displayFolder:WaitForChild("health")
		local cooldowns = displayFolder:WaitForChild("cooldowns")

		local armCannonModule = require(script.armCannon)
		local glideModule = require(script.glide)
		local turretRepairModule = require(script.turretRepair)

		armCannonModule.setArmCannon(currentCamera, mobileButtons, mouse, character, humanoid, humanoidRootPart, userInputService, contextActionService, collectionService, debris, stats, displayFolder, cooldowns, abilitiesRemote, slots, animations, arm1, torso, secondaryHud, cameraModule, shortcuts, clientReplication, regularSoundEffects, currentMap, crosshair, dataStorage, hitRegRemote)
		glideModule.setGlide(stats, mobileButtons, character, humanoid, humanoidRootPart, dataStorage, userInputService, tweenService, contextActionService, runService, displayFolder, health, cooldowns, abilitiesRemote, slots, animations, secondaryHud, torso, shortcuts)
		turretRepairModule.turretRepair(mouse, stats, health, character, humanoidRootPart, humanoid, contextActionService, runService, tweenService, collectionService, userInputService, localStorage, animations, slots, abilitiesRemote, secondaryHud, dataStorage, shortcuts, abilitiesScript)

		-- the cooldown icons on the slots count down from the values in the cooldowns folder
		shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script, nil)
	end
}
