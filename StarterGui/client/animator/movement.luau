local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local v0 = {}
local v1 = {
	"isDowned",
	"isDead",
	"isStunned"
}
local v2 = {
	"isDowned",
	"isDead",
	"isStunned"
}
local v3 = {}

local function checkMovementAttributes(v4, v5)
	local v6 = true
	for _, v8 in pairs(v4) do
		if v6 == true and v5:GetAttribute(v8) == true then
			v6 = false
		end
	end
	return v6
end

local function setWalkSpeed(v10, v11)
	if v11 <= 0 then
		v10.WalkSpeed = 0
		return
	end
	local character = v10.Parent
	local finalSpeed = v11
	if character and (character:GetAttribute("DivaDoll") or character:GetAttribute("IsRougePrime")) then
		if v11 > 22 then
			local isLMS = ReplicatedStorage:GetAttribute("LMSActive") == true
			local bonus = 0
			if isLMS then
				bonus = 6
			else
				bonus = 3
			end
			finalSpeed = finalSpeed + bonus
		end
	end
	v10.WalkSpeed = finalSpeed
end

v0.lockClimbingMovement = function(v13, v14, v15)
	local v16 = nil
	local v17 = nil
	v16 = v14.Climbing:Connect(function()
		if v13:GetAttribute("isClimbing") == false then
			local v18 = nil
			local v19 = nil
			for _, v21 in pairs(v15:GetChildren()) do
				if v21.ClassName == "LinearVelocity" then
					v21.Enabled = false
				end
			end
			v18 = v15.ChildAdded:Connect(function(v22)
				if v22.ClassName == "LinearVelocity" then
					v22.Enabled = true
				end
			end)
			v19 = v13:GetAttributeChangedSignal("isClimbing"):Connect(function()
				if v13:GetAttribute("isClimbing") == false then
					v19:Disconnect()
					v19 = nil
					v18:Disconnect()
					v18 = nil
					for _, v26 in pairs(v15:GetChildren()) do
						if v26.ClassName == "LinearVelocity" and v26.Enabled == false then
							v26.Enabled = true
						end
					end
				end
			end)
			v13:SetAttribute("isClimbing", true)
		end
	end)
	v17 = v14.StateChanged:Connect(function(v27)
		if v27 == Enum.HumanoidStateType.Climbing and v13:GetAttribute("isClimbing") == true then
			v13:SetAttribute("isClimbing", false)
		end
	end)
end

v0.setRunningMechanic = function(v28, v29, v30, v31, v32, v33, v34)
	local v35 = nil
	local v36 = nil
	local v37 = nil
	local v38 = false
	local v39 = v33.createMobileButton("run", "run", "runButton", false, v34, true)
	local l_runToggle_0 = v30:WaitForChild("runToggle")
	local function runningChecker(v41, v42)
		if v41 == "run" and checkMovementAttributes(v3, v29) == true then
			if v42 == Enum.UserInputState.Begin then
				v29:SetAttribute("isRunning", true)
				if v29:GetAttribute("canRun") == true and checkMovementAttributes(v3, v29) == true and v29:GetAttribute("canMove") == true and checkMovementAttributes(v2, v29) == true and v28:GetState() ~= Enum.HumanoidStateType.Climbing then
					setWalkSpeed(v28, v29:GetAttribute("runningSpeed"))
					return
				end
			elseif v42 == Enum.UserInputState.End then
				v29:SetAttribute("isRunning", false)
				if v29:GetAttribute("canRun") == true and checkMovementAttributes(v3, v29) == true and v29:GetAttribute("canMove") == true and checkMovementAttributes(v2, v29) == true and v28:GetState() ~= Enum.HumanoidStateType.Climbing then
					setWalkSpeed(v28, v29:GetAttribute("walkingSpeed"))
				end
			end
		end
	end
	local function runToggle(v44, v45)
		if v44 == "runToggle" and v45 == Enum.UserInputState.Begin then
			if v38 == false then
				v38 = true
				v39.button.ImageColor3 = Color3.fromRGB(0, 255, 0)
				runningChecker("run", Enum.UserInputState.Begin)
				return
			end
			v38 = false
			v39.button.ImageColor3 = Color3.fromRGB(255, 255, 255)
			runningChecker("run", Enum.UserInputState.End)
		end
	end
	local function setRunningType()
		if l_runToggle_0.Value == true then
			v31:UnbindAction("run")
			v31:BindAction("runToggle", runToggle, false, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL2)
			return
		end
		v31:UnbindAction("runToggle")
		v31:BindAction("run", runningChecker, false, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL2)
	end
	setRunningType()
	v35 = l_runToggle_0:GetPropertyChangedSignal("Value"):Connect(function()
		setRunningType()
	end)
	v36 = v39.button.MouseButton1Click:Connect(function()
		runToggle("runToggle", Enum.UserInputState.Begin)
	end)
	if v32.TouchEnabled then
		v39.Visible = true
	end
	v37 = v28.Died:Connect(function()
		v31:UnbindAction("run")
		v31:UnbindAction("runToggle")
	end)
end

v0.setMovementAttributes = function(v48, v49, v50, _)
	local v52 = false
	local v53 = nil
	local v54 = nil
	local v55 = nil
	local v56 = nil
	local v57 = nil
	local v58 = nil
	local v59 = nil
	local v60 = nil
	local v61 = nil
	local function checkExternalAttribute(v62)
		if v48:GetAttribute(v62) == true then
			v50.JumpPower = 0
			setWalkSpeed(v50, 0)
			return
		end
		if v48:GetAttribute(v62) == false then
			if checkMovementAttributes(v2, v48) == true and v48:GetAttribute("canMove") == true then
				if v48:GetAttribute("isRunning") == true then
					setWalkSpeed(v50, v48:GetAttribute("runningSpeed"))
				else
					setWalkSpeed(v50, v48:GetAttribute("walkingSpeed"))
				end
			end
			if v48:GetAttribute("canJump") == true and checkMovementAttributes(v1, v48) == true then
				v50.JumpPower = v48:GetAttribute("jumpPower")
			end
		end
	end
	v53 = v50.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Climbing and v52 == false then
			v52 = true
			setWalkSpeed(v50, v48:GetAttribute("climbingSpeed"))
			return
		end
		if newState ~= Enum.HumanoidStateType.Climbing and v52 == true then
			v52 = false
			if checkMovementAttributes(v2, v48) == true and v48:GetAttribute("canMove") == true then
				if v48:GetAttribute("canRun") == true and v48:GetAttribute("isRunning") == true then
					setWalkSpeed(v50, v48:GetAttribute("runningSpeed"))
				elseif v48:GetAttribute("isRunning") == false then
					setWalkSpeed(v50, v48:GetAttribute("walkingSpeed"))
				end
			end
		end
	end)
	v54 = v48:GetAttributeChangedSignal("runningSpeed"):Connect(function()
		if v48:GetAttribute("isRunning") == true and v48:GetAttribute("canMove") == true and v48:GetAttribute("canRun") == true and checkMovementAttributes(v2, v48) == true then
			setWalkSpeed(v50, v48:GetAttribute("runningSpeed"))
		end
	end)
	v55 = v48:GetAttributeChangedSignal("walkingSpeed"):Connect(function()
		if v48:GetAttribute("isRunning") == false and v48:GetAttribute("canMove") == true and checkMovementAttributes(v2, v48) == true then
			setWalkSpeed(v50, v48:GetAttribute("walkingSpeed"))
		end
	end)
	v56 = v48:GetAttributeChangedSignal("canMove"):Connect(function()
		if v48:GetAttribute("canMove") == false then
			setWalkSpeed(v50, 0)
			return
		end
		if v48:GetAttribute("canMove") == true and checkMovementAttributes(v2, v48) == true then
			if v48:GetAttribute("isRunning") == true and v49:FindFirstChild("grabbing") == nil then
				setWalkSpeed(v50, v48:GetAttribute("runningSpeed"))
			elseif v48:GetAttribute("isRunning") == false or v49:FindFirstChild("grabbing") then
				setWalkSpeed(v50, v48:GetAttribute("walkingSpeed"))
			end
		end
	end)
	v57 = v48:GetAttributeChangedSignal("canJump"):Connect(function()
		if v48:GetAttribute("canJump") == false then
			v50.JumpPower = 0
			return
		end
		if v48:GetAttribute("canJump") == true and checkMovementAttributes(v1, v48) == true then
			v50.UseJumpPower = true
			v50.JumpPower = v48:GetAttribute("jumpPower") or 63
		end
	end)
	v48:GetAttributeChangedSignal("jumpPower"):Connect(function()
		if v48:GetAttribute("canJump") ~= false and checkMovementAttributes(v1, v48) == true then
			v50.UseJumpPower = true
			v50.JumpPower = v48:GetAttribute("jumpPower") or 63
		end
	end)
	v58 = v48:GetAttributeChangedSignal("canRun"):Connect(function()
		if v48:GetAttribute("canRun") == false then
			if checkMovementAttributes(v2, v48) == true then
				setWalkSpeed(v50, v48:GetAttribute("walkingSpeed"))
				return
			end
		elseif v48:GetAttribute("canRun") == true and checkMovementAttributes(v2, v48) == true then
			if v48:GetAttribute("isRunning") == true then
				setWalkSpeed(v50, v48:GetAttribute("runningSpeed"))
				return
			end
			setWalkSpeed(v50, v48:GetAttribute("walkingSpeed"))
		end
	end)
	v59 = v48:GetAttributeChangedSignal("isDowned"):Connect(function()
		checkExternalAttribute("isDowned")
	end)
	v60 = v48:GetAttributeChangedSignal("isDead"):Connect(function()
		checkExternalAttribute("isDead")
	end)
	v61 = v48:GetAttributeChangedSignal("isStunned"):Connect(function()
		checkExternalAttribute("isStunned")
	end)
	local character = v50.Parent
	local DEFAULT_WALK_SPEED = 10
	local DEFAULT_RUN_SPEED = 30
	local LERP_ALPHA = 0.1
	RunService.Heartbeat:Connect(function()
		if not character or not character.Parent then return end
		if v48:GetAttribute("isDead") or v48:GetAttribute("isDowned") or v48:GetAttribute("isStunned") or character:HasTag("recentlyRevived") then
			return
		end
		local currentWalk = v48:GetAttribute("walkingSpeed")
		local currentRun = v48:GetAttribute("runningSpeed")
		local correctedStats = {}
		if currentWalk < DEFAULT_WALK_SPEED and currentWalk > 0 then
			local newWalk = math.lerp(currentWalk, DEFAULT_WALK_SPEED, LERP_ALPHA)
			if DEFAULT_WALK_SPEED - newWalk < 0.1 then newWalk = DEFAULT_WALK_SPEED end
			correctedStats.walkingSpeed = newWalk
		end
		if currentRun < DEFAULT_RUN_SPEED and currentRun > 0 then
			local newRun = math.lerp(currentRun, DEFAULT_RUN_SPEED, LERP_ALPHA)
			if DEFAULT_RUN_SPEED - newRun < 0.1 then newRun = DEFAULT_RUN_SPEED end
			correctedStats.runningSpeed = newRun
		end
		local hasSpeedBuff = false
		local buffTags = {
			"speedBoostEnabled", "boostedSpeedEnabled", "eggmanJetpackBoost",
			"speedRadiusBoost", "speedRadius", "SallyShieldBuff", "iframes",
			"invincibility", "dropDashing", "gliding", "heatWaveCharged",
			"shieldBoost", "teammateBoost", "hallucinating", "shot",
			"charging", "pushing", "flying", "slashing",
			"invisible", "revivedBoost",
			"thiefSpeedPhase1", "thiefSpeedPhase2", 
			"spinning", "thiefSpinning"             
		}
		for _, tag in ipairs(buffTags) do
			if character:HasTag(tag) then
				hasSpeedBuff = true
				break
			end
		end
		if character:GetAttribute("ShieldBoostActive") or character:GetAttribute("TornadoSpeedBuff") then
			hasSpeedBuff = true
		end
		if not hasSpeedBuff then
			local maxWalk = 16
			local maxRun = 30
			if character:HasTag("sonicexe") then maxRun = 45
			elseif character:HasTag("tailsdoll") then maxRun = 43
			elseif character:HasTag("kolossos") then maxRun = 41
			elseif character:HasTag("sallytrue") then maxRun = 41
			elseif character:HasTag("dante") then maxRun = 33 -- [DANTE · S58] pasiva: 31.5 / 33 en LMS (speedsBoosts)
			elseif character:HasTag("exe") then maxRun = 39 end 
			if currentWalk > maxWalk then
				correctedStats.walkingSpeed = maxWalk
			end
			if currentRun > maxRun then
				correctedStats.runningSpeed = maxRun
			end
		end
		if next(correctedStats) then
			for stat, value in pairs(correctedStats) do
				v48:SetAttribute(stat, value)
			end
		end
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if hrp and v50.FloorMaterial ~= Enum.Material.Air then
			local isBeingPushed = false
			for _, child in ipairs(hrp:GetChildren()) do
				if child:IsA("LinearVelocity") or child:IsA("VectorForce") or child:IsA("AlignPosition") then
					if child.Enabled then
						isBeingPushed = true
						break
					end
				elseif child:IsA("BodyVelocity") then
					if child.MaxForce.Magnitude > 0 then
						isBeingPushed = true
						break
					end
				end
			end

			-- [FIX] Añadimos dropDashing y peelingOut a la lista de ignorados en el suelo
			if not isBeingPushed and not character:HasTag("stunned") and not character:HasTag("knocked") and not character:HasTag("sliding") and not character:HasTag("rolling") and not character:HasTag("spinning") and not character:HasTag("thiefSpinning") and not character:HasTag("flying") and not character:HasTag("dropDashing") and not character:HasTag("peelingOut") then
				local currentVel = hrp.AssemblyLinearVelocity
				local targetVel = v50.MoveDirection * v50.WalkSpeed
				local newX = currentVel.X + (targetVel.X - currentVel.X) * 0.35
				local newZ = currentVel.Z + (targetVel.Z - currentVel.Z) * 0.35
				hrp.AssemblyLinearVelocity = Vector3.new(newX, currentVel.Y, newZ)
			end
		end
	end)

	local dj_Armed = false
	local dj_Used = false
	local dj_Cooldown = 0
	local dj_InputDebounce = false
	local flutterActive = false
	local flutterUsed = false
	local flutterBodyVelocity = nil
	local flutterSfx = nil
	local flutterAnimTrack = nil
	local animator = v50:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator", v50)
	end
	local flutterAnim = Instance.new("Animation")
	flutterAnim.AnimationId = "rbxassetid://71588626457294"
	if animator then
		flutterAnimTrack = animator:LoadAnimation(flutterAnim)
		flutterAnimTrack.Priority = Enum.AnimationPriority.Action2
		flutterAnimTrack.Looped = true
	end
	v50.Jumping:Connect(function(isActive)
		if isActive then
			local char = v50.Parent
			if char and (char:HasTag("rouge") or char:HasTag("eggman") or char:HasTag("fiona")) then
				dj_Armed = true
				dj_Used = false
			end
		end
	end)
	v50.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Landed then
			dj_Armed = false
			dj_Used = false
			flutterUsed = false
			if flutterActive then
				flutterActive = false
				if flutterBodyVelocity then flutterBodyVelocity:Destroy() flutterBodyVelocity = nil end
				if flutterSfx then flutterSfx:Destroy() flutterSfx = nil end
				if flutterAnimTrack then flutterAnimTrack:Stop(0.1) end
			end
		end
	end)

	local function handleSpecialJump()
		local char = v50.Parent
		if not char then return end
		if v48:GetAttribute("isDowned") or v48:GetAttribute("isStunned") or v48:GetAttribute("isDead") then return end
		local state = v50:GetState()
		local isInAir = (state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping)
		if (char:HasTag("rouge") or char:HasTag("eggman") or char:HasTag("fiona")) then
			if isInAir and dj_Armed and not dj_Used then
				local now = tick()
				if now < dj_Cooldown then return end
				if dj_InputDebounce then return end
				dj_InputDebounce = true
				task.wait()
				dj_InputDebounce = false
				local isLMS = ReplicatedStorage:GetAttribute("LMSActive") == true
				local cdTime = isLMS and 2.5 or 5
				dj_Used = true
				dj_Cooldown = now + cdTime
				local hrp = char.PrimaryPart
				if hrp then
					local moveDirection = v50.MoveDirection * v50.WalkSpeed
					local jumpForce = (v50.JumpPower > 0 and v50.JumpPower or 60) * 1.15
					hrp.AssemblyLinearVelocity = Vector3.new(moveDirection.X, jumpForce, moveDirection.Z)
					local sfx = Instance.new("Sound")
					sfx.SoundId = "rbxassetid://1295417556"
					sfx.Volume = 0.7
					sfx.Pitch = 1.4
					sfx.Parent = hrp
					sfx:Play()
					Debris:AddItem(sfx, 1.5)
				end
			end
		end
		if char:HasTag("cream") or char:HasTag("vanilla") then
			if isInAir then
				if flutterActive then
					flutterActive = false
					if flutterBodyVelocity then flutterBodyVelocity:Destroy() flutterBodyVelocity = nil end
					if flutterSfx then flutterSfx:Destroy() flutterSfx = nil end
					if flutterAnimTrack then flutterAnimTrack:Stop(0.2) end
				elseif not flutterUsed then
					flutterActive = true
					flutterUsed = true
					local hrp = char:FindFirstChild("HumanoidRootPart")
					if hrp then
						flutterBodyVelocity = Instance.new("LinearVelocity")
						flutterBodyVelocity.Name = "CreamFlutter"
						flutterBodyVelocity.Attachment0 = hrp:FindFirstChildOfClass("Attachment")
						flutterBodyVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
						flutterBodyVelocity.MaxAxesForce = Vector3.new(0, 30000, 0)
						flutterBodyVelocity.VectorVelocity = Vector3.new(0, -3.5, 0)
						flutterBodyVelocity.Parent = hrp
						flutterSfx = Instance.new("Sound")
						flutterSfx.Name = "FlutterSfx"
						flutterSfx.SoundId = "rbxassetid://134938414345603"
						flutterSfx.Volume = 0.6
						flutterSfx.Looped = true
						flutterSfx.Parent = hrp
						flutterSfx:Play()
						if flutterAnimTrack then flutterAnimTrack:Play(0.1) end
						task.spawn(function()
							while flutterActive and hrp and hrp.Parent do
								if v50.FloorMaterial ~= Enum.Material.Air or v50:GetState() == Enum.HumanoidStateType.Landed then
									break
								end
								if v48:GetAttribute("isStunned") or v48:GetAttribute("isDowned") then
									flutterActive = false
									if flutterBodyVelocity then flutterBodyVelocity:Destroy() end
									if flutterSfx then flutterSfx:Destroy() end
									if flutterAnimTrack then flutterAnimTrack:Stop() end
									break
								end
								task.wait(0.1)
							end
						end)
					end
				end
			end
		end
	end

	local activeTouch = nil
	local inputConnections = {}
	table.insert(inputConnections, UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe then return end
		if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
			-- [NUEVO] Si Amy presiona saltar y está siendo cargada, le exige al servidor que la suelte.
			if character and character:HasTag("CarriedBySonic") then
				ReplicatedStorage.remotes.actions:FireServer("requestPeelOutDrop")
			end
			handleSpecialJump()
		end
	end))

	task.spawn(function()
		local playerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
		local touchGui = playerGui:WaitForChild("TouchGui", 10)
		if touchGui then
			local touchControl = touchGui:WaitForChild("TouchControlFrame", 10)
			if touchControl then
				local jumpButton = touchControl:WaitForChild("JumpButton", 10)
				if jumpButton then
					table.insert(inputConnections, jumpButton.InputBegan:Connect(function(input)
						if activeTouch then return end
						if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
							activeTouch = input
							-- [NUEVO] Soporte en pantalla táctil para la misma acción
							if character and character:HasTag("CarriedBySonic") then
								ReplicatedStorage.remotes.actions:FireServer("requestPeelOutDrop")
							end
							handleSpecialJump()
						end
					end))
					table.insert(inputConnections, jumpButton.InputEnded:Connect(function(input)
						if input == activeTouch then
							activeTouch = nil
						end
					end))
				end
			end
		end
	end)

	table.insert(inputConnections, v50.Died:Connect(function()
		for _, conn in ipairs(inputConnections) do
			if conn then conn:Disconnect() end
		end
		table.clear(inputConnections)
		activeTouch = nil
	end))
end

v0.setSpeedAttributes = function(v65, v66)
	v66.Running:Connect(function(v67)
		v65:SetAttribute("currentSpeed", v67)
	end)
end
return v0