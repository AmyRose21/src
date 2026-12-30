--[[
    KOLOSSOS · LAUGH  (client side)

    Laugh emote: plays the laugh track, flags the slot as active and asks the server with
    "laugh". The server owns the emote -- it tags the character "laugh"; this module only
    mirrors that tag and cancels the emote when the tag is removed. Wired by
    kolossos/init.luau.

    setLaugh(...) arguments (verified at runtime, not from the old dictionary):
      character         Model        the local player's character (the "laugh" tag is watched on it)
      collectionService CollectionService (laugh tag added / removed signals)
      cooldowns         Folder       displayPlayers.<player>.cooldowns (local cooldown values)
      abilitiesRemote   RemoteEvent  remotes.abilities (FireServer "laugh" / "cancelLaugh")
      slots             table        { laugh = { regularSlot, mobileSlot }, ... }
      animations        table        animation tracks (laugh)
      shortcuts         module       abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
]]
local laugh = {}

function laugh.setLaugh(character, collectionService, cooldowns, abilitiesRemote, slots, animations, shortcuts)
	-- Begin only: outside the cooldown
	function laugh.laugh(inputState)
		if inputState == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "kolossosLaughCooldown") == false then
			laugh.callLaugh()
			shortcuts.secureLocalCooldowns(cooldowns, "kolossosLaughCooldown")
			abilitiesRemote:FireServer("laugh")
		end
	end

	function laugh.callLaugh()
		slots.laugh[1]:SetAttribute("active", true)
		animations.laugh:Play(0.2, nil, 1.15)
	end

	function laugh.cancelLaugh()
		slots.laugh[1]:SetAttribute("active", false)
		animations.laugh:Stop(0.2)
		abilitiesRemote:FireServer("cancelLaugh")
	end

	-- mirror the server: when the character gets the "laugh" tag, wait for it to go away
	local _addedConnection = nil
	_addedConnection = collectionService:GetInstanceAddedSignal("laugh"):Connect(function(instance)
		if instance == character then
			local removedConnection = nil
			removedConnection = collectionService:GetInstanceRemovedSignal("laugh"):Connect(function(removed)
				if removed == character then
					laugh.cancelLaugh()
					shortcuts.disconnectStuff({
						removedConnection
					})
				end
			end)
		end
	end)
end

return laugh
