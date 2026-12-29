-- [GRAB-V2.4] Cliente del sistema de trofeos — SOLO LOBBY + CERO TECLAS.
--   · [V2.4] Pedido: "que ya no dependa de teclas, todo se controlará
--     desde el menú grab". Eliminadas las teclas E/C/I/O/M y el panel
--     guía. El ÚNICO acceso es la burbuja 💝 (abajo a la derecha, en
--     lobby): toc = abre/cierra este menú. También hay ✕ para cerrar.
--     Nuevo botón ✋ AGARRAR (al más cerca, <=8 studs) y el menú se
--     abre solo al entrar al lobby. Todo lo demás igual.
--   · Solo-lobby: durante las rondas el menú se bloquea solo (candado) y
--     las acciones no hacen nada. El servidor empuja «RoundState»; además
--     el cliente lo detecta solo (tags «in-game» + gameOver).
--   · [V2.2] Poses por número: pega el número de cualquier emote/animación
--     del catálogo y el sistema lo identifica solo (nombre, tipo y creador)
--     con MarketplaceService. El último usado se guarda en la nube. La
--     pausa/seguir/stop y la restauración de velocidad al liberar siguen
--     igual y también cubren estas poses.
--   · [V2.3] Sin restos rosas: sombras sincronizadas con su panel y toast
--     sin contorno fijo. Posición del menú recordada en la nube.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

local player = Players.LocalPlayer

-- ================= SEGURIDAD EXCLUSIVA: SOLO LA DUEÑA =================
local OWNER_NAME = "AmyRose_Dm0"

if player.Name ~= OWNER_NAME then
	script:Destroy()
	return
end

local remotes = ReplicatedStorage:WaitForChild("remotes", 30)
if not remotes then return end

local grabEvent = remotes:WaitForChild("GrabEvent")

-- [Nube] Persistencia con el sistema de configs GUI del juego
local saveConfigEvent = remotes:WaitForChild("SaveGUIConfig")
local getConfigFunc = remotes:WaitForChild("GetGUIConfigs")

local cloudData = {}
pcall(function()
	cloudData = getConfigFunc:InvokeServer() or {}
end)

local ATTR_POS_X = "GrabGui_X"
local ATTR_POS_Y = "GrabGui_Y"
local ATTR_MINIMIZED = "GrabGui_Minimized"

-- ========================= CONFIG EDITABLE =========================
-- [V2.4] SIN TECLAS: no hay hotkeys; todo sale de los botones del
-- menú y de la burbuja 💝 (el resto de esta sección sí es editable).

-- Emojis que salen flotando sobre los trofeos (edita a tu gusto)
local EMOJIS = { "😂", "😱", "💀", "👑", "❤️", "😭", "🤡", "👻", "🔥", "⭐", "💜", "🌹" }

-- Presets de emotes/bailes: añade los IDs custom de la exp vieja aquí.
local EMOTE_PRESETS = {
	{ Name = "Saludo",   ID = "507770239" },
	{ Name = "Baile",    ID = "507771019" },
	{ Name = "Baile 2",  ID = "507771955" },
	{ Name = "Señalar",  ID = "507770453" },
	{ Name = "Aplaudir", ID = "507770677" },
	{ Name = "Reír",     ID = "507770818" },
	-- { Name = "Mi Baile", ID = "TU_ID_AQUI" },
}
-- ===================================================================

-- [V2.4] La burbuja 💝 ES el acceso al menú (no hay teclas ni guía):
-- vive siempre en el lobby, abajo a la derecha. Toc = menú.

local isHolding = false
local minimized = cloudData[ATTR_MINIMIZED] or false
local menuOpen = false

-- ===================== [V2.1] ESTADO LOBBY / RONDA =====================
-- Detección local (espejo del servidor): participantes con tag «in-game» o
-- cinemática de Game Over activa = NO es lobby. El push «RoundState» del
-- servidor manda, esto es solo respaldo inmediato (los tags replican ya).
local settingsDisplay = ReplicatedStorage:FindFirstChild("settingsDisplay")
local gameOverValue = settingsDisplay and settingsDisplay:FindFirstChild("gameOver")

local lobbyActive = true

local function computeLobbyLocal()
	if #CollectionService:GetTagged("in-game") > 0 then return false end
	if gameOverValue and gameOverValue.Value == true then return false end
	return true
end

-- ============================ PALETA ============================
local THEME = {
	Bg        = Color3.fromRGB(255, 241, 248),
	Card      = Color3.fromRGB(255, 250, 253),
	Primary   = Color3.fromRGB(255, 88, 167),
	PrimaryDk = Color3.fromRGB(216, 38, 138),
	Accent    = Color3.fromRGB(168, 98, 224),
	Text      = Color3.fromRGB(96, 42, 76),
	TextSoft  = Color3.fromRGB(152, 104, 138),
	White     = Color3.fromRGB(255, 255, 255),
	Green     = Color3.fromRGB(72, 176, 120),
	Orange    = Color3.fromRGB(246, 152, 62),
	Red       = Color3.fromRGB(228, 76, 98),
	Blue      = Color3.fromRGB(86, 164, 238),
	Lock      = Color3.fromRGB(64, 26, 52),
}

local playerGui = player:WaitForChild("PlayerGui")

-- Limpieza de versiones anteriores (recarga con Argon)
for _, guiName in ipairs({ "GrabTrophyGui", "GrabGuideGui" }) do
	local old = playerGui:FindFirstChild(guiName)
	if old then old:Destroy() end
end

-- GUI del menú completo (se abre/cierra con la burbuja 💝 o su ✕)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "GrabTrophyGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui
screenGui.Enabled = false

-- GUI siempre activa: burbuja 💝 + avisos (toasts)
local guideGui = Instance.new("ScreenGui")
guideGui.Name = "GrabGuideGui"
guideGui.ResetOnSpawn = false
guideGui.DisplayOrder = 50
guideGui.Parent = playerGui

-- ============================ HELPERS ============================
local function corner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = inst
	return c
end

local function strokeOf(inst, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1.5
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function grad(inst, c1, c2, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(c1, c2)
	g.Rotation = rotation or 90
	g.Parent = inst
	return g
end

local function lighten(c, t)
	return c:Lerp(THEME.White, t or 0.22)
end

-- Hover táctil para cualquier botón (aclarado + brillo del borde)
local function hoverable(btn, baseColor)
	local base = baseColor or btn.BackgroundColor3
	local st = btn:FindFirstChildWhichIsA("UIStroke")
	local stBaseT = st and st.Transparency or 0
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = lighten(base, 0.25) }):Play()
		if st then TweenService:Create(st, TweenInfo.new(0.12), { Transparency = stBaseT }):Play() end
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.18), { BackgroundColor3 = base }):Play()
	end)
	btn.SelectionImageObject = nil
	return btn
end

-- Sombra suave debajo de un panel
local function makeShadow(parent, size, position)
	local sh = Instance.new("Frame")
	sh.Size = size
	sh.Position = position + UDim2.new(0, 0, 0, 4)
	sh.BackgroundColor3 = Color3.fromRGB(80, 20, 55)
	sh.BackgroundTransparency = 0.62
	sh.BorderSizePixel = 0
	sh.ZIndex = 0
	sh.Parent = parent
	corner(sh, 16)
	return sh
end

-- [V2.3] Sombra pegada a su panel: mismo tamaño, misma posición (+4 px)
-- y misma visibilidad. Arregla los «restos rosas»: antes la sombra se
-- quedaba flotando al minimizar el menú o al cerrar la guía (y ni
-- siquiera seguía al panel al arrastrarlo).
local function syncShadow(sh, frame)
	local function aplicar()
		sh.Size = frame.Size
		sh.Position = frame.Position + UDim2.new(0, 0, 0, 4)
		sh.Visible = frame.Visible
	end
	frame:GetPropertyChangedSignal("Size"):Connect(aplicar)
	frame:GetPropertyChangedSignal("Position"):Connect(aplicar)
	frame:GetPropertyChangedSignal("Visible"):Connect(aplicar)
	aplicar()
end

-- ============================ TOASTS ============================
local toastFrame = Instance.new("Frame")
toastFrame.Name = "Toast"
toastFrame.AnchorPoint = Vector2.new(0.5, 1)
toastFrame.Position = UDim2.new(0.5, 0, 1, -46)
toastFrame.Size = UDim2.new(0, 320, 0, 36)
toastFrame.BackgroundColor3 = THEME.Lock
toastFrame.BackgroundTransparency = 1
toastFrame.BorderSizePixel = 0
toastFrame.ZIndex = 30
toastFrame.Parent = guideGui
corner(toastFrame, 12)
grad(toastFrame, THEME.PrimaryDk, THEME.Lock, 90)
local toastStroke = strokeOf(toastFrame, THEME.Primary, 1.5, 0.35)
toastStroke.Transparency = 1 -- [V2.3] oculto en reposo: nada de rosa fijo abajo

local toastLabel = Instance.new("TextLabel")
toastLabel.Size = UDim2.new(1, -16, 1, 0)
toastLabel.Position = UDim2.new(0, 8, 0, 0)
toastLabel.BackgroundTransparency = 1
toastLabel.Text = ""
toastLabel.TextColor3 = THEME.White
toastLabel.Font = Enum.Font.FredokaOne
toastLabel.TextSize = 13
toastLabel.TextTruncate = Enum.TextTruncate.AtEnd
toastLabel.ZIndex = 31
toastLabel.Parent = toastFrame

local toastToken = 0
local function showToast(msg)
	toastToken += 1
	local myToken = toastToken
	toastLabel.Text = msg
	-- [V2.3] ancho responsivo (nunca más ancho que la pantalla) y
	-- contorno de verdad apagado cuando el aviso se va
	toastFrame.Size = UDim2.new(0, math.min(320, math.max(180, guideGui.AbsoluteSize.X - 24)), 0, 36)
	toastFrame.Visible = true
	toastStroke.Transparency = 0.35
	toastFrame.BackgroundTransparency = 0.08
	TweenService:Create(toastFrame, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
	task.delay(1.9, function()
		if toastToken == myToken then
			TweenService:Create(toastFrame, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(toastStroke, TweenInfo.new(0.4), { Transparency = 1 }):Play()
			task.delay(0.45, function()
				if toastToken == myToken then
					toastFrame.Visible = false -- [V2.3] cero restos
				end
			end)
		end
	end)
end

-- ======================= MENÚ PRINCIPAL =======================
local menuShadow = makeShadow(screenGui, UDim2.new(0, 280, 0, 505), UDim2.new(0.5, -140, 0.5, -252))

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 280, 0, 505)
mainFrame.Position = UDim2.new(0.5, -140, 0.5, -252)
mainFrame.BackgroundColor3 = THEME.Bg
mainFrame.BorderSizePixel = 0
mainFrame.ZIndex = 1
mainFrame.Parent = screenGui
corner(mainFrame, 16)
	syncShadow(menuShadow, mainFrame) -- [V2.3] sigue al menú al minimizar/arrastrar
strokeOf(mainFrame, THEME.Primary, 2.5, 0.25)

local savedX = cloudData[ATTR_POS_X]
local savedY = cloudData[ATTR_POS_Y]
if savedX and savedY then
	mainFrame.Position = UDim2.new(savedX, cloudData[ATTR_POS_X .. "_Off"] or 0, savedY, cloudData[ATTR_POS_Y .. "_Off"] or 0)
end

local menuScale = Instance.new("UIScale")
menuScale.Scale = 1
menuScale.Parent = mainFrame

-- Título con degradado + chip de estado + minimizar
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 38)
titleBar.BackgroundColor3 = THEME.Primary
titleBar.BorderSizePixel = 0
titleBar.ZIndex = 2
titleBar.Parent = mainFrame
corner(titleBar, 16)
grad(titleBar, THEME.Primary, THEME.PrimaryDk, 90)

local titleCover = Instance.new("Frame")
titleCover.Size = UDim2.new(1, 0, 0, 14)
titleCover.Position = UDim2.new(0, 0, 1, -14)
titleCover.BackgroundColor3 = THEME.PrimaryDk
titleCover.BorderSizePixel = 0
titleCover.ZIndex = 2
titleCover.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -80, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "💝 TROPHY CONTROL"
titleLabel.TextColor3 = THEME.White
titleLabel.Font = Enum.Font.FredokaOne
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.ZIndex = 3
titleLabel.Parent = titleBar

local lockChip = Instance.new("TextLabel")
lockChip.Name = "LockChip"
lockChip.Size = UDim2.new(0, 86, 0, 22)
lockChip.Position = UDim2.new(1, -158, 0, 8) -- [V2.4] deja hueco a la ✕
lockChip.BackgroundColor3 = THEME.Lock
lockChip.Text = "🔒 EN RONDA"
lockChip.TextColor3 = THEME.White
lockChip.Font = Enum.Font.FredokaOne
lockChip.TextSize = 10
lockChip.ZIndex = 3
lockChip.Visible = false
lockChip.Parent = titleBar
corner(lockChip, 8)

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 30, 0, 30)
toggleBtn.Position = UDim2.new(1, -32, 0, 4)
toggleBtn.BackgroundTransparency = 1
toggleBtn.Text = minimized and "+" or "—"
toggleBtn.TextColor3 = THEME.White
toggleBtn.Font = Enum.Font.FredokaOne
toggleBtn.TextSize = 20
toggleBtn.ZIndex = 4
toggleBtn.Parent = titleBar
hoverable(toggleBtn, toggleBtn.BackgroundColor3)

-- [V2.4] ✕ para cerrar el menú (sin tecla M, hacía falta un botón)
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -64, 0, 4)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "✕"
closeBtn.TextColor3 = THEME.White
closeBtn.Font = Enum.Font.FredokaOne
closeBtn.TextSize = 16
closeBtn.ZIndex = 4
closeBtn.Parent = titleBar
hoverable(closeBtn, closeBtn.BackgroundColor3)

-- [ESTADO EN VIVO] 3 huecos como mini-tarjetas
local slotDefs = {
	{ Icon = "✋", Key = "Hand", PosX = 0 },
	{ Icon = "⬅", Key = "Left", PosX = 0.345 },
	{ Icon = "➡", Key = "Right", PosX = 0.69 },
}
local slotLabels = {}
for _, def in ipairs(slotDefs) do
	local card = Instance.new("Frame")
	card.Size = UDim2.new(0.31, 0, 0, 32)
	card.Position = UDim2.new(def.PosX, 0, 0, 44)
	card.BackgroundColor3 = THEME.Card
	card.BorderSizePixel = 0
	card.ZIndex = 2
	card.Parent = mainFrame
	corner(card, 10)
	strokeOf(card, THEME.Primary, 1, 0.55)

	local icon = Instance.new("TextLabel")
	icon.Size = UDim2.new(0, 20, 1, 0)
	icon.Position = UDim2.new(0, 3, 0, 0)
	icon.BackgroundTransparency = 1
	icon.Text = def.Icon
	icon.TextSize = 13
	icon.Font = Enum.Font.FredokaOne
	icon.TextColor3 = THEME.Primary
	icon.ZIndex = 3
	icon.Parent = card

	local name = Instance.new("TextLabel")
	name.Size = UDim2.new(1, -26, 1, 0)
	name.Position = UDim2.new(0, 23, 0, 0)
	name.BackgroundTransparency = 1
	name.Text = "—"
	name.TextSize = 11
	name.Font = Enum.Font.FredokaOne
	name.TextColor3 = THEME.Text
	name.TextTruncate = Enum.TextTruncate.AtEnd
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.ZIndex = 3
	name.Parent = card

	slotLabels[def.Key] = name
end

local contentFrame = Instance.new("ScrollingFrame")
contentFrame.Size = UDim2.new(1, -12, 1, -86)
contentFrame.Position = UDim2.new(0, 6, 0, 82)
contentFrame.BackgroundTransparency = 1
contentFrame.BorderSizePixel = 0
contentFrame.ScrollBarImageColor3 = THEME.Primary
contentFrame.ScrollBarImageTransparency = 0.3
contentFrame.ScrollBarThickness = 4
contentFrame.Visible = not minimized
contentFrame.ZIndex = 2
contentFrame.Parent = mainFrame

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Padding = UDim.new(0, 5)
uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Parent = contentFrame

uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	contentFrame.CanvasSize = UDim2.new(0, 0, 0, uiListLayout.AbsoluteContentSize.Y + 12)
end)

-- ============ HELPERS DE CONSTRUCCIÓN ============
local nextOrder = 0
local function nextOrderNum()
	nextOrder += 1
	return nextOrder
end

local function createHeader(text)
	local pill = Instance.new("TextLabel")
	pill.Size = UDim2.new(0.96, 0, 0, 22)
	pill.BackgroundColor3 = THEME.Primary
	pill.BackgroundTransparency = 0.86
	pill.Text = "  " .. text .. "  "
	pill.TextColor3 = THEME.PrimaryDk
	pill.Font = Enum.Font.FredokaOne
	pill.TextSize = 12
	pill.LayoutOrder = nextOrderNum()
	pill.Parent = contentFrame
	corner(pill, 11)
	strokeOf(pill, THEME.Primary, 1, 0.6)
	return pill
end

local function createBtn(text, color, height)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.96, 0, 0, height or 30)
	btn.BackgroundColor3 = color
	btn.AutoButtonColor = false
	btn.TextColor3 = THEME.White
	btn.Text = text
	btn.TextSize = 12
	btn.Font = Enum.Font.FredokaOne
	btn.LayoutOrder = nextOrderNum()
	btn.ZIndex = 3
	btn.Parent = contentFrame
	corner(btn, 10)
	grad(btn, lighten(color, 0.18), color, 90)
	strokeOf(btn, color:Lerp(Color3.new(0, 0, 0), 0.35), 1.5)
	hoverable(btn, color)
	return btn
end

local function flashBtn(btn)
	local resetColor = btn.BackgroundColor3
	btn.BackgroundColor3 = lighten(THEME.Blue, 0.3)
	TweenService:Create(btn, TweenInfo.new(0.3), { BackgroundColor3 = resetColor }):Play()
end

-- ============ SECCIÓN EMOJIS (flotan sobre los trofeos) ============
createHeader("😄 EMOJIS FLOTANTES (todos)")

local emojiRow = Instance.new("Frame")
emojiRow.Size = UDim2.new(0.96, 0, 0, 0)
emojiRow.BackgroundTransparency = 1
emojiRow.LayoutOrder = nextOrderNum()
emojiRow.Parent = contentFrame

local emojiGrid = Instance.new("UIGridLayout")
emojiGrid.CellSize = UDim2.new(0, 36, 0, 34)
emojiGrid.CellPadding = UDim2.new(0, 4, 0, 4)
emojiGrid.SortOrder = Enum.SortOrder.LayoutOrder
emojiGrid.Parent = emojiRow

-- [V2.1-FIX] En V2 esta fila medía 0 de alto y los emojis se montaban sobre
-- los botones de abajo. Ahora la altura sigue al grid de verdad.
emojiGrid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	emojiRow.Size = UDim2.new(0.96, 0, 0, emojiGrid.AbsoluteContentSize.Y + 4)
end)

for i, emoji in ipairs(EMOJIS) do
	local btn = Instance.new("TextButton")
	btn.BackgroundColor3 = THEME.White
	btn.AutoButtonColor = false
	btn.TextColor3 = THEME.Text
	btn.Text = emoji
	btn.TextSize = 18
	btn.Font = Enum.Font.FredokaOne
	btn.LayoutOrder = i
	btn.Parent = emojiRow
	corner(btn, 10)
	strokeOf(btn, Color3.fromRGB(255, 170, 205), 1, 0.25)
	hoverable(btn, THEME.White)
	btn.MouseEnter:Connect(function()
		local sc = btn:FindFirstChild("UIScale") or Instance.new("UIScale", btn)
		TweenService:Create(sc, TweenInfo.new(0.12), { Scale = 1.15 }):Play()
	end)
	btn.MouseLeave:Connect(function()
		local sc = btn:FindFirstChild("UIScale")
		if sc then TweenService:Create(sc, TweenInfo.new(0.18), { Scale = 1 }):Play() end
	end)
	btn.MouseButton1Click:Connect(function()
		flashBtn(btn)
		grabEvent:FireServer("ShowEmoji", emoji)
	end)
end

local emojiClear = createBtn("❌ QUITAR EMOJIS", Color3.fromRGB(130, 118, 128))
emojiClear.MouseButton1Click:Connect(function()
	flashBtn(emojiClear)
	grabEvent:FireServer("ClearEmoji")
end)

-- ============ SECCIÓN EMOTES / BAILES ============
createHeader("💃 BAILES PRESETS (todos a la vez)")

for _, preset in ipairs(EMOTE_PRESETS) do
	local btn = createBtn("▶ " .. preset.Name, Color3.fromRGB(196, 72, 144))
	btn.MouseButton1Click:Connect(function()
		flashBtn(btn)
		grabEvent:FireServer("PlayAllEmote", { ID = preset.ID })
	end)
end

-- ============ SECCIÓN POSE POR NÚMERO (catálogo) [V2.2] ============
-- Pega el número de cualquier emote/animación del catálogo (ej: 81773345255689
-- es "Baddies Pic"). El sistema lo identifica solo: nombre, tipo y creador.
-- Luego lo aplicas a TODOS, a la MANO o a un hombro (L/R). La pausa (⏸),
-- seguir (▶) y stop (⏹) de abajo también sirven para estas poses, y al
-- liberar/lanzar se les restaura la velocidad y demás como siempre.
createHeader("🔢 POSE POR NÚMERO (catálogo)")

local MarketplaceService = game:GetService("MarketplaceService")

local idInfoCache = {}   -- [id] = { ok, name, creator, typeId }
local identifyBusy = false
local identifyToken = 0

local poseRow = Instance.new("Frame")
	poseRow.Size = UDim2.new(0.96, 0, 0, 30)
	poseRow.BackgroundTransparency = 1
	poseRow.LayoutOrder = nextOrderNum()
	poseRow.Parent = contentFrame

local poseIdBox = Instance.new("TextBox")
	poseIdBox.Size = UDim2.new(0.72, 0, 1, 0)
	poseIdBox.PlaceholderText = "Pega el número (ej: 81773345255689)"
	poseIdBox.Text = ""
	poseIdBox.BackgroundColor3 = THEME.White
	poseIdBox.TextColor3 = THEME.Text
	poseIdBox.PlaceholderColor3 = THEME.TextSoft
	poseIdBox.Font = Enum.Font.FredokaOne
	poseIdBox.TextSize = 11
	poseIdBox.ClearTextOnFocus = false
	poseIdBox.Parent = poseRow
	corner(poseIdBox, 8)
	strokeOf(poseIdBox, THEME.Primary, 1, 0.6)

local identifyBtn = Instance.new("TextButton")
	identifyBtn.Size = UDim2.new(0.26, 0, 1, 0)
	identifyBtn.Position = UDim2.new(0.74, 0, 0, 0)
	identifyBtn.Text = "🔍 Identificar"
	identifyBtn.BackgroundColor3 = THEME.Blue
	identifyBtn.AutoButtonColor = false
	identifyBtn.TextColor3 = THEME.White
	identifyBtn.Font = Enum.Font.FredokaOne
	identifyBtn.TextSize = 11
	identifyBtn.Parent = poseRow
	corner(identifyBtn, 8)
	grad(identifyBtn, lighten(THEME.Blue, 0.18), THEME.Blue, 90)
	hoverable(identifyBtn, THEME.Blue)

-- Tarjeta de identificación (nombre + tipo/creador + lucecita de estado)
local poseCard = Instance.new("Frame")
	poseCard.Size = UDim2.new(0.96, 0, 0, 44)
	poseCard.BackgroundColor3 = THEME.Card
	poseCard.BorderSizePixel = 0
	poseCard.LayoutOrder = nextOrderNum()
	poseCard.Parent = contentFrame
	corner(poseCard, 10)
	strokeOf(poseCard, THEME.Primary, 1, 0.55)

local poseDot = Instance.new("TextLabel")
	poseDot.Size = UDim2.new(0, 14, 0, 14)
	poseDot.Position = UDim2.new(0, 8, 0, 6)
	poseDot.BackgroundTransparency = 1
	poseDot.Text = "●"
	poseDot.TextSize = 12
	poseDot.Font = Enum.Font.FredokaOne
	poseDot.TextColor3 = THEME.TextSoft
	poseDot.ZIndex = 3
	poseDot.Parent = poseCard

local poseName = Instance.new("TextLabel")
	poseName.Size = UDim2.new(1, -30, 0, 18)
	poseName.Position = UDim2.new(0, 24, 0, 5)
	poseName.BackgroundTransparency = 1
	poseName.Text = "Sin identificar"
	poseName.TextColor3 = THEME.Text
	poseName.Font = Enum.Font.FredokaOne
	poseName.TextSize = 12
	poseName.TextXAlignment = Enum.TextXAlignment.Left
	poseName.TextTruncate = Enum.TextTruncate.AtEnd
	poseName.ZIndex = 3
	poseName.Parent = poseCard

local poseSub = Instance.new("TextLabel")
	poseSub.Size = UDim2.new(1, -30, 0, 14)
	poseSub.Position = UDim2.new(0, 24, 0, 25)
	poseSub.BackgroundTransparency = 1
	poseSub.Text = "Pega el número de un emote y toca 🔍"
	poseSub.TextColor3 = THEME.TextSoft
	poseSub.Font = Enum.Font.FredokaOne
	poseSub.TextSize = 10
	poseSub.TextXAlignment = Enum.TextXAlignment.Left
	poseSub.TextTruncate = Enum.TextTruncate.AtEnd
	poseSub.ZIndex = 3
	poseSub.Parent = poseCard

-- Fila de aplicación: TODOS / MANO / hombro izq / hombro der
local posePlayRow = Instance.new("Frame")
	posePlayRow.Size = UDim2.new(0.96, 0, 0, 30)
	posePlayRow.BackgroundTransparency = 1
	posePlayRow.LayoutOrder = nextOrderNum()
	posePlayRow.Parent = contentFrame

local function posePlayBtn(text, posX, scaleX, color)
	local b = Instance.new("TextButton")
		b.Size = UDim2.new(scaleX, 0, 1, 0)
		b.Position = UDim2.new(posX, 0, 0, 0)
		b.Text = text
		b.BackgroundColor3 = color
		b.AutoButtonColor = false
		b.TextColor3 = THEME.White
		b.Font = Enum.Font.FredokaOne
		b.TextSize = 11
		b.Parent = posePlayRow
		corner(b, 8)
		grad(b, lighten(color, 0.18), color, 90)
		strokeOf(b, color:Lerp(Color3.new(0, 0, 0), 0.35), 1.2)
		hoverable(b, color)
		return b
end

local poseAllBtn  = posePlayBtn("▶ TODOS", 0, 0.25, THEME.Green)
local poseHandBtn = posePlayBtn("✋ MANO", 0.27, 0.25, THEME.Accent)
local poseLBtn    = posePlayBtn("L hombro", 0.54, 0.21, THEME.Green)
local poseRBtn    = posePlayBtn("R hombro", 0.77, 0.23, THEME.Green)

local function setPoseCard(name, sub, dotColor)
	poseName.Text = name
	poseSub.Text = sub
	poseDot.TextColor3 = dotColor or THEME.TextSoft
end

local function renderPoseEntry(entry)
	if entry.ok then
		local typeName
		if entry.typeId == 61 then
			typeName = "EMOTE"
		elseif entry.typeId == 24 then
			typeName = "ANIMACIÓN"
		else
			typeName = "TIPO " .. tostring(entry.typeId)
		end
		local isKnown = (entry.typeId == 61 or entry.typeId == 24)
		if isKnown then
			setPoseCard(entry.name, typeName .. " · por " .. entry.creator, THEME.Green)
		else
			setPoseCard(entry.name, typeName .. " · por " .. entry.creator .. " · puede no funcionar", THEME.Orange)
		end
	else
		setPoseCard("No encontrado", "Ese número no está en el catálogo", THEME.Red)
	end
end

local function refreshPoseCard()
	local id = poseIdBox.Text
	if id == "" then
		setPoseCard("Sin identificar", "Pega el número de un emote y toca 🔍", THEME.TextSoft)
	elseif idInfoCache[id] then
		renderPoseEntry(idInfoCache[id])
	else
		setPoseCard("Número listo", "Toca 🔍 (o Enter) para identificarlo", THEME.Blue)
	end
end

local function identifyPose(idStr, silent)
	if identifyBusy or idStr == "" then return end
	local cached = idInfoCache[idStr]
	if cached then
		renderPoseEntry(cached)
		return
	end
	identifyBusy = true
	identifyToken += 1
	local myToken = identifyToken
	setPoseCard("Buscando…", "🔎 Identificando…", THEME.Blue)
	task.spawn(function()
		local entry = nil
		pcall(function()
			local info = MarketplaceService:GetProductInfo(tonumber(idStr), Enum.InfoType.Asset)
			local creator = "?"
			if typeof(info.Creator) == "table" then
				creator = tostring(info.Creator.Name or "?")
			elseif typeof(info.Creator) == "string" then
				creator = info.Creator
			end
			entry = { ok = true, name = tostring(info.Name or "Sin nombre"), creator = creator, typeId = tonumber(info.AssetTypeId) or 0 }
		end)
		if not entry then entry = { ok = false } end
		idInfoCache[idStr] = entry
		identifyBusy = false
		if identifyToken == myToken then
			renderPoseEntry(entry)
			if entry.ok then
				if not silent then showToast("🔢 " .. entry.name .. " — lista para aplicar") end
				pcall(function() saveConfigEvent:FireServer("GrabGui_LastPose", idStr) end)
			end
		end
	end)
end

-- Solo dígitos, máx. 20 (tope del servidor); al cambiar, refresca la tarjeta
poseIdBox:GetPropertyChangedSignal("Text"):Connect(function()
	local digits = string.match(poseIdBox.Text, "%d+") or ""
	if #digits > 20 then digits = string.sub(digits, 1, 20) end
	if poseIdBox.Text ~= digits then
		poseIdBox.Text = digits
		return
	end
	refreshPoseCard()
end)

-- Enter o salir del campo: identifica solo (no hace falta tocar el botón)
poseIdBox.FocusLost:Connect(function()
	if poseIdBox.Text ~= "" then identifyPose(poseIdBox.Text, false) end
end)

identifyBtn.MouseButton1Click:Connect(function()
	flashBtn(identifyBtn)
	identifyPose(poseIdBox.Text, false)
end)

-- Envío con los mismos gates de siempre (número presente + solo lobby)
local function firePose(action, arg)
	if poseIdBox.Text == "" then
		showToast("🔢 Pon el número primero")
		return
	end
	if not lobbyActive then
		showToast("🔒 Eso solo se puede en el lobby")
		return
	end
	grabEvent:FireServer(action, arg)
end

poseAllBtn.MouseButton1Click:Connect(function()
	flashBtn(poseAllBtn)
	firePose("PlayAllEmote", { ID = poseIdBox.Text })
end)

poseHandBtn.MouseButton1Click:Connect(function()
	flashBtn(poseHandBtn)
	firePose("PlayEmote", { ID = poseIdBox.Text })
end)

poseLBtn.MouseButton1Click:Connect(function()
	flashBtn(poseLBtn)
	firePose("PlayEmote", { Side = "Left", ID = poseIdBox.Text })
end)

poseRBtn.MouseButton1Click:Connect(function()
	flashBtn(poseRBtn)
	firePose("PlayEmote", { Side = "Right", ID = poseIdBox.Text })
end)

-- Última pose usada, guardada en la nube: rellena y re-identifica al entrar
task.spawn(function()
	local saved = cloudData["GrabGui_LastPose"]
	if saved == nil then return end
	local s = tostring(saved)
	if string.match(s, "^%d+$") and #s <= 20 and poseIdBox.Text == "" then
		poseIdBox.Text = s
		identifyPose(s, true)
	end
end)

-- [V2.2] Control de animaciones: pausa / seguir / stop (restaurar)
createHeader("⏱ CONTROL DE LA ANIMACIÓN (todos)")
local animRow = Instance.new("Frame")
animRow.Size = UDim2.new(0.96, 0, 0, 30)
animRow.BackgroundTransparency = 1
animRow.LayoutOrder = nextOrderNum()
animRow.Parent = contentFrame

local function smallBtn(text, color, posX, parent)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.32, 0, 1, 0)
	b.Position = UDim2.new(posX, 0, 0, 0)
	b.Text = text
	b.BackgroundColor3 = color
	b.AutoButtonColor = false
	b.TextColor3 = THEME.White
	b.Font = Enum.Font.FredokaOne
	b.TextSize = 11
	b.Parent = parent
	corner(b, 8)
	grad(b, lighten(color, 0.18), color, 90)
	strokeOf(b, color:Lerp(Color3.new(0, 0, 0), 0.35), 1.2)
	hoverable(b, color)
	return b
end

local pauseBtn = smallBtn("⏸ PAUSAR", THEME.Orange, 0, animRow)
local resumeBtn = smallBtn("▶ SEGUIR", THEME.Blue, 0.34, animRow)
local stopBtn = smallBtn("⏹ STOP", THEME.Red, 0.68, animRow)

pauseBtn.MouseButton1Click:Connect(function() grabEvent:FireServer("PauseEmote") end)
resumeBtn.MouseButton1Click:Connect(function() grabEvent:FireServer("ResumeEmote") end)
stopBtn.MouseButton1Click:Connect(function() grabEvent:FireServer("StopEmote") end)
-- [V2.2] Leyenda del control (para que no se olvide qué restaura cada cosa)
local controlLegend = Instance.new("TextLabel")
	controlLegend.Size = UDim2.new(0.96, 0, 0, 34)
	controlLegend.BackgroundTransparency = 1
	controlLegend.Text = "⏸ congela la pose · ▶ la sigue · ⏹ restaura su animación. Al liberar o lanzar: velocidad y control devueltos."
	controlLegend.TextColor3 = THEME.TextSoft
	controlLegend.Font = Enum.Font.FredokaOne
	controlLegend.TextSize = 9
	controlLegend.TextWrapped = true
	controlLegend.LayoutOrder = nextOrderNum()
	controlLegend.Parent = contentFrame

-- ============ SECCIÓN ACCIONES (cuadrícula 2×4) ============
createHeader("🎮 ACCIONES")

local actGrid = Instance.new("Frame")
actGrid.Size = UDim2.new(0.96, 0, 0, 0)
actGrid.BackgroundTransparency = 1
actGrid.LayoutOrder = nextOrderNum()
actGrid.Parent = contentFrame

local actLayout = Instance.new("UIGridLayout")
actLayout.CellSize = UDim2.new(0.487, 0, 0, 30)
actLayout.CellPadding = UDim2.new(0.026, 0, 0, 5)
actLayout.SortOrder = Enum.SortOrder.LayoutOrder
actLayout.Parent = actGrid

actLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	actGrid.Size = UDim2.new(0.96, 0, 0, actLayout.AbsoluteContentSize.Y + 4)
end)

local function gridBtn(text, color)
	local btn = Instance.new("TextButton")
	btn.BackgroundColor3 = color
	btn.AutoButtonColor = false
	btn.TextColor3 = THEME.White
	btn.Text = text
	btn.TextSize = 11
	btn.Font = Enum.Font.FredokaOne
	btn.LayoutOrder = nextOrderNum()
	btn.Parent = actGrid
	corner(btn, 9)
	grad(btn, lighten(color, 0.18), color, 90)
	strokeOf(btn, color:Lerp(Color3.new(0, 0, 0), 0.35), 1.2)
	hoverable(btn, color)
	return btn
end

local grabBtn = gridBtn("✋ AGARRAR", THEME.Green) -- [V2.4] antes tecla E
local poseBtn = gridBtn("POSE", THEME.Accent)
local trophyBtn = gridBtn("TROFEO", THEME.Primary)
local miniBtn = gridBtn("MINI", THEME.Blue)
local sideBtn = gridBtn("COSTADO", Color3.fromRGB(150, 100, 205))
local storeBtn = gridBtn("GUARDAR", THEME.Orange)
local throwBtn = gridBtn("LANZAR", THEME.Green)
local releaseBtn = gridBtn("LIBERAR", Color3.fromRGB(135, 125, 135))
local releaseAllBtn = gridBtn("💥 LIBERAR TODO", THEME.Red)

-- [V2.4] AGARRAR: al jugador más cercano a <=8 studs (lo que hacía la E)
grabBtn.MouseButton1Click:Connect(function()
	if not lobbyActive then
		showToast("🔒 Agarrar solo en el lobby")
		return
	end
	local closestPlr = nil
	local shortestDist = 8
	local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if myRoot then
		for _, other in pairs(Players:GetPlayers()) do
			if other ~= player and other.Character then
				local otherRoot = other.Character:FindFirstChild("HumanoidRootPart")
				local otherHum = other.Character:FindFirstChild("Humanoid")
				if otherRoot and otherHum and otherHum.Health > 0 then
					local dist = (otherRoot.Position - myRoot.Position).Magnitude
					if dist < shortestDist then
						closestPlr = other.Character
						shortestDist = dist
					end
				end
			end
		end
	end
	if closestPlr then
		grabEvent:FireServer("Grab", closestPlr)
		isHolding = true
	else
		showToast("🤷 Nadie a menos de 8 studs: acércate más 💝")
	end
end)

poseBtn.MouseButton1Click:Connect(function() grabEvent:FireServer("SwitchPose") end)
trophyBtn.MouseButton1Click:Connect(function() grabEvent:FireServer("ToggleTrophy") end)
miniBtn.MouseButton1Click:Connect(function() grabEvent:FireServer("ToggleMini") end)
sideBtn.MouseButton1Click:Connect(function() grabEvent:FireServer("ToggleSide") end)
storeBtn.MouseButton1Click:Connect(function() grabEvent:FireServer("Store") end)
throwBtn.MouseButton1Click:Connect(function() grabEvent:FireServer("Throw") end)
releaseBtn.MouseButton1Click:Connect(function() grabEvent:FireServer("ReleaseItem") end)
releaseAllBtn.MouseButton1Click:Connect(function() grabEvent:FireServer("ReleaseAll") end)

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, 0, 0, 30)
hint.BackgroundTransparency = 1
hint.Text = "La burbuja 💝 abre y cierra este menú · todo con botones"
hint.TextColor3 = THEME.TextSoft
hint.Font = Enum.Font.FredokaOne
hint.TextSize = 11
hint.LayoutOrder = nextOrderNum()
hint.Parent = contentFrame

-- ============ OVERLAY DE BLOQUEO (solo rondas) ============
local lockOverlay = Instance.new("Frame")
lockOverlay.Name = "LockOverlay"
lockOverlay.Size = UDim2.new(1, -8, 1, -46)
lockOverlay.Position = UDim2.new(0, 4, 0, 42)
lockOverlay.BackgroundColor3 = THEME.Lock
lockOverlay.BackgroundTransparency = 0.25
lockOverlay.BorderSizePixel = 0
lockOverlay.Visible = false
lockOverlay.Active = true -- hunde el input: nada de abajo es clickeable en ronda
lockOverlay.ZIndex = 8
lockOverlay.Parent = mainFrame
corner(lockOverlay, 12)

local lockTitle = Instance.new("TextLabel")
lockTitle.Size = UDim2.new(1, 0, 0, 34)
lockTitle.Position = UDim2.new(0, 0, 0.34, 0)
lockTitle.BackgroundTransparency = 1
lockTitle.Text = "🔒 SOLO EN EL LOBBY"
lockTitle.TextColor3 = THEME.White
lockTitle.Font = Enum.Font.FredokaOne
lockTitle.TextSize = 19
lockTitle.ZIndex = 9
lockTitle.Parent = lockOverlay

local lockSub = Instance.new("TextLabel")
lockSub.Size = UDim2.new(1, -24, 0, 44)
lockSub.Position = UDim2.new(0, 12, 0.34, 40)
lockSub.BackgroundTransparency = 1
lockSub.Text = "Al empezar la ronda se liberan solos\ntodos los trofeos 💝"
lockSub.TextColor3 = Color3.fromRGB(255, 205, 228)
lockSub.Font = Enum.Font.FredokaOne
lockSub.TextSize = 12
lockSub.TextWrapped = true
lockSub.ZIndex = 9
lockSub.Parent = lockOverlay

-- Burbuja 💝: siempre visible en el lobby, abre/cierra el MENÚ (único acceso)
local bubble = Instance.new("TextButton")
bubble.Name = "GuideBubble"
bubble.AnchorPoint = Vector2.new(0.5, 0.5)
bubble.Size = UDim2.new(0, 48, 0, 48)
bubble.Position = UDim2.new(1, -52, 1, -76)
bubble.BackgroundColor3 = THEME.Primary
bubble.AutoButtonColor = false
bubble.Text = "💝"
bubble.TextSize = 20
bubble.Font = Enum.Font.FredokaOne
bubble.TextColor3 = THEME.White
bubble.ZIndex = 20
bubble.Parent = guideGui
corner(bubble, 24)
grad(bubble, lighten(THEME.Primary, 0.25), THEME.PrimaryDk, 90)
strokeOf(bubble, THEME.White, 2, 0.35)

local bubbleScale = Instance.new("UIScale")
bubbleScale.Scale = 1
bubbleScale.Parent = bubble

bubble.MouseEnter:Connect(function()
	TweenService:Create(bubbleScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.15 }):Play()
end)
bubble.MouseLeave:Connect(function()
	TweenService:Create(bubbleScale, TweenInfo.new(0.18), { Scale = 1 }):Play()
end)

-- ============ DRAG (menú y guía, con posición en la nube) ============
local function makeDraggable(handle, frame, attrBase)
	local dragging, dragInput, dragStart, lastPos

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			lastPos = frame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					saveConfigEvent:FireServer(attrBase .. "_X", frame.Position.X.Scale)
					saveConfigEvent:FireServer(attrBase .. "_Y", frame.Position.Y.Scale)
					saveConfigEvent:FireServer(attrBase .. "_X_Off", frame.Position.X.Offset)
					saveConfigEvent:FireServer(attrBase .. "_Y_Off", frame.Position.Y.Offset)
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(lastPos.X.Scale, lastPos.X.Offset + delta.X, lastPos.Y.Scale, lastPos.Y.Offset + delta.Y)
		end
	end)
end

makeDraggable(titleBar, mainFrame, ATTR_POS_X:gsub("_X$", ""))

-- ============ MINIMIZAR (menú) ============
local function applyMinimized()
	contentFrame.Visible = not minimized
	lockOverlay.Visible = (not lobbyActive) and (not minimized)
	lockChip.Visible = not lobbyActive
	for _, def in ipairs(slotDefs) do
		local card = slotLabels[def.Key].Parent
		if card then card.Visible = not minimized end
	end
	toggleBtn.Text = minimized and "+" or "—"
	mainFrame.Size = minimized and UDim2.new(0, 280, 0, 38) or UDim2.new(0, 280, 0, 505)
end
applyMinimized()

toggleBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	saveConfigEvent:FireServer(ATTR_MINIMIZED, minimized)
	applyMinimized()
end)

-- ============ ABRIR / CERRAR MENÚ (con animación) ============
local function setMenuOpen(open)
	menuOpen = open
	if open then
		screenGui.Enabled = true
		menuScale.Scale = 0.85
		TweenService:Create(menuScale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	else
		local t = TweenService:Create(menuScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.85 })
		t:Play()
		t.Completed:Once(function()
			if not menuOpen then screenGui.Enabled = false end
		end)
	end
end

-- [V2.4] La ✕ del título cierra el menú (la burbuja 💝 lo reabre)
closeBtn.MouseButton1Click:Connect(function()
	setMenuOpen(false)
end)

-- ============ ESTADO LOBBY ↔ RONDA (UI) ============
local lastShownLobby = nil
local function updateLobbyUI()
	local isLobby = lobbyActive
	lockOverlay.Visible = (not isLobby) and (not minimized)
	lockChip.Visible = not isLobby
	bubble.Visible = isLobby -- [V2.4] la burbuja es el acceso, siempre en lobby
	if lastShownLobby ~= nil and isLobby ~= lastShownLobby then
		if isLobby then
			showToast("💝 Lobby: ¡trofeos disponibles!")
		else
			showToast("🔒 Ronda: trofeos liberados y en pausa")
		end
	end
	lastShownLobby = isLobby
end

local function setLobbyState(nuevo)
	if nuevo == lobbyActive then return end
	lobbyActive = nuevo
	updateLobbyUI()
end

-- Respaldo local inmediato (los tags «in-game» y gameOver replican solos)
CollectionService:GetInstanceAddedSignal("in-game"):Connect(function()
	task.defer(function() setLobbyState(computeLobbyLocal()) end)
end)
CollectionService:GetInstanceRemovedSignal("in-game"):Connect(function()
	task.defer(function() setLobbyState(computeLobbyLocal()) end)
end)
if gameOverValue then
	gameOverValue:GetPropertyChangedSignal("Value"):Connect(function()
		task.defer(function() setLobbyState(computeLobbyLocal()) end)
	end)
end
lobbyActive = computeLobbyLocal()
updateLobbyUI()

-- [V2.4] Sin teclas: al cargar en lobby el menú se abre solo una vez
-- (así siempre está a la vista; lo cierras con ✕ y lo devuelve la 💝)
if lobbyActive then
	setMenuOpen(true)
end

-- [V2.4] Burbuja: abre/cierra el MENÚ completo (ya no hay guía)
bubble.MouseButton1Click:Connect(function()
	setMenuOpen(not menuOpen)
end)

-- ============ ENVÍO DE ACCIONES (gate solo-lobby) ============
local function sendAction(action, arg)
	if not lobbyActive and action ~= "ReleaseItem" and action ~= "ReleaseAll" then
		showToast("🔒 Eso solo se puede en el lobby")
		return
	end
	grabEvent:FireServer(action, arg)
end

-- [V2.4] SIN TECLAS: el handler de hotkeys (E/C/I/O/M) se eliminó;
-- todo se controla con los botones del menú y la burbuja 💝.
-- Al reaparecer, la mano queda vacía (el servidor libera todo solo).
player.CharacterAdded:Connect(function()
	isHolding = false
end)

-- ============ EVENTOS DEL SERVIDOR ============
grabEvent.OnClientEvent:Connect(function(action, data)
	if action == "Equipped" then
		isHolding = true
	elseif action == "ForceRelease" then
		isHolding = false
	elseif action == "Blocked" then
		showToast("🔒 Eso solo se puede en el lobby")
	elseif action == "NoTargets" then
		showToast("💃 No llevas trofeos puestos ahora mismo")
	elseif action == "RoundState" then
		-- El servidor manda: bloquea/desbloquea la UI según lobby/ronda.
		setLobbyState(data == true)
	elseif action == "Status" and typeof(data) == "table" then
		slotLabels.Hand.Text = data.Hand or "—"
		slotLabels.Left.Text = data.Left or "—"
		slotLabels.Right.Text = data.Right or "—"
	end
end)
