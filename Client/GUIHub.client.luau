--[=[
................................................................................
 GUIHub v5.1 · S69 · Centro de menús AUTOCONSTRUIDO (diseño «Void Glass»)
................................................................................
 UBICACIÓN: StarterPlayer > StarterPlayerScripts > GUIHub_v4  (LocalScript)
 ARGON:      Client/GUIHub.client.luau — REEMPLAZA al v4.1 (y a los v2/v3)

 QUÉ CAMBIA EN LA v5.0 (rediseño visual; el comportamiento es el mismo):
   1) La píldora es un botón redondo con degradado violeta y el glifo «☰».
      Sigue siendo un TextButton (Activated = UN disparo por toque) y se
      arrastra igual (umbral de 12 px; en táctil mide 54 px).
   2) El menú es un panel de cristal oscuro: barra de título de 40 px con el
      botón «✕» a la derecha y filas redondeadas (glifo a la izquierda, nombre
      en GothamBold y, en los modos, una pastilla ON/OFF verde a la derecha).
      Hover/prensado en cada fila, animación suave al abrir, scrollbar fina y
      SCROLL si la lista no entra en la pantalla.
   3) Las opciones solo-dueña llevan un borde dorado sutil.
   4) NUEVA opción «Trofeos» (solo dueña): OPCIÓN-PUERTO (esPuerto). No busca
      ninguna ScreenGui; dispara GUIHub_Toggle con (id, estado) y el menú de
      trofeos se abre/cierra solo. Se guarda como GUIHub_On_trofeos y el estado
      se re-envía por el puente tras cada respawn. El estado inicial asumido es
      ABIERTO (el menú de trofeos se abre solo en el lobby) salvo que la nube
      diga otra cosa.
   5) La ventana «Nombres» (diagnóstico, solo dueña) usa el mismo estilo y se
      puede arrastrar desde su barra de título.

 QUÉ CAMBIA EN LA v5.1 (S69 · pedido de la dueña: «remover eso de los jugadores
 normales»): las jugadoras NORMALES solo ven la opción «Bajos Recursos». Todo lo
 demás —incluidas «Habilidades» (personalizar habilidades) y «Cámara», que antes
 eran públicas— pasa a ser solo-dueña (ownerSolo = true en OPCIONES). Para AmyRose
 el menú sigue igual, con TODAS las opciones.
   Refuerzo del mismo cambio en otros dos archivos (van juntos en el zip):
     · StarterGui/client/CharacterLoadoutGUI.client.luau se autodestruye si la
       jugadora no es la dueña (antes se abría con la tecla L y quedaba abierto).
     · Server/game/misc/DevGUIConfigStore.server.luau ya no entrega ni acepta las
       claves «Loadout_*» de las jugadoras normales (sus habilidades vuelven a
       «Nativa» en el servidor, no solo en el menú).

 SE MANTIENE (contrato con el resto del juego):
   • ScreenGui «GUIHub_v4» (ResetOnSpawn = false, DisplayOrder = 100), píldora
     «Pildora», panel «PanelMenu», botones «Op_<id>», toast «Toast».
   • OPCIONES (id, texto, ownerSolo, nombre, patrones, excluir, esModo), el
     resolutor de GUIs (nombre exacto → patrones, respetando «excluir») y
     aplicarEstadoA (ScreenGui → Enabled; Frame → Visible + su ScreenGui).
   • Estados en la nube (GUIHub_On_<id>, GUIHub_PillX/Y, LowResourceMode_Active,
     LowResourceMode_Prompted con SaveGUIConfig / GetGUIConfigs) y su
     re-aplicación tras cada respawn.
   • Puente ReplicatedStorage.GUIHub_Toggle (BindableEvent): se dispara con el
     id de la opción al pulsarla (y con el estado, en las opciones-puerto).
   • Motor «Bajos Recursos» intacto (sombras, posprocesado, partículas, luces y
     agua reducidos mientras esté activo; 100 % reversible).
   • ESC cierra el menú; la píldora guarda su posición en la nube.

 OPCIONES SOLO DUEÑA (v5.1): TODAS salvo «Bajos Recursos» — «Trofeos»,
 «Martillo», «Habilidades», «Cámara», «Música», «Skins de Amy», «Control de
 cara» y «Diagnóstico» (ownerSolo = true en OPCIONES). Las jugadoras normales
 solo ven «Bajos Recursos».
]=]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local JUGADOR = Players.LocalPlayer
local GUI_JUGADOR = JUGADOR:WaitForChild("PlayerGui")

--════════════════════════════ CONFIGURACIÓN ════════════════════════════
-- Identidad de la dueña (UserId = lo más seguro, no cambia nunca)
local DUENOS_NOMBRES = { "AmyRose_Dm0", "AmyRose", "Amy" } -- usuario / DisplayName
local DUENOS_USERIDS = { 9052988857 } -- roblox.com/users/9052988857

-- nombre  = nombre EXACTO de la ScreenGui (prioridad máxima, a prueba de cruces)
-- patrones = respaldo por texto parcial (minúsculas)
-- excluir  = si el nombre contiene alguno de estos textos, NO es esta opción
-- esPuerto = opción-puerto: no hay ScreenGui; se avisa por el puente con (id, estado)
local OPCIONES = {
	{ id = "trofeos",  texto = "Trofeos",         icono = "♥", ownerSolo = true,  esPuerto = true },
	{ id = "martillo", texto = "Martillo",        icono = "🔨", ownerSolo = true, nombre = "PlayerHammerGUI",       patrones = { "playerhammer", "martillo", "hammer" },      excluir = { "notification" } },
	{ id = "loadout",  texto = "Habilidades",     icono = "⚔", ownerSolo = true,  nombre = "CharacterLoadoutGUI",    patrones = { "loadout", "arsenal", "armario" },           excluir = {} },
	{ id = "camara",   texto = "Cámara",          icono = "📷", ownerSolo = true,  nombre = "OM_Reticle",             patrones = { "reticle", "camara", "camera" },             excluir = {} },
	{ id = "bajos",    texto = "Bajos Recursos",  icono = "⚡", ownerSolo = false, esModo = true }, -- anti-lag: motor integrado más abajo, para todos
	{ id = "musica",   texto = "Música",          icono = "♪", ownerSolo = true,  nombre = "EnhancedMusicTestGUI",   patrones = { "musica", "music", "jukebox", "radio" },     excluir = {} },
	{ id = "skins",    texto = "Skins de Amy",    icono = "★", ownerSolo = true,  nombre = "AmyVariantSelector",     patrones = { "amyvariant" },                              excluir = { "expression", "express" } },
	{ id = "cara",     texto = "Control de cara", icono = "☺", ownerSolo = true,  nombre = "AmyExpressionsSelector", patrones = { "amyexpression", "expresion", "face" },      excluir = { "variant" } },
	{ id = "diag",     texto = "Diagnóstico",     icono = "⌖", ownerSolo = true,  nombre = "HitboxDebugGUI",         patrones = { "hitboxdebug", "diagnostico" },              excluir = {} },
}

--════════════════════════════ MÓVIL / TAMAÑOS ════════════════════════════
local ES_TACTIL = UserInputService.TouchEnabled
local TAM_PILDORA     = ES_TACTIL and 54 or 46
local ALTO_FILA       = ES_TACTIL and 48 or 44 -- alto de cada fila de opción
local TAM_TEXTO       = 14 -- GothamBold
local ANCHO_GLYPH     = 28 -- columna del glifo dentro de la fila
local ALTO_CABECERA   = 40 -- barra de título del panel
local UMBRAL_ARRASTRE = 12 -- px; por debajo de esto cuenta como clic, no arrastre

--════════════════════════════ ¿ES LA DUEÑA? ════════════════════════════
local function esDueno()
	for _, n in ipairs(DUENOS_NOMBRES) do
		if JUGADOR.Name:lower() == n:lower() or JUGADOR.DisplayName:lower() == n:lower() then
			return true
		end
	end
	for _, id in ipairs(DUENOS_USERIDS) do
		if id ~= 0 and JUGADOR.UserId == id then return true end
	end
	return false
end
local ES_DUENA = esDueno()

--════════════════════════════ KIT «VOID GLASS» (copia local de scripts/gui_kit.luau) ════════════════════════════
-- new / corner / stroke / gradient / padding / tween / lighten / interactive / button /
-- iconButton / section / toast / clampToScreen / makeDraggable / windowAnimator
local THEME = {
	Bg = Color3.fromRGB(20, 18, 27), BgTrans = 0.04, -- fondo del panel y su transparencia (cristal)
	Card = Color3.fromRGB(31, 28, 41), CardHover = Color3.fromRGB(44, 40, 60), -- filas / hover
	Elevated = Color3.fromRGB(38, 34, 51), Border = Color3.fromRGB(74, 68, 100), -- barra de título / bordes de 1 px
	Text = Color3.fromRGB(243, 240, 250), TextSoft = Color3.fromRGB(169, 163, 191), -- texto principal / secundario
	Accent = Color3.fromRGB(167, 139, 250), Accent2 = Color3.fromRGB(124, 92, 255), -- violeta (marca)
	Pink = Color3.fromRGB(244, 114, 182), Pink2 = Color3.fromRGB(236, 72, 153), -- identidad Trofeos
	Green = Color3.fromRGB(74, 222, 128), Yellow = Color3.fromRGB(251, 191, 36), -- semánticos
	Red = Color3.fromRGB(251, 113, 133), Blue = Color3.fromRGB(96, 165, 250),
	White = Color3.fromRGB(255, 255, 255), Black = Color3.fromRGB(0, 0, 0),
}
local FONT_TITLE = Enum.Font.GothamBold
local FONT_BODY = Enum.Font.GothamMedium
local RADIUS_PANEL, RADIUS_CARD, RADIUS_BUTTON = 16, 12, 10

-- Colores propios del hub
local COLOR_DORADO  = Color3.fromRGB(255, 209, 102) -- opciones de la dueña (borde al 0.6)
local COLOR_VERDE   = THEME.Green -- pastilla ON
local COLOR_APAGADO = Color3.fromRGB(140, 140, 155) -- pastilla OFF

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
		Color = color or THEME.Border, Thickness = thickness or 1,
		Transparency = transparency or 0.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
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
-- "danger", "success", "warning", "info", "pink" (solid gradients), "ghost", or a
-- table with the same fields (+ borderTransparency) so a row can keep a custom
-- border colour after the hover ends.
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
local function interactive(btn, variant)
	local v = VARIANTS[variant] or (type(variant) == "table" and variant) or VARIANTS.card
	local bordeTrans = v.borderTransparency or 0.25
	btn.AutoButtonColor = false
	btn.BackgroundColor3 = v.fill
	btn.TextColor3 = v.text
	if v.fill2 then gradient(btn, lighten(v.fill, 0.12), v.fill2, 90) end
	local border = stroke(btn, v.border or THEME.Border, 1, v.fill2 and 1 or bordeTrans)
	local scale = new("UIScale", { Scale = 1 }, btn)
	local function over()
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
		if v.fill2 then
			tween(border, 0.2, { Transparency = 1 })
		else
			tween(btn, 0.2, { BackgroundColor3 = v.fill })
			tween(border, 0.2, { Transparency = bordeTrans, Color = v.border or THEME.Border })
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
local function button(parent, props, variant)
	props = props or {}
	props.Font = props.Font or FONT_TITLE
	props.TextSize = props.TextSize or 13
	props.BorderSizePixel = 0
	props.ZIndex = props.ZIndex or 2
	local radio = props.Radius -- solo para la esquina (no es una propiedad real)
	props.Radius = nil
	local btn = new("TextButton", props, parent)
	corner(btn, radio or RADIUS_BUTTON)
	return interactive(btn, variant)
end

-- round 28x28 window control (close / info)
local function iconButton(parent, glyph, order)
	local btn = button(parent, {
		Name = "Ctl_" .. glyph, Size = UDim2.new(0, 28, 0, 28), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(order or 0) * 32 - 8, 0.5, 0), Text = glyph, TextSize = 14, Font = FONT_TITLE,
		BackgroundTransparency = 1, Radius = 14, ZIndex = 3,
	}, "ghost")
	btn.BackgroundTransparency = 1
	return btn
end

-- section header: small uppercase label + thin divider. Returns the holder.
local function section(parent, title, order)
	local holder = new("Frame", { Name = "Section_" .. title, Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1, LayoutOrder = order }, parent)
	new("TextLabel", { Name = "Title", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Font = FONT_TITLE,
		Text = string.upper(title), TextSize = 11, TextColor3 = THEME.TextSoft, TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2 }, holder)
	new("Frame", { Name = "Rule", Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -5),
		BackgroundColor3 = THEME.Border, BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = 2 }, holder)
	return holder
end

-- toast pill at the bottom centre of a ScreenGui. Returns show(message).
-- (kit: «toast»; aquí se llama makeToast para no tapar la función toast del script.
--  ZIndex 200/201: por encima del panel, que usa 100+)
local function makeToast(gui)
	local frame = new("Frame", { Name = "Toast", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -72),
		Size = UDim2.new(0, 320, 0, 36), BackgroundColor3 = THEME.Elevated, BackgroundTransparency = 1,
		Visible = false, ZIndex = 200 }, gui)
	corner(frame, 18)
	local border = stroke(frame, THEME.Accent, 1, 1)
	corner(new("Frame", { Name = "Dot", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.new(0, 8, 0, 8), BackgroundColor3 = THEME.Accent, BorderSizePixel = 0, ZIndex = 201 }, frame), 4)
	local label = new("TextLabel", { Name = "Text", BackgroundTransparency = 1, Position = UDim2.new(0, 28, 0, 0),
		Size = UDim2.new(1, -40, 1, 0), Font = FONT_BODY, Text = "", TextSize = 13, TextColor3 = THEME.Text,
		TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 201 }, frame)
	local token = 0
	local function show(message)
		token += 1
		local mine = token
		label.Text = tostring(message)
		-- ancho responsivo: nunca más ancho que la pantalla
		frame.Size = UDim2.new(0, math.min(320, math.max(160, gui.AbsoluteSize.X - 24)), 0, 36)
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
--════════════════════════════ FIN DEL KIT ════════════════════════════

--════════════════════════════ PUENTE (para tus scripts) ════════════════════════════
local puente = ReplicatedStorage:FindFirstChild("GUIHub_Toggle")
if not (puente and puente:IsA("BindableEvent")) then
	puente = Instance.new("BindableEvent")
	puente.Name = "GUIHub_Toggle"
	puente.Parent = ReplicatedStorage
end

--════════════════════════════ ESTADO + NUBE ════════════════════════════
-- estadoDeseado[id] = true/false SOLO para opciones que la dueña tocó
-- (o que vienen guardadas en la nube). nil = no tocar (dejar que cada
-- GUI decida su estado inicial, como siempre).
local estadoDeseado = {}
local OPCION_POR_ID = {}
for _, opcion in ipairs(OPCIONES) do
	OPCION_POR_ID[opcion.id] = opcion
end
-- Opciones-puerto (Trofeos): su menú se abre SOLO al cargar en el lobby, así
-- que el estado inicial asumido es ABIERTO. La nube (GUIHub_On_trofeos) manda
-- si trae un valor y cada pulsación lo invierte y lo guarda.
for _, opcion in ipairs(OPCIONES) do
	if opcion.esPuerto then estadoDeseado[opcion.id] = true end
end

local saveConfigEvent = nil -- RemoteEvent (se resuelve abajo, async)

local function guardarEnNube(clave, valor)
	task.spawn(function()
		local ev = saveConfigEvent
		if not ev then
			local remotesRaiz = ReplicatedStorage:FindFirstChild("remotes")
			if not remotesRaiz then return end
			ev = remotesRaiz:WaitForChild("SaveGUIConfig", 10)
			saveConfigEvent = ev
		end
		if ev then
			pcall(function() ev:FireServer(clave, valor) end)
		end
	end)
end

-- [S55] Sincronía con el menú de Trofeos: cuando se abre o cierra por sus
-- propios medios (su ✕ o su burbuja) avisa por el puente con (id, estado).
-- El hub lo recuerda (la próxima pulsación de «Trofeos» lo invierte bien) y
-- lo sube a la nube. El propio disparo del hub no duplica el guardado.
do
	local function onPuente(id, estado)
		if id == "trofeos" and type(estado) == "boolean" and estadoDeseado[id] ~= estado then
			estadoDeseado[id] = estado
			guardarEnNube("GUIHub_On_" .. id, estado)
		end
	end
	pcall(function()
		puente.Event:Connect(onPuente)
	end)
end

--════════════════════════════ SCREENGUI + PÍLDORA ════════════════════════════
local gui = new("ScreenGui", {
	Name = "GUIHub_v4",
	ResetOnSpawn = false,
	DisplayOrder = 100, -- por encima de las demás para que nada la tape
}, GUI_JUGADOR)

local camara = workspace.CurrentCamera
local vp = (camara and camara.ViewportSize) or Vector2.new(900, 600)

local toast = makeToast(gui)

-- Píldora = TextButton de verdad: .Activated dispara UNA vez por toque,
-- con ratón o con el dedo. Botón redondo «primary» del kit (degradado violeta).
local pill = button(gui, {
	Name = "Pildora",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0, vp.X - 70, 0, math.floor(vp.Y * 0.55)),
	Size = UDim2.new(0, TAM_PILDORA, 0, TAM_PILDORA),
	Text = "☰",
	TextSize = ES_TACTIL and 24 or 22,
	Radius = TAM_PILDORA / 2, -- círculo perfecto
	ZIndex = 2,
}, "primary")
local pillBorde = pill:FindFirstChildOfClass("UIStroke")

--════════════════════════════ PANEL DEL MENÚ (cristal oscuro, responsivo) ════════════════════════════
local anchoPanel = 240 -- se recalcula con la pantalla (clamp(240, 30 %, 320))
local panel = new("Frame", { Name = "PanelMenu", AnchorPoint = Vector2.new(0, 0), Size = UDim2.new(0, anchoPanel, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.Bg, BackgroundTransparency = THEME.BgTrans,
	Position = UDim2.new(0, 0, 0, 100), -- se recoloca al abrirse
	Visible = false, ClipsDescendants = true, -- la barra de título respeta las esquinas redondeadas
	ZIndex = 100 }, gui)
corner(panel, RADIUS_PANEL)
stroke(panel, THEME.Border, 1, 0.2)
local panelEscala = new("UIScale", { Scale = 1 }, panel)
new("UIListLayout", { Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder }, panel)

-- Cabecera (barra de título de 40 px: título a la izquierda, controles a la derecha)
local cabecera = new("Frame", { Name = "Cabecera", BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, ALTO_CABECERA),
	BackgroundColor3 = THEME.Elevated, BackgroundTransparency = 0.04, LayoutOrder = 1, ZIndex = 101 }, panel)
new("TextLabel", { Name = "Titulo", BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 0),
	Size = UDim2.new(1, -90, 1, 0), Font = FONT_TITLE, Text = "El Vacío · Menú", TextColor3 = THEME.Text, TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 102 }, cabecera)

-- Lista con SCROLL: en pantallas bajas la lista se desplaza en vez de salirse
-- de la pantalla (UISizeConstraint limita su alto). El lienzo sigue al contenido.
local listaScroll = new("ScrollingFrame", { Name = "ListaOpciones", BackgroundTransparency = 1, BorderSizePixel = 0,
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
	ScrollBarThickness = 4, ScrollBarImageColor3 = THEME.Accent, ScrollBarImageTransparency = 0.3,
	ScrollingDirection = Enum.ScrollingDirection.Y, LayoutOrder = 2, ZIndex = 101 }, panel)
local listaAlturaTope = new("UISizeConstraint", { MaxSize = Vector2.new(math.huge, 400) }, listaScroll) -- se recalcula
local listaContenido = new("Frame", { Name = "Contenido", BackgroundTransparency = 1, BorderSizePixel = 0, -- filas aquí dentro
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 102 }, listaScroll)
padding(listaContenido, 8, 8, 4, 8)
local listaLayout = new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, listaContenido)
listaLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	listaScroll.CanvasSize = UDim2.new(0, 0, 0, listaLayout.AbsoluteContentSize.Y + 16) -- + relleno
end)

--════════════════════════════ RESOLUTOR DE GUIs (sin cruces) ════════════════════════════
-- 1º nombre EXACTO, 2º patrones, siempre respetando la lista de exclusión.
local function coincide(nombreInstancia, opcion)
	local n = nombreInstancia:lower()
	if opcion.excluir then
		for _, malo in ipairs(opcion.excluir) do
			if n:find(malo, 1, true) then return false, false end
		end
	end
	if opcion.nombre and n == opcion.nombre:lower() then
		return true, true -- match exacto (prioridad máxima)
	end
	if opcion.patrones then
		for _, patron in ipairs(opcion.patrones) do
			if n:find(patron, 1, true) then return true, false end
		end
	end
	return false, false
end

-- Busca la GUI: primero ScreenGuis sueltos, luego Frames principales.
local function buscarInstancia(opcion)
	local porPatron = nil
	for _, hijo in ipairs(GUI_JUGADOR:GetChildren()) do
		if hijo:IsA("ScreenGui") then
			local ok, exacto = coincide(hijo.Name, opcion)
			if ok then
				if exacto then return hijo, "ScreenGui" end
				porPatron = porPatron or hijo
			end
		end
	end
	if porPatron then return porPatron, "ScreenGui" end
	for _, hijo in ipairs(GUI_JUGADOR:GetChildren()) do
		if hijo:IsA("ScreenGui") then
			for _, nieto in ipairs(hijo:GetChildren()) do
				if nieto:IsA("Frame") then
					local ok, exacto = coincide(nieto.Name, opcion)
					if ok then
						if exacto then return nieto, "Frame" end
						porPatron = porPatron or nieto
					end
				end
			end
		end
	end
	if porPatron then return porPatron, "Frame" end
	return nil, nil
end

-- Aplica un estado (abierto/cerrado) a la instancia resuelta
local function aplicarEstadoA(instancia, tipo, estado)
	if tipo == "ScreenGui" then
		instancia.Enabled = estado
	else
		if estado then
			local sg = instancia:FindFirstAncestorOfClass("ScreenGui")
			if sg then sg.Enabled = true end
		end
		instancia.Visible = estado
	end
end

-- Re-aplica en silencio todos los estados recordados (respawn, recarga…).
-- [S55 · FIX INTEGRACIÓN] Las opciones-puerto (Trofeos) NO se re-aplican: su
-- menú no se re-crea al reaparecer (ResetOnSpawn = false) y re-enviar el
-- estado lo volvía a abrir solo después de cerrarlo con su ✕ o su burbuja.
local function reaplicarEstados()
	for id, estado in pairs(estadoDeseado) do
		local opcion = OPCION_POR_ID[id]
		if opcion and not opcion.esPuerto and (not opcion.ownerSolo or ES_DUENA) then
			local instancia, tipo = buscarInstancia(opcion)
			if instancia then
				aplicarEstadoA(instancia, tipo, estado)
			end
		end
	end
end

--════════════════════════════ MODO BAJOS RECURSOS (anti-lag) ════════════════════════════
-- Motor V1.1 portado del viejo LowResourceMode: sombras, posprocesado decorativo,
-- atmósfera, agua, partículas y luces dinámicas OFF mientras esté activo
-- (100 % reversible). Se controla desde el botón del menú y persiste en la nube
-- con la clave LowResourceMode_Active (la misma que lee el GlobalAudioPreloader
-- para saltarse la precarga de música = ahorro de RAM).
local Lighting = game:GetService("Lighting")
local Terrain = workspace:FindFirstChildOfClass("Terrain")

local BAJOS_VFX = { ParticleEmitter = true, Trail = true, Fire = true, Smoke = true, Sparkles = true }
local BAJOS_LUCES = { PointLight = true, SpotLight = true, SurfaceLight = true }
local BAJOS_POSTFX = { BloomEffect = true, SunRaysEffect = true, DepthOfFieldEffect = true, BlurEffect = true }

local bajosActivo = false
local bajosSnapshot = {
	globalShadows = nil,
	waterWaveSize = nil,
	waterReflectance = nil,
	atmosphere = nil,      -- {inst, density, haze, glare}
	postFX = {},           -- [inst] = enabledOriginal
	disabledVFX = {},      -- [inst] = true (partículas y estelas)
	disabledLights = {},   -- [inst] = true (luces dinámicas)
}
local bajosGuardConn = nil
local bajosLightingConn = nil
local bajosRefresher = nil
local bajosLimpiezaAcum = 0

local function bajosNeutralizarPostFX(inst)
	if BAJOS_POSTFX[inst.ClassName] then
		local efecto = inst
		if bajosSnapshot.postFX[inst] == nil then
			bajosSnapshot.postFX[inst] = efecto.Enabled
		end
		efecto.Enabled = false
	end
end

local function bajosBarrerUnaVez()
	for _, inst in ipairs(workspace:GetDescendants()) do
		local cn = inst.ClassName
		if BAJOS_VFX[cn] then
			local emisor = inst
			if emisor.Enabled then
				emisor.Enabled = false
				bajosSnapshot.disabledVFX[inst] = true
			end
		elseif BAJOS_LUCES[cn] then
			local luz = inst
			if luz.Enabled then
				luz.Enabled = false
				bajosSnapshot.disabledLights[inst] = true
			end
		end
	end
end

local function aplicarBajos()
	if bajosActivo then return end
	bajosActivo = true

	bajosSnapshot.globalShadows = Lighting.GlobalShadows
	Lighting.GlobalShadows = false

	if Terrain then
		bajosSnapshot.waterWaveSize = Terrain.WaterWaveSize
		bajosSnapshot.waterReflectance = Terrain.WaterReflectance
		Terrain.WaterWaveSize = 0
		Terrain.WaterReflectance = 0
	end

	for _, inst in ipairs(Lighting:GetChildren()) do
		bajosNeutralizarPostFX(inst)
	end

	local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmos then
		bajosSnapshot.atmosphere = { inst = atmos, density = atmos.Density, haze = atmos.Haze, glare = atmos.Glare }
		atmos.Density = 0
		atmos.Haze = 0
		atmos.Glare = 0
	end

	bajosBarrerUnaVez()

	-- Guardián: efectos nuevos que cree el juego (habilidades, rondas...)
	bajosGuardConn = workspace.DescendantAdded:Connect(function(inst)
		local cn = inst.ClassName
		if BAJOS_VFX[cn] then
			local emisor = inst
			if emisor.Enabled then
				emisor.Enabled = false
				bajosSnapshot.disabledVFX[inst] = true
			end
		elseif BAJOS_LUCES[cn] then
			local luz = inst
			if luz.Enabled then
				luz.Enabled = false
				bajosSnapshot.disabledLights[inst] = true
			end
		end
	end)

	bajosLightingConn = Lighting.ChildAdded:Connect(function(inst)
		if BAJOS_POSTFX[inst.ClassName] then
			task.defer(function()
				if bajosActivo and inst.Parent then
					bajosNeutralizarPostFX(inst)
				end
			end)
		end
	end)

	-- Refuerzo cada 2 s: el sistema de entornos del juego reconfigura
	-- atmósfera y efectos en vivo; los volvemos a neutralizar.
	bajosRefresher = task.spawn(function()
		while bajosActivo do
			task.wait(2)
			Lighting.GlobalShadows = false
			for _, inst in ipairs(Lighting:GetChildren()) do
				bajosNeutralizarPostFX(inst)
			end
			local atmosAhora = Lighting:FindFirstChildOfClass("Atmosphere")
			if atmosAhora then
				atmosAhora.Density = 0
				atmosAhora.Haze = 0
				atmosAhora.Glare = 0
			end
			if Terrain then
				Terrain.WaterWaveSize = 0
				Terrain.WaterReflectance = 0
			end
			-- soltar referencias de instancias destruidas (anti-fuga)
			bajosLimpiezaAcum += 2
			if bajosLimpiezaAcum >= 30 then
				bajosLimpiezaAcum = 0
				for inst in pairs(bajosSnapshot.disabledVFX) do
					if not inst.Parent then bajosSnapshot.disabledVFX[inst] = nil end
				end
				for inst in pairs(bajosSnapshot.disabledLights) do
					if not inst.Parent then bajosSnapshot.disabledLights[inst] = nil end
				end
				for inst in pairs(bajosSnapshot.postFX) do
					if not inst.Parent then bajosSnapshot.postFX[inst] = nil end
				end
			end
		end
	end)

	JUGADOR:SetAttribute("LowResourceMode", true)
	print("[BAJOS RECURSOS] Modo ACTIVADO: sombras, posprocesado, partículas, luces y agua reducidos.")
end

local function revertirBajos()
	if not bajosActivo then return end
	bajosActivo = false

	if bajosGuardConn then bajosGuardConn:Disconnect(); bajosGuardConn = nil end
	if bajosLightingConn then bajosLightingConn:Disconnect(); bajosLightingConn = nil end
	if bajosRefresher then
		task.cancel(bajosRefresher)
		bajosRefresher = nil
	end

	if bajosSnapshot.globalShadows ~= nil then
		Lighting.GlobalShadows = bajosSnapshot.globalShadows
		bajosSnapshot.globalShadows = nil
	end

	if Terrain and bajosSnapshot.waterWaveSize ~= nil then
		Terrain.WaterWaveSize = bajosSnapshot.waterWaveSize
		Terrain.WaterReflectance = bajosSnapshot.waterReflectance
		bajosSnapshot.waterWaveSize = nil
		bajosSnapshot.waterReflectance = nil
	end

	for inst, estabaEncendido in pairs(bajosSnapshot.postFX) do
		if inst.Parent and inst:IsA("PostEffect") then
			(inst).Enabled = estabaEncendido
		end
	end
	table.clear(bajosSnapshot.postFX)

	if bajosSnapshot.atmosphere and bajosSnapshot.atmosphere.inst.Parent then
		local atmos = bajosSnapshot.atmosphere.inst
		atmos.Density = bajosSnapshot.atmosphere.density
		atmos.Haze = bajosSnapshot.atmosphere.haze
		atmos.Glare = bajosSnapshot.atmosphere.glare
	end
	bajosSnapshot.atmosphere = nil

	for inst in pairs(bajosSnapshot.disabledVFX) do
		if inst.Parent then
			(inst).Enabled = true
		end
	end
	table.clear(bajosSnapshot.disabledVFX)

	for inst in pairs(bajosSnapshot.disabledLights) do
		if inst.Parent then
			(inst).Enabled = true
		end
	end
	table.clear(bajosSnapshot.disabledLights)

	JUGADOR:SetAttribute("LowResourceMode", nil)
	print("[BAJOS RECURSOS] Modo DESACTIVADO: gráficos restaurados.")
end

-- Pastilla ON/OFF del botón (el botón se crea más abajo, en crearBotonOpcion).
-- estadosModo[id] = TextLabel de la pastilla; chipsModo[id] = su fondo (solo estilo).
local estadosModo = {}
local chipsModo = {}
local function actualizarBotonBajos()
	local etiqueta = estadosModo["bajos"]
	if not etiqueta or not etiqueta.Parent then return end
	local chip = chipsModo["bajos"]
	if bajosActivo then
		etiqueta.Text = "ON"
		etiqueta.TextColor3 = COLOR_VERDE
		if chip then
			chip.BackgroundColor3 = COLOR_VERDE
			chip.BackgroundTransparency = 0.82
		end
	else
		etiqueta.Text = "OFF"
		etiqueta.TextColor3 = COLOR_APAGADO
		if chip then
			chip.BackgroundColor3 = THEME.Border
			chip.BackgroundTransparency = 0.55
		end
	end
end

local function fijarBajosRecursos(activo, silencioso)
	if activo then
		aplicarBajos()
	else
		revertirBajos()
	end
	guardarEnNube("LowResourceMode_Active", activo)
	actualizarBotonBajos()
	if not silencioso then
		pcall(function() puente:Fire("bajos") end)
		toast(activo and "Bajos Recursos ON — gráficos reducidos para ganar FPS"
			or "Bajos Recursos OFF — gráficos restaurados")
	end
end

local function alternarBajosRecursos()
	fijarBajosRecursos(not bajosActivo, false)
end

--════════════════════════════ FILAS DE OPCIÓN ════════════════════════════
local ANCHO_CHIP = 40 -- pastilla ON/OFF de los modos

local function crearBotonOpcion(opcion, orden)
	-- las filas solo-dueña conservan su borde dorado (0.6) también tras el hover
	local variante = opcion.ownerSolo
		and { fill = THEME.Card, border = COLOR_DORADO, text = THEME.Text, borderTransparency = 0.6 } or "card"
	local boton = button(listaContenido, {
		Name = "Op_" .. opcion.id, Size = UDim2.new(1, 0, 0, ALTO_FILA), Text = "", LayoutOrder = orden,
		Radius = RADIUS_CARD, ZIndex = 102 }, variante)

	-- glifo dentro de su columna (28 px) sobre una baldosa suave
	local tamBadge = ES_TACTIL and 30 or 26
	local badge = new("Frame", { Name = "Icono", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(tamBadge, tamBadge), BackgroundColor3 = THEME.Elevated, BackgroundTransparency = 0.1,
		BorderSizePixel = 0, ZIndex = 103 }, boton)
	corner(badge, 8)
	new("TextLabel", { Name = "Glyph", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = FONT_TITLE,
		Text = opcion.icono, TextSize = ES_TACTIL and 17 or 16,
		TextColor3 = opcion.ownerSolo and COLOR_DORADO or THEME.Accent, ZIndex = 104 }, badge)

	-- nombre de la opción (a la derecha queda sitio para la pastilla si es un modo)
	local xTexto = 8 + ANCHO_GLYPH + 8
	local reservaDerecha = opcion.esModo and (ANCHO_CHIP + 8 + 10) or 10
	new("TextLabel", { Name = "Texto", BackgroundTransparency = 1, Position = UDim2.new(0, xTexto, 0, 0),
		Size = UDim2.new(1, -(xTexto + reservaDerecha), 1, 0), Font = FONT_TITLE, Text = opcion.texto,
		TextColor3 = THEME.Text, TextSize = TAM_TEXTO, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 103 }, boton)

	-- pastilla ON/OFF para los modos
	if opcion.esModo then
		local chip = new("Frame", { Name = "Estado", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(ANCHO_CHIP, 22), BackgroundColor3 = THEME.Border, BackgroundTransparency = 0.55,
			BorderSizePixel = 0, ZIndex = 103 }, boton)
		corner(chip, 11)
		local etiquetaEstado = new("TextLabel", { Name = "Texto", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
			Font = FONT_TITLE, Text = "OFF", TextColor3 = COLOR_APAGADO, TextSize = 11, ZIndex = 104 }, chip)
		estadosModo[opcion.id] = etiquetaEstado
		chipsModo[opcion.id] = chip
	end
	return boton
end

local function activarOpcion(opcion)
	if opcion.esPuerto then
		-- Opción-puerto (Trofeos): no hay ScreenGui que buscar. El menú
		-- destino escucha el puente y se abre/cierra solo con el estado.
		local nuevo = not estadoDeseado[opcion.id]
		estadoDeseado[opcion.id] = nuevo
		pcall(function() puente:Fire(opcion.id, nuevo) end)
		guardarEnNube("GUIHub_On_" .. opcion.id, nuevo)
		toast(("%s %s"):format(opcion.texto, nuevo and "abierto" or "cerrado"))
		print(("[GUIHub v5.1] %s → %s (puerto)"):format(opcion.texto, nuevo and "abierto" or "cerrado"))
		return
	end

	-- puente para scripts que escuchan
	pcall(function() puente:Fire(opcion.id) end)

	local instancia, tipo = buscarInstancia(opcion)
	if not instancia then
		toast("No encontré la GUI de " .. opcion.texto .. " (dueña: botón ⓘ del menú)")
		warn(("[GUIHub v5.1] GUI no encontrada para '%s' · nombre exacto: %s · patrones: %s")
			:format(opcion.texto, tostring(opcion.nombre), table.concat(opcion.patrones or {}, ", ")))
		return
	end

	local nuevo
	if tipo == "ScreenGui" then
		nuevo = not instancia.Enabled
	else
		nuevo = not instancia.Visible
	end
	aplicarEstadoA(instancia, tipo, nuevo)

	-- [FIX GUARDADO] recordar el estado y subirlo a la nube
	estadoDeseado[opcion.id] = nuevo
	guardarEnNube("GUIHub_On_" .. opcion.id, nuevo)

	toast(("%s %s"):format(opcion.texto, nuevo and "abierto" or "cerrado"))
	print(("[GUIHub v5.1] %s → %s (%s)"):format(opcion.texto, instancia.Name,
		nuevo and "abierto" or "cerrado"))
end

-- Crear los botones (las opciones solo-dueña NO existen para los demás)
local opcionesVisibles = 0
local orden = 1
for _, opcion in ipairs(OPCIONES) do
	if not opcion.ownerSolo or ES_DUENA then
		local boton = crearBotonOpcion(opcion, orden)
		if opcion.esModo then
			boton.Activated:Connect(function()
				alternarBajosRecursos()
			end)
		else
			boton.Activated:Connect(function()
				activarOpcion(opcion)
			end)
		end
		orden += 1
		opcionesVisibles += 1
	end
end
actualizarBotonBajos()

-- Botón cerrar (✕) en la cabecera
local botonCerrar = iconButton(cabecera, "✕", 0)

--════════════════════════════ VENTANA NOMBRES (solo dueña) ════════════════════════════
local ventanaNombres = nil
local nombresLista = nil
local function listarNombres()
	local lineas = {}
	for _, hijo in ipairs(GUI_JUGADOR:GetChildren()) do
		local estado = ""
		if hijo:IsA("ScreenGui") then
			estado = hijo.Enabled and " [ON]" or " [off]"
		elseif hijo:IsA("Frame") then
			estado = hijo.Visible and " [ON]" or " [off]"
		end
		table.insert(lineas, hijo.Name .. " (" .. hijo.ClassName .. ")" .. estado)
		if hijo:IsA("ScreenGui") then
			for _, nieto in ipairs(hijo:GetChildren()) do
				if nieto:IsA("Frame") then
					table.insert(lineas, "   └ " .. nieto.Name .. " (Frame)"
						.. (nieto.Visible and " [ON]" or " [off]"))
				end
			end
		end
	end
	return lineas
end

-- se crea una sola vez y se rellena en cada apertura (sin fugas de conexiones)
local function abrirVentanaNombres()
	local vpAhora = gui.AbsoluteSize
	local ancho, alto = math.min(340, vpAhora.X - 20), math.min(320, vpAhora.Y - 60)
	if not ventanaNombres then
		ventanaNombres = new("Frame", {
			Name = "VentanaNombres", AnchorPoint = Vector2.new(0, 0), Size = UDim2.fromOffset(ancho, alto),
			BackgroundColor3 = THEME.Bg, BackgroundTransparency = THEME.BgTrans, ZIndex = 108,
		}, gui)
		corner(ventanaNombres, RADIUS_PANEL)
		stroke(ventanaNombres, COLOR_DORADO, 1, 0.3)
		new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, ventanaNombres)
		local barra = new("Frame", { Name = "Cabecera", BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, ALTO_CABECERA),
			BackgroundColor3 = THEME.Elevated, BackgroundTransparency = 0.04, LayoutOrder = 1, ZIndex = 109 }, ventanaNombres)
		new("TextLabel", { Name = "Titulo", BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 0),
			Size = UDim2.new(1, -52, 1, 0), Font = FONT_TITLE, Text = "GUIs en PlayerGui (nombres reales)",
			TextColor3 = COLOR_DORADO, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 110 }, barra)
		iconButton(barra, "✕", 0).Activated:Connect(function() ventanaNombres.Visible = false end)
		makeDraggable(barra, ventanaNombres, gui, nil)
		local cuerpo = new("Frame", { Name = "Cuerpo", BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, -(ALTO_CABECERA + 56)), LayoutOrder = 2, ZIndex = 109 }, ventanaNombres)
		padding(cuerpo, 12, 12, 12, 4)
		nombresLista = new("ScrollingFrame", { Name = "Lista", BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0), CanvasSize = UDim2.new(), -- el alto se fija al rellenar la lista
			ScrollBarThickness = 4, ScrollBarImageColor3 = THEME.Accent, ScrollBarImageTransparency = 0.3,
			ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 109 }, cuerpo)
		new("UIListLayout", { Padding = UDim.new(0, 2) }, nombresLista)
		section(nombresLista, "Copia estos nombres en OPCIONES", 0)
		local pie = new("Frame", { Name = "Pie", BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 56), LayoutOrder = 3, ZIndex = 109 }, ventanaNombres)
		padding(pie, 12, 10, 12, 12)
		button(pie, { Name = "Imprimir", Size = UDim2.new(1, 0, 1, 0), Text = "Imprimir en Output (para copiar)",
			TextSize = 13, ZIndex = 110 }, "primary").Activated:Connect(function()
			print("═══ [GUIHub v5.1] GUIs en PlayerGui ═══")
			for _, linea in ipairs(listarNombres()) do
				print("   " .. linea)
			end
			print("═══ fin — copia esto y ajústalo en OPCIONES ═══")
			toast("Listado impreso en el Output")
		end)
		ventanaNombres.Position = UDim2.fromOffset(math.floor((vpAhora.X - ancho) / 2), math.floor((vpAhora.Y - alto) / 2))
	end
	ventanaNombres.Size = UDim2.fromOffset(ancho, alto)
	for _, hijo in ipairs(nombresLista:GetChildren()) do
		if hijo:IsA("TextLabel") then hijo:Destroy() end
	end
	local lineas = listarNombres()
	for _, linea in ipairs(lineas) do
		new("TextLabel", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -8, 0, 18), Font = FONT_BODY,
			Text = linea, TextColor3 = THEME.Text, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 110 }, nombresLista)
	end
	-- lienzo = sección (26 + 2) + una línea de 18 px (+2) por nombre
	nombresLista.CanvasSize = UDim2.new(0, 0, 0, 28 + #lineas * 20)
	ventanaNombres.Visible = true
	clampToScreen(ventanaNombres, gui)
end

if ES_DUENA then
	iconButton(cabecera, "ⓘ", 1).Activated:Connect(function()
		if ventanaNombres and ventanaNombres.Visible then
			ventanaNombres.Visible = false
			return
		end
		abrirVentanaNombres()
	end)
end

--════════════════════════════ ABRIR / CERRAR / POSICIONAR PANEL ════════════════════════════
local panelAbierto = false
local setPanel = windowAnimator(panel, panelEscala)
local MARGEN = 8

-- Coloca el panel junto a la píldora, SIEMPRE dentro de la pantalla: debajo si
-- cabe, si no encima, y en pantallas bajas al lado (así nunca tapa la píldora).
local function reposicionarPanel()
	local vpAhora = gui.AbsoluteSize
	local absPos, absTam = pill.AbsolutePosition, pill.AbsoluteSize
	local altoPanel = panel.AbsoluteSize.Y / math.max(panelEscala.Scale, 0.01)
	local x = math.clamp(absPos.X + absTam.X / 2 - anchoPanel / 2, MARGEN, math.max(MARGEN, vpAhora.X - anchoPanel - MARGEN))
	local y
	local abajo, arriba = absPos.Y + absTam.Y + MARGEN, absPos.Y - MARGEN - altoPanel
	if abajo + altoPanel <= vpAhora.Y - MARGEN then
		y = abajo
	elseif arriba >= MARGEN then
		y = arriba
	else
		local izquierda, derecha = absPos.X - MARGEN - anchoPanel, absPos.X + absTam.X + MARGEN
		if izquierda >= MARGEN then
			x = izquierda
		elseif derecha + anchoPanel <= vpAhora.X - MARGEN then
			x = derecha
		end
		y = absPos.Y
	end
	panel.Position = UDim2.fromOffset(
		math.clamp(x, MARGEN, math.max(MARGEN, vpAhora.X - anchoPanel - MARGEN)),
		math.clamp(y, MARGEN, math.max(MARGEN, vpAhora.Y - altoPanel - MARGEN)))
end

local function alternarPanel()
	panelAbierto = not panelAbierto
	setPanel(panelAbierto)
	if panelAbierto then
		reposicionarPanel()
		-- un frame después el AutomaticSize ya conoce la altura real
		RunService.RenderStepped:Once(function()
			if panelAbierto then reposicionarPanel() end
		end)
	elseif ventanaNombres then
		ventanaNombres.Visible = false
	end
end

botonCerrar.Activated:Connect(function()
	if panelAbierto then alternarPanel() end
end)

-- ESC también cierra
UserInputService.InputBegan:Connect(function(entrada, procesado)
	if procesado then return end
	if entrada.KeyCode == Enum.KeyCode.Escape and panelAbierto then
		alternarPanel()
	end
end)

--════════════════════════════ ARRASTRE + CLIC DE LA PÍLDORA ════════════════════════════
-- Clic/toque corto (menos de 12 px de movimiento) = abrir/cerrar menú.
-- Más que eso = arrastrar la píldora (y guardar su posición en la nube).
local arrastrando = false
local movio = false
local inicioArrastre = nil
local posInicial = nil

pill.InputBegan:Connect(function(entrada)
	if arrastrando then return end -- segundo dedo: ignorar
	if entrada.UserInputType == Enum.UserInputType.MouseButton1
		or entrada.UserInputType == Enum.UserInputType.Touch then
		arrastrando = true
		movio = false
		inicioArrastre = entrada.Position
		posInicial = pill.Position
	end
end)

UserInputService.InputChanged:Connect(function(entrada)
	if not arrastrando then return end
	if entrada.UserInputType == Enum.UserInputType.MouseMovement
			or entrada.UserInputType == Enum.UserInputType.Touch then
		local delta = entrada.Position - inicioArrastre
		if math.abs(delta.X) + math.abs(delta.Y) > UMBRAL_ARRASTRE then
			movio = true
		end
		if movio then
			local vpAhora = gui.AbsoluteSize
			local x = math.clamp(posInicial.X.Offset + delta.X, 28, math.max(28, vpAhora.X - 28))
			local y = math.clamp(posInicial.Y.Offset + delta.Y, 28, math.max(28, vpAhora.Y - 28))
			pill.Position = UDim2.new(0, x, 0, y)
			if panelAbierto then reposicionarPanel() end
		end
	end
end)

UserInputService.InputEnded:Connect(function(entrada)
	if entrada.UserInputType == Enum.UserInputType.MouseButton1
		or entrada.UserInputType == Enum.UserInputType.Touch then
		if arrastrando then
			arrastrando = false
			if movio then
				guardarEnNube("GUIHub_PillX", pill.Position.X.Offset)
				guardarEnNube("GUIHub_PillY", pill.Position.Y.Offset)
			end
		end
	end
end)

-- .Activated = UN solo disparo garantizado por clic/toque (el fix del
-- «hay que darle varios clics»). Si acabó de ser un arrastre, no alterna.
pill.Activated:Connect(function()
	if movio then return end
	alternarPanel()
end)

--════════════════════════════ RESPONSIVO (rotar / cambiar pantalla) ════════════════════════════
local function ajustarAlViewport()
	local vpAhora = gui.AbsoluteSize
	-- ancho del menú: 30 % de la pantalla, entre 240 y 320 px
	anchoPanel = math.clamp(math.floor(vpAhora.X * 0.3), 240, 320)
	panel.Size = UDim2.new(0, anchoPanel, 0, 0)
	-- tope de alto de la lista: si no entra, hace scroll (el panel nunca pasa de la pantalla)
	listaAlturaTope.MaxSize = Vector2.new(math.huge,
		math.max(120, math.min(math.floor(vpAhora.Y * 0.56), vpAhora.Y - ALTO_CABECERA - 16)))
	-- píldora siempre dentro de la pantalla
	local pos = pill.Position
	pill.Position = UDim2.new(0, math.clamp(pos.X.Offset, 28, math.max(28, vpAhora.X - 28)),
		0, math.clamp(pos.Y.Offset, 28, math.max(28, vpAhora.Y - 28)))
	if panelAbierto then reposicionarPanel() end
end

gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustarAlViewport)
ajustarAlViewport()

--════════════════════════════ NUBE: CARGA DE ESTADOS GUARDADOS ════════════════════════════
task.spawn(function()
	local remotesRaiz = ReplicatedStorage:WaitForChild("remotes", 20)
	if not remotesRaiz then return end
	saveConfigEvent = remotesRaiz:WaitForChild("SaveGUIConfig", 10)
	local getFunc = remotesRaiz:WaitForChild("GetGUIConfigs", 10)
	if not getFunc then return end

	local ok, data = pcall(function() return getFunc:InvokeServer() end)
	if not ok or type(data) ~= "table" then return end

	-- 1) estados abierto/cerrado de las opciones
	local cargados = {}
	for _, opcion in ipairs(OPCIONES) do
		local v = data["GUIHub_On_" .. opcion.id]
		if v ~= nil then
			estadoDeseado[opcion.id] = (v == true)
			table.insert(cargados, ("%s=%s"):format(opcion.id, v == true and "on" or "off"))
		end
	end
	if #cargados > 0 then
		print("[GUIHub v5.1] Nube: " .. table.concat(cargados, ", "))
		reaplicarEstados()
	end

	-- 2) posición guardada de la píldora
	local px, py = data["GUIHub_PillX"], data["GUIHub_PillY"]
	if type(px) == "number" and type(py) == "number" then
		local vpAhora = gui.AbsoluteSize
		local x = math.clamp(px, 28, math.max(28, vpAhora.X - 28))
		local y = math.clamp(py, 28, math.max(28, vpAhora.Y - 28))
		pill.Position = UDim2.new(0, x, 0, y)
		if panelAbierto then reposicionarPanel() end
	end

	-- 3) Bajos Recursos: aplicar el estado guardado del jugador
	--    (misma clave que usaba la píldora vieja: quien lo tenía ON
	--    sigue con él ON, y el preloader de música sigue enterándose).
	local bajosGuardado = data["LowResourceMode_Active"] == true
	if bajosGuardado and not bajosActivo then
		fijarBajosRecursos(true, true)
	end

	-- 4) Aviso ÚNICO por FPS bajo (criterio del modo V1.1: promedio < 25
	--    FPS, medido a los 12 s de entrar con ventana de 8 s).
	if data["LowResourceMode_Prompted"] ~= true and not bajosGuardado then
		task.delay(12, function()
			if bajosActivo then return end
			local frames, t0 = 0, os.clock()
			local conn
			conn = RunService.RenderStepped:Connect(function()
				if bajosActivo then
					conn:Disconnect()
					return
				end
				frames += 1
				local transcurrido = os.clock() - t0
				if transcurrido >= 8 then
					conn:Disconnect()
					local fpsPromedio = frames / transcurrido
					if fpsPromedio < 25 then
						guardarEnNube("LowResourceMode_Prompted", true)
						toast("¿Equipo lento? Activa Bajos Recursos en este menú")
						-- pulso dorado suave de la píldora para llamar la atención
						task.spawn(function()
							for _ = 1, 3 do
								local t1 = TweenService:Create(pillBorde, TweenInfo.new(0.35),
									{ Thickness = 5, Color = COLOR_DORADO, Transparency = 0 })
								t1:Play()
								t1.Completed:Wait()
								local t2 = TweenService:Create(pillBorde, TweenInfo.new(0.35),
									{ Thickness = 1, Color = THEME.Border, Transparency = 1 })
								t2:Play()
								t2.Completed:Wait()
							end
						end)
						print(string.format("[BAJOS RECURSOS] FPS promedio %.1f: sugerencia mostrada.", fpsPromedio))
					end
				end
			end)
		end)
	end
end)

--════════════════════════════ RE-APLICAR TRAS RESPAWN ════════════════════════════
-- Los scripts de las GUIs (Habilidades, Amy Skins…) se re-ejecutan en cada
-- respawn y re-crean sus GUIs ABIERTAS. Cuando eso pasa, el GUIHub vuelve
-- a aplicar en silencio los estados que la dueña dejó (y re-envía por el
-- puente el estado de las opciones-puerto, p. ej. Trofeos).
GUI_JUGADOR.ChildAdded:Connect(function(hijo)
	task.delay(0.25, function()
		if hijo.Parent then reaplicarEstados() end
	end)
	task.delay(1.0, function()
		if hijo.Parent then reaplicarEstados() end
	end)
end)

-- Al arrancar: reintentos mientras las GUIs terminan de cargar
task.spawn(function()
	for _ = 1, 40 do
		reaplicarEstados()
		task.wait(0.5)
	end
end)

--════════════════════════════ ARRANQUE / DIAGNÓSTICO ════════════════════════════
print(("[GUIHub v5.1] Listo para %s · dueña: %s · táctil: %s · opciones: %d (%s)")
	:format(JUGADOR.Name, ES_DUENA and "SÍ" or "no", ES_TACTIL and "sí" or "no", opcionesVisibles,
		ES_DUENA and "TODAS (dueña)" or "solo Bajos Recursos"))

task.delay(6, function()
	local nombres = {}
	for _, hijo in ipairs(GUI_JUGADOR:GetChildren()) do
		if hijo ~= gui then table.insert(nombres, hijo.Name) end
	end
	print("[GUIHub v5.1] GUIs cargadas a los 6s: " .. (#nombres > 0 and table.concat(nombres, ", ") or "(ninguna)"))
	if ES_DUENA then
		print("[GUIHub v5.1] Si algún botón dice 'no encontré la GUI', usa el botón ⓘ del menú para ver los nombres exactos.")
	end
end)
