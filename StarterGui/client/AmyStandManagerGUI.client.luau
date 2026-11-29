local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("remotes", math.huge)
local standRemote = remotes:WaitForChild("StandShareRemote", math.huge)
local getPlayersFunc = remotes:WaitForChild("GetStandPlayersList", math.huge)

local KEY_MENU = Enum.KeyCode.K
local isDebugMode = false
local selectedPlayer = nil

local STAND_COLORS = {
	["TheWorld"] = Color3.fromRGB(100, 200, 255),
	["KingCrimson"] = Color3.fromRGB(255, 50, 50),
	["GER"] = Color3.fromRGB(255, 215, 0),
	["StickyChaos"] = Color3.fromRGB(180, 50, 255) -- < AÑADIDO
}

local gui = Instance.new("ScreenGui")
gui.Name = "StandManagerGUI"
gui.ResetOnSpawn = false
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 450, 0, 380)
mainFrame.Position = UDim2.new(0.5, -225, 0.5, -190)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
mainFrame.Visible = false
mainFrame.Parent = gui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", mainFrame).Color = Color3.fromRGB(255, 215, 0)

local titleBar = Instance.new("TextLabel")
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
titleBar.Text = "  DISC MANAGER (STAND SHARE)"
titleBar.TextColor3 = Color3.fromRGB(255, 215, 0)
titleBar.Font = Enum.Font.FredokaOne
titleBar.TextSize = 16
titleBar.TextXAlignment = Enum.TextXAlignment.Left
titleBar.Active = true
titleBar.Parent = mainFrame
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 10)

local debugBtn = Instance.new("TextButton")
debugBtn.Size = UDim2.new(0, 140, 0, 25)
debugBtn.Position = UDim2.new(1, -145, 0, 5)
debugBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
debugBtn.Text = "DEBUG EXE: OFF"
debugBtn.TextColor3 = Color3.new(1, 1, 1)
debugBtn.Font = Enum.Font.SourceSansBold
debugBtn.TextSize = 14
debugBtn.Parent = titleBar
Instance.new("UICorner", debugBtn).CornerRadius = UDim.new(0, 6)

local playerList = Instance.new("ScrollingFrame")
playerList.Size = UDim2.new(0.45, 0, 1, -100)
playerList.Position = UDim2.new(0.02, 0, 0, 45)
playerList.BackgroundTransparency = 1
playerList.ScrollBarThickness = 4
playerList.Parent = mainFrame

local pLayout = Instance.new("UIListLayout")
pLayout.Padding = UDim.new(0, 5)
pLayout.Parent = playerList

local standPanel = Instance.new("Frame")
standPanel.Size = UDim2.new(0.48, 0, 1, -100)
standPanel.Position = UDim2.new(0.5, 0, 0, 45)
standPanel.BackgroundTransparency = 1
standPanel.Parent = mainFrame

local sLayout = Instance.new("UIListLayout")
sLayout.Padding = UDim.new(0, 10)
sLayout.Parent = standPanel

local standUIs = {}

local function createStandButton(id: string, name: string, desc: string, color: Color3)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 85)
	btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	btn.Text = ""
	btn.Parent = standPanel
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	local uiStroke = Instance.new("UIStroke", btn)
	uiStroke.Color = color

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -10, 0, 20)
	title.Position = UDim2.new(0, 5, 0, 5)
	title.BackgroundTransparency = 1
	title.Text = name
	title.TextColor3 = color
	title.Font = Enum.Font.FredokaOne
	title.TextSize = 16
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = btn

	local info = Instance.new("TextLabel")
	info.Size = UDim2.new(1, -10, 0, 35)
	info.Position = UDim2.new(0, 5, 0, 25)
	info.BackgroundTransparency = 1
	info.Text = desc
	info.TextColor3 = Color3.new(0.8, 0.8, 0.8)
	info.Font = Enum.Font.SourceSans
	info.TextSize = 13
	info.TextWrapped = true
	info.TextXAlignment = Enum.TextXAlignment.Left
	info.TextYAlignment = Enum.TextYAlignment.Top
	info.Parent = btn

	local ownerLabel = Instance.new("TextLabel")
	ownerLabel.Size = UDim2.new(1, -10, 0, 20)
	ownerLabel.Position = UDim2.new(0, 5, 0, 65)
	ownerLabel.BackgroundTransparency = 1
	ownerLabel.Text = "DISPONIBLE"
	ownerLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
	ownerLabel.Font = Enum.Font.FredokaOne
	ownerLabel.TextSize = 13
	ownerLabel.TextXAlignment = Enum.TextXAlignment.Left
	ownerLabel.Parent = btn

	local revokeMini = Instance.new("TextButton")
	revokeMini.Size = UDim2.new(0, 22, 0, 22)
	revokeMini.Position = UDim2.new(1, -50, 0, 5)
	revokeMini.BackgroundColor3 = Color3.fromRGB(80, 20, 20)
	revokeMini.Text = "❌"
	revokeMini.TextColor3 = Color3.new(1, 1, 1)
	revokeMini.Font = Enum.Font.FredokaOne
	revokeMini.TextSize = 11
	revokeMini.Visible = false
	revokeMini.ZIndex = 15
	revokeMini.Parent = btn
	Instance.new("UICorner", revokeMini).CornerRadius = UDim.new(0, 4)

	local resetMini = Instance.new("TextButton")
	resetMini.Size = UDim2.new(0, 22, 0, 22)
	resetMini.Position = UDim2.new(1, -25, 0, 5)
	resetMini.BackgroundColor3 = Color3.fromRGB(80, 80, 20)
	resetMini.Text = "⚡"
	resetMini.TextColor3 = Color3.new(1, 1, 1)
	resetMini.Font = Enum.Font.FredokaOne
	resetMini.TextSize = 11
	resetMini.Visible = false
	resetMini.ZIndex = 15
	resetMini.Parent = btn
	Instance.new("UICorner", resetMini).CornerRadius = UDim.new(0, 4)

	standUIs[id] = {btn = btn, ownerLabel = ownerLabel, stroke = uiStroke, revokeMini = revokeMini, resetMini = resetMini}

	revokeMini.MouseButton1Click:Connect(function()
		standRemote:FireServer("RevokeStand", id)
	end)

	resetMini.MouseButton1Click:Connect(function()
		standRemote:FireServer("ResetCooldown", id)
	end)

	btn.MouseButton1Click:Connect(function()
		if not selectedPlayer then return end
		if ReplicatedStorage:GetAttribute("StandOwner_" .. id) then
			TweenService:Create(uiStroke, TweenInfo.new(0.1), {Color = Color3.fromRGB(255, 0, 0)}):Play()
			task.wait(0.1)
			TweenService:Create(uiStroke, TweenInfo.new(0.3), {Color = color}):Play()
			return
		end

		TweenService:Create(btn, TweenInfo.new(0.1, Enum.EasingStyle.Bounce), {BackgroundColor3 = color}):Play()
		task.wait(0.1)
		TweenService:Create(btn, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(30, 30, 40)}):Play()

		standRemote:FireServer("LendStand", id, selectedPlayer)
		selectedPlayer = nil
		mainFrame.Visible = false
	end)
end

createStandButton("TheWorld", "THE WORLD", "Detiene el tiempo por 8s.\nCD: 75s", STAND_COLORS["TheWorld"])
createStandButton("KingCrimson", "KING CRIMSON", "Epitaph e Invencibilidad por 8s.\nCD: 60s", STAND_COLORS["KingCrimson"])
createStandButton("GER", "G.E.R (AUTO-PARRY)", "15s de ventana protectora. Anula ataques.\nCD: 50s", STAND_COLORS["GER"])
createStandButton("StickyChaos", "STICKY CHAOS", "Portales contextuales (Teletransporte, A-B, Pared, Aliado). El EXE se aturde al cruzarlos.\nCD: 45s", STAND_COLORS["StickyChaos"]) -- < AÑADIDO


local recallBtn = Instance.new("TextButton")
recallBtn.Size = UDim2.new(0.96, 0, 0, 40)
recallBtn.Position = UDim2.new(0.02, 0, 1, -45)
recallBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
recallBtn.Text = "RECLAMAR TODOS LOS STANDS"
recallBtn.TextColor3 = Color3.new(1, 1, 1)
recallBtn.Font = Enum.Font.FredokaOne
recallBtn.TextSize = 18
recallBtn.Parent = mainFrame
Instance.new("UICorner", recallBtn).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", recallBtn).Color = Color3.fromRGB(255, 50, 50)

recallBtn.MouseButton1Click:Connect(function()
	standRemote:FireServer("RecallAll")
	mainFrame.Visible = false
end)

local dataModuleScript = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("client"):WaitForChild("dataStorage")
local dataStorage = require(dataModuleScript)

local function RefreshPlayerList()
	for _, child in ipairs(playerList:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end

	local players = getPlayersFunc:InvokeServer(isDebugMode)
	for _, pData in ipairs(players) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 35)
		btn.BackgroundColor3 = pData.IsExe and Color3.fromRGB(60, 20, 20) or Color3.fromRGB(40, 40, 50)
		btn.Text = "      " .. pData.Name
		btn.TextColor3 = Color3.new(1, 1, 1)
		btn.Font = Enum.Font.SourceSansBold
		btn.TextSize = 15
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.Parent = playerList
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

		local charDisplay = ReplicatedStorage:WaitForChild("displayPlayers"):FindFirstChild(pData.Name)
		local charName = "sonic"
		if charDisplay and charDisplay:FindFirstChild("stats") and charDisplay.stats:FindFirstChild("character") then
			charName = charDisplay.stats.character.Value
		end

		local icon = Instance.new("ImageLabel")
		icon.Size = UDim2.new(0, 25, 0, 25)
		icon.Position = UDim2.new(0, 5, 0.5, -12.5)
		icon.BackgroundTransparency = 1
		icon.Image = "rbxassetid://" .. tostring(dataStorage.requestAsset("characterIcons", charName, 1) or "0")
		icon.Parent = btn

		btn.MouseButton1Click:Connect(function()
			selectedPlayer = Players:GetPlayerByUserId(pData.UserId)
			for _, b in ipairs(playerList:GetChildren()) do
				if b:IsA("TextButton") then
					local existingStroke = b:FindFirstChildOfClass("UIStroke")
					if existingStroke then existingStroke.Transparency = 1 end
				end
			end
			local strk = btn:FindFirstChildOfClass("UIStroke")
			if not strk then strk = Instance.new("UIStroke"); strk.Parent = btn end
			strk.Color = Color3.fromRGB(0, 255, 255)
			strk.Transparency = 0
			strk.Thickness = 2
		end)
	end
	playerList.CanvasSize = UDim2.new(0, 0, 0, pLayout.AbsoluteContentSize.Y)
end

debugBtn.MouseButton1Click:Connect(function()
	isDebugMode = not isDebugMode
	if isDebugMode then
		debugBtn.Text = "DEBUG EXE: ON"
		debugBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
	else
		debugBtn.Text = "DEBUG EXE: OFF"
		debugBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	end
	pcall(function() RefreshPlayerList() end)
end)

local dragging, dragInput, dragStart, startPos
titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)

titleBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

RunService.RenderStepped:Connect(function()
	if not mainFrame.Visible then return end
	for id, ui in pairs(standUIs) do
		local globalOwner = ReplicatedStorage:GetAttribute("StandOwner_" .. id)
		if globalOwner then
			local cd = ReplicatedStorage:GetAttribute("StandCD_" .. id) or 0
			local cdText = ""
			if cd > 0 then
				cdText = " | CD: " .. tostring(math.ceil(cd)) .. "s"
				ui.resetMini.Visible = true
			else
				ui.resetMini.Visible = false
			end
			ui.ownerLabel.Text = "EN USO: " .. globalOwner .. cdText
			ui.ownerLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
			ui.btn.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
			ui.revokeMini.Visible = true
		else
			ui.ownerLabel.Text = "DISPONIBLE"
			ui.ownerLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
			ui.btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
			ui.revokeMini.Visible = false
			ui.resetMini.Visible = false
		end
	end
end)

-- [MODIFICADO]: Ya no importa qué personaje eres, importa que tu User sea AmyRose_Dm0
UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end

	local isAmyUser = LocalPlayer.Name == "AmyRose_Dm0"
	local isStudio = RunService:IsStudio()

	if not isAmyUser and not isStudio then return end

	if input.KeyCode == KEY_MENU then
		mainFrame.Visible = not mainFrame.Visible
		if mainFrame.Visible then
			selectedPlayer = nil
			pcall(function() RefreshPlayerList() end)
		end
	end
end)

-- [NUEVO]: Cierra el menú automáticamente cuando reapareces/termina la ronda
LocalPlayer.CharacterAdded:Connect(function()
	mainFrame.Visible = false
	selectedPlayer = nil
end)

standRemote.OnClientEvent:Connect(function(action)
	if action == "PlayRecallSound" then
		local sfx = Instance.new("Sound", workspace)
		sfx.SoundId = "rbxassetid://4612375233"
		sfx.Volume = 2
		local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
		if sfxGroup then sfx.SoundGroup = sfxGroup end
		sfx:Play()
		game.Debris:AddItem(sfx, 2)
	end
end)