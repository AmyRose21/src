-- [GRAB-V3.1 · S56] Cliente del sistema de trofeos — SOLO LOBBY + CERO TECLAS.
--   · [V3.1 · S56] Funciones rotas de la dueña (con el servidor V2.5):
--       1. GUARDADOS: el juego oculta la mochila de Roblox, así que las cartas de
--          «Guardar» nunca se veían. Ahora hay una lista «Guardados» con un botón
--          por carta: Mano (sacar a la mano), Trofeo (estatua) y Liberar.
--       2. Tarjetas de estado Mano / Minis / Trofeos con TODOS los nombres
--          (hasta 6 minis; antes solo Izq/Der).
--       3. Botones «⇄ Minis» (izquierda <-> derecha) y «⟳ Rotar» para cambiar los
--          minis de lugar.
--       4. Pose por número: Todos / Mano / Minis / Trofeos (y Izq / Der aparte).
--          Las estatuas (trofeos) también reciben las animaciones.
--       5. Aviso «Máximo N minis» cuando el servidor los tiene llenos.
--   · [V3.0 · S55] Rediseño «Void Glass
--   · [V3.0 · S55] Rediseño «Void Glass»: la dueña lo veía «de 2 manos» y con
--     fallos. MISMA conducta de siempre (la burbuja 💝 abajo a la derecha
--     abre/cierra el menú, solo lobby, mismos remotes y claves de la nube),
--     pero construido con el kit de la sesión: panel oscuro, Gotham, título
--     con el rosa de identidad y un único feedback por botón. Arreglos:
--       1. La posición guardada se recorta a la pantalla al cargar y al
--          cambiar la resolución (antes podía quedar fuera de pantalla).
--       2. El aviso «EN RONDA» ya no se monta sobre el título.
--       3. Fuera el velo opaco: ahora hay un aviso de bloqueo y los botones
--          se atenúan (sin disparar); las tarjetas Mano/Izq/Der se ven siempre.
--       4. Las leyendas largas ajustan la línea (ya no se salen del ancho).
--       5. Un solo camino de feedback por botón (el del kit).
--       6. TODAS las acciones pasan por un único emisor con el gate de lobby:
--          el aviso «solo en el lobby» sale al instante y siempre igual.
--       7. Ventana responsiva: ancho clamp(300, 30% de la pantalla, 380) y
--          alto clamp(360, alto-120, 560), recalculados al cambiar la pantalla.
--       8. Identificar poses: gana la última petición; las viejas se ignoran.
--       9. Fuera el estado local «isHolding» (manda el «Status» del servidor).
--      10. Toast abajo a la derecha, sobre la burbuja (ya no choca con el
--          toast del GUIHub).
--     Nuevo: puente GUIHub_Toggle (id «trofeos») para abrir/cerrar desde el hub.
--   · [V2.4] Pedido: "que ya no dependa de teclas, todo se controlará
--     desde el menú grab". Sin teclas: el ÚNICO acceso es la burbuja 💝 y
--     hay ✕ para cerrar. Botón AGARRAR (al más cerca, <=8 studs) y el menú
--     se abre solo al entrar al lobby.
--   · Solo-lobby: durante las rondas el menú se bloquea solo (candado) y
--     las acciones no hacen nada. El servidor empuja «RoundState»; además
--     el cliente lo detecta solo (tags «in-game» + gameOver).
--   · [V2.2] Poses por número: pega el número de cualquier emote/animación
--     del catálogo y el sistema lo identifica solo (nombre, tipo y creador)
--     con MarketplaceService. El último usado se guarda en la nube.
--   · [V2.3] Posición del menú recordada en la nube.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")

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
local ATTR_LAST_POSE = "GrabGui_LastPose"

-- ========================= CONFIG EDITABLE =========================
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

-- ===================== ESTADO LOBBY / RONDA =====================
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

-- ==================== KIT «VOID GLASS» (S55) ====================
-- Copia autocontenida de scripts/gui_kit.luau (mismos nombres) + un extra:
-- setEnabled(btn, on) para atenuar botones bloqueados sin perder el estilo.
local THEME = {
	Bg        = Color3.fromRGB(20, 18, 27),     -- panel background
	BgTrans   = 0.04,                           -- its transparency (slight glass)
	Card      = Color3.fromRGB(31, 28, 41),     -- cards / rows
	CardHover = Color3.fromRGB(44, 40, 60),     -- hover state
	Elevated  = Color3.fromRGB(38, 34, 51),     -- title bar / inputs
	Border    = Color3.fromRGB(74, 68, 100),    -- 1 px borders
	Text      = Color3.fromRGB(243, 240, 250),  -- primary text
	TextSoft  = Color3.fromRGB(169, 163, 191),  -- secondary text
	Accent    = Color3.fromRGB(167, 139, 250),  -- violet (brand)
	Accent2   = Color3.fromRGB(124, 92, 255),   -- violet gradient end
	Pink      = Color3.fromRGB(244, 114, 182),  -- Trophy identity
	Pink2     = Color3.fromRGB(236, 72, 153),
	Green     = Color3.fromRGB(74, 222, 128),
	Yellow    = Color3.fromRGB(251, 191, 36),
	Red       = Color3.fromRGB(251, 113, 133),
	Blue      = Color3.fromRGB(96, 165, 250),
	White     = Color3.fromRGB(255, 255, 255),
	Black     = Color3.fromRGB(0, 0, 0),
}
local FONT_TITLE = Enum.Font.GothamBold
local FONT_BODY = Enum.Font.GothamMedium
local RADIUS_PANEL, RADIUS_CARD, RADIUS_BUTTON = 16, 12, 10

-- create + set properties + parent (properties are applied BEFORE parenting,
-- so nothing renders half-built)
local function new(className, props, parent)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	if parent then inst.Parent = parent end
	return inst
end

local function corner(inst, radius)
	return new("UICorner", { CornerRadius = UDim.new(0, radius or RADIUS_BUTTON) }, inst)
end

local function stroke(inst, color, thickness, transparency)
	return new("UIStroke", {
		Color = color or THEME.Border,
		Thickness = thickness or 1,
		Transparency = transparency or 0.2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, inst)
end

local function gradient(inst, c1, c2, rotation)
	return new("UIGradient", { Color = ColorSequence.new(c1, c2), Rotation = rotation or 90 }, inst)
end

local function padding(inst, left, top, right, bottom)
	return new("UIPadding", {
		PaddingLeft = UDim.new(0, left or 0), PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or 0), PaddingBottom = UDim.new(0, bottom or 0),
	}, inst)
end

local function tween(inst, time, goal, style, direction)
	local t = TweenService:Create(inst, TweenInfo.new(time or 0.15, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local function lighten(c, amount)
	return c:Lerp(THEME.White, amount or 0.12)
end

-- hover / press feedback for any GuiButton. Returns the button.
-- variant: "card" (flat card + border), "primary" (accent gradient, no border),
-- "danger", "success", "warning", "info", "pink" (solid gradients) or "ghost".
local VARIANTS = {
	card    = { fill = THEME.Card,    border = THEME.Border, text = THEME.Text },
	ghost   = { fill = THEME.Bg,       border = THEME.Border, text = THEME.TextSoft },
	primary = { fill = THEME.Accent,   fill2 = THEME.Accent2, text = THEME.White },
	danger  = { fill = Color3.fromRGB(225, 70, 95),  fill2 = THEME.Red,   text = THEME.White },
	success = { fill = Color3.fromRGB(40, 170, 100),  fill2 = THEME.Green, text = THEME.White },
	warning = { fill = Color3.fromRGB(230, 160, 30),  fill2 = THEME.Yellow, text = THEME.White },
	info    = { fill = Color3.fromRGB(60, 130, 220),  fill2 = THEME.Blue,   text = THEME.White },
	pink    = { fill = THEME.Pink2,                   fill2 = THEME.Pink,   text = THEME.White },
}
local BTN_STATE = setmetatable({}, { __mode = "k" }) -- [btn] = estilo vivo de cada botón
local function interactive(btn, variant)
	variant = variant or "card"
	local v = VARIANTS[variant] or VARIANTS.card
	btn.AutoButtonColor = false
	btn.BackgroundColor3 = v.fill
	btn.TextColor3 = v.text
	if v.fill2 then gradient(btn, lighten(v.fill, 0.12), v.fill2, 90) end
	local border = stroke(btn, v.border or THEME.Border, 1, v.fill2 and 1 or 0.25)
	local scale = new("UIScale", { Scale = 1 }, btn)
	local st = { v = v, border = border, scale = scale, enabled = true,
		grad = btn:FindFirstChildWhichIsA("UIGradient") }
	BTN_STATE[btn] = st
	local function over()
		if not st.enabled then return end
		if v.fill2 then
			tween(border, 0.12, { Transparency = 0.35 })
			tween(btn, 0.12, { BackgroundColor3 = lighten(v.fill, 0.06) })
		else
			tween(btn, 0.12, { BackgroundColor3 = THEME.CardHover })
			tween(border, 0.12, { Transparency = 0, Color = THEME.Accent })
		end
		tween(scale, 0.12, { Scale = 1.02 })
	end
	local function out()
		if not st.enabled then return end
		if v.fill2 then
			-- el fondo también vuelve a su color (si no, el aclarado del hover se quedaba)
			tween(btn, 0.2, { BackgroundColor3 = v.fill })
			tween(border, 0.2, { Transparency = 1 })
		else
			tween(btn, 0.2, { BackgroundColor3 = v.fill })
			tween(border, 0.2, { Transparency = 0.25, Color = v.border or THEME.Border })
		end
		tween(scale, 0.2, { Scale = 1 })
	end
	btn.MouseEnter:Connect(over)
	btn.MouseLeave:Connect(out)
	btn.MouseButton1Down:Connect(function() if st.enabled then tween(scale, 0.06, { Scale = 0.96 }) end end)
	btn.MouseButton1Up:Connect(function() if st.enabled then tween(scale, 0.08, { Scale = 1.02 }) end end)
	btn.SelectionImageObject = nil
	return btn
end

-- [extra del script] Atenuar (false) o restaurar (true) un botón del kit.
-- Atenuado no responde al hover; el gate de acciones es sendAction().
local function setEnabled(btn, enabled)
	local st = BTN_STATE[btn]
	if not st then return end
	st.enabled = enabled
	local function apply()
		local v = st.v
		if st.grad then st.grad.Enabled = enabled end
		if enabled then
			btn.BackgroundColor3 = v.fill
			btn.TextColor3 = v.text
			st.border.Color = v.border or THEME.Border
			st.border.Transparency = v.fill2 and 1 or 0.25
		else
			btn.BackgroundColor3 = THEME.Bg
			btn.TextColor3 = THEME.TextSoft
			st.border.Color = THEME.Border
			st.border.Transparency = 0.35
		end
		st.scale.Scale = 1
	end
	apply()
	-- un hover a medias podría terminar encima: re-aplicar cuando acabe
	task.delay(0.25, function()
		if st.enabled == enabled then apply() end
	end)
end

-- a full button: new(...) + corner + interactive
local function button(parent, props, variant)
	props = props or {}
	props.Font = props.Font or FONT_TITLE
	props.TextSize = props.TextSize or 13
	props.BorderSizePixel = 0
	props.ZIndex = props.ZIndex or 2
	local radius = props.Radius -- solo para la esquina: no es propiedad del botón
	props.Radius = nil
	local btn = new("TextButton", props, parent)
	corner(btn, radius or RADIUS_BUTTON)
	return interactive(btn, variant)
end

-- round 28x28 window control (minimise / close)
local function iconButton(parent, glyph, order)
	local btn = button(parent, {
		Name = "Ctl_" .. glyph,
		Size = UDim2.new(0, 28, 0, 28),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(order or 0) * 32 - 8, 0.5, 0),
		Text = glyph,
		TextSize = 14,
		Font = FONT_TITLE,
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, "ghost")
	btn.BackgroundTransparency = 1
	return btn
end

-- section header: small uppercase label + thin divider. Returns the holder.
local function section(parent, title, order)
	local holder = new("Frame", {
		Name = "Section_" .. title,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		LayoutOrder = order,
	}, parent)
	new("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.new(0, 0, 0, 0),
		Font = FONT_TITLE,
		Text = string.upper(title),
		TextSize = 11,
		TextColor3 = THEME.TextSoft,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
	}, holder)
	new("Frame", {
		Name = "Rule",
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -5),
		BackgroundColor3 = THEME.Border,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, holder)
	return holder
end

-- toast pill. Returns show(message).
-- [V3.0] Abajo a la derecha, sobre la burbuja (AnchorPoint 1,1), para no
-- chocar con el toast del GUIHub (abajo al centro).
local function toast(gui)
	local frame = new("Frame", {
		Name = "Toast",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -80),
		Size = UDim2.new(0, 320, 0, 36),
		BackgroundColor3 = THEME.Elevated,
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 50,
	}, gui)
	corner(frame, 18)
	local border = stroke(frame, THEME.Pink, 1, 1)
	new("Frame", {
		Name = "Dot",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.new(0, 8, 0, 8),
		BackgroundColor3 = THEME.Pink,
		BorderSizePixel = 0,
		ZIndex = 51,
	}, frame)
	local label = new("TextLabel", {
		Name = "Text",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 28, 0, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Font = FONT_BODY,
		Text = "",
		TextSize = 13,
		TextColor3 = THEME.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 51,
	}, frame)
	local token = 0
	local function show(message)
		token += 1
		local mine = token
		label.Text = tostring(message)
		-- ancho responsivo: nunca más ancho que la pantalla
		frame.Size = UDim2.new(0, math.min(320, math.max(180, gui.AbsoluteSize.X - 32)), 0, 36)
		frame.Visible = true
		frame.BackgroundTransparency = 1
		border.Transparency = 1
		tween(frame, 0.18, { BackgroundTransparency = 0.04 })
		tween(border, 0.18, { Transparency = 0.3 })
		task.delay(2.2, function()
			if token ~= mine then return end
			local t = tween(frame, 0.3, { BackgroundTransparency = 1 })
			tween(border, 0.3, { Transparency = 1 })
			t.Completed:Once(function()
				if token == mine then frame.Visible = false end
			end)
		end)
	end
	return show
end

-- keep a frame fully inside the ScreenGui viewport
local function clampToScreen(frame, gui, margin)
	margin = margin or 8
	local vp = gui.AbsoluteSize
	local pos = frame.Position
	local size = frame.AbsoluteSize
	local x = math.clamp(pos.X.Offset, margin, math.max(margin, vp.X - size.X - margin))
	local y = math.clamp(pos.Y.Offset, margin, math.max(margin, vp.Y - size.Y - margin))
	frame.Position = UDim2.new(0, x, 0, y)
end

-- drag by a handle, clamped on release and on viewport changes.
-- onSave(x, y) is called when the drag ends (cloud persistence).
local function makeDraggable(handle, frame, gui, onSave)
	local dragging, dragStart, startPos = false, nil, nil
	handle.Active = true
	handle.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end)
	handle.InputEnded:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if not dragging then return end
		dragging = false
		clampToScreen(frame, gui)
		if onSave then onSave(frame.Position.X.Offset, frame.Position.Y.Offset) end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(0, startPos.X.Offset + delta.X, 0, startPos.Y.Offset + delta.Y)
	end)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		clampToScreen(frame, gui)
	end)
end

-- open / close animation of a window (scale + fade). Returns set(open, instant)
local function windowAnimator(frame, scale)
	local open = false
	local function set(isOpen, instant)
		if isOpen == open and not instant then return end
		open = isOpen
		if isOpen then
			frame.Visible = true
			if instant then
				scale.Scale = 1
				frame.BackgroundTransparency = THEME.BgTrans
				return
			end
			scale.Scale = 0.9
			frame.BackgroundTransparency = 1
			tween(scale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			tween(frame, 0.16, { BackgroundTransparency = THEME.BgTrans })
		else
			tween(scale, 0.14, { Scale = 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			local t = tween(frame, 0.14, { BackgroundTransparency = 1 })
			t.Completed:Once(function()
				if not open then frame.Visible = false end
			end)
		end
	end
	return set
end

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
screenGui.Enabled = false
screenGui.Parent = playerGui

-- GUI siempre activa: burbuja 💝 + avisos (toasts)
local guideGui = Instance.new("ScreenGui")
guideGui.Name = "GrabGuideGui"
guideGui.ResetOnSpawn = false
guideGui.DisplayOrder = 50
guideGui.Parent = playerGui

-- ============================ ESTADO ============================
local minimized = cloudData[ATTR_MINIMIZED] == true
local menuOpen = false

local showToast = toast(guideGui)

-- ============ ENVÍO DE ACCIONES (ÚNICO emisor con gate solo-lobby) ============
-- [V3.0] TODAS las acciones del menú salen por aquí. En ronda no se dispara
-- nada (salvo liberar, que es la válvula de escape) y el aviso sale al
-- instante; el servidor además responde «Blocked» con el mismo aviso.
local LOCK_MSG = "🔒 Eso solo se puede en el lobby"
local ALWAYS_ALLOWED = { ReleaseItem = true, ReleaseAll = true }

local function requireLobby()
	if lobbyActive then return true end
	showToast(LOCK_MSG)
	return false
end

local function sendAction(action, arg)
	if not ALWAYS_ALLOWED[action] and not requireLobby() then
		return false
	end
	grabEvent:FireServer(action, arg)
	return true
end

-- ======================= BURBUJA 💝 =======================
-- Es el acceso al menú (no hay teclas): vive abajo a la derecha. Toc = menú.
-- En ronda cambia al candado, pero sigue abriendo: así «Liberar» siempre
-- está al alcance aunque el menú estuviera cerrado.
local bubble = button(guideGui, {
	Name = "GuideBubble", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -44, 1, -40),
	Size = UDim2.new(0, 48, 0, 48), Text = "💝", TextSize = 20, Font = FONT_BODY, Radius = 24, ZIndex = 20,
}, "pink")

-- ======================= VENTANA PRINCIPAL =======================
local LEFT = Enum.TextXAlignment.Left
local PAD, BAR, GAP = 12, 4, 6     -- margen interior, scrollbar, hueco entre botones
local TITLE_H = 40                 -- barra de título
local SLOTS_Y, SLOTS_H = 48, 40    -- tarjetas Mano / Izq / Der
local CONTENT_Y = SLOTS_Y + SLOTS_H + PAD

local nextOrder = 0
local function nextOrderNum()
	nextOrder += 1
	return nextOrder
end

-- TextLabel sin fondo con los valores por defecto del kit
local function text(parent, props)
	props.BackgroundTransparency = 1
	props.Font = props.Font or FONT_BODY
	props.TextSize = props.TextSize or 12
	props.TextColor3 = props.TextColor3 or THEME.Text
	props.ZIndex = props.ZIndex or 3
	return new("TextLabel", props, parent)
end

local mainFrame = new("Frame", { Name = "MainFrame", Size = UDim2.fromOffset(340, 500), BackgroundColor3 = THEME.Bg,
	BackgroundTransparency = THEME.BgTrans, BorderSizePixel = 0, ZIndex = 1 }, screenGui)
corner(mainFrame, RADIUS_PANEL)
stroke(mainFrame, THEME.Border, 1, 0.1)
local menuScale = new("UIScale", { Scale = 1 }, mainFrame)
local animateWindow = windowAnimator(mainFrame, menuScale)

-- Barra de título: 💝 + título en rosa de identidad + controles a la derecha
local titleBar = new("Frame", { Name = "TitleBar", Size = UDim2.new(1, 0, 0, TITLE_H), BackgroundColor3 = THEME.Elevated,
	BorderSizePixel = 0, ZIndex = 2 }, mainFrame)
corner(titleBar, RADIUS_PANEL)
text(titleBar, { Name = "Icon", Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(0, 22, 1, 0), Text = "💝", TextSize = 15 })
local titleLabel = text(titleBar, { Name = "Title", Position = UDim2.new(0, 38, 0, 0), Size = UDim2.new(1, -38 - 76, 1, 0),
	Text = "TROPHY CONTROL", TextSize = 14, Font = FONT_TITLE, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
gradient(titleLabel, THEME.Pink, THEME.Pink2, 90)
local minimizeBtn = iconButton(titleBar, "—", 0)
local closeBtn = iconButton(titleBar, "✕", 1)

-- [ESTADO EN VIVO] 3 tarjetas: Mano / Minis (todos) / Trofeos (estatuas) [V3.1]
local SLOT_DEFS = { { Key = "Hand", Caption = "MANO" }, { Key = "Minis", Caption = "MINIS" }, { Key = "Trophies", Caption = "TROFEOS" } }
local slotsRow = new("Frame", { Name = "Slots", Position = UDim2.new(0, PAD, 0, SLOTS_Y), Size = UDim2.new(1, -2 * PAD, 0, SLOTS_H),
	BackgroundTransparency = 1, ZIndex = 2 }, mainFrame)
local slotLabels = {}
for i, def in ipairs(SLOT_DEFS) do
	local card = new("Frame", { Name = "Slot_" .. def.Key, Position = UDim2.new((i - 1) * 0.34, 0, 0, 0),
		Size = UDim2.new(0.32, 0, 1, 0), BackgroundColor3 = THEME.Card, BorderSizePixel = 0, ZIndex = 2 }, slotsRow)
	corner(card, RADIUS_CARD)
	stroke(card, THEME.Border, 1, 0.25)
	text(card, { Name = "Caption", Position = UDim2.new(0, 8, 0, 4), Size = UDim2.new(1, -16, 0, 12), Text = def.Caption,
		TextSize = 9, Font = FONT_TITLE, TextColor3 = THEME.TextSoft, TextXAlignment = LEFT })
	slotLabels[def.Key] = text(card, { Name = "Value", Position = UDim2.new(0, 8, 0, 17), Size = UDim2.new(1, -16, 0, 18),
		Text = "—", TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
end

-- Contenido con scroll (lista vertical)
local content = new("ScrollingFrame", { Name = "Content", Position = UDim2.new(0, PAD, 0, CONTENT_Y),
	Size = UDim2.new(1, -2 * PAD, 1, -CONTENT_Y - PAD), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = BAR, ScrollBarImageColor3 = THEME.Pink, ScrollBarImageTransparency = 0.3,
	ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(), ZIndex = 2 }, mainFrame)
local contentList = new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Left }, content)
contentList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	content.CanvasSize = UDim2.new(0, 0, 0, contentList.AbsoluteContentSize.Y)
end)

-- ============ HELPERS DE CONSTRUCCIÓN ============
local function addSection(title)
	return section(content, title, nextOrderNum())
end

-- [V3.0] Leyenda con ajuste de línea (TextWrapped + alto automático). El
-- truncado «AtEnd» solo actúa si el alto no alcanzara (con alto automático
-- nunca ocurre): así el texto nunca se sale del ancho.
local function legend(textStr)
	return text(content, { Name = "Legend", Size = UDim2.new(1, 0, 0, 44), AutomaticSize = Enum.AutomaticSize.Y,
		Text = textStr, TextSize = 11, TextColor3 = THEME.TextSoft, TextWrapped = true, TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd, TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = nextOrderNum(), ZIndex = 2 })
end

-- fila horizontal de botones separados 6 px (cierra exacto en cualquier ancho)
local function row(height)
	local holder = new("Frame", { Name = "Row", Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1,
		LayoutOrder = nextOrderNum(), ZIndex = 2 }, content)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, GAP),
		SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, holder)
	return holder
end

local function rowButton(holder, textStr, variant, n, orderNum, size)
	return button(holder, { Size = UDim2.new(1 / n, -GAP * (n - 1) / n, 1, 0), Text = textStr,
		LayoutOrder = orderNum, TextSize = size or 12 }, variant)
end

-- rejilla de `cols` columnas; el ancho de celda se recalcula al redimensionar
local grids = {}
local function gridHolder(cols, cellH, gap)
	local holder = new("Frame", { Name = "Grid", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, LayoutOrder = nextOrderNum(), ZIndex = 2 }, content)
	local grid = new("UIGridLayout", { CellSize = UDim2.new(0, 80, 0, cellH), CellPadding = UDim2.new(0, gap, 0, gap),
		SortOrder = Enum.SortOrder.LayoutOrder }, holder)
	table.insert(grids, { grid = grid, cols = cols, gap = gap, h = cellH })
	return holder
end

local function layoutGrids(listW)
	for _, g in ipairs(grids) do
		g.grid.CellSize = UDim2.new(0, math.floor((listW - g.gap * (g.cols - 1)) / g.cols), 0, g.h)
	end
end

local function gridButton(holder, textStr, variant, orderNum, size)
	return button(holder, { Text = textStr, LayoutOrder = orderNum, TextSize = size or 12 }, variant)
end

-- Botones que se atenúan durante una ronda (todo salvo liberar)
local gatedButtons = {}

-- ============ AVISO DE BLOQUEO (solo rondas) ============
-- [V3.0] Reemplaza al velo opaco: no tapa las tarjetas de estado.
local lockBanner = new("Frame", { Name = "LockBanner", Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = THEME.Yellow,
	BackgroundTransparency = 0.86, BorderSizePixel = 0, Visible = false, LayoutOrder = nextOrderNum(), ZIndex = 2 }, content)
corner(lockBanner, RADIUS_CARD)
stroke(lockBanner, THEME.Yellow, 1, 0.4)
padding(lockBanner, 12, 0, 12, 0)
text(lockBanner, { Name = "Text", Size = UDim2.new(1, 0, 1, 0), TextSize = 12, Font = FONT_TITLE, TextWrapped = true,
	TextColor3 = THEME.Yellow, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
	Text = "🔒 En ronda solo «Liberar» y «Liberar todo» funcionan." })

-- ============ SECCIÓN EMOJIS (flotan sobre los trofeos) ============
addSection("Emojis flotantes")

local emojiHolder = gridHolder(6, 34, GAP)
for i, emoji in ipairs(EMOJIS) do
	local btn = gridButton(emojiHolder, emoji, "card", i, 18)
	btn.TextColor3 = THEME.Text
	table.insert(gatedButtons, btn)
	btn.MouseButton1Click:Connect(function()
		sendAction("ShowEmoji", emoji)
	end)
end

local emojiClear = button(content, {
	Name = "ClearEmojis",
	Size = UDim2.new(1, 0, 0, 30),
	Text = "Quitar emojis",
	LayoutOrder = nextOrderNum(),
}, "card")
table.insert(gatedButtons, emojiClear)
emojiClear.MouseButton1Click:Connect(function()
	sendAction("ClearEmoji")
end)

-- ============ SECCIÓN EMOTES / BAILES ============
addSection("Bailes presets (todos a la vez)")

local presetHolder = gridHolder(2, 30, GAP)
for i, preset in ipairs(EMOTE_PRESETS) do
	local btn = gridButton(presetHolder, "▶ " .. preset.Name, "pink", i, 12)
	table.insert(gatedButtons, btn)
	btn.MouseButton1Click:Connect(function()
		sendAction("PlayAllEmote", { ID = preset.ID })
	end)
end

-- ============ SECCIÓN POSE POR NÚMERO (catálogo) ============
-- Pega el número de cualquier emote/animación del catálogo (ej: 81773345255689
-- es "Baddies Pic"). El sistema lo identifica solo: nombre, tipo y creador.
-- Luego lo aplicas a TODOS, a la MANO o a un hombro (izq./der.). La pausa,
-- seguir y stop de abajo también sirven para estas poses.
addSection("Pose por número (catálogo)")

local idInfoCache = {}   -- [id] = { ok, name, creator, typeId }
local identifyToken = 0  -- [V3.0] la última petición gana; las viejas se ignoran

local poseRow = row(32)
local poseIdBox = new("TextBox", { Name = "PoseId", Size = UDim2.new(1, -110, 1, 0), PlaceholderText = "Número del catálogo",
	Text = "", BackgroundColor3 = THEME.Elevated, TextColor3 = THEME.Text, PlaceholderColor3 = THEME.TextSoft,
	Font = FONT_BODY, TextSize = 12, ClearTextOnFocus = false, LayoutOrder = 1, ZIndex = 2 }, poseRow)
corner(poseIdBox, RADIUS_BUTTON)
stroke(poseIdBox, THEME.Border, 1, 0.2)

local identifyBtn = button(poseRow, {
	Name = "Identify",
	Size = UDim2.new(0, 104, 1, 0),
	Text = "Identificar",
	LayoutOrder = 2,
	TextSize = 12,
}, "primary")

-- Tarjeta de identificación (nombre + tipo/creador + lucecita de estado)
local poseCard = new("Frame", { Name = "PoseCard", Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = THEME.Card,
	BorderSizePixel = 0, LayoutOrder = nextOrderNum(), ZIndex = 2 }, content)
corner(poseCard, RADIUS_CARD)
stroke(poseCard, THEME.Border, 1, 0.25)

local poseDot = text(poseCard, { Name = "Dot", Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(0, 14, 1, 0),
	Text = "●", TextColor3 = THEME.TextSoft })

local poseName = text(poseCard, { Name = "Name", Position = UDim2.new(0, 28, 0, 6), Size = UDim2.new(1, -40, 0, 16),
	Text = "Sin identificar", Font = FONT_TITLE, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })

local poseSub = text(poseCard, { Name = "Sub", Position = UDim2.new(0, 28, 0, 24), Size = UDim2.new(1, -40, 0, 14),
	Text = "Pega el número de un emote y toca Identificar", TextSize = 11, TextColor3 = THEME.TextSoft,
	TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })

-- Fila de aplicación: TODOS / MANO / MINIS / TROFEOS  y aparte hombro izq / der [V3.1]
local poseApplyRow = row(30)
local poseAllBtn  = rowButton(poseApplyRow, "Todos", "success", 4, 1, 12)
local poseHandBtn = rowButton(poseApplyRow, "Mano", "success", 4, 2, 12)
local poseMinisBtn = rowButton(poseApplyRow, "Minis", "info", 4, 3, 12)
local poseTrophiesBtn = rowButton(poseApplyRow, "Trofeos", "pink", 4, 4, 12)
local poseApplyRow2 = row(26)
local poseLBtn    = rowButton(poseApplyRow2, "Solo hombro izq.", "info", 2, 3, 11)
local poseRBtn    = rowButton(poseApplyRow2, "Solo hombro der.", "info", 2, 4, 11)

local function setPoseCard(name, sub, dotColor)
	poseName.Text = name
	poseSub.Text = sub
	poseDot.TextColor3 = dotColor or THEME.TextSoft
end

local function renderPoseEntry(entry)
	if not entry.ok then
		setPoseCard("No encontrado", "Ese número no está en el catálogo", THEME.Red)
		return
	end
	local typeId = tonumber(entry.typeId) or 0
	local known = typeId == 61 or typeId == 24
	local typeName = typeId == 61 and "EMOTE" or typeId == 24 and "ANIMACIÓN" or ("TIPO " .. tostring(typeId))
	local sub = typeName .. " · por " .. entry.creator .. (known and "" or " · puede no funcionar")
	setPoseCard(entry.name, sub, known and THEME.Green or THEME.Yellow)
end

local function refreshPoseCard()
	local id = poseIdBox.Text
	if id == "" then
		setPoseCard("Sin identificar", "Pega el número de un emote y toca Identificar", THEME.TextSoft)
	elseif idInfoCache[id] then
		renderPoseEntry(idInfoCache[id])
	else
		setPoseCard("Número listo", "Toca Identificar (o Enter) para identificarlo", THEME.Blue)
	end
end

local function fetchEntry(idStr)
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
	return entry or { ok = false }
end

-- [V3.0] Sin bandera global de «ocupado»: cada petición lleva su token y
-- solo la última pinta la tarjeta, avisa y guarda. Así una identificación
-- lenta vieja nunca pisa una nueva.
local function identifyPose(idStr, silent)
	if idStr == "" then return end
	local cached = idInfoCache[idStr]
	if cached then
		renderPoseEntry(cached)
		return
	end
	identifyToken += 1
	local myToken = identifyToken
	setPoseCard("Buscando…", "Consultando el catálogo…", THEME.Blue)
	task.spawn(function()
		local entry = fetchEntry(idStr)
		idInfoCache[idStr] = entry
		if identifyToken ~= myToken then return end -- petición vieja: ignorada
		renderPoseEntry(entry)
		if entry.ok then
			if not silent then showToast("🔢 " .. entry.name .. " — lista para aplicar") end
			pcall(function() saveConfigEvent:FireServer(ATTR_LAST_POSE, idStr) end)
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
	identifyPose(poseIdBox.Text, false)
end)

-- Gate de lobby primero (aviso inmediato) y luego el número presente
local function firePose(action, arg)
	if not requireLobby() then return end
	if poseIdBox.Text == "" then
		showToast("🔢 Pon el número de la pose primero")
		return
	end
	sendAction(action, arg)
end

for _, b in ipairs({ poseAllBtn, poseHandBtn, poseLBtn, poseRBtn, poseMinisBtn, poseTrophiesBtn }) do
	table.insert(gatedButtons, b)
end
-- aplica el número de la caja: a todos, a la mano, a los minis, a los trofeos o a un hombro
local function onPose(btn, action, side)
	btn.MouseButton1Click:Connect(function()
		local payload = { ID = poseIdBox.Text }
		if side then payload.Side = side end
		firePose(action, payload)
	end)
end
onPose(poseAllBtn, "PlayAllEmote")
onPose(poseHandBtn, "PlayEmote")
onPose(poseLBtn, "PlayEmote", "Left")
onPose(poseRBtn, "PlayEmote", "Right")
onPose(poseMinisBtn, "PlayEmote", "Minis") -- [V3.1] todos los minis
onPose(poseTrophiesBtn, "PlayEmote", "Trophies") -- [V3.1] las estatuas

-- Última pose usada, guardada en la nube: rellena y re-identifica al entrar
task.spawn(function()
	local saved = cloudData[ATTR_LAST_POSE]
	if saved == nil then return end
	local s = tostring(saved)
	if string.match(s, "^%d+$") and #s <= 20 and poseIdBox.Text == "" then
		poseIdBox.Text = s
		identifyPose(s, true)
	end
end)

-- ============ CONTROL DE LA ANIMACIÓN (todos) ============
addSection("Control de la animación (todos)")

local animRow = row(30)
local pauseBtn  = rowButton(animRow, "Pausar", "warning", 3, 1, 12)
local resumeBtn = rowButton(animRow, "Seguir", "info", 3, 2, 12)
local stopBtn   = rowButton(animRow, "Stop", "danger", 3, 3, 12)
for _, b in ipairs({ pauseBtn, resumeBtn, stopBtn }) do
	table.insert(gatedButtons, b)
end
pauseBtn.MouseButton1Click:Connect(function() sendAction("PauseEmote") end)
resumeBtn.MouseButton1Click:Connect(function() sendAction("ResumeEmote") end)
stopBtn.MouseButton1Click:Connect(function() sendAction("StopEmote") end)
legend("Pausar congela la pose, Seguir la reanuda y Stop restaura su animación. Al liberar o lanzar todo vuelve a la normalidad.")

-- ============ SECCIÓN ACCIONES (cuadrícula 3×3) ============
addSection("Acciones")

local actHolder = gridHolder(3, 34, GAP)
local function actionBtn(text, variant, orderNum, action)
	local btn = gridButton(actHolder, text, variant, orderNum, 11)
	if not ALWAYS_ALLOWED[action] then
		table.insert(gatedButtons, btn)
	end
	btn.MouseButton1Click:Connect(function()
		sendAction(action)
	end)
	return btn
end

-- AGARRAR: al jugador vivo más cercano a <=8 studs (lo que hacía la tecla E)
local GRAB_RANGE = 8
local function findNearestTarget()
	local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not myRoot then return nil end
	local closest, shortest = nil, GRAB_RANGE
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and other.Character then
			local otherRoot = other.Character:FindFirstChild("HumanoidRootPart")
			local otherHum = other.Character:FindFirstChild("Humanoid")
			if otherRoot and otherHum and otherHum.Health > 0 then
				local dist = (otherRoot.Position - myRoot.Position).Magnitude
				if dist < shortest then
					closest, shortest = other.Character, dist
				end
			end
		end
	end
	return closest
end

local grabBtn = gridButton(actHolder, "Agarrar", "success", 1, 11)
table.insert(gatedButtons, grabBtn)
grabBtn.MouseButton1Click:Connect(function()
	if not requireLobby() then return end
	local target = findNearestTarget()
	if target then
		sendAction("Grab", target)
	else
		showToast("🤷 Nadie a menos de 8 studs de ti")
	end
end)

actionBtn("Pose", "primary", 2, "SwitchPose")
actionBtn("Trofeo", "pink", 3, "ToggleTrophy")
actionBtn("Mini", "info", 4, "ToggleMini")
actionBtn("⇄ Minis", "info", 5, "SwapMinis") -- [V3.1] izquierda <-> derecha
actionBtn("⟳ Rotar", "info", 6, "RotateMinis") -- [V3.1] el último pasa a ser el primero
actionBtn("Costado", "primary", 7, "ToggleSide")
actionBtn("Guardar", "warning", 8, "Store")
actionBtn("Lanzar", "success", 9, "Throw")
actionBtn("Liberar", "card", 10, "ReleaseItem")
actionBtn("Liberar todo", "danger", 11, "ReleaseAll")

legend("La burbuja abre y cierra este menú. Todo se controla con botones: no hay teclas. Mini = el de la mano pasa a mini; sin nada en la mano, el último mini vuelve a la mano.")

-- ============ GUARDADOS (cartas) [V3.1 · S56] ============
-- «Guardar» crea una carta (Tool) en la mochila, pero este juego OCULTA la
-- mochila de Roblox (default.luau) y por eso las cartas jamás aparecían. Esta
-- lista es su sustituto: Mano / Trofeo / Liberar por cada guardado.
addSection("Guardados (cartas)")

local cardsHolder = new("Frame", { Name = "Cards", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1, LayoutOrder = nextOrderNum(), ZIndex = 2 }, content)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, cardsHolder)
local cardsEmpty = text(cardsHolder, { Name = "Empty", Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 1,
	Text = "Nada guardado: agarra a alguien y pulsa «Guardar».", TextSize = 11, TextColor3 = THEME.TextSoft,
	TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
local cardButtons = {} -- botones de cartas (se atenúan en ronda)
local renderedCards = {}

local function localCardNames()
	local out = {}
	local backpack = player:FindFirstChild("Backpack")
	if backpack then
		for _, item in ipairs(backpack:GetChildren()) do
			local name = string.match(item.Name, "^Card: (.+)$")
			if name then table.insert(out, name) end
		end
	end
	table.sort(out)
	return out
end

-- redibuja la lista con los nombres dados (del «Status» del servidor o de la mochila local)
local function renderCards(names)
	local key = table.concat(names or {}, "\n")
	if renderedCards[key] then return end
	renderedCards = { [key] = true }
	for _, child in ipairs(cardsHolder:GetChildren()) do
		if child ~= cardsEmpty and not child:IsA("UIListLayout") then child:Destroy() end -- el layout se queda
	end
	-- los botones viejos ya no existen: quitarlos de las listas (atenuados y cartas)
	for i = #gatedButtons, 1, -1 do
		if not gatedButtons[i].Parent then table.remove(gatedButtons, i) end
	end
	for i = #cardButtons, 1, -1 do
		if not cardButtons[i].Parent then table.remove(cardButtons, i) end
	end
	names = names or {}
	cardsEmpty.Visible = (#names == 0)
	for i, name in ipairs(names) do
		local cardRow = new("Frame", { Name = "CardRow", Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = THEME.Card,
			BorderSizePixel = 0, LayoutOrder = i + 1, ZIndex = 2 }, cardsHolder)
		corner(cardRow, RADIUS_CARD)
		stroke(cardRow, THEME.Border, 1, 0.25)
		text(cardRow, { Name = "Name", Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(0.42, -10, 1, 0),
			Text = "🃏 " .. name, TextSize = 12, Font = FONT_TITLE, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd })
		local function cardAction(label, order, variant, action)
			local btn = button(cardRow, { Name = "Card_" .. action, AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -(order - 1) * 62 - 6, 0.5, 0), Size = UDim2.new(0, 58, 0, 20),
				Text = label, TextSize = 11, ZIndex = 3 }, variant)
			table.insert(cardButtons, btn)
			table.insert(gatedButtons, btn)
			btn.MouseButton1Click:Connect(function()
				sendAction(action, { Name = name })
			end)
			return btn
		end
		cardAction("Trofeo", 1, "pink", "SummonTrophy")
		cardAction("Mano", 2, "success", "EquipCard")
		cardAction("Liberar", 3, "ghost", "ReleaseCard")
	end
	-- en ronda los nuevos botones nacen atenuados
	if not lobbyActive then
		for _, btn in ipairs(cardButtons) do setEnabled(btn, false) end
	end
end
renderCards({})

-- respaldo local: la mochila del propio jugador replica sus cambios
task.spawn(function()
	local backpack = player:WaitForChild("Backpack", 10)
	if not backpack then return end
	local function refresh() renderCards(localCardNames()) end
	backpack.ChildAdded:Connect(function() task.defer(refresh) end)
	backpack.ChildRemoved:Connect(function() task.defer(refresh) end)
	refresh()
end)

-- ============ TAMAÑO RESPONSIVO + POSICIÓN (nube) ============
-- [V3.0] Ancho clamp(300, 30% de la pantalla, 380) y alto clamp(360,
-- alto-120, 560); recalculado al cambiar la pantalla.
local MARGIN = 8
local hasSavedPos = (cloudData[ATTR_POS_X] ~= nil or cloudData[ATTR_POS_Y] ~= nil
	or cloudData[ATTR_POS_X .. "_Off"] ~= nil or cloudData[ATTR_POS_Y .. "_Off"] ~= nil)

-- Recorte con el tamaño recién calculado (en el motor AbsoluteSize se
-- actualiza un frame después de cambiar Size; así no depende de eso).
local function clampWindow(w, h)
	local vp = guideGui.AbsoluteSize
	local pos = mainFrame.Position
	local x = math.clamp(pos.X.Offset, MARGIN, math.max(MARGIN, vp.X - w - MARGIN))
	local y = math.clamp(pos.Y.Offset, MARGIN, math.max(MARGIN, vp.Y - h - MARGIN))
	mainFrame.Position = UDim2.fromOffset(x, y)
end

local function applyWindowSize()
	local vp = guideGui.AbsoluteSize
	local w = math.clamp(vp.X * 0.3, 300, 380)
	local h = math.clamp(vp.Y - 120, 360, 560)
	layoutGrids(w - 2 * PAD - BAR)
	mainFrame.Size = minimized and UDim2.fromOffset(w, TITLE_H) or UDim2.fromOffset(w, h)
	if not hasSavedPos then
		mainFrame.Position = UDim2.fromOffset(math.floor((vp.X - w) / 2), math.floor((vp.Y - h) / 2)) -- centrada
	end
	clampWindow(w, h)
end

-- La posición guardada (escala + offset, como la guardaba V2) pasa a píxeles;
-- applyWindowSize la recorta dentro de la pantalla.
if hasSavedPos then
	local vp = guideGui.AbsoluteSize
	local sx, sy = tonumber(cloudData[ATTR_POS_X]) or 0, tonumber(cloudData[ATTR_POS_Y]) or 0
	local ox, oy = tonumber(cloudData[ATTR_POS_X .. "_Off"]) or 0, tonumber(cloudData[ATTR_POS_Y .. "_Off"]) or 0
	mainFrame.Position = UDim2.fromOffset(sx * vp.X + ox, sy * vp.Y + oy)
end

local function savePosition(x, y)
	pcall(function()
		saveConfigEvent:FireServer(ATTR_POS_X, 0)
		saveConfigEvent:FireServer(ATTR_POS_Y, 0)
		saveConfigEvent:FireServer(ATTR_POS_X .. "_Off", x)
		saveConfigEvent:FireServer(ATTR_POS_Y .. "_Off", y)
	end)
end

-- ============ DRAG (menú, con posición en la nube) ============
makeDraggable(titleBar, mainFrame, guideGui, function(x, y)
	hasSavedPos = true
	savePosition(x, y)
end)
guideGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyWindowSize)

applyWindowSize()

-- ============ MINIMIZAR (menú) ============
local function applyMinimized()
	slotsRow.Visible = not minimized
	content.Visible = not minimized
	minimizeBtn.Text = minimized and "+" or "—"
	applyWindowSize()
end
applyMinimized()

minimizeBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	pcall(function() saveConfigEvent:FireServer(ATTR_MINIMIZED, minimized) end)
	applyMinimized()
end)

-- ============ ABRIR / CERRAR MENÚ (con animación) ============
-- [S55] avisa al hub («trofeos», abierto) para que su opción quede al día;
-- se asigna abajo, en la sección del puente (ya con el BindableEvent creado)
local notifyHub = nil

local function setMenuOpen(open)
	if open == menuOpen then
		return -- ya está en ese estado (p. ej. el eco del propio puente)
	end
	menuOpen = open
	if open then
		screenGui.Enabled = true
		animateWindow(true)
	else
		animateWindow(false)
		-- la GUI se apaga al terminar la animación de cierre
		task.delay(0.15, function()
			if not menuOpen then screenGui.Enabled = false end
		end)
	end
	if notifyHub then
		pcall(notifyHub, open)
	end
end

-- La ✕ del título cierra el menú (la burbuja 💝 lo reabre)
closeBtn.MouseButton1Click:Connect(function()
	setMenuOpen(false)
end)

-- ============ ESTADO LOBBY ↔ RONDA (UI) ============
-- [V3.0] Sin velo: aviso de bloqueo + botones atenuados (que no disparan);
-- las tarjetas Mano/Izq/Der siguen visibles y al día durante la ronda.
local function applyLobbyUI()
	local isLobby = lobbyActive
	lockBanner.Visible = not isLobby
	bubble.Text = isLobby and "💝" or "🔒"
	for _, btn in ipairs(gatedButtons) do
		setEnabled(btn, isLobby)
	end
end

local lastShownLobby = nil
local function updateLobbyUI()
	applyLobbyUI()
	if lastShownLobby ~= nil and lobbyActive ~= lastShownLobby then
		showToast(lobbyActive and "💝 Lobby: trofeos disponibles" or "🔒 Ronda: trofeos liberados y en pausa")
	end
	lastShownLobby = lobbyActive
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

-- Al cargar en lobby el menú se abre solo una vez (lo cierras con ✕ y lo
-- devuelve la 💝)
-- [S55] Si la dueña lo dejó CERRADO desde el menú de opciones (clave de
-- nube GUIHub_On_trofeos = false), respeta eso; en cualquier otro caso se abre.
if lobbyActive and cloudData["GUIHub_On_trofeos"] ~= false then
	setMenuOpen(true)
end

-- Burbuja: abre/cierra el MENÚ completo (ya no hay teclas ni guía)
bubble.MouseButton1Click:Connect(function()
	setMenuOpen(not menuOpen)
end)

-- ============ PUENTE DEL GUIHUB ============
-- El hub dispara GUIHub_Toggle con el id de la opción; «trofeos» abre o
-- cierra este menú. Se crea el puente si falta (mismo código que el hub).
local puente = ReplicatedStorage:FindFirstChild("GUIHub_Toggle")
if not (puente and puente:IsA("BindableEvent")) then
	puente = Instance.new("BindableEvent")
	puente.Name = "GUIHub_Toggle"
	puente.Parent = ReplicatedStorage
end
puente.Event:Connect(function(id, estado)
	if id == "trofeos" then
		setMenuOpen(estado ~= false)
	end
end)
notifyHub = function(open)
	pcall(function() puente:Fire("trofeos", open) end)
end

-- ============ EVENTOS DEL SERVIDOR ============
-- [V3.0] «Equipped» / «ForceRelease» ya no guardan estado local: el
-- «Status» del servidor es la única verdad de las tarjetas Mano/Izq/Der.
grabEvent.OnClientEvent:Connect(function(action, data)
	if action == "Blocked" then
		showToast(LOCK_MSG)
	elseif action == "NoTargets" then
		showToast("💃 No llevas trofeos puestos ahora")
	elseif action == "MiniLimit" then
		-- [V3.1] el servidor tiene el máximo de minis: no se pierde nada (queda en la mano)
		showToast("⚖️ Máximo de minis (" .. tostring(data or 6) .. "): libera uno o guárdalo")
	elseif action == "RoundState" then
		-- El servidor manda: bloquea/desbloquea la UI según lobby/ronda.
		setLobbyState(data == true)
	elseif action == "Status" and typeof(data) == "table" then
		-- [V3.1] Mano / Minis (todos) / Trofeos (estatuas) + cartas guardadas
		local minis = data.Minis
		if type(minis) ~= "table" then
			minis = {}
			if data.Left then table.insert(minis, data.Left) end -- servidor anterior: solo izq/der
			if data.Right then table.insert(minis, data.Right) end
		end
		local trophies = data.Trophies
		if type(trophies) ~= "table" then trophies = {} end
		slotLabels.Hand.Text = data.Hand or "—"
		slotLabels.Minis.Text = (#minis > 0) and (#minis .. ": " .. table.concat(minis, " · ")) or "—"
		slotLabels.Trophies.Text = (#trophies > 0) and (#trophies .. ": " .. table.concat(trophies, " · ")) or "—"
		if type(data.Cards) == "table" then
			renderCards(data.Cards)
		end
	end
end)
