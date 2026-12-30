--[[
    SILVER · SPEED RADIUS  (client side)

    Wires the "speedRadius" ability slot. Pressing it marks the PC slot active,
    plays the ability animation and asks the server for the speed radius. The
    cancel is driven by the server: it removes the "speedRadius" tag from the
    character when the effect ends, and that removal is what this module reacts to.

    setSpeedRadius(...) arguments (from the real call site in silver/init.luau):
      character         Model         the local player's character (compared with the untagged instance)
      cooldowns         Folder        displayPlayers.<player>.cooldowns (local cooldown values)
      collectionService CollectionService (GetInstanceRemovedSignal "speedRadius")
      animations        table         { speedRadius = Animation, ... } built by silver/init.luau
      slots             table         { speedRadius = { regularSlot, mobileSlot }, ... }
      abilitiesRemote   RemoteEvent   remotes.abilities (FireServer "speedRadius" / "cancelSpeedRadius")
      shortcuts         module        abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
]]
local speedRadius = {}

function speedRadius.setSpeedRadius(character, cooldowns, collectionService, animations, slots, abilitiesRemote, shortcuts)
	local removedConnection = nil

	function speedRadius.speedRadius(inputState)
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "silverSpeedRadiusCooldown") == false then
			speedRadius.callSpeedRadius()
			shortcuts.secureLocalCooldowns(cooldowns, "silverSpeedRadiusCooldown")
		end
	end

	function speedRadius.callSpeedRadius()
		slots.speedRadius[1]:SetAttribute("active", true)
		animations.speedRadius:Play(0.1, nil, 1.2)
		abilitiesRemote:FireServer("speedRadius")
	end

	function speedRadius.cancelSpeedRadius()
		slots.speedRadius[1]:SetAttribute("active", false)
		abilitiesRemote:FireServer("cancelSpeedRadius")
	end

	-- the connection is only stored (never read); the statement stays for its side effect
	removedConnection = collectionService:GetInstanceRemovedSignal("speedRadius"):Connect(function(instance)
		if instance == character then
			speedRadius.cancelSpeedRadius()
		end
	end)
end

return speedRadius
