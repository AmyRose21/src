local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = Players.LocalPlayer

if LocalPlayer.Name ~= "AmyRose_Dm0" and not RunService:IsStudio() then
	script:Destroy()
	return
end

local remotes = ReplicatedStorage:WaitForChild("remotes", 10)
local adminStandRemote = remotes:FindFirstChild("AdminStickyChaosRemote")
if not adminStandRemote then
	adminStandRemote = Instance.new("RemoteEvent")
	adminStandRemote.Name = "AdminStickyChaosRemote"
	adminStandRemote.Parent = remotes
end

local saveConfigEvent = remotes:WaitForChild("SaveGUIConfig")
local getConfigFunc = remotes:WaitForChild("GetGUIConfigs")
local dataStorage = require(LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("client"):WaitForChild("dataStorage"))

-- Variables de guardado en la Nube / Local
local cloudData = getConfigFunc:InvokeServer() or {}
local ATTR_POS_X = "StickyChaosGui_X"
local ATTR_POS_Y = "StickyChaosGui_Y"
local ATTR_MIN = "StickyChaosGui_Minimized"
local ATTR_STYLE = "StickyChaosGui_Style"

local savedX = cloudData[ATTR_POS_X]
local savedY = cloudData[ATTR_POS_Y]
local minimized = cloudData[ATTR_MIN] or false
local currentStyle = cloudData[ATTR_STYLE] or "Portal"

local startPosition = UDim2.new(0.02, 0, 0.4, 0)
if savedX and savedY then
	local xOff = cloudData[ATTR_POS_X .. "_Off"] or 0
	local yOff = cloudData[ATTR_POS_Y .. "_Off"] or 0
	startPosition = UDim2.new(savedX, xOff, savedY, yOff)
end

local COOLDOWN = 10
local onCooldown = false
local currentMode = "Auto"
local manualSubMode = "Floor"
local isMenuOpen = false

local selectedAlly = nil
local selectedAllyMode = nil

-- === CONSTRUCCIÓN DE LA UI ===
local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("AdminStickyChaosGUI")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AdminStickyChaosGUI"
gui.ResetOnSpawn = false -- Se mantiene viva para evitar bugs de replicación
gui.Parent = playerGui

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 60, 0, 60)
openBtn.Position = UDim2.new(0.02, 0, 0.8, 0)
openBtn.BackgroundColor3 = Color3.fromRGB(100, 20, 150)
openBtn.Text = "🌀\n[X]"
openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
openBtn.Font = Enum.Font.FredokaOne
openBtn.TextSize = 14
openBtn.Visible = true
openBtn.Parent = gui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(1, 0)
local strokeOpen = Instance.new("UIStroke", openBtn)
strokeOpen.Color = Color3.fromRGB(150, 50, 255)
strokeOpen.Thickness = 2

local mainFrame = Instance.new("Frame")
mainFrame.Size = minimized and UDim2.new(0, 250, 0, 35) or UDim2.new(0, 250, 0, 360)
mainFrame.Position = startPosition
mainFrame.BackgroundColor3 = Color3.fromRGB(35, 15, 45)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Visible = false
mainFrame.Parent = gui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", mainFrame).Color = Color3.fromRGB(150, 50, 255)

local titleBar = Instance.new("TextLabel")
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(100, 20, 150)
titleBar.Text = " 🌀 STICKY CHAOS [X]"
titleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
titleBar.Font = Enum.Font.FredokaOne
titleBar.TextSize = 16
titleBar.TextXAlignment = Enum.TextXAlignment.Left
titleBar.Active = true
titleBar.Parent = mainFrame
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 8)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 35, 0, 35)
closeBtn.Position = UDim2.new(1, -35, 0, 0)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
closeBtn.Font = Enum.Font.FredokaOne
closeBtn.TextSize = 22
closeBtn.Parent = titleBar

local controlsFrame = Instance.new("Frame")
controlsFrame.Size = UDim2.new(1, -10, 0, 70)
controlsFrame.Position = UDim2.new(0, 5, 0, 40)
controlsFrame.BackgroundTransparency = 1
controlsFrame.Parent = mainFrame

local modeBtn = Instance.new("TextButton")
modeBtn.Size = UDim2.new(0.48, 0, 0, 30)
modeBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 100)
modeBtn.Text = "MODO: AUTO"
modeBtn.TextColor3 = Color3.new(1,1,1)
modeBtn.Font = Enum.Font.FredokaOne
modeBtn.TextSize = 12
modeBtn.Parent = controlsFrame
Instance.new("UICorner", modeBtn).CornerRadius = UDim.new(0, 6)

local styleBtn = Instance.new("TextButton")
styleBtn.Size = UDim2.new(0.48, 0, 0, 30)
styleBtn.Position = UDim2.new(0.52, 0, 0, 0)
styleBtn.BackgroundColor3 = currentStyle == "Portal" and Color3.fromRGB(150, 50, 255) or Color3.fromRGB(255, 200, 0)
styleBtn.Text = "ESTILO: " .. string.upper(currentStyle)
styleBtn.TextColor3 = currentStyle == "Portal" and Color3.new(1,1,1) or Color3.new(0,0,0)
styleBtn.Font = Enum.Font.FredokaOne
styleBtn.TextSize = 12
styleBtn.Parent = controlsFrame
Instance.new("UICorner", styleBtn).CornerRadius = UDim.new(0, 6)

local subModeFrame = Instance.new("Frame")
subModeFrame.Size = UDim2.new(1, 0, 0, 35)
subModeFrame.Position = UDim2.new(0, 0, 0, 35)
subModeFrame.BackgroundTransparency = 1
subModeFrame.Visible = false
subModeFrame.Parent = controlsFrame

local btnFloor = Instance.new("TextButton", subModeFrame)
btnFloor.Size = UDim2.new(0.32, 0, 1, 0); btnFloor.Position = UDim2.new(0, 0, 0, 0)
btnFloor.BackgroundColor3 = Color3.fromRGB(150, 50, 255); btnFloor.Text = "PISO"; btnFloor.TextColor3 = Color3.new(1,1,1); btnFloor.Font = Enum.Font.FredokaOne; btnFloor.TextSize = 11
Instance.new("UICorner", btnFloor).CornerRadius = UDim.new(0, 4)

local btnWall = Instance.new("TextButton", subModeFrame)
btnWall.Size = UDim2.new(0.32, 0, 1, 0); btnWall.Position = UDim2.new(0.34, 0, 0, 0)
btnWall.BackgroundColor3 = Color3.fromRGB(60, 20, 100); btnWall.Text = "PARED"; btnWall.TextColor3 = Color3.new(1,1,1); btnWall.Font = Enum.Font.FredokaOne; btnWall.TextSize = 11
Instance.new("UICorner", btnWall).CornerRadius = UDim.new(0, 4)

local btnRandom = Instance.new("TextButton", subModeFrame)
btnRandom.Size = UDim2.new(0.32, 0, 1, 0); btnRandom.Position = UDim2.new(0.68, 0, 0, 0)
btnRandom.BackgroundColor3 = Color3.fromRGB(60, 20, 100); btnRandom.Text = "RANDOM"; btnRandom.TextColor3 = Color3.new(1,1,1); btnRandom.Font = Enum.Font.FredokaOne; btnRandom.TextSize = 11
Instance.new("UICorner", btnRandom).CornerRadius = UDim.new(0, 4)

local castMainBtn = Instance.new("TextButton")
castMainBtn.Size = UDim2.new(1, -10, 0, 35)
castMainBtn.Position = UDim2.new(0, 5, 0, 115)
castMainBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 150)
castMainBtn.Text = "CREAR AQUI [Z]"
castMainBtn.TextColor3 = Color3.new(1,1,1)
castMainBtn.Font = Enum.Font.FredokaOne
castMainBtn.TextSize = 15
castMainBtn.Parent = mainFrame
Instance.new("UICorner", castMainBtn).CornerRadius = UDim.new(0, 6)

local allyScroll = Instance.new("ScrollingFrame")
allyScroll.Size = UDim2.new(1, -10, 1, -160)
allyScroll.Position = UDim2.new(0, 5, 0, 155)
allyScroll.BackgroundTransparency = 1
allyScroll.ScrollBarThickness = 4
allyScroll.Parent = mainFrame
local allyLayout = Instance.new("UIListLayout")
allyLayout.Padding = UDim.new(0, 5)
allyLayout.Parent = allyScroll

local function updateMainBtnText()
	if onCooldown then return end
	if selectedAlly and selectedAlly.Parent then
		if selectedAllyMode == "GoToAlly" then
			castMainBtn.Text = "IR A " .. string.upper(selectedAlly.Name) .. " [Z]"
			castMainBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
		else
			castMainBtn.Text = "TRAER A " .. string.upper(selectedAlly.Name) .. " [Z]"
			castMainBtn.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
		end
	else
		castMainBtn.Text = "CREAR PORTAL [Z]"
		castMainBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 150)
	end
end

local function updateSubMode(selected)
	if currentStyle == "Ring" and (selected == "Floor" or selected == "Wall") then
		selected = "Random"
	end
	manualSubMode = selected

	if currentStyle == "Ring" then
		btnFloor.BackgroundColor3 = Color3.fromRGB(20, 20, 20); btnFloor.TextColor3 = Color3.fromRGB(100, 100, 100)
		btnWall.BackgroundColor3 = Color3.fromRGB(20, 20, 20); btnWall.TextColor3 = Color3.fromRGB(100, 100, 100)
		btnRandom.BackgroundColor3 = Color3.fromRGB(150, 50, 255); btnRandom.TextColor3 = Color3.fromRGB(255, 255, 255)
	else
		btnFloor.BackgroundColor3 = selected == "Floor" and Color3.fromRGB(150, 50, 255) or Color3.fromRGB(60, 20, 100); btnFloor.TextColor3 = Color3.fromRGB(255, 255, 255)
		btnWall.BackgroundColor3 = selected == "Wall" and Color3.fromRGB(150, 50, 255) or Color3.fromRGB(60, 20, 100); btnWall.TextColor3 = Color3.fromRGB(255, 255, 255)
		btnRandom.BackgroundColor3 = selected == "Random" and Color3.fromRGB(150, 50, 255) or Color3.fromRGB(60, 20, 100); btnRandom.TextColor3 = Color3.fromRGB(255, 255, 255)
	end
end

btnFloor.MouseButton1Click:Connect(function() if currentStyle == "Portal" then updateSubMode("Floor") end end)
btnWall.MouseButton1Click:Connect(function() if currentStyle == "Portal" then updateSubMode("Wall") end end)
btnRandom.MouseButton1Click:Connect(function() updateSubMode("Random") end)

modeBtn.MouseButton1Click:Connect(function()
	if currentMode == "Auto" then
		currentMode = "Manual"
		modeBtn.Text = "MODO: MANUAL"
		modeBtn.BackgroundColor3 = Color3.fromRGB(200, 100, 50)
		subModeFrame.Visible = true
	else
		currentMode = "Auto"
		modeBtn.Text = "MODO: AUTO"
		modeBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 100)
		subModeFrame.Visible = false
	end
end)

styleBtn.MouseButton1Click:Connect(function()
	if currentStyle == "Portal" then
		currentStyle = "Ring"
		styleBtn.Text = "ESTILO: RING"
		styleBtn.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
		styleBtn.TextColor3 = Color3.new(0,0,0)
		updateSubMode("Random")
	else
		currentStyle = "Portal"
		styleBtn.Text = "ESTILO: PORTAL"
		styleBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 255)
		styleBtn.TextColor3 = Color3.new(1,1,1)
		updateSubMode(manualSubMode)
	end
	saveConfigEvent:FireServer(ATTR_STYLE, currentStyle)
end)

local function getAimData()
	local stats = LocalPlayer.PlayerGui:FindFirstChild("stats")
	local device = stats and stats:GetAttribute("currentActiveDevice") or "computer"
	if device == "mobile" or device == "xbox" or device == "playstation" then
		local cam = workspace.CurrentCamera
		local ray = cam:ViewportPointToRay(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {LocalPlayer.Character}
		local res = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		return res and res.Position or (ray.Origin + ray.Direction * 100), res and res.Instance or nil
	else
		local mouse = LocalPlayer:GetMouse()
		return mouse.Hit.Position, mouse.Target
	end
end

local function executeStand()
	local char = LocalPlayer.Character
	if not char or char:HasTag("dead") or char:HasTag("stunned") then return end
	if onCooldown then return end

	onCooldown = true
	castMainBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)

	local targetPos, targetInst = getAimData()
	local finalMode = currentMode
	local allyTarget = nil

	if selectedAlly then
		finalMode = selectedAllyMode
		allyTarget = selectedAlly
	elseif currentMode == "Manual" then
		finalMode = manualSubMode
	end

	adminStandRemote:FireServer({
		Mode = finalMode,
		Style = currentStyle,
		HitPos = targetPos,
		TargetInst = targetInst,
		TargetPlayer = allyTarget
	})

	selectedAlly = nil
	selectedAllyMode = nil

	task.spawn(function()
		local timer = COOLDOWN
		while timer > 0 do
			castMainBtn.Text = string.format("COOLDOWN: %.1fs", timer)
			task.wait(0.1)
			timer -= 0.1
		end
		onCooldown = false
		updateMainBtnText()
	end)
end

local function toggleAllySelection(p, action)
	if selectedAlly == p and selectedAllyMode == action then
		selectedAlly = nil
		selectedAllyMode = nil
	else
		selectedAlly = p
		selectedAllyMode = action
	end
	updateMainBtnText()
end

local function refreshAllies()
	for _, child in ipairs(allyScroll:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end

	if selectedAlly and (not selectedAlly.Character or not selectedAlly.Character:HasTag("in-game") or selectedAlly.Character:HasTag("dead")) then
		selectedAlly = nil
		selectedAllyMode = nil
		updateMainBtnText()
	end

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and p.Character:HasTag("in-game") and not p.Character:HasTag("exe") and not p.Character:HasTag("dead") then
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 35)
			row.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
			row.Parent = allyScroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.new(0.45, 0, 1, 0)
			nameLbl.Position = UDim2.new(0.05, 0, 0, 0)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Text = p.Name
			nameLbl.TextColor3 = Color3.new(1,1,1)
			nameLbl.Font = Enum.Font.SourceSansBold
			nameLbl.TextSize = 13
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.Parent = row

			local isSelectedIr = (selectedAlly == p and selectedAllyMode == "GoToAlly")
			local btnIr = Instance.new("TextButton")
			btnIr.Size = UDim2.new(0.2, 0, 0.8, 0)
			btnIr.Position = UDim2.new(0.5, 0, 0.1, 0)
			btnIr.BackgroundColor3 = isSelectedIr and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 150, 255)
			btnIr.Text = "IR"
			btnIr.TextColor3 = isSelectedIr and Color3.fromRGB(0, 150, 255) or Color3.new(1,1,1)
			btnIr.Font = Enum.Font.FredokaOne
			btnIr.TextSize = 11
			btnIr.Parent = row
			Instance.new("UICorner", btnIr).CornerRadius = UDim.new(0, 4)
			btnIr.MouseButton1Click:Connect(function() toggleAllySelection(p, "GoToAlly"); refreshAllies() end)

			local isSelectedTraer = (selectedAlly == p and selectedAllyMode == "BringAlly")
			local btnTraer = Instance.new("TextButton")
			btnTraer.Size = UDim2.new(0.25, 0, 0.8, 0)
			btnTraer.Position = UDim2.new(0.72, 0, 0.1, 0)
			btnTraer.BackgroundColor3 = isSelectedTraer and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 150, 0)
			btnTraer.Text = "TRAER"
			btnTraer.TextColor3 = isSelectedTraer and Color3.fromRGB(255, 150, 0) or Color3.new(1,1,1)
			btnTraer.Font = Enum.Font.FredokaOne
			btnTraer.TextSize = 11
			btnTraer.Parent = row
			Instance.new("UICorner", btnTraer).CornerRadius = UDim.new(0, 4)
			btnTraer.MouseButton1Click:Connect(function() toggleAllySelection(p, "BringAlly"); refreshAllies() end)
		end
	end
	allyScroll.CanvasSize = UDim2.new(0, 0, 0, allyLayout.AbsoluteContentSize.Y)
end

local function toggleMenu()
	isMenuOpen = not isMenuOpen
	mainFrame.Visible = isMenuOpen
	openBtn.Visible = not isMenuOpen
end

openBtn.MouseButton1Click:Connect(toggleMenu)
closeBtn.MouseButton1Click:Connect(toggleMenu)

local dragging, dragInput, dragStart, lastPos
titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		lastPos = mainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				saveConfigEvent:FireServer(ATTR_POS_X, mainFrame.Position.X.Scale)
				saveConfigEvent:FireServer(ATTR_POS_Y, mainFrame.Position.Y.Scale)
				saveConfigEvent:FireServer(ATTR_POS_X .. "_Off", mainFrame.Position.X.Offset)
				saveConfigEvent:FireServer(ATTR_POS_Y .. "_Off", mainFrame.Position.Y.Offset)
			end
		end)
	end
end)
titleBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(lastPos.X.Scale, lastPos.X.Offset + delta.X, lastPos.Y.Scale, lastPos.Y.Offset + delta.Y)
	end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.X then
		toggleMenu()
	elseif input.KeyCode == Enum.KeyCode.Z and isMenuOpen then
		executeStand()
	end
end)

castMainBtn.MouseButton1Click:Connect(function() executeStand() end)

-- Limpiar estado al reinicio del personaje
LocalPlayer.CharacterAdded:Connect(function()
	isMenuOpen = false
	mainFrame.Visible = false
	openBtn.Visible = true
	onCooldown = false
	selectedAlly = nil
	selectedAllyMode = nil
	updateMainBtnText()
end)

local frameCounter = 0
local MIN_CAM_DIST = 12

RunService.RenderStepped:Connect(function()
	if isMenuOpen then
		frameCounter = frameCounter + 1
		if frameCounter > 60 then
			frameCounter = 0
			refreshAllies()
		end
	end

	local camPos = workspace.CurrentCamera.CFrame.Position
	for _, portal in ipairs(CollectionService:GetTagged("ChaosPortal")) do
		local dist = (portal.Position - camPos).Magnitude
		local shouldHide = dist < MIN_CAM_DIST

		for _, desc in ipairs(portal:GetDescendants()) do
			if desc:IsA("BasePart") or desc:IsA("Decal") then
				if not desc:GetAttribute("OrigTrans") then
					desc:SetAttribute("OrigTrans", desc.Transparency)
				end
				desc.Transparency = shouldHide and 1 or desc:GetAttribute("OrigTrans")
			elseif desc:IsA("ParticleEmitter") or desc:IsA("Beam") or desc:IsA("Trail") then
				if desc:GetAttribute("OrigRate") == nil then
					desc:SetAttribute("OrigRate", desc.Rate)
				end
				desc.Rate = shouldHide and 0 or desc:GetAttribute("OrigRate")
			end
		end

		if portal:IsA("BasePart") then
			if not portal:GetAttribute("OrigTrans") then
				portal:SetAttribute("OrigTrans", portal.Transparency)
			end
			portal.Transparency = shouldHide and 1 or portal:GetAttribute("OrigTrans")
		end
	end
end)

-- Estado inicial
updateSubMode(manualSubMode)