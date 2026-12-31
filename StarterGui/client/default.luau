--[[
    DEFAULT SCRIPTS REPLACEMENT  (client side)

    Loaded by StarterGui/client/init.client.luau (require(script.default)). Waits
    for the local character, then replaces the default Roblox mobile / core GUI
    pieces with the game's own: custom jump button and mobile buttons, reset
    button, removed core GUI and default character sounds, device detection,
    torso tilting, jump cooldown, nametag hiding, movement replication, debug
    lists and the FPS / ping display. A task.spawn at the bottom applies the
    four setters that need no arguments as soon as the module loads.

    Exported setters and their arguments (from the call sites in init.client.luau):
      setCustomJumpButton(currentCamera, playerGui, hud, dataStorage, mobileButtonPositions, gui, tweenService)
      clearObjectsOnMapRemoval(currentMap)
      setMovementReplication(character, humanoidRootPart, collectionService, tweenService, runService, displayPlayers, movementRemote)
      setResetButton(starterGui, collectionService, character, humanoid)
      removeDefaultScripts(playerScripts)
      hideOwnNametag(humanoidRootPart)
      setDebugStuff(localPlayer, debugMode, cooldownsList, characterList, expressionList, healthbarsHud, morphRemote, expressionsRemote, actionsRemote, displayPlayers, settingsDisplay)
      setTiltingSystem(character, humanoidRootPart, collectionService, runService, stats)
      SetJumpCooldown(humanoid, humanoidRootPart, stats)
      setPerformanceStats(gameStatsRemote, runService, performanceHud)
      createButton / changeSize are defined inside setCustomJumpButton (mobile buttons); button1..button6,
      runButton, pingButton, reviveButton, downedButton are read by other client modules.
]]
local default = {}
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local HapticService = game:GetService("HapticService")
local localPlayer = Players.LocalPlayer
local character = (localPlayer.Character or localPlayer.CharacterAdded:Wait());
local currentCamera = game.Workspace.CurrentCamera
local client = script.Parent
local secondaryFolder = client:FindFirstChild("secondary")
local humanoid = character:WaitForChild("Humanoid")
local playerGui = localPlayer:WaitForChild("PlayerGui")
local statsConfig = playerGui:FindFirstChild("stats")
local cameraModule = require(secondaryFolder:FindFirstChild("camera"))

function default.removeStarterGuiStuff()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false)
end

function default.setDeviceDetector()
	local stringForButtonA = UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA)
	local connection = UserInputService.Changed:Connect(function()
		local lastInputType = UserInputService:GetLastInputType()
		stringForButtonA = UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA)
		if lastInputType == Enum.UserInputType.Gamepad1 then
			statsConfig:SetAttribute("currentActiveDevice", "xbox")
			if stringForButtonA == "ButtonCross" then
				statsConfig:SetAttribute("currentActiveDevice", "playstation")
				return
			end
		elseif lastInputType == Enum.UserInputType.MouseButton2 or lastInputType == Enum.UserInputType.MouseMovement then
			statsConfig:SetAttribute("currentActiveDevice", "computer")
			return
		elseif lastInputType == Enum.UserInputType.Touch then
			statsConfig:SetAttribute("currentActiveDevice", "mobile")
		end
	end)
	if UserInputService.TouchEnabled then
		statsConfig:SetAttribute("currentActiveDevice", "mobile")
	elseif UserInputService.GamepadEnabled then
		statsConfig:SetAttribute("currentActiveDevice", "xbox")
		if stringForButtonA == "ButtonCross" then
			statsConfig:SetAttribute("currentActiveDevice", "playstation")
		end
	elseif UserInputService.KeyboardEnabled then
		statsConfig:SetAttribute("currentActiveDevice", "computer")
	end
end

function default.resetControllerVibration()
	HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small, 0)
	HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, 0)
	HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.LeftHand, 0)
	HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.RightHand, 0)
	HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.LeftTrigger, 0)
	HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.RightTrigger, 0)
end

function default.resetCamera()
	currentCamera.CameraType = Enum.CameraType.Custom
	currentCamera.CameraSubject = humanoid
	cameraModule.deactivateShiftLock()
	cameraModule.deactivateLookAtMouse()
end

function default.setCustomJumpButton(camera, playerGui, hud, dataStorage, mobileButtonPositions, _, tweenService)
	local touchGuiAddedConnection = nil
	local function setupTouchGui(touchGui)
		local jumpIconImageId = "rbxassetid://" .. 16897406308
		local touchControlFrame = touchGui:WaitForChild("TouchControlFrame")
		repeat
			task.wait(0.1)
		until touchControlFrame:FindFirstChild("JumpButton")
		local jumpButton = touchControlFrame.JumpButton
		local buttonPositionsFolder = hud:WaitForChild("mobileButtonPositions")
		local templateButton = buttonPositionsFolder.templateButton
		local jumpButtonPosition = jumpButton.Position
		local _ = jumpButton.Size
		local viewportX = camera.ViewportSize.X
		local viewportY = camera.ViewportSize.Y
		local jumpButtonSize = UDim2.new(0, viewportX - viewportX * 0.8, 0, viewportY - viewportY * 0.8)
		local viewportChangedConnection = nil
		viewportChangedConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			viewportX = camera.ViewportSize.X
			viewportY = camera.ViewportSize.Y
			jumpButtonSize = UDim2.new(0, viewportX - viewportX * 0.8, 0, viewportY - viewportY * 0.8)
			default.changeSize(default.button1, 0.85, jumpButtonPosition - UDim2.new(0, viewportX * 0.12, 0, viewportY * 0.05))
			default.changeSize(default.button2, 0.65, jumpButtonPosition - UDim2.new(0, viewportX * 0.033, 0, viewportY * 0.15))
			default.changeSize(default.button3, 0.6, jumpButtonPosition - UDim2.new(0, viewportX * -0.06, 0, viewportY * 0.14))
			default.changeSize(default.button4, 0.5, jumpButtonPosition - UDim2.new(0, viewportX * -0.05, 0, viewportY * 0.25))
			default.changeSize(default.button5, 0.5, jumpButtonPosition - UDim2.new(0, viewportX * 0.033, 0, viewportY * 0.27))
			default.changeSize(default.button6, 0.5, jumpButtonPosition - UDim2.new(0, viewportX * 0.1, 0, viewportY * 0.15))
			default.changeSize(default.runButton, 0.5, UDim2.new(1, jumpButtonPosition.X.Offset * 1.3, 0.89, 0))
			default.changeSize(default.pingButton, 0.5, UDim2.new(1, jumpButtonPosition.X.Offset * 1.8, 0.89, 0))
			default.changeSize(default.reviveButton, 0.9, jumpButtonPosition - UDim2.new(0, viewportX * 0.25, 0, viewportY * 0.05))
			default.changeSize(default.downedButton, 0.8, jumpButtonPosition - UDim2.new(0, viewportX * 0.12, 0, viewportY * 0.05))
			dataStorage.updateMobileButtonsData(mobileButtonPositions)
		end)
		function default.createButton(name, iconId, visible, message)
			local button = templateButton:Clone()
			button.Size = jumpButtonSize
			button.Visible = visible
			button.button.message.Text = message
			button.button.Image = "rbxassetid://" .. iconId
			button.button.PressedImage = "rbxassetid://" .. iconId
			button.Name = name
			return button
		end
		function default.changeSize(button, sizeScale, position)
			local buttonSize = jumpButtonSize
			local sizeX = buttonSize.X
			local sizeY = buttonSize.Y
			button.Size = UDim2.new(sizeX.Scale * sizeScale, sizeX.Offset * sizeScale, sizeY.Scale * sizeScale, sizeY.Offset * sizeScale)
			button.Position = position
			button.Parent = buttonPositionsFolder
		end
		default.button1 = default.createButton("button1", 11112471440, true, "ability1")
		default.changeSize(default.button1, 0.85, jumpButtonPosition - UDim2.new(0, viewportX * 0.12, 0, viewportY * 0.05))
		default.button2 = default.createButton("button2", 11112462748, true, "ability2")
		default.changeSize(default.button2, 0.65, jumpButtonPosition - UDim2.new(0, viewportX * 0.033, 0, viewportY * 0.15))
		default.button3 = default.createButton("button3", 11112493182, true, "ability3")
		default.changeSize(default.button3, 0.6, jumpButtonPosition - UDim2.new(0, viewportX * -0.06, 0, viewportY * 0.14))
		default.button4 = default.createButton("button4", 11112559480, true, "ability4")
		default.changeSize(default.button4, 0.5, jumpButtonPosition - UDim2.new(0, viewportX * -0.05, 0, viewportY * 0.25))
		default.button5 = default.createButton("button5", 11112559480, true, "ability5")
		default.changeSize(default.button5, 0.5, jumpButtonPosition - UDim2.new(0, viewportX * 0.033, 0, viewportY * 0.27))
		default.button6 = default.createButton("button6", 11112559480, true, "ability6")
		default.changeSize(default.button6, 0.5, jumpButtonPosition - UDim2.new(0, viewportX * 0.1, 0, viewportY * 0.15))
		default.runButton = default.createButton("runButton", 9341634922, true, "run")
		default.changeSize(default.runButton, 0.5, UDim2.new(1, jumpButtonPosition.X.Offset * 1.3, 0.89, 0))
		default.pingButton = default.createButton("pingButton", 15039423524, true, "ping")
		default.changeSize(default.pingButton, 0.5, UDim2.new(1, jumpButtonPosition.X.Offset * 1.8, 0.89, 0))
		default.reviveButton = default.createButton("reviveButton", 11216125120, true, "revive")
		default.changeSize(default.reviveButton, 0.9, jumpButtonPosition - UDim2.new(0, viewportX * 0.25, 0, viewportY * 0.05))
		default.downedButton = default.createButton("downedButton", 11213118676, true, "downed")
		default.changeSize(default.downedButton, 0.8, jumpButtonPosition - UDim2.new(0, viewportX * 0.12, 0, viewportY * 0.05))
		dataStorage.updateMobileButtonsData(mobileButtonPositions)
		if jumpButton:FindFirstChild("icon") == nil then
			local icon = Instance.new("ImageLabel")
			local stains = icon:Clone()
			local ring = icon:Clone()
			icon.Name = "icon"
			icon.Size = UDim2.new(1, 0, 1, 0)
			icon.BackgroundTransparency = 1
			icon.Image = jumpIconImageId
			icon.ImageTransparency = 0.3
			icon.Parent = jumpButton
			stains.Name = "stains"
			stains.ZIndex = -2
			stains.BackgroundTransparency = 1
			stains.ImageColor3 = Color3.fromRGB(0, 0, 0)
			stains.Size = UDim2.new(1.6, 0, 1.7, 0)
			stains.Position = UDim2.new(-0.3, 0, -0.3, 0)
			stains.Image = "rbxassetid://9685346757"
			stains.ImageTransparency = 0.5
			stains.Parent = jumpButton
			ring.Name = "ring"
			ring.ZIndex = -2
			ring.BackgroundTransparency = 1
			ring.ImageColor3 = Color3.fromRGB(0, 0, 0)
			ring.Size = UDim2.new(1.1, 0, 1.1, 0)
			ring.Position = UDim2.new(-0.05, 0, -0.05, 0)
			ring.Image = "rbxassetid://12074939493"
			ring.ImageTransparency = 0.2
			ring.Parent = jumpButton
		end
		local iconPosition = jumpButton.icon.Position
		local iconSize = jumpButton.icon.Size
		local _ = UDim2.new(iconPosition.X.Scale, iconPosition.X.Offset * 1.1, iconPosition.Y.Scale, iconPosition.Y.Offset * 1.1)
		local _ = UDim2.new(iconSize.X.Scale, iconSize.X.Offset * 1.1, iconSize.Y.Scale, iconSize.Y.Offset * 1.1)
		local iconTweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
		local iconTween = nil
		local iconDownConnection = nil
		local iconHiddenConnection = nil
		local iconUpConnection = nil
		iconDownConnection = jumpButton.MouseButton1Down:Connect(function()
			if iconTween ~= nil then
				iconTween:Cancel()
			end
			jumpButton.icon.Size = UDim2.new(1.2, 0, 1.2, 0)
			jumpButton.icon.Position = UDim2.new(-0.115, 0, -0.115, 0)
		end)
		iconHiddenConnection = jumpButton:GetPropertyChangedSignal("Visible"):Connect(function()
			if jumpButton.Visible == false then
				if iconTween ~= nil then
					iconTween:Cancel()
				end
				iconTween = tweenService:Create(jumpButton.icon, iconTweenInfo, {
					Size = UDim2.new(1, 0, 1, 0),
					Position = UDim2.new(0, 0, 0, 0)
				})
				iconTween:Play()
			end
		end)
		iconUpConnection = jumpButton.MouseButton1Up:Connect(function()
			if iconTween ~= nil then
				iconTween:Cancel()
			end
			iconTween = tweenService:Create(jumpButton.icon, iconTweenInfo, {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0)
			})
			iconTween:Play()
		end)
		jumpButton.ImageTransparency = 1
		if jumpButton:FindFirstChild("icon") then
			jumpButton.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
		end
	end
	if playerGui:FindFirstChild("TouchGui") then
		setupTouchGui(playerGui.TouchGui)
	end
	touchGuiAddedConnection = playerGui.ChildAdded:Connect(function(child)
		if child.Name == "TouchGui" then
			setupTouchGui(child)
		end
	end)
end

function default.clearObjectsOnMapRemoval(currentMap)
	local childRemovedConnection = nil
	childRemovedConnection = currentMap.ChildRemoved:Connect(function(removedChild)
		if removedChild.ClassName == "Folder" then
			currentMap:ClearAllChildren()
		end
	end)
end

function default.setMovementReplication(playerCharacter, humanoidRootPart, collectionService, tweenService, runService, displayPlayers, movementRemote)
	local displayPlayerAddedConnection = nil
	local movementReceivedConnection = nil
	local replicateConnection = nil
	local isReplicating = false
	local movementTweenInfo = TweenInfo.new(0.06, Enum.EasingStyle.Linear)
	local function watchDisplayPlayer(displayPlayer)
		local stateTagAddedConnection = nil
		local displayPlayerDestroyingConnection = nil
		stateTagAddedConnection = displayPlayer.ChildAdded:Connect(function(stateTag)
			if stateTag.Name == "grabbed" or stateTag.Name == "grabbing" or stateTag.Name == "grappled" or stateTag.Name == "grappling" or stateTag.Name == "peelOutCarrying" or stateTag.Name == "pushed" or stateTag.Name == "pushing" or stateTag.Name == "Pickup" or stateTag.Name == "ThiefPickup" or stateTag.Name == "Psychokinesis" or stateTag.Name == "SilverThrown" then
				local displayHumanoidRootPart = workspace:WaitForChild(displayPlayer.Name):WaitForChild("HumanoidRootPart")
				displayHumanoidRootPart.Anchored = false
				local stateTagDestroyingConnection = nil
				do
					local stateTagDestroyingConnectionCopy = stateTagDestroyingConnection
					stateTagDestroyingConnectionCopy = stateTag.Destroying:Connect(function()
						stateTagDestroyingConnectionCopy:Disconnect()
						stateTagDestroyingConnectionCopy = nil
						displayHumanoidRootPart.Anchored = false
					end)
				end
			end
		end)
		displayPlayerDestroyingConnection = displayPlayer.Destroying:Connect(function()
			displayPlayerDestroyingConnection:Disconnect()
			displayPlayerDestroyingConnection = nil
			stateTagAddedConnection:Disconnect()
			stateTagAddedConnection = nil
		end)
	end
	displayPlayerAddedConnection = displayPlayers.ChildAdded:Connect(function(newDisplayPlayer)
		watchDisplayPlayer(newDisplayPlayer)
	end)
	for _, existingDisplayPlayer in pairs(displayPlayers:GetChildren()) do
		watchDisplayPlayer(existingDisplayPlayer)
	end
	movementReceivedConnection = movementRemote.OnClientEvent:Connect(function(movedCharacter, targetCFrame)
		if movedCharacter ~= nil and targetCFrame ~= nil and movedCharacter:FindFirstChild("HumanoidRootPart") then
			local movedHumanoidRootPart = movedCharacter.HumanoidRootPart
			if movedCharacter ~= playerCharacter and displayPlayers:FindFirstChild(movedCharacter.Name) then
				local displayFolder = displayPlayers[movedCharacter.Name]
				if displayFolder:FindFirstChild("grabbed") == nil and movedCharacter:FindFirstChild("grabbing") == nil and displayFolder:FindFirstChild("grappled") == nil and movedCharacter:FindFirstChild("grappling") == nil and displayFolder:FindFirstChild("peelOutCarrying") == nil and displayFolder:FindFirstChild("pushed") == nil and displayFolder:FindFirstChild("pushing") == nil and displayFolder:FindFirstChild("Pickup") == nil and displayFolder:FindFirstChild("ThiefPickup") == nil and displayFolder:FindFirstChild("Psychokinesis") == nil and displayFolder:FindFirstChild("SilverThrown") == nil then
					movedHumanoidRootPart.Anchored = true
					tweenService:Create(movedHumanoidRootPart, movementTweenInfo, {
						CFrame = targetCFrame
					}):Play()
					return
				else
					movedHumanoidRootPart.Anchored = false
					return
				end
			elseif movedCharacter ~= playerCharacter and displayPlayers:FindFirstChild(movedCharacter.Name) == nil then
				movedHumanoidRootPart.Anchored = false
			end
		end
	end)
	-- [S69 · RENDIMIENTO] El servidor (misc/movement.server.luau, endurecimiento
	-- AC-V1) solo acepta un Vector3 en este remote y descarta todo lo demás: el
	-- CFrame que se enviaba aquí unas 33 veces por segundo se tiraba SIEMPRE en el
	-- servidor (los personajes ajenos los replica el motor, no este remote).
	-- Dejar de enviarlo no cambia nada en pantalla y ahorra 33 mensajes fiables
	-- por segundo y su callback en el servidor, en cada cliente. Para reactivar el
	-- envío (p. ej. si se arregla el servidor para aceptar CFrame) basta con poner
	-- la constante en true.
	local ENVIAR_POSICION_POR_REMOTE = false
	if ENVIAR_POSICION_POR_REMOTE then
		replicateConnection = runService.RenderStepped:Connect(function()
			if isReplicating == false then
				isReplicating = true
				if playerCharacter and collectionService:HasTag(playerCharacter, "morphed") then
					movementRemote:FireServer(humanoidRootPart.CFrame)
				end
				task.wait(0.03)
				isReplicating = false
			end
		end)
	end
end

function default.setResetButton(starterGui, collectionService, playerCharacter, playerHumanoid)
	local exeTagAddedConnection = nil
	local diedConnection = nil
	if collectionService:HasTag(playerCharacter, "exe") then
		pcall(function()
			starterGui:SetCore("ResetButtonCallback", false)
		end)
	else
		pcall(function()
			starterGui:SetCore("ResetButtonCallback", true)
		end)
	end
	exeTagAddedConnection = collectionService:GetInstanceAddedSignal("exe"):Connect(function(taggedInstance)
		if taggedInstance == playerCharacter then
			starterGui:SetCore("ResetButtonCallback", false)
		end
	end)
	diedConnection = playerHumanoid.Died:Connect(function()
		starterGui:SetCore("ResetButtonCallback", true)
	end)
end

function default.removeDefaultScripts(playerScripts)
	if playerScripts:FindFirstChild("RbxCharacterSounds") then
		playerScripts.RbxCharacterSounds:Destroy()
	end
end

function default.hideOwnNametag(humanoidRootPart)
	if humanoidRootPart:FindFirstChild("nametag") then
		humanoidRootPart:WaitForChild("nametag").Enabled = false
		return
	else
		local nametagConnection = nil
		nametagConnection = humanoidRootPart.ChildAdded:Connect(function(child)
			if child.Name == "nametag" then
				nametagConnection:Disconnect()
				nametagConnection = nil
				child.Enabled = false
			end
		end)
		return
	end
end

function default.setDebugStuff(localPlayer, debugMode, cooldownsList, characterList, expressionList, healthbarsHud, morphRemote, expressionsRemote, actionsRemote, displayPlayers, settingsDisplay)
	if not debugMode.Value then
		return
	end
	characterList.Parent.Visible = true
	if settingsDisplay.debugMode.Value then
		for _, characterName in pairs(characterList:GetChildren()) do
			if characterName.ClassName == "TextButton" then
				local connected = false
				characterName.MouseButton1Click:Connect(function()
					if not connected then
						connected = true
						characterList.Visible = false
						healthbarsHud.Visible = true
						morphRemote:FireServer(characterName.Name)
					end
				end)
			end
		end
		for _, actionName in pairs(characterList.Parent.actions:GetChildren()) do
			if actionName.ClassName == "TextButton" then
				actionName.MouseButton1Click:Connect(function()
					actionsRemote:FireServer("debug", actionName.Name)
				end)
			end
		end
	else
		characterList.Visible = false
	end
	for _, expression in pairs(expressionList:GetDescendants()) do
		if expression.ClassName == "TextButton" then
			expression.MouseButton1Click:Connect(function()
				expressionsRemote:FireServer(expression.Name)
			end)
		end
	end
	local cooldownConnection
	cooldownConnection = displayPlayers.ChildAdded:Connect(function(displayChild)
		if displayChild.Name == localPlayer.Name then
			local cooldowns = displayChild:WaitForChild("cooldowns")
			cooldownConnection:Disconnect()
			cooldowns.ChildAdded:Connect(function(cooldownChild)
				local nameParts = string.split(cooldownChild.Name, "local_")
				local cooldownLabel = cooldownsList.template:Clone()
				cooldownLabel.text.Text = cooldownChild.Name .. " (" .. cooldownChild.Value .. "s)"
				cooldownLabel.Visible = true
				cooldownLabel.Parent = cooldownsList
				if #nameParts == 2 then
					cooldownLabel.text.TextColor3 = Color3.fromRGB(255, 255, 0)
				end
				local valueConnection
				valueConnection = cooldownChild:GetPropertyChangedSignal("Value"):Connect(function()
					cooldownLabel.text.Text = cooldownChild.Name .. " (" .. cooldownChild.Value .. "s)"
				end)
				local destroyConnection
				destroyConnection = cooldownChild.Destroying:Connect(function()
					cooldownLabel:Destroy()
					valueConnection:Disconnect()
					destroyConnection:Disconnect()
				end)
			end)
		end
	end)
end

function default.setTiltingSystem(playerCharacter, humanoidRootPart, collectionService, runService, statsFolder)
	collectionService:GetInstanceAddedSignal("morphed"):Connect(function(taggedInstance)
		if taggedInstance == playerCharacter then
			local torso = playerCharacter:WaitForChild("torso"):WaitForChild("torso")

			-- [BÚSQUEDA ROBUSTA DE MOTOR6D 'main']:
			-- Evita congelamiento infinito tanto en Rigs clásicos como en Rigs modernos (torso > Torso > main)
			local function findMainMotor(character, rootPart)
				local motor = rootPart:FindFirstChild("main")
				if motor and motor:IsA("Motor6D") then
					return motor
				end
				local torsoFolder = character:FindFirstChild("torso")
				local physicalTorso = torsoFolder and torsoFolder:FindFirstChild("Torso")
				if physicalTorso then
					motor = physicalTorso:FindFirstChild("main")
					if motor and motor:IsA("Motor6D") then
						return motor
					end
				end
				for _, desc in ipairs(character:GetDescendants()) do
					if desc:IsA("Motor6D") and desc.Name == "main" then
						return desc
					end
				end
				return rootPart:WaitForChild("main", 5)
			end

			local mainMotor = findMainMotor(playerCharacter, humanoidRootPart)
			local mainAtt = torso:FindFirstChild("mainAtt")
			local mainAtt2 = torso:FindFirstChild("mainAtt2")
			local horizontalVelocity = nil
			local velocityUnit = nil
			local stepConnection = nil
			local tiltRight = 0
			local tiltForward = 0
			local mainC0 = mainMotor and mainMotor.C0 or CFrame.new()
			local mainAttC0 = mainAtt and mainAtt.C0 or CFrame.new()
			local mainAtt2C0 = mainAtt2 and mainAtt2.C0 or CFrame.new()
			do
				local stepVelocity, stepUnit, stepTiltRight, stepTiltForward = horizontalVelocity, velocityUnit, tiltRight, tiltForward
				stepConnection = runService.Stepped:Connect(function()
					if not mainMotor or not mainMotor.Parent then return end
					stepVelocity = humanoidRootPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1)

					-- [FIX] Desactivamos la inclinación si está rodando o haciendo otra acción especial
					local isDoingAction = playerCharacter:HasTag("dropDashing") or playerCharacter:HasTag("rolling") or playerCharacter:HasTag("spinning") or playerCharacter:HasTag("thiefSpinning") or playerCharacter:HasTag("peelingOut")

					if stepVelocity.Magnitude > 2 and statsFolder:GetAttribute("isDowned") == false and statsFolder:GetAttribute("isStunned") == false and statsFolder:GetAttribute("isDead") == false and not isDoingAction then
						stepUnit = stepVelocity.Unit
						stepTiltRight = humanoidRootPart.CFrame.RightVector:Dot(stepUnit)
						stepTiltForward = humanoidRootPart.CFrame.LookVector:Dot(stepUnit)
						-- [AMY LEGACY TD 1.0] Los modelos legacy NO usan inclinaciones
						-- NUNCA (ni al caminar ni al correr). Antes esto solo se anulaba
						-- bajo 25 studs/s, pero moverse normal en este juego es correr
						-- a 45, y a esa velocidad el torso se le inclinaba hacia atras.
						-- Cubre tambien futuros modelos legacy (nombre o tag "legacy").
						if playerCharacter.Name == "amylegacy" or playerCharacter:HasTag("amylegacy") or string.find(string.lower(playerCharacter.Name), "legacy") then
							stepTiltRight = 0
							stepTiltForward = 0
						end

						-- [FIX] Evitamos que el sistema doble el torso de sallyspect hacia los lados
						if playerCharacter.Name == "sallyspect" or playerCharacter:HasTag("sallyspect") then
							stepTiltRight = 0
							stepTiltForward = 0
						end
					else
						stepTiltRight = 0
						stepTiltForward = 0
					end
					mainMotor.C0 = mainMotor.C0:Lerp(mainC0 * CFrame.Angles(math.rad(stepTiltForward * 10), math.rad(-stepTiltRight * 10), 0), 0.2)
					if mainAtt then
						mainAtt.C0 = mainAtt.C0:Lerp(mainAttC0 * CFrame.Angles(math.rad(stepTiltRight * 10), 0, 0), 0.2)
					end
					if mainAtt2 then
						mainAtt2.C0 = mainAtt2.C0:Lerp(mainAtt2C0 * CFrame.Angles(math.rad(-stepTiltRight * 10), 0, 0), 0.2)
					end
				end)
			end
		end
	end)
end

function default.SetJumpCooldown(playerHumanoid, humanoidRootPart, statsFolder)
	-- [S75] Cooldown de salto de los SUPERVIVIENTES: 1.8 s -> 1.5 s (como en PursuitCore).
	-- Es la espera tras aterrizar antes de volver a habilitar el estado Jumping.
	-- Los EXE (tag "exe") conservan 1.8 s: el cambio se pidio solo para supervivientes.
	local JUMP_COOLDOWN = 1.5
	local EXE_JUMP_COOLDOWN = 1.8
	local canJumpChangedConnection = nil
	local childAddedConnection = nil
	local isCooldownRunning = false
	local jumpingConnection = nil
	local isWaitingForLanding = false
	canJumpChangedConnection = statsFolder:GetAttributeChangedSignal("canJump"):Connect(function()
		if statsFolder:GetAttribute("canJump") == true and isWaitingForLanding == false then
			playerHumanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
			return
		else
			playerHumanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
			return
		end
	end)
	childAddedConnection = humanoidRootPart.ChildAdded:Connect(function(child)
		if child.Name == "knockback" and child.Parent ~= nil then
			statsFolder:SetAttribute("canJump", false)
			local knockbackDestroyingConnection = nil
			do
				local knockbackDestroyingConnectionCopy = knockbackDestroyingConnection
				knockbackDestroyingConnectionCopy = child.Destroying:Connect(function()
					knockbackDestroyingConnectionCopy:Disconnect()
					knockbackDestroyingConnectionCopy = nil
					statsFolder:SetAttribute("canJump", true)
				end)
			end
		end
	end)
	local function onJumped()
		if isWaitingForLanding == false then
			isWaitingForLanding = true
			local char = playerHumanoid.Parent
			local keepJumpActive = false
			local cs = game:GetService("CollectionService")
			local jumpCooldown = JUMP_COOLDOWN
			if char and cs:HasTag(char, "exe") then
				jumpCooldown = EXE_JUMP_COOLDOWN
			end
			if char then
				if cs:HasTag(char, "rouge") or cs:HasTag(char, "eggman") or cs:HasTag(char, "cream")
					or cs:HasTag(char, "tails") or cs:HasTag(char, "shadow") or cs:HasTag(char, "sonic")
					or cs:HasTag(char, "sally") or cs:HasTag(char, "sallytrue") or cs:HasTag(char, "sallyspect") or cs:HasTag(char, "vanilla") or cs:HasTag(char, "fiona") then
					keepJumpActive = true
				end
			end
			if not keepJumpActive then
				playerHumanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
			end
			if playerHumanoid:GetState() == Enum.HumanoidStateType.Landed or playerHumanoid:GetState() == Enum.HumanoidStateType.Climbing then
				if isCooldownRunning == false then
					isCooldownRunning = true
					if keepJumpActive then playerHumanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false) end
					task.wait(jumpCooldown)
					if statsFolder:GetAttribute("canJump") == true then
						playerHumanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
					end
					isCooldownRunning = false
					isWaitingForLanding = false
					return
				end
			else
				local floorMaterialConnection = nil
				local stateChangedConnection = nil
				floorMaterialConnection = playerHumanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
					if playerHumanoid.FloorMaterial ~= Enum.Material.Air then
						if floorMaterialConnection then floorMaterialConnection:Disconnect() floorMaterialConnection = nil end
						if stateChangedConnection then stateChangedConnection:Disconnect() stateChangedConnection = nil end
						if isCooldownRunning == false then
							isCooldownRunning = true
							if keepJumpActive then playerHumanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false) end
							task.wait(jumpCooldown)
							if statsFolder:GetAttribute("canJump") == true then
								playerHumanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
							end
							isCooldownRunning = false
							isWaitingForLanding = false
						end
					end
				end)
				stateChangedConnection = playerHumanoid.StateChanged:Connect(function()
					if playerHumanoid:GetState() == Enum.HumanoidStateType.Landed or playerHumanoid:GetState() == Enum.HumanoidStateType.Climbing then
						if stateChangedConnection then stateChangedConnection:Disconnect() stateChangedConnection = nil end
						if floorMaterialConnection then floorMaterialConnection:Disconnect() floorMaterialConnection = nil end
						if isCooldownRunning == false then
							isCooldownRunning = true
							if keepJumpActive then playerHumanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false) end
							task.wait(jumpCooldown)
							if statsFolder:GetAttribute("canJump") == true then
								playerHumanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
							end
							isCooldownRunning = false
							isWaitingForLanding = false
						end
					end
				end)
			end
		end
	end
	jumpingConnection = playerHumanoid.Jumping:Connect(onJumped)
end

function default.setPerformanceStats(gameStatsRemote, runService, performanceHud)
	local currentFps = 0
	local lastPing = 0
	local lastFpsUpdate = 0
	local heartbeat = runService.Heartbeat
	local heartbeatTime = nil
	local heartbeatTimes = {}
	local fpsWindowStart = tick()
	local msLabel = performanceHud:WaitForChild("ms")
	local fpsLabel = performanceHud:WaitForChild("fps")
	local white = Color3.fromRGB(255, 255, 255)
	local yellow = Color3.fromRGB(255, 255, 0)
	local orange = Color3.fromRGB(213, 115, 61)
	local red = Color3.fromRGB(255, 0, 0)
	local pingStart = tick()
	gameStatsRemote:InvokeServer(currentFps, lastPing)
	local pingMs = math.floor(math.abs(pingStart - tick()) * 1000)
	lastPing = pingMs
	local pingMsCopy = pingMs
	msLabel.Text = tostring(pingMsCopy == nil and "error" or pingMsCopy) .. " ms"
	if pingMsCopy < 100 then
		msLabel.TextColor3 = white
	elseif pingMsCopy >= 100 and pingMsCopy <= 150 then
		msLabel.TextColor3 = yellow
	elseif pingMsCopy >= 150 and pingMsCopy <= 250 then
		msLabel.TextColor3 = orange
	elseif pingMsCopy > 250 then
		msLabel.TextColor3 = red
	end
	spawn(function()
		while task.wait(1.5) do
			local loopPingStart = tick()
			gameStatsRemote:InvokeServer(currentFps, lastPing)
			local loopPingMs = math.floor(math.abs(loopPingStart - tick()) * 1000)
			lastPing = loopPingMs
			local loopPingMsCopy = loopPingMs
			msLabel.Text = tostring(loopPingMsCopy == nil and "error" or loopPingMsCopy) .. " ms"
			if loopPingMsCopy < 100 then
				msLabel.TextColor3 = white
			elseif loopPingMsCopy >= 100 and loopPingMsCopy <= 150 then
				msLabel.TextColor3 = yellow
			elseif loopPingMsCopy >= 150 and loopPingMsCopy <= 250 then
				msLabel.TextColor3 = orange
			elseif loopPingMsCopy > 250 then
				msLabel.TextColor3 = red
			end
		end
	end)
	heartbeat:Connect(function()
		heartbeatTime = tick()
		for index = #heartbeatTimes, 1, -1 do
			heartbeatTimes[index + 1] = heartbeatTimes[index] >= heartbeatTime - 1 and heartbeatTimes[index] or nil
		end
		heartbeatTimes[1] = heartbeatTime
		local fps = math.floor(tick() - fpsWindowStart >= 1 and #heartbeatTimes or #heartbeatTimes / (tick() - fpsWindowStart))
		local now = tick()
		if math.abs(lastFpsUpdate - now) >= 0.075 then
			lastFpsUpdate = now
			fpsLabel.Text = "" .. fps .. " fps"
			currentFps = fps
			if fps >= 60 then
				fpsLabel.TextColor3 = white
				return
			elseif fps < 60 and fps > 30 then
				fpsLabel.TextColor3 = orange
				return
			elseif fps < 20 then
				fpsLabel.TextColor3 = red
			end
		end
	end)
end

task.spawn(function()
	default.removeStarterGuiStuff()
	default.setDeviceDetector()
	default.resetControllerVibration()
	default.resetCamera()
end)

return default
