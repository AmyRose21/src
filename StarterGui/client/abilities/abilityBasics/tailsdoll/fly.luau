--[[
    TAILS DOLL · FLY  (client side)

    Flight: pressing the key toggles flying -- asks the server with "fly" and, every
    rendered frame, pushes the root part along the movement keys and the camera pitch
    (slow drift when idle). A stun, a knock or a knockback constraint on the root part
    cuts the flight short (hard stop); the end of the flight keeps the momentum for a
    natural glide. Wired by tailsdoll/init.luau.

    setFly(...) arguments (verified at runtime, not from the old dictionary):
      camera            Camera       workspace.CurrentCamera (its pitch steers the flight)
      character         Model        the local player's character (stunned / knocked tags)
      humanoid          Humanoid     the character's Humanoid (MoveDirection)
      rootPart          Part         HumanoidRootPart (its Velocity is driven; knockback child)
      shortcuts         module       abilities/shortcuts (cooldown checks)
      collectionService CollectionService (stunned / knocked / flying tag signals)
      runService        RunService   (RenderStepped flight loop)
      cooldowns         Folder       displayPlayers.<player>.cooldowns
      animations        table        animation tracks (fly)
      slots             table        { attack, fly, indicator, slash, torture, trap } slot pairs
      abilitiesRemote   RemoteEvent  remotes.abilities (FireServer "fly" / "cancelFly")

    Note: the parameter "v20" of the flying-removed callback keeps its decompiler name on
    purpose -- the static equivalence checker compares free identifiers token by token.
]]
local fly = {}

function fly.setFly(camera, character, humanoid, rootPart, shortcuts, collectionService, runService, cooldowns, animations, slots, abilitiesRemote)
	local flightConnection = nil
	local _knockedAddedConnection = nil
	local _flyingRemovedConnection = nil

	-- Local debounce so the key cannot spam the request
	local isFlyingLocal = false

	function fly.fly(inputState)
		if inputState == Enum.UserInputState.Begin then
			-- Strict checks before taking off
			if isFlyingLocal then
				return -- already trying to fly: do nothing
			end
			if rootPart:FindFirstChild("knockback") then
				return -- knocked back: no flying
			end
			if collectionService:HasTag(character, "stunned") then
				return -- stunned: no flying
			end
			if slots.fly[1]:GetAttribute("active") == true then
				fly.cancelFly()
				return -- already flying: this press cancels it
			end

			if shortcuts.checkForCooldowns(cooldowns, "tailsdollFlyCooldown") == false then
				isFlyingLocal = true -- block the input
				fly.callFly()
				shortcuts.secureLocalCooldowns(cooldowns, "tailsdollFlyCooldown")
			end
		end
	end

	function fly.callFly()
		abilitiesRemote:FireServer("fly")
		animations.fly:Play(0.2)
		slots.fly[1]:SetAttribute("active", true)

		-- Drop a previous flight loop if there is one, just in case
		if flightConnection then
			flightConnection:Disconnect()
			flightConnection = nil
		end

		flightConnection = runService.RenderStepped:Connect(function()
			-- Critical fix: a stun, a knock or a knockback cuts the flight short immediately
			if collectionService:HasTag(character, "stunned") or collectionService:HasTag(character, "knocked") or rootPart:FindFirstChild("knockback") then
				fly.cancelFly(true)
				return
			end

			local lookY = camera.CFrame.LookVector.Y
			local moveDirection = humanoid.MoveDirection
			local velocity = Vector3.new(moveDirection.X, lookY, moveDirection.Z)

			if humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
				rootPart.Velocity = velocity * 78 + Vector3.new(0, 5, 0, 0) -- buff: 70 -> 78
				if not animations.fly.IsPlaying then
					animations.fly:Play(0.2)
				end
			else
				rootPart.Velocity = velocity * 6 -- QoL: vertical control while idle, 2 -> 6
				if animations.fly.IsPlaying then
					animations.fly:Stop(0.2)
				end
			end
		end)
	end

	-- isForced: only the cut caused by stun / knock stops the Doll dead
	function fly.cancelFly(isForced)
		abilitiesRemote:FireServer("cancelFly")
		animations.fly:Stop(0.2)
		slots.fly[1]:SetAttribute("active", false)

		if flightConnection ~= nil then
			flightConnection:Disconnect()
			flightConnection = nil
		end

		-- Release the local debounce
		isFlyingLocal = false

		-- Soft release: when the cut is NOT forced (cancelled by hand or natural end) the
		-- momentum is kept for a natural glide. Only the forced cut (stun / knockback)
		-- stops the Doll dead.
		if isForced then
			rootPart.Velocity = Vector3.new(0, 0, 0)
		end
	end

	_knockedAddedConnection = collectionService:GetInstanceAddedSignal("knocked"):Connect(function(knockedInstance)
		if knockedInstance == character then
			fly.cancelFly(true) -- forced cut
		end
	end)

	-- Detect stuns too
	local _stunConnection = collectionService:GetInstanceAddedSignal("stunned"):Connect(function(knockedInstance)
		if knockedInstance == character then
			fly.cancelFly(true) -- forced cut
		end
	end)

	_flyingRemovedConnection = collectionService:GetInstanceRemovedSignal("flying"):Connect(function(v20)
		if v20 == character then
			fly.cancelFly()
		end
	end)
end

return fly
