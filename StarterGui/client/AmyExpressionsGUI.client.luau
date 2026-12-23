--!strict
-- AmyExpressionsGUI.client.luau (PERSISTENTE)
-- Interfaz de Control de Expresiones Faciales
-- ACTUALIZADO: Posición y estado Minimizado guardado en la nube (Cloud Save).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local AUTHORIZED_USER = "AmyRose_Dm0"

-- Atributos para guardar configuración
local ATTR_POS_X = "AmyExprGui_X"
local ATTR_POS_Y = "AmyExprGui_Y"
local ATTR_MINIMIZED = "AmyExprGui_Minimized"

-- [SEGURIDAD] Autodestrucción
if player.Name ~= AUTHORIZED_USER then
	script:Destroy()
	return
end

local remotes = ReplicatedStorage:WaitForChild("remotes", 30)
if not remotes then return end

local expressionRemote = remotes:WaitForChild("expressions")

-- [NUEVO] Remotes del Sistema de Guardado en la Nube
local saveConfigEvent = remotes:WaitForChild("SaveGUIConfig")
local getConfigFunc = remotes:WaitForChild("GetGUIConfigs")

local EMOTIONS = {
	"default", "happy", "sad", "worried",
	"surprised", "angry", "serious", "tired", "dead"
}
local EYES_STATES = {
	"regularEyes", "scaredEyes", "bloodshot", "removeBloodshot"
}

-- [PERSISTENCIA DE NUBE] Recuperar estado guardado
local cloudData = getConfigFunc:InvokeServer() or {}

local savedX = cloudData[ATTR_POS_X]
local savedY = cloudData[ATTR_POS_Y]
local minimized = cloudData[ATTR_MINIMIZED] or false

local startPosition = UDim2.new(0.02, 0, 0.4, 0) -- Default
if savedX and savedY then
	local xOff = cloudData[ATTR_POS_X .. "_Off"] or 0
	local yOff = cloudData[ATTR_POS_Y .. "_Off"] or 0
	startPosition = UDim2.new(savedX, xOff, savedY, yOff)
end

-- [GUI] Setup
local playerGui = player:WaitForChild("PlayerGui")
local existingGui = playerGui:FindFirstChild("AmyExpressionsSelector")
if existingGui then existingGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AmyExpressionsSelector"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Frame Principal
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = minimized and UDim2.new(0, 300, 0, 35) or UDim2.new(0, 300, 0, 400)
mainFrame.Position = startPosition
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)

-- Barra de Título
local titleBar = Instance.new("TextLabel")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
titleBar.Text = "  CONTROL DE CARA (PRIME)"
titleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
titleBar.Font = Enum.Font.FredokaOne
titleBar.TextSize = 18
titleBar.TextXAlignment = Enum.TextXAlignment.Left
titleBar.Active = true
titleBar.Parent = mainFrame
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 8)

-- Botón Minimizar
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 35, 0, 35)
toggleBtn.Position = UDim2.new(1, -35, 0, 0)
toggleBtn.BackgroundTransparency = 1
toggleBtn.Text = minimized and "+" or "-"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.FredokaOne
toggleBtn.TextSize = 22
toggleBtn.Parent = titleBar

-- Scrolling Frame
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -10, 1, -45)
scrollFrame.Position = UDim2.new(0, 5, 0, 40)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 4
scrollFrame.Visible = not minimized
scrollFrame.Parent = mainFrame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scrollFrame

-- GENERACIÓN DE UI
local function createHeader(text)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 25)
	label.BackgroundTransparency = 1
	label.Text = "--- " .. text .. " ---"
	label.TextColor3 = Color3.fromRGB(150, 150, 150)
	label.Font = Enum.Font.Code
	label.TextSize = 14
	label.Parent = scrollFrame
	return label
end

local function createButton(text, arg, color, parent)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.48, 0, 0, 30)
	btn.BackgroundColor3 = color
	btn.Text = string.upper(text)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.SourceSansBold
	btn.TextSize = 13
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

	btn.MouseButton1Click:Connect(function()
		local originalColor = btn.BackgroundColor3
		btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		btn.TextColor3 = Color3.fromRGB(0, 0, 0)
		TweenService:Create(btn, TweenInfo.new(0.3), {
			BackgroundColor3 = originalColor,
			TextColor3 = Color3.fromRGB(255, 255, 255)
		}):Play()
		expressionRemote:FireServer(arg)
	end)
end

local function createRowContainer()
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(0.95, 0, 0, 30)
	frame.Parent = scrollFrame
	return frame
end

-- SECCIÓN 1: ESTADO OCULAR
createHeader("ESTADO OCULAR")
for _, state in ipairs(EYES_STATES) do
	local container = createRowContainer()
	local btn = createButton(state, state, Color3.fromRGB(80, 50, 50), container)
	container:GetChildren()[1].Size = UDim2.new(1, 0, 1, 0)
end

-- SECCIÓN 2: EXPRESIONES DIVIDIDAS
createHeader("SEPARADO (OJOS | BOCA)")
local colHeader = createRowContainer()
local l1 = Instance.new("TextLabel", colHeader)
l1.Size = UDim2.new(0.48, 0, 1, 0)
l1.BackgroundTransparency = 1
l1.Text = "OJOS"
l1.TextColor3 = Color3.fromRGB(100, 200, 255)
l1.Font = Enum.Font.SourceSansBold

local l2 = l1:Clone()
l2.Parent = colHeader
l2.Position = UDim2.new(0.52, 0, 0, 0)
l2.Text = "BOCA"
l2.TextColor3 = Color3.fromRGB(255, 100, 100)

for _, expr in ipairs(EMOTIONS) do
	local row = createRowContainer()

	-- Ojos
	local btnEyes = Instance.new("TextButton")
	btnEyes.Size = UDim2.new(0.48, 0, 1, 0)
	btnEyes.BackgroundColor3 = Color3.fromRGB(40, 60, 80)
	btnEyes.Text = expr
	btnEyes.TextColor3 = Color3.new(1,1,1)
	btnEyes.Font = Enum.Font.SourceSans
	btnEyes.Parent = row
	Instance.new("UICorner", btnEyes).CornerRadius = UDim.new(0,4)
	btnEyes.MouseButton1Click:Connect(function()
		local arg = expr .. "_EYES"
		if string.find(arg, "surprised") then arg = string.gsub(arg, "surprised", "suprised") end
		expressionRemote:FireServer(arg)
		btnEyes.BackgroundColor3 = Color3.fromRGB(0, 255, 255)
		TweenService:Create(btnEyes, TweenInfo.new(0.5), {BackgroundColor3 = Color3.fromRGB(40, 60, 80)}):Play()
	end)

	-- Boca
	local btnMouth = Instance.new("TextButton")
	btnMouth.Size = UDim2.new(0.48, 0, 1, 0)
	btnMouth.Position = UDim2.new(0.52, 0, 0, 0)
	btnMouth.BackgroundColor3 = Color3.fromRGB(80, 40, 40)
	btnMouth.Text = expr
	btnMouth.TextColor3 = Color3.new(1,1,1)
	btnMouth.Font = Enum.Font.SourceSans
	btnMouth.Parent = row
	Instance.new("UICorner", btnMouth).CornerRadius = UDim.new(0,4)
	btnMouth.MouseButton1Click:Connect(function()
		local arg = expr .. "_MOUTH"
		if string.find(arg, "surprised") then arg = string.gsub(arg, "surprised", "suprised") end
		expressionRemote:FireServer(arg)
		btnMouth.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
		TweenService:Create(btnMouth, TweenInfo.new(0.5), {BackgroundColor3 = Color3.fromRGB(80, 40, 40)}):Play()
	end)
end

-- SECCIÓN 3: SINCRONIZADO
createHeader("SINCRONIZADO (AMBOS)")
for _, expr in ipairs(EMOTIONS) do
	local container = createRowContainer()
	createButton(expr, expr, Color3.fromRGB(60, 60, 60), container)
	container:GetChildren()[1].Size = UDim2.new(1, 0, 1, 0)
end

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20)
end)

-- Lógica Draggable con guardado en Nube
local dragging, dragInput, dragStart, startPos

titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				-- [GUARDAR EN LA NUBE]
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
		mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- Minimizar con guardado en Nube
toggleBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	saveConfigEvent:FireServer(ATTR_MINIMIZED, minimized) -- [GUARDAR ESTADO]

	if minimized then
		scrollFrame.Visible = false
		mainFrame:TweenSize(UDim2.new(0, 300, 0, 35), "Out", "Quad", 0.3, true)
		toggleBtn.Text = "+"
	else
		mainFrame:TweenSize(UDim2.new(0, 300, 0, 400), "Out", "Quad", 0.3, true)
		task.delay(0.3, function() scrollFrame.Visible = true end)
		toggleBtn.Text = "-"
	end
end)