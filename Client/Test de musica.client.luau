-- === BEGIN Test de musica.client.luau ===
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- Seguridad: Solo Amy Prime y Studio
if player.Name ~= "AmyRose_Dm0" and not RunService:IsStudio() then
	script:Destroy()
	return
end

local dataStorage = require(player:WaitForChild("PlayerGui"):WaitForChild("client"):WaitForChild("dataStorage"))

local remotes = ReplicatedStorage:WaitForChild("remotes")
local overrideRemote = remotes:FindFirstChild("AmyMusicOverride")
if not overrideRemote then
	overrideRemote = Instance.new("RemoteEvent")
	overrideRemote.Name = "AmyMusicOverride"
	overrideRemote.Parent = remotes
end

local saveConfigEvent = remotes:WaitForChild("SaveGUIConfig", 5)
local getConfigFunc = remotes:WaitForChild("GetGUIConfigs", 5)

-- Carga de Datos en la Nube
local cloudData = {}
if getConfigFunc then
	pcall(function() cloudData = getConfigFunc:InvokeServer() or {} end)
end

local ATTR_POS_X = "MusicGui_X"
local ATTR_POS_Y = "MusicGui_Y"
local ATTR_SIZE_X = "MusicGui_SizeX"
local ATTR_SIZE_Y = "MusicGui_SizeY"
local ATTR_MINIMIZED = "MusicGui_Minimized"
local ATTR_LAST_CONFIG = "MusicGui_LastConfig"
local ATTR_HISTORY = "MusicGui_History"
local ATTR_HOTKEY = "MusicGui_Hotkey"
local ATTR_LMS_CONFIGS = "MusicGui_LMSConfigs"

local savedX = cloudData[ATTR_POS_X]
local savedY = cloudData[ATTR_POS_Y]
local savedSizeX = cloudData[ATTR_SIZE_X] or 480
local savedSizeY = cloudData[ATTR_SIZE_Y] or 450
local minimized = cloudData[ATTR_MINIMIZED] or false
local lastConfig = cloudData[ATTR_LAST_CONFIG] or {}
local songHistory = cloudData[ATTR_HISTORY] or {}
local toggleHotkey = cloudData[ATTR_HOTKEY] or "M"
local lmsConfigs = cloudData[ATTR_LMS_CONFIGS] or {}

-- Pre-Declaración de funciones esenciales
local renderHistory
local openCharacterPicker

task.delay(1, function()
	overrideRemote:FireServer("UpdateLMSConfigs", lmsConfigs)
end)

local startPosition = UDim2.new(0.5, -savedSizeX/2, 0.15, 0)
if savedX and savedY then
	local xOff = cloudData[ATTR_POS_X .. "_Off"] or 0
	local yOff = cloudData[ATTR_POS_Y .. "_Off"] or 0
	startPosition = UDim2.new(savedX, xOff, savedY, yOff)
end

local playerGui = player:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("EnhancedMusicTestGUI") then 
	playerGui.EnhancedMusicTestGUI:Destroy() 
end

-- === GUI BASE ===
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "EnhancedMusicTestGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = minimized and UDim2.new(0, savedSizeX, 0, 35) or UDim2.new(0, savedSizeX, 0, savedSizeY)
mainFrame.Position = startPosition
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(255, 105, 180)
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

-- === BARRA DE TÍTULO ===
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleGradient = Instance.new("UIGradient")
titleGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 150)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 0, 255))
})
titleGradient.Parent = titleBar

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -70, 1, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "  AMY PRIME: AUDIO MASTER"
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.Font = Enum.Font.FredokaOne
titleText.TextSize = 16
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

local hotkeyBtn = Instance.new("TextButton")
hotkeyBtn.Size = UDim2.new(0, 35, 0, 35)
hotkeyBtn.Position = UDim2.new(1, -70, 0, 0)
hotkeyBtn.Text = "["..toggleHotkey.."]"
hotkeyBtn.BackgroundTransparency = 1
hotkeyBtn.TextColor3 = Color3.new(1,1,1)
hotkeyBtn.Font = Enum.Font.FredokaOne
hotkeyBtn.TextSize = 14
hotkeyBtn.Parent = titleBar

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 35, 0, 35)
toggleBtn.Position = UDim2.new(1, -35, 0, 0)
toggleBtn.Text = minimized and "+" or "-"
toggleBtn.BackgroundTransparency = 1
toggleBtn.TextColor3 = Color3.new(1,1,1)
toggleBtn.Font = Enum.Font.FredokaOne
toggleBtn.TextSize = 20
toggleBtn.Parent = titleBar

-- === DRAG & RESIZE ===
local dragging, dragStart, lastPos
titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		lastPos = mainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				if saveConfigEvent then
					saveConfigEvent:FireServer(ATTR_POS_X, mainFrame.Position.X.Scale)
					saveConfigEvent:FireServer(ATTR_POS_Y, mainFrame.Position.Y.Scale)
					saveConfigEvent:FireServer(ATTR_POS_X .. "_Off", mainFrame.Position.X.Offset)
					saveConfigEvent:FireServer(ATTR_POS_Y .. "_Off", mainFrame.Position.Y.Offset)
				end
			end
		end)
	end
end)
local dragInput
titleBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(lastPos.X.Scale, lastPos.X.Offset + delta.X, lastPos.Y.Scale, lastPos.Y.Offset + delta.Y)
	end
end)

local resizeGrip = Instance.new("ImageButton")
resizeGrip.Size = UDim2.new(0, 20, 0, 20)
resizeGrip.AnchorPoint = Vector2.new(1, 1)
resizeGrip.Position = UDim2.new(1, 0, 1, 0)
resizeGrip.BackgroundTransparency = 1
resizeGrip.Image = "rbxassetid://6027414299"
resizeGrip.ImageColor3 = Color3.fromRGB(200, 200, 200)
resizeGrip.ZIndex = 100
resizeGrip.Parent = mainFrame

local resizing = false
local resizeStartPos, startSize
resizeGrip.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if minimized then return end
		resizing = true
		resizeStartPos = input.Position
		startSize = mainFrame.AbsoluteSize
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - resizeStartPos
		local newWidth = math.clamp(startSize.X + delta.X, 400, 800)
		local newHeight = math.clamp(startSize.Y + delta.Y, 350, 800)
		mainFrame.Size = UDim2.new(0, newWidth, 0, newHeight)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and resizing then
		resizing = false
		if saveConfigEvent then
			saveConfigEvent:FireServer(ATTR_SIZE_X, mainFrame.Size.X.Offset)
			saveConfigEvent:FireServer(ATTR_SIZE_Y, mainFrame.Size.Y.Offset)
		end
	end
end)

-- === TABS BAR ===
local tabContainer = Instance.new("Frame")
tabContainer.Size = UDim2.new(1, 0, 0, 30)
tabContainer.Position = UDim2.new(0, 0, 0, 35)
tabContainer.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
tabContainer.BorderSizePixel = 0
tabContainer.Parent = mainFrame

local panels = {}
local function createTab(name, sizeScale, xPosScale, isActive)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(sizeScale, 0, 1, 0)
	btn.Position = UDim2.new(xPosScale, 0, 0, 0)
	btn.Text = name
	btn.BackgroundColor3 = isActive and Color3.fromRGB(35, 35, 45) or Color3.fromRGB(15, 15, 20)
	btn.TextColor3 = isActive and Color3.fromRGB(255, 105, 180) or Color3.new(0.6,0.6,0.6)
	btn.Font = Enum.Font.FredokaOne
	btn.TextSize = 13
	btn.BorderSizePixel = 0
	btn.Parent = tabContainer

	local panel = Instance.new("Frame")
	panel.Size = UDim2.new(1, 0, 1, -65)
	panel.Position = UDim2.new(0, 0, 0, 65)
	panel.BackgroundTransparency = 1
	panel.Visible = isActive
	panel.Parent = mainFrame

	table.insert(panels, {btn = btn, panel = panel})

	btn.MouseButton1Click:Connect(function()
		for _, p in ipairs(panels) do
			p.btn.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
			p.btn.TextColor3 = Color3.new(0.6,0.6,0.6)
			p.panel.Visible = false
		end
		btn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
		btn.TextColor3 = Color3.fromRGB(255, 105, 180)
		panel.Visible = true
	end)
	return panel
end

local panelPlayer = createTab("GLOBAL", 0.25, 0, true)
local panelHistory = createTab("HISTORY", 0.25, 0.25, false)
local panelAmyLMS = createTab("AMY LMS", 0.25, 0.50, false)
local panelCustomLMS = createTab("CUSTOM LMS", 0.25, 0.75, false)

-- === HOVER EFFECT HELPER ===
local function applyHoverEffects(btn)
	local originalColor = btn.BackgroundColor3
	btn.MouseEnter:Connect(function() btn.BackgroundColor3 = originalColor:Lerp(Color3.new(1,1,1), 0.2) end)
	btn.MouseLeave:Connect(function() btn.BackgroundColor3 = originalColor end)
end

-- === HOTKEY LOGIC ===
local assigningKey = false
hotkeyBtn.MouseButton1Click:Connect(function()
	assigningKey = true
	hotkeyBtn.Text = "..."
end)
UserInputService.InputBegan:Connect(function(input, gpe)
	if assigningKey and input.UserInputType == Enum.UserInputType.Keyboard then
		toggleHotkey = input.KeyCode.Name
		hotkeyBtn.Text = "["..toggleHotkey.."]"
		assigningKey = false
		if saveConfigEvent then saveConfigEvent:FireServer(ATTR_HOTKEY, toggleHotkey) end
	elseif not gpe and input.KeyCode.Name == toggleHotkey then
		minimized = not minimized
		toggleBtn.Text = minimized and "+" or "-"
		if saveConfigEvent then saveConfigEvent:FireServer(ATTR_MINIMIZED, minimized) end
		local currentY = minimized and 35 or (mainFrame.AbsoluteSize.Y > 50 and mainFrame.AbsoluteSize.Y or savedSizeY)
		TweenService:Create(mainFrame, TweenInfo.new(0.3), {Size = UDim2.new(0, mainFrame.AbsoluteSize.X, 0, currentY)}):Play()
	end
end)

toggleBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	toggleBtn.Text = minimized and "+" or "-"
	if saveConfigEvent then saveConfigEvent:FireServer(ATTR_MINIMIZED, minimized) end
	local currentY = minimized and 35 or savedSizeY
	TweenService:Create(mainFrame, TweenInfo.new(0.3), {Size = UDim2.new(0, mainFrame.AbsoluteSize.X, 0, currentY)}):Play()
end)

-- === UI CREATION HELPERS ===
local function createLabeledInput(name, labelText, placeholder, parent)
	local container = Instance.new("Frame")
	container.Name = name .. "Container"
	container.Size = UDim2.new(1, 0, 0, 30)
	container.BackgroundTransparency = 1
	container.Parent = parent

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.35, -5, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.TextColor3 = Color3.fromRGB(200, 200, 200)
	label.Font = Enum.Font.FredokaOne
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Right
	label.Parent = container

	local input = Instance.new("TextBox")
	input.Name = name
	input.Size = UDim2.new(0.65, 0, 1, 0)
	input.Position = UDim2.new(0.35, 5, 0, 0)
	input.PlaceholderText = placeholder
	input.Text = ""
	input.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
	input.TextColor3 = Color3.fromRGB(255, 255, 255)
	input.Font = Enum.Font.Code
	input.TextSize = 14
	input.Parent = container
	Instance.new("UICorner", input).CornerRadius = UDim.new(0, 4)

	local stroke = Instance.new("UIStroke", input)
	stroke.Color = Color3.fromRGB(100, 100, 120)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	return input, container
end

local function createSectionHeader(titleText, parent)
	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, 0, 0, 25)
	header.BackgroundTransparency = 1
	header.Text = "  " .. titleText
	header.TextColor3 = Color3.fromRGB(255, 215, 0)
	header.Font = Enum.Font.FredokaOne
	header.TextSize = 14
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.Parent = parent
	return header
end

local function setupSongFetcher(inputBox, label)
	local fetchCounter = 0
	inputBox:GetPropertyChangedSignal("Text"):Connect(function()
		fetchCounter = fetchCounter + 1
		local currentCounter = fetchCounter
		task.delay(0.6, function()
			if fetchCounter == currentCounter then
				local numericId = string.match(inputBox.Text, "%d+")
				if not numericId then 
					label.Text = "Invalid ID"
					label.TextColor3 = Color3.fromRGB(255, 100, 100)
					return 
				end
				label.Text = "Fetching info..."
				label.TextColor3 = Color3.fromRGB(200, 200, 255)
				task.spawn(function()
					local success, info = pcall(function() return MarketplaceService:GetProductInfo(tonumber(numericId)) end)
					if success and info then
						label.Text = "🎵 " .. string.sub(info.Name, 1, 40)
						label.TextColor3 = Color3.fromRGB(150, 255, 150)
					else
						label.Text = "🎵 Unknown Audio / Private"
						label.TextColor3 = Color3.fromRGB(255, 200, 100)
					end
				end)
			end
		end)
	end)
end

-- === OVERLAY DE PERSONAJES (CHARACTER PICKER) ===
local pickerOverlay = Instance.new("Frame")
pickerOverlay.Size = UDim2.new(1, 0, 1, 0)
pickerOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
pickerOverlay.BackgroundTransparency = 0.3
pickerOverlay.ZIndex = 50
pickerOverlay.Visible = false
pickerOverlay.Parent = screenGui

local pickerWindow = Instance.new("Frame")
pickerWindow.Size = UDim2.new(0, 300, 0, 350)
pickerWindow.AnchorPoint = Vector2.new(0.5, 0.5)
pickerWindow.Position = UDim2.new(0.5, 0, 0.5, 0)
pickerWindow.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
pickerWindow.ZIndex = 51
pickerWindow.Parent = pickerOverlay
Instance.new("UICorner", pickerWindow).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", pickerWindow).Color = Color3.fromRGB(255, 105, 180)

local pickerTitle = Instance.new("TextLabel")
pickerTitle.Size = UDim2.new(1, 0, 0, 30)
pickerTitle.BackgroundTransparency = 1
pickerTitle.Text = "SELECT A SURVIVOR"
pickerTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
pickerTitle.Font = Enum.Font.FredokaOne
pickerTitle.TextSize = 16
pickerTitle.ZIndex = 52
pickerTitle.Parent = pickerWindow

local closePickerBtn = Instance.new("TextButton")
closePickerBtn.Size = UDim2.new(0, 30, 0, 30)
closePickerBtn.Position = UDim2.new(1, -30, 0, 0)
closePickerBtn.BackgroundTransparency = 1
closePickerBtn.Text = "X"
closePickerBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
closePickerBtn.Font = Enum.Font.FredokaOne
closePickerBtn.TextSize = 20
closePickerBtn.ZIndex = 52
closePickerBtn.Parent = pickerWindow
closePickerBtn.MouseButton1Click:Connect(function() pickerOverlay.Visible = false end)

local pickerScroll = Instance.new("ScrollingFrame")
pickerScroll.Size = UDim2.new(1, -20, 1, -40)
pickerScroll.Position = UDim2.new(0, 10, 0, 35)
pickerScroll.BackgroundTransparency = 1
pickerScroll.ScrollBarThickness = 4
pickerScroll.ZIndex = 52
pickerScroll.Parent = pickerWindow

local pickerGrid = Instance.new("UIGridLayout")
pickerGrid.CellSize = UDim2.new(0, 80, 0, 80)
pickerGrid.CellPadding = UDim2.new(0, 10, 0, 10)
pickerGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
pickerGrid.SortOrder = Enum.SortOrder.LayoutOrder
pickerGrid.Parent = pickerScroll

pickerGrid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	pickerScroll.CanvasSize = UDim2.new(0, 0, 0, pickerGrid.AbsoluteContentSize.Y + 10)
end)

openCharacterPicker = function(callback)
	for _, child in ipairs(pickerScroll:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end

	local survivors = dataStorage.requestAsset("characters", "survivors") or {"sonic", "tails", "knuckles", "amy"}
	for _, charName in ipairs(survivors) do
		local btn = Instance.new("TextButton")
		btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
		btn.Text = ""
		btn.ZIndex = 53
		btn.Parent = pickerScroll
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
		applyHoverEffects(btn)

		local iconId = dataStorage.requestAsset("characterIcons", charName, 1)
		if iconId then
			local icon = Instance.new("ImageLabel")
			icon.Size = UDim2.new(1, -10, 1, -10)
			icon.Position = UDim2.new(0, 5, 0, 5)
			icon.BackgroundTransparency = 1
			icon.Image = "rbxassetid://" .. tostring(iconId)
			icon.ZIndex = 54
			icon.Parent = btn
		end

		btn.MouseButton1Click:Connect(function()
			pickerOverlay.Visible = false
			callback(charName)
		end)
	end
	pickerOverlay.Visible = true
end


-- === TAB 1: GLOBAL PLAY ===
local playerScroll = Instance.new("ScrollingFrame")
playerScroll.Size = UDim2.new(1, -20, 1, -15)
playerScroll.Position = UDim2.new(0, 10, 0, 5)
playerScroll.BackgroundTransparency = 1
playerScroll.ScrollBarThickness = 4
playerScroll.Parent = panelPlayer

local pLayout = Instance.new("UIListLayout")
pLayout.Padding = UDim.new(0, 6)
pLayout.Parent = playerScroll
pLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	playerScroll.CanvasSize = UDim2.new(0, 0, 0, pLayout.AbsoluteContentSize.Y + 20)
end)

createSectionHeader("TRACK SELECTOR", playerScroll)
local idInput = createLabeledInput("P_ID", "Audio ID", "Ej. 12345678", playerScroll)
local songNameLabel = Instance.new("TextLabel")
songNameLabel.Size = UDim2.new(1, 0, 0, 20)
songNameLabel.BackgroundTransparency = 1
songNameLabel.Text = "Waiting for ID..."
songNameLabel.TextColor3 = Color3.fromRGB(150, 255, 150)
songNameLabel.Font = Enum.Font.SourceSansItalic
songNameLabel.TextSize = 14
songNameLabel.TextXAlignment = Enum.TextXAlignment.Center
songNameLabel.Parent = playerScroll
setupSongFetcher(idInput, songNameLabel)

createSectionHeader("AUDIO PROPERTIES", playerScroll)
local volInput = createLabeledInput("P_Vol", "Volume", "Def: 2", playerScroll)
local speedInput = createLabeledInput("P_Speed", "Speed", "Def: 1", playerScroll)
local pitchInput = createLabeledInput("P_Pitch", "Pitch", "(Opcional)", playerScroll)

createSectionHeader("TIME JUMPS", playerScroll)
local timePosInput = createLabeledInput("P_Time", "Start Time", "Segundos", playerScroll)
local skipFromInput = createLabeledInput("P_SkipF", "Skip From", "Segundos", playerScroll)
local skipToInput = createLabeledInput("P_SkipT", "Skip To", "Segundos", playerScroll)

idInput.Text = lastConfig.id or ""
volInput.Text = lastConfig.volume or ""
speedInput.Text = lastConfig.speed or ""
pitchInput.Text = lastConfig.pitch or ""
timePosInput.Text = lastConfig.timePos or ""
skipFromInput.Text = lastConfig.skipStart or ""
skipToInput.Text = lastConfig.skipTo or ""
if idInput.Text ~= "" then idInput.Text = idInput.Text end -- Trigger fetch

local btnContainer = Instance.new("Frame")
btnContainer.Size = UDim2.new(1, 0, 0, 40)
btnContainer.BackgroundTransparency = 1
btnContainer.Parent = playerScroll

local playButton = Instance.new("TextButton")
playButton.Size = UDim2.new(0.48, 0, 1, 0)
playButton.Text = "PLAY GLOBAL"
playButton.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
playButton.TextColor3 = Color3.fromRGB(255, 255, 255)
playButton.Font = Enum.Font.FredokaOne
playButton.TextSize = 14
playButton.Parent = btnContainer
Instance.new("UICorner", playButton).CornerRadius = UDim.new(0, 6)
applyHoverEffects(playButton)

local stopButton = Instance.new("TextButton")
stopButton.Size = UDim2.new(0.48, 0, 1, 0)
stopButton.Position = UDim2.new(0.52, 0, 0, 0)
stopButton.Text = "RESTORE MUSIC"
stopButton.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
stopButton.TextColor3 = Color3.fromRGB(255, 255, 255)
stopButton.Font = Enum.Font.FredokaOne
stopButton.TextSize = 14
stopButton.Parent = btnContainer
Instance.new("UICorner", stopButton).CornerRadius = UDim.new(0, 6)
applyHoverEffects(stopButton)

-- === TAB 2: HISTORY ===
local historyScroll = Instance.new("ScrollingFrame")
historyScroll.Size = UDim2.new(1, -20, 1, -55)
historyScroll.Position = UDim2.new(0, 10, 0, 5)
historyScroll.BackgroundTransparency = 1
historyScroll.ScrollBarThickness = 4
historyScroll.Parent = panelHistory

local hLayout = Instance.new("UIListLayout")
hLayout.Padding = UDim.new(0, 5)
hLayout.Parent = historyScroll

local clearHistBtn = Instance.new("TextButton")
clearHistBtn.Size = UDim2.new(1, -20, 0, 35)
clearHistBtn.Position = UDim2.new(0, 10, 1, -45)
clearHistBtn.Text = "CLEAR HISTORY"
clearHistBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
clearHistBtn.TextColor3 = Color3.new(1,1,1)
clearHistBtn.Font = Enum.Font.FredokaOne
clearHistBtn.TextSize = 14
clearHistBtn.Parent = panelHistory
Instance.new("UICorner", clearHistBtn).CornerRadius = UDim.new(0, 6)
applyHoverEffects(clearHistBtn)

renderHistory = function()
	for _, c in ipairs(historyScroll:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	for i = #songHistory, 1, -1 do
		local track = songHistory[i]
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -10, 0, 35)
		btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
		btn.Text = "  🎵 " .. tostring(track.id) .. " | Spd: " .. tostring(track.speed)
		btn.TextColor3 = Color3.new(1,1,1)
		btn.Font = Enum.Font.SourceSansBold
		btn.TextSize = 15
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.Parent = historyScroll
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
		applyHoverEffects(btn)

		btn.MouseButton1Click:Connect(function()
			idInput.Text = tostring(track.id)
			volInput.Text = tostring(track.volume)
			speedInput.Text = tostring(track.speed)
			pitchInput.Text = tostring(track.pitch)
			timePosInput.Text = tostring(track.timePos)
			skipFromInput.Text = tostring(track.skipStart)
			skipToInput.Text = tostring(track.skipTo)

			for _, p in ipairs(panels) do p.panel.Visible = false; p.btn.BackgroundColor3 = Color3.fromRGB(25, 25, 35); p.btn.TextColor3 = Color3.new(0.7,0.7,0.7) end
			panels[1].panel.Visible = true; panels[1].btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55); panels[1].btn.TextColor3 = Color3.fromRGB(255, 105, 180)
		end)
	end
	historyScroll.CanvasSize = UDim2.new(0,0,0, hLayout.AbsoluteContentSize.Y)
end

clearHistBtn.MouseButton1Click:Connect(function()
	songHistory = {}
	if saveConfigEvent then saveConfigEvent:FireServer(ATTR_HISTORY, songHistory) end
	renderHistory()
end)


-- ==========================================
-- SHARED EDITOR FOR LMS (Used by Tabs 3 & 4)
-- ==========================================
local selectedLMSKey = "amy_prime"

local lmsEditorScroll = Instance.new("ScrollingFrame")
lmsEditorScroll.Size = UDim2.new(0.6, -15, 1, -10)
lmsEditorScroll.Position = UDim2.new(0.4, 10, 0, 5)
lmsEditorScroll.BackgroundTransparency = 1
lmsEditorScroll.ScrollBarThickness = 4

local leLayout = Instance.new("UIListLayout")
leLayout.Padding = UDim.new(0, 5)
leLayout.Parent = lmsEditorScroll
leLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	lmsEditorScroll.CanvasSize = UDim2.new(0, 0, 0, leLayout.AbsoluteContentSize.Y + 10)
end)

local editorTitle = Instance.new("TextLabel")
editorTitle.Size = UDim2.new(1, 0, 0, 25)
editorTitle.BackgroundTransparency = 1
editorTitle.Text = "EDITING: AMY PRIME"
editorTitle.TextColor3 = Color3.fromRGB(255, 105, 180)
editorTitle.Font = Enum.Font.FredokaOne
editorTitle.TextSize = 15
editorTitle.Parent = lmsEditorScroll

local customTagsHeader = createSectionHeader("TARGET CHARACTERS", lmsEditorScroll)

local charPickerContainer = Instance.new("Frame")
charPickerContainer.Size = UDim2.new(1, 0, 0, 35)
charPickerContainer.BackgroundTransparency = 1
charPickerContainer.Parent = lmsEditorScroll

local char1Btn = Instance.new("TextButton")
char1Btn.Size = UDim2.new(0.48, 0, 1, 0)
char1Btn.BackgroundColor3 = Color3.fromRGB(50, 100, 200)
char1Btn.Text = "Tag 1: [Select]"
char1Btn.TextColor3 = Color3.new(1,1,1)
char1Btn.Font = Enum.Font.FredokaOne
char1Btn.TextSize = 12
char1Btn.Parent = charPickerContainer
Instance.new("UICorner", char1Btn).CornerRadius = UDim.new(0, 6)

local char2Btn = Instance.new("TextButton")
char2Btn.Size = UDim2.new(0.48, 0, 1, 0)
char2Btn.Position = UDim2.new(0.52, 0, 0, 0)
char2Btn.BackgroundColor3 = Color3.fromRGB(200, 100, 50)
char2Btn.Text = "Tag 2: [Select]"
char2Btn.TextColor3 = Color3.new(1,1,1)
char2Btn.Font = Enum.Font.FredokaOne
char2Btn.TextSize = 12
char2Btn.Parent = charPickerContainer
Instance.new("UICorner", char2Btn).CornerRadius = UDim.new(0, 6)

-- Variables ocultas para guardar tags
local currentTag1 = ""
local currentTag2 = ""

char1Btn.MouseButton1Click:Connect(function()
	openCharacterPicker(function(selected)
		currentTag1 = selected
		char1Btn.Text = "Tag 1: " .. selected
	end)
end)

char2Btn.MouseButton1Click:Connect(function()
	openCharacterPicker(function(selected)
		currentTag2 = selected
		char2Btn.Text = "Tag 2: " .. selected
	end)
end)

createSectionHeader("AUDIO SETTINGS", lmsEditorScroll)
local lmsIdInput = createLabeledInput("LMSID", "Audio ID", "Track ID", lmsEditorScroll)

local lmsNameLabel = songNameLabel:Clone()
lmsNameLabel.Parent = lmsEditorScroll
lmsNameLabel.Position = UDim2.new(0,0,0,0)
lmsNameLabel.Size = UDim2.new(1, 0, 0, 20)
setupSongFetcher(lmsIdInput, lmsNameLabel)

local lmsVolInput = createLabeledInput("LMSVol", "Volume", "Def: 2", lmsEditorScroll)
local lmsSpdInput = createLabeledInput("LMSSpd", "Speed", "Def: 1", lmsEditorScroll)
local lmsPitchInput = createLabeledInput("LMSPitch", "Pitch", "(Opcional)", lmsEditorScroll)
local lmsDurInput = createLabeledInput("LMSDur", "Duration", "0 = Auto", lmsEditorScroll)

local applyLmsBtn = Instance.new("TextButton")
applyLmsBtn.Size = UDim2.new(0.48, 0, 0, 35)
applyLmsBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 255)
applyLmsBtn.Text = "SAVE LMS"
applyLmsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyLmsBtn.Font = Enum.Font.FredokaOne
applyLmsBtn.TextSize = 14
applyLmsBtn.Parent = lmsEditorScroll
Instance.new("UICorner", applyLmsBtn).CornerRadius = UDim.new(0, 6)
applyHoverEffects(applyLmsBtn)

local deleteLmsBtn = Instance.new("TextButton")
deleteLmsBtn.Size = UDim2.new(0.48, 0, 0, 35)
deleteLmsBtn.Position = UDim2.new(0.52, 0, 0, 0)
deleteLmsBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
deleteLmsBtn.Text = "DELETE / RESET"
deleteLmsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
deleteLmsBtn.Font = Enum.Font.FredokaOne
deleteLmsBtn.TextSize = 14
deleteLmsBtn.Parent = lmsEditorScroll
Instance.new("UICorner", deleteLmsBtn).CornerRadius = UDim.new(0, 6)
applyHoverEffects(deleteLmsBtn)

local lmsButtons = {}
local function loadLmsConfigToEditor(key, displayName)
	selectedLMSKey = key
	editorTitle.Text = "EDITING: " .. string.upper(displayName)

	for _, b in ipairs(lmsButtons) do
		b.BackgroundColor3 = (b.Name == key) and Color3.fromRGB(255, 105, 180) or Color3.fromRGB(30, 30, 35)
		b.TextColor3 = (b.Name == key) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 180)
	end

	local cfg = lmsConfigs[key] or {}
	currentTag1 = cfg.char1 or ""
	currentTag2 = cfg.char2 or ""
	char1Btn.Text = currentTag1 ~= "" and ("Tag 1: " .. currentTag1) or "Tag 1: [Select]"
	char2Btn.Text = currentTag2 ~= "" and ("Tag 2: " .. currentTag2) or "Tag 2: [Select]"

	lmsIdInput.Text = cfg.id or ""
	lmsVolInput.Text = cfg.volume or ""
	lmsSpdInput.Text = cfg.speed or ""
	lmsPitchInput.Text = cfg.pitch or ""
	lmsDurInput.Text = cfg.duration or ""

	if string.find(key, "custom_duo") then
		customTagsHeader.Visible = true
		charPickerContainer.Visible = true
	else
		customTagsHeader.Visible = false
		charPickerContainer.Visible = false
	end
end

local amyLmsScroll = Instance.new("ScrollingFrame")
amyLmsScroll.Size = UDim2.new(0.4, 0, 1, -10)
amyLmsScroll.Position = UDim2.new(0, 5, 0, 5)
amyLmsScroll.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
amyLmsScroll.BorderSizePixel = 0
amyLmsScroll.ScrollBarThickness = 2
amyLmsScroll.Parent = panelAmyLMS
Instance.new("UICorner", amyLmsScroll).CornerRadius = UDim.new(0, 6)

local alLayout = Instance.new("UIListLayout")
alLayout.Padding = UDim.new(0, 2)
alLayout.Parent = amyLmsScroll
alLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	amyLmsScroll.CanvasSize = UDim2.new(0, 0, 0, alLayout.AbsoluteContentSize.Y)
end)

local function createLmsButton(key, displayName, iconId, parentScroll)
	local btn = Instance.new("TextButton")
	btn.Name = key
	btn.Size = UDim2.new(1, 0, 0, 35)
	btn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	btn.Text = "  " .. displayName
	btn.TextColor3 = Color3.fromRGB(180, 180, 180)
	btn.Font = Enum.Font.SourceSansBold
	btn.TextSize = 13
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Parent = parentScroll

	if iconId then
		local icon = Instance.new("ImageLabel")
		icon.Size = UDim2.new(0, 20, 0, 20)
		icon.Position = UDim2.new(1, -25, 0.5, -10)
		icon.BackgroundTransparency = 1
		icon.Image = "rbxassetid://" .. tostring(iconId)
		icon.Parent = btn
	end

	table.insert(lmsButtons, btn)
	btn.MouseButton1Click:Connect(function()
		lmsEditorScroll.Parent = btn.Parent.Parent
		loadLmsConfigToEditor(key, displayName)
	end)
end

createLmsButton("amy_prime", "Amy (Solo)", 96663607263210, amyLmsScroll)
createLmsButton("duo_sonic", "Sonic (Duo)", 73545495297148, amyLmsScroll)

local allSurvivors = dataStorage.requestAsset("characters", "survivors")
if allSurvivors then
	for _, charKey in ipairs(allSurvivors) do
		if charKey ~= "sonic" then
			local cIcon = dataStorage.requestAsset("characterIcons", charKey, 1)
			createLmsButton("duo_" .. charKey, string.upper(charKey) .. " (Duo)", cIcon, amyLmsScroll)
		end
	end
end

local customLmsScroll = Instance.new("ScrollingFrame")
customLmsScroll.Name = "CustomLmsScroll"
customLmsScroll.Size = UDim2.new(0.4, 0, 1, -45)
customLmsScroll.Position = UDim2.new(0, 5, 0, 5)
customLmsScroll.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
customLmsScroll.BorderSizePixel = 0
customLmsScroll.ScrollBarThickness = 2
customLmsScroll.Parent = panelCustomLMS
Instance.new("UICorner", customLmsScroll).CornerRadius = UDim.new(0, 6)

local clLayout = Instance.new("UIListLayout")
clLayout.Padding = UDim.new(0, 2)
clLayout.Parent = customLmsScroll
clLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	customLmsScroll.CanvasSize = UDim2.new(0, 0, 0, clLayout.AbsoluteContentSize.Y)
end)

local addCustomBtn = Instance.new("TextButton")
addCustomBtn.Size = UDim2.new(0.48, 0, 0, 30)
addCustomBtn.Position = UDim2.new(0, 5, 1, -35)
addCustomBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 50)
addCustomBtn.Text = "+ ADD CUSTOM"
addCustomBtn.TextColor3 = Color3.new(1,1,1)
addCustomBtn.Font = Enum.Font.FredokaOne
addCustomBtn.TextSize = 13
addCustomBtn.Parent = panelCustomLMS
Instance.new("UICorner", addCustomBtn).CornerRadius = UDim.new(0, 6)
applyHoverEffects(addCustomBtn)

local resetAllBtn = Instance.new("TextButton")
resetAllBtn.Size = UDim2.new(0.48, 0, 0, 30)
resetAllBtn.Position = UDim2.new(0.52, -5, 1, -35)
resetAllBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
resetAllBtn.Text = "RESET ALL"
resetAllBtn.TextColor3 = Color3.new(1,1,1)
resetAllBtn.Font = Enum.Font.FredokaOne
resetAllBtn.TextSize = 13
resetAllBtn.Parent = panelCustomLMS
Instance.new("UICorner", resetAllBtn).CornerRadius = UDim.new(0, 6)
applyHoverEffects(resetAllBtn)

local customDuoCounter = 0
for key, data in pairs(lmsConfigs) do
	if string.find(key, "custom_duo_") then
		local num = tonumber(string.match(key, "%d+"))
		if num and num > customDuoCounter then customDuoCounter = num end
		createLmsButton(key, "Custom Duo " .. num, nil, customLmsScroll)
	end
end
if customDuoCounter == 0 then
	customDuoCounter = 1
	createLmsButton("custom_duo_1", "Custom Duo 1", nil, customLmsScroll)
end

addCustomBtn.MouseButton1Click:Connect(function()
	customDuoCounter = customDuoCounter + 1
	local newKey = "custom_duo_" .. customDuoCounter
	createLmsButton(newKey, "Custom Duo " .. customDuoCounter, nil, customLmsScroll)
end)

resetAllBtn.MouseButton1Click:Connect(function()
	lmsConfigs = {}
	if saveConfigEvent then saveConfigEvent:FireServer(ATTR_LMS_CONFIGS, lmsConfigs) end
	overrideRemote:FireServer("UpdateLMSConfigs", lmsConfigs)

	for _, child in ipairs(customLmsScroll:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end

	customDuoCounter = 1
	createLmsButton("custom_duo_1", "Custom Duo 1", nil, customLmsScroll)

	resetAllBtn.Text = "CLEARED!"
	resetAllBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
	task.wait(1)
	resetAllBtn.Text = "RESET ALL"
	resetAllBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)

	loadLmsConfigToEditor("amy_prime", "Amy (Solo)")
end)

deleteLmsBtn.MouseButton1Click:Connect(function()
	lmsConfigs[selectedLMSKey] = nil
	if saveConfigEvent then saveConfigEvent:FireServer(ATTR_LMS_CONFIGS, lmsConfigs) end
	overrideRemote:FireServer("UpdateLMSConfigs", lmsConfigs)

	deleteLmsBtn.Text = "DELETED!"
	deleteLmsBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
	task.wait(1)
	deleteLmsBtn.Text = "DELETE / RESET"
	deleteLmsBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)

	loadLmsConfigToEditor(selectedLMSKey, string.upper(selectedLMSKey))
end)

applyLmsBtn.MouseButton1Click:Connect(function()
	local numericId = string.match(lmsIdInput.Text, "%d+") or ""
	local volVal = tonumber(lmsVolInput.Text) or 2.5
	local spdVal = tonumber(lmsSpdInput.Text) or 1
	local pitchVal = tonumber(lmsPitchInput.Text) or 1
	local durVal = tonumber(lmsDurInput.Text) or 0

	lmsConfigs[selectedLMSKey] = {
		id = numericId,
		volume = volVal,
		speed = spdVal,
		pitch = pitchVal,
		duration = durVal,
		char1 = string.lower(currentTag1),
		char2 = string.lower(currentTag2)
	}

	if saveConfigEvent then saveConfigEvent:FireServer(ATTR_LMS_CONFIGS, lmsConfigs) end
	overrideRemote:FireServer("UpdateLMSConfigs", lmsConfigs)

	applyLmsBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
	applyLmsBtn.Text = "SAVED SUCCESSFULLY!"
	task.wait(1.5)
	applyLmsBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 255)
	applyLmsBtn.Text = "SAVE LMS"
end)

playButton.MouseButton1Click:Connect(function()
	local numericId = string.match(idInput.Text, "%d+")
	if not numericId then idInput.Text = "INVALID ID"; task.wait(1); idInput.Text = ""; return end

	local volVal = tonumber(volInput.Text) or 2
	local speedVal = tonumber(speedInput.Text) or 1
	local pitchVal = tonumber(pitchInput.Text) or 1
	local timePosVal = tonumber(timePosInput.Text) or 0
	local skipStartVal = tonumber(skipFromInput.Text) or 0
	local skipToVal = tonumber(skipToInput.Text) or 0

	local currentConfig = {
		id = numericId, volume = volVal, speed = speedVal, pitch = pitchVal,
		timePos = timePosVal, skipStart = skipStartVal, skipTo = skipToVal
	}

	if saveConfigEvent then saveConfigEvent:FireServer(ATTR_LAST_CONFIG, currentConfig) end

	local isDuplicate = false
	if #songHistory > 0 and songHistory[#songHistory].id == numericId then isDuplicate = true end

	if not isDuplicate then
		table.insert(songHistory, currentConfig)
		if #songHistory > 20 then table.remove(songHistory, 1) end
		if saveConfigEvent then saveConfigEvent:FireServer(ATTR_HISTORY, songHistory) end
		renderHistory()
	end

	overrideRemote:FireServer("Play", currentConfig)
	playButton.Text = "PLAYING..."
	task.wait(1)
	playButton.Text = "PLAY GLOBAL"
end)

stopButton.MouseButton1Click:Connect(function()
	overrideRemote:FireServer("Stop")
	stopButton.Text = "RESTORED"
	task.wait(1)
	stopButton.Text = "RESTORE MUSIC"
end)

if idInput.Text ~= "" then idInput.Text = idInput.Text end
renderHistory()

task.delay(0.5, function()
	lmsEditorScroll.Parent = panelAmyLMS
	loadLmsConfigToEditor("amy_prime", "Amy (Solo)")
end)

print("✅ [AMY PRIME] Audio Isolator V6.5 (LMS Delete/Reset & Spectr Config) cargado.")