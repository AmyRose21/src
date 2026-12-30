--[[
    SONIC · DROP DASH  (client side)

    Wired by sonic/init.luau. Pressing the dropDash slot (not already rolling, outside its
    cooldown and while the peel out is neither active nor charging) starts callDropDash():
    the slot goes active, the dropDash animation plays, footsteps are muted and the server is
    told ("sonicDropDashStart"). A "DropDashVel" LinearVelocity drives the character: the
    first jump (or any JumpRequest while rolling on the ground) launches it, a hard landing
    bounces ("spindashDrop" sound), hitting an EXE / minion / decoy model bounces off it and
    reports "sonicDropDashHit" (the third hit ends the dash), the mesh fades 6 s after
    landing ("sonicDropDashFade") and the dash ends 7 s after landing. cancelDropDash()
    disconnects everything, restores the slot, the footsteps and the mouse and reports
    "sonicDropDashEnd".

    setDropDash(...) arguments (from the call in sonic/init.luau):
      character          Model         the local player's character (raycast filter, parent / stunned tag checks)
      humanoidRootPart   Part          character.HumanoidRootPart (raycasts, DropDashVel, aim)
      humanoid           Humanoid      character.Humanoid (Health, ChangeState)
      cooldownsFolder    Folder        displayPlayers.<player>.cooldowns
      abilityRemote      RemoteEvent   remotes.abilities
      abilitiesUI        table         { dropDash = { regularSlot, mobileSlot }, peelOut = { regularSlot, mobileSlot } }
      animationsTable    table         { dropDash = AnimationTrack, peelOutRun = AnimationTrack }
      shortcuts          module        abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
      _                  Debris        unused here
      stats              Folder        PlayerGui.stats (muteFootstepSounds)

    Spanish comments of the decompiled file were translated to English.
]]
local dropDash = {}
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris") -- fetched but never used here (kept from the original)
local TweenService = game:GetService("TweenService") -- fetched but never used here (kept from the original)

function dropDash.setDropDash(character, humanoidRootPart, humanoid, cooldownsFolder, abilityRemote, abilitiesUI, animationsTable, shortcuts, _, stats)
	local isRolling = false
	local isBouncing = false
	local hasLanded = false
	local isJumping = false
	local bodyVelocity = nil
	local physicsConnection = nil
	local jumpConnection = nil

	local isFadingMesh = false

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { character }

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
		camDir = Vector3.new(camDir.X, 0, camDir.Z).Unit
		return camDir, nil, nil
	end

	function dropDash.dropDash(inputState)
		if inputState == Enum.UserInputState.Begin then
			if not isRolling
				and shortcuts.checkForCooldowns(cooldownsFolder, "sonicDropDashCooldown") == false
				and abilitiesUI.peelOut[1]:GetAttribute("active") == false
				and abilitiesUI.peelOut[1]:GetAttribute("charging") == false then

				shortcuts.secureLocalCooldowns(cooldownsFolder, "sonicDropDashCooldown")
				dropDash.callDropDash()
			end
		end
	end

	function dropDash.callDropDash()
		isRolling = true
		isBouncing = false
		isJumping = false
		hasLanded = false

		abilitiesUI.dropDash[1]:SetAttribute("active", true)
		animationsTable.dropDash.Priority = Enum.AnimationPriority.Action4
		animationsTable.dropDash:Play(0.5)
		stats:SetAttribute("muteFootstepSounds", true)

		-- Tell the server to enable the effects and hide the body
		abilityRemote:FireServer("sonicDropDashStart")

		isFadingMesh = false

		local startTime = tick()
		local MAX_SPEED = 65
		local currentScalarSpeed = 20
		local ACCELERATION = 43.3
		local TURN_DECEL = 45
		local MIN_DRIFT_SPEED = 25
		local TRACTION = 4.5

		local currentVelocityVector = humanoidRootPart.CFrame.LookVector * currentScalarSpeed
		local hitCount = 0

		-- MODERN PHYSICS (the same as the EXE's, to avoid friction and bounces)
		bodyVelocity = Instance.new("LinearVelocity")
		bodyVelocity.Name = "DropDashVel"
		bodyVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", humanoidRootPart)
		bodyVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		bodyVelocity.MaxAxesForce = Vector3.new(0, 0, 0)
		bodyVelocity.Parent = humanoidRootPart

		local _, normal, dist = GetSlopeData()
		if (normal ~= nil) or (dist and dist < 5) then
			isJumping = true
			humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
			humanoidRootPart.CFrame = humanoidRootPart.CFrame + Vector3.new(0, 1, 0)
			currentVelocityVector = humanoidRootPart.CFrame.LookVector * MAX_SPEED
			humanoidRootPart.AssemblyLinearVelocity = Vector3.new(currentVelocityVector.X, 60, currentVelocityVector.Z)
			task.delay(0.35, function() isJumping = false end)
		else
			currentVelocityVector = humanoidRootPart.CFrame.LookVector * MAX_SPEED
		end

		jumpConnection = UserInputService.JumpRequest:Connect(function()
			if isRolling and hasLanded then
				local _, jNormal, jDist = GetSlopeData()
				if (jNormal or (jDist and jDist < 6)) and not isJumping then
					isJumping = true
					humanoidRootPart.AssemblyLinearVelocity = Vector3.new(currentVelocityVector.X, 70, currentVelocityVector.Z)
					if bodyVelocity then bodyVelocity.MaxAxesForce = Vector3.new(0, 0, 0) end
					task.delay(0.3, function() isJumping = false end)
				end
			end
		end)

		physicsConnection = RunService.Heartbeat:Connect(function(dt)
			if not isRolling or not character.Parent or humanoid.Health <= 0 or character:HasTag("stunned") then
				dropDash.cancelDropDash()
				return
			end

			local elapsedTime = tick() - startTime

			-- Fade the mesh at second 6
			if hasLanded and elapsedTime > 6 and not isFadingMesh then
				isFadingMesh = true
				abilityRemote:FireServer("sonicDropDashFade")
			end

			if hasLanded and (elapsedTime > 7) then
				dropDash.cancelDropDash()
				return
			end

			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			local slopeDir, surfaceNormal, distToGround = GetSlopeData()
			local camLook = workspace.CurrentCamera.CFrame.LookVector
			local lookDir = Vector3.new(camLook.X, 0, camLook.Z).Unit

			local isGrounded = (surfaceNormal ~= nil) and (distToGround and distToGround < 4)
			-- lastYVelocity is NOT declared anywhere: it is a global, kept exactly as in the original
			if humanoidRootPart.AssemblyLinearVelocity.Y < 0 then
				lastYVelocity = humanoidRootPart.AssemblyLinearVelocity.Y
			end

			if not hasLanded then
				if humanoidRootPart.AssemblyLinearVelocity.Y > 5 then
					if bodyVelocity then bodyVelocity.MaxAxesForce = Vector3.new(0, 0, 0) end
					local targetCFrame = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + lookDir)
					humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(targetCFrame, 0.5)
					currentVelocityVector = humanoidRootPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
					return
				end

				if isGrounded and not isJumping then
					if lastYVelocity < -40 then
						local bouncePower = math.abs(lastYVelocity) * 0.35
						humanoidRootPart.AssemblyLinearVelocity = Vector3.new(humanoidRootPart.AssemblyLinearVelocity.X, bouncePower, humanoidRootPart.AssemblyLinearVelocity.Z)
						abilityRemote:FireServer("playSpindashSound", "spindashDrop")
						lastYVelocity = 0
						return
					else
						hasLanded = true
						startTime = tick()
						if bodyVelocity then bodyVelocity.MaxAxesForce = Vector3.new(100000, 0, 100000) end

						local landVel = humanoidRootPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
						if landVel.Magnitude > 20 then
							currentVelocityVector = landVel
							currentScalarSpeed = landVel.Magnitude
						else
							currentVelocityVector = lookDir * currentScalarSpeed
						end
					end
				else
					if bodyVelocity then bodyVelocity.MaxAxesForce = Vector3.new(0, 0, 0) end
					local targetCFrame = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + lookDir)
					humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(targetCFrame, 0.5)
					return
				end
			end

			-- [FIX] The forced RUNNING state on the ground was removed (it caused the vertical jitter)

			if isBouncing and bodyVelocity then
				bodyVelocity.MaxAxesForce = Vector3.new(100000, 0, 100000)
				return
			end

			local moveDirNorm = currentVelocityVector.Unit
			if moveDirNorm.Magnitude == 0 then moveDirNorm = humanoidRootPart.CFrame.LookVector end
			local hitRay = workspace:Raycast(humanoidRootPart.Position, moveDirNorm * 3.5, rayParams)

			if hitRay and hitRay.Instance and not isBouncing then
				local targetModel = hitRay.Instance:FindFirstAncestorOfClass("Model")
				if targetModel and targetModel:FindFirstChild("Humanoid") and targetModel ~= character then
					if targetModel:HasTag("exe") or targetModel:HasTag("minion") or targetModel:HasTag("decoy") then
						hitCount = hitCount + 1
						isBouncing = true
						abilityRemote:FireServer("sonicDropDashHit", targetModel)

						if hitCount >= 3 then
							if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
							humanoidRootPart.Velocity = (moveDirNorm * -60) + Vector3.new(0, 35, 0)
							dropDash.cancelDropDash()
							return
						else
							if bodyVelocity then
								bodyVelocity.MaxAxesForce = Vector3.new(100000, 0, 100000)
								bodyVelocity.VectorVelocity = -moveDirNorm * 45
								humanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 25, 0)
							end
							currentScalarSpeed = currentScalarSpeed * 0.8
							currentVelocityVector = -moveDirNorm * 45
							task.delay(0.35, function() if isRolling then isBouncing = false end end)
							return
						end
					end
				end
			end

			if bodyVelocity and not isBouncing and hasLanded then
				bodyVelocity.MaxAxesForce = Vector3.new(100000, 0, 100000)

				local currentDir = currentVelocityVector.Unit
				if currentVelocityVector.Magnitude < 1 then currentDir = lookDir end

				local turnDot = currentDir:Dot(lookDir)

				if turnDot < 0.6 then
					local brakeForce = (1 - math.max(0, turnDot)) * TURN_DECEL * dt
					currentScalarSpeed = math.max(MIN_DRIFT_SPEED, currentScalarSpeed - brakeForce)
				else
					currentScalarSpeed = math.min(MAX_SPEED, currentScalarSpeed + (ACCELERATION * dt))
				end

				local targetVector = lookDir * currentScalarSpeed
				local lerpAlpha = math.clamp(TRACTION * dt, 0, 1)

				currentVelocityVector = currentVelocityVector:Lerp(targetVector, lerpAlpha)

				-- Keep the CFrame aligned straight (like the EXE)
				local targetCFrame = CFrame.lookAt(humanoidRootPart.Position, Vector3.new(humanoidRootPart.Position.X + lookDir.X, humanoidRootPart.Position.Y, humanoidRootPart.Position.Z + lookDir.Z))
				humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(targetCFrame, 0.8)

				local wallRay = workspace:Raycast(humanoidRootPart.Position, currentVelocityVector.Unit * 3.5, rayParams)
				local isHittingWall = false
				if wallRay and wallRay.Instance and wallRay.Instance.CanCollide and math.abs(wallRay.Normal.Y) < 0.5 then
					isHittingWall = true
				end

				if isHittingWall then
					bodyVelocity.VectorVelocity = Vector3.zero
					currentVelocityVector = Vector3.zero
					currentScalarSpeed = 0
				else
					bodyVelocity.VectorVelocity = currentVelocityVector
				end
			end
		end)
	end

	function dropDash.cancelDropDash()
		if not isRolling then return end
		isRolling = false

		if physicsConnection then physicsConnection:Disconnect() physicsConnection = nil end
		if jumpConnection then jumpConnection:Disconnect() jumpConnection = nil end
		if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end

		abilitiesUI.dropDash[1]:SetAttribute("active", false)
		animationsTable.dropDash:Stop(0.2)
		stats:SetAttribute("muteFootstepSounds", false)
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default

		abilityRemote:FireServer("sonicDropDashEnd")
	end
end

return dropDash
