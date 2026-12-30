--[[
    TAILS DOLL · KIT WIRING  (client side)

    Builds the Tails Doll ability slots, animation tracks and cooldown list, hands them to
    the ability modules (attack, torture, fly, trap, slash, indicator) and finally
    registers the cooldown icons. Runs once when abilityBasics/init.luau routes the
    "tailsdoll" character here through setAbilities.

    Custom slot 1 (formerly the laugh, Q key) is now Mental Torture: the laugh module is
    still loaded (and still in the game) but no longer wired. To restore the laugh, call
    laugh.setLaugh(character, collectionService, cooldowns, abilitiesRemote, slots,
    animations, shortcuts) again and undo the "torture" entries below.

    setTailsDollVariables(...) arguments (verified at runtime, not from the old dictionary):
      camera            Camera       workspace.CurrentCamera (not used here)
      stats             Folder       PlayerGui.stats (canRun / canJump ... attributes)
      character         Model        the local player's character
      humanoid          Humanoid     the character's Humanoid
      rootPart          Part         HumanoidRootPart
      body              table        { arm1, arm2, head, leg1, leg2, torso } body folders
      torso             Part         body.torso.torso
      collectionService CollectionService
      runService        RunService
      tweenService      TweenService
      abilitiesGui      ScreenGui    hud.abilities (.abilitiesScreen.regular / .mobile hold the slots)
      displayPlayers    Folder       ReplicatedStorage.displayPlayers
      dataStorage       module       dataStorage (createAnimation / requestAsset)
      screenEffects     module       clientReplication.screenEffects (rageBorder image)
      soundEffects      Folder       PlayerGui.soundEffects
      hud               Folder       hud (muffled sound group)
      shortcuts         module       abilities/shortcuts (setAbilityCooldowns)
      animator          module       animator module (jumping / landing animations)
      abilitiesRemote   RemoteEvent  remotes.abilities (FireServer)
      hitboxes          table        { mainHitbox, secondaryHitbox } (syncHitboxes bookkeeping)
      secondaryHud      Folder       hud.secondaryHud (not used here)
      debris            Debris       Debris service
]]
return {
	setTailsDollVariables = function(camera, stats, character, humanoid, rootPart, body, torso, collectionService, runService, tweenService, abilitiesGui, displayPlayers, dataStorage, screenEffects, soundEffects, hud, shortcuts, animator, abilitiesRemote, hitboxes, secondaryHud, debris)
		local abilitiesScreen = abilitiesGui.abilitiesScreen
		local regular = abilitiesScreen.regular
		local mobile = abilitiesScreen.mobile
		-- ability slots: [1] = PC button, [2] = mobile button
		local slots = {
			attack = {
				regular:WaitForChild("attack"),
				mobile:WaitForChild("attack")
			},
			fly = {
				regular:WaitForChild("fly"),
				mobile:WaitForChild("fly")
			},
			-- custom slot 1 (formerly laugh): now Mental Torture
			torture = {
				regular:WaitForChild("torture"),
				mobile:WaitForChild("torture")
			},
			indicator = {
				regular:WaitForChild("indicator"),
				mobile:WaitForChild("indicator")
			},
			trap = {
				regular:WaitForChild("trap"),
				mobile:WaitForChild("trap")
			},
			slash = {
				regular:WaitForChild("slash"),
				mobile:WaitForChild("slash")
			}
		}
		-- one animation track per ability (the laugh track is still created for the unused module)
		local animations = {
			attack = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "sonicExeAttack")),
			laugh = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "sonicExeLaugh")),
			fly = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "tailsDollFly")),
			slash = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "tailsDollSlash"))
		}
		-- slot name + cooldown value that drives its icon countdown
		local cooldownList = {
			{
				"attack",
				"tailsdollAttackCooldown"
			},
			{
				"fly",
				"tailsdollFlyCooldown"
			},
			{
				"torture",
				"tailsdollTortureCooldown"
			},
			{
				"indicator",
				"tailsdollIndicatorCooldown"
			},
			{
				"trap",
				"tailsdollTrapCooldown"
			},
			{
				"slash",
				"tailsdollSlashCooldown"
			}
		}
		-- the scoreboard folder of the local player holds the live cooldown values
		local playerFolder = displayPlayers:WaitForChild(character.Name)
		local cooldowns = playerFolder:WaitForChild("cooldowns")

		local attack = require(script.attack)
		local _laugh = require(script.laugh)
		local torture = require(script.torture) -- custom slot 1
		local fly = require(script.fly)
		local trap = require(script.trap)
		local slash = require(script.slash)
		local indicator = require(script.indicator)

		attack.setAttack(torso, character, humanoid, rootPart, collectionService, runService, stats, cooldowns, abilitiesRemote, slots, animations, hitboxes, shortcuts, animator, body)
		-- The Q key triggers Mental Torture. To restore the laugh call
		-- laugh.setLaugh(character, collectionService, cooldowns, abilitiesRemote, slots, animations, shortcuts)
		-- and undo the "torture" changes above (laugh.luau is still in the game).
		torture.setTorture(character, rootPart, shortcuts, collectionService, cooldowns, abilitiesRemote)
		fly.setFly(camera, character, humanoid, rootPart, shortcuts, collectionService, runService, cooldowns, animations, slots, abilitiesRemote)
		trap.setTrap(character, rootPart, shortcuts, collectionService, cooldowns, abilitiesRemote)
		slash.setSlash(humanoid, rootPart, body.arm1, body.arm2, torso, cooldowns, shortcuts, animations, slots, abilitiesRemote, hitboxes, debris, runService)
		indicator.setIndicator(character, tweenService, collectionService, slots, abilitiesRemote, screenEffects, shortcuts, cooldowns, stats, soundEffects, hud, secondaryHud)
		shortcuts.setAbilityCooldowns(playerFolder, cooldowns, slots, cooldownList, script, nil)
	end
}
