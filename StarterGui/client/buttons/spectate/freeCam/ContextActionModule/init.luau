--[[
    CONTEXT ACTION (touch buttons)  (client side · decompiled Roblox core script)

    Decompiled copy of the Roblox ContextAction core script, used only by the free camera
    (buttons/spectate/freeCam/init.luau calls :BindActionAtPriority / :UnbindAction on it). It
    wraps ContextActionService and, on touch devices, mirrors every bound action as a round
    touch button in a private ScreenGui, styled after the default jump button and following
    its size / position. The module keeps its own table of bound actions (GetBoundActionInfo)
    and exposes the PlayerInput submodule (PlayerInput.luau).

    Exported functions (called with ":" from the free camera, so the first parameter is the
    module table itself and is unused):
      BindAction(_, actionName, functionToBind, createTouchButton, ...)
      BindActionAtPriority(_, actionName, functionToBind, createTouchButton, priority, ...)
      GetAllBoundActionInfo(_)               GetBoundActionInfo(_, actionName)
      UnbindAction(_, actionName, _)         UnbindAllActions(_)
      GetButton(_, actionName)               GetAbsoluteSizeAndPositionOfJumpButton(_)

    Notes kept from the decompiled build: the functions convertUDim2ToVector2, loadFlag,
    removeContextButton and unbindContextButton are never called, and the buttonShaders table
    is never filled (every "if buttonShaders[actionName]" branch is therefore dead).
]]
local contextActionService = game:GetService("ContextActionService")
local _ = game:GetService("ReplicatedStorage")
local userInputService = game:GetService("UserInputService")
local contentProvider = game:GetService("ContentProvider")
local _ = game:GetService("RunService")
local guiService = game:GetService("GuiService")
local players = game:GetService("Players")
local playerGui = game.Players.LocalPlayer.PlayerGui
contentProvider:PreloadAsync({
	"rbxassetid://97166756",
	"rbxassetid://97166444"
})
local buttonShaders = {}
local contextButtons = {}
local module = {
	PlayerInput = require(script:WaitForChild("PlayerInput"))
}
local boundActions = {}
local function deepCopy(source)
	local copy = {}
	for key, value in pairs(source) do
		if type(value) == "table" then
			value = deepCopy(value)
		end
		copy[key] = value
	end
	return copy
end
-- never called
local function convertUDim2ToVector2(viewportSize, udim2)
	return Vector2.new(viewportSize.X * udim2.X.Scale + udim2.X.Offset, viewportSize.Y * udim2.Y.Scale + udim2.Y.Offset)
end
function module.GetAbsoluteSizeAndPositionOfJumpButton(_)
	if workspace.CurrentCamera then
		local viewportSize = workspace.CurrentCamera.ViewportSize
		local isSmallViewport = math.min(viewportSize.X, viewportSize.Y) <= 500
		local jumpButtonSize = isSmallViewport and 70 or 120
		-- this local first holds the size, then the position (both in pixels)
		local sizeOrPosition = UDim2.fromOffset(jumpButtonSize, jumpButtonSize)
		local size = Vector2.new(viewportSize.X * sizeOrPosition.X.Scale + sizeOrPosition.X.Offset, viewportSize.Y * sizeOrPosition.Y.Scale + sizeOrPosition.Y.Offset)
		local position = if isSmallViewport then UDim2.new(1, -(jumpButtonSize * 1.5 - 10), 1, -jumpButtonSize - 20) else UDim2.new(1, -(jumpButtonSize * 1.5 - 10), 1, -jumpButtonSize * 1.75)
		sizeOrPosition = Vector2.new(viewportSize.X * position.X.Scale + position.X.Offset, viewportSize.Y * position.Y.Scale + position.Y.Offset)
		return size.X, size.Y, sizeOrPosition.X, sizeOrPosition.Y
	else
		return 0, 0, 0, 0
	end
end
-- never called (the check is inlined below)
local function loadFlag(flagName)
	local status, result = pcall(function()
		return UserSettings():IsUserFeatureEnabled(flagName)
	end)
	return status and result
end
if not players.LocalPlayer then
	players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	local _ = players.LocalPlayer
end
local jumpButtonWidth, jumpButtonHeight, jumpButtonPosX, jumpButtonPosY = module:GetAbsoluteSizeAndPositionOfJumpButton()
-- The three locals below are register slots that the decompiler used twice: they first run
-- the inlined loadFlag("UserHideControlsWhenMenuOpen") check (pcall + UserSettings), and
-- from then on hold the values this module keeps: the last input type seen, the PlayerInput
-- submodule and the touch flag.
local lastInputType = pcall
local touchEnabled = "UserHideControlsWhenMenuOpen"
local hideControlsFlagName = touchEnabled
local playerInput
lastInputType, playerInput = lastInputType(function()
	return UserSettings():IsUserFeatureEnabled(hideControlsFlagName)
end)
local hideControlsWhenMenuOpen = lastInputType and playerInput
lastInputType = Enum.UserInputType.None
playerInput = module.PlayerInput
touchEnabled = userInputService.TouchEnabled
local buttonScreenGui = Instance.new("ScreenGui")
buttonScreenGui.Name = "ButtonScreenGui"
buttonScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
buttonScreenGui.IgnoreGuiInset = true
buttonScreenGui.ResetOnSpawn = false
buttonScreenGui.DisplayOrder = 1
buttonScreenGui.Archivable = false
buttonScreenGui.Parent = if touchEnabled then playerGui else nil
local function onTouchControlsEnabledChanged()
	buttonScreenGui.Enabled = guiService.TouchControlsEnabled
end
buttonScreenGui.Enabled = guiService.TouchControlsEnabled
guiService:GetPropertyChangedSignal("TouchControlsEnabled"):Connect(onTouchControlsEnabledChanged)
local buttonFrame = Instance.new("Frame")
buttonFrame.Name = "ButtonFrame"
buttonFrame.Size = UDim2.fromScale(1, 1)
buttonFrame.BackgroundTransparency = 1
buttonFrame.BorderSizePixel = 0
buttonFrame.ZIndex = 1
buttonFrame.Active = false
buttonFrame.Archivable = false
buttonFrame.Parent = buttonScreenGui
if hideControlsWhenMenuOpen then
	buttonFrame.Visible = not guiService.MenuIsOpen
	guiService.MenuOpened:Connect(function()
		buttonFrame.Visible = false
	end)
	guiService.MenuClosed:Connect(function()
		buttonFrame.Visible = true
	end)
end
local function onInputTypeChanged(_)
	local currentInputType = userInputService:GetLastInputType()
	if currentInputType ~= lastInputType then
		lastInputType = currentInputType
		for _, contextButton in pairs(contextButtons) do
			if contextButton.Button then
				contextButton.Button.Visible = lastInputType == Enum.UserInputType.Touch
			end
		end
	end
end
if playerInput.CurrentInput then
	onInputTypeChanged(playerInput.CurrentInput)
end
playerInput.InputTypeChanged.Event:Connect(onInputTypeChanged)
local function createNewButton(actionName)
	local imageButton = Instance.new("ImageButton")
	imageButton.Name = actionName .. "Button"
	imageButton.BackgroundTransparency = 1
	imageButton.BorderSizePixel = 0
	imageButton.AutoButtonColor = false
	imageButton.Image = "rbxassetid://97166444"
	imageButton.AnchorPoint = Vector2.new(0.5, 1)
	imageButton.Active = true
	imageButton.ZIndex = 2
	imageButton.Visible = playerInput.CurrentInput == playerInput.InputTypes.TOUCH
	imageButton.SizeConstraint = Enum.SizeConstraint.RelativeYY
	imageButton.Archivable = false
	imageButton:SetAttribute("Size", UDim2.fromOffset(jumpButtonWidth * 0.8, jumpButtonHeight * 0.8))
	imageButton:SetAttribute("Position", UDim2.new(0.5, 0, 0, -20))
	local sizeConstraint = Instance.new("UISizeConstraint")
	sizeConstraint.MinSize = Vector2.new(35, 35)
	sizeConstraint.MaxSize = Vector2.new(85, 85)
	sizeConstraint.Archivable = false
	sizeConstraint.Parent = imageButton
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(1, 0)
	uiCorner.Archivable = false
	uiCorner.Parent = imageButton
	local actionIcon = Instance.new("ImageLabel")
	actionIcon.Name = "ActionIcon"
	actionIcon.BackgroundTransparency = 1
	actionIcon.BorderSizePixel = 0
	actionIcon.Image = ""
	actionIcon.Size = UDim2.fromScale(0.65, 0.65)
	actionIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	actionIcon.Position = UDim2.fromScale(0.5, 0.5)
	actionIcon.Active = false
	actionIcon.ZIndex = 5
	actionIcon.Archivable = false
	actionIcon.Parent = imageButton
	local actionTitle = Instance.new("TextLabel")
	actionTitle.Name = "ActionTitle"
	actionTitle.FontFace = Font.fromEnum(Enum.Font.SourceSansBold)
	actionTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	actionTitle.BackgroundTransparency = 1
	actionTitle.BorderSizePixel = 0
	actionTitle.Text = ""
	actionTitle.Size = UDim2.fromScale(1, 1)
	actionTitle.TextWrapped = true
	actionTitle.TextScaled = true
	actionTitle.Active = false
	actionTitle.ZIndex = 6
	actionTitle.Archivable = false
	actionTitle.Parent = imageButton
	local uiStroke = Instance.new("UIStroke")
	uiStroke.LineJoinMode = Enum.LineJoinMode.Miter
	uiStroke.Archivable = false
	uiStroke.Parent = actionTitle
	local textSizeConstraint = Instance.new("UITextSizeConstraint")
	textSizeConstraint.MinTextSize = 9
	textSizeConstraint.MaxTextSize = 18
	textSizeConstraint.Archivable = false
	textSizeConstraint.Parent = actionTitle
	local function updateContextButtonSizeAndPosition()
		local sizeAttribute = imageButton:GetAttribute("Size")
		local positionAttribute = imageButton:GetAttribute("Position")
		imageButton.Size = UDim2.fromOffset(jumpButtonWidth * sizeAttribute.X.Scale + sizeAttribute.X.Offset, jumpButtonHeight * sizeAttribute.Y.Scale + sizeAttribute.Y.Offset)
		imageButton.Position = UDim2.fromOffset(jumpButtonPosX + jumpButtonWidth * positionAttribute.X.Scale + positionAttribute.X.Offset, jumpButtonPosY + jumpButtonHeight * positionAttribute.Y.Scale + positionAttribute.Y.Offset)
	end
	updateContextButtonSizeAndPosition()
	imageButton:GetAttributeChangedSignal("Size"):Connect(updateContextButtonSizeAndPosition)
	imageButton:GetAttributeChangedSignal("Position"):Connect(updateContextButtonSizeAndPosition)
	return imageButton
end
local function connectButtonEvents(actionName)
	local contextButton = contextButtons[actionName]
	if contextButton and contextButton.Events then
		local activeTouchInput = nil
		do
			-- copy of the (still nil) slot above for the closures of this block
			local pressedInput = activeTouchInput
			local function onInputEnded(input)
				if input == pressedInput then
					pressedInput = nil
					contextButton.Button.Image = "rbxassetid://97166444"
					contextButton.FunctionToBind(actionName, Enum.UserInputState.End, {
						Delta = input.Delta,
						KeyCode = input.KeyCode,
						Position = input.Position,
						UserInputState = Enum.UserInputState.End,
						UserInputType = input.UserInputType
					})
				end
			end
			table.insert(contextButton.Events, contextButton.Button.InputBegan:Connect(function(input)
				if not pressedInput and input.UserInputType == Enum.UserInputType.Touch and input.UserInputState == Enum.UserInputState.Begin then
					pressedInput = input
					contextButton.Button.Image = "rbxassetid://97166756"
					contextButton.FunctionToBind(actionName, Enum.UserInputState.Begin, {
						Delta = input.Delta,
						KeyCode = input.KeyCode,
						Position = input.Position,
						UserInputState = Enum.UserInputState.Begin,
						UserInputType = input.UserInputType
					})
				end
			end))
			table.insert(contextButton.Events, contextButton.Button.InputChanged:Connect(function(input)
				if input == pressedInput then
					contextButton.FunctionToBind(actionName, Enum.UserInputState.Change, {
						Delta = input.Delta,
						KeyCode = input.KeyCode,
						Position = input.Position,
						UserInputState = Enum.UserInputState.Change,
						UserInputType = input.UserInputType
					})
				end
			end))
			table.insert(contextButton.Events, guiService.MenuOpened:Connect(function()
				if pressedInput then
					onInputEnded(pressedInput)
				end
			end))
			table.insert(contextButton.Events, contextButton.Button.MouseLeave:Connect(function()
				contextButton.Button.Image = "rbxassetid://97166444"
			end))
			table.insert(contextButton.Events, contextButton.Button.InputEnded:Connect(onInputEnded))
		end
	end
end
local function disconnectButtonEvents(actionName)
	local contextButton = contextButtons[actionName]
	if contextButton and contextButton.Events and table.getn(contextButton.Events) > 0 then
		for _, connection in ipairs(contextButton.Events) do
			if connection.Connected then
				connection:Disconnect()
			end
		end
		table.clear(contextButton.Events)
	end
end
-- never called
local function removeContextButton(actionName)
	if contextButtons[actionName] then
		local buttonShader = buttonShaders[actionName]
		if buttonShader then
			buttonShader.ShaderFrame:Destroy()
			buttonShader.ShadowImage:Destroy()
			buttonShaders[actionName] = nil
		end
	end
end
local function bindContextButton(actionName, functionToBind)
	local contextButton = contextButtons[actionName]
	local button = nil
	if contextButton then
		if contextButton.Events and table.getn(contextButton.Events) > 0 then
			disconnectButtonEvents(actionName)
		end
		if contextButton.Button then
			button = contextButton.Button
			button.Image = "rbxassetid://97166444"
			if contextButtons[actionName] then
				local buttonShader = buttonShaders[actionName]
				if buttonShader then
					buttonShader.ShaderFrame:Destroy()
					buttonShader.ShadowImage:Destroy()
					buttonShaders[actionName] = nil
				end
			end
		else
			button = createNewButton(actionName)
		end
	else
		button = createNewButton(actionName)
	end
	button.Parent = buttonFrame
	contextButtons[actionName] = {
		Button = button,
		FunctionToBind = functionToBind,
		Events = {}
	}
	connectButtonEvents(actionName)
end
-- never called
local function unbindContextButton(actionName)
	local contextButton = contextButtons[actionName]
	if contextButton then
		if contextButtons[actionName] then
			local buttonShader = buttonShaders[actionName]
			if buttonShader then
				buttonShader.ShaderFrame:Destroy()
				buttonShader.ShadowImage:Destroy()
				buttonShaders[actionName] = nil
			end
		end
		disconnectButtonEvents(actionName)
		if contextButton.Button and contextButton.Button:IsDescendantOf(game) then
			contextButton.Button:Destroy()
		end
		contextButtons[actionName] = nil
	end
end
function module.BindAction(_, actionName, functionToBind, createTouchButton, ...)
	contextActionService:BindAction(actionName, functionToBind, false, ...)
	local boundActionInfo = contextActionService:GetBoundActionInfo(actionName)
	if createTouchButton then
		boundActionInfo.createTouchButton = true
		if touchEnabled then
			bindContextButton(actionName, functionToBind)
		end
	elseif touchEnabled then
		local contextButton = contextButtons[actionName]
		if contextButton then
			if contextButtons[actionName] then
				local buttonShader = buttonShaders[actionName]
				if buttonShader then
					buttonShader.ShaderFrame:Destroy()
					buttonShader.ShadowImage:Destroy()
					buttonShaders[actionName] = nil
				end
			end
			disconnectButtonEvents(actionName)
			if contextButton.Button and contextButton.Button:IsDescendantOf(game) then
				contextButton.Button:Destroy()
			end
			contextButtons[actionName] = nil
		end
	end
	boundActions[actionName] = boundActionInfo
end
function module.BindActionAtPriority(_, actionName, functionToBind, createTouchButton, priority, ...)
	contextActionService:BindActionAtPriority(actionName, functionToBind, false, priority, ...)
	local boundActionInfo = contextActionService:GetBoundActionInfo(actionName)
	if createTouchButton then
		boundActionInfo.createTouchButton = true
		if touchEnabled then
			bindContextButton(actionName, functionToBind)
		end
	elseif touchEnabled then
		local contextButton = contextButtons[actionName]
		if contextButton then
			if contextButtons[actionName] then
				local buttonShader = buttonShaders[actionName]
				if buttonShader then
					buttonShader.ShaderFrame:Destroy()
					buttonShader.ShadowImage:Destroy()
					buttonShaders[actionName] = nil
				end
			end
			disconnectButtonEvents(actionName)
			if contextButton.Button and contextButton.Button:IsDescendantOf(game) then
				contextButton.Button:Destroy()
			end
			contextButtons[actionName] = nil
		end
	end
	boundActions[actionName] = boundActionInfo
end
function module.GetAllBoundActionInfo(_)
	return boundActions
end
function module.GetBoundActionInfo(_, actionName)
	return boundActions[actionName]
end
function module.UnbindAction(_, actionName, _)
	contextActionService:UnbindAction(actionName)
	if touchEnabled then
		local contextButton = contextButtons[actionName]
		if contextButton then
			if contextButtons[actionName] then
				local buttonShader = buttonShaders[actionName]
				if buttonShader then
					buttonShader.ShaderFrame:Destroy()
					buttonShader.ShadowImage:Destroy()
					buttonShaders[actionName] = nil
				end
			end
			disconnectButtonEvents(actionName)
			if contextButton.Button and contextButton.Button:IsDescendantOf(game) then
				contextButton.Button:Destroy()
			end
			contextButtons[actionName] = nil
		end
	end
	if boundActions[actionName] then
		boundActions[actionName] = nil
	end
end
function module.UnbindAllActions(_)
	for actionName in pairs((deepCopy(boundActions))) do
		contextActionService:UnbindAction(actionName)
		if touchEnabled then
			local contextButton = contextButtons[actionName]
			if contextButton then
				if contextButtons[actionName] then
					local buttonShader = buttonShaders[actionName]
					if buttonShader then
						buttonShader.ShaderFrame:Destroy()
						buttonShader.ShadowImage:Destroy()
						buttonShaders[actionName] = nil
					end
				end
				disconnectButtonEvents(actionName)
				if contextButton.Button and contextButton.Button:IsDescendantOf(game) then
					contextButton.Button:Destroy()
				end
				contextButtons[actionName] = nil
			end
		end
		boundActions[actionName] = nil
	end
end
function module.GetButton(_, actionName)
	if touchEnabled then
		local contextButton = contextButtons[actionName]
		if contextButton then
			return contextButton.Button or buttonFrame:WaitForChild(actionName .. "Button")
		end
	end
	return nil
end
if touchEnabled then
	local touchControlFrameChildAddedConnection = nil
	do
		-- copy of the (still nil) connection slot above for the closures of this block
		local touchControlFrameConnection = touchControlFrameChildAddedConnection
		local function onPlayerGuiChildAdded(child)
			if child:IsA("ScreenGui") and child.Name == "TouchGui" then
				local touchControlFrame = child:WaitForChild("TouchControlFrame", 5)
				if touchControlFrame and touchControlFrame:IsA("Frame") then
					if touchControlFrameConnection then
						if touchControlFrameConnection.Connected then
							touchControlFrameConnection:Disconnect()
						end
						touchControlFrameConnection = nil
					end
					local function onTouchControlFrameChildAdded(child)
						if child:IsA("ImageButton") and child.Name == "JumpButton" then
							local uiCorner = child:FindFirstChildWhichIsA("UICorner") or Instance.new("UICorner")
							uiCorner.CornerRadius = UDim.new(1, 0)
							uiCorner.Archivable = false
							uiCorner.Parent = child
						end
					end
					for _, child in ipairs(touchControlFrame:GetChildren()) do
						task.spawn(onTouchControlFrameChildAdded, child)
					end
					touchControlFrameConnection = touchControlFrame.ChildAdded:Connect(onTouchControlFrameChildAdded)
				end
			end
		end
		for _, child in ipairs(playerGui:GetChildren()) do
			task.spawn(onPlayerGuiChildAdded, child)
		end
		playerGui.ChildAdded:Connect(onPlayerGuiChildAdded)
	end
end
return module
