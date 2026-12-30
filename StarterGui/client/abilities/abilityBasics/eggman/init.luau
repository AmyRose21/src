--[[
    EGGMAN · KIT WIRING  (client side)

    Runs once when the local player morphs into Eggman: abilityBasics/init.luau
    calls setEggmanVariables with the framework objects. This module builds the
    tables every Eggman ability shares (HUD slots, animations, cooldown list),
    requires the three ability modules (turret, jetpack, zapper), hands each one
    the objects it needs and finally registers the cooldown icons through the
    shortcuts module.

    The decompiled file carried a Spanish "DICCIONARIO NIVEL 3: EGGMAN" comment that
    assigned other roles to the positional parameters (for example it called the
    first one the character). It does not match the real call site and was replaced
    by the table below.

    setEggmanVariables(...) arguments (from the real call site in abilityBasics/init.luau):
      currentCamera        Camera         workspace.CurrentCamera (only forwarded to setZapper)
      abilitiesScript      ModuleScript   the abilities module (abilities/init); setTurret requires it for createAbility
      mouse                Mouse          the local player's mouse (only forwarded to setTurret)
      stats                Folder         PlayerGui.stats (attribute store)
      abilitiesGui         ScreenGui      hud.abilities (parent of abilitiesScreen)
      shortcuts            module         abilities/shortcuts (setAbilityCooldowns)
      dataStorage          module         client dataStorage (createAnimation / requestAsset)
      mobileButtons        module         client mobileButtons (createMobileButton)
      abilitiesRemote      RemoteEvent    remotes.abilities
      character            Model          the local player's character (its Name finds the display folder)
      _                    Part           the torso part (not used here)
      humanoid             Humanoid       character.Humanoid
      humanoidRootPart     Part           character.HumanoidRootPart
      _                    table          { mainHitbox, secondaryHitbox } hitbox registry (not used here)
      torsoFolder          Folder         bodyParts.torso (the torso folder; only forwarded to setJetpack)
      userInputService     UserInputService
      runService           RunService
      contextActionService ContextActionService
      tweenService         TweenService
      collectionService    CollectionService
      debris               Debris
      displayPlayers       Folder         ReplicatedStorage.displayPlayers
      _                    RemoteEvent    remotes.abilities again (not used here)
      secondaryHud         Folder         hud.secondaryHud
      localStorage         Folder         PlayerGui.localStorage
      clientReplication    ModuleScript   secondary/clientReplication (its shortcuts child is required by setZapper)
      currentMap           Folder         hud.currentMap (only forwarded to setZapper)
      camera               module         secondary/camera (look-at-mouse / shift lock helpers; only forwarded to setZapper)
      crosshair            module         secondary/crosshair (only forwarded to setZapper)
]]
return {
	-- see the header for the meaning of every positional argument
	setEggmanVariables = function(currentCamera, abilitiesScript, mouse, stats, abilitiesGui, shortcuts, dataStorage, mobileButtons, abilitiesRemote, character, _, humanoid, humanoidRootPart, _, torsoFolder, userInputService, runService, contextActionService, tweenService, collectionService, debris, displayPlayers, _, secondaryHud, localStorage, clientReplication, currentMap, camera, crosshair)
		local abilitiesScreen = abilitiesGui.abilitiesScreen
		local regular = abilitiesScreen.regular
		local mobile = abilitiesScreen.mobile

		-- one entry per ability: [1] = PC slot, [2] = mobile slot
		local slots = {
			turret = { regular:WaitForChild("turret"), mobile:WaitForChild("turret") },
			jetpack = { regular:WaitForChild("jetpack"), mobile:WaitForChild("jetpack") },
			zapper = { regular:WaitForChild("zapper"), mobile:WaitForChild("zapper") }
		}

		-- the last two are loaded by asset id instead of through the asset registry
		local animations = {
			jetpack = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "eggmanJetpack")),
			jetpackCharge = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "eggmanJetpackCharge")),
			turretPlaced = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "eggmanPlaceTurret")),
			repair = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "eggmanRepair")),
			repairing = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "eggmanRepairing")),
			zapperIdle = dataStorage.createAnimation(112772141875766),
			zapper = dataStorage.createAnimation(136918620009482)
		}

		-- ability slot name, cooldown value name: read by shortcuts.setAbilityCooldowns
		local cooldownList = {
			{ "turret", "eggmanTurretCooldown" },
			{ "jetpack", "eggmanJetpackCooldown" },
			{ "zapper", "eggmanZapperCooldown" }
		}

		local displayFolder = displayPlayers:WaitForChild(character.Name)
		local health = displayFolder:WaitForChild("health")
		local cooldowns = displayFolder:WaitForChild("cooldowns")

		local turretModule = require(script.turret)
		local jetpackModule = require(script.jetpack)
		local zapperModule = require(script.zapper)

		turretModule.setTurret(mouse, character, abilitiesRemote, abilitiesScript, cooldowns, health, stats, animations, humanoid, humanoidRootPart, runService, userInputService, tweenService, contextActionService, collectionService, shortcuts, slots, secondaryHud, dataStorage, mobileButtons, localStorage)
		jetpackModule.setJetpack(humanoid, torsoFolder, humanoidRootPart, debris, contextActionService, userInputService, tweenService, runService, cooldowns, stats, abilitiesRemote, slots, animations, shortcuts, secondaryHud, displayFolder, dataStorage, mobileButtons)
		zapperModule.setZapper(currentCamera, mouse, character, humanoid, humanoidRootPart, stats, cooldowns, displayFolder, userInputService, collectionService, contextActionService, abilitiesRemote, slots, animations, shortcuts, clientReplication, currentMap, camera, mobileButtons, crosshair, secondaryHud)

		-- the cooldown icons on the slots count down from the values in the cooldowns folder
		shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script, nil)
	end
}
