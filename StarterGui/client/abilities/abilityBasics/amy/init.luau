--[[
    AMY ROSE · KIT WIRING  (client side)

    Entry point of Amy's survivor kit. abilityBasics/init.luau calls setAmyVariables once the
    character is tagged "morphed": the function builds the slot table (regular + mobile button of
    every ability), loads the animation tracks through dataStorage, wires the ability modules
    (hammerAttack, hammerThrow, hammerSpin, roll, amyBoost) and registers the cooldown icons.
    hammerThrow receives the widest argument set because it rebuilds the whole HUD when Amy
    loses or picks her hammer back up.

    setAmyVariables(...) arguments (verified at runtime):
      camera                Camera       workspace.CurrentCamera (only forwarded to hammerThrow)
      mouse                 Mouse        LocalPlayer.Mouse (forwarded to hammerThrow: aiming / throw ray)
      abilitiesModule       ModuleScript the abilities module (script); hammerThrow requires it for createAbility
      abilitiesGui          ScreenGui    hud.abilities (abilitiesScreen.regular / .mobile hold the slots)
      mobileButtons         table        mobileButtons module (createMobileButton)
      shortcuts             table        abilities/shortcuts (cooldowns, hitboxes, setAbilityCooldowns)
      dataStorage           table        dataStorage module (createAnimation / requestAsset)
      screenEffects         table        screenEffects module (not used by this kit)
      abilitiesRemote       RemoteEvent  remotes.abilities
      stats                 Folder       PlayerGui.stats
      character             Model        the local player's character
      humanoid              Humanoid
      hrp                   Part         HumanoidRootPart
      hitboxes              table        { mainHitbox, secondaryHitbox } (shared hitbox connection table)
      arm1                  Folder       character.arm1
      torsoFolder           Folder       character.torso
      torsoPart             Part         character.torso.torso
      displayPlayers        Folder       ReplicatedStorage.displayPlayers
      cameraModule          table        secondary/camera module
      debris                Debris
      runService            RunService
      contextActionService  ContextActionService
      userInputService      UserInputService
      collectionService     CollectionService
      secondaryHud          Folder       hud.secondaryHud (carries the GlobalAmyPrime attribute)
      currentMap            Folder       hud.currentMap
      particlesStorage      Folder       localStorage.particlesStorage (not used; forwarded and discarded)
      crosshair             table        secondary/crosshair module
]]
local amy = {}

function amy.setAmyVariables(camera, mouse, abilitiesModule, abilitiesGui, mobileButtons, shortcuts, dataStorage, screenEffects, abilitiesRemote, stats, character, humanoid, hrp, hitboxes, arm1, torsoFolder, torsoPart, displayPlayers, cameraModule, debris, runService, contextActionService, userInputService, collectionService, secondaryHud, currentMap, particlesStorage, crosshair)
	local abilitiesScreen = abilitiesGui.abilitiesScreen
	local regular = abilitiesScreen.regular
	local mobile = abilitiesScreen.mobile
	local slots = {
		hammerAttack = { regular:WaitForChild("hammerAttack"), mobile:WaitForChild("hammerAttack") },
		hammerSpin = { regular:WaitForChild("hammerSpin"), mobile:WaitForChild("hammerSpin") },
		hammerThrow = { regular:WaitForChild("hammerThrow"), mobile:WaitForChild("hammerThrow") },
		amyBoost = { regular:WaitForChild("amyBoost"), mobile:WaitForChild("amyBoost") }
	}

	-- Prime isolation: the boost slot only belongs to Global Amy Prime, hide it for a regular Amy
	local isPrime = secondaryHud:GetAttribute("GlobalAmyPrime") == true
	if not isPrime then
		slots.amyBoost[1].Visible = false
		slots.amyBoost[2].Visible = false
		slots.amyBoost[1]:SetAttribute("enabled", false)
	end
	local cooldownList = {
		{ "hammerAttack", "amyHammerAttackCooldown" },
		{ "hammerThrow", "amyHammerThrowCooldown" },
		{ "hammerSpin", "amyHammerSpinCooldown" },
		{ "amyBoost", "amyBoostCooldown" }
	}
	local playerCharacter = game.Players.LocalPlayer.Character
	local isSpectr = playerCharacter and playerCharacter:HasTag("amyspectr")
	local animations = {
		hammerAttack = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", isSpectr and "amySpectrHammerAttack" or "amyHammerAttack")),
		hammerSpin = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", isSpectr and "amySpectrHammerSpin" or "amyHammerSpin")),
		hammerThrow = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", isSpectr and "amySpectrHammerThrow" or "amyHammerThrow")),
		hammerThrowLoop = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "amyHammerThrowLoop")), -- Spectr is ignored here: it never uses the throw loop
		roll = dataStorage.createAnimation(isSpectr and 70734495891506 or dataStorage.requestAsset("abilityAnimations", "amyRoll")) -- direct asset id for Spectr
	}
	-- hammerThrow calls this after it rebuilt the HUD slots, so every module sees the new buttons
	function amy.updateAbilitiesTable()
		slots = {
			hammerAttack = { regular:WaitForChild("hammerAttack"), mobile:WaitForChild("hammerAttack") },
			hammerSpin = { regular:WaitForChild("hammerSpin"), mobile:WaitForChild("hammerSpin") },
			hammerThrow = { regular:WaitForChild("hammerThrow"), mobile:WaitForChild("hammerThrow") },
			amyBoost = { regular:WaitForChild("amyBoost"), mobile:WaitForChild("amyBoost") }
		}
		return slots
	end
	local displayFolder = displayPlayers:WaitForChild(character.Name)
	local cooldowns = displayFolder:WaitForChild("cooldowns")

	local hammerAttack = require(script.hammerAttack)
	local hammerThrow = require(script.hammerThrow)
	local hammerSpin = require(script.hammerSpin)
	local roll = require(script.roll)
	local amyBoost = require(script.amyBoost)

	hammerAttack.setHammerAttack(torsoPart, cooldowns, arm1, slots, animations, abilitiesRemote, hitboxes, shortcuts)
	hammerThrow.setHammerThrow(camera, mouse, abilitiesModule, abilitiesGui, character, hrp, humanoid, torsoPart, runService, contextActionService, collectionService, userInputService, stats, displayFolder, cooldowns, cameraModule, mobileButtons, shortcuts, abilitiesRemote, cooldownList, slots, animations, secondaryHud, currentMap, particlesStorage, crosshair)
	hammerSpin.setHammerSpin(hrp, humanoid, torsoFolder, stats, shortcuts, debris, animations, slots, abilitiesRemote, hitboxes, cooldowns)
	roll.setRoll(humanoid, hrp, torsoPart, runService, cooldowns, abilitiesRemote, slots, animations, shortcuts)
	amyBoost.setAmyBoost(character, hrp, humanoid, slots, stats, cooldowns, abilitiesRemote, animations, shortcuts, debris)

	shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script, nil)
end

return amy
