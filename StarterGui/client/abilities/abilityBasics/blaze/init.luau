--[[
    BLAZE THE CAT · KIT WIRING  (client side)

    Runs once when the local player morphs into Blaze: abilityBasics/init.luau calls
    setBlazeVariables with the framework objects. This module builds the tables both
    abilities share (HUD slots, animations, cooldown list), requires the fireTornado and
    heatWave modules, hands each one the objects it needs and finally registers the
    cooldown icons through the shortcuts module.

    setBlazeVariables(...) arguments (from the real call site in abilityBasics/init.luau;
    the decompiled header dictionary of this file was stale and is not used):
      mouse                 Mouse              local player's mouse (only re-passed to heatWave)
      currentCamera         Camera             Workspace.CurrentCamera (only re-passed to fireTornado, unused there)
      character             Model              the local player's character
      humanoid              Humanoid           character.Humanoid
      humanoidRootPart      Part               character.HumanoidRootPart
      stats                 Folder             PlayerGui.stats (attribute store)
      contextActionService  ContextActionService (only re-passed to heatWave)
      userInputService      UserInputService   (only re-passed to heatWave)
      tweenService          TweenService       (only re-passed to fireTornado, unused there)
      runService            RunService         (RenderStepped loops)
      debris                Debris             (fireTornado boost lifetime)
      collectionService     CollectionService
      displayPlayers        Folder             ReplicatedStorage.displayPlayers
      abilitiesGui          ScreenGui          hud.abilities (parent of abilitiesScreen)
      abilitiesRemote       RemoteEvent        remotes.abilities
      dataStorage           module             client dataStorage (createAnimation / requestAsset)
      shortcuts             module             abilities/shortcuts (setAbilityCooldowns)
      _                     table              { mainHitbox, secondaryHitbox } hitbox registry (not used here)
      _                     module             clientReplication.screenEffects (not used here)
      _                     module             client mobileButtons (not used here)
      camera                module             client camera module (heatWave look-at / shift lock)
      secondaryHud          Folder             hud.secondaryHud (heatWave bind / hint)
      hitRegRemote          RemoteEvent        remotes.hitReg (fireTornado hit reports)
      clientReplication     ModuleScript       secondary/clientReplication folder (heatWave screen shake)
      localStorage          Folder             PlayerGui.localStorage (heatWave)
]]
return {
	-- see the header for the meaning of every positional argument
	setBlazeVariables = function(mouse, currentCamera, character, humanoid, humanoidRootPart, stats, contextActionService, userInputService, tweenService, runService, debris, collectionService, displayPlayers, abilitiesGui, abilitiesRemote, dataStorage, shortcuts, _, _, _, camera, secondaryHud, hitRegRemote, clientReplication, localStorage)
		local abilitiesScreen = abilitiesGui.abilitiesScreen
		local regular = abilitiesScreen.regular
		local mobile = abilitiesScreen.mobile

		-- one entry per ability: [1] = PC slot, [2] = mobile slot
		local slots = {
			fireTornado = { regular:WaitForChild("fireTornado"), mobile:WaitForChild("fireTornado") },
			heatWave = { regular:WaitForChild("heatWave"), mobile:WaitForChild("heatWave") }
		}

		-- the abilities that play an animation
		local animations = {
			fireTornado = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "blazeFireTornado")),
			fireTornadoCharge = dataStorage.createAnimation(
					dataStorage.requestAsset("abilityAnimations", "blazeFireTornadoCharge")
				),
			heatWave = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "blazeHeatWave"))
		}

		-- ability slot name, cooldown value name: read by shortcuts.setAbilityCooldowns
		local cooldownList = {
			{ "fireTornado", "blazeFireTornadoCooldown" },
			{ "heatWave", "blazeHeatWaveCooldown" }
		}

		local displayFolder = displayPlayers:WaitForChild(character.Name)
		local cooldowns = displayFolder:WaitForChild("cooldowns")

		local fireTornadoModule = require(script.fireTornado)
		local heatWaveModule = require(script.heatWave)

		fireTornadoModule.setFireTornado(
			currentCamera, character, humanoid, humanoidRootPart, cooldowns, stats, tweenService, runService,
			debris, collectionService, slots, abilitiesRemote, animations, shortcuts, hitRegRemote
		)
		heatWaveModule.setHeatWave(
			localStorage, mouse, displayFolder, cooldowns, stats, character, humanoidRootPart, humanoid,
			animations, slots, abilitiesRemote, shortcuts, camera, clientReplication, collectionService, runService,
			contextActionService, userInputService, secondaryHud, dataStorage
		)

		-- the cooldown icons on the slots count down from the values in the cooldowns folder
		shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script, nil)
	end
}
