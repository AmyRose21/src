--[[
    SALLY (TRUE) · KIT WIRING  (client side)

    Wiring for the "sallytrue" character, kept in step with the sally kit: it
    builds the tables every Sally ability shares (HUD slots, animation, cooldown
    list), requires the three ability modules of this folder (shield,
    shieldShare, switchShields), hands each one the objects it needs in its own
    order and finally registers the cooldown icons through the shortcuts module.

    NOTE: this module is not loaded today. abilityBasics/init.luau maps the
    "sallytrue" and "sallyspect" classes to the "sally" kit before the require, so
    they run sally/init.luau instead. The code below is kept as it was.

    setSallyVariables(...) arguments (from the call site in abilityBasics/init.luau, see sally/init.luau):
      abilitiesGui        ScreenGui     hud.abilities (parent of abilitiesScreen)
      shortcuts           module        abilities/shortcuts
      dataStorage         module        client dataStorage (ability animations)
      abilitiesRemote     RemoteEvent   remotes.abilities
      _                   table         { arm1, arm2, leg1, leg2, head, torso } (unused here)
      currentCamera       Camera        workspace.CurrentCamera (only re-passed to setShield)
      character           Model         the local player's character
      humanoid            Humanoid      character.Humanoid (only re-passed to setShield)
      humanoidRootPart    Part          character.HumanoidRootPart (re-passed to setShield / setShieldShare)
      torso               Part          bodyParts.torso.torso (only re-passed to setShield)
      runService          RunService    (only re-passed to setShield)
      collectionService   CollectionService
      localStorage        Folder        PlayerGui.localStorage (only re-passed to setShield)
      displayPlayers      Folder        ReplicatedStorage.displayPlayers
      debugMode           BoolValue     settingsDisplay.debugMode (only re-passed to setSwitchShields)
]]
return {
	setSallyVariables = function(abilitiesGui, shortcuts, dataStorage, abilitiesRemote, _, currentCamera, character, humanoid, humanoidRootPart, torso, runService, collectionService, localStorage, displayPlayers, debugMode)
		local abilitiesScreen = abilitiesGui.abilitiesScreen
		local regular = abilitiesScreen.regular
		local mobile = abilitiesScreen.mobile

		-- one entry per ability: [1] = PC slot, [2] = mobile slot
		local slots = {
			shield = {
				regular:WaitForChild("shield"),
				mobile:WaitForChild("shield")
			},
			shieldShare = {
				regular:WaitForChild("shieldShare"),
				mobile:WaitForChild("shieldShare")
			},
			switchShields = {
				regular:WaitForChild("switchShields"),
				mobile:WaitForChild("switchShields")
			}
		}
		local animations = {
			shield = dataStorage.createAnimation(dataStorage.requestAsset("abilityAnimations", "sallyShield"))
		}
		-- ability slot name, cooldown value name: read by shortcuts.setAbilityCooldowns
		local cooldownList = {
			{
				"shield",
				"sallyShieldCooldown"
			},
			{
				"shieldShare",
				"sallyShieldShareCooldown"
			},
			{
				"switchShields",
				"sallySwitchShieldsCooldown"
			}
		}
		local displayFolder = displayPlayers:WaitForChild(character.Name)
		local cooldowns = displayFolder:WaitForChild("cooldowns")

		local shieldModule = require(script.shield)
		local shieldShareModule = require(script.shieldShare)
		local switchShieldsModule = require(script.switchShields)

		shieldModule.setShield(currentCamera, character, torso, humanoid, humanoidRootPart, collectionService, runService, displayFolder, displayPlayers, cooldowns, localStorage, slots, animations, abilitiesRemote, shortcuts, switchShieldsModule)
		shieldShareModule.setShieldShare(character, collectionService, shieldModule, slots, abilitiesRemote, cooldowns, shortcuts, switchShieldsModule)
		switchShieldsModule.setSwitchShields(slots, debugMode)

		-- the cooldown icons on the slots count down from the values in the cooldowns folder
		shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script, nil)
	end
}
