--[[
    SHADOW · KIT WIRING  (client side)

    Runs once when the local player morphs into Shadow (or Lilac, which the router
    maps onto Shadow's kit): abilityBasics/init.luau calls setShadowVariables with
    the framework objects. This module builds the tables both Shadow abilities
    share (HUD slots, animations, cooldown list), requires the two ability modules
    (boost, homingAttack), hands each one the objects it needs and finally
    registers the cooldown icons through the shortcuts module.

    The decompiled file carried a Spanish "DICCIONARIO NIVEL 3: SHADOW" comment that
    assigned other roles to the positional parameters (for example it called the
    second one the character). It does not match the real call site and was
    replaced by the table below.

    setShadowVariables(...) arguments (from the real call site in abilityBasics/init.luau):
      mouse                Mouse          the local player's mouse (only forwarded to setHomingAttack)
      stats                Folder         PlayerGui.stats (attribute store)
      abilitiesGui         ScreenGui      hud.abilities (parent of abilitiesScreen)
      mobileButtons        module         client mobileButtons (createMobileButton / getJumpButton)
      camera               module         secondary/camera (look-at-mouse / shift lock helpers)
      shortcuts            module         abilities/shortcuts (setAbilityCooldowns)
      dataStorage          module         client dataStorage (createAnimation / requestAsset)
      abilitiesRemote      RemoteEvent    remotes.abilities
      currentCamera        Camera         workspace.CurrentCamera (only forwarded to setHomingAttack, which ignores it)
      debris               Debris
      userInputService     UserInputService
      runService           RunService
      contextActionService ContextActionService
      collectionService    CollectionService
      tweenService         TweenService
      character            Model          the local player's character (its Name finds the display folder)
      humanoidRootPart     Part           character.HumanoidRootPart
      humanoid             Humanoid       character.Humanoid
      _                    table          { mainHitbox, secondaryHitbox } hitbox registry (not used here)
      bodyParts            table          { arm1, arm2, leg1, leg2, head, torso } body folders (only forwarded to setBoost, which ignores it)
      _                    Part           the torso part (not used here)
      displayPlayers       Folder         ReplicatedStorage.displayPlayers
      _                    Folder         particles storage (not used here)
      secondaryHud         Folder         hud.secondaryHud
      localStorage         Folder         PlayerGui.localStorage (only forwarded to setHomingAttack, which ignores it)
      regularSoundEffects  Folder         sound effects (only forwarded to setHomingAttack, which ignores it)
      clientReplication    ModuleScript   secondary/clientReplication (setBoost requires its shortcuts child)
]]
return {
	-- see the header for the meaning of every positional argument
	setShadowVariables = function(mouse, stats, abilitiesGui, mobileButtons, camera, shortcuts, dataStorage, abilitiesRemote, currentCamera, debris, userInputService, runService, contextActionService, collectionService, tweenService, character, humanoidRootPart, humanoid, _, bodyParts, _, displayPlayers, _, secondaryHud, localStorage, regularSoundEffects, clientReplication)
		local abilitiesScreen = abilitiesGui.abilitiesScreen
		local regular = abilitiesScreen.regular
		local mobile = abilitiesScreen.mobile

		-- one entry per ability: [1] = PC slot, [2] = mobile slot
		local slots = {
			boost = { regular:WaitForChild("boost"), mobile:WaitForChild("boost") },
			homingAttack = { regular:WaitForChild("homingAttack"), mobile:WaitForChild("homingAttack") }
		}

		-- the homing attack animation is the Sonic.exe spindash one (kept as in the original)
		local animations = {
			homingAttack = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "sonicExeSpindash")),
			homingAttackStartUp = dataStorage.createAnimation(dataStorage.requestAsset("animations", "shadow", "jump", 1)),
			boostAttackStartUp = dataStorage.createAnimation(dataStorage.requestAsset("animations", "shadow", "jump", 1)),
			boost = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "shadowBoost")),
			boostLanding = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "shadowBoostLanding")),
			boostLanded = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "shadowBoostLanded"))
		}

		-- ability slot name, cooldown value name: read by shortcuts.setAbilityCooldowns
		local cooldownList = {
			{ "boost", "shadowBoostCooldown" },
			{ "homingAttack", "shadowHomingAttackCooldown" }
		}

		local displayFolder = displayPlayers:WaitForChild(character.Name)
		local health = displayFolder:WaitForChild("health")
		local cooldowns = displayFolder:WaitForChild("cooldowns")

		local boostModule = require(script.boost)
		local homingAttackModule = require(script.homingAttack)

		boostModule.setBoost(character, bodyParts, humanoid, humanoidRootPart, runService, collectionService, userInputService, contextActionService, mobileButtons, dataStorage, shortcuts, stats, cooldowns, slots, animations, abilitiesRemote, secondaryHud, clientReplication)
		homingAttackModule.setHomingAttack(mouse, currentCamera, character, humanoidRootPart, humanoid, stats, slots, animations, dataStorage, mobileButtons, camera, shortcuts, debris, userInputService, tweenService, runService, collectionService, contextActionService, cooldowns, displayFolder, health, abilitiesRemote, localStorage, regularSoundEffects, secondaryHud)

		-- the cooldown icons on the slots count down from the values in the cooldowns folder
		shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script, nil)
	end
}
