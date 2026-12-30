--[[
    SALLY (TRUE) · SHIELD SHARE  (client side)

    Variant of sally/shieldShare kept in the sallytrue folder (the code is the
    same). Pressing the "shieldShare" slot asks the shield module to share the
    shield with the closest target found by shield/shieldShareLoop (which sends
    "shieldShare"); the local cooldown only starts when the character is NOT
    tagged "sallytrue". A solo check disables the slot while the local player is
    the only survivor alive and nobody is downed.

    NOTE: this module is not loaded today (the router maps "sallytrue" to the
    sally kit). The Spanish comments of the original were translated to English.

    setShieldShare(...) arguments (from the real call site in sallytrue/init.luau):
      character            Model         the local player's character (tags "sallytrue" / "alive")
      collectionService    CollectionService (alive / downed tag signals)
      shieldModule         module        sallytrue/shield (callShield)
      slots                table         { shield = { regularSlot, mobileSlot }, shieldShare = {...}, ... }
      _                    RemoteEvent   remotes.abilities (unused here)
      cooldowns            Folder        displayPlayers.<player>.cooldowns (local cooldown values)
      shortcuts            module        abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
      switchShieldsModule module        sallytrue/switchShields (requestShieldType)
]]
local shieldShare = {}

function shieldShare.setShieldShare(character, collectionService, shieldModule, slots, _, cooldowns, shortcuts, switchShieldsModule)
	local aliveAddedConnection = nil
	local aliveRemovedConnection = nil
	local downedRemovedConnection = nil

	function shieldShare.shieldShare(inputState)
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "sallyShieldShareCooldown") == false then
			shieldShare.callShieldShare()
		end
	end

	function shieldShare.callShieldShare()
		local target = require(script.Parent.shield.shieldShareLoop).requestClosestTarget()
		-- the returned shield type is discarded; the call is kept as in the original
		local _ = switchShieldsModule.requestShieldType()
		if target ~= nil then
			shieldModule.callShield(target)

			-- CHANGE: only start the cooldown if NOT sallytrue
			if not character:HasTag("sallytrue") then
				shortcuts.secureLocalCooldowns(cooldowns, "sallyShieldShareCooldown")
			end
		end
	end

	function shieldShare.cancelShieldShare() end

	local function checkForSoloState()
		if collectionService:HasTag(character, "alive") then
			if #collectionService:GetTagged("alive") == 1 and #collectionService:GetTagged("downed") <= 0 then
				slots.shieldShare[1].disabled.Visible = true
				slots.shieldShare[2].disabled.Visible = true
				slots.shieldShare[1]:SetAttribute("enabled", false)
				return
			else
				slots.shieldShare[1].disabled.Visible = false
				slots.shieldShare[2].disabled.Visible = false
				slots.shieldShare[1]:SetAttribute("enabled", true)
			end
		end
	end

	-- the connections are only stored (never read); the statements stay for their side effects
	aliveAddedConnection = collectionService:GetInstanceAddedSignal("alive"):Connect(checkForSoloState)
	aliveRemovedConnection = collectionService:GetInstanceRemovedSignal("alive"):Connect(checkForSoloState)
	downedRemovedConnection = collectionService:GetInstanceRemovedSignal("downed"):Connect(checkForSoloState)
	checkForSoloState()
end

return shieldShare
