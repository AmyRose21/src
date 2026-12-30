--[[
    FREE CAMERA  (client side · decompiled Roblox core script)

    Decompiled copy of the Roblox FreeCamera core script, used by the spectator mode
    (buttons/spectate/init.luau). setFreecam(gameOverSetting) is called once when the spectator
    module is wired: it requires the ContextAction core script copy of this folder, builds the
    input layer (keyboard, mouse, touch and gamepad) and the three springs that smooth the
    camera, and returns the module. startFreecam() saves the camera state, binds StepFreecam to
    RenderStep just after the camera priority and starts capturing input; stopFreecam() undoes
    it and restores the saved camera (unless the game-over flag is set, see Pop).

    setFreecam(...) arguments (from the call site in buttons/spectate/init.luau):
      gameOverSetting     BoolValue   settingsDisplay.gameOver (setFreecam; Pop only restores
                                      the camera type / CFrame while its Value is false)

    Other exported functions (no arguments): startFreecam(), stopFreecam().

    Notes kept from the decompiled build (behaviour is identical to the original bytecode):
      - `local _ = ...` lines are values the original computed but never used; they are kept.
      - Two locals are shared by unrelated values: the `stepFreecam` local first holds
        ThumbstickCurve (the input closures copy it as `thumbstickCurve`), and the
        `cameraState` local first holds an adjustTouchPitchSensitivity function that is never
        called (its body is inlined in the InputChanged handler).
      - The `= nil` / `= false` block after StepFreecam releases the slots that held the input
        tables; the closures keep their own copies, exactly as decompiled.
      - Spring.Reset writes .Position / .Velocity while Spring.Update reads .P / .V (as in
        the Roblox script), so Reset does not actually reset a spring.
]]
local freeCam = {}
function freeCam.setFreecam(gameOverSetting)
	local _ = Enum.ContextActionPriority.Low.Value
	local bindPriority = Enum.ContextActionPriority.High.Value
	local _ = game:GetService("ContextActionService")
	local panSensitivity = Vector2.new(0.75, 1) * 8
	local _ = UserSettings():GetService("UserGameSettings")
	local userInputService = game:GetService("UserInputService")
	local runService = game:GetService("RunService")
	local localPlayer = game.Players.LocalPlayer
	local playerScripts = localPlayer.PlayerScripts
	local _ = localPlayer.PlayerGui
	local currentCamera = workspace.CurrentCamera
	local contextActionModule = require(script:WaitForChild("ContextActionModule"))
	local playerModule = require(playerScripts:WaitForChild("PlayerModule"))
	local playerInput = contextActionModule.PlayerInput
	local controls = playerModule:GetControls()
	local spring = {}
	spring.__index = spring
	function spring.new(frequency, position)
		local self = setmetatable({}, spring)
		self.F = frequency
		self.P = position
		self.V = position * 0
		return self
	end
	function spring.Update(self, deltaTime, target)
		local angularFrequency = self.F * 2 * 3.141592653589793
		local position = self.P
		local velocity = self.V
		local displacement = target - position
		local decay = math.exp(-angularFrequency * deltaTime)
		local newPosition = target + (velocity * deltaTime - displacement * (angularFrequency * deltaTime + 1)) * decay
		local newVelocity = (angularFrequency * deltaTime * (displacement * angularFrequency - velocity) + velocity) * decay
		self.P = newPosition
		self.V = newVelocity
		return newPosition
	end
	function spring.Reset(self, position)
		self.Position = position
		self.Velocity = position * 0
	end
	local camPos = Vector3.new(0, 0, 0, 0)
	local camRot = Vector2.zero
	local camFov = 0
	local velSpring = spring.new(5, (Vector3.new(0, 0, 0, 0)))
	local panSpring = spring.new(4, Vector2.zero)
	local fovSpring = spring.new(5, 0)
	local cameraInput = {}
	-- shared local: ThumbstickCurve now, StepFreecam further down (copied to thumbstickCurve first)
	local function stepFreecam(x)
		-- never called: the result is inlined in the return below
		local function curve(x)
			return (math.exp(x * 2) - 1) / 6.38905609893065
		end
		-- never called: the result is inlined in the return below
		local function deadzoneCurve(x)
			return (math.exp((x - 0.15) / 0.85 * 2) - 1) / 6.38905609893065
		end
		return math.sign(x) * math.clamp((math.exp((math.abs(x) - 0.15) / 0.85 * 2) - 1) / 6.38905609893065, 0, 1)
	end
	-- shared local: adjustTouchPitchSensitivity now (never called, inlined in InputChanged),
	-- the saved camera state table (Push / Pop) further down
	local function cameraState(pan)
		if workspace.CurrentCamera == currentCamera then
			local pitch = currentCamera.CFrame:ToEulerAnglesYXZ()
			if pan.Y * pitch >= 0 then
				return pan
			else
				local _ = (1 - (math.abs(pitch) * 2 / 3.141592653589793) ^ 0.75) * 0.75 + 0.25
			end
		end
		return pan
	end
	local function isInDynamicThumbstickArea(touchPosition)
		local touchGui = controls.touchGui
		if touchGui and touchGui.Enabled then
			local touchControlFrame = controls.touchControlFrame
			if touchControlFrame then
				local dynamicThumbstickFrame = touchControlFrame:FindFirstChild("DynamicThumbstickFrame")
				if dynamicThumbstickFrame then
					local absolutePosition = dynamicThumbstickFrame.AbsolutePosition
					local absoluteEnd = absolutePosition + dynamicThumbstickFrame.AbsoluteSize
					if touchPosition.X >= absolutePosition.X and touchPosition.Y >= absolutePosition.Y and touchPosition.X <= absoluteEnd.X and touchPosition.Y <= absoluteEnd.Y then
						return true
					end
				end
			end
		end
		return false
	end
	local gamepad = {
		ButtonX = 0,
		ButtonY = 0,
		DPadDown = 0,
		DPadUp = 0,
		ButtonL2 = 0,
		ButtonR2 = 0,
		Thumbstick1 = Vector2.zero,
		Thumbstick2 = Vector2.zero
	}
	local keyboard = {
		W = 0,
		A = 0,
		S = 0,
		D = 0,
		E = 0,
		Q = 0,
		U = 0,
		H = 0,
		J = 0,
		K = 0,
		I = 0,
		Y = 0,
		Up = 0,
		Down = 0,
		LeftShift = 0,
		RightShift = 0
	}
	local mouse = {
		Delta = Vector2.zero,
		MouseWheel = 0
	}
	local touch = {
		Move = Vector2.zero,
		Pinch = 0
	}
	local mouseSensitivity = Vector2.one * 0.04908738521234052
	local touchSensitivity = Vector2.one * 0.19634954084936207
	local gamepadSensitivity = Vector2.one * 0.39269908169872414
	local touchInputs = {}
	local panTouchInput = nil
	local pinchDistance = nil
	local inputConnections = {}
	local slowMovement = false
	local navSpeed = 1
	-- copies of the tables / functions above for the closures of the next block
	local keyboardInput = keyboard
	local thumbstickCurve = stepFreecam
	local gamepadInput = gamepad
	do
		-- copies of the state above for the closures of this block
		local touchInputsCopy, panTouchInputCopy, pinchDistanceCopy, slowMovementCopy, navSpeedCopy = touchInputs, panTouchInput, pinchDistance, slowMovement, navSpeed
		function cameraInput.Vel(deltaTime)
			local moveVector = controls:GetMoveVector()
			navSpeedCopy = math.clamp(navSpeedCopy + deltaTime * (keyboardInput.Up - keyboardInput.Down) * 0.75, 0.01, 4)
			local gamepadMove = Vector3.new(thumbstickCurve(gamepadInput.Thumbstick1.X), thumbstickCurve(gamepadInput.ButtonR2) - thumbstickCurve(gamepadInput.ButtonL2), (thumbstickCurve(-gamepadInput.Thumbstick1.Y))) * Vector3.new(1, 1, 1, 0)
			local keyboardMove = Vector3.new(keyboardInput.D - keyboardInput.A + keyboardInput.K - keyboardInput.H, keyboardInput.E - keyboardInput.Q + keyboardInput.I - keyboardInput.Y, keyboardInput.S - keyboardInput.W + keyboardInput.J - keyboardInput.U) * Vector3.new(1, 1, 1, 0)
			return (if playerInput.CurrentInput == playerInput.InputTypes.TOUCH then Vector3.new(thumbstickCurve(moveVector.X), thumbstickCurve(moveVector.Y), (thumbstickCurve(moveVector.Z))) * Vector3.new(1, 1, 1, 0) else gamepadMove + keyboardMove) * (navSpeedCopy * (slowMovementCopy and 0.25 or 1))
		end
		local mouseCopy = mouse
		local mouseSensitivityCopy = mouseSensitivity
		local touchCopy = touch
		function cameraInput.Pan(_)
			local gamepadPan = Vector2.new(thumbstickCurve(gamepadInput.Thumbstick2.Y), (thumbstickCurve(-gamepadInput.Thumbstick2.X))) * gamepadSensitivity
			local mousePan = mouseCopy.Delta * mouseSensitivityCopy
			local touchPan = touchCopy.Move * touchSensitivity
			mouseCopy.Delta = Vector2.zero
			touchCopy.Move = Vector2.zero
			return gamepadPan + mousePan + touchPan
		end
		function cameraInput.Fov(_)
			local gamepadFov = (gamepadInput.ButtonX - gamepadInput.ButtonY) * 0.25
			local wheelFov = mouseCopy.MouseWheel * 1
			local pinchFov = touchCopy.Pinch * 0.01
			mouseCopy.MouseWheel = 0
			touchCopy.Pinch = 0
			return gamepadFov + wheelFov + pinchFov
		end
		local function keypress(_, inputState, input)
			keyboardInput[input.KeyCode.Name] = inputState == Enum.UserInputState.Begin and 1 or 0
			return Enum.ContextActionResult.Sink
		end
		local function gamepadButton(_, inputState, input)
			gamepadInput[input.KeyCode.Name] = inputState == Enum.UserInputState.Begin and 1 or 0
			return Enum.ContextActionResult.Sink
		end
		local function mousePan(_, _, input)
			local delta = input.Delta
			mouseCopy.Delta = Vector2.new(-delta.Y, -delta.X)
			return Enum.ContextActionResult.Sink
		end
		local function thumbstick(_, _, input)
			gamepadInput[input.KeyCode.Name] = input.Position
			return Enum.ContextActionResult.Sink
		end
		local function trigger(_, _, input)
			gamepadInput[input.KeyCode.Name] = input.Position.Z
			return Enum.ContextActionResult.Sink
		end
		local function mouseWheel(_, _, input)
			mouseCopy[input.UserInputType.Name] = -input.Position.Z
			return Enum.ContextActionResult.Sink
		end
		-- never called
		local function zeroValues(inputTable)
			for key, value in pairs(inputTable) do
				inputTable[key] = value * 0
			end
		end
		local isInDynamicThumbstickAreaCopy = isInDynamicThumbstickArea
		function cameraInput.StartCapture()
			contextActionModule:BindActionAtPriority("FreecamKeyboard", keypress, false, bindPriority, Enum.KeyCode.W, Enum.KeyCode.U, Enum.KeyCode.A, Enum.KeyCode.H, Enum.KeyCode.S, Enum.KeyCode.J, Enum.KeyCode.D, Enum.KeyCode.K, Enum.KeyCode.E, Enum.KeyCode.I, Enum.KeyCode.Q, Enum.KeyCode.Y, Enum.KeyCode.Up, Enum.KeyCode.Down)
			contextActionModule:BindActionAtPriority("FreecamMousePan", mousePan, false, bindPriority, Enum.UserInputType.MouseMovement)
			contextActionModule:BindActionAtPriority("FreecamMouseWheel", mouseWheel, false, bindPriority, Enum.UserInputType.MouseWheel)
			contextActionModule:BindActionAtPriority("FreecamGamepadButton", gamepadButton, false, bindPriority, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY)
			contextActionModule:BindActionAtPriority("FreecamGamepadTrigger", trigger, false, bindPriority, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonL2)
			contextActionModule:BindActionAtPriority("FreecamGamepadThumbstick", thumbstick, false, bindPriority, Enum.KeyCode.Thumbstick1, Enum.KeyCode.Thumbstick2)
			table.insert(inputConnections, userInputService.PointerAction:Connect(function(wheel, pan, pinch, gameProcessedEvent)
				if not gameProcessedEvent then
					mouseCopy.Delta = Vector2.new(-pan.Y, -pan.X)
					mouseCopy.MouseWheel = -wheel + -pinch
				end
			end))
			table.insert(inputConnections, userInputService.InputBegan:Connect(function(input, gameProcessedEvent)
				if input.UserInputType == Enum.UserInputType.Touch then
					if not panTouchInputCopy and isInDynamicThumbstickAreaCopy(input.Position) and not gameProcessedEvent then
						panTouchInputCopy = input
						return
					else
						touchInputsCopy[input] = gameProcessedEvent
						return
					end
				else
					if input.UserInputType == Enum.UserInputType.MouseButton2 then
						userInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
					end
					return
				end
			end))
			table.insert(inputConnections, userInputService.InputChanged:Connect(function(input, gameProcessedEvent)
				local pitchAdjusted = false
				if input.UserInputType == Enum.UserInputType.Touch and input.UserInputState == Enum.UserInputState.Change and input ~= panTouchInputCopy then
					if type(touchInputsCopy[input]) ~= "boolean" then
						touchInputsCopy[input] = gameProcessedEvent
					end
					local freeTouches = {}
					for touchInput, touchGameProcessed in pairs(touchInputsCopy) do
						if not touchGameProcessed then
							table.insert(freeTouches, touchInput)
						end
					end
					if #freeTouches == 1 and touchInputsCopy[input] == false then
						local delta = input.Delta
						local touchForMove = touchCopy
						local move = touchForMove.Move
						local pan = Vector2.new(-delta.Y, -delta.X)
						local adjustedPan
						if workspace.CurrentCamera == currentCamera then
							local pitch = currentCamera.CFrame:ToEulerAnglesYXZ()
							if pan.Y * pitch >= 0 then
								adjustedPan = pan
								pitchAdjusted = true
							else
								local _ = (1 - (math.abs(pitch) * 2 / 3.141592653589793) ^ 0.75) * 0.75 + 0.25
							end
						end
						if not pitchAdjusted then
							adjustedPan = pan
						end
						pitchAdjusted = false
						touchForMove.Move = move + adjustedPan
					end
					if #freeTouches == 2 then
						local distance = (freeTouches[1].Position - freeTouches[2].Position).Magnitude
						if pinchDistanceCopy then
							local touchForPinch = touchCopy
							touchForPinch.Pinch = touchForPinch.Pinch + -(distance - pinchDistanceCopy)
						end
						pinchDistanceCopy = distance
						return
					else
						pinchDistanceCopy = nil
					end
				end
			end))
			table.insert(inputConnections, userInputService.InputEnded:Connect(function(input, _)
				if input.UserInputType == Enum.UserInputType.Touch then
					if input == panTouchInputCopy then
						panTouchInputCopy = nil
					end
					if touchInputsCopy[input] == false then
						pinchDistanceCopy = nil
					end
					touchInputsCopy[input] = nil
					return
				else
					if input.UserInputType == Enum.UserInputType.MouseButton2 then
						userInputService.MouseBehavior = Enum.MouseBehavior.Default
					end
					return
				end
			end))
			contextActionModule:BindActionAtPriority("FreecamShiftSpeed", function(_, inputState, _)
				if inputState == Enum.UserInputState.Begin then
					slowMovementCopy = true
					return
				else
					if inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
						slowMovementCopy = false
					end
					return
				end
			end, false, bindPriority, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonR1)
		end
		function cameraInput.StopCapture()
			navSpeedCopy = 1
			-- zero every value of the gamepad, keyboard and mouseCopy tables in turn
			local inputTable = gamepadInput
			for key, value in pairs(inputTable) do
				inputTable[key] = value * 0
			end
			inputTable = keyboardInput
			for key, value in pairs(inputTable) do
				inputTable[key] = value * 0
			end
			inputTable = mouseCopy
			for key, value in pairs(inputTable) do
				inputTable[key] = value * 0
			end
			contextActionModule:UnbindAction("FreecamKeyboard")
			contextActionModule:UnbindAction("FreecamMousePan")
			contextActionModule:UnbindAction("FreecamMouseWheel")
			contextActionModule:UnbindAction("FreecamGamepadButton")
			contextActionModule:UnbindAction("FreecamGamepadTrigger")
			contextActionModule:UnbindAction("FreecamGamepadThumbstick")
			contextActionModule:UnbindAction("FreecamShiftSpeed")
			touchInputsCopy = {}
			panTouchInputCopy = nil
			pinchDistanceCopy = nil
			for _, connection in ipairs(inputConnections) do
				if connection.Connected then
					connection:Disconnect()
				end
			end
			table.clear(inputConnections)
		end
	end
	function stepFreecam(deltaTime)
		local vel = velSpring:Update(deltaTime, cameraInput.Vel(deltaTime))
		local pan = panSpring:Update(deltaTime, cameraInput.Pan(deltaTime))
		local fov = fovSpring:Update(deltaTime, cameraInput.Fov(deltaTime))
		local zoomRatio = math.sqrt(0.7002075382097097 / math.tan((math.rad(camFov / 2))))
		camFov = math.clamp(camFov + fov * 300 * (deltaTime / zoomRatio), 1, 120)
		camRot = camRot + pan * panSensitivity * (deltaTime / zoomRatio)
		camRot = Vector2.new(math.clamp(camRot.X, -1.5707963267948966, 1.5707963267948966), camRot.Y % 6.283185307179586)
		local newCFrame = CFrame.new(camPos) * CFrame.fromOrientation(camRot.X, camRot.Y, 0) * CFrame.new(vel * Vector3.new(64, 64, 64, 0) * deltaTime)
		camPos = newCFrame.Position
		currentCamera.CFrame = newCFrame
		currentCamera.FieldOfView = camFov
	end
	-- slot re-use as decompiled: the cameraState slot becomes the saved-camera-state table, the
	-- helper / input-table slots are released (the closures above keep their copies) and the
	-- mouseSensitivity slot is turned into the `enabled` flag copied by the block below
	cameraState = {}
	isInDynamicThumbstickArea = nil
	gamepad = nil
	keyboard = nil
	mouse = nil
	touch = nil
	mouseSensitivity = false
	do
		local mouseBehavior, mouseIconEnabled, cameraType, cameraCFrame, savedFov, enabled = isInDynamicThumbstickArea, gamepad, keyboard, mouse, touch, mouseSensitivity
		function cameraState.Push()
			if not enabled then
				enabled = true
				savedFov = currentCamera.FieldOfView
				currentCamera.FieldOfView = 70
				mouseBehavior = userInputService.MouseBehavior
				userInputService.MouseBehavior = Enum.MouseBehavior.Default
				cameraType = currentCamera.CameraType
				currentCamera.CameraType = Enum.CameraType.Scriptable
				cameraCFrame = currentCamera.CFrame
				mouseIconEnabled = userInputService.MouseIconEnabled
			end
		end
		function cameraState.Pop()
			if enabled then
				enabled = false
				userInputService.MouseBehavior = mouseBehavior
				currentCamera.FieldOfView = savedFov
				if gameOverSetting.Value == false then
					currentCamera.CameraType = cameraType
					currentCamera.CFrame = cameraCFrame
				end
				cameraType = nil
				cameraCFrame = nil
				savedFov = nil
				mouseIconEnabled = nil
				mouseBehavior = nil
			end
		end
	end
	function freeCam.startFreecam()
		local startCFrame = currentCamera.CFrame
		camRot = Vector2.new(startCFrame:ToEulerAnglesYXZ())
		camPos = startCFrame.Position
		camFov = currentCamera.FieldOfView
		velSpring:Reset((Vector3.new(0, 0, 0, 0)))
		panSpring:Reset(Vector2.zero)
		fovSpring:Reset(0)
		cameraState.Push()
		runService:BindToRenderStep("Freecam", Enum.RenderPriority.Camera.Value + 1, stepFreecam)
		cameraInput.StartCapture()
	end
	function freeCam.stopFreecam()
		cameraInput.StopCapture()
		runService:UnbindFromRenderStep("Freecam")
		cameraState.Pop()
	end
end
return freeCam
