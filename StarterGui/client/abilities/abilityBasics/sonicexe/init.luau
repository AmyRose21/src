--[[
    SONIC.EXE · KIT WIRING  (client side)

    Runs once when the local player morphs into Sonic.exe: abilityBasics/init.luau
    calls setSonicExeVariables with the framework objects. This module builds the
    tables every EXE ability shares (HUD slots, animations, cooldown list), requires
    the six ability modules, hands each one the objects it needs and finally
    registers the cooldown icons through the shortcuts module.

    setSonicExeVariables(...) arguments (verified at runtime, not from the old dictionary):
      cameraModule          module        secondary.camera (only re-passed to spindash)
      mobileButtons         module        client mobileButtons
      screenEffects         module        clientReplication.screenEffects
      enviromentModule      module        client enviroment
      currentCamera         Camera        workspace.CurrentCamera (not used here)
      abilitiesGui          ScreenGui     hud.abilities (parent of abilitiesScreen)
      abilitiesScript       ModuleScript  the abilities module itself (script)
      shortcuts             module        abilities/shortcuts
      dataStorage           module        client dataStorage
      hitRegRemote          RemoteEvent   remotes.hitReg (only re-passed to spindash)
      actionsRemote         RemoteEvent   remotes.actions (not used here)
      abilitiesRemote       RemoteEvent   remotes.abilities
      hitboxes              table         { mainHitbox, secondaryHitbox } hitbox registry
      character             Model         local player's character
      humanoidRootPart      Part          character.HumanoidRootPart
      humanoid              Humanoid      character.Humanoid
      bodyParts             table         { arm1, arm2, leg1, leg2, head, torso }
      torso                 Part          bodyParts.torso.torso
      mouse                 Mouse         local player's mouse (not used here)
      debris                Debris
      userInputService      UserInputService
      tweenService          TweenService
      contextActionService  ContextActionService
      collectionService     CollectionService
      runService            RunService
      displayPlayers        Folder        ReplicatedStorage.displayPlayers
      animatorModule        module        client animator
      stats                 Folder        PlayerGui.stats (attribute store)
      secondaryHud          Folder        hud.secondaryHud
      soundEffects          Folder        soundEffects.enviromentSoundEffects
      mainSoundsCurrent     Folder        SoundService.mainSounds.current (current music / "muffled" group)
      lighting              Lighting
      localStorage          Folder        PlayerGui.localStorage
      playerGui             PlayerGui
]]
local sonicExe = {}

function sonicExe.setSonicExeVariables(cameraModule, mobileButtons, screenEffects, enviromentModule, currentCamera, abilitiesGui, abilitiesScript, shortcuts, dataStorage, hitRegRemote, actionsRemote, abilitiesRemote, hitboxes, character, humanoidRootPart, humanoid, bodyParts, torso, mouse, debris, userInputService, tweenService, contextActionService, collectionService, runService, displayPlayers, animatorModule, stats, secondaryHud, soundEffects, mainSoundsCurrent, lighting, localStorage, playerGui)
	local abilitiesScreen = abilitiesGui.abilitiesScreen
	local regular = abilitiesScreen.regular
	local mobile = abilitiesScreen.mobile

	-- one entry per ability: [1] = PC slot, [2] = mobile slot
	local slots = {
		attack = { regular:WaitForChild("attack"), mobile:WaitForChild("attack") },
		invisibility = { regular:WaitForChild("invisibility"), mobile:WaitForChild("invisibility") },
		chargeChoke = { regular:WaitForChild("chargeChoke"), mobile:WaitForChild("chargeChoke") },
		decoy = { regular:WaitForChild("decoy"), mobile:WaitForChild("decoy") },
		teleport = { regular:WaitForChild("teleport"), mobile:WaitForChild("teleport") },
		spindash = { regular:WaitForChild("spindash"), mobile:WaitForChild("spindash") }
	}

	-- the abilities that play an animation (invisibility and decoy have none)
	local animations = {
		attack = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "sonicExeAttack")),
		chargeChoke = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "sonicExeChargeChoke")),
		teleport = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "sonicExeTeleport")),
		spindash = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "sonicExeSpindash"))
	}

	-- ability slot name, cooldown value name: read by shortcuts.setAbilityCooldowns
	local cooldownList = {
		{ "attack", "sonicExeAttackCooldown" },
		{ "invisibility", "sonicExeInvisibilityCooldown" },
		{ "chargeChoke", "sonicExeChargeChokeCooldown" },
		{ "decoy", "sonicExeDecoyCooldown" },
		{ "teleport", "sonicExeTeleportCooldown" },
		{ "spindash", "sonicExeSpindashCooldown" }
	}

	local displayFolder = displayPlayers:WaitForChild(character.Name)
	local cooldowns = displayFolder:WaitForChild("cooldowns")

	local attackModule = require(script.attack)
	local chargeChokeModule = require(script.chargeChoke)
	local invisibilityModule = require(script.invisibility)
	local decoyModule = require(script.decoy)
	local teleportModule = require(script.teleport)
	local spindashModule = require(script.spindash)

	attackModule.setAttack(torso, character, humanoid, humanoidRootPart, collectionService, runService, stats, cooldowns, abilitiesRemote, slots, animations, hitboxes, shortcuts, animatorModule, bodyParts)
	chargeChokeModule.setChargeChoke(character, collectionService, cooldowns, abilitiesRemote, slots, animations, shortcuts)
	invisibilityModule.setInvisibility(character, humanoidRootPart, tweenService, collectionService, cooldowns, displayFolder, abilitiesRemote, slots, screenEffects, enviromentModule, mainSoundsCurrent, soundEffects, shortcuts, lighting)
	decoyModule.setDecoy(character, collectionService, cooldowns, abilitiesRemote, slots, shortcuts)
	teleportModule.setTeleport(character, torso, humanoid, humanoidRootPart, userInputService, collectionService, contextActionService, stats, cooldowns, animations, slots, abilitiesRemote, abilitiesScript, dataStorage, shortcuts, secondaryHud, localStorage, playerGui, attackModule)
	spindashModule.setSpindash(character, humanoid, humanoidRootPart, bodyParts, dataStorage, mobileButtons, debris, animations, slots, tweenService, userInputService, runService, contextActionService, collectionService, stats, cameraModule, shortcuts, screenEffects, cooldowns, abilitiesRemote, hitRegRemote, secondaryHud)

	-- the cooldown icons on the slots count down from the values in the cooldowns folder
	shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script, nil)
end

return sonicExe
