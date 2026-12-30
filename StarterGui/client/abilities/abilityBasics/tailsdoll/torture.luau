--[[
    TAILS DOLL · MENTAL TORTURE  (client side)

    Custom slot 1 of the Tails Doll (formerly the laugh, Q key). The client only tells the
    server; the position, the victims, the arena and the shadow health are decided 100 %
    by the server (others.torture). Wired by tailsdoll/init.luau.

    setTorture(...) arguments (verified at runtime, not from the old dictionary):
      character         Model        the local player's character (not used here)
      rootPart          Part         HumanoidRootPart (not used here)
      shortcuts         module       abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
      collectionService CollectionService (not used here)
      cooldowns         Folder       displayPlayers.<player>.cooldowns (local cooldown values)
      abilitiesRemote   RemoteEvent  remotes.abilities (FireServer "torture")
]]
local torture = {}

function torture.setTorture(character, rootPart, shortcuts, collectionService, cooldowns, abilitiesRemote)
	-- Begin only: outside the cooldown
	function torture.torture(inputState)
		if inputState == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "tailsdollTortureCooldown") == false then
			torture.callTorture()
		end
	end

	function torture.callTorture()
		abilitiesRemote:FireServer("torture")
		shortcuts.secureLocalCooldowns(cooldowns, "tailsdollTortureCooldown")
	end

	function torture.cancelTorture() end
end

return torture
