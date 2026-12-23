local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local AUTHORIZED_USER = "SophiaTH_Dm0"

if player.Name ~= AUTHORIZED_USER then
	script:Destroy()
	return
end

local remotes = ReplicatedStorage:WaitForChild("remotes", 30)
local variantRemote = remotes:WaitForChild("ShadyVariantChange")
local getVariantsFunc = remotes:WaitForChild("GetShadyVariants")
local morphsRemote = remotes:WaitForChild("morphs") -- [FIX] Agregado para el Morph

local playerGui = player:WaitForChild("PlayerGui")
local existingGui = playerGui:FindFirstChild("ShadyVariantSelector")
local startPosition = UDim2.new(0.02, 0, 0.2, 0)

if existingGui then
	local oldFrame = existingGui:FindFirstChild("MainFrame")
	if oldFrame then startPosition = oldFrame.Position end
	existingGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ShadyVariantSelector"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 200, 0, 300)
mainFrame.Position = startPosition
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20) 
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)

local titleBar = Instance.new("TextLabel")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
titleBar.Text = "SHADY SKINS"
titleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
titleBar.Font = Enum.Font.FredokaOne
titleBar.TextSize = 18
titleBar.Parent = mainFrame
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 8)

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 30, 0, 30)
toggleBtn.Position = UDim2.new(1, -30, 0, 0)
toggleBtn.BackgroundTransparency = 1
toggleBtn.Text = "-"
toggleBtn.TextColor3 = Color3.new(1,1,1)
toggleBtn.Font = Enum.Font.FredokaOne
toggleBtn.TextSize = 20
toggleBtn.Parent = titleBar

local contentFrame = Instance.new("ScrollingFrame")
contentFrame.Size = UDim2.new(1, -10, 1, -40)
contentFrame.Position = UDim2.new(0, 5, 0, 35)
contentFrame.BackgroundTransparency = 1
contentFrame.BorderSizePixel = 0
contentFrame.ScrollBarThickness = 4
contentFrame.Parent = mainFrame

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Padding = UDim.new(0, 5)
uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Parent = contentFrame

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

local minimized = false

toggleBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	contentFrame.Visible = not minimized
	toggleBtn.Text = minimized and "+" or "-"
	local targetSize = minimized and UDim2.new(0, 200, 0, 30) or UDim2.new(0, 200, 0, 300)
	mainFrame:TweenSize(targetSize, "Out", "Quad", 0.3, true)
end)

local function createButton(name: string, isDefault: boolean)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(0.9, 0, 0, 35)
	btn.BackgroundColor3 = isDefault and Color3.fromRGB(80, 80, 80) or Color3.fromRGB(40, 40, 40)
	btn.LayoutOrder = isDefault and 0 or 1
	btn.Text = name
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.SourceSansBold
	btn.TextSize = 16
	btn.Parent = contentFrame
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	btn.MouseButton1Click:Connect(function()
		local clickColor = isDefault and Color3.fromRGB(150, 150, 150) or Color3.fromRGB(180, 0, 0)
		local resetColor = btn.BackgroundColor3
		btn.BackgroundColor3 = clickColor
		TweenService:Create(btn, TweenInfo.new(0.3), {BackgroundColor3 = resetColor}):Play()
		variantRemote:FireServer(name)
		
		-- [FIX] Asegurar que el Morph se dispare al igual que Sonic/Amy
		print("[Shady GUI] Skin seleccionada: " .. name)
		morphsRemote:FireServer("shadow")
	end)
end

local function loadVariants()
	for _, child in ipairs(contentFrame:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	createButton("Default", true) 
	
	local variants = getVariantsFunc:InvokeServer()
	if variants then
		for _, variantName in ipairs(variants) do
			createButton(variantName, false)
		end
	end
end

loadVariants()
player.CharacterAdded:Connect(function() task.wait(1) loadVariants() end)