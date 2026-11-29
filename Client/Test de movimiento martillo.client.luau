-- ============================================================
-- ZettBOT 2.1 - Amy Hammer C0 Real-Time Debugger (Client)
-- Ubicación sugerida: StarterPlayerScripts o StarterGui
-- ============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- Seguridad: Solo tú o en modo Studio verán esta pantalla de depuración
local AUTHORIZED_USER = "AmyRose_Dm0"
if player.Name ~= AUTHORIZED_USER and not RunService:IsStudio() then
	script:Destroy()
	return
end

-- Variables de Estado del Offset (Inicializado con los valores por defecto de Amy)
local posX, posY, posZ = -0.451, 0.014, -0.013
local rotX, rotY, rotZ = 0, 0, -90

-- Crear interfaz de usuario
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AmyHammerDebuggerGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 310, 0, 380)
mainFrame.Position = UDim2.new(0.05, 0, 0.2, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 20, 35)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner", mainFrame)
uiCorner.CornerRadius = UDim.new(0, 8)

local uiStroke = Instance.new("UIStroke", mainFrame)
uiStroke.Color = Color3.fromRGB(255, 105, 180)
uiStroke.Thickness = 2

-- Título arrastrable
local titleBar = Instance.new("TextLabel")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(255, 20, 147)
titleBar.Text = "  🔨 MARTILLO C0 DEBUGGER"
titleBar.TextColor3 = Color3.new(1, 1, 1)
titleBar.Font = Enum.Font.FredokaOne
titleBar.TextSize = 14
titleBar.TextXAlignment = Enum.TextXAlignment.Left
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner", titleBar)
titleCorner.CornerRadius = UDim.new(0, 8)

-- Hacer la ventana arrastrable
local dragging, dragInput, dragStart, lastPos
titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		lastPos = mainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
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

-- Contenedor de controles
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -10, 1, -45)
content.Position = UDim2.new(0, 5, 0, 40)
content.BackgroundTransparency = 1
content.Parent = mainFrame

local layout = Instance.new("UIListLayout", content)
layout.Padding = UDim.new(0, 6)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- Cuadro de código para copiar los resultados
local codeBox = Instance.new("TextBox")
codeBox.Size = UDim2.new(0.95, 0, 0, 60)
codeBox.BackgroundColor3 = Color3.fromRGB(15, 10, 20)
codeBox.TextColor3 = Color3.fromRGB(0, 255, 200)
codeBox.Font = Enum.Font.Code
codeBox.TextSize = 10
codeBox.ClearTextOnFocus = false
codeBox.TextWrapped = true
codeBox.TextEditable = true
codeBox.Parent = content

local codeCorner = Instance.new("UICorner", codeBox)
codeCorner.CornerRadius = UDim.new(0, 6)

-- Buscar el motor de soldadura del martillo de manera segura
local function getHammerWeld()
	local char = player.Character
	if not char then return nil end

	local arm1 = char:FindFirstChild("arm1")
	if not arm1 then return nil end

	local handFolder = arm1:FindFirstChild("hand")
	local handMesh = handFolder and handFolder:FindFirstChild("hand")
	if not handMesh then return nil end

	-- Busca cualquier Motor6D activo que esté sujetando el martillo
	for _, child in ipairs(handMesh:GetChildren()) do
		if child:IsA("Motor6D") and child.Part1 and child.Part1:IsDescendantOf(arm1) then
			return child
		end
	end
	return nil
end

-- Actualizar coordenadas y refrescar el C0 en vivo
local function updateWeld()
	local weld = getHammerWeld()
	if weld then
		local newC0 = CFrame.new(posX, posY, posZ) * CFrame.Angles(math.rad(xRot or 0), math.rad(yRot or 0), math.rad(zRot or -90))
		weld.C0 = newC0

		-- Formatear salida de texto
		codeBoxText = "CFrame.new("..string.format("%.3f, %.3f, %.3f", posX, posY, posZ)..") * CFrame.Angles("..tostring(xRot)..", "..tostring(yRot)..", math.rad("..tostring(zRot).."))"
		codeBoxText = string.gsub(codeBoxText, "Angles%(0, 0,", "Angles(0, 0, math.rad(" .. tostring(zRot) .. ")")
		codeBoxText = string.gsub(codeBoxMax, "Angles%(0, 0,", "Angles(0, 0, math.rad(" .. tostring(zRot) .. ")")

		codeBoxText = string.format("CFrame.new(%.3f, %.3f, %.3f) * CFrame.Angles(math.rad(%.1f), math.rad(%.1f), math.rad(%.1f))", posX, posY, posZ, xRot, yRot, zRot)
		codeBox.Text = codeBoxText
	else
		codeBox.Text = "-- Equípate el Martillo para empezar el Debug --"
	end
end

-- Creador de filas de control (+ / -)
local function createControlRow(labelName, valueRef, step, isRotation)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(0.95, 0, 0, 35)
	row.BackgroundTransparency = 1
	row.Parent = content

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.3, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelName
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.Font = Enum.Font.SourceSansBold
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local valDisplay = Instance.new("TextLabel")
	valDisplay.Size = UDim2.new(0.3, 0, 1, 0)
	valDisplay.Position = UDim2.new(0.3, 0, 0, 0)
	valDisplay.BackgroundTransparency = 1
	valDisplay.Text = tostring(valueRef) .. (isRotation and "°" or "")
	valDisplay.TextColor3 = Color3.fromRGB(255, 105, 180)
	valDisplay.Font = Enum.Font.FredokaOne
	valDisplay.TextSize = 14
	valDisplay.Parent = row

	local btnMinus = Instance.new("TextButton")
	btnMinus.Size = UDim2.new(0.18, 0, 0.8, 0)
	btnMinus.Position = UDim2.new(0.62, 0, 0.1, 0)
	btnMinus.BackgroundColor3 = Color3.fromRGB(80, 20, 40)
	btnMinus.Text = "-"
	btnMinus.TextColor3 = Color3.new(1,1,1)
	btnMinus.Font = Enum.Font.FredokaOne
	btnMinus.TextSize = 16
	btnMinus.Parent = row
	Instance.new("UICorner", btnMinus).CornerRadius = UDim.new(0, 4)

	local btnPlus = Instance.new("TextButton")
	btnPlus.Size = UDim2.new(0.18, 0, 0.8, 0)
	btnPlus.Position = UDim2.new(0.82, 0, 0.1, 0)
	btnPlus.BackgroundColor3 = Color3.fromRGB(20, 80, 40)
	btnPlus.Text = "+"
	btnPlus.TextColor3 = Color3.new(1,1,1)
	btnPlus.Font = Enum.Font.FredokaOne
	btnPlus.TextSize = 16
	btnPlus.Parent = row
	Instance.new("UICorner", btnPlus).CornerRadius = UDim.new(0, 4)

	local function updateValue(mod)
		if labelName == "Posición X" then posX = posX + (step * mod) valDisplay.Text = string.format("%.3f", posX)
		elseif labelName == "Posición Y" then posY = posY + (step * mod) valDisplay.Text = string.format("%.3f", posY)
		elseif labelName == "Posición Z" then posZ = posZ + (step * mod) valDisplay.Text = string.format("%.3f", posZ)
		elseif labelName == "Rotación X" then xRot = (xRot or 0) + (step * mod) valDisplay.Text = tostring(xRot).."°"
		elseif labelName == "Rotación Y" then yRot = (yRot or 0) + (step * mod) valDisplay.Text = tostring(yRot).."°"
		elseif labelName == "Rotación Z" then zRot = (zRot or 0) + (step * mod) valDisplay.Text = tostring(zRot).."°"
		end
		updateWeld()
	end

	btnMinus.MouseButton1Click:Connect(function() updateValue(-1) end)
	btnPlus.MouseButton1Click:Connect(function() updateValue(1) end)
end

-- Inicializadores de Variables globales internas
posX, posY, posZ = -0.451, 0.014, -0.013
xRot, yRot, zRot = 0, 0, -90

-- Crear controles en la interfaz
createControlRow("Posición X", posX, 0.02, false)
createControlRow("Posición Y", posY, 0.02, false)
createControlRow("Posición Z", posZ, 0.02, false)
createControlRow("Rotación X", xRot, 5, true)
createControlRow("Rotación Y", yRot, 5, true)
createControlRow("Rotación Z", zRot, 5, true)

-- Loop de escaneo continuo para engancharse al martillo cuando aparezca
RunService.RenderStepped:Connect(function()
	local weld = getHammerWeld()
	if weld then
		if not activeWeldConnected then
			activeWeldConnected = true
			updateWeld()
		end
	else
		activeWeldConnected = false
		codeBox.Text = "-- Equípate el Martillo para empezar el Debug --"
	end
end)