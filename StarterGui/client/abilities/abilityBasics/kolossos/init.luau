--[[
    KOLOSSOS · KIT WIRING  (client side)

    Builds the kolossos ability slots, animation tracks and cooldown list, hands them to
    the six ability modules (attack, laugh, grab, charge, block, indicator) and finally
    registers the cooldown icons. Runs once when abilityBasics/init.luau routes the
    "kolossos" character here through setAbilities.

    setKolossosVariables(...) arguments (verified at runtime, not from the old dictionary):
      mobileButtons        module       mobileButtons module (not used here)
      screenEffects         module       clientReplication.screenEffects (createImage / shakeScreen)
      enviroment           module       enviroment module (not used here)
      camera               Camera       workspace.CurrentCamera (not used here)
      abilitiesGui         ScreenGui    hud.abilities (.abilitiesScreen.regular / .mobile hold the slots)
      shortcuts            module       abilities/shortcuts (setAbilityCooldowns)
      dataStorage          module       dataStorage (createAnimation / requestAsset)
      hitRegRemote         RemoteEvent  remotes.hitReg (not used here)
      actionsRemote        RemoteEvent  remotes.actions (not used here)
      abilitiesRemote      RemoteEvent  remotes.abilities (FireServer)
      hitboxes             table        { mainHitbox, secondaryHitbox } (syncHitboxes bookkeeping)
      character            Model        the local player's character
      rootPart             Part         HumanoidRootPart
      humanoid             Humanoid     the character's Humanoid
      body                 table        { arm1, arm2, head, leg1, leg2, torso } body folders
      torso                Part         body.torso.torso
      mouse                Mouse        the local mouse
      debris               Debris       Debris service
      userInputService     UserInputService
      tweenService         TweenService
      contextActionService ContextActionService
      collectionService    CollectionService
      runService           RunService
      displayPlayers       Folder       ReplicatedStorage.displayPlayers
      animator             module       animator module (jumping / landing animations)
      stats                Folder       PlayerGui.stats (canMove / canJump ... attributes)
      secondaryHud         Folder       hud.secondaryHud
      soundEffects         Folder       PlayerGui.soundEffects
      hud                  Folder       hud
      lighting             Lighting
      playerGui            PlayerGui
      clientReplication    ModuleScript client.secondary.clientReplication (its shortcuts submodule)
]]
return {
	setKolossosVariables = function(mobileButtons, screenEffects, enviroment, camera, abilitiesGui, shortcuts, dataStorage, hitRegRemote, actionsRemote, abilitiesRemote, hitboxes, character, rootPart, humanoid, body, torso, mouse, debris, userInputService, tweenService, contextActionService, collectionService, runService, displayPlayers, animator, stats, secondaryHud, soundEffects, hud, lighting, playerGui, clientReplication)
		local abilitiesScreen = abilitiesGui.abilitiesScreen
		local regular = abilitiesScreen.regular
		local mobile = abilitiesScreen.mobile
		-- ability slots: [1] = PC button, [2] = mobile button
		local slots = {
			attack = {
				regular:WaitForChild("attack"),
				mobile:WaitForChild("attack")
			},
			laugh = {
				regular:WaitForChild("laugh"),
				mobile:WaitForChild("laugh")
			},
			grab = {
				regular:WaitForChild("grab"),
				mobile:WaitForChild("grab")
			},
			charge = {
				regular:WaitForChild("charge"),
				mobile:WaitForChild("charge")
			},
			block = {
				regular:WaitForChild("block"),
				mobile:WaitForChild("block")
			},
			indicator = {
				regular:WaitForChild("indicator"),
				mobile:WaitForChild("indicator")
			}
		}
		-- one animation track per ability (the grab punch has an Eggman variant)
		local animations = {
			attack = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "sonicExeAttack")),
			grab = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosGrab")),
			grabPunch = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosGrabPunch")),
			grabPunchEggman = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosEggmanGrabPunch")),
			grabbing = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosGrabbing")),
			grabbingEggman = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosEggmanGrabbing")),
			laugh = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "sonicExeLaugh")),
			block = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosBlock")),
			blockUsed = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosBlockUsed")),
			charge = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosCharge")),
			chargeHit = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosChargeHit")),
			stop = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "kolossosStop")),
			revertedGrapple = dataStorage.createAnimation(81703098607107)
		}
		-- slot name + cooldown value that drives its icon countdown
		local cooldownList = {
			{
				"attack",
				"kolossosAttackCooldown"
			},
			{
				"laugh",
				"kolossosLaughCooldown"
			},
			{
				"grab",
				"kolossosGrabCooldown"
			},
			{
				"charge",
				"kolossosChargeCooldown"
			},
			{
				"block",
				"kolossosBlockCooldown"
			},
			{
				"indicator",
				"kolossosIndicatorCooldown"
			}
		}
		-- the scoreboard folder of the local player holds the live cooldown values
		local playerFolder = displayPlayers:WaitForChild(character.Name)
		local cooldowns = playerFolder:WaitForChild("cooldowns")

		local attack = require(script.attack)
		local laugh = require(script.laugh)
		local grab = require(script.grab)
		local charge = require(script.charge)
		local block = require(script.block)
		local indicator = require(script.indicator)

		attack.setAttack(torso, character, humanoid, rootPart, collectionService, runService, stats, cooldowns, abilitiesRemote, slots, animations, hitboxes, shortcuts, animator, body)
		laugh.setLaugh(character, collectionService, cooldowns, abilitiesRemote, slots, animations, shortcuts)
		grab.setGrab(secondaryHud, torso, mouse, character, rootPart, humanoid, tweenService, runService, userInputService, contextActionService, collectionService, slots, animations, stats, cooldowns, abilitiesRemote, hitRegRemote, body, shortcuts, mobileButtons, hitboxes)
		charge.setCharge(character, rootPart, stats, cooldowns, abilitiesRemote, slots, animations, debris, runService, collectionService, screenEffects, shortcuts, body, hitRegRemote, playerGui, clientReplication)
		block.setBlock(character, rootPart, shortcuts, stats, playerFolder, cooldowns, abilitiesRemote, slots, animations, collectionService, debris)
		indicator.setIndicator(character, lighting, tweenService, collectionService, slots, abilitiesRemote, screenEffects, shortcuts, enviroment, cooldowns, stats, soundEffects, hud, secondaryHud)
		shortcuts.setAbilityCooldowns(playerFolder, cooldowns, slots, cooldownList, script, nil)
	end
}
