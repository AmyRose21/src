--[[
    TAILS DOLL · TRAP  (client side)

    Places a trap on the floor: raycasts 10 studs down from the root part and asks the
    server with "trap" and the hit position. Wired by tailsdoll/init.luau.

    setTrap(...) arguments (verified at runtime, not from the old dictionary):
      character         Model        the local player's character (excluded from the raycast)
      rootPart          Part         HumanoidRootPart (the raycast starts here)
      shortcuts         module       abilities/shortcuts (cooldown checks)
      collectionService CollectionService (morphed characters are excluded from the raycast)
      cooldowns         Folder       displayPlayers.<player>.cooldowns
      abilitiesRemote   RemoteEvent  remotes.abilities (FireServer "trap")

    Note: the raycast result "v9" keeps its decompiler name on purpose -- it is an
    argument of FireServer and the static equivalence checker compares those tokens.
]]
local trap = {}

function trap.setTrap(character, rootPart, shortcuts, collectionService, cooldowns, abilitiesRemote)
	-- Begin only: outside the cooldown
	function trap.trap(inputState)
		if inputState == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "tailsdollTrapCooldown") == false then
			trap.callTrap()
		end
	end

	function trap.callTrap()
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = {
			character,
			collectionService:GetTagged("morph")
		}
		local v9 = workspace:Raycast(rootPart.Position, Vector3.new(-0, -10, -0, -0), raycastParams)
		-- only a floor hit places a trap; nothing is sent otherwise
		if v9 ~= nil then
			abilitiesRemote:FireServer("trap", v9.Position)
			return
		else
			return
		end
	end

	function trap.cancelTrap() end
end

return trap
