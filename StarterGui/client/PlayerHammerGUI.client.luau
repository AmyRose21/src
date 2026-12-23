--!strict
--==============================================================================
-- PlayerHammerGUI v2 — Rediseño visual (QoL Senior pass)
-- Ubicación en el Explorer: StarterGui/client/PlayerHammerGUI (LocalScript)
-- (En el repo Rojo: StarterGui/client/PlayerHammerGUI.client.luau)
--
-- GUI "ARSENAL" de la Amy. CONTRATOS 100% preservados respecto a la v1
-- (que a su vez preservaba el original): mismos remotes, mismas claves de
-- nube (HammerGui_*), mismo gate de visibilidad, misma semántica de tabs.
--
-- Rediseño visual v2 (lo que pidió el usuario: "debe verse más bonita"):
--   - Tema Rosa Amy oscuro consistente con la identidad del juego (la misma
--     paleta que ya usan el C0 Debugger y los paneles de moderación):
--     ciruela profundo + rosa #FF69B4 + FredokaOne.
--   - Header con gradiente rosa, panel con esquinas 14px y stroke rosa.
--   - Tabs en píldora con transiciones de color tweenadas.
--   - Buscador con stroke que se enciende al enfocar.
--   - Filas tipo tarjeta con hover, esquinas 10px y avatares REALES de
--     jugador (GetUserThumbnailAsync con fallback a inicial).
--   - AJUSTES con controles segmentados (píldoras) en vez de botón de texto,
--     leyendas explicativas y nota de cuándo se aplican los cambios.
--   - Botón RESTAURAR con estilo peligro + hover.
--   - Toasts de notificación con slide + fade.
--   - Estados vacíos ("no hay jugadores") en lugar de lista en blanco.
--
-- Fixes lógicos heredados de la v1 (ver LEEME_HAMMER_QOL.txt): gate por
-- attr del Character, notificaciones sin Message deprecado, render
-- diferencial por firma, drag de conexión única, pcall en invokes,
-- cámara restaurada al respawn propio, guard anti doble loop spectate.
--==============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer

local AMY_OWNER_USERNAME = "AmyRose_Dm0"

--------------------------------------------------------------------------------
-- Tema
--------------------------------------------------------------------------------
local THEME = {
	Bg = Color3.fromRGB(28, 16, 34),          -- ciruela profundo
	BgSoft = Color3.fromRGB(18, 10, 24),      -- paneles internos
	Card = Color3.fromRGB(44, 24, 52),        -- tarjetas
	CardHover = Color3.fromRGB(66, 36, 76),   -- hover de tarjetas
	Pink = Color3.fromRGB(255, 105, 180),     -- rosa Amy #FF69B4
	PinkHot = Color3.fromRGB(255, 60, 120),
	PinkDeep = Color3.fromRGB(214, 37, 110),
	PinkText = Color3.fromRGB(255, 170, 205),
	Text = Color3.fromRGB(255, 255, 255),
	SubText = Color3.fromRGB(202, 162, 214),
	Success = Color3.fromRGB(60, 205, 120),
	Danger = Color3.fromRGB(170, 32, 54),
	DangerHover = Color3.fromRGB(204, 44, 72),
}

--------------------------------------------------------------------------------
-- Remotes (contratos idénticos a v1/original)
--------------------------------------------------------------------------------
local remotes = ReplicatedStorage:WaitForChild("remotes") :: Folder
local hammerRemote = remotes:WaitForChild("PlayerHammerRemote") :: RemoteEvent
local getCustomHammersFunc = remotes:WaitForChild("GetCustomHammers", 5) :: RemoteFunction?
local saveConfigEvent = remotes:WaitForChild("SaveGUIConfig", 5) :: RemoteEvent?
local getConfigFunc = remotes:WaitForChild("GetGUIConfigs", 5) :: RemoteFunction?

--------------------------------------------------------------------------------
-- Notificaciones (toast con slide + fade)
--------------------------------------------------------------------------------
local notifyGui = Instance.new("ScreenGui")
notifyGui.Name = "HammerNotifications"
notifyGui.ResetOnSpawn = false
notifyGui.DisplayOrder = 50
notifyGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local function notify(text: string, duration: number)
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0.5, 0)
	holder.Size = UDim2.new(0.55, 0, 0, 48)
	holder.Position = UDim2.new(0.5, 0, 0.12, -24)
	holder.BackgroundColor3 = THEME.BgSoft
	holder.BackgroundTransparency = 0.08
	holder.Parent = notifyGui
	Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 12)
	local stroke = Instance.new("UIStroke", holder)
	stroke.Color = THEME.Pink
	stroke.Thickness = 1.6
	stroke.Transparency = 0.25

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -16, 1, -10)
	label.Position = UDim2.new(0, 8, 0, 5)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = THEME.Text
	label.Font = Enum.Font.FredokaOne
	label.TextSize = 16
	label.TextWrapped = true
	label.Parent = holder

	label.TextTransparency = 1
	holder.BackgroundTransparency = 1
	stroke.Transparency = 1
	TweenService:Create(holder, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0.12, 0), BackgroundTransparency = 0.08 }):Play()
	TweenService:Create(label, TweenInfo.new(0.25), { TextTransparency = 0 }):Play()
	TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.25 }):Play()
	task.delay(duration, function()
		if holder.Parent then
			TweenService:Create(holder, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(label, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
			TweenService:Create(stroke, TweenInfo.new(0.35), { Transparency = 1 }):Play()
			Debris:AddItem(holder, 0.45)
		end
	end)
end

--------------------------------------------------------------------------------
-- Espectate de la víctima (idéntico a v1)
--------------------------------------------------------------------------------
local spectating = false

local function restoreCamera()
	local cam = workspace.CurrentCamera
	local myChar = LocalPlayer.Character
	if myChar then
		local subject = myChar:FindFirstChildOfClass("Humanoid") or myChar.PrimaryPart
		if subject then
			cam.CameraSubject = subject
		end
	end
end

hammerRemote.OnClientEvent:Connect(function(action: unknown, amyPlayer: unknown)
	if action == "Spectate" and typeof(amyPlayer) == "Instance" and amyPlayer:IsA("Player") then
		notify("🔨 ¡ESTÁS ATRAPADO! ERES EL MARTILLO DE AMY PRIME 🔨\n(No puedes jugar ni quitarte el AFK)", 5)

		if spectating then
			return -- guard anti doble loop
		end
		spectating = true
		task.spawn(function()
			local cam = workspace.CurrentCamera
			while LocalPlayer:GetAttribute("IsAmyHammerTarget") == true do
				local amyChar = amyPlayer.Character
				if amyChar then
					local targetPart = amyChar:FindFirstChildOfClass("Humanoid") or amyChar.PrimaryPart
					if targetPart and cam.CameraSubject ~= targetPart then
						cam.CameraSubject = targetPart
					end
				end
				task.wait(0.5)
			end
			spectating = false
		end)
	elseif action == "StopSpectate" then
		spectating = false
		restoreCamera()
		notify("✨ ¡Amy te ha liberado! Eres libre de nuevo. ✨", 3)
	end
end)

LocalPlayer.CharacterAdded:Connect(function()
	task.defer(function()
		if LocalPlayer:GetAttribute("IsAmyHammerTarget") ~= true then
			spectating = false
			restoreCamera()
		end
	end)
end)

--------------------------------------------------------------------------------
-- Gate de visibilidad (idéntico a v1)
--------------------------------------------------------------------------------
local function isAmyAuthority(): boolean
	if LocalPlayer.Name == AMY_OWNER_USERNAME then
		return true
	end
	local char = LocalPlayer.Character
	return char ~= nil and char:GetAttribute("IsAmyPrime") == true
end

local function isAuthorized(): boolean
	return isAmyAuthority() or RunService:IsStudio()
end

--------------------------------------------------------------------------------
-- Config en la nube (claves idénticas)
--------------------------------------------------------------------------------
local cloudData: { [string]: any } = {}
do
	local ok, result = pcall(function()
		return (if getConfigFunc then getConfigFunc:InvokeServer() else nil)
	end)
	if ok and type(result) == "table" then
		cloudData = result
	end
end

local function saveConfig(key: string, value: any)
	if saveConfigEvent then
		saveConfigEvent:FireServer(key, value)
	end
end

local savedX = cloudData["HammerGui_PosX"]
local savedY = cloudData["HammerGui_PosY"]
local isMinimized: boolean = cloudData["HammerGui_Minimized"] == true

local currentAngle: string = if typeof(cloudData["HammerGui_Orientation"]) == "string" then cloudData["HammerGui_Orientation"] else "Front"
local currentPose: string = if typeof(cloudData["HammerGui_Pose"]) == "string" then cloudData["HammerGui_Pose"] else "TPose"

LocalPlayer:SetAttribute("HammerOrientation", currentAngle)
LocalPlayer:SetAttribute("HammerPose", currentPose)
hammerRemote:FireServer("SetSetting", "HammerOrientation", currentAngle)
hammerRemote:FireServer("SetSetting", "HammerPose", currentPose)

--------------------------------------------------------------------------------
-- Helpers visuales
--------------------------------------------------------------------------------
local function corner(parent: Instance, r: number): UICorner
	local c = Instance.new("UICorner", parent)
	c.CornerRadius = UDim.new(0, r)
	return c
end

local function strokeOf(parent: Instance, color: Color3, thickness: number, transparency: number): UIStroke
	local s = Instance.new("UIStroke", parent)
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency
	return s
end

local function applyHover(btn: TextButton, originalColor: Color3, hoverColor: Color3, btnStroke: UIStroke?)
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.18), { BackgroundColor3 = hoverColor }):Play()
		if btnStroke then
			TweenService:Create(btnStroke, TweenInfo.new(0.18), { Transparency = 0.25 }):Play()
		end
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.22), { BackgroundColor3 = originalColor }):Play()
		if btnStroke then
			TweenService:Create(btnStroke, TweenInfo.new(0.22), { Transparency = 0.55 }):Play()
		end
	end)
end

--------------------------------------------------------------------------------
-- UI: raíz
--------------------------------------------------------------------------------
local startPosition = UDim2.new(0.02, 0, 0.3, 0)
if typeof(savedX) == "number" and typeof(savedY) == "number" then
	startPosition = UDim2.new(savedX, cloudData["HammerGui_PosX_Off"] or 0, savedY, cloudData["HammerGui_PosY_Off"] or 0)
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PlayerHammerGUI"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 10
screenGui.Enabled = false
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = if isMinimized then UDim2.new(0, 270, 0, 42) else UDim2.new(0, 270, 0, 420)
mainFrame.Position = startPosition
mainFrame.BackgroundColor3 = THEME.Bg
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui
corner(mainFrame, 14)
strokeOf(mainFrame, THEME.Pink, 2, 0.15) -- stroke decorativo del panel

-- Header con gradiente
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 42)
titleBar.BackgroundColor3 = THEME.PinkDeep
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame
corner(titleBar, 14)
local headerGrad = Instance.new("UIGradient", titleBar)
headerGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(214, 37, 110)),
})
headerGrad.Rotation = 20

local bottomCover = Instance.new("Frame", titleBar)
bottomCover.Size = UDim2.new(1, 0, 0, 14)
bottomCover.Position = UDim2.new(0, 0, 1, -14)
bottomCover.BackgroundColor3 = THEME.PinkDeep
bottomCover.BorderSizePixel = 0

local titleIcon = Instance.new("TextLabel", titleBar)
titleIcon.Size = UDim2.new(0, 24, 1, 0)
titleIcon.Position = UDim2.new(0, 10, 0, 0)
titleIcon.BackgroundTransparency = 1
titleIcon.Text = "🔨"
titleIcon.TextSize = 17
titleIcon.Font = Enum.Font.SourceSans
titleIcon.TextColor3 = THEME.Text
titleIcon.TextTransparency = 0

local titleLabel = Instance.new("TextLabel", titleBar)
titleLabel.Size = UDim2.new(1, -100, 1, 0)
titleLabel.Position = UDim2.new(0, 36, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "ARSENAL"
titleLabel.TextColor3 = THEME.Text
titleLabel.Font = Enum.Font.FredokaOne
titleLabel.TextSize = 17
titleLabel.TextXAlignment = Enum.TextXAlignment.Left

local versionChip = Instance.new("TextLabel", titleBar)
versionChip.Size = UDim2.new(0, 34, 0, 20)
versionChip.Position = UDim2.new(1, -76, 0.5, -10)
versionChip.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
versionChip.BackgroundTransparency = 0.45
versionChip.Text = "v2"
versionChip.TextColor3 = THEME.PinkText
versionChip.Font = Enum.Font.FredokaOne
versionChip.TextSize = 11
corner(versionChip, 8)

local toggleBtn = Instance.new("TextButton", titleBar)
toggleBtn.Size = UDim2.new(0, 28, 0, 28)
toggleBtn.Position = UDim2.new(1, -38, 0.5, -14)
toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
toggleBtn.BackgroundTransparency = 0.4
toggleBtn.Text = if isMinimized then "+" else "—"
toggleBtn.TextColor3 = THEME.Text
toggleBtn.Font = Enum.Font.FredokaOne
toggleBtn.TextSize = 16
corner(toggleBtn, 10)
applyHover(toggleBtn, Color3.fromRGB(0, 0, 0), THEME.PinkDeep, nil)

--------------------------------------------------------------------------------
-- Tabs (píldoras con transición)
--------------------------------------------------------------------------------
local tabsFrame = Instance.new("Frame", mainFrame)
tabsFrame.Size = UDim2.new(1, -12, 0, 28)
tabsFrame.Position = UDim2.new(0, 6, 0, 46)
tabsFrame.BackgroundTransparency = 1

local tabLayout = Instance.new("UIListLayout", tabsFrame)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder

local btnTabPlayers = Instance.new("TextButton", tabsFrame)
btnTabPlayers.Size = UDim2.new(0.333, -4, 1, 0)
btnTabPlayers.LayoutOrder = 1
btnTabPlayers.BackgroundColor3 = THEME.Pink
btnTabPlayers.Text = "USERS"
btnTabPlayers.TextColor3 = THEME.Text
btnTabPlayers.Font = Enum.Font.FredokaOne
btnTabPlayers.TextSize = 11
corner(btnTabPlayers, 999)

local btnTabCollection = Instance.new("TextButton", tabsFrame)
btnTabCollection.Size = UDim2.new(0.333, -4, 1, 0)
btnTabCollection.LayoutOrder = 2
btnTabCollection.BackgroundColor3 = THEME.BgSoft
btnTabCollection.Text = "PROPS"
btnTabCollection.TextColor3 = THEME.PinkText
btnTabCollection.Font = Enum.Font.FredokaOne
btnTabCollection.TextSize = 11
corner(btnTabCollection, 999)

local btnTabSettings = Instance.new("TextButton", tabsFrame)
btnTabSettings.Size = UDim2.new(0.334, -4, 1, 0)
btnTabSettings.LayoutOrder = 3
btnTabSettings.BackgroundColor3 = THEME.BgSoft
btnTabSettings.Text = "AJUSTES"
btnTabSettings.TextColor3 = THEME.PinkText
btnTabSettings.Font = Enum.Font.FredokaOne
btnTabSettings.TextSize = 11
corner(btnTabSettings, 999)

--------------------------------------------------------------------------------
-- Buscador (stroke que se enciende al enfocar)
--------------------------------------------------------------------------------
local searchBox = Instance.new("TextBox", mainFrame)
searchBox.Size = UDim2.new(1, -12, 0, 30)
searchBox.Position = UDim2.new(0, 6, 0, 80)
searchBox.BackgroundColor3 = THEME.BgSoft
searchBox.TextColor3 = THEME.Text
searchBox.PlaceholderText = "🔍 Buscar..."
searchBox.PlaceholderColor3 = THEME.SubText
searchBox.Font = Enum.Font.SourceSansBold
searchBox.TextSize = 15
searchBox.TextXAlignment = Enum.TextXAlignment.Left
searchBox.Text = ""
searchBox.ClearTextOnFocus = false
corner(searchBox, 10)
local searchStroke = strokeOf(searchBox, THEME.Pink, 1.4, 0.6)

searchBox.Focused:Connect(function()
	TweenService:Create(searchStroke, TweenInfo.new(0.2), { Transparency = 0.05 }):Play()
	TweenService:Create(searchBox, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(26, 15, 32) }):Play()
end)
searchBox.FocusLost:Connect(function()
	TweenService:Create(searchStroke, TweenInfo.new(0.25), { Transparency = 0.6 }):Play()
	TweenService:Create(searchBox, TweenInfo.new(0.25), { BackgroundColor3 = THEME.BgSoft }):Play()
end)

--------------------------------------------------------------------------------
-- Contenido
--------------------------------------------------------------------------------
local contentFrame = Instance.new("ScrollingFrame", mainFrame)
contentFrame.Size = UDim2.new(1, -12, 1, -128)
contentFrame.Position = UDim2.new(0, 6, 0, 118)
contentFrame.BackgroundTransparency = 1
contentFrame.BorderSizePixel = 0
contentFrame.ScrollBarThickness = 5
contentFrame.ScrollBarImageColor3 = THEME.Pink
local layout = Instance.new("UIListLayout", contentFrame)
layout.Padding = UDim.new(0, 6)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	contentFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
end)

--------------------------------------------------------------------------------
-- Estado
--------------------------------------------------------------------------------
type Tab = "Players" | "Hammers" | "Settings"
local currentTab: Tab = "Players"
local customHammersList: { string } = {}
local lastRenderSignature = ""

--------------------------------------------------------------------------------
-- Drag (conexión única, idéntico a v1)
--------------------------------------------------------------------------------
local dragging = false
local dragStart: Vector3 = Vector3.zero
local lastPos = UDim2.new(0, 0, 0, 0)

titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		lastPos = mainFrame.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(lastPos.X.Scale, lastPos.X.Offset + delta.X, lastPos.Y.Scale, lastPos.Y.Offset + delta.Y)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		dragging = false
		saveConfig("HammerGui_PosX", mainFrame.Position.X.Scale)
		saveConfig("HammerGui_PosY", mainFrame.Position.Y.Scale)
		saveConfig("HammerGui_PosX_Off", mainFrame.Position.X.Offset)
		saveConfig("HammerGui_PosY_Off", mainFrame.Position.Y.Offset)
	end
end)

--------------------------------------------------------------------------------
-- Render: fábricas
--------------------------------------------------------------------------------
local function loadAvatar(userId: number, img: ImageLabel, fallback: TextLabel)
	task.spawn(function()
		local ok, thumb = pcall(function()
			local content = Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
			return content
		end)
		if ok and type(thumb) == "string" and img.Parent and fallback.Parent then
			img.Image = thumb
			img.ImageTransparency = 1
			img.Visible = true
			fallback.Visible = false
			TweenService:Create(img, TweenInfo.new(0.3), { ImageTransparency = 0 }):Play()
		end
	end)
end

local function mkRowCard(height: number): TextButton
	local card = Instance.new("TextButton")
	card.Size = UDim2.new(0.95, 0, 0, height)
	card.BackgroundColor3 = THEME.Card
	card.Text = ""
	card.AutoButtonColor = false
	card.Parent = contentFrame
	corner(card, 10)
	local cardStroke = strokeOf(card, Color3.fromRGB(10, 5, 16), 1.5, 0.2)
	applyHover(card, THEME.Card, THEME.CardHover, cardStroke)
	return card
end

local function mkPill(parent: Instance, text: string, w: number): TextLabel
	local pill = Instance.new("TextLabel", parent)
	pill.Size = UDim2.new(0, w, 0, 20)
	pill.Position = UDim2.new(1, -w - 10, 0.5, -10)
	pill.BackgroundTransparency = 1
	pill.Text = text
	pill.TextColor3 = THEME.PinkText
	pill.Font = Enum.Font.FredokaOne
	pill.TextSize = 10
	return pill
end

local function flashRow(card: TextButton, cardStroke: UIStroke?, pill: TextLabel?, baseText: string, flashText: string, baseColor: Color3)
	card.Text = ""
	TweenService:Create(card, TweenInfo.new(0.12), { BackgroundColor3 = THEME.Success }):Play()
	if pill then
		pill.Text = flashText
		pill.TextColor3 = THEME.Text
	end
	task.delay(0.5, function()
		if card.Parent then
			TweenService:Create(card, TweenInfo.new(0.3), { BackgroundColor3 = baseColor }):Play()
			if pill then
				pill.Text = baseText
				pill.TextColor3 = THEME.PinkText
			end
		end
	end)
end

local function mkSectionLabel(text: string): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.95, 0, 0, 22)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = THEME.Pink
	lbl.Font = Enum.Font.FredokaOne
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = contentFrame
	return lbl
end

local function mkCaption(text: string): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.95, 0, 0, 18)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = THEME.SubText
	lbl.Font = Enum.Font.SourceSans
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = contentFrame
	return lbl
end

local function mkSegmented(labelA: string, labelB: string, activeIsA: boolean, onPickA: () -> (), onPickB: () -> ())
	local seg = Instance.new("Frame")
	seg.Size = UDim2.new(0.95, 0, 0, 36)
	seg.BackgroundColor3 = THEME.BgSoft
	seg.Parent = contentFrame
	corner(seg, 10)

	local pillA = Instance.new("TextButton", seg)
	pillA.Size = UDim2.new(0.5, -5, 1, -10)
	pillA.Position = UDim2.new(0, 5, 0, 5)
	pillA.Text = labelA
	pillA.Font = Enum.Font.FredokaOne
	pillA.TextSize = 11
	pillA.TextWrapped = true
	pillA.AutoButtonColor = false
	corner(pillA, 999)

	local pillB = Instance.new("TextButton", seg)
	pillB.Size = UDim2.new(0.5, -5, 1, -10)
	pillB.Position = UDim2.new(0.5, 0, 0, 5)
	pillB.Text = labelB
	pillB.Font = Enum.Font.FredokaOne
	pillB.TextSize = 11
	pillB.TextWrapped = true
	pillB.AutoButtonColor = false
	corner(pillB, 999)

	local function paint()
		if activeIsA then
			pillA.BackgroundColor3 = THEME.Pink
			pillA.TextColor3 = THEME.Text
			pillB.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			pillB.BackgroundTransparency = 1
			pillB.TextColor3 = THEME.PinkText
		else
			pillB.BackgroundColor3 = THEME.Pink
			pillB.TextColor3 = THEME.Text
			pillA.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			pillA.BackgroundTransparency = 1
			pillA.TextColor3 = THEME.PinkText
		end
	end
	paint()

	pillA.MouseButton1Click:Connect(function()
		if activeIsA then return end
		activeIsA = true
		paint()
		onPickA()
	end)
	pillB.MouseButton1Click:Connect(function()
		if not activeIsA then return end
		activeIsA = false
		paint()
		onPickB()
	end)
	applyHover(pillA, THEME.PinkDeep, THEME.PinkHot, nil)
	applyHover(pillB, THEME.PinkDeep, THEME.PinkHot, nil)
end

local function mkEmptyState(text: string): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.95, 0, 0, 60)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = THEME.SubText
	lbl.Font = Enum.Font.SourceSansItalic
	lbl.TextSize = 14
	lbl.TextWrapped = true
	lbl.Parent = contentFrame
	return lbl
end

--------------------------------------------------------------------------------
-- Render principal
--------------------------------------------------------------------------------
local updateUI: () -> () -- forward declaration

function renderList()
	for _, child in ipairs(contentFrame:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	if currentTab == "Settings" then
		mkSectionLabel("ÁNGULO DEL JUGADOR")
		mkSegmented(
			"🎯 MIRANDO HACIA TI",
			"🛡️ DE ESPALDAS",
			currentAngle == "Front",
			function()
				currentAngle = "Front"
				LocalPlayer:SetAttribute("HammerOrientation", currentAngle)
				hammerRemote:FireServer("SetSetting", "HammerOrientation", currentAngle)
				saveConfig("HammerGui_Orientation", currentAngle)
			end,
			function()
				currentAngle = "Back"
				LocalPlayer:SetAttribute("HammerOrientation", currentAngle)
				hammerRemote:FireServer("SetSetting", "HammerOrientation", currentAngle)
				saveConfig("HammerGui_Orientation", currentAngle)
			end
		)
		mkCaption("De qué lado del martillo mira el avatar-víctima.")

		mkSectionLabel("POSE DEL JUGADOR")
		mkSegmented(
			"🧍 T-POSE",
			"🚶 NATURAL",
			currentPose == "TPose",
			function()
				currentPose = "TPose"
				LocalPlayer:SetAttribute("HammerPose", currentPose)
				hammerRemote:FireServer("SetSetting", "HammerPose", currentPose)
				saveConfig("HammerGui_Pose", currentPose)
			end,
			function()
				currentPose = "Default"
				LocalPlayer:SetAttribute("HammerPose", currentPose)
				hammerRemote:FireServer("SetSetting", "HammerPose", currentPose)
				saveConfig("HammerGui_Pose", currentPose)
			end
		)
		mkCaption("Brazos del avatar-víctima: en cruz (T) o relajados.")

		local hint = Instance.new("TextLabel")
		hint.Size = UDim2.new(0.95, 0, 0, 58)
		hint.BackgroundColor3 = THEME.BgSoft
		hint.Text = "ℹ️ Se aplica al RE-EQUIPAR el martillo: lánzalo (F) y recógelo, o re-morphéate."
		hint.TextColor3 = THEME.PinkText
		hint.Font = Enum.Font.FredokaOne
		hint.TextSize = 12
		hint.TextWrapped = true
		hint.Parent = contentFrame
		corner(hint, 10)
		strokeOf(hint, THEME.Pink, 1.2, 0.45)
		return
	end

	-- Botón RESTAURAR (danger)
	local releaseBtn = Instance.new("TextButton")
	releaseBtn.Size = UDim2.new(0.95, 0, 0, 38)
	releaseBtn.BackgroundColor3 = THEME.Danger
	releaseBtn.Text = "❌ RESTAURAR MARTILLO"
	releaseBtn.TextColor3 = THEME.Text
	releaseBtn.Font = Enum.Font.FredokaOne
	releaseBtn.TextSize = 14
	releaseBtn.AutoButtonColor = false
	releaseBtn.LayoutOrder = -1
	releaseBtn.Parent = contentFrame
	corner(releaseBtn, 10)
	applyHover(releaseBtn, THEME.Danger, THEME.DangerHover, nil)
	releaseBtn.MouseButton1Click:Connect(function()
		hammerRemote:FireServer("Release")
		releaseBtn.Text = "RESTAURANDO..."
		task.delay(0.5, function()
			if releaseBtn.Parent then
				releaseBtn.Text = "❌ RESTAURAR MARTILLO"
			end
		end)
	end)

	local filter = searchBox.Text:lower()
	local shown = 0

	if currentTab == "Players" then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and p.Character and not p.Character:HasTag("morphed") and not p.Character:HasTag("exe") then
				if filter == "" or p.Name:lower():find(filter) then
					shown += 1
					local card = mkRowCard(44)
					local cardStroke = card:FindFirstChildOfClass("UIStroke")

					local avatarBg = Instance.new("Frame", card)
					avatarBg.Size = UDim2.new(0, 32, 0, 32)
					avatarBg.Position = UDim2.new(0, 6, 0.5, -16)
					avatarBg.BackgroundColor3 = THEME.CardHover
					avatarBg.BorderSizePixel = 0
					corner(avatarBg, 999)

					local fallback = Instance.new("TextLabel", avatarBg)
					fallback.Size = UDim2.new(1, 0, 1, 0)
					fallback.BackgroundTransparency = 1
					fallback.Text = string.sub(p.Name, 1, 1):upper()
					fallback.TextColor3 = THEME.PinkText
					fallback.Font = Enum.Font.FredokaOne
					fallback.TextSize = 16

					local img = Instance.new("ImageLabel", avatarBg)
					img.Size = UDim2.new(1, 0, 1, 0)
					img.BackgroundTransparency = 1
					img.Visible = false
					corner(img, 999)
					loadAvatar(p.UserId, img, fallback)

					local nameLabel = Instance.new("TextLabel", card)
					nameLabel.Size = UDim2.new(1, -150, 1, 0)
					nameLabel.Position = UDim2.new(0, 46, 0, 0)
					nameLabel.BackgroundTransparency = 1
					nameLabel.Text = p.Name
					nameLabel.TextColor3 = THEME.Text
					nameLabel.Font = Enum.Font.SourceSansBold
					nameLabel.TextSize = 15
					nameLabel.TextXAlignment = Enum.TextXAlignment.Left

					local pill = mkPill(card, "ATRAPAR", 70)
					card.MouseButton1Click:Connect(function()
						hammerRemote:FireServer("Set", p.Name)
						flashRow(card, cardStroke, pill, "ATRAPAR", "¡ATRAPADO!", THEME.Card)
					end)
				end
			end
		end
		if shown == 0 then
			mkEmptyState("No hay jugadores capturables ahora mismo.\n(Deben estar vivos, sin morph y sin ser EXE)")
		end
	elseif currentTab == "Hammers" then
		for _, hammerName in ipairs(customHammersList) do
			if filter == "" or hammerName:lower():find(filter) then
				shown += 1
				local card = mkRowCard(44)
				local cardStroke = card:FindFirstChildOfClass("UIStroke")

				local icon = Instance.new("TextLabel", card)
				icon.Size = UDim2.new(0, 32, 0, 32)
				icon.Position = UDim2.new(0, 6, 0.5, -16)
				icon.BackgroundTransparency = 1
				icon.Text = "🔨"
				icon.TextSize = 20
				icon.Font = Enum.Font.SourceSans

				local nameLabel = Instance.new("TextLabel", card)
				nameLabel.Size = UDim2.new(1, -150, 1, 0)
				nameLabel.Position = UDim2.new(0, 46, 0, 0)
				nameLabel.BackgroundTransparency = 1
				nameLabel.Text = hammerName
				nameLabel.TextColor3 = THEME.Text
				nameLabel.Font = Enum.Font.SourceSansBold
				nameLabel.TextSize = 15
				nameLabel.TextXAlignment = Enum.TextXAlignment.Left

				local pill = mkPill(card, "EQUIPAR", 64)
				card.MouseButton1Click:Connect(function()
					hammerRemote:FireServer("SetCustom", hammerName)
					flashRow(card, cardStroke, pill, "EQUIPAR", "¡EQUIPADO!", THEME.Card)
				end)
			end
		end
		if shown == 0 then
			mkEmptyState("No hay props que coincidan con la búsqueda.")
		end
	end
end

function updateUI()
	contentFrame.Visible = not isMinimized
	tabsFrame.Visible = not isMinimized
	searchBox.Visible = not isMinimized and currentTab ~= "Settings"

	if searchBox.Visible then
		contentFrame.Position = UDim2.new(0, 6, 0, 118)
		contentFrame.Size = UDim2.new(1, -12, 1, -128)
	else
		contentFrame.Position = UDim2.new(0, 6, 0, 80)
		contentFrame.Size = UDim2.new(1, -12, 1, -90)
	end

	toggleBtn.Text = if isMinimized then "+" else "—"
	TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = if isMinimized then UDim2.new(0, 270, 0, 42) else UDim2.new(0, 270, 0, 420),
	}):Play()
end

--------------------------------------------------------------------------------
-- Tabs
--------------------------------------------------------------------------------
local function paintTab(btn: TextButton, active: boolean)
	local targetBg = if active then THEME.Pink else THEME.BgSoft
	local targetText = if active then THEME.Text else THEME.PinkText
	TweenService:Create(btn, TweenInfo.new(0.22), { BackgroundColor3 = targetBg }):Play()
	btn.TextColor3 = targetText
end

local function switchTab(tab: Tab)
	currentTab = tab
	paintTab(btnTabPlayers, tab == "Players")
	paintTab(btnTabCollection, tab == "Hammers")
	paintTab(btnTabSettings, tab == "Settings")

	searchBox.Text = ""
	lastRenderSignature = ""
	updateUI()
	renderList()
end

local function refreshCustomHammers()
	if not getCustomHammersFunc then
		return
	end
	local ok, result = pcall(function()
		return (getCustomHammersFunc:InvokeServer())
	end)
	if ok and type(result) == "table" then
		customHammersList = result
	end
end

btnTabPlayers.MouseButton1Click:Connect(function()
	switchTab("Players")
end)
btnTabCollection.MouseButton1Click:Connect(function()
	refreshCustomHammers()
	switchTab("Hammers")
end)
btnTabSettings.MouseButton1Click:Connect(function()
	switchTab("Settings")
end)

toggleBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	saveConfig("HammerGui_Minimized", isMinimized)
	updateUI()
end)

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	lastRenderSignature = ""
	renderList()
end)

--------------------------------------------------------------------------------
-- Loop de refresco diferencial (idéntico a v1)
--------------------------------------------------------------------------------
local function buildSignature(): string
	local playerNames: { string } = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and not p.Character:HasTag("morphed") and not p.Character:HasTag("exe") then
			table.insert(playerNames, p.Name)
		end
	end
	local parts: { string } = {
		currentTab,
		searchBox.Text:lower(),
		tostring(isMinimized),
		table.concat(playerNames, ","),
		if currentTab == "Hammers" then table.concat(customHammersList, ",") else "",
	}
	return table.concat(parts, "|")
end

task.spawn(function()
	refreshCustomHammers()
	while task.wait(1) do
		if screenGui.Enabled and not isMinimized and currentTab ~= "Settings" then
			local sig = buildSignature()
			if sig ~= lastRenderSignature then
				lastRenderSignature = sig
				renderList()
			end
		end
	end
end)

--------------------------------------------------------------------------------
-- Activación por autoridad (idéntico a v1)
--------------------------------------------------------------------------------
local function refreshEnabled()
	local enabled = isAuthorized()
	if enabled and not screenGui.Enabled then
		refreshCustomHammers()
		lastRenderSignature = ""
		renderList()
	end
	screenGui.Enabled = enabled
end

LocalPlayer.CharacterAdded:Connect(function(char)
	task.defer(refreshEnabled)
	char:GetAttributeChangedSignal("IsAmyPrime"):Connect(refreshEnabled)
end)
do
	local char = LocalPlayer.Character
	if char then
		char:GetAttributeChangedSignal("IsAmyPrime"):Connect(refreshEnabled)
	end
end

updateUI()
refreshEnabled()
