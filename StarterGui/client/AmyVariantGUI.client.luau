--!strict
-- ============================================================================
-- AmyVariantGUI.client.luau — S55 · Void Glass
-- Menú de skins exclusivo de AmyRose_Dm0 (variantes de Amy + extras de prueba).
--
-- REESCRITO con el diseño "Void Glass" (S55). Los seis menús de skins
-- comparten este mismo esqueleto; solo cambia la tabla CONFIG:
--   · Ventana oscura con barra de título de 40 px (degradado del color del
--     personaje), controles — (minimizar) y ✕ (cerrar; deja una burbuja
--     redonda "ReopenBubble" en la esquina para volver a abrir) y arrastre
--     por la barra de título.
--   · Skins en tarjetas de 2 columnas: nombre a la izquierda, barra de color y
--     estado SELECCIONADA (borde del color + ✓ a la derecha). "Default" es
--     siempre la primera y aparece seleccionada al abrir.
--   · Posición (en píxeles) y estado minimizado guardados en la nube con
--     SaveGUIConfig / GetGUIConfigs (claves AmySkinGui_X / _Y / _Minimized).
--     También se leen las claves antiguas (_X_Off / _Y_Off, donde _X era
--     una escala): la posición que guardó la versión anterior no se pierde.
--   · La ventana se adapta a la resolución y se recoloca dentro de la pantalla
--     al cargar y al cambiar el tamaño de la pantalla.
--
-- NO CAMBIA: gate de dueña, nombre del ScreenGui (GUIHub lo busca por nombre),
-- ResetOnSpawn = false, remotes y payloads, morphs de cada entrada, "Default"
-- primero, lista del servidor y selección al hacer clic. El interruptor LMS
-- conserva su lógica: sigue al atributo DisableLMS de workspace, guarda
-- AmySkinGui_LMSOff y re-aplica la preferencia al entrar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- ============================== CONFIG ======================================
-- Lo único que cambia entre los seis menús de skins es esta tabla.
local CONFIG: { [string]: any } = {
	Owner = "AmyRose_Dm0",                    -- única dueña del menú (gate)
	GuiName = "AmyVariantSelector",           -- GUIHub resuelve la GUI por este nombre
	Title = "AMY SKINS",
	Accent = Color3.fromRGB(244, 114, 182),   -- rosa de Amy (THEME.Pink)
	Accent2 = Color3.fromRGB(236, 72, 153),   -- fin del degradado (THEME.Pink2)
	CloudKey = "AmySkinGui",                  -- claves de nube: <Key>_X / _Y / _Minimized
	VariantRemote = "AmyVariantChange",
	GetVariantsRemote = "GetAmyVariants",
	MorphTarget = "amyrosefrontier",          -- morph de las skins normales
	LogPrefix = nil,                          -- Amy no imprime al elegir skin
	LoadOnce = true,                          -- guarda "hasLoaded" como el script original
	ReloadOnRespawn = false,
	-- Entradas especiales: en vez de la skin normal disparan otra cosa.
	Specials = {
		{ key = "amyspectr", label = "AMY SPECTR", variant = "Default", morph = "amyspectr" },
		{ key = "lilac", label = "LILAC", variant = "Default", morph = "lilac" },
		{ key = "rouge_riders", label = "ROUGE DIVA DOLL", variant = "rouge_riders", morph = "rouge", remote = "RougeVariantChange" },
	} :: { { [string]: any } },
	-- Secciones y filas que van debajo de la lista de skins.
	Extras = {
		{ kind = "section", title = "EXTRAS" },
		{ kind = "row", name = "DEBUG_DETERMINATION", text = "LLENAR DETERMINACIÓN", variant = "warning", payload = "DEBUG_DETERMINATION", ownerOrStudio = true, toast = "Llenando determinación…" },
		{ kind = "row", name = "DEBUG_KILLEXES", text = "MATAR EXES (TEST)", variant = "danger", payload = "DEBUG_KILLEXES", toast = "Matando EXEs…" },
		{ kind = "section", title = "MÚSICA DE VICTORIA GLOBAL" },
		{ kind = "music", text = "Sonic 3 Act Clear", id = "102270799037784" },
		{ kind = "music", text = "Sonic 4 cap 2", id = "101279371321753" },
		{ kind = "music", text = "SADX Level Clear", id = "76765616726025" },
		{ kind = "music", text = "Sonic CDJ", id = "110810421994561" },
		{ kind = "music", text = "Sonic 1 Act Clear", id = "127168720959097" },
		{ kind = "music", text = "Desactivar (Default)", id = "DEFAULT" },
		{ kind = "section", title = "MODO LMS (RONDA)" },
		{ kind = "lms", name = "LMS_Toggle" },
	} :: { { [string]: any } },
}

-- Gate de dueña: quien no es la dueña no ve nada.
if player.Name ~= CONFIG.Owner then
	script:Destroy()
	return
end

-- ============================ KIT VOID GLASS ================================
-- Copia local del kit "Void Glass" (scripts/gui_kit.luau): el repo solo
-- distribuye scripts, así que cada GUI lleva sus propios helpers.
-- Cambios respecto al bloque de referencia (marcados [S55]):
--   · button(): Radius ya no se pasa a Instance.new (no es una propiedad).
--   · interactive(btn, variant, rest): `rest` devuelve el aspecto de reposo
--     actual, para estados que cambian (tarjeta seleccionada, LMS).
--   · makeDraggable(): el arrastre también termina al soltar el botón fuera
--     de la barra de título.
--   · el color de hover / toast / variante "accent" es el del personaje.
--   · firmas con tipos suaves (any / opcionales) para que --!strict no avise.

-- ---------------------------------------------------------------- paleta --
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
-- [S55] Color de identidad del personaje (barra de título, hover, toast).
local ACCENT, ACCENT2 = CONFIG.Accent, CONFIG.Accent2
local FONT_TITLE = Enum.Font.GothamBold
local FONT_BODY = Enum.Font.GothamMedium
local RADIUS_PANEL, RADIUS_CARD, RADIUS_BUTTON = 16, 12, 10

-- ---------------------------------------------------------------- helpers --
-- create + set properties + parent (properties are applied BEFORE parenting,
-- so nothing renders half-built)
local function new(className: string, props: { [string]: any }?, parent: any)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	if parent then inst.Parent = parent end
	return inst
end

local function corner(inst: any, radius: number?)
	return new("UICorner", { CornerRadius = UDim.new(0, radius or RADIUS_BUTTON) }, inst)
end

local function stroke(inst: any, color: any, thickness: number?, transparency: number?)
	return new("UIStroke", {
		Color = color or THEME.Border,
		Thickness = thickness or 1,
		Transparency = transparency or 0.2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, inst)
end

local function gradient(inst: any, c1: any, c2: any, rotation: number?)
	return new("UIGradient", { Color = ColorSequence.new(c1, c2), Rotation = rotation or 90 }, inst)
end

local function padding(inst: any, left: number?, top: number?, right: number?, bottom: number?)
	return new("UIPadding", {
		PaddingLeft = UDim.new(0, left or 0), PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or 0), PaddingBottom = UDim.new(0, bottom or 0),
	}, inst)
end

local function tween(inst: any, time: number?, goal: any, style: any, direction: any)
	local t = TweenService:Create(inst, TweenInfo.new(time or 0.15, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local function lighten(c: any, amount: number?)
	return c:Lerp(THEME.White, amount or 0.12)
end

-- hover / press feedback for any GuiButton. Returns the button.
-- variant: "card" (flat card + border), "primary" (accent gradient, no border),
-- "danger", "success", "warning", "info", "pink" (solid gradients), "accent"
-- ([S55] gradiente del personaje) o "ghost".
local VARIANTS = {
	card    = { fill = THEME.Card,    border = THEME.Border, text = THEME.Text },
	ghost   = { fill = THEME.Bg,       border = THEME.Border, text = THEME.TextSoft },
	primary = { fill = THEME.Accent,   fill2 = THEME.Accent2, text = THEME.White },
	danger  = { fill = Color3.fromRGB(225, 70, 95),  fill2 = THEME.Red,   text = THEME.White },
	success = { fill = Color3.fromRGB(40, 170, 100),  fill2 = THEME.Green, text = THEME.White },
	warning = { fill = Color3.fromRGB(230, 160, 30),  fill2 = THEME.Yellow, text = THEME.White },
	info    = { fill = Color3.fromRGB(60, 130, 220),  fill2 = THEME.Blue,   text = THEME.White },
	pink    = { fill = THEME.Pink2,                   fill2 = THEME.Pink,   text = THEME.White },
	accent  = { fill = ACCENT,                        fill2 = ACCENT2,      text = THEME.White },
}
local function interactive(btn: any, variant: string?, rest: (() -> any)?)
	variant = variant or "card"
	local v = VARIANTS[variant] or VARIANTS.card
	btn.AutoButtonColor = false
	btn.BackgroundColor3 = v.fill
	btn.TextColor3 = v.text
	local baseTransparency = btn.BackgroundTransparency
	if v.fill2 then gradient(btn, lighten(v.fill, 0.12), v.fill2, 90) end
	local border = stroke(btn, v.border or THEME.Border, 1, v.fill2 and 1 or 0.25)
	local scale = new("UIScale", { Scale = 1 }, btn)
	-- aspecto de reposo: el del estado actual si el botón lo define, si no el de la variante
	local function resting()
		local r = rest and rest()
		if r then return r end
		return { fill = v.fill, borderColor = v.border or THEME.Border, borderTransparency = v.fill2 and 1 or 0.25 }
	end
	local function over()
		if v.fill2 then
			tween(border, 0.12, { Transparency = 0.35 })
			tween(btn, 0.12, { BackgroundColor3 = lighten(v.fill, 0.06) })
		else
			tween(btn, 0.12, { BackgroundColor3 = THEME.CardHover, BackgroundTransparency = 0 })
			tween(border, 0.12, { Transparency = 0, Color = ACCENT })
		end
		tween(scale, 0.12, { Scale = 1.02 })
	end
	local function out()
		local r = resting()
		if v.fill2 then
			tween(border, 0.2, { Transparency = 1 })
			tween(btn, 0.2, { BackgroundColor3 = r.fill, BackgroundTransparency = baseTransparency })
		else
			tween(btn, 0.2, { BackgroundColor3 = r.fill, BackgroundTransparency = baseTransparency })
			tween(border, 0.2, { Transparency = r.borderTransparency, Color = r.borderColor })
		end
		tween(scale, 0.2, { Scale = 1 })
	end
	btn.MouseEnter:Connect(over)
	btn.MouseLeave:Connect(out)
	btn.MouseButton1Down:Connect(function() tween(scale, 0.06, { Scale = 0.96 }) end)
	btn.MouseButton1Up:Connect(function() tween(scale, 0.08, { Scale = 1.02 }) end)
	btn.SelectionImageObject = nil
	return btn
end

-- a full button: new(...) + corner + interactive
local function button(parent: any, props: { [string]: any }?, variant: string?, rest: (() -> any)?)
	local p: { [string]: any } = props or {}
	p.Font = p.Font or FONT_TITLE
	p.TextSize = p.TextSize or 13
	p.BorderSizePixel = 0
	p.ZIndex = p.ZIndex or 2
	local radius = p.Radius
	p.Radius = nil -- [S55] solo sirve para el UICorner; no es una propiedad del botón
	local btn = new("TextButton", p, parent)
	corner(btn, radius or RADIUS_BUTTON)
	return interactive(btn, variant, rest)
end

-- round 28x28 window control (minimise / close)
local function iconButton(parent: any, glyph: string, order: number?)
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
local function section(parent: any, title: string, order: number?)
	local holder = new("Frame", {
		Name = "Section_" .. title,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		LayoutOrder = order,
		ZIndex = 2,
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
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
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

-- toast pill at the bottom centre of a ScreenGui. Returns show(message).
local function toast(gui: any)
	local frame = new("Frame", {
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -72),
		Size = UDim2.new(0, 320, 0, 36),
		BackgroundColor3 = THEME.Elevated,
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 50,
	}, gui)
	corner(frame, 18)
	local border = stroke(frame, ACCENT, 1, 1)
	new("Frame", {
		Name = "Dot",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.new(0, 8, 0, 8),
		BackgroundColor3 = ACCENT,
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
local function clampToScreen(frame: any, gui: any, margin: number?)
	local m = margin or 8
	local vp = gui.AbsoluteSize
	local pos = frame.Position
	local size = frame.AbsoluteSize
	local x = math.clamp(pos.X.Offset, m, math.max(m, vp.X - size.X - m))
	local y = math.clamp(pos.Y.Offset, m, math.max(m, vp.Y - size.Y - m))
	frame.Position = UDim2.new(0, x, 0, y)
end

-- drag by a handle, clamped on release and on viewport changes.
-- onSave(x, y) is called when the drag ends (cloud persistence).
local function makeDraggable(handle: any, frame: any, gui: any, onSave: ((number, number) -> ())?)
	local dragging, dragStart, startPos = false, nil, nil
	local function begin(input: any)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end
	local function finish(input: any)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if not dragging then return end
		dragging = false
		clampToScreen(frame, gui)
		if onSave then onSave(frame.Position.X.Offset, frame.Position.Y.Offset) end
	end
	handle.Active = true
	handle.InputBegan:Connect(function(input)
		begin(input)
		-- [S55] el InputObject avisa del fin aunque el cursor ya no esté sobre la barra
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then finish(input) end
		end)
	end)
	handle.InputEnded:Connect(finish)
	-- [S55] soltar el botón en cualquier parte de la pantalla termina el arrastre
	UserInputService.InputEnded:Connect(function(input: any)
		if dragging then finish(input) end
	end)
	UserInputService.InputChanged:Connect(function(input: any)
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
local function windowAnimator(frame: any, scale: any)
	local open = false
	local function set(isOpen: boolean, instant: boolean?)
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

-- ============================== APLICACIÓN =================================

local remotes = ReplicatedStorage:WaitForChild("remotes", 30)
if not remotes then return end

local variantRemote = remotes:WaitForChild(CONFIG.VariantRemote)
local getVariantsFunc = remotes:WaitForChild(CONFIG.GetVariantsRemote)
local morphsRemote = remotes:WaitForChild("morphs")
-- [Nube] Persistencia con el sistema de configs GUI del juego
local saveConfigEvent = remotes:WaitForChild("SaveGUIConfig")
local getConfigFunc = remotes:WaitForChild("GetGUIConfigs")

local KEY = CONFIG.CloudKey
local TITLE_H, CARD_H, ROW_H = 40, 44, 36
local MARGIN = 8

-- [Nube] Configuraciones guardadas (posición, minimizado, LMS...).
local cloudData: { [string]: any } = {}
pcall(function()
	cloudData = getConfigFunc:InvokeServer() or {}
end)
local minimized = cloudData[KEY .. "_Minimized"] == true

-- Posición guardada de un eje, en píxeles.
--  · Formato nuevo: <Key>_X / _Y = offset en píxeles.
--  · Formato antiguo (solo Amy): <Key>_X era una ESCALA (0..1) y el offset
--    iba en <Key>_X_Off; se sigue leyendo para no perder la posición de antes.
local function savedAxis(axis: string, vpSize: number): number?
	local main = cloudData[KEY .. "_" .. axis]
	local off = cloudData[KEY .. "_" .. axis .. "_Off"]
	local hasMain = type(main) == "number"
	local hasOff = type(off) == "number"
	if hasMain and main >= 0 and main <= 1 then
		return main * vpSize + (if hasOff then off else 0)
	elseif hasMain then
		return main
	elseif hasOff then
		return off
	end
	return nil
end

local playerGui = player:WaitForChild("PlayerGui")
-- Si el menú ya estaba abierto (script re-ejecutado), se recuerda dónde estaba.
local oldPosition = nil
local existingGui = playerGui:FindFirstChild(CONFIG.GuiName)
if existingGui then
	local oldFrame = existingGui:FindFirstChild("MainFrame")
	if oldFrame then oldPosition = oldFrame.Position end
	existingGui:Destroy()
end

local screenGui = new("ScreenGui", { Name = CONFIG.GuiName, ResetOnSpawn = false }, playerGui)
local showToast = toast(screenGui)

-- Burbuja redonda para reabrir el menú después de cerrarlo con ✕
local reopenBubble = button(screenGui, {
	Name = "ReopenBubble",
	Size = UDim2.fromOffset(44, 44),
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -16, 1, -16),
	Text = "✦",
	TextSize = 18,
	Visible = false,
	ZIndex = 20,
	Radius = 22,
}, "accent")

-- Tamaño de la pantalla: el del ScreenGui; si todavía no se dibujó (0x0,
-- acaba de crearse) se usa el de la cámara para acertar el tamaño inicial.
local function viewportSize(): any
	local size = screenGui.AbsoluteSize
	if size.X > 0 and size.Y > 0 then return size end
	local camera = workspace.CurrentCamera
	if camera then return camera.ViewportSize end
	return Vector2.new(1280, 720)
end

-- Ancho y alto completo de la ventana para una pantalla dada (clamp)
local function windowWidth(vps: any)
	return math.clamp(vps.X * 0.28, 260, 330)
end
local function windowHeight(vps: any)
	return math.clamp(vps.Y - 140, 300, 520)
end

local vps0 = viewportSize()
local startX = savedAxis("X", vps0.X)
local startY = savedAxis("Y", vps0.Y)
if oldPosition then
	startX = oldPosition.X.Scale * vps0.X + oldPosition.X.Offset
	startY = oldPosition.Y.Scale * vps0.Y + oldPosition.Y.Offset
end
if startX == nil then startX = 16 end
if startY == nil then startY = math.floor((vps0.Y - windowHeight(vps0)) / 2) end

-- -------------------------------- ventana ---------------------------------
local mainFrame = new("Frame", {
	Name = "MainFrame",
	Size = UDim2.fromOffset(windowWidth(vps0), minimized and TITLE_H or windowHeight(vps0)),
	Position = UDim2.fromOffset(startX, startY),
	BackgroundColor3 = THEME.Bg,
	BackgroundTransparency = THEME.BgTrans,
	BorderSizePixel = 0,
	ZIndex = 1,
}, screenGui)
corner(mainFrame, RADIUS_PANEL)
stroke(mainFrame, THEME.Border, 1, 0.2)
local windowScale = new("UIScale", { Scale = 1 }, mainFrame)
local setWindowOpen = windowAnimator(mainFrame, windowScale) -- devuelve set(open, instant)

-- Barra de título: degradado del personaje + controles
local titleBar = new("Frame", {
	Name = "TitleBar",
	Size = UDim2.new(1, 0, 0, TITLE_H),
	BackgroundColor3 = ACCENT,
	BorderSizePixel = 0,
	Active = true,
	ZIndex = 2,
}, mainFrame)
corner(titleBar, RADIUS_PANEL)
gradient(titleBar, ACCENT, ACCENT2, 0)
-- la mitad inferior de la barra es recta: tapa las esquinas redondeadas de abajo
local titleCover = new("Frame", {
	Name = "Cover",
	Position = UDim2.new(0, 0, 0.5, 0),
	Size = UDim2.new(1, 0, 0.5, 0),
	BackgroundColor3 = ACCENT,
	BorderSizePixel = 0,
	ZIndex = 2,
}, titleBar)
gradient(titleCover, ACCENT, ACCENT2, 0)
new("TextLabel", {
	Name = "Title",
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 14, 0, 0),
	Size = UDim2.new(1, -90, 1, 0),
	Font = FONT_TITLE,
	Text = CONFIG.Title,
	TextSize = 14,
	TextColor3 = THEME.White,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 4,
}, titleBar)
local minimiseBtn = iconButton(titleBar, "—", 1)
local closeBtn = iconButton(titleBar, "✕", 0)

-- Contenido con scroll
local scroll = new("ScrollingFrame", {
	Name = "Content",
	Size = UDim2.new(1, 0, 1, -TITLE_H),
	Position = UDim2.new(0, 0, 0, TITLE_H),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = ACCENT,
	ScrollBarImageTransparency = 0.2,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	CanvasSize = UDim2.new(),
	Visible = not minimized,
	ZIndex = 2,
}, mainFrame)
padding(scroll, 12, 12, 12, 12)
local list = new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
-- el canvas mide lo que ocupa la lista (+ el relleno de 12 px arriba y abajo)
local function fitCanvas()
	scroll.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 24)
end
list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitCanvas)

-- ---------------------------- tarjetas de skins ----------------------------
section(scroll, "SKINS", 1)
local gridHolder = new("Frame", {
	Name = "SkinGrid",
	Size = UDim2.new(1, 0, 0, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 2,
	ZIndex = 2,
}, scroll)
local grid = new("UIGridLayout", {
	CellSize = UDim2.new(0.5, -4, 0, CARD_H),
	CellPadding = UDim2.new(0, 8, 0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, gridHolder)
local function fitGrid()
	gridHolder.Size = UDim2.new(1, 0, 0, grid.AbsoluteContentSize.Y)
end
grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitGrid)

-- Entradas especiales por clave (nombre visible, payload, morph, remote)
local specialByKey: { [string]: any } = {}
for _, sp in ipairs(CONFIG.Specials) do
	specialByKey[sp.key] = sp
end

local cards: { [string]: any } = {}
local selectedKey: string? = nil

local function paintCard(card: any, selected: boolean, instant: boolean?)
	local fill = selected and THEME.Card:Lerp(ACCENT, 0.12) or THEME.Card
	local borderColor = selected and ACCENT or THEME.Border
	local borderTransparency = selected and 0 or 0.25
	local border = card:FindFirstChildOfClass("UIStroke")
	if instant then
		card.BackgroundColor3 = fill
		if border then
			border.Color = borderColor
			border.Transparency = borderTransparency
		end
	else
		tween(card, 0.15, { BackgroundColor3 = fill })
		if border then tween(border, 0.15, { Color = borderColor, Transparency = borderTransparency }) end
	end
	card.Bar.BackgroundTransparency = selected and 0 or 0.55
	card.Check.Visible = selected
	card:SetAttribute("Selected", selected)
end

local function selectCard(key: string)
	local previous = selectedKey and cards[selectedKey]
	selectedKey = key
	if previous and previous ~= cards[key] then paintCard(previous, false) end
	local card = cards[key]
	if card then paintCard(card, true) end
end

local function makeCard(key: string, order: number): any
	local sp = specialByKey[key]
	local label = sp and sp.label or key
	local variantName = sp and sp.variant or key
	local morphTarget = sp and sp.morph or CONFIG.MorphTarget
	-- [S55] el remote de una entrada especial (p. ej. RougeVariantChange para
	-- la Diva Doll) se espera con tope: si no existe, la entrada usa el remote
	-- de skins y se avisa, en vez de dejar el menú colgado para siempre.
	local remote = variantRemote
	if sp and sp.remote then
		remote = remotes:FindFirstChild(sp.remote) or remotes:WaitForChild(sp.remote, 5)
		if not remote then
			warn(("%s: no existe el remote '%s'; la entrada '%s' usara el remote de skins."):format(CONFIG.GuiName, tostring(sp.remote), tostring(sp.label or sp.key)))
			remote = variantRemote
		end
	end
	-- aspecto de reposo según esté seleccionada o no
	local function resting()
		local sel = selectedKey == key
		return {
			fill = sel and THEME.Card:Lerp(ACCENT, 0.12) or THEME.Card,
			borderColor = sel and ACCENT or THEME.Border,
			borderTransparency = sel and 0 or 0.25,
		}
	end
	local card = button(gridHolder, {
		Name = key,
		Size = UDim2.new(1, 0, 1, 0),
		Text = "",
		LayoutOrder = order,
		ZIndex = 2,
		Radius = RADIUS_CARD,
	}, "card", resting)
	local bar = new("Frame", {
		Name = "Bar",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.new(0, 3, 0, 16),
		BackgroundColor3 = ACCENT,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, card)
	corner(bar, 2)
	new("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Font = FONT_BODY,
		Text = label,
		TextSize = 13,
		TextColor3 = THEME.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, card)
	new("TextLabel", {
		Name = "Check",
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -22, 0, 0),
		Size = UDim2.new(0, 16, 1, 0),
		Font = FONT_TITLE,
		Text = "✓",
		TextSize = 14,
		TextColor3 = ACCENT,
		Visible = false,
		ZIndex = 3,
	}, card)
	card.MouseButton1Click:Connect(function()
		remote:FireServer(variantName)
		morphsRemote:FireServer(morphTarget)
		if CONFIG.LogPrefix then print(CONFIG.LogPrefix .. " Skin seleccionada: " .. key) end
		selectCard(key)
	end)
	return card
end

local hasLoaded = false
local function rebuildCards()
	if CONFIG.LoadOnce and hasLoaded then return end
	for _, child in ipairs(gridHolder:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	cards = {}
	local order = 0
	local function add(key: string)
		if cards[key] then return end
		order += 1
		cards[key] = makeCard(key, order)
	end
	add("Default")
	local variants = getVariantsFunc:InvokeServer()
	if variants then
		for _, name in ipairs(variants) do
			if type(name) == "string" then add(name) end
		end
	end
	for _, sp in ipairs(CONFIG.Specials) do
		add(sp.key)
	end
	-- sigue marcada la última skin elegida; si ya no existe, vuelve a "Default"
	local initial = "Default"
	if selectedKey and cards[selectedKey] then initial = selectedKey end
	selectCard(initial)
	fitGrid()
	fitCanvas()
	hasLoaded = variants ~= nil
end
rebuildCards()

-- Recargar la lista al reaparecer (Shady): el servidor puede tener skins nuevas.
-- (task.delay en vez de task.wait dentro del handler: no bloquea la señal.)
if CONFIG.ReloadOnRespawn then
	player.CharacterAdded:Connect(function()
		task.delay(1, rebuildCards)
	end)
end

-- -------------------------------- extras ----------------------------------
-- Fila de ancho completo con texto a la izquierda. Devuelve botón y etiqueta.
local function row(parent: any, name: string, text: string, variant: string, order: number, rest: (() -> any)?)
	local btn = button(parent, {
		Name = name,
		Size = UDim2.new(1, 0, 0, ROW_H),
		Text = "",
		LayoutOrder = order,
		ZIndex = 2,
	}, variant, rest)
	local label = new("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -24, 1, 0),
		Font = FONT_TITLE,
		Text = text,
		TextSize = 13,
		TextColor3 = THEME.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, btn)
	return btn, label
end

local function buildExtras()
	local order = 10
	for _, extra in ipairs(CONFIG.Extras) do
		order += 1
		if extra.kind == "section" then
			section(scroll, extra.title, order)
		elseif extra.kind == "row" or extra.kind == "music" then
			-- filas de prueba: en Studio o para la dueña
			local allowed = not extra.ownerOrStudio or RunService:IsStudio() or player.Name == CONFIG.Owner
			if allowed then
				local btn = row(scroll, extra.name or ("ActClear_" .. extra.text), extra.text, extra.variant or "card", order)
				btn.MouseButton1Click:Connect(function()
					if extra.kind == "music" then
						variantRemote:FireServer("ACT_CLEAR:" .. extra.id)
						showToast(extra.id == "DEFAULT" and "Música de victoria desactivada" or ("Música de victoria: " .. extra.text))
					else
						variantRemote:FireServer(extra.payload)
						if extra.toast then showToast(extra.toast) end
					end
				end)
			end
		elseif extra.kind == "lms" then
			-- [LMS-TOGGLE-V1] Interruptor del modo Last Man Standing.
			-- DESACTIVADO = ronda normal como antes del LMS: sin musica LMS,
			-- sin bonus de vida y sin pausa del timer. La preferencia se
			-- guarda en la nube y se re-aplica sola al reconectar (solo
			-- desactiva, nunca activa) mientras estes en el servidor.
			-- En Studio no molesta: ahi DisableLMS ya nace en true.
			local lmsOff = workspace:GetAttribute("DisableLMS") == true
			local function lmsLook()
				if lmsOff then
					return { fill = THEME.Card, borderColor = THEME.Border, borderTransparency = 0.25 }
				end
				return { fill = THEME.Card:Lerp(THEME.Green, 0.16), borderColor = THEME.Green, borderTransparency = 0.35 }
			end
			local lmsBtn, lmsLabel = row(scroll, extra.name or "LMS_Toggle", "", "card", order, lmsLook)
			local lmsBorder = lmsBtn:FindFirstChildOfClass("UIStroke")
			local function refreshLMS(instant: boolean?)
				lmsOff = workspace:GetAttribute("DisableLMS") == true
				local look = lmsLook()
				lmsLabel.Text = lmsOff and "LMS: DESACTIVADO" or "LMS: ACTIVADO"
				lmsLabel.TextColor3 = lmsOff and THEME.TextSoft or THEME.Text
				if instant then
					lmsBtn.BackgroundColor3 = look.fill
					if lmsBorder then
						lmsBorder.Color = look.borderColor
						lmsBorder.Transparency = look.borderTransparency
					end
				else
					tween(lmsBtn, 0.2, { BackgroundColor3 = look.fill })
					if lmsBorder then tween(lmsBorder, 0.2, { Color = look.borderColor, Transparency = look.borderTransparency }) end
				end
			end
			workspace:GetAttributeChangedSignal("DisableLMS"):Connect(refreshLMS)
			refreshLMS(true)

			lmsBtn.MouseButton1Click:Connect(function()
				variantRemote:FireServer("LMS_TOGGLE")
				-- Persistir la preferencia en la nube cuando el servidor confirme
				-- (espera la replicacion del atributo hasta 1 s; si tarda mas,
				-- guarda el estado actual, que en el peor caso es el mismo de antes).
				local estadoAntes = lmsOff
				task.spawn(function()
					local t0 = os.clock()
					while os.clock() - t0 < 1 do
						if (workspace:GetAttribute("DisableLMS") == true) ~= estadoAntes then break end
						task.wait(0.05)
					end
					local ahoraOff = workspace:GetAttribute("DisableLMS") == true
					saveConfigEvent:FireServer(KEY .. "_LMSOff", ahoraOff)
					showToast(ahoraOff and "LMS desactivado (ronda normal)" or "LMS activado (musica y bonus)")
				end)
			end)

			-- Re-aplicar la preferencia guardada al entrar (solo desactiva, nunca
			-- activa): si apagaste el LMS y el servidor se reinicio, queda apagado
			-- mientras estes conectada.
			if cloudData[KEY .. "_LMSOff"] == true and workspace:GetAttribute("DisableLMS") ~= true then
				variantRemote:FireServer("LMS_TOGGLE")
			end
		end
	end
end
buildExtras()
fitCanvas()

-- --------------------- estado de la ventana y persistencia ----------------
local function savePosition()
	saveConfigEvent:FireServer(KEY .. "_X", mainFrame.Position.X.Offset)
	saveConfigEvent:FireServer(KEY .. "_Y", mainFrame.Position.Y.Offset)
end

-- Adaptar tamaño y posición a la pantalla. Se usa el tamaño calculado (no
-- AbsoluteSize, que aún puede ser 0x0 justo después de crear la ventana).
-- Con instant = false el cambio de tamaño se anima y el contenido aparece al
-- terminar de expandir, para que no se salga de la ventana.
local function fitToViewport(instant: boolean)
	local vps = viewportSize()
	local w = windowWidth(vps)
	local fullH = windowHeight(vps)
	local height = minimized and TITLE_H or fullH
	if instant then
		mainFrame.Size = UDim2.fromOffset(w, height)
		scroll.Visible = not minimized
	elseif minimized then
		scroll.Visible = false
		tween(mainFrame, 0.22, { Size = UDim2.fromOffset(w, height) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	else
		local t = tween(mainFrame, 0.22, { Size = UDim2.fromOffset(w, fullH) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		t.Completed:Once(function()
			if not minimized then scroll.Visible = true end
		end)
	end
	local x = math.clamp(mainFrame.Position.X.Offset, MARGIN, math.max(MARGIN, vps.X - w - MARGIN))
	local y = math.clamp(mainFrame.Position.Y.Offset, MARGIN, math.max(MARGIN, vps.Y - height - MARGIN))
	mainFrame.Position = UDim2.fromOffset(x, y)
end

minimiseBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	saveConfigEvent:FireServer(KEY .. "_Minimized", minimized) -- [GUARDADO EN NUBE]
	fitToViewport(false)
end)

closeBtn.MouseButton1Click:Connect(function()
	setWindowOpen(false)
	reopenBubble.Visible = true
end)

reopenBubble.MouseButton1Click:Connect(function()
	reopenBubble.Visible = false
	setWindowOpen(true)
end)

makeDraggable(titleBar, mainFrame, screenGui, savePosition)

-- La ventana se adapta y se recoloca dentro de la pantalla al cambiar la
-- resolución (se escucha la cámara y también el ScreenGui, cuyo AbsoluteSize
-- se actualiza un fotograma después).
local function onViewportChanged()
	if not mainFrame.Parent then return end
	fitToViewport(true)
	savePosition()
end
local function watchCamera(camera)
	if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(onViewportChanged) end
end
watchCamera(workspace.CurrentCamera)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	watchCamera(workspace.CurrentCamera)
end)
screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(onViewportChanged)

-- Estado inicial: tamaño, dentro de la pantalla y posición guardada ya migrada
fitToViewport(true)
savePosition()
setWindowOpen(true, true)
