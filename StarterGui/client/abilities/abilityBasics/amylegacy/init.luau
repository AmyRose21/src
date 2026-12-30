--[[
    AMY LEGACY (TD 1.0) · NATIVE WIRING  (client side)

    Runs once when the local player morphs into legacy Amy: abilityBasics/init.luau calls
    setLegacyVariables with the framework objects. This module only wires the HUD cooldowns;
    both abilities reuse Amy's already proven ability modules with Legacy's own tables.

    Design notes (translated from the original Spanish header):
    Exclusive hammer strike (F) + the AMY SPEED (C) inherited from Amy (at the owner's
    request). No spin (E) and no throw (Q): the latter is not designed yet.
    The strike REUSES Amy's proven module (the shared hammerAttack.luau): same hitbox
    (arm1.hammer.hammerHitbox, equipped automatically by the server through the 3.5 Legacy
    branch), same markers (boost / end), same damage and validation. The boost also reuses
    Amy's module (the shared amyBoost.luau): identical music, impulse, iframes and cooldown;
    the server gate already includes amylegacy (amy.luau L645). Only the tables change:
      * Buttons: amylegacy has F (hammerAttack) and C (amyBoost); the dispatcher does not
        create the others. Spin / throw are stubs pointing at the F button itself, because
        the shared module queries them in its anti-overlap guard (hammerAttack.luau L28) --
        this turns the guard into an anti-mash guard instead of a crash.
      * Animation: requestAsset("abilityAnimations", "amyHammerAttack"). The dataStorage
        interception (tag amylegacy + slot amylegacyHammerAttack ~= 0) returns ITS OWN
        animation (already with the id 116435160993543 of "hammer attack animation 1.0").

    setLegacyVariables(...) arguments (from the call in abilityBasics/init.luau -- the old
    header dictionary did not match the call site, the roles below do):
      pos  name              type          role
       1   currentCamera     Camera        (not used)
       2   mouse             Mouse         (not used)
       3   abilitiesScript   ModuleScript  abilities/init (not used)
       4   abilitiesGui      ScreenGui     hud.abilities (parent of abilitiesScreen)
       5   mobileButtons     module        client mobileButtons (not used)
       6   shortcuts         module        abilities/shortcuts (setAbilityCooldowns)
       7   dataStorage       module        client dataStorage (createAnimation / requestAsset)
       8   screenEffects     module        (not used)
       9   abilitiesRemote   RemoteEvent   remotes.abilities (re-passed to both ability modules)
      10   stats             Folder        PlayerGui.stats (re-passed to amyBoost)
      11   character         Model         the local player's character (its Name finds the display folder)
      12   humanoid          Humanoid      (re-passed to amyBoost)
      13   humanoidRootPart  Part          (re-passed to amyBoost)
      14   hitboxes          table         { mainHitbox, secondaryHitbox } hitbox registry (re-passed to hammerAttack)
      15   arm1              Folder        bodyParts.arm1 (re-passed to hammerAttack)
      16   torsoFolder       Folder        bodyParts.torso (not used)
      17   torso             Part          bodyParts.torso.torso (re-passed to hammerAttack)
      18   displayPlayers    Folder        ReplicatedStorage.displayPlayers
      19   cameraModule      module        secondary.camera (not used)
      20   debris            Debris        (re-passed to amyBoost)
      21   runService        RunService    (not used)
      22   contextActionService           ContextActionService (not used)
      23   userInputService  UserInputService (not used)
      24   collectionService CollectionService (not used)
      25   secondaryHud      Folder        hud.secondaryHud (not used)
      26   currentMap        Folder        hud.currentMap (not used)
      27   particlesStorage  Folder        (not used)
      28   crosshair         module        secondary/crosshair (not used)
]]
local amyLegacy = {}

function amyLegacy.setLegacyVariables(_, _, _, abilitiesGui, _, shortcuts, dataStorage, _, abilitiesRemote, stats, character, humanoid, humanoidRootPart, hitboxes, arm1, _, torso, displayPlayers, _, debris, _, _, _, _, _, _, _, _)
	local abilitiesScreen = abilitiesGui.abilitiesScreen
	local regular = abilitiesScreen.regular
	local mobile = abilitiesScreen.mobile

	-- The REAL amylegacy buttons: the hammer strike (F) and the inherited Amy Speed (C).
	-- The dispatcher (abilities/init.luau) does NOT create spin / throw for her.
	local attackButton = { regular:WaitForChild("hammerAttack"), mobile:WaitForChild("hammerAttack") }
	local boostButton = { regular:WaitForChild("amyBoost"), mobile:WaitForChild("amyBoost") }

	-- BUTTON table for setAbilityCooldowns: that function iterates over EVERY entry of the
	-- table, so it only carries the REAL buttons.
	local cdTable = {
		hammerAttack = attackButton,
		amyBoost = boostButton,
	}

	-- Table shared by Amy's MODULES: the guard of hammerAttack queries hammerThrow / hammerSpin
	-- (buttons that do not exist for Legacy -> stub pointing at the F button itself, so the guard
	-- becomes anti-mash); amyBoost is the real button (so the HUD marks the boost as active).
	local abilitiesTable = {
		hammerAttack = attackButton,
		hammerSpin = attackButton,
		hammerThrow = attackButton,
		amyBoost = boostButton,
	}

	-- HUD cooldowns: strike + boost.
	local cooldownList = {
		{ "hammerAttack", "amyHammerAttackCooldown" },
		{ "amyBoost", "amyBoostCooldown" },
	}

	-- Strike animation: the dataStorage.requestAsset interception (tag amylegacy + slot
	-- amylegacyHammerAttack = 116435160993543) returns ITS OWN ("hammer attack animation 1.0").
	local animations = {
		hammerAttack = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "amyHammerAttack")),
	}

	local displayFolder = displayPlayers:WaitForChild(character.Name)
	local cooldowns = displayFolder:WaitForChild("cooldowns")

	-- Amy's shared modules (tested in game): they are set up with Legacy's exclusive tables.
	-- The bridges (script.hammerAttack / script.amyBoost) re-export these same tables for the
	-- native dispatcher and for the cancel path of setAbilityCooldowns.
	local hammerAttackModule = require(script.Parent.amy.hammerAttack)
	hammerAttackModule.setHammerAttack(torso, cooldowns, arm1, abilitiesTable, animations, abilitiesRemote, hitboxes, shortcuts)

	-- [INHERITED AMY SPEED] Same positions as setAmyVariables (amy/init.luau): character,
	-- humanoidRootPart, humanoid, button table, stats, cooldowns, remote, animations,
	-- shortcuts and the Debris service (the original comment called the last one
	-- "inputService"; position 20 of the call site is debris). The module handles the music,
	-- the impulse and the iframes; the server (amy.luau amyBoost, gate L645) already accepts amylegacy.
	local amyBoostModule = require(script.Parent.amy.amyBoost)
	amyBoostModule.setAmyBoost(character, humanoidRootPart, humanoid, abilitiesTable, stats, cooldowns, abilitiesRemote, animations, shortcuts, debris)

	-- HUD cooldown wiring for the real buttons (same mechanism as setAmyVariables).
	-- NOTE: cdTable (real buttons only), not abilitiesTable (which carries the stubs).
	shortcuts.setAbilityCooldowns(displayFolder, cooldowns, cdTable, cooldownList, script, nil)
end

return amyLegacy
