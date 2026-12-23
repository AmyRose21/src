local v0 = {}
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

v0.setPeelOut = function(character, hrp, humanoid, cooldownsFolder, abilityRemote, abilitiesUI, animationsTable, shortcuts, debris, stats)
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
	rayParams.FilterDescendantsInstances = {character}
	local trail

	CollectionService:GetInstanceRemovedSignal("CarryingAmy"):Connect(function(char)
		if char == character then
			currentlyCarrying = nil
		end
	end)

	-- TU LÓGICA: Sincronización y transición dinámica de animaciones en 0.1s
	CollectionService:GetInstanceAddedSignal("CarryingAmy"):Connect(function(char)
		if char == character then
			isCarryingAtStart = true
			if isDashing or isCharging then
				if animationsTable.peelOutRun then
					animationsTable.peelOutRun:Stop(0.1) -- Detiene la de correr
				end
				if not carryAnimTrack then
					local carryAnim = Instance.new("Animation")
					carryAnim.AnimationId = "rbxassetid://104020614200355"
					carryAnimTrack = humanoid:WaitForChild("Animator"):LoadAnimation(carryAnim)
					carryAnimTrack.Priority = Enum.AnimationPriority.Action4
					carryAnimTrack.Looped = true
				end
				carryAnimTrack:Play(0.1) -- Transición suave hacia los brazos arriba
				carryAnimTrack:AdjustSpeed(isDashing and 5.5 or 0.1)
			end
		end
	end)

	local function setupTrail()
		trail = hrp:FindFirstChild("PeelOutTrail")
		if not trail then
			local att0 = Instance.new("Attachment", hrp)
			att0.Position = Vector3.new(0, 1, 0)
			local att1 = Instance.new("Attachment", hrp)
			att1.Position = Vector3.new(0, -1, 0)
			trail = Instance.new("Trail", hrp)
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
		local downRay = workspace:Raycast(hrp.Position, Vector3.new(0, -6, 0), rayParams)
		if downRay then
			local surfaceNormal = downRay.Normal
			local forwardVector = hrp.CFrame.LookVector
			local rightVector = forwardVector:Cross(surfaceNormal)
			local slopeForward = surfaceNormal:Cross(rightVector)
			return slopeForward, surfaceNormal, downRay.Distance
		end
		local camDir = workspace.CurrentCamera.CFrame.LookVector
		return Vector3.new(camDir.X, 0, camDir.Z).Unit, nil, nil
	end

	v0.peelOut = function(inputState)
		if inputState == Enum.UserInputState.Begin then
			if not isCharging and not isDashing and shortcuts.checkForCooldowns(cooldownsFolder, "sonicPeelOutCooldown") == false and abilitiesUI.dropDash[1]:GetAttribute("active") == false and abilitiesUI.peelOut[1]:GetAttribute("charging") == false then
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
						v0.startDash()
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

	v0.startDash = function()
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
		
		local bodyVel = Instance.new("BodyVelocity")
		bodyVel.Name = "PeelOutVel"
		bodyVel.MaxForce = Vector3.new(100000, 100000, 100000)
		bodyVel.Parent = hrp
		
		physicsConnection = RunService.Heartbeat:Connect(function(dt)
			if not isDashing or not character.Parent or humanoid.Health <= 0 then
				v0.cancelDash()
				return
			end
			if tick() - dashStartTime > 7 then
				v0.cancelDash()
				return
			end
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			local slopeDir, surfaceNormal, distToGround = GetSlopeData()
			local camLook = workspace.CurrentCamera.CFrame.LookVector
			local lookDir = Vector3.new(camLook.X, 0, camLook.Z).Unit
			
			if humanoid.MoveDirection.Magnitude > 0 then
				lookDir = humanoid.MoveDirection.Unit
			end
			bodyVel.MaxForce = Vector3.new(100000, 0, 100000)
			
			local wallRay = workspace:Raycast(hrp.Position, lookDir * 3.5, rayParams)
			local isHittingWall = false
			if wallRay and wallRay.Instance and wallRay.Instance.CanCollide and math.abs(wallRay.Normal.Y) < 0.5 then
				isHittingWall = true
			end
			if isHittingWall then
				bodyVel.Velocity = Vector3.zero
			else
				bodyVel.Velocity = lookDir * PEEL_SPEED
			end
			
			-- [FIX ESTABILIDAD] Mantener el HRP erguido de frente (como el Spindash del EXE)
			-- Eliminamos la inclinación con el suelo para evitar rebotes y colisiones chuecas
			local targetCFrame = CFrame.lookAt(hrp.Position, Vector3.new(hrp.Position.X + lookDir.X, hrp.Position.Y, hrp.Position.Z + lookDir.Z))
			hrp.CFrame = hrp.CFrame:Lerp(targetCFrame, 0.5)
			
			if character:GetAttribute("IsSonicPrime") or character:HasTag("sonic") then
				local isLMS = game:GetService("ReplicatedStorage"):GetAttribute("LMSActive") == true
				local pickupRadius = isLMS and 14.4 or 12
				local parts = workspace:GetPartBoundsInRadius(hrp.Position, pickupRadius)

				for _, p in pairs(parts) do
					local model = p:FindFirstAncestorOfClass("Model") 
					-- Ignorar a los señuelos (decoys)
					if model and model ~= character and not model:HasTag("decoy") then
						local isDummy = (model:HasTag("Dummy") or string.find(model.Name, "Dummy")) and game:GetService("RunService"):IsStudio()

						if model:GetAttribute("IsAmyPrime") or isDummy then
							-- EVITAR AGARRAR SI YA ESTÁ SIENDO CARGADA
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

	v0.cancelDash = function()
		isCharging = false
		isDashing = false
		if renderConnection then renderConnection:Disconnect() renderConnection = nil end
		if physicsConnection then physicsConnection:Disconnect() physicsConnection = nil end
		local vel = hrp:FindFirstChild("PeelOutVel")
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
return v0