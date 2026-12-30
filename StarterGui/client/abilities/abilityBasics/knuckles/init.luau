--[[
    KNUCKLES · KIT WIRING  (client side)

    Runs once when the local player morphs into Knuckles: abilityBasics/init.luau calls
    setKnucklesVariables with the framework objects. This module builds the tables both
    abilities share (HUD slots, animations, cooldown list), requires the two ability modules,
    hands each one the objects it needs and finally registers the cooldown icons through the
    shortcuts module.

    setKnucklesVariables(...) arguments (from the call in abilityBasics/init.luau):
      abilitiesGui        ScreenGui         hud.abilities (parent of abilitiesScreen)
      shortcuts           module            abilities/shortcuts
      character           Model             the local player's character
      dataStorage         module            client dataStorage (createAnimation / requestAsset)
      abilitiesRemote     RemoteEvent       remotes.abilities
      hitboxes            table             { mainHitbox, secondaryHitbox } hitbox registry (only re-passed to punch)
      arm1                Folder            bodyParts.arm1 (only re-passed to punch)
      torsoFolder         Folder            bodyParts.torso (not used)
      torso               Part              bodyParts.torso.torso
      collectionService   CollectionService (only re-passed to block)
      displayPlayers      Folder            ReplicatedStorage.displayPlayers
]]
return {
	-- see the header for the meaning of every positional argument
	setKnucklesVariables = function(abilitiesGui, shortcuts, character, dataStorage, abilitiesRemote, hitboxes, arm1, _, torso, collectionService, displayPlayers)
		local abilitiesScreen = abilitiesGui.abilitiesScreen
		local regular = abilitiesScreen.regular
		local mobile = abilitiesScreen.mobile

		-- one entry per ability: [1] = PC slot, [2] = mobile slot
		local slots = {
			punch = {
				regular:WaitForChild("punch"),
				mobile:WaitForChild("punch")
			},
			block = {
				regular:WaitForChild("block"),
				mobile:WaitForChild("block")
			}
		}
		local animations = {
			punch = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "knucklesPunch")),
			block = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "knucklesBlock")),
			blockUsed = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "knucklesBlockUsed"))
		}

		-- ability slot name, cooldown value name: read by shortcuts.setAbilityCooldowns
		local cooldownList = {
			{
				"punch",
				"knucklesPunchCooldown"
			},
			{
				"block",
				"knucklesBlockCooldown"
			}
		}
		local displayFolder = displayPlayers:WaitForChild(character.Name)
		local cooldowns = displayFolder:WaitForChild("cooldowns")

		local punchModule = require(script.punch)
		local blockModule = require(script.block)

		punchModule.setPunch(arm1, torso, cooldowns, abilitiesRemote, animations, slots, shortcuts, hitboxes)
		blockModule.setBlock(character, torso, collectionService, cooldowns, abilitiesRemote, slots, animations, shortcuts)

		-- the cooldown icons on the slots count down from the values in the cooldowns folder
		shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script, nil)
	end
}
