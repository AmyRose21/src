--[[
    TAILS DOLL · SLASH  (client side)

    Slashing dash: plays the slash animation (speed 1.2, hitboxes synced to its markers),
    pushes the Doll forward with a LinearVelocity created on the "swoosh" marker (0.5 s)
    and tells the server "slash" / "cancelSlash". Wired by tailsdoll/init.luau.

    setSlash(...) arguments (verified at runtime, not from the old dictionary):
      humanoid         Humanoid     the character's Humanoid (MoveDirection steers the dash)
      rootPart         Part         HumanoidRootPart (the dash constraint is parented here)
      arm1             Folder       body.arm1 (its hitbox is synced to the animation)
      arm2             Folder       body.arm2 (its hitbox is synced to the animation)
      torso            Part         body.torso.torso (unused)
      cooldowns        Folder       displayPlayers.<player>.cooldowns
      shortcuts        module       abilities/shortcuts
      animations       table        animation tracks (slash)
      slots            table        { attack = {...}, slash = { regularSlot, mobileSlot }, ... }
      abilitiesRemote  RemoteEvent  remotes.abilities (FireServer "slash" / "cancelSlash")
      hitboxes         table        { mainHitbox, secondaryHitbox } (syncHitboxes bookkeeping)
      debris           Debris       Debris service (removes the dash constraint)
      runService       RunService   (RenderStepped steering loop)
]]
local slash = {}

function slash.setSlash(humanoid, rootPart, arm1, arm2, torso, cooldowns, shortcuts, animations, slots, abilitiesRemote, hitboxes, debris, runService)
	local hitboxConnections = {}
	shortcuts.linkSwingToAnimation(animations.slash, torso.swing)
	shortcuts.setAnimationBoost(animations.slash)

	-- Begin only: outside the cooldown and while the attack is not running
	function slash.slash(inputState)
		if inputState == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "tailsdollSlashCooldown") == false and slots.attack[1]:GetAttribute("active") == false then
			slash.callSlash()
			shortcuts.secureLocalCooldowns(cooldowns, "tailsdollSlashCooldown")
		end
	end

	function slash.callSlash()
		local slashBoost = Instance.new("LinearVelocity")
		-- looked up / created but never used: kept 1:1 from the original
		local _ = rootPart:FindFirstChildOfClass("Attachment")
		local _ = Instance.new("AlignOrientation")
		local renderSteppedConnection = nil
		local swooshConnection = nil
		local stoppedConnection = nil
		if rootPart:FindFirstChild("lungeSlowdown") then
			rootPart.lungeSlowdown.Enabled = false
		end
		-- while the animation plays the dash follows the movement keys (or the facing direction)
		renderSteppedConnection = runService.RenderStepped:Connect(function()
			if humanoid.MoveDirection == Vector3.new(0, 0, 0, 0) then
				slashBoost.VectorVelocity = rootPart.CFrame.LookVector * 90
				return
			else
				slashBoost.VectorVelocity = humanoid.MoveDirection * 90
				return
			end
		end)
		swooshConnection = animations.slash:GetMarkerReachedSignal("swoosh"):Connect(function()
			slashBoost.Name = "slashBoost"
			slashBoost.Attachment0 = rootPart:FindFirstChildOfClass("Attachment")
			slashBoost.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			slashBoost.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
			slashBoost.VectorVelocity = rootPart.CFrame.LookVector * 90
			slashBoost.Parent = rootPart
			-- extended dash: 0.3 s -> 0.5 s (owner's request)
			debris:AddItem(slashBoost, 0.5)
		end)
		stoppedConnection = animations.slash.Stopped:Connect(function()
			stoppedConnection:Disconnect()
			stoppedConnection = nil
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
			swooshConnection:Disconnect()
			swooshConnection = nil
			slots.slash[1]:SetAttribute("active", false)
			abilitiesRemote:FireServer("cancelSlash")
		end)
		slots.slash[1]:SetAttribute("active", true)
		abilitiesRemote:FireServer("slash")
		shortcuts.syncHitboxes(animations.slash, {
			arm1.hitbox,
			arm2.hitbox
		}, hitboxConnections, hitboxes, false, 1.2)
		table.clear(hitboxConnections)
	end

	function slash.cancelSlash()
		animations.slash:Stop(0.15)
	end
end

return slash
