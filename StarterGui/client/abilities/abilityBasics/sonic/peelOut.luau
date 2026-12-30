--[[
    SONIC · PEEL OUT  (client side)

    Wired by sonic/init.luau. Pressing the peel out slot starts a charge: movement is
    locked and the peelOutRun animation (the "CarryingAmy" animation while Amy is being
    carried) speeds up with the charge; after 2.8 s startDash() launches the character
    forwards at 135 studs/s for up to 7 s, steered by the move direction or the camera,
    with the mouse locked to the centre and nearby Amy / Studio dummies reported through
    "sonicPeelOutPickup". cancelDash() ends the dash and restores movement, the attributes
    and the mouse. Every phase is reported to the server ("sonicPeelOutEffect", ...).

    setPeelOut(...) arguments (from the call in sonic/init.luau):
      character          Model         the local player's character (raycast filter, decoy / sonic tag checks)
      humanoidRootPart   Part          character.HumanoidRootPart (trail, PeelOutVel, aim)
      humanoid           Humanoid      character.Humanoid (Animator, Health, MoveDirection)
      cooldownsFolder    Folder        displayPlayers.<player>.cooldowns
      abilityRemote      RemoteEvent   remotes.abilities
      abilitiesUI        table         { dropDash = { regularSlot, mobileSlot }, peelOut = { regularSlot, mobileSlot } }
      animationsTable    table         { dropDash = AnimationTrack, peelOutRun = AnimationTrack }
      shortcuts          module        abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
      _                  Debris        unused here
      stats              Folder        PlayerGui.stats (canMove / canJump / muteFootstepSounds)

    Spanish comments of the decompiled file were translated to English.
]]
local peelOut = {}
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService") -- fetched but never used here (kept from the original)
local CollectionService = game:GetService("CollectionService")

function peelOut.setPeelOut(character, humanoidRootPart, humanoid, cooldownsFolder, abilityRemote, abilitiesUI, animationsTable, shortcuts, _, stats)
	local isCharging = false
	local isDashing = false
	local chargeStartTime = 0
	local dashStartTime = 0
	local physicsConnection = nil
	local renderConnection = nil
	local currentlyCarrying = nil
	local carryAnimTrack = nil
	local isCarryingAtStart = false
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { character }
	local trail

	CollectionService:GetInstanceRemovedSignal("CarryingAmy"):Connect(function(char)
		if char == character then
			currentlyCarrying = nil
		end
	end)

	-- Dynamic animation sync and transition in 0.1 s
	CollectionService:GetInstanceAddedSignal("CarryingAmy"):Connect(function(char)
		if char == character then
			isCarryingAtStart = true
			if isDashing or isCharging then
				if animationsTable.peelOutRun then
					animationsTable.peelOutRun:Stop(0.1) -- stops the running one
				end
				if not carryAnimTrack then
					local carryAnim = Instance.new("Animation")
					carryAnim.AnimationId = "rbxassetid://104020614200355"
					carryAnimTrack = humanoid:WaitForChild("Animator"):LoadAnimation(carryAnim)
					carryAnimTrack.Priority = Enum.AnimationPriority.Action4
					carryAnimTrack.Looped = true
				end
				carryAnimTrack:Play(0.1) -- smooth transition to the arms-up animation
				carryAnimTrack:AdjustSpeed(isDashing and 5.5 or 0.1)
			end
		end
	end)

	local function setupTrail()
		trail = humanoidRootPart:FindFirstChild("PeelOutTrail")
		if not trail then
			local att0 = Instance.new("Attachment", humanoidRootPart)
			att0.Position = Vector3.new(0, 1, 0)
			local att1 = Instance.new("Attachment", humanoidRootPart)
			att1.Position = Vector3.new(0, -1, 0)
			trail = Instance.new("Trail", humanoidRootPart)
			trail.Name = "PeelOutTrail"
			trail.Attachment0 = att0
			trail.Attachment1 = att1
			trail.Color = ColorSequence.new(Color3.fromRGB(0, 170, 255))
			trail.LightEmission = 1
			trail.Transparency = NumberSequence.new(0.5, 1)
			trail.Lifetime = 0.5
			trail.Enabled = false
		end
	end
	setupTrail()

	local function GetSlopeData()
		local downRay = workspace:Raycast(humanoidRootPart.Position, Vector3.new(0, -6, 0), rayParams)
		if downRay then
			local surfaceNormal = downRay.Normal
			local forwardVector = humanoidRootPart.CFrame.LookVector
			local rightVector = forwardVector:Cross(surfaceNormal)
			local slopeForward = surfaceNormal:Cross(rightVector)
			return slopeForward, surfaceNormal, downRay.Distance
		end
		local camDir = workspace.CurrentCamera.CFrame.LookVector
		return Vector3.new(camDir.X, 0, camDir.Z).Unit, nil, nil
	end

	function peelOut.peelOut(inputState)
		if inputState == Enum.UserInputState.Begin then
			if not isCharging
				and not isDashing
				and shortcuts.checkForCooldowns(cooldownsFolder, "sonicPeelOutCooldown") == false
				and abilitiesUI.dropDash[1]:GetAttribute("active") == false
				and abilitiesUI.peelOut[1]:GetAttribute("charging") == false then

				isCharging = true
				chargeStartTime = tick()
				abilitiesUI.peelOut[1]:SetAttribute("charging", true)
				stats:SetAttribute("canMove", false)
				stats:SetAttribute("canJump", true)
				isCarryingAtStart = CollectionService:HasTag(character, "CarryingAmy")

				if isCarryingAtStart then
					if not carryAnimTrack then
						local carryAnim = Instance.new("Animation")
						carryAnim.AnimationId = "rbxassetid://104020614200355"
						carryAnimTrack = humanoid:WaitForChild("Animator"):LoadAnimation(carryAnim)
						carryAnimTrack.Priority = Enum.AnimationPriority.Action4
						carryAnimTrack.Looped = true
					end
					carryAnimTrack:Play(0.1)
					carryAnimTrack:AdjustSpeed(0.1)
				else
					animationsTable.peelOutRun.Priority = Enum.AnimationPriority.Action4
					animationsTable.peelOutRun:Play(0.1)
					animationsTable.peelOutRun:AdjustSpeed(0.1)
				end

				abilityRemote:FireServer("sonicPeelOutEffect", "charge")

				if renderConnection then renderConnection:Disconnect() end
				renderConnection = RunService.RenderStepped:Connect(function()
					if not isCharging then return end
					local elapsed = tick() - chargeStartTime
					if elapsed >= 2.8 then
						isCharging = false
						if renderConnection then renderConnection:Disconnect() renderConnection = nil end
						abilitiesUI.peelOut[1]:SetAttribute("charging", false)
						peelOut.startDash()
					else
						local progress = math.clamp(elapsed / 3, 0, 1)
						if isCarryingAtStart and carryAnimTrack then
							carryAnimTrack:AdjustSpeed(0.1 + (4.9 * progress))
						else
							animationsTable.peelOutRun:AdjustSpeed(0.1 + (4.9 * progress))
						end
					end
				end)
			end
		end
	end

	function peelOut.startDash()
		isDashing = true
		dashStartTime = tick()
		currentlyCarrying = nil
		local PEEL_SPEED = 135
		shortcuts.secureLocalCooldowns(cooldownsFolder, "sonicPeelOutCooldown")
		abilitiesUI.peelOut[1]:SetAttribute("active", true)
		stats:SetAttribute("muteFootstepSounds", true)
		trail.Enabled = true

		if isCarryingAtStart and carryAnimTrack then
			carryAnimTrack:AdjustSpeed(5.5)
		else
			animationsTable.peelOutRun:AdjustSpeed(5.5)
		end

		abilityRemote:FireServer("sonicPeelOutStart")
		abilityRemote:FireServer("sonicPeelOutEffect", "dash")

		local bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.Name = "PeelOutVel"
		bodyVelocity.MaxForce = Vector3.new(100000, 100000, 100000)
		bodyVelocity.Parent = humanoidRootPart

		physicsConnection = RunService.Heartbeat:Connect(function(dt)
			if not isDashing or not character.Parent or humanoid.Health <= 0 then
				peelOut.cancelDash()
				return
			end
			if tick() - dashStartTime > 7 then
				peelOut.cancelDash()
				return
			end
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			local slopeDir, surfaceNormal, distToGround = GetSlopeData()
			local camLook = workspace.CurrentCamera.CFrame.LookVector
			local lookDir = Vector3.new(camLook.X, 0, camLook.Z).Unit

			if humanoid.MoveDirection.Magnitude > 0 then
				lookDir = humanoid.MoveDirection.Unit
			end
			bodyVelocity.MaxForce = Vector3.new(100000, 0, 100000)

			local wallRay = workspace:Raycast(humanoidRootPart.Position, lookDir * 3.5, rayParams)
			local isHittingWall = false
			if wallRay and wallRay.Instance and wallRay.Instance.CanCollide and math.abs(wallRay.Normal.Y) < 0.5 then
				isHittingWall = true
			end
			if isHittingWall then
				bodyVelocity.Velocity = Vector3.zero
			else
				bodyVelocity.Velocity = lookDir * PEEL_SPEED
			end

			-- [STABILITY FIX] Keep the HRP upright and facing forward (like the EXE's Spindash).
			-- The tilt with the floor was removed to avoid bounces and crooked collisions
			local targetCFrame = CFrame.lookAt(humanoidRootPart.Position, Vector3.new(humanoidRootPart.Position.X + lookDir.X, humanoidRootPart.Position.Y, humanoidRootPart.Position.Z + lookDir.Z))
			humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(targetCFrame, 0.5)

			if character:GetAttribute("IsSonicPrime") or character:HasTag("sonic") then
				local isLMS = game:GetService("ReplicatedStorage"):GetAttribute("LMSActive") == true
				local pickupRadius = isLMS and 14.4 or 12
				local parts = workspace:GetPartBoundsInRadius(humanoidRootPart.Position, pickupRadius)

				for _, p in pairs(parts) do
					local model = p:FindFirstAncestorOfClass("Model")
					-- Ignore the decoys
					if model and model ~= character and not model:HasTag("decoy") then
						local isDummy = (model:HasTag("Dummy") or string.find(model.Name, "Dummy")) and game:GetService("RunService"):IsStudio()

						if model:GetAttribute("IsAmyPrime") or isDummy then
							-- DO NOT PICK UP A MODEL THAT IS ALREADY BEING CARRIED
							if currentlyCarrying ~= model and not CollectionService:HasTag(model, "CarriedBySonic") then
								currentlyCarrying = model
								abilityRemote:FireServer("sonicPeelOutPickup", model)
							end
						end
					end
				end
			end
		end)
	end

	function peelOut.cancelDash()
		isCharging = false
		isDashing = false
		if renderConnection then renderConnection:Disconnect() renderConnection = nil end
		if physicsConnection then physicsConnection:Disconnect() physicsConnection = nil end
		local vel = humanoidRootPart:FindFirstChild("PeelOutVel")
		if vel then vel:Destroy() end
		trail.Enabled = false
		abilityRemote:FireServer("sonicPeelOutEffect", "off")
		abilitiesUI.peelOut[1]:SetAttribute("active", false)
		abilitiesUI.peelOut[1]:SetAttribute("charging", false)

		if animationsTable.peelOutRun then
			animationsTable.peelOutRun:Stop(0.2)
		end
		if carryAnimTrack then
			carryAnimTrack:Stop(0.2)
		end

		currentlyCarrying = nil
		stats:SetAttribute("canMove", true)
		stats:SetAttribute("canJump", true)
		stats:SetAttribute("muteFootstepSounds", false)
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		abilityRemote:FireServer("sonicPeelOutDashEnded")
	end
end

return peelOut
