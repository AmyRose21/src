--[[
    TAILS DOLL · LAUGH  (client side)

    Laugh emote: plays the laugh track, flags the slot as active and asks the server with
    "laugh"; the server owns the emote through the "laugh" tag on the character, and the
    emote is cancelled when that tag is removed. NOTE: tailsdoll/init.luau no longer calls
    setLaugh (custom slot 1 is Mental Torture now) -- the module is still loaded so it can
    be restored.

    setLaugh(...) arguments (types follow the identical kolossos/laugh.luau setter; this
    setter is not called at runtime any more):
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
		if inputState == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "tailsdollLaughCooldown") == false then
			laugh.callLaugh()
			shortcuts.secureLocalCooldowns(cooldowns, "tailsdollLaughCooldown")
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
