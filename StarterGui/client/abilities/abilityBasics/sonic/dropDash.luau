local v0 = {}
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

v0.setDropDash = function(character, hrp, humanoid, cooldownsFolder, abilityRemote, abilitiesUI, animationsTable, shortcuts, debris, stats)
	local isRolling = false
	local isBouncing = false
	local hasLanded = false
	local isJumping = false
	local bodyVel = nil
	local physicsConnection = nil
	local jumpConnection = nil

	local isFadingMesh = false

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = {character}

	local function GetSlopeData()
		local downRay = workspace:Raycast(hrp.Position, Vector3.new(0, -6, 0), rayParams)
		if downRay then
			local surfaceNormal = downRay.Normal
			local forwardVector = hrp.CFrame.LookVector
			local rightVector = forwardVector:Cross(surfaceNormal)
			local slopeForward = surfaceNormal:Cross(rightVector)
			return slopeForward, surfaceNormal, downRay.Distance
		end
		local camDir = workspace.CurrentCamera.CFrame.LookVector
		camDir = Vector3.new(camDir.X, 0, camDir.Z).Unit
		return camDir, nil, nil
	end

	v0.dropDash = function(inputState)
		if inputState == Enum.UserInputState.Begin then
			if not isRolling and shortcuts.checkForCooldowns(cooldownsFolder, "sonicDropDashCooldown") == false and abilitiesUI.peelOut[1]:GetAttribute("active") == false and abilitiesUI.peelOut[1]:GetAttribute("charging") == false then
				shortcuts.secureLocalCooldowns(cooldownsFolder, "sonicDropDashCooldown")
				v0.callDropDash()
			end
		end
	end

	v0.callDropDash = function()
		isRolling = true
		isBouncing = false
		isJumping = false
		hasLanded = false

		abilitiesUI.dropDash[1]:SetAttribute("active", true)
		animationsTable.dropDash.Priority = Enum.AnimationPriority.Action4
		animationsTable.dropDash:Play(0.5)
		stats:SetAttribute("muteFootstepSounds", true)

		-- Notificar al servidor para activar efectos y ocultar cuerpo
		abilityRemote:FireServer("sonicDropDashStart")

		isFadingMesh = false

		local startTime = tick()
		local MAX_SPEED = 65
		local currentScalarSpeed = 20
		local ACCELERATION = 43.3      
		local TURN_DECEL = 45          
		local MIN_DRIFT_SPEED = 25     
		local TRACTION = 4.5           

		local currentVelocityVector = hrp.CFrame.LookVector * currentScalarSpeed
		local hitCount = 0

		-- FÍSICAS MODERNAS (Iguales a las del EXE para evitar fricción y rebotes)
		bodyVel = Instance.new("LinearVelocity")
		bodyVel.Name = "DropDashVel"
		bodyVel.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
		bodyVel.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		bodyVel.MaxAxesForce = Vector3.new(0, 0, 0)
		bodyVel.Parent = hrp

		local _, normal, dist = GetSlopeData()
		if (normal ~= nil) or (dist and dist < 5) then
			isJumping = true
			humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
			hrp.CFrame = hrp.CFrame + Vector3.new(0, 1, 0)
			currentVelocityVector = hrp.CFrame.LookVector * MAX_SPEED
			hrp.AssemblyLinearVelocity = Vector3.new(currentVelocityVector.X, 60, currentVelocityVector.Z)
			task.delay(0.35, function() isJumping = false end)
		else
			currentVelocityVector = hrp.CFrame.LookVector * MAX_SPEED
		end

		jumpConnection = UserInputService.JumpRequest:Connect(function()
			if isRolling and hasLanded then
				local _, jNormal, jDist = GetSlopeData()
				if (jNormal or (jDist and jDist < 6)) and not isJumping then
					isJumping = true
					hrp.AssemblyLinearVelocity = Vector3.new(currentVelocityVector.X, 70, currentVelocityVector.Z)
					if bodyVel then bodyVel.MaxAxesForce = Vector3.new(0, 0, 0) end
					task.delay(0.3, function() isJumping = false end)
				end
			end
		end)

		physicsConnection = RunService.Heartbeat:Connect(function(dt)
			if not isRolling or not character.Parent or humanoid.Health <= 0 or character:HasTag("stunned") then
				v0.cancelDropDash()
				return
			end

			local elapsedTime = tick() - startTime

			-- Desvanecer mesh al segundo 6
			if hasLanded and elapsedTime > 6 and not isFadingMesh then
				isFadingMesh = true
				abilityRemote:FireServer("sonicDropDashFade")
			end

			if hasLanded and (elapsedTime > 7) then
				v0.cancelDropDash()
				return
			end

			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			local slopeDir, surfaceNormal, distToGround = GetSlopeData()
			local camLook = workspace.CurrentCamera.CFrame.LookVector
			local lookDir = Vector3.new(camLook.X, 0, camLook.Z).Unit

			local isGrounded = (surfaceNormal ~= nil) and (distToGround and distToGround < 4)
			if hrp.AssemblyLinearVelocity.Y < 0 then
				lastYVelocity = hrp.AssemblyLinearVelocity.Y
			end

			if not hasLanded then
				if hrp.AssemblyLinearVelocity.Y > 5 then
					if bodyVel then bodyVel.MaxAxesForce = Vector3.new(0, 0, 0) end
					local targetCFrame = CFrame.lookAt(hrp.Position, hrp.Position + lookDir)
					hrp.CFrame = hrp.CFrame:Lerp(targetCFrame, 0.5)
					currentVelocityVector = hrp.AssemblyLinearVelocity * Vector3.new(1,0,1)
					return
				end

				if isGrounded and not isJumping then
					if lastYVelocity < -40 then
						local bouncePower = math.abs(lastYVelocity) * 0.35
						hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, bouncePower, hrp.AssemblyLinearVelocity.Z)
						abilityRemote:FireServer("playSpindashSound", "spindashDrop")
						lastYVelocity = 0
						return
					else
						hasLanded = true
						startTime = tick()
						if bodyVel then bodyVel.MaxAxesForce = Vector3.new(100000, 0, 100000) end

						local landVel = hrp.AssemblyLinearVelocity * Vector3.new(1,0,1)
						if landVel.Magnitude > 20 then
							currentVelocityVector = landVel
							currentScalarSpeed = landVel.Magnitude
						else
							currentVelocityVector = lookDir * currentScalarSpeed
						end
					end
				else
					if bodyVel then bodyVel.MaxAxesForce = Vector3.new(0, 0, 0) end
					local targetCFrame = CFrame.lookAt(hrp.Position, hrp.Position + lookDir)
					hrp.CFrame = hrp.CFrame:Lerp(targetCFrame, 0.5)
					return
				end
			end

			-- [FIX] ELIMINADO EL FORZADO DE ESTADO RUNNING EN EL SUELO (Causa del tembleque vertical)

			if isBouncing and bodyVel then
				bodyVel.MaxAxesForce = Vector3.new(100000, 0, 100000)
				return
			end

			local moveDirNorm = currentVelocityVector.Unit
			if moveDirNorm.Magnitude == 0 then moveDirNorm = hrp.CFrame.LookVector end
			local hitRay = workspace:Raycast(hrp.Position, moveDirNorm * 3.5, rayParams)

			if hitRay and hitRay.Instance and not isBouncing then
				local targetModel = hitRay.Instance:FindFirstAncestorOfClass("Model")
				if targetModel and targetModel:FindFirstChild("Humanoid") and targetModel ~= character then
					if targetModel:HasTag("exe") or targetModel:HasTag("minion") or targetModel:HasTag("decoy") then
						hitCount = hitCount + 1
						isBouncing = true
						abilityRemote:FireServer("sonicDropDashHit", targetModel)

						if hitCount >= 3 then
							if bodyVel then bodyVel:Destroy() bodyVel = nil end
							hrp.Velocity = (moveDirNorm * -60) + Vector3.new(0, 35, 0)
							v0.cancelDropDash()
							return
						else
							if bodyVel then
								bodyVel.MaxAxesForce = Vector3.new(100000, 0, 100000)
								bodyVel.VectorVelocity = -moveDirNorm * 45
								hrp.AssemblyLinearVelocity = Vector3.new(0, 25, 0)
							end
							currentScalarSpeed = currentScalarSpeed * 0.8
							currentVelocityVector = -moveDirNorm * 45
							task.delay(0.35, function() if isRolling then isBouncing = false end end)
							return
						end
					end
				end
			end

			if bodyVel and not isBouncing and hasLanded then
				bodyVel.MaxAxesForce = Vector3.new(100000, 0, 100000)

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

				-- Estabilizar alineación de CFrame recta (Como el EXE)
				local targetCFrame = CFrame.lookAt(hrp.Position, Vector3.new(hrp.Position.X + lookDir.X, hrp.Position.Y, hrp.Position.Z + lookDir.Z))
				hrp.CFrame = hrp.CFrame:Lerp(targetCFrame, 0.8)

				local wallRay = workspace:Raycast(hrp.Position, currentVelocityVector.Unit * 3.5, rayParams)
				local isHittingWall = false
				if wallRay and wallRay.Instance and wallRay.Instance.CanCollide and math.abs(wallRay.Normal.Y) < 0.5 then
					isHittingWall = true
				end

				if isHittingWall then
					bodyVel.VectorVelocity = Vector3.zero
					currentVelocityVector = Vector3.zero
					currentScalarSpeed = 0 
				else
					bodyVel.VectorVelocity = currentVelocityVector
				end
			end
		end)
	end

	v0.cancelDropDash = function()
		if not isRolling then return end
		isRolling = false

		if physicsConnection then physicsConnection:Disconnect() physicsConnection = nil end
		if jumpConnection then jumpConnection:Disconnect() jumpConnection = nil end
		if bodyVel then bodyVel:Destroy() bodyVel = nil end

		abilitiesUI.dropDash[1]:SetAttribute("active", false)
		animationsTable.dropDash:Stop(0.2)
		stats:SetAttribute("muteFootstepSounds", false)
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default

		abilityRemote:FireServer("sonicDropDashEnd")
	end
end

return v0