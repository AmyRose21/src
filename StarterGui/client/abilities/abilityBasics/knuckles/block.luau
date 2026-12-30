--[[
    KNUCKLES · BLOCK  (client side)

    Knuckles' block (the "block" slot). abilityBasics/knuckles/init.luau calls setBlock once
    the character morphs. A press that starts outside the punch and the cooldown asks the
    server for the block ("block"), marks the slot active and plays the block animation; its
    "hit" marker plays torso.blocking. The block ends through cancelBlock, which is triggered
    when the character loses its "blocking" tag, or when the
    "knucklesBlockCooldown" value that appears in the cooldowns folder changes or is destroyed.

    setBlock(...) arguments (from the call in abilityBasics/knuckles/init.luau):
      character          Model              local player's character (tagged "blocking" while blocking)
      torso              Part               bodyParts.torso.torso (torso.blocking is played on the hit marker)
      collectionService  CollectionService  ("blocking" tag added / removed signals)
      cooldowns          Folder             displayPlayers.<player>.cooldowns (ChildAdded)
      abilitiesRemote    RemoteEvent        remotes.abilities (FireServer "block" / "cancelBlock")
      slots              table              { punch = {...}, block = { regularSlot, mobileSlot } }
      animations         table              animation tracks of the kit (block)
      shortcuts          module             abilities/shortcuts
]]
local block = {}

function block.setBlock(character, torso, collectionService, cooldowns, abilitiesRemote, slots, animations, shortcuts)
	local hitMarkerConnection = nil
	local blockingRemovedConnection = nil
	local cooldownAddedConnection = nil

	function block.block(inputState)
		if inputState == Enum.UserInputState.Begin
			and slots.punch[1]:GetAttribute("active") == false
			and shortcuts.checkForCooldowns(cooldowns, "knucklesBlockCooldown") == false then
			shortcuts.secureLocalCooldowns(cooldowns, "knucklesBlockCooldown")
			block.callBlock()
		end
	end

	function block.callBlock()
		abilitiesRemote:FireServer("block")
		slots.block[1]:SetAttribute("active", true)
		animations.block:Play(0.1)
	end

	function block.cancelBlock()
		slots.block[1]:SetAttribute("active", false)
		animations.block:Stop(0.2)
		if collectionService:HasTag(character, "blocking") then
			abilitiesRemote:FireServer("cancelBlock")
		end
	end

	-- the "hit" marker of the block animation plays the torso's "blocking" sound
	hitMarkerConnection = animations.block:GetMarkerReachedSignal("hit"):Connect(function()
		torso.blocking:Play()
	end)
	blockingRemovedConnection = collectionService:GetInstanceRemovedSignal("blocking"):Connect(function(instance)
		if instance == character then
			block.cancelBlock()
		end
	end)
	cooldownAddedConnection = cooldowns.ChildAdded:Connect(function(child)
		if child.Name == "knucklesBlockCooldown" then
			local valueChangedSlot = nil
			local destroyingSlot = nil
			do
				-- the do block copies both slots into its own locals; the two callbacks below
				-- capture the copies. Whichever fires first disconnects both and ends the block.
				local valueChangedConnection, destroyingConnection = valueChangedSlot, destroyingSlot
				valueChangedConnection = child:GetPropertyChangedSignal("Value"):Connect(function()
					valueChangedConnection:Disconnect()
					valueChangedConnection = nil
					destroyingConnection:Disconnect()
					destroyingConnection = nil
					block.cancelBlock()
				end)
				destroyingConnection = child.Destroying:Connect(function()
					valueChangedConnection:Disconnect()
					valueChangedConnection = nil
					destroyingConnection:Disconnect()
					destroyingConnection = nil
					block.cancelBlock()
				end)
			end
		end
	end)
end

return block
