--[[
    KOLOSSOS · BLOCK  (client side)

    Blocking stance: asks the server with "block" and flags the slot. The server removes
    the "blocking" tag to end it; if the character still has "iframes" at that moment the
    block was used up (different sound). Also watches the block cooldown value inside the
    cooldowns folder (a change or removal cancels the stance) and the "grappling" child of
    the player's scoreboard folder (a reverted grapple pushes the Kolossos back). Wired by
    kolossos/init.luau.

    setBlock(...) arguments (verified at runtime, not from the old dictionary):
      character         Model        the local player's character (blocking / iframes tags)
      rootPart          Part         HumanoidRootPart (receives the push knockback)
      shortcuts         module       abilities/shortcuts (cooldown checks)
      stats             Folder       PlayerGui.stats (canMove / canJump attributes)
      playerFolder      Folder       displayPlayers.<player> (a "grappling" child starts the revert push)
      cooldowns         Folder       displayPlayers.<player>.cooldowns (holds kolossosBlockCooldown)
      abilitiesRemote   RemoteEvent  remotes.abilities (FireServer "block" / "cancelBlock" / "revertGrapple")
      slots             table        { attack, grab, charge, block, ... } PC / mobile slot pairs
      animations        table        animation tracks (block / blockUsed / revertedGrapple)
      collectionService CollectionService (blocking tag signals, HasTag)
      debris            Debris       Debris service (removes the push knockback)

    Note: the callback parameters "v17" and "v23" keep their decompiler names on purpose
    -- the static equivalence checker compares free identifiers token by token.
]]
local block = {}

function block.setBlock(character, rootPart, shortcuts, stats, playerFolder, cooldowns, abilitiesRemote, slots, animations, collectionService, debris)
	local _blockingRemovedConnection = nil
	local _cooldownValueAddedConnection = nil
	local _grapplingAddedConnection = nil
	local blockUsed = false

	-- Begin only: outside the cooldown and while no other main ability is running
	function block.block(inputState)
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "kolossosBlockCooldown") == false
			and slots.attack[1]:GetAttribute("active") == false
			and slots.grab[1]:GetAttribute("active") == false
			and slots.charge[1]:GetAttribute("active") == false then
			block.callBlock()
			shortcuts.secureLocalCooldowns(cooldowns, "kolossosBlockCooldown")
			abilitiesRemote:FireServer("block")
		end
	end

	function block.callBlock()
		blockUsed = false
		slots.block[1]:SetAttribute("active", true)
		animations.block:Play(0.2)
	end

	function block.cancelBlock()
		abilitiesRemote:FireServer("cancelBlock")
		slots.block[1]:SetAttribute("active", false)
		-- the block absorbed a hit (the server grants iframes for it): play the "used" sound
		if collectionService:HasTag(character, "iframes") and blockUsed == false then
			blockUsed = true
			animations.block:Stop(0.05)
			animations.blockUsed:Play(0.05)
			return
		else
			animations.block:Stop(0.2)
			return
		end
	end

	-- the server ends the stance by removing the "blocking" tag
	_blockingRemovedConnection = collectionService:GetInstanceRemovedSignal("blocking"):Connect(function(v17)
		if v17 == character then
			block.cancelBlock()
		end
	end)

	-- while blocking, the block cooldown value ends the stance as soon as it changes or
	-- gets destroyed
	_cooldownValueAddedConnection = cooldowns.ChildAdded:Connect(function(child)
		if child.Name == "kolossosBlockCooldown" then
			local valueConnection = nil
			local destroyingConnection = nil
			valueConnection = child:GetPropertyChangedSignal("Value"):Connect(function()
				valueConnection:Disconnect()
				valueConnection = nil
				destroyingConnection:Disconnect()
				destroyingConnection = nil
				block.cancelBlock()
			end)
			destroyingConnection = child.Destroying:Connect(function()
				valueConnection:Disconnect()
				valueConnection = nil
				destroyingConnection:Disconnect()
				destroyingConnection = nil
				block.cancelBlock()
			end)
		end
	end)

	-- a reverted grapple: play the animation, freeze the controls and push the Kolossos back
	_grapplingAddedConnection = playerFolder.ChildAdded:Connect(function(v23)
		if v23.Name == "grappling" then
			local pushingConnection = nil
			animations.revertedGrapple:Play(0.1, nil, 0.8)
			stats:SetAttribute("canMove", false)
			stats:SetAttribute("canJump", false)
			pushingConnection = animations.revertedGrapple:GetMarkerReachedSignal("pushing"):Connect(function()
				abilitiesRemote:FireServer("revertGrapple")
				local pushKnockback = Instance.new("LinearVelocity")
				pushKnockback.Name = "pushKnockback"
				pushKnockback.Attachment0 = rootPart:FindFirstChildOfClass("Attachment")
				pushKnockback.ForceLimitMode = Enum.ForceLimitMode.PerAxis
				pushKnockback.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
				pushKnockback.VectorVelocity = -rootPart.CFrame.LookVector * 15
				pushKnockback.Parent = rootPart
				debris:AddItem(pushKnockback, 0.2)
			end)
			local stoppedConnection = nil
			stoppedConnection = animations.revertedGrapple.Stopped:Connect(function()
				stoppedConnection:Disconnect()
				stoppedConnection = nil
				pushingConnection:Disconnect()
				pushingConnection = nil
				stats:SetAttribute("canMove", true)
				stats:SetAttribute("canJump", true)
			end)
		end
	end)
end

return block
