--[[
    KNUCKLES · PUNCH  (client side)

    Knuckles' basic punch (the "punch" slot). abilityBasics/knuckles/init.luau calls setPunch
    once the character morphs: the punch track is linked to the torso swing sound and boosted,
    then every press that starts outside the block and the cooldown asks the server for the
    punch ("punch"), marks the slot active and syncs the arm1.hitbox hitbox to the animation.
    When the animation stops the slot is released again ("cancelPunch").

    setPunch(...) arguments (from the call in abilityBasics/knuckles/init.luau):
      arm1             Folder        bodyParts.arm1 (arm1.hitbox is the synced hitbox part)
      torso            Part          bodyParts.torso.torso (torso.swing is linked to the punch track)
      cooldowns        Folder        displayPlayers.<player>.cooldowns ("knucklesPunchCooldown")
      abilitiesRemote  RemoteEvent   remotes.abilities (FireServer "punch" / "cancelPunch")
      animations       table         animation tracks of the kit (punch)
      slots            table         { punch = { regularSlot, mobileSlot }, block = {...} }
      shortcuts        module        abilities/shortcuts
      hitboxes         table         { mainHitbox, secondaryHitbox } hitbox connection registry
]]
local punch = {}

function punch.setPunch(arm1, torso, cooldowns, abilitiesRemote, animations, slots, shortcuts, hitboxes)
	-- targets hit by the current swing, handed to shortcuts.syncHitboxes and cleared afterwards
	local hitboxTargets = {}
	shortcuts.linkSwingToAnimation(animations.punch, torso.swing)
	shortcuts.setAnimationBoost(animations.punch)

	function punch.punch(inputState)
		if inputState == Enum.UserInputState.Begin
			and slots.block[1]:GetAttribute("active") == false
			and shortcuts.checkForCooldowns(cooldowns, "knucklesPunchCooldown") == false then
			punch.callPunch()
			shortcuts.secureLocalCooldowns(cooldowns, "knucklesPunchCooldown")
		end
	end

	function punch.callPunch()
		abilitiesRemote:FireServer("punch")
		slots.punch[1]:SetAttribute("active", true)
		local stoppedConnection = nil
		-- when the swing animation ends the punch is over: tell the server and free the slot
		stoppedConnection = animations.punch.Stopped:Connect(function()
			if not animations.punch.IsPlaying then
				abilitiesRemote:FireServer("cancelPunch")
				slots.punch[1]:SetAttribute("active", false)
				shortcuts.disconnectStuff({
					stoppedConnection
				})
				animations.punch:Stop(0.2)
			end
		end)
		shortcuts.syncHitboxes(animations.punch, {
			arm1.hitbox
		}, hitboxTargets, hitboxes, false, 1.3)
		table.clear(hitboxTargets)
	end

	function punch.cancelPunch()
		animations.punch:Stop(0.2)
	end
end

return punch
