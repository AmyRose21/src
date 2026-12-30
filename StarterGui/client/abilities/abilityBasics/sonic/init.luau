--[[
    SONIC · KIT WIRING  (client side)

    Runs once per morph when the local player is Sonic: abilityBasics/init.luau calls
    setSonicVariables with the objects the kit needs. This module resolves the two ability
    slots (dropDash, peelOut; PC and mobile), loads their animations, hands everything to
    the dropDash and peelOut modules and registers the cooldown icons through the shortcuts
    module. updateAbilitiesTable() exposes the slot table (no Sonic ability reads it today).

    setSonicVariables(...) arguments (from the real call site in abilityBasics/init.luau):
      character         Model         the local player's character (its Name selects the display folder)
      humanoidRootPart  Part          character.HumanoidRootPart (re-passed to setDropDash / setPeelOut)
      humanoid          Humanoid      character.Humanoid (re-passed to setDropDash / setPeelOut)
      abilitiesGui      Instance      hud.abilities (parent of abilitiesScreen)
      abilityRemote     RemoteEvent   remotes.abilities (re-passed to setDropDash / setPeelOut)
      shortcuts         module        abilities/shortcuts (setAbilityCooldowns; re-passed)
      dataStorage       module        client dataStorage (createAnimation)
      debris            Debris        only re-passed (neither ability module reads it)
      stats             Folder        PlayerGui.stats (re-passed to setDropDash / setPeelOut)
      displayPlayers    Folder        ReplicatedStorage.displayPlayers (<player>.cooldowns)

    Spanish comments of the decompiled file were translated to English.
]]
local sonic = {}

function sonic.setSonicVariables(character, humanoidRootPart, humanoid, abilitiesGui, abilityRemote, shortcuts, dataStorage, debris, stats, displayPlayers)
	local abilitiesScreen = abilitiesGui.abilitiesScreen
	local regular = abilitiesScreen.regular
	local mobile = abilitiesScreen.mobile

	-- one entry per ability: [1] = PC slot, [2] = mobile slot
	local abilitiesUI = {
		dropDash = { regular:WaitForChild("dropDash"), mobile:WaitForChild("dropDash") },
		peelOut = { regular:WaitForChild("peelOut"), mobile:WaitForChild("peelOut") } -- newly added
	}

	-- ability slot name, cooldown value name: read by shortcuts.setAbilityCooldowns
	local cooldownsConfig = {
		{ "dropDash", "sonicDropDashCooldown" },
		{ "peelOut", "sonicPeelOutCooldown" }
	}

	local animations = {
		dropDash = dataStorage.createAnimation(79108798189399),
		peelOutRun = dataStorage.createAnimation(118502482099031) -- newly added: running animation
	}

	function sonic.updateAbilitiesTable()
		return abilitiesUI
	end

	local displayFolder = displayPlayers:WaitForChild(character.Name)
	local cooldownsFolder = displayFolder:WaitForChild("cooldowns")

	local dropDashModule = require(script:WaitForChild("dropDash"))
	local peelOutModule = require(script:WaitForChild("peelOut"))

	-- start the abilities
	dropDashModule.setDropDash(character, humanoidRootPart, humanoid, cooldownsFolder, abilityRemote, abilitiesUI, animations, shortcuts, debris, stats)
	peelOutModule.setPeelOut(character, humanoidRootPart, humanoid, cooldownsFolder, abilityRemote, abilitiesUI, animations, shortcuts, debris, stats)

	shortcuts.setAbilityCooldowns(displayFolder, cooldownsFolder, abilitiesUI, cooldownsConfig, script, nil)
end

return sonic
