--[=[
................................................................................
 GUIHub v4.1 · Centro de menús AUTOCONSTRUIDO (reemplaza al v2 y v3)
................................................................................
 UBICACIÓN: StarterPlayer > StarterPlayerScripts > GUIHub_v4  (LocalScript)
 ARGON:      Client/GUIHub_v4.client.luau — REEMPLAZA al v2/v3
             (borrá Client/GUIHub.client.luau y GUIHub_v3 si los tenés)

 ARREGLA (respecto al v2/v3 — lo que reportó la dueña):
   1) GUARDA EL ESTADO: si cerrás «Habilidades» o «Skins de Amy» y reaparecés
      (cada ronda te teletransporta = respawn), el GUIHub vuelve a cerrar
      solas las GUIs que dejaste cerradas. También se guarda EN LA NUBE
      (clave GUIHub_On_<id> con el sistema SaveGUIConfig del juego), así
      al reentrar al juego siguen como las dejaste.
   2) SKINS DE AMY ya no esconde el «Control de cara»: el v2 buscaba la
      GUI por el patrón «amy», que también matchea a AmyExpressionsSelector.
      Ahora cada opción tiene NOMBRE EXACTO + patrones + lista de exclusión.
   3) EL MARTILLO ABRE AL PRIMER TOQUE: la píldora ahora es un TextButton
      de verdad (evento Activated, un solo disparo garantizado) y el umbral
      de arrastre subió de 6 a 12 px (antes, un toque táctil con 6 px de
      temblor contaba como «arrastre» y no abría nada). En táctil la
      píldora es más grande (54 px) para que el dedo no falle.
   4) AJUSTADO A MÓVILES: el ancho del menú se calcula de la pantalla
      (máx. 300 px, mínimo 220, 92% en pantallas chicas), los botones son
      más altos en táctil, la lista hace SCROLL si no entra, el toast y la
      ventana Nombres se acortan solos, y al rotar el teléfono todo se
      re-encuadra dentro de la pantalla.
   5) Posición de la píldora guardada en la nube (GUIHub_PillX/Y).

 OPCIONES SOLO DUEÑA: «Martillo», «Música», «Skins de Amy», «Control de cara» y
 «Diagnóstico» solo existen para la dueña (ownerSolo = true en OPCIONES).

 PUENTE para tus scripts (igual que antes):
   ReplicatedStorage.GUIHub_Toggle (BindableEvent) se dispara con el id
   de la opción al pulsarla.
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
local OPCIONES = {
	{ id = "martillo", texto = "Martillo",        icono = ">", ownerSolo = true, nombre = "PlayerHammerGUI",       patrones = { "playerhammer", "martillo", "hammer" },      excluir = { "notification" } },
	{ id = "loadout",  texto = "Habilidades",         icono = ">", ownerSolo = false, nombre = "CharacterLoadoutGUI",    patrones = { "loadout", "arsenal", "armario" },           excluir = {} },
	{ id = "camara",   texto = "Cámara",          icono = ">", ownerSolo = false, nombre = "OM_Reticle",             patrones = { "reticle", "camara", "camera" },             excluir = {} },
	{ id = "bajos",    texto = "Bajos Recursos",  icono = ">", ownerSolo = false, esModo = true }, -- anti-lag: motor integrado más abajo, para todos
	{ id = "musica",   texto = "Música",          icono = ">", ownerSolo = true,  nombre = "EnhancedMusicTestGUI",   patrones = { "musica", "music", "jukebox", "radio" },     excluir = {} },
	{ id = "skins",    texto = "Skins de Amy",    icono = ">", ownerSolo = true,  nombre = "AmyVariantSelector",     patrones = { "amyvariant" },                              excluir = { "expression", "express" } },
	{ id = "cara",     texto = "Control de cara", icono = ">", ownerSolo = true,  nombre = "AmyExpressionsSelector", patrones = { "amyexpression", "expresion", "face" },      excluir = { "variant" } },
	{ id = "diag",     texto = "Diagnóstico",     icono = ">", ownerSolo = true,  nombre = "HitboxDebugGUI",         patrones = { "hitboxdebug", "diagnostico" },              excluir = {} },
}

--════════════════════════════ MÓVIL / TAMAÑOS ════════════════════════════
local ES_TACTIL = UserInputService.TouchEnabled
local TAM_PILDORA    = ES_TACTIL and 54 or 46
local ALTO_BOTON     = ES_TACTIL and 46 or 42
local TAM_TEXTO      = ES_TACTIL and 15 or 14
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

--════════════════════════════ COLORES BASE ════════════════════════════
local COLOR_FONDO   = Color3.fromRGB(20, 16, 31)   -- vacío oscuro
local COLOR_PANEL   = Color3.fromRGB(27, 21, 40)
local COLOR_BOTON   = Color3.fromRGB(38, 29, 58)
local COLOR_BORDE   = Color3.fromRGB(107, 79, 160)
local COLOR_TEXTO   = Color3.fromRGB(243, 238, 255)
local COLOR_ACENTO  = Color3.fromRGB(192, 132, 252) -- violeta
local COLOR_DORADO  = Color3.fromRGB(255, 209, 102) -- opciones de la dueña

--════════════════════════════ AYUDANTE DE INSTANCIAS ════════════════════════════
local function nueva(clase, props, padre)
	local obj = Instance.new(clase)
	for k, v in pairs(props) do
		obj[k] = v
	end
	obj.Parent = padre
	return obj
end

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

--════════════════════════════ SCREENGUI + PÍLDORA ════════════════════════════
local gui = nueva("ScreenGui", {
	Name = "GUIHub_v4",
	ResetOnSpawn = false,
	DisplayOrder = 100, -- por encima de las demás para que nada la tape
}, GUI_JUGADOR)

local camara = workspace.CurrentCamera
local vp = (camara and camara.ViewportSize) or Vector2.new(900, 600)

-- Píldora = TextButton de verdad: .Activated dispara UNA vez por toque,
-- con ratón o con el dedo (el v3 medía el temblor del dedo y fallaba).
local pill = nueva("TextButton", {
	Name = "Pildora",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0, vp.X - 70, 0, math.floor(vp.Y * 0.55)),
	Size = UDim2.new(0, TAM_PILDORA, 0, TAM_PILDORA),
	BackgroundColor3 = COLOR_FONDO,
	AutoButtonColor = false,
	Text = "",
	ZIndex = 2,
}, gui)
nueva("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)
local pillBorde = nueva("UIStroke", { Color = COLOR_BORDE, Thickness = 2, Transparency = 0.15 }, pill)
nueva("TextLabel", {
	Name = "Icono",
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 1, 0),
	Font = Enum.Font.FredokaOne,
	Text = "»",
	TextSize = ES_TACTIL and 28 or 26,
	TextColor3 = COLOR_ACENTO,
	ZIndex = 3,
}, pill)
local pillEscala = nueva("UIScale", { Scale = 1 }, pill)

--════════════════════════════ TOAST ════════════════════════════
local toastMarco = nueva("Frame", {
	Name = "Toast",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -70),
	Size = UDim2.new(0, 340, 0, 34),
	BackgroundColor3 = COLOR_PANEL,
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 105,
}, gui)
nueva("UICorner", { CornerRadius = UDim.new(0, 10) }, toastMarco)
local toastTexto = nueva("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.new(1, -16, 1, 0),
	Position = UDim2.new(0, 8, 0, 0),
	Font = Enum.Font.GothamMedium,
	TextSize = 13,
	TextColor3 = COLOR_TEXTO,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 106,
}, toastMarco)

local toastToken = 0
local function toast(mensaje)
	toastToken += 1
	local miToken = toastToken
	-- ancho responsivo: nunca más ancho que la pantalla
	toastMarco.Size = UDim2.new(0, math.min(340, math.max(160, gui.AbsoluteSize.X - 24)), 0, 34)
	toastTexto.Text = mensaje
	toastMarco.Visible = true
	toastMarco.BackgroundTransparency = 1
	TweenService:Create(toastMarco, TweenInfo.new(0.18), { BackgroundTransparency = 0.08 }):Play()
	task.delay(2.4, function()
		if toastToken ~= miToken then return end
		local t = TweenService:Create(toastMarco, TweenInfo.new(0.3), { BackgroundTransparency = 1 })
		t:Play()
		t.Completed:Wait()
		if toastToken == miToken then toastMarco.Visible = false end
	end)
end

--════════════════════════════ PANEL DEL MENÚ (autoconstruido, responsivo) ════════════════════════════
local panel = nueva("Frame", {
	Name = "PanelMenu",
	AnchorPoint = Vector2.new(0.5, 0),
	BackgroundColor3 = COLOR_PANEL,
	Position = UDim2.new(0.5, 0, 0, 100), -- se recoloca al abrirse
	Size = UDim2.new(0, 250, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	Visible = false,
	ZIndex = 100,
}, gui)
nueva("UICorner", { CornerRadius = UDim.new(0, 16) }, panel)
nueva("UIStroke", { Color = COLOR_BORDE, Thickness = 1.6, Transparency = 0.1 }, panel)
nueva("UIPadding", {
	PaddingTop = UDim.new(0, 10),
	PaddingBottom = UDim.new(0, 12),
	PaddingLeft = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 10),
}, panel)
local panelEscala = nueva("UIScale", { Scale = 1 }, panel)

-- Cabecera
local cabecera = nueva("Frame", {
	Name = "Cabecera",
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 32),
	ZIndex = 101,
	LayoutOrder = 1,
}, panel)
nueva("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.new(1, -90, 1, 0),
	Font = Enum.Font.FredokaOne,
	Text = "El Vacío · Menú",
	TextColor3 = COLOR_ACENTO,
	TextSize = 17,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 102,
}, cabecera)

-- Lista con SCROLL: en pantallas bajas la lista se desplaza en vez de
-- salirse de la pantalla (UISizeConstraint limita su alto).
local listaScroll = nueva("ScrollingFrame", {
	Name = "ListaOpciones",
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 4,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ZIndex = 101,
	LayoutOrder = 2,
}, panel)
local listaAlturaTope = nueva("UISizeConstraint", {
	MaxSize = Vector2.new(math.huge, 400), -- se recalcula con la pantalla
}, listaScroll)
nueva("UIPadding", {
	PaddingRight = UDim.new(0, 4),
}, listaScroll)
nueva("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, listaScroll)

nueva("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, panel)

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

-- Re-aplica en silencio todos los estados recordados (respawn, recarga…)
local function reaplicarEstados()
	for id, estado in pairs(estadoDeseado) do
		local opcion = OPCION_POR_ID[id]
		if opcion and (not opcion.ownerSolo or ES_DUENA) then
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

	if bajosGuardConn then bajosGuardConn:Disconnect() bajosGuardConn = nil end
	if bajosLightingConn then bajosLightingConn:Disconnect() bajosLightingConn = nil end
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

-- Etiqueta ON/OFF del botón (el botón se crea más abajo, en crearBotonOpcion)
local estadosModo = {}
local function actualizarBotonBajos()
	local etiqueta = estadosModo["bajos"]
	if not etiqueta or not etiqueta.Parent then return end
	if bajosActivo then
		etiqueta.Text = "ON"
		etiqueta.TextColor3 = Color3.fromRGB(0, 255, 150)
	else
		etiqueta.Text = "OFF"
		etiqueta.TextColor3 = Color3.fromRGB(140, 140, 155)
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

--════════════════════════════ BOTONES DE OPCIÓN ════════════════════════════
local function crearBotonOpcion(opcion, orden)
	local boton = nueva("TextButton", {
		Name = "Op_" .. opcion.id,
		BackgroundColor3 = COLOR_BOTON,
		Size = UDim2.new(1, 0, 0, ALTO_BOTON),
		Font = Enum.Font.GothamBold,
		Text = "",
		TextSize = TAM_TEXTO,
		AutoButtonColor = true,
		LayoutOrder = orden,
		ZIndex = 102,
	}, listaScroll)
	nueva("UICorner", { CornerRadius = UDim.new(0, 10) }, boton)
	if opcion.ownerSolo then
		nueva("UIStroke", { Color = COLOR_DORADO, Thickness = 1.4, Transparency = 0.15 }, boton)
	else
		nueva("UIStroke", { Color = COLOR_BORDE, Thickness = 1, Transparency = 0.45 }, boton)
	end
	nueva("TextLabel", {
		Name = "Icono",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(0, 26, 1, 0),
		Font = Enum.Font.FredokaOne,
		Text = opcion.icono,
		TextSize = 17,
		ZIndex = 103,
	}, boton)
	nueva("TextLabel", {
		Name = "Texto",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 42, 0, 0),
		Size = UDim2.new(1, -80, 1, 0),
		Font = Enum.Font.GothamBold,
		Text = opcion.texto,
		TextColor3 = COLOR_TEXTO,
		TextSize = TAM_TEXTO,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 103,
	}, boton)
	if opcion.esModo then
		local etiquetaEstado = nueva("TextLabel", {
			Name = "Estado",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, 0),
			Size = UDim2.new(0, 46, 1, 0),
			Font = Enum.Font.FredokaOne,
			Text = "OFF",
			TextColor3 = Color3.fromRGB(140, 140, 155),
			TextSize = TAM_TEXTO,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 103,
		}, boton)
		estadosModo[opcion.id] = etiquetaEstado
	end
	return boton
end

local function activarOpcion(opcion)
	-- puente para scripts que escuchen
	pcall(function() puente:Fire(opcion.id) end)

	local instancia, tipo = buscarInstancia(opcion)
	if not instancia then
		toast("No encontré la GUI de " .. opcion.texto .. " (dueña: botón » arriba)")
		warn(("[GUIHub v4.1] GUI no encontrada para '%s' · nombre exacto: %s · patrones: %s")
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
	print(("[GUIHub v4.1] %s → %s (%s)"):format(opcion.texto, instancia.Name,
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

-- Botón cerrar (✕) en la cabecera
local botonCerrar = nueva("TextButton", {
	Name = "Cerrar",
	BackgroundColor3 = COLOR_BOTON,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 0),
	Size = UDim2.new(0, 30, 0, 30),
	Font = Enum.Font.GothamBold,
	Text = "✕",
	TextColor3 = COLOR_TEXTO,
	TextSize = 14,
	AutoButtonColor = true,
	ZIndex = 102,
}, cabecera)
nueva("UICorner", { CornerRadius = UDim.new(0, 8) }, botonCerrar)

--════════════════════════════ VENTANA NOMBRES (solo dueña) ════════════════════════════
local ventanaNombres = nil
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

if ES_DUENA then
	local botonNombres = nueva("TextButton", {
		Name = "Nombres",
		BackgroundColor3 = COLOR_BOTON,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -36, 0, 0),
		Size = UDim2.new(0, 30, 0, 30),
		Font = Enum.Font.GothamBold,
		Text = "»",
		TextColor3 = COLOR_TEXTO,
		TextSize = 14,
		AutoButtonColor = true,
		ZIndex = 102,
	}, cabecera)
	nueva("UICorner", { CornerRadius = UDim.new(0, 8) }, botonNombres)

	botonNombres.Activated:Connect(function()
		if ventanaNombres and ventanaNombres.Parent then
			ventanaNombres:Destroy()
			ventanaNombres = nil
			return
		end
		-- tamaño responsivo: nunca más grande que la pantalla
		local vpAhora = gui.AbsoluteSize
		local ancho = math.min(340, vpAhora.X - 20)
		local alto = math.min(320, vpAhora.Y - 60)
		ventanaNombres = nueva("Frame", {
			Name = "VentanaNombres",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, ancho, 0, alto),
			BackgroundColor3 = COLOR_PANEL,
			ZIndex = 108,
		}, gui)
		nueva("UICorner", { CornerRadius = UDim.new(0, 14) }, ventanaNombres)
		nueva("UIStroke", { Color = COLOR_DORADO, Thickness = 1.4 }, ventanaNombres)

		nueva("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 8),
			Size = UDim2.new(1, -24, 0, 24),
			Font = Enum.Font.FredokaOne,
			Text = "GUIs en PlayerGui (nombres reales)",
			TextColor3 = COLOR_DORADO,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 109,
		}, ventanaNombres)

		local scroll = nueva("ScrollingFrame", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 38),
			Size = UDim2.new(1, -24, 1, -92),
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 4,
			ZIndex = 109,
		}, ventanaNombres)
		local _layoutScroll = nueva("UIListLayout", { Padding = UDim.new(0, 2) }, scroll)

		for _, linea in ipairs(listarNombres()) do
			nueva("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -8, 0, 18),
				Font = Enum.Font.GothamMedium,
				Text = linea,
				TextColor3 = COLOR_TEXTO,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 109,
			}, scroll)
		end

		local botonImprimir = nueva("TextButton", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -10),
			Size = UDim2.new(1, -24, 0, 32),
			BackgroundColor3 = COLOR_BOTON,
			Font = Enum.Font.GothamBold,
			Text = "Imprimir en Output (para copiar)",
			TextColor3 = COLOR_TEXTO,
			TextSize = 13,
			AutoButtonColor = true,
			ZIndex = 109,
		}, ventanaNombres)
		nueva("UICorner", { CornerRadius = UDim.new(0, 8) }, botonImprimir)
		botonImprimir.Activated:Connect(function()
			print("═══ [GUIHub v4.1] GUIs en PlayerGui ═══")
			for _, linea in ipairs(listarNombres()) do
				print("   " .. linea)
			end
			print("═══ fin — copia esto y ajústalo en OPCIONES ═══")
			toast("Listado impreso en el Output")
		end)
	end)
end

--════════════════════════════ ABRIR / CERRAR / POSICIONAR PANEL ════════════════════════════
local panelAbierto = false

local function reposicionarPanel()
	local absPos = pill.AbsolutePosition
	local absTam = pill.AbsoluteSize
	local vpAhora = gui.AbsoluteSize
	local anchoPanel = panel.AbsoluteSize.X
	local altoPanel = panel.AbsoluteSize.Y
	local margen = anchoPanel / 2 + 6
	local x = math.clamp(absPos.X + absTam.X / 2, margen, math.max(margen, vpAhora.X - margen))
	if absPos.Y + absTam.Y + 8 + altoPanel <= vpAhora.Y - 8 then
		panel.AnchorPoint = Vector2.new(0.5, 0)
		panel.Position = UDim2.new(0, x, 0, absPos.Y + absTam.Y + 8)
	else
		panel.AnchorPoint = Vector2.new(0.5, 1)
		panel.Position = UDim2.new(0, x, 0, absPos.Y - 8)
	end
end

local function alternarPanel()
	panelAbierto = not panelAbierto
	if panelAbierto then
		panel.Visible = true
		panelEscala.Scale = 0.92
		TweenService:Create(panelEscala, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = 1 }):Play()
		-- esperar un frame para que AutomaticSize calcule la altura real
		RunService.RenderStepped:Wait()
		reposicionarPanel()
	else
		panel.Visible = false
		if ventanaNombres and ventanaNombres.Parent then
			ventanaNombres:Destroy()
			ventanaNombres = nil
		end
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

-- brillo al pasar el ratón / pequeño empuje al tocar
pill.MouseEnter:Connect(function()
	TweenService:Create(pillBorde, TweenInfo.new(0.15), { Transparency = 0, Color = COLOR_ACENTO }):Play()
	TweenService:Create(pillEscala, TweenInfo.new(0.15), { Scale = 1.08 }):Play()
end)
pill.MouseLeave:Connect(function()
	TweenService:Create(pillBorde, TweenInfo.new(0.2), { Transparency = 0.15, Color = COLOR_BORDE }):Play()
	TweenService:Create(pillEscala, TweenInfo.new(0.2), { Scale = 1 }):Play()
end)
pill.SelectionImageObject = nil

--════════════════════════════ RESPONSIVO (rotar / cambiar pantalla) ════════════════════════════
local function ajustarAlViewport()
	local vpAhora = gui.AbsoluteSize
	-- ancho del menú: 92% de la pantalla, entre 220 y 300 px
	local ancho = math.clamp(math.floor(vpAhora.X * 0.92), 220, 300)
	panel.Size = UDim2.new(0, ancho, 0, 0)
	-- tope de alto de la lista: si no entra, hace scroll
	listaAlturaTope.MaxSize = Vector2.new(math.huge, math.max(170, math.floor(vpAhora.Y * 0.52)))
	-- píldora siempre dentro de la pantalla
	local pos = pill.Position
	local x = math.clamp(pos.X.Offset, 28, math.max(28, vpAhora.X - 28))
	local y = math.clamp(pos.Y.Offset, 28, math.max(28, vpAhora.Y - 28))
	pill.Position = UDim2.new(0, x, 0, y)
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
		print("[GUIHub v4.1] Nube: " .. table.concat(cargados, ", "))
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
						-- pulso suave de la píldora para llamar la atención
						task.spawn(function()
							for _ = 1, 3 do
								local t1 = TweenService:Create(pillBorde, TweenInfo.new(0.35),
									{ Thickness = 5, Color = COLOR_DORADO })
								t1:Play()
								t1.Completed:Wait()
								local t2 = TweenService:Create(pillBorde, TweenInfo.new(0.35),
									{ Thickness = 2, Color = COLOR_BORDE })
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
-- a aplicar en silencio los estados que la dueña dejó.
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
print(("[GUIHub v4.1] Listo para %s · dueña: %s · táctil: %s · opciones: %d (%s)")
	:format(JUGADOR.Name, ES_DUENA and "SÍ" or "no", ES_TACTIL and "sí" or "no", opcionesVisibles,
		ES_DUENA and "incluye Música/Skins/Cara" or "ocultas Música/Skins/Cara"))

task.delay(6, function()
	local nombres = {}
	for _, hijo in ipairs(GUI_JUGADOR:GetChildren()) do
		if hijo ~= gui then table.insert(nombres, hijo.Name) end
	end
	print("[GUIHub v4.1] GUIs cargadas a los 6s: " .. (#nombres > 0 and table.concat(nombres, ", ") or "(ninguna)"))
	if ES_DUENA then
		print("[GUIHub v4.1] Si algún botón dice 'no encontré la GUI', usa el botón » para ver los nombres exactos.")
	end
end)
