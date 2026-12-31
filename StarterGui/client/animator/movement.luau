--[[
    ANIMATOR · MOVEMENT  (client side)

    Walk speed / jump power bookkeeping for the local character. animator/init.luau calls
    lockClimbingMovement, setRunningMechanic, setMovementAttributes and setSpeedAttributes once,
    right after the character morphs. They only set things up (signal connections, the run action
    binding, the mobile run button, a Heartbeat loop); the WalkSpeed is always written through
    setWalkSpeed (adds the DivaDoll / IsRougePrime running bonus).

    checkMovementAttributes(attributeNames, stats) returns false when any of the listed
    attributes is true on stats. Three fixed lists are used: jumpBlockingAttributes and
    moveBlockingAttributes (both { isDowned, isDead, isStunned }) and runBlockingAttributes
    (an empty table, so that check always passes).

    lockClimbingMovement(...) arguments (from the real call site in animator/init.luau):
      stats                Instance    PlayerGui.stats (attribute store): owns "isClimbing"
      humanoid             Humanoid    Climbing / StateChanged signals
      humanoidRootPart     Part        its LinearVelocity children are frozen while climbing

    setRunningMechanic(...) arguments (from the real call site in animator/init.luau):
      humanoid             Humanoid    GetState / Died
      stats                Instance    attribute store: isRunning, canRun, canMove, runningSpeed,
                                       walkingSpeed
      displaySettings      Instance    displayStats.<player>.settings (value object "runToggle":
                                       true = the run key toggles, false = hold)
      contextActionService ContextActionService (binds "run" / "runToggle" to LeftShift / ButtonL2)
      userInputService     UserInputService (TouchEnabled shows the mobile run button)
      mobileButtons        module      client mobileButtons (createMobileButton)
      hud                  Instance    parent of the mobile run button

    setMovementAttributes(...) arguments (from the real call site in animator/init.luau):
      stats                Instance    attribute store: walkingSpeed, runningSpeed, canMove, canRun,
                                       canJump, jumpPower, climbingSpeed, isRunning, isDowned,
                                       isDead, isStunned
      display              Instance    displayPlayers.<player> (a "grabbing" child blocks running)
      humanoid             Humanoid    WalkSpeed / JumpPower are written here
      _                    module      animator/shortcuts (not used here)

    setSpeedAttributes(...) arguments (from the real call site in animator/init.luau):
      stats                Instance    attribute store: receives "currentSpeed" (humanoid speed)
      humanoid             Humanoid    Running signal

    The Spanish comments of the original were translated to English.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local movement = {}
local jumpBlockingAttributes = {
	"isDowned",
	"isDead",
	"isStunned"
}
local moveBlockingAttributes = {
	"isDowned",
	"isDead",
	"isStunned"
}
local runBlockingAttributes = {}

local function checkMovementAttributes(attributeNames, stats)
	local canAct = true
	for _, attributeName in pairs(attributeNames) do
		if canAct == true and stats:GetAttribute(attributeName) == true then
			canAct = false
		end
	end
	return canAct
end

-- [S72 · SPEED LEDGER] speedKind: "run" when the value is the running speed, anything else = walking.
	-- The server publishes the active speed boosts of the character as attributes
	-- (SpeedScaleWalk / SpeedScaleRun, see Server/modules/speedEffects.luau); the
	-- raw attributes of stats stay UNBOOSTED, so slows and restores of every
	-- ability keep working on the real base and can no longer drift.
	local function setWalkSpeed(humanoid, speed, speedKind)
	if speed <= 0 then
		humanoid.WalkSpeed = 0
		return
	end
	local character = humanoid.Parent
	local finalSpeed = speed
	local scale = character and character:GetAttribute(speedKind == "run" and "SpeedScaleRun" or "SpeedScaleWalk")
	if type(scale) == "number" and scale > 0 and scale < 10 then
		finalSpeed = finalSpeed * scale
	end
	if character and (character:GetAttribute("DivaDoll") or character:GetAttribute("IsRougePrime")) then
		if speed > 22 then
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
	humanoid.WalkSpeed = finalSpeed
end

function movement.lockClimbingMovement(stats, humanoid, humanoidRootPart)
	local climbingConnection = nil
	local stateChangedConnection = nil
	climbingConnection = humanoid.Climbing:Connect(function()
		if stats:GetAttribute("isClimbing") == false then
			local childAddedConnection = nil
			local isClimbingChangedConnection = nil
			for _, child in pairs(humanoidRootPart:GetChildren()) do
				if child.ClassName == "LinearVelocity" then
					child.Enabled = false
				end
			end
			childAddedConnection = humanoidRootPart.ChildAdded:Connect(function(newChild)
				if newChild.ClassName == "LinearVelocity" then
					newChild.Enabled = true
				end
			end)
			isClimbingChangedConnection = stats:GetAttributeChangedSignal("isClimbing"):Connect(function()
				if stats:GetAttribute("isClimbing") == false then
					isClimbingChangedConnection:Disconnect()
					isClimbingChangedConnection = nil
					childAddedConnection:Disconnect()
					childAddedConnection = nil
					for _, child in pairs(humanoidRootPart:GetChildren()) do
						if child.ClassName == "LinearVelocity" and child.Enabled == false then
							child.Enabled = true
						end
					end
				end
			end)
			stats:SetAttribute("isClimbing", true)
		end
	end)
	-- Humanoid.StateChanged passes (oldState, newState): the flag is dropped once climbing ended
	stateChangedConnection = humanoid.StateChanged:Connect(function(oldState)
		if oldState == Enum.HumanoidStateType.Climbing and stats:GetAttribute("isClimbing") == true then
			stats:SetAttribute("isClimbing", false)
		end
	end)
end

function movement.setRunningMechanic(humanoid, stats, displaySettings, contextActionService, userInputService, mobileButtons, hud)
	local runToggleChangedConnection = nil
	local runButtonClickedConnection = nil
	local diedConnection = nil
	local toggleActive = false
	local runButton = mobileButtons.createMobileButton("run", "run", "runButton", false, hud, true)
	local runToggleSetting = displaySettings:WaitForChild("runToggle")
	local function runningChecker(actionName, inputState)
		if actionName == "run" and checkMovementAttributes(runBlockingAttributes, stats) == true then
			if inputState == Enum.UserInputState.Begin then
				stats:SetAttribute("isRunning", true)
				if stats:GetAttribute("canRun") == true and checkMovementAttributes(runBlockingAttributes, stats) == true and stats:GetAttribute("canMove") == true and checkMovementAttributes(moveBlockingAttributes, stats) == true and humanoid:GetState() ~= Enum.HumanoidStateType.Climbing then
					setWalkSpeed(humanoid, stats:GetAttribute("runningSpeed"), "run")
					return
				end
			elseif inputState == Enum.UserInputState.End then
				stats:SetAttribute("isRunning", false)
				if stats:GetAttribute("canRun") == true and checkMovementAttributes(runBlockingAttributes, stats) == true and stats:GetAttribute("canMove") == true and checkMovementAttributes(moveBlockingAttributes, stats) == true and humanoid:GetState() ~= Enum.HumanoidStateType.Climbing then
					setWalkSpeed(humanoid, stats:GetAttribute("walkingSpeed"))
				end
			end
		end
	end
	local function runToggle(actionName, inputState)
		if actionName == "runToggle" and inputState == Enum.UserInputState.Begin then
			if toggleActive == false then
				toggleActive = true
				runButton.button.ImageColor3 = Color3.fromRGB(0, 255, 0)
				runningChecker("run", Enum.UserInputState.Begin)
				return
			end
			toggleActive = false
			runButton.button.ImageColor3 = Color3.fromRGB(255, 255, 255)
			runningChecker("run", Enum.UserInputState.End)
		end
	end
	local function setRunningType()
		if runToggleSetting.Value == true then
			contextActionService:UnbindAction("run")
			contextActionService:BindAction("runToggle", runToggle, false, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL2)
			return
		end
		contextActionService:UnbindAction("runToggle")
		contextActionService:BindAction("run", runningChecker, false, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL2)
	end
	setRunningType()
	runToggleChangedConnection = runToggleSetting:GetPropertyChangedSignal("Value"):Connect(function()
		setRunningType()
	end)
	runButtonClickedConnection = runButton.button.MouseButton1Click:Connect(function()
		runToggle("runToggle", Enum.UserInputState.Begin)
	end)
	if userInputService.TouchEnabled then
		runButton.Visible = true
	end
	diedConnection = humanoid.Died:Connect(function()
		contextActionService:UnbindAction("run")
		contextActionService:UnbindAction("runToggle")
	end)
end

function movement.setMovementAttributes(stats, display, humanoid, _)
	local isClimbing = false
	local stateChangedConnection = nil
	local runningSpeedChangedConnection = nil
	local walkingSpeedChangedConnection = nil
	local canMoveChangedConnection = nil
	local canJumpChangedConnection = nil
	local canRunChangedConnection = nil
	local isDownedChangedConnection = nil
	local isDeadChangedConnection = nil
	local isStunnedChangedConnection = nil
	local function checkExternalAttribute(attributeName)
		if stats:GetAttribute(attributeName) == true then
			humanoid.JumpPower = 0
			setWalkSpeed(humanoid, 0)
			return
		end
		if stats:GetAttribute(attributeName) == false then
			if checkMovementAttributes(moveBlockingAttributes, stats) == true and stats:GetAttribute("canMove") == true then
				if stats:GetAttribute("isRunning") == true then
					setWalkSpeed(humanoid, stats:GetAttribute("runningSpeed"), "run")
				else
					setWalkSpeed(humanoid, stats:GetAttribute("walkingSpeed"))
				end
			end
			if stats:GetAttribute("canJump") == true and checkMovementAttributes(jumpBlockingAttributes, stats) == true then
				humanoid.JumpPower = stats:GetAttribute("jumpPower")
			end
		end
	end
	stateChangedConnection = humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Climbing and isClimbing == false then
			isClimbing = true
			setWalkSpeed(humanoid, stats:GetAttribute("climbingSpeed"))
			return
		end
		if newState ~= Enum.HumanoidStateType.Climbing and isClimbing == true then
			isClimbing = false
			if checkMovementAttributes(moveBlockingAttributes, stats) == true and stats:GetAttribute("canMove") == true then
				if stats:GetAttribute("canRun") == true and stats:GetAttribute("isRunning") == true then
					setWalkSpeed(humanoid, stats:GetAttribute("runningSpeed"), "run")
				elseif stats:GetAttribute("isRunning") == false then
					setWalkSpeed(humanoid, stats:GetAttribute("walkingSpeed"))
				end
			end
		end
	end)
	runningSpeedChangedConnection = stats:GetAttributeChangedSignal("runningSpeed"):Connect(function()
		if stats:GetAttribute("isRunning") == true and stats:GetAttribute("canMove") == true and stats:GetAttribute("canRun") == true and checkMovementAttributes(moveBlockingAttributes, stats) == true then
			setWalkSpeed(humanoid, stats:GetAttribute("runningSpeed"), "run")
		end
	end)
	walkingSpeedChangedConnection = stats:GetAttributeChangedSignal("walkingSpeed"):Connect(function()
		if stats:GetAttribute("isRunning") == false and stats:GetAttribute("canMove") == true and checkMovementAttributes(moveBlockingAttributes, stats) == true then
			setWalkSpeed(humanoid, stats:GetAttribute("walkingSpeed"))
		end
	end)
	canMoveChangedConnection = stats:GetAttributeChangedSignal("canMove"):Connect(function()
		if stats:GetAttribute("canMove") == false then
			setWalkSpeed(humanoid, 0)
			return
		end
		if stats:GetAttribute("canMove") == true and checkMovementAttributes(moveBlockingAttributes, stats) == true then
			if stats:GetAttribute("isRunning") == true and display:FindFirstChild("grabbing") == nil then
				setWalkSpeed(humanoid, stats:GetAttribute("runningSpeed"), "run")
			elseif stats:GetAttribute("isRunning") == false or display:FindFirstChild("grabbing") then
				setWalkSpeed(humanoid, stats:GetAttribute("walkingSpeed"))
			end
		end
	end)
	canJumpChangedConnection = stats:GetAttributeChangedSignal("canJump"):Connect(function()
		if stats:GetAttribute("canJump") == false then
			humanoid.JumpPower = 0
			return
		end
		if stats:GetAttribute("canJump") == true and checkMovementAttributes(jumpBlockingAttributes, stats) == true then
			humanoid.UseJumpPower = true
			humanoid.JumpPower = stats:GetAttribute("jumpPower") or 63
		end
	end)
	stats:GetAttributeChangedSignal("jumpPower"):Connect(function()
		if stats:GetAttribute("canJump") ~= false and checkMovementAttributes(jumpBlockingAttributes, stats) == true then
			humanoid.UseJumpPower = true
			humanoid.JumpPower = stats:GetAttribute("jumpPower") or 63
		end
	end)
	canRunChangedConnection = stats:GetAttributeChangedSignal("canRun"):Connect(function()
		if stats:GetAttribute("canRun") == false then
			if checkMovementAttributes(moveBlockingAttributes, stats) == true then
				setWalkSpeed(humanoid, stats:GetAttribute("walkingSpeed"))
				return
			end
		elseif stats:GetAttribute("canRun") == true and checkMovementAttributes(moveBlockingAttributes, stats) == true then
			if stats:GetAttribute("isRunning") == true then
				setWalkSpeed(humanoid, stats:GetAttribute("runningSpeed"), "run")
				return
			end
			setWalkSpeed(humanoid, stats:GetAttribute("walkingSpeed"))
		end
	end)
	isDownedChangedConnection = stats:GetAttributeChangedSignal("isDowned"):Connect(function()
		checkExternalAttribute("isDowned")
	end)
	isDeadChangedConnection = stats:GetAttributeChangedSignal("isDead"):Connect(function()
		checkExternalAttribute("isDead")
	end)
	isStunnedChangedConnection = stats:GetAttributeChangedSignal("isStunned"):Connect(function()
		checkExternalAttribute("isStunned")
	end)
	local character = humanoid.Parent
	-- [S72 · SPEED LEDGER] when the server changes a boost (starts or expires) the real
	-- WalkSpeed is written again with the new multiplier; the raw speed is untouched.
	local function reapplySpeed()
		if stats:GetAttribute("canMove") == false then
			setWalkSpeed(humanoid, 0)
			return
		end
		if checkMovementAttributes(moveBlockingAttributes, stats) == false then
			return -- stunned / downed / dead: the freeze of that state stays
		end
		if isClimbing == true then
			setWalkSpeed(humanoid, stats:GetAttribute("climbingSpeed"))
		elseif stats:GetAttribute("isRunning") == true and stats:GetAttribute("canRun") == true and display:FindFirstChild("grabbing") == nil then
			setWalkSpeed(humanoid, stats:GetAttribute("runningSpeed"), "run")
		else
			setWalkSpeed(humanoid, stats:GetAttribute("walkingSpeed"))
		end
	end
	character:GetAttributeChangedSignal("SpeedScaleWalk"):Connect(reapplySpeed)
	character:GetAttributeChangedSignal("SpeedScaleRun"):Connect(reapplySpeed)
	local DEFAULT_WALK_SPEED = 10
	local DEFAULT_RUN_SPEED = 30
	local LERP_ALPHA = 0.1
	RunService.Heartbeat:Connect(function()
		if not character or not character.Parent then return end
		if stats:GetAttribute("isDead") or stats:GetAttribute("isDowned") or stats:GetAttribute("isStunned") or character:HasTag("recentlyRevived") then
			return
		end
		local currentWalk = stats:GetAttribute("walkingSpeed")
		local currentRun = stats:GetAttribute("runningSpeed")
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
				stats:SetAttribute(stat, value)
			end
		end
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if hrp and humanoid.FloorMaterial ~= Enum.Material.Air then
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

			-- [FIX] dropDashing and peelingOut added to the list of tags ignored while on the ground
			if not isBeingPushed and not character:HasTag("stunned") and not character:HasTag("knocked") and not character:HasTag("sliding") and not character:HasTag("rolling") and not character:HasTag("spinning") and not character:HasTag("thiefSpinning") and not character:HasTag("flying") and not character:HasTag("dropDashing") and not character:HasTag("peelingOut") then
				local currentVel = hrp.AssemblyLinearVelocity
				local targetVel = humanoid.MoveDirection * humanoid.WalkSpeed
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
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator", humanoid)
	end
	local flutterAnim = Instance.new("Animation")
	flutterAnim.AnimationId = "rbxassetid://71588626457294"
	if animator then
		flutterAnimTrack = animator:LoadAnimation(flutterAnim)
		flutterAnimTrack.Priority = Enum.AnimationPriority.Action2
		flutterAnimTrack.Looped = true
	end
	humanoid.Jumping:Connect(function(isActive)
		if isActive then
			local char = humanoid.Parent
			if char and (char:HasTag("rouge") or char:HasTag("eggman") or char:HasTag("fiona")) then
				dj_Armed = true
				dj_Used = false
			end
		end
	end)
	humanoid.StateChanged:Connect(function(_, newState)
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
		local char = humanoid.Parent
		if not char then return end
		if stats:GetAttribute("isDowned") or stats:GetAttribute("isStunned") or stats:GetAttribute("isDead") then return end
		local state = humanoid:GetState()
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
					local moveDirection = humanoid.MoveDirection * humanoid.WalkSpeed
					local jumpForce = (humanoid.JumpPower > 0 and humanoid.JumpPower or 60) * 1.15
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
								if humanoid.FloorMaterial ~= Enum.Material.Air or humanoid:GetState() == Enum.HumanoidStateType.Landed then
									break
								end
								if stats:GetAttribute("isStunned") or stats:GetAttribute("isDowned") then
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
	table.insert(inputConnections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
			-- [NEW] When Amy presses jump while being carried, she asks the server to drop her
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
							-- [NEW] Touch screen support for the same action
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

	table.insert(inputConnections, humanoid.Died:Connect(function()
		for _, conn in ipairs(inputConnections) do
			if conn then conn:Disconnect() end
		end
		table.clear(inputConnections)
		activeTouch = nil
	end))
end

function movement.setSpeedAttributes(stats, humanoid)
	humanoid.Running:Connect(function(speed)
		stats:SetAttribute("currentSpeed", speed)
	end)
end
return movement
