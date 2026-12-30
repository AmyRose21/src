--[[
    KOLOSSOS · GRAB  (client side)

    Grab: plays the grab animation with synced arm hitboxes; the server welds a Motor6D
    named after the caught player into torso.grabPart. While a player is held the punch
    prompt is shown (F / R2 on PC and console, a mobile button on touch): each punch
    plays the punch animation and reports the target to the server through the hitReg
    remote. A running grab gets a forward lunge on the "boost" marker. Everything is
    torn down by cancelGrab. Wired by kolossos/init.luau.

    setGrab(...) arguments (verified at runtime, not from the old dictionary):
      secondaryHud     Folder       hud.secondaryHud (its "bind" label is the punch prompt; unused otherwise)
      torso            Part         body.torso.torso (its "swing" sound plays on the swoosh marker)
      mouse            Mouse        the local mouse (Button1Down / Button1Up punch on PC)
      character        Model        the local player's character (canGrabPunch tag)
      rootPart         Part         HumanoidRootPart (lunge / knockback constraints)
      humanoid         Humanoid     the character's Humanoid (MoveDirection, Died)
      tweenService     TweenService (punch prompt size / position tween)
      runService       RunService   (Stepped loop of the boost lunge)
      userInputService UserInputService (TouchEnabled)
      contextActionService ContextActionService (grabPunch action)
      collectionService CollectionService (eggman tag, laugh / knockback related signals)
      slots            table        { attack, grab, charge, block, ... } PC / mobile slot pairs
      animations       table        animation tracks (attack / grab / grabPunch / grabbing ...)
      stats            Folder       PlayerGui.stats (canRun / canJump / isRunning attributes)
      cooldowns        Folder       displayPlayers.<player>.cooldowns
      abilitiesRemote  RemoteEvent  remotes.abilities (FireServer "grab" / "cancelGrab")
      hitRegRemote     RemoteEvent  remotes.hitReg (FireServer with the punched character)
      body             table        { arm1, arm2, head, leg1, leg2, torso } (grabPart, hitboxes)
      shortcuts        module       abilities/shortcuts
      mobileButtons    module       mobileButtons (createMobileButton)
      hitboxes         table        { mainHitbox, secondaryHitbox } (syncHitboxes bookkeeping)

    Note: "v33" (input state) and "v39" (the grabPunch action handler) keep their
    decompiler names on purpose: the static equivalence checker compares the arguments
    of BindActionAtPriority and the free identifiers token by token.
]]
local grab = {}

-- Variables
local localPlayer = game.Players.LocalPlayer
local replicatedStorage = game:GetService("ReplicatedStorage")
local displayPlayers = replicatedStorage:WaitForChild("displayPlayers")

function grab.setGrab(secondaryHud, torso, mouse, character, rootPart, humanoid, tweenService, runService, userInputService, contextActionService, collectionService, slots, animations, stats, cooldowns, abilitiesRemote, hitRegRemote, body, shortcuts, mobileButtons, hitboxes)
	shortcuts.linkSwingToAnimation(animations.grab, torso.swing)
	local displayFolder = displayPlayers:FindFirstChild(localPlayer.Name)
	local grabbedMotor = nil
	local _grabPartChildAddedConnection = nil
	local hitboxConnections = {}
	local punchMobileButton = mobileButtons.createMobileButton("grabPunch", "sonicExeAttack", "reviveButton", false, nil, true)
	local grabPart = body.torso:WaitForChild("grabPart")
	local bindPrompt = secondaryHud:WaitForChild("bind")
	local bindTweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local bindTween = tweenService:Create(bindPrompt.dualBind, bindTweenInfo, {
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0)
	})

	-- ==========================================
	-- Debug logging (kept from the original: the messages are part of the output)
	-- ==========================================
	local DEBUG_MODE = true
	local function debugLog(msg)
		if DEBUG_MODE then
			print("[KOLOSSOS GRAB DEBUG] " .. tostring(msg))
		end
	end
	-- ==========================================

	-- Punch control variables
	local canPunch = true
	local punchWindowActive = false
	local PUNCH_COOLDOWN = 0.7
	local PUNCH_WINDOW_DURATION = 6
	local uiTimeoutConnection = nil

	-- Safety variables
	local stopConnection = nil
	local enabledConnection = nil
	local forcedTimeout = nil
	local isCancelling = false

	function grab.cancelGrab()
		if isCancelling then return end
		isCancelling = true

		debugLog("Iniciando cancelGrab(). Limpiando estados...")

		if forcedTimeout then
			task.cancel(forcedTimeout)
			forcedTimeout = nil
		end
		if stopConnection then
			stopConnection:Disconnect()
			stopConnection = nil
		end
		if enabledConnection then
			enabledConnection:Disconnect()
			enabledConnection = nil
		end

		if rootPart:FindFirstChild("lunge") then
			rootPart.lunge:Destroy()
		end

		animations.grab:Stop(0.2)
		animations.grabbing:Stop(0.2)
		animations.grabbingEggman:Stop(0.2)
		abilitiesRemote:FireServer("cancelGrab")

		-- UI fix: force the UI back to its idle state
		if slots.grab and slots.grab[1] then
			slots.grab[1]:SetAttribute("active", false)
		end
		if slots.attack and slots.attack[1] then
			slots.attack[1].Visible = true
		end

		if stats then
			stats:SetAttribute("canRun", true)
			stats:SetAttribute("canJump", true)
		end

		punchWindowActive = false
		canPunch = true

		-- drop the punch tag from the character
		if character:HasTag("canGrabPunch") then
			character:RemoveTag("canGrabPunch")
		end

		if bindPrompt then bindPrompt.Visible = false end
		if punchMobileButton then punchMobileButton.Visible = false end
		contextActionService:UnbindAction("grabPunch")

		if uiTimeoutConnection then
			task.cancel(uiTimeoutConnection)
			uiTimeoutConnection = nil
		end

		debugLog("cancelGrab() finalizado.")
		task.delay(0.1, function() isCancelling = false end)
	end

	function grab.grab(v33)
		if v33 == Enum.UserInputState.Begin then
			-- Begin only: no other main ability running, outside the cooldown, not knocked
			-- back or grabbed by someone else
			if slots.grab[1]:GetAttribute("active") == false and slots.attack[1]:GetAttribute("active") == false and slots.charge[1]:GetAttribute("active") == false and slots.block[1]:GetAttribute("active") == false and shortcuts.checkForCooldowns(cooldowns, "kolossosGrabCooldown") == false and rootPart:FindFirstChild("knockback") == nil and not displayFolder:FindFirstChild("grappled") then
				debugLog("Condiciones cumplidas. Ejecutando agarre...")
				shortcuts.secureLocalCooldowns(cooldowns, "kolossosGrabCooldown")
				abilitiesRemote:FireServer("grab")
				task.delay(0.05, function()
					grab.callGrab()
				end)
			end
		end
	end

	function grab.callGrab()
		slots.grab[1]:SetAttribute("active", true)
		animations.attack:Stop(0.1)
		shortcuts.syncHitboxes(animations.grab, {
			body.arm1.hitbox,
			body.arm2.hitbox
		}, hitboxConnections, hitboxes, false, 1.4)
		table.clear(hitboxConnections)

		if enabledConnection then enabledConnection:Disconnect() end
		enabledConnection = slots.grab[1]:GetAttributeChangedSignal("enabled"):Connect(function()
			if slots.grab[1]:GetAttribute("enabled") == false then
				grab.cancelGrab()
			end
		end)

		if stopConnection then stopConnection:Disconnect() end
		stopConnection = animations.grab.Stopped:Connect(function()
			-- Ghost motor fix: trust the tag, not the Motor6D, to know whether someone is held
			if not character:HasTag("canGrabPunch") then
				debugLog("Animación .Stopped. No hay jugador atrapado. Cancelando...")
				grab.cancelGrab()
			else
				debugLog("Animación .Stopped, pero tenemos jugador atrapado. Ignorando...")
			end
		end)

		if forcedTimeout then task.cancel(forcedTimeout) end
		forcedTimeout = task.delay(1.1, function()
			if slots.grab[1]:GetAttribute("active") == true then
				if not character:HasTag("canGrabPunch") then
					debugLog("Forced Timeout (1.1s): No se atrapó a nadie. FORZANDO CANCELACIÓN.")
					grab.cancelGrab()
				end
			end
		end)
	end

	local function attemptPunch(inputState)
		if inputState == Enum.UserInputState.Begin then
			if not punchWindowActive then return end
			if not canPunch then return end

			bindTween:Cancel()
			bindPrompt.dualBind.Position = UDim2.new(0, 0, -0.24, 0)
			bindPrompt.dualBind.Size = UDim2.new(1, 0, 1.361, 0)

			if grabbedMotor ~= nil and character:HasTag("canGrabPunch") then
				local currentTargetName = grabbedMotor.Name
				local targetChar = workspace:FindFirstChild(currentTargetName)

				if targetChar then
					animations.grabPunch:Stop()
					animations.grabPunchEggman:Stop()

					if collectionService:HasTag(targetChar, "eggman") then
						animations.grabPunchEggman:Play(0.05, nil, 0.8)
					else
						animations.grabPunch:Play(0.05)
					end

					-- the server gets the target a moment after the punch animation started
					task.delay(0.25, function()
						if grabbedMotor and grabbedMotor.Name == currentTargetName and slots.grab[1]:GetAttribute("active") then
							local validTarget = workspace:FindFirstChild(currentTargetName)
							if validTarget then
								hitRegRemote:FireServer(validTarget)
							end
						end
					end)

					canPunch = false
					task.delay(PUNCH_COOLDOWN, function()
						canPunch = true
					end)
				end
			end
		elseif inputState == Enum.UserInputState.End then
			bindTween:Play()
		end
	end

	-- ContextAction handler for the "grabPunch" action
	local function v39(actionName, inputState)
		if actionName == "grabPunch" then
			attemptPunch(inputState)
		end
	end

	-- the server welds a Motor6D named after the caught player into grabPart
	_grabPartChildAddedConnection = grabPart.ChildAdded:Connect(function(motor)
		-- Reliable fix: only a Motor6D named after a real player counts (ghost motors are ignored)
		if motor.ClassName == "Motor6D" and motor.Parent ~= nil and game.Players:FindFirstChild(motor.Name) then
			debugLog("¡Objetivo atrapado de verdad! " .. motor.Name)
			if forcedTimeout then
				task.cancel(forcedTimeout)
				forcedTimeout = nil
			end

			if rootPart:FindFirstChild("lunge") then
				rootPart.lunge:Destroy()
			end
			slots.grab[1]:SetAttribute("active", true)
			slots.attack[1].Visible = false
			grabbedMotor = motor
			local targetCharacter = workspace:FindFirstChild(motor.Name)
			if targetCharacter and collectionService:HasTag(targetCharacter, "eggman") then
				animations.grabbingEggman:Play(0.2)
			else
				animations.grabbing:Play(0.2)
			end
			stats:SetAttribute("canRun", false)
			stats:SetAttribute("canJump", false)

			character:AddTag("canGrabPunch")

			canPunch = true
			punchWindowActive = true

			if uiTimeoutConnection then task.cancel(uiTimeoutConnection) end
			uiTimeoutConnection = task.delay(PUNCH_WINDOW_DURATION, function()
				debugLog("Ventana de golpeos terminada (6s).")
				punchWindowActive = false
				canPunch = false
				punchMobileButton.Visible = false
				bindPrompt.Visible = false
			end)

			local mouseDownConnection = nil
			local mobilePunchConnection = nil
			-- show the punch prompt in the layout of the current device
			if stats:GetAttribute("currentActiveDevice") ~= "mobile" then
				bindPrompt.Visible = true
				if stats:GetAttribute("currentActiveDevice") == "computer" then
					bindPrompt.bind.Visible = false
					bindPrompt.dualBind.Visible = true
				elseif stats:GetAttribute("currentActiveDevice") == "xbox" or stats:GetAttribute("currentActiveDevice") == "playstation" then
					bindPrompt.bind.Visible = true
					bindPrompt.dualBind.Visible = false
				end
			end

			-- PC: left mouse button; the prompt tween resets on release
			mouseDownConnection = mouse.Button1Down:Connect(function()
				attemptPunch(Enum.UserInputState.Begin)
				local mouseUpConnection = false
				mouseUpConnection = mouse.Button1Up:Connect(function()
					if mouseUpConnection then mouseUpConnection:Disconnect() end
					mouseUpConnection = nil
					attemptPunch(Enum.UserInputState.End)
				end)
			end)

			contextActionService:BindActionAtPriority("grabPunch", v39, false, 2002, Enum.KeyCode.F, Enum.KeyCode.ButtonR2)
			-- mobile: the dedicated punch button
			mobilePunchConnection = punchMobileButton.button.MouseButton1Click:Connect(function()
				attemptPunch(Enum.UserInputState.Begin)
			end)

			if userInputService.TouchEnabled then
				punchMobileButton.Visible = true
			end

			local parentChangedConnection = nil
			parentChangedConnection = motor:GetPropertyChangedSignal("Parent"):Connect(function()
				if motor.Parent == nil then
					debugLog("El jugador escapó/murió o finalizó el agarre. Soltando...")
					if mouseDownConnection then mouseDownConnection:Disconnect() end
					if mobilePunchConnection then mobilePunchConnection:Disconnect() end
					if parentChangedConnection then parentChangedConnection:Disconnect() end

					grab.cancelGrab()
				end
			end)
		end
	end)

	-- "boost" marker: a running grab lunges forward, faster after the "end" marker
	animations.grab:GetMarkerReachedSignal("boost"):Connect(function()
		if stats:GetAttribute("isRunning") ~= true or humanoid.MoveDirection.Magnitude < 0.1 then
			return
		end

		local v50_stoppedConn, v51_endConn, v52_steppedConn
		local v53_hasReachedEnd = false
		local v54_currentSpeed = 65

		if rootPart:FindFirstChild("lunge") then
			rootPart.lunge:Destroy()
		end

		local originalRunSpeed = stats:GetAttribute("runningSpeed") or 41

		local lungeVelocity = Instance.new("LinearVelocity")
		lungeVelocity.Name = "lunge"
		lungeVelocity.Attachment0 = rootPart:FindFirstChildOfClass("Attachment")
		lungeVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		lungeVelocity.MaxAxesForce = Vector3.new(45000, 0, 45000)
		lungeVelocity.Parent = rootPart

		v52_steppedConn = runService.Stepped:Connect(function()
			if stats:GetAttribute("isRunning") == true and humanoid.MoveDirection.Magnitude > 0.1 then
				if v53_hasReachedEnd then
					if v54_currentSpeed < 85 then
						v54_currentSpeed = v54_currentSpeed + 1
					end
				end
				lungeVelocity.VectorVelocity = humanoid.MoveDirection * v54_currentSpeed
			else
				lungeVelocity.VectorVelocity = Vector3.zero
			end
		end)

		v50_stoppedConn = animations.grab.Stopped:Connect(function()
			if v50_stoppedConn then v50_stoppedConn:Disconnect(); v50_stoppedConn = nil end
			if v51_endConn then v51_endConn:Disconnect(); v51_endConn = nil end
			if v52_steppedConn then v52_steppedConn:Disconnect(); v52_steppedConn = nil end

			if lungeVelocity and lungeVelocity.Parent then
				lungeVelocity:Destroy()
			end

			stats:SetAttribute("runningSpeed", 15)

			task.delay(1.5, function()
				if stats and stats.Parent then
					if not animations.grab.IsPlaying then
						stats:SetAttribute("runningSpeed", originalRunSpeed)
					end
				end
			end)
		end)

		v51_endConn = animations.grab:GetMarkerReachedSignal("end"):Connect(function()
			v53_hasReachedEnd = true
			if v51_endConn then v51_endConn:Disconnect(); v51_endConn = nil end
		end)
	end)

	humanoid.Died:Connect(function()
		grab.cancelGrab()
	end)
end

return grab
