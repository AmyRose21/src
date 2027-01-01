-- ═══════════════════════════════════════════════════════════════════
-- PERSONALIZAR HABILIDADES — V5 «VACÍO DORADO»
-- Diseño original hecho para El Vacío Quebrantado.
-- Contenido: 100% real del juego (tablas extraídas sin retocar del
-- panel original). Nombres de habilidades tal como las muestra el
-- juego. Sin consejos, sin análisis, sin adornos: ver, elegir, equipar.
-- [V5] Iconos reales del juego (puente SKILL_ICONS_MAP del dispatcher
-- + kit del Tails Doll verbatim) y profundidad visual (degradados,
-- placas, halo, hover). Cero emojis.
-- ═══════════════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

-- [S69 · SOLO DUEÑA] "Personalizar habilidades" dejo de ser publico: la dueña
-- (AmyRose) decidio removerlo de las jugadoras normales. Si quien ejecuta el
-- script no es la dueña, se destruye aqui mismo: sin tecla L, sin panel y sin
-- tocar la nube. La validacion de verdad esta en el servidor
-- (DevGUIConfigStore: las claves Loadout_* solo salen hacia la dueña).
-- EN STUDIO NO HAY BYPASS A PROPOSITO: Player1/Player2 de una prueba local se
-- comportan como jugadoras normales, que es justo lo que se quiere probar.
-- Misma regla de identidad que el GUIHub (Client/GUIHub.client.luau).
-- Marca de version en el Output: [LOADOUT V5.1]
local LOADOUT_OWNER_NAMES = { "AmyRose_Dm0", "AmyRose", "Amy" } -- usuario / DisplayName
local LOADOUT_OWNER_USERIDS = { 9052988857 } -- roblox.com/users/9052988857
local function loadoutEsDueno(): boolean
        for _, nombre in ipairs(LOADOUT_OWNER_NAMES) do
                if LocalPlayer.Name:lower() == nombre:lower() or LocalPlayer.DisplayName:lower() == nombre:lower() then
                        return true
                end
        end
        for _, id in ipairs(LOADOUT_OWNER_USERIDS) do
                if id ~= 0 and LocalPlayer.UserId == id then return true end
        end
        return false
end

local existingGui = playerGui:FindFirstChild("CharacterLoadoutGUI")
if existingGui then existingGui:Destroy() end

if not loadoutEsDueno() then
        print("[LOADOUT V5.1] Personalizar habilidades: solo la dueña. Panel desactivado para " .. LocalPlayer.Name)
        script:Destroy()
        return
end
print("[LOADOUT V5.1] Personalizar habilidades cargado para " .. LocalPlayer.Name)

local dataStorage = require(playerGui:WaitForChild("client"):WaitForChild("dataStorage"))
local remotes = ReplicatedStorage:WaitForChild("remotes", 30)
local saveConfigEvent = remotes:WaitForChild("SaveGUIConfig")
local getConfigFunc = remotes:WaitForChild("GetGUIConfigs")

-- [V5] Declaración adelantada: el generador inyecta el contenido REAL
-- (extraído verbatim del dispatcher) más abajo, tras la DATA del panel.
-- Si la inyección faltara, el panel sigue vivo: cae al tile de letra.
local SKILL_ICONS_MAP = {}
local EXE_SLOTS_CONFIG = {}

local KEY_MENU = Enum.KeyCode.L -- Tecla 'L' para abrir el menú de Loadout
local cloudData = {}

pcall(function()
        cloudData = getConfigFunc:InvokeServer() or {}
end)

-- [FIX SALLY] Purga de ranuras muertas: el panel viejo dejaba equipar
-- personalizadas en Slot1/Slot2/Slot5 de Sally, donde hoy viven sus 3
-- habilidades nativas (Escudo, Cambio y Compartir). Una configuración
-- vieja guardada en la nube hacía que el dispatcher creara un dummy en
-- lugar de la nativa y las 3 se rompieran. Se limpian una sola vez.
for _, deadKey in ipairs({
        "Loadout_sally_Slot1",
        "Loadout_sally_Slot2",
        "Loadout_sally_Slot5",
}) do
        if cloudData[deadKey] ~= nil then
                cloudData[deadKey] = nil
                saveConfigEvent:FireServer(deadKey, nil)
        end
end

local savedX = cloudData["LoadoutGui_PosX"]
local savedY = cloudData["LoadoutGui_PosY"]
local isMinimized = cloudData["LoadoutGui_Minimized"] or false
local toggleHotkey = cloudData["LoadoutGui_Hotkey"] or "L"

local startPosition = UDim2.new(0.5, -280, 0.5, -200)
if savedX and savedY then
        startPosition = UDim2.new(savedX, cloudData["LoadoutGui_PosX_Off"] or 0, savedY, cloudData["LoadoutGui_PosY_Off"] or 0)
end

-- ═════════════════ TEMA «VACÍO DORADO» ═════════════════
-- Paleta original: el vacío es oscuro y azul frío; lo único que
-- brilla en él son los anillos. El oro es el único acento.
local C_VACIO  = Color3.fromRGB(11, 14, 20)     -- fondo del velo (overlays)
local C_PANEL  = Color3.fromRGB(18, 23, 33)     -- panel principal
local C_CARTA  = Color3.fromRGB(27, 34, 48)     -- tarjetas elevadas
local C_SEL    = Color3.fromRGB(35, 44, 63)     -- tarjeta seleccionada
local C_ORO    = Color3.fromRGB(255, 201, 51)   -- acento: anillo
local C_ORO_CL = Color3.fromRGB(255, 228, 130)  -- oro claro
local C_TEXTO  = Color3.fromRGB(240, 243, 250)  -- texto principal
local C_SUAVE  = Color3.fromRGB(138, 147, 166)  -- texto secundario
local C_ROJO   = Color3.fromRGB(255, 105, 97)   -- cerrar
local C_CHIP   = Color3.fromRGB(12, 15, 22)     -- fondo de chips/teclas
local C_LINEA  = Color3.fromRGB(52, 61, 79)     -- borde neutro de tarjetas

-- ═════════════════ HELPERS ═════════════════
local function esquina(padre, radio)
        local c = Instance.new("UICorner", padre)
        c.CornerRadius = UDim.new(0, radio)
        return c
end

local function borde(padre, color, grosor, transparencia)
        local s = Instance.new("UIStroke", padre)
        s.Color = color
        s.Thickness = grosor
        s.Transparency = transparencia or 0
        return s
end

-- Degradado vertical: la pieza se aclara arriba y se hunde abajo.
-- Esto es lo que quita lo «plano»: misma paleta, con volumen.
local function degradado(padre, fondo_)
        local g = Instance.new("UIGradient", padre)
        g.Rotation = 90
        local abajo = fondo_ or 216
        g.Color = ColorSequence.new(
                Color3.fromRGB(255, 255, 255),
                Color3.fromRGB(abajo, abajo, abajo)
        )
        return g
end

-- Placa: fondo redondeado que enmarca un retrato o un icono, como si
-- estuviera montado sobre el panel (efecto de profundidad).
local function nuevaPlaca(padre, tam, radio, fondo, transp, colorAnillo, grosorAnillo, transpAnillo)
        local placa = Instance.new("Frame", padre)
        placa.Size = UDim2.new(0, tam, 0, tam)
        placa.BackgroundColor3 = fondo
        placa.BackgroundTransparency = transp or 0
        placa.BorderSizePixel = 0
        esquina(placa, radio)
        degradado(placa, 232)
        if colorAnillo then
                borde(placa, colorAnillo, grosorAnillo or 1.5, transpAnillo or 0.3)
        end
        return placa
end

-- Hover suave de tarjeta (solo si NO está seleccionada).
local function hoverTarjeta(btn, colorBase, colorHover, stroke)
        btn.MouseEnter:Connect(function()
                if btn:GetAttribute("Sel") then return end
                TweenService:Create(btn, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        BackgroundColor3 = colorHover,
                }):Play()
                if stroke then
                        TweenService:Create(stroke, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                Color = C_ORO_CL,
                                Transparency = 0,
                        }):Play()
                end
        end)
        btn.MouseLeave:Connect(function()
                if btn:GetAttribute("Sel") then return end
                TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        BackgroundColor3 = colorBase,
                }):Play()
                if stroke then
                        TweenService:Create(stroke, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                Color = C_LINEA,
                                Transparency = 0.25,
                        }):Play()
                end
        end)
end

-- Caja de texto con ANTI-DESBORDE incorporado: TextTruncate recorta
-- con "…" cualquier texto que no quepa. Ninguna etiqueta de este
-- panel puede volver a salirse de su caja.
local function nuevaCajaTexto(clase, padre)
        local t = Instance.new(clase, padre)
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.SourceSansBold
        t.TextSize = 14
        t.TextColor3 = C_TEXTO
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.TextYAlignment = Enum.TextYAlignment.Center
        t.TextTruncate = Enum.TextTruncate.AtEnd
        return t
end

-- Chip pequeño (tecla de ranura / estado NATIVA / EN USO)
local function nuevoChip(padre, texto, colorTexto)
        local chip = nuevaCajaTexto("TextLabel", padre)
        chip.BackgroundColor3 = C_CHIP
        chip.BackgroundTransparency = 0
        chip.Size = UDim2.new(0, 52, 0, 22)
        chip.Text = texto
        chip.TextColor3 = colorTexto
        chip.Font = Enum.Font.FredokaOne
        chip.TextSize = 10
        chip.TextXAlignment = Enum.TextXAlignment.Center
        esquina(chip, 6)
        return chip
end

-- Tile de letra: respaldo tipográfico cuando una habilidad NO tiene
-- icono en el registro del juego (nunca dejamos un hueco vacío).
local function nuevoTileLetra(padre, texto, tam, tamLetra, colorLetra)
        local tile = nuevaPlaca(padre, tam, 8, C_CHIP, 0, C_LINEA, 1, 0.35)
        local letra = nuevaCajaTexto("TextLabel", tile)
        letra.Size = UDim2.new(1, 0, 1, 0)
        letra.BackgroundTransparency = 1
        letra.Text = string.sub(string.upper(texto), 1, 1)
        letra.TextColor3 = colorLetra or C_ORO
        letra.Font = Enum.Font.FredokaOne
        letra.TextSize = tamLetra or 14
        letra.TextXAlignment = Enum.TextXAlignment.Center
        letra.TextYAlignment = Enum.TextYAlignment.Center
        return tile
end

-- Icono de habilidad: usa el PUENTE OFICIAL del juego
-- (SKILL_ICONS_MAP, extraído verbatim del dispatcher) y si el registro
-- no tiene el icono, cae al tile de letra. Devuelve el objeto creado.
local function aplicarIconoHabilidad(padre, skillName, tam, atenuado)
        local clave = SKILL_ICONS_MAP[skillName] or skillName
        local asset = dataStorage.requestAsset("abilityIcons", clave)
        if asset then
                local img = Instance.new("ImageLabel", padre)
                img.Size = UDim2.new(0, tam, 0, tam)
                img.BackgroundTransparency = 1
                img.Image = "rbxassetid://" .. tostring(asset)
                if atenuado then
                        img.ImageColor3 = Color3.fromRGB(110, 110, 120)
                end
                return img
        end
        local tile = nuevoTileLetra(padre, skillName, tam, math.floor(tam * 0.45))
        if atenuado then
                tile.BackgroundColor3 = C_PANEL
        end
        return tile
end

-- Extrae la tecla del nombre de ranura ("Ranura [Q]" -> "Q")
local function teclaDe(nombre)
        return string.match(nombre, "%[(%a+)%]$")
end

-- Nombre de ranura sin la tecla al final (la tecla va en su chip)
local function nombreLimpio(nombre)
        return (string.gsub(nombre, "%s*%[%a+%]$", ""))
end

-- ═════════════════ VENTANA PRINCIPAL ═════════════════
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CharacterLoadoutGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = isMinimized and UDim2.new(0, 560, 0, 46) or UDim2.new(0, 560, 0, 400)
mainFrame.Position = startPosition
mainFrame.BackgroundColor3 = C_PANEL
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

esquina(mainFrame, 14)
borde(mainFrame, C_ORO, 1.5, 0.55)
degradado(mainFrame, 208)

-- Costura interna: línea tenue que separa cabecera del cuerpo y da
-- sensación de panel «armado» en capas.
local costura = Instance.new("Frame", mainFrame)
costura.Size = UDim2.new(1, -24, 0, 1)
costura.Position = UDim2.new(0, 12, 0, 47)
costura.BackgroundColor3 = C_ORO
costura.BackgroundTransparency = 0.85
costura.BorderSizePixel = 0
costura.ZIndex = 2

-- Escala en celular: si la pantalla es angosta, el panel se adapta
-- en vez de salirse de la pantalla.
local escalaGui = 1
pcall(function()
        local cam = workspace.CurrentCamera
        local anchoPantalla = cam.ViewportSize.X
        if anchoPantalla < 640 then
                escalaGui = math.clamp(anchoPantalla / 640, 0.58, 1)
        end
end)
local uiEscala = Instance.new("UIScale", mainFrame)
uiEscala.Scale = escalaGui

-- ── Cabecera ──
local titleBar = Instance.new("TextButton")
titleBar.Size = UDim2.new(1, 0, 0, 46)
titleBar.BackgroundColor3 = C_CARTA
titleBar.Text = ""
titleBar.AutoButtonColor = false
titleBar.Parent = mainFrame
esquina(titleBar, 14)
degradado(titleBar, 200)

local titulo = nuevaCajaTexto("TextLabel", titleBar)
titulo.Size = UDim2.new(1, -140, 1, 0)
titulo.Position = UDim2.new(0, 16, 0, 0)
titulo.Text = "★ PERSONALIZAR HABILIDADES ★"
titulo.TextColor3 = C_ORO
titulo.Font = Enum.Font.FredokaOne
titulo.TextSize = 16

-- Línea dorada: la grieta del vacío, bajo la cabecera.
-- El halo ancho detrás es el «brillo» de la grieta (profundidad).
local haloOro = Instance.new("Frame", mainFrame)
haloOro.Size = UDim2.new(1, 0, 0, 6)
haloOro.Position = UDim2.new(0, 0, 0, 44)
haloOro.BackgroundColor3 = C_ORO
haloOro.BackgroundTransparency = 0.85
haloOro.BorderSizePixel = 0
haloOro.ZIndex = 1

local lineaOro = Instance.new("Frame", mainFrame)
lineaOro.Size = UDim2.new(1, 0, 0, 2)
lineaOro.Position = UDim2.new(0, 0, 0, 46)
lineaOro.BackgroundColor3 = C_ORO
lineaOro.BackgroundTransparency = 0.3
lineaOro.BorderSizePixel = 0
lineaOro.ZIndex = 2

local hotkeyBtn = Instance.new("TextButton", titleBar)
hotkeyBtn.Size = UDim2.new(0, 38, 0, 26)
hotkeyBtn.Position = UDim2.new(1, -86, 0.5, -13)
hotkeyBtn.BackgroundColor3 = C_CHIP
hotkeyBtn.Text = "[" .. toggleHotkey .. "]"
hotkeyBtn.TextColor3 = C_ORO
hotkeyBtn.Font = Enum.Font.FredokaOne
hotkeyBtn.TextSize = 12
hotkeyBtn.TextTruncate = Enum.TextTruncate.AtEnd
esquina(hotkeyBtn, 6)

local toggleBtn = Instance.new("TextButton", titleBar)
toggleBtn.Size = UDim2.new(0, 38, 0, 26)
toggleBtn.Position = UDim2.new(1, -44, 0.5, -13)
toggleBtn.BackgroundColor3 = C_CHIP
toggleBtn.Text = isMinimized and "+" or "–"
toggleBtn.TextColor3 = C_TEXTO
toggleBtn.Font = Enum.Font.FredokaOne
toggleBtn.TextSize = 14
esquina(toggleBtn, 6)

-- ═════════════════ DATOS DEL JUEGO (verbatim del panel original) ═════════════════
-- [NUEVO] Lista de Habilidades Permitidas por Personaje (Canon/Lore Accurate)
local ALLOWED_SKILLS_PER_CHARACTER = {
	tails = {"speedBoost", "slide", "armCannon", "shield", "sensors", "remoteTrap", "flashbang"},
	knuckles = {"punch", "block", "speedBoost"},
	eggman = {"armCannon", "sensors", "remoteTrap", "flashbang", "shield"},
	amy = {"speedBoost", "overheal", "slide", "dropDash", "peelOut", "homingAttack", "punch", "block"},
	cream = {"speedBoost", "overheal", "speedRadius", "homingAttack"},
	sally = {"punch", "slashCounter", "dropDash", "ringBlade"},
	shadow = {"homingAttack", "speedBoost", "slide", "punch", "block", "dropDash", "peelOut"},
	rouge = {"sensors", "slide", "flashbang", "remoteTrap", "punch", "fly"},

	-- Metal Sonic: SIN Peel Out ni Drop Dash (Sí puede Homing Attack)
	metalsonic = {"grapple", "push", "homingAttack"},

	sonic = {"dropDash", "peelOut", "speedBoost", "homingAttack", "punch", "block", "spinSlash", "grandSlam"},
	
	silver = {"speedRadius", "orb", "barrier", "overheal", "fly"},
	blaze = {"fireTornado", "heatWave", "speedBoost", "homingAttack", "slide"},
	vanilla = {"punch", "block", "overheal", "push", "speedBoost", "homingAttack"},
	fiona = {"punch", "block", "slide"}, -- Placeholder: Sin habilidades permitidas (sistema personalizado)
	maria = {"armCannon", "sensors", "flashbang", "speedRadius"}, -- Placeholder: Sin habilidades permitidas (sistema personalizado)
	whisper = {"speedRadius", "armCannon", "barrier", "overheal", "slide"}, -- Placeholder: Usa habilidades de Silver (sistema personalizado)
	tangle = {"grapple", "orb", "barrier", "overheal", "fly"}, -- Placeholder: Usa habilidades de Silver (sistema personalizado)
	amyspectr = {"speedBoost", "overheal", "slide", "dropDash", "peelOut", "homingAttack", "punch", "block"},
	sallyspect = {"slashCounter", "dropDash", "ringBlade"},
	lilac = {"speedBoost", "punch", "block", "dropDash", "caosSpear", "caosBlast"},
	-- [DANTE PARTE 2 · S54] Habilidades del pool que Dante puede equipar en sus
	-- ranuras (eleccion de la duena: editala aqui). Sus 2 nativas no entran al pool.
	dante = {"punch", "block", "speedBoost"},
	-- [THE KIT · S74] Habilidades del pool que The Kit puede equipar en sus ranuras
	-- (eleccion por defecto: editala aqui). Sus 3 nativas no entran al pool.
	thekit = {"punch", "block", "speedBoost"}
}

-- Mapeo de Habilidades Nativas de los Personajes
local NATIVE_SKILLS_MAP = {
	tails = {"armCannon", "fly", "glide"},
	knuckles = {"punch", "block"},
	eggman = {"zapper", "jetpack", "turret"},
	amy = {"hammerAttack", "hammerSpin", "hammerThrow", "amyBoost"},
	cream = {"speedBoost", "overheal"},
	sally = {"shield", "shieldShare", "switchShields"},
	shadow = {"boost", "homingAttack"},
	rouge = {"sensors", "slide", "flashbang", "remoteTrap"},
	metalsonic = {"grapple", "push", "selfDestruct"},
	sonic = {"dropDash", "peelOut"},
	silver = {"speedRadius", "orb", "barrier"},
	blaze = {"fireTornado", "heatWave"},
	vanilla = {}, -- Sin nativas
	fiona = {}, -- Placeholder: Sin habilidades nativas (sistema personalizado)
	maria = {}, -- Placeholder: Sin habilidades nativas (sistema personalizado)
	whisper = {}, -- Placeholder: Sin habilidades nativas (sistema personalizado)
	tangle = {}, -- Placeholder: Sin habilidades nativas (sistema personalizado)
	amyspectr = {"hammerAttack", "hammerSpin", "hammerThrow", "amyBoost"}, 
	sallyspect = {"shield", "shieldShare", "switchShields"},
    lilac = {"boost", "homingAttack"},
	-- [DANTE PARTE 2 · S54]
	dante = {"quickSwing", "wingbeat"},
	-- [THE KIT · S74 · S76] save = habilidad beta Save & Load
	thekit = {"pistol", "chargeUp", "save"}
}

local CHARACTER_SLOTS_CONFIG = {
	tails = {
		{ name = "Cañón de Brazo [Nativo]", default = "Nativa", locked = true },
		{ name = "Vuelo/Planeo [Nativo]", default = "Nativa", locked = true },
		{ name = "Ranura de Tecnología [Q]", slotKey = "Slot3" },
		{ name = "Ranura de Tecnología [C]", slotKey = "Slot4" }
	},
	knuckles = {
		{ name = "Habilidad 1 [Golpe]", slotKey = "Slot1" },
		{ name = "Habilidad 2 [Bloqueo]", slotKey = "Slot2" },
		{ name = "Ranura de Combate 3 [Q]", slotKey = "Slot3" },
		{ name = "Ranura de Combate 4 [C]", slotKey = "Slot4" }
	},
	eggman = {
		{ name = "Habilidad 1 [Láser]", slotKey = "Slot1" },
		{ name = "Habilidad 2 [Jetpack]", slotKey = "Slot2" },
		{ name = "Torreta [Nativa]", default = "Nativa", locked = true },
		{ name = "Cinturón Técnico [C]", slotKey = "Slot4" }
	},
	amy = {
		{ name = "--- CON MARTILLO ---", isHeader = true },
		{ name = "Ataque Principal [Nativo]", default = "Nativa", locked = true },
		{ name = "Giro con Martillo [Nativo]", default = "Nativa", locked = true },
		{ name = "Lanzamiento [Nativo]", default = "Nativa", locked = true },
		{ name = "Super Boost [Nativo]", default = "Nativa", locked = true },
		{ name = "Ranura Extra [No Disponible Aún]", default = "Nativa", locked = true },

		{ name = "--- SIN MARTILLO (DESARMADA) ---", isHeader = true },
		{ name = "Recoger Martillo [F]", default = "Nativa", locked = true }, 
		{ name = "Esquive / Roll [E]", slotKey = "Slot2" },
		{ name = "Ranura Agilidad [Q]", slotKey = "Slot3" },
		{ name = "Ranura Agilidad [C]", slotKey = "Slot4" }
	},
	cream = {
		{ name = "Speed Boost [Nativo]", default = "Nativa", locked = true },
		{ name = "Curación [Nativo]", default = "Nativa", locked = true },
		{ name = "Ranura Apoyo [Q]", slotKey = "Slot3" },
		{ name = "Ranura Apoyo [C]", slotKey = "Slot4" }
	},
	sally = {
		{ name = "Escudo de Sally [Nativo]", default = "Nativa", locked = true },
		{ name = "Cambio Escudo [Nativo]", default = "Nativa", locked = true },
		{ name = "Compartir Escudo [Nativo]", default = "Nativa", locked = true },
		{ name = "Slot Táctico [C]", slotKey = "Slot3" },
		{ name = "Slot Táctico [X]", slotKey = "Slot4" }
	},
	sallyspect = {
		{ name = "--- FORMA ESPECTRAL ---", isHeader = true },
		{ name = "Escudo Espectral [Nativo]", default = "Nativa", locked = true },
		{ name = "Cambio Escudo [Nativo]", default = "Nativa", locked = true },
		{ name = "Compartir Escudo [Nativo]", default = "Nativa", locked = true },
		{ name = "Slot Táctico [C]", slotKey = "Slot3" },
		{ name = "Slot Táctico [X]", slotKey = "Slot4" }
	},
	shadow = {
		{ name = "Habilidad 1 [Boost]", slotKey = "Slot1" },
		{ name = "Habilidad 2 [Homing]", slotKey = "Slot2" },
		{ name = "Poder Caos [Q]", slotKey = "Slot3" },
		{ name = "Poder Caos [C]", slotKey = "Slot4" }
	},
	rouge = {
		{ name = "Habilidad 1 [Sensores]", slotKey = "Slot1" },
		{ name = "Habilidad 2 [Deslizar]", slotKey = "Slot2" },
		{ name = "Habilidad 3 [Granada]", slotKey = "Slot3" },
		{ name = "Habilidad 4 [Mina C4]", slotKey = "Slot4" }
	},
	metalsonic = {
		{ name = "Habilidad 1 [Gancho]", slotKey = "Slot1" },
		{ name = "Habilidad 2 [Empuje]", slotKey = "Slot2" },
		{ name = "Autodestrucción [Nativo]", default = "Nativa", locked = true },
		{ name = "Módulo de Expansión [C]", slotKey = "Slot3" },
		{ name = "Módulo de Expansión [X]", slotKey = "Slot4" }
	},
	sonic = {
		{ name = "Habilidad 1 [Drop Dash]", slotKey = "Slot1" },
		{ name = "Habilidad 2 [Peel Out]", slotKey = "Slot2" },
		{ name = "Habilidad Velocidad [Q]", slotKey = "Slot3" },
		{ name = "Habilidad Velocidad [C]", slotKey = "Slot4" }
	},
	silver = {
		{ name = "Habilidad 1 [Radio]", slotKey = "Slot1" },
		{ name = "Habilidad 2 [Psicoquinesis]", slotKey = "Slot2" },
		{ name = "Barrera [Nativa]", default = "Nativa", locked = true },
		{ name = "Poder Mental [C]", slotKey = "Slot4" }
	},
	blaze = {
		{ name = "Habilidad 1 [Tornado]", slotKey = "Slot1" },
		{ name = "Habilidad 2 [Ola de Calor]", slotKey = "Slot2" },
		{ name = "Poder Piroquinético [Q]", slotKey = "Slot3" },
		{ name = "Poder Piroquinético [C]", slotKey = "Slot4" }
	},
	vanilla = {
		{ name = "Ranura Libre [F]", slotKey = "Slot1" },
		{ name = "Ranura Libre [E]", slotKey = "Slot2" },
		{ name = "Ranura Libre [Q]", slotKey = "Slot3" }
	},
	fiona = {
		{ name = "Ranura Libre [F]", slotKey = "Slot1" },
		{ name = "Ranura Libre [E]", slotKey = "Slot2" },
		{ name = "Ranura Libre [Q]", slotKey = "Slot3" },
		{ name = "Ranura Libre [X]", slotKey = "Slot4" }
	},
	maria = {
		{ name = "Habilidad Personalizada [F]", slotKey = "Slot1" },
		{ name = "Habilidad Personalizada [E]", slotKey = "Slot2" },
		{ name = "Habilidad Personalizada [Q]", slotKey = "Slot3" },
		{ name = "Habilidad Personalizada [C]", slotKey = "Slot4" }
	},
	whisper = {
		{ name = "Habilidad Personalizada 1 [F]", slotKey = "Slot1" },
		{ name = "Habilidad Personalizada 2 [E]", slotKey = "Slot2" },
		{ name = "Habilidad Personalizada 3 [Q]", slotKey = "Slot3" },
		{ name = "Habilidad Personalizada 4 [C]", slotKey = "Slot4" } },
	tangle = {
		{ name = "Habilidad Personalizada 1 [F]", slotKey = "Slot1" },
		{ name = "Habilidad Personalizada 2 [E]", slotKey = "Slot2" },
		{ name = "Habilidad Personalizada 3 [Q]", slotKey = "Slot3" },
		{ name = "Habilidad Personalizada 4 [C]", slotKey = "Slot4" } },
	
	lilac = { 
	{ name = "Habilidad 1 [Boost]", slotKey = "Slot1" },
	{ name = "Habilidad 2 [Homing]", slotKey = "Slot2" },
	{ name = "Poder Caos [Q]", slotKey = "Slot3" },
	{ name = "Poder Caos [C]", slotKey = "Slot4" }
	},
	amyspectr = {
		{ name = "--- CON MARTILLO ---", isHeader = true },
		{ name = "Ataque Espectral [Nativo]", default = "Nativa", locked = true },
		{ name = "Giro Espectral [Nativo]", default = "Nativa", locked = true },
		{ name = "Lanzamiento Espectral [Nativo]", default = "Nativa", locked = true },
		{ name = "Super Boost [Nativo]", default = "Nativa", locked = true },
		{ name = "Ranura Extra [No Disponible Aún]", default = "Nativa", locked = true },
		{ name = "--- SIN MARTILLO (DESARMADA) ---", isHeader = true },
		{ name = "Recoger Martillo [F]", default = "Nativa", locked = true },
		{ name = "Esquive / Roll [E]", slotKey = "Slot2" },
		{ name = "Ranura Agilidad [Q]", slotKey = "Slot3" },
		{ name = "Ranura Agilidad [C]", slotKey = "Slot4" }
	},
	-- [DANTE PARTE 2 · S54] Port de PursuitCore: Quick Swing [E] + Wingbeat [Q]
	-- (teclas del original; el dispatcher las crea con setupAbilitySlot).
	dante = {
		{ name = "Golpe Rapido [E]", slotKey = "Slot1" },
		{ name = "Golpe de Alas [Q]", slotKey = "Slot2" }
	},
	-- [THE KIT · S74] Port de PursuitCore: Pistola [F] (mantener) + Cargar Disparo [Q]
	thekit = {
		{ name = "Pistola [F / Click]", slotKey = "Slot1" }, -- [S77] tambien con el click izquierdo
		{ name = "Cargar Disparo [Q]", slotKey = "Slot2" },
		-- [S76] habilidad beta Save & Load
		{ name = "Guardar Punto [E]", slotKey = "Slot3" }
	}
}

-- ═══════ [V5] PUENTE DE ICONOS + KIT EXE (verbatim del dispatcher) ═══════
SKILL_ICONS_MAP = {
	speedBoost = "creamSpeedBoost",
	overheal = "creamOverheal",
	shield = "sallyShield",
	shieldShare = "sallyShieldShare",
	switchShields = "sallyShieldSwitch",
	punch = "knucklesPunch",
	block = "knucklesBlock",
	zapper = "eggmanZapper",
	jetpack = "eggmanJetpack",
	turret = "eggmanTurret",
	sensors = "rougeSensors",
	slide = "rougeSlide",
	flashbang = "rougeFlashbang",
	remoteTrap = "rougeRemoteTrap",
	grapple = "metalsonicGrapple",
	push = "metalsonicPush",
	selfDestruct = "metalSonicSelfDestruct",
	orb = "silverOrb",
	barrier = "silverBarrier",
	speedRadius = "silverSpeedRadius",
	fireTornado = "blazeFireTornado",
	heatWave = "blazeHeatWave",
	dropDash = "sonicDropDash",
	peelOut = "sonicPeelOut",
	grab = "vanillaGrab",
	armCannon = "tailsArmCannon",
	homingAttack = "shadowHomingAttack",
	fly = "tailsFly",
	ringBlade = "knucklesPunch",
	}

EXE_SLOTS_CONFIG = {
	-- [V5] Kit FIJO del Tails Doll, verbatim del dispatcher
	-- (abilities/init.luau, bloque v56 == "tailsdoll").
	-- Teclas e iconos tal como los crea el juego. No es personalizable.
	tailsdoll = {
		{ name = "Ataque Principal [F]", skill = "attack", iconKey = "sonicExeAttack", locked = true },
		{ name = "Vuelo [E]", skill = "fly", iconKey = "tailsDollFly", locked = true },
		{ name = "Indicador [R]", skill = "indicator", iconKey = "kolossosIndicator", locked = true },
		{ name = "Tortura Mental [Q]", skill = "torture", iconKey = "sonicExeLaugh", locked = true },
		{ name = "Trampa [C]", skill = "trap", iconKey = "tailsDollTrap", locked = true },
		{ name = "Corte [X]", skill = "slash", iconKey = "tailsDollSlash", locked = true },
	},
}


-- ═════════════════ COLUMNA IZQUIERDA: PERSONAJES ═════════════════
local charScroll = Instance.new("ScrollingFrame", mainFrame)
charScroll.Size = UDim2.new(0, 192, 0, 330)
charScroll.Position = UDim2.new(0, 12, 0, 58)
charScroll.BackgroundTransparency = 1
charScroll.BorderSizePixel = 0
charScroll.ScrollBarThickness = 4
charScroll.ScrollBarImageColor3 = C_ORO
charScroll.ScrollBarImageTransparency = 0.4
charScroll.CanvasSize = UDim2.new(0, 0, 0, 0)

local charLayout = Instance.new("UIListLayout", charScroll)
charLayout.Padding = UDim.new(0, 6)
charLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- ═════════════════ COLUMNA DERECHA: DETALLE ═════════════════
local detailFrame = Instance.new("Frame", mainFrame)
detailFrame.Size = UDim2.new(0, 332, 0, 330)
detailFrame.Position = UDim2.new(0, 216, 0, 58)
detailFrame.BackgroundTransparency = 1

-- [V5] Retrato montado sobre placa con anillo dorado: el retrato ya
-- no está «pegado» al panel, flota sobre él.
local placaRetrato = nuevaPlaca(detailFrame, 84, 42, C_VACIO, 0.08, C_ORO, 2.5, 0.08)
placaRetrato.Position = UDim2.new(0, -6, 0, -4)
placaRetrato.Visible = false

local detailPortrait = Instance.new("ImageLabel", placaRetrato)
detailPortrait.Size = UDim2.new(1, -12, 1, -12)
detailPortrait.Position = UDim2.new(0, 6, 0, 6)
detailPortrait.BackgroundColor3 = C_CHIP
detailPortrait.BackgroundTransparency = 0.35
detailPortrait.Visible = false
esquina(detailPortrait, 36)

local selectedCharLabel = nuevaCajaTexto("TextLabel", detailFrame)
selectedCharLabel.Size = UDim2.new(1, -84, 0, 30)
selectedCharLabel.Position = UDim2.new(0, 84, 0, 10)
selectedCharLabel.Text = "SELECCIONA UN PERSONAJE"
selectedCharLabel.TextColor3 = C_SUAVE
selectedCharLabel.Font = Enum.Font.FredokaOne
selectedCharLabel.TextSize = 18

local detailSubLabel = nuevaCajaTexto("TextLabel", detailFrame)
detailSubLabel.Size = UDim2.new(1, -84, 0, 18)
detailSubLabel.Position = UDim2.new(0, 84, 0, 42)
detailSubLabel.Text = "RANURAS DE HABILIDAD"
detailSubLabel.TextColor3 = C_ORO_CL
detailSubLabel.Font = Enum.Font.FredokaOne
detailSubLabel.TextSize = 10

local slotContainer = Instance.new("ScrollingFrame", detailFrame)
slotContainer.Size = UDim2.new(1, 0, 0, 236)
slotContainer.Position = UDim2.new(0, 0, 0, 88)
slotContainer.BackgroundTransparency = 1
slotContainer.BorderSizePixel = 0
slotContainer.ScrollBarThickness = 3
slotContainer.ScrollBarImageColor3 = C_ORO
slotContainer.ScrollBarImageTransparency = 0.4
slotContainer.Visible = false

local slotListLayout = Instance.new("UIListLayout", slotContainer)
slotListLayout.Padding = UDim.new(0, 6)
slotListLayout.SortOrder = Enum.SortOrder.LayoutOrder
slotListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        slotContainer.CanvasSize = UDim2.new(0, 0, 0, slotListLayout.AbsoluteContentSize.Y + 6)
end)

-- ═════════════════ SELECTOR DE HABILIDADES (OVERLAY) ═════════════════
local pickerOverlay = Instance.new("Frame", screenGui)
pickerOverlay.Size = UDim2.new(1, 0, 1, 0)
pickerOverlay.BackgroundColor3 = C_VACIO
pickerOverlay.BackgroundTransparency = 0.45
pickerOverlay.ZIndex = 50
pickerOverlay.Visible = false

local pickerWindow = Instance.new("Frame", pickerOverlay)
pickerWindow.Size = UDim2.new(0, 400, 0, 430)
pickerWindow.AnchorPoint = Vector2.new(0.5, 0.5)
pickerWindow.Position = UDim2.new(0.5, 0, 0.5, 0)
pickerWindow.BackgroundColor3 = C_PANEL
pickerWindow.BorderSizePixel = 0
pickerWindow.ZIndex = 51
esquina(pickerWindow, 14)
borde(pickerWindow, C_ORO, 1.5, 0.55)
degradado(pickerWindow, 208)

local pickerEscala = Instance.new("UIScale", pickerWindow)
pickerEscala.Scale = escalaGui

local pickerTitle = nuevaCajaTexto("TextLabel", pickerWindow)
pickerTitle.Size = UDim2.new(1, -52, 0, 40)
pickerTitle.Position = UDim2.new(0, 16, 0, 0)
pickerTitle.Text = "ELEGIR HABILIDAD"
pickerTitle.TextColor3 = C_ORO
pickerTitle.Font = Enum.Font.FredokaOne
pickerTitle.TextSize = 15
pickerTitle.ZIndex = 52

local closePickerBtn = Instance.new("TextButton", pickerWindow)
closePickerBtn.Size = UDim2.new(0, 36, 0, 28)
closePickerBtn.Position = UDim2.new(1, -46, 0, 6)
closePickerBtn.BackgroundColor3 = C_CHIP
closePickerBtn.Text = "X"
closePickerBtn.TextColor3 = C_ROJO
closePickerBtn.Font = Enum.Font.FredokaOne
closePickerBtn.TextSize = 14
closePickerBtn.ZIndex = 52
esquina(closePickerBtn, 6)

local lineaOroPicker = Instance.new("Frame", pickerWindow)
lineaOroPicker.Size = UDim2.new(1, 0, 0, 2)
lineaOroPicker.Position = UDim2.new(0, 0, 0, 40)
lineaOroPicker.BackgroundColor3 = C_ORO
lineaOroPicker.BackgroundTransparency = 0.35
lineaOroPicker.BorderSizePixel = 0
lineaOroPicker.ZIndex = 52

local haloOroPicker = Instance.new("Frame", pickerWindow)
haloOroPicker.Size = UDim2.new(1, 0, 0, 6)
haloOroPicker.Position = UDim2.new(0, 0, 0, 38)
haloOroPicker.BackgroundColor3 = C_ORO
haloOroPicker.BackgroundTransparency = 0.85
haloOroPicker.BorderSizePixel = 0
haloOroPicker.ZIndex = 51

local restaurarBtn = Instance.new("TextButton", pickerWindow)
restaurarBtn.Size = UDim2.new(1, -28, 0, 38)
restaurarBtn.Position = UDim2.new(0, 14, 0, 54)
restaurarBtn.BackgroundColor3 = C_PANEL
restaurarBtn.BackgroundTransparency = 0
restaurarBtn.Text = "RESTAURAR HABILIDAD NATIVA"
restaurarBtn.TextColor3 = C_ORO
restaurarBtn.Font = Enum.Font.FredokaOne
restaurarBtn.TextSize = 12
restaurarBtn.TextTruncate = Enum.TextTruncate.AtEnd
restaurarBtn.ZIndex = 52
esquina(restaurarBtn, 10)
borde(restaurarBtn, C_ORO, 1.2, 0.3)
degradado(restaurarBtn, 232)

local pickerScroll = Instance.new("ScrollingFrame", pickerWindow)
pickerScroll.Size = UDim2.new(1, -28, 1, -112)
pickerScroll.Position = UDim2.new(0, 14, 0, 102)
pickerScroll.BackgroundTransparency = 1
pickerScroll.BorderSizePixel = 0
pickerScroll.ScrollBarThickness = 4
pickerScroll.ScrollBarImageColor3 = C_ORO
pickerScroll.ScrollBarImageTransparency = 0.4
pickerScroll.ZIndex = 52

local pickerLayout = Instance.new("UIListLayout", pickerScroll)
pickerLayout.Padding = UDim.new(0, 6)
pickerLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        pickerScroll.CanvasSize = UDim2.new(0, 0, 0, pickerLayout.AbsoluteContentSize.Y + 6)
end)
-- ═════════════════ ARRASTRAR LA VENTANA ═════════════════
local dragging, dragStart, lastPos
titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                lastPos = mainFrame.Position

                input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then
                                dragging = false
                                saveConfigEvent:FireServer("LoadoutGui_PosX", mainFrame.Position.X.Scale)
                                saveConfigEvent:FireServer("LoadoutGui_PosY", mainFrame.Position.Y.Scale)
                                saveConfigEvent:FireServer("LoadoutGui_PosX_Off", mainFrame.Position.X.Offset)
                                saveConfigEvent:FireServer("LoadoutGui_PosY_Off", mainFrame.Position.Y.Offset)
                        end
                end)
        end
end)

titleBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                if dragging then
                        local delta = input.Position - dragStart
                        mainFrame.Position = UDim2.new(lastPos.X.Scale, lastPos.X.Offset + delta.X, lastPos.Y.Scale, lastPos.Y.Offset + delta.Y)
                end
        end
end)

-- ═════════════════ MINIMIZAR / CERRAR SELECTOR / TECLA ═════════════════
toggleBtn.MouseButton1Click:Connect(function()
        isMinimized = not isMinimized
        saveConfigEvent:FireServer("LoadoutGui_Minimized", isMinimized)
        charScroll.Visible = not isMinimized
        detailFrame.Visible = not isMinimized
        lineaOro.Visible = not isMinimized
        haloOro.Visible = not isMinimized
        local objetivo = isMinimized and UDim2.new(0, 560, 0, 46) or UDim2.new(0, 560, 0, 400)
        TweenService:Create(mainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = objetivo }):Play()
        toggleBtn.Text = isMinimized and "+" or "-"
end)

closePickerBtn.MouseButton1Click:Connect(function()
        pickerOverlay.Visible = false
end)

local assigningKey = false
hotkeyBtn.MouseButton1Click:Connect(function()
        assigningKey = true
        hotkeyBtn.Text = "..."
end)

UserInputService.InputBegan:Connect(function(input, gpe)
        if assigningKey and input.UserInputType == Enum.UserInputType.Keyboard then
                toggleHotkey = input.KeyCode.Name
                hotkeyBtn.Text = "[" .. toggleHotkey .. "]"
                assigningKey = false
                saveConfigEvent:FireServer("LoadoutGui_Hotkey", toggleHotkey)
        elseif not gpe and input.KeyCode.Name == toggleHotkey then
                mainFrame.Visible = not mainFrame.Visible
        end
end)

-- ═════════════════ LÓGICA: SELECTOR DE HABILIDADES ═════════════════
local currentSelectedCharacter = nil
local loadCharacterConfig = nil
local openAbilityPicker = nil

openAbilityPicker = function(slotKey)
        for _, child in ipairs(pickerScroll:GetChildren()) do
                if child:IsA("TextButton") then child:Destroy() end
        end

        local restaurarNativa = Instance.new("TextButton", pickerScroll)
        restaurarNativa.Size = UDim2.new(1, -6, 0, 38)
        restaurarNativa.BackgroundColor3 = C_PANEL
        restaurarNativa.Text = "  RESTAURAR HABILIDAD NATIVA"
        restaurarNativa.TextColor3 = C_ORO
        restaurarNativa.Font = Enum.Font.FredokaOne
        restaurarNativa.TextSize = 12
        restaurarNativa.TextXAlignment = Enum.TextXAlignment.Left
        restaurarNativa.TextTruncate = Enum.TextTruncate.AtEnd
        restaurarNativa.ZIndex = 53
        esquina(restaurarNativa, 10)
        borde(restaurarNativa, C_ORO, 1.2, 0.3)
        degradado(restaurarNativa, 232)

        restaurarNativa.MouseButton1Click:Connect(function()
                cloudData["Loadout_" .. currentSelectedCharacter .. "_" .. slotKey] = "Nativa"
                saveConfigEvent:FireServer("Loadout_" .. currentSelectedCharacter .. "_" .. slotKey, "Nativa")
                loadCharacterConfig(currentSelectedCharacter)
                pickerOverlay.Visible = false
        end)

        -- Comprobamos qué tiene equipado para bloquear duplicados
        local equippedSkills = {}
        local slotsConfig = CHARACTER_SLOTS_CONFIG[currentSelectedCharacter] or EXE_SLOTS_CONFIG[currentSelectedCharacter] or {}
        for _, slotData in ipairs(slotsConfig) do
                if not slotData.isHeader and not slotData.locked and slotData.slotKey ~= slotKey then
                        local eqName = cloudData["Loadout_" .. currentSelectedCharacter .. "_" .. slotData.slotKey]
                        if eqName and eqName ~= "Nativa" then
                                equippedSkills[eqName] = true
                        end
                end
        end

        -- Extraemos nativas del mapa oficial y permitidas por el CANON/LORE
        local nativeSkills = NATIVE_SKILLS_MAP[currentSelectedCharacter] or {}
        local allowedSkills = ALLOWED_SKILLS_PER_CHARACTER[currentSelectedCharacter] or {}

        local function isNativeSkill(skill)
                for _, nSkill in ipairs(nativeSkills) do
                        if nSkill == skill then return true end
                end
                return false
        end

        -- Solo iteramos las que el personaje TIENE PERMITIDAS CANÓNICAMENTE
        for _, skillName in ipairs(allowedSkills) do
                local isNative = isNativeSkill(skillName)
                local isEquipped = equippedSkills[skillName]
                local usable = not isNative and not isEquipped

                local btn = Instance.new("TextButton", pickerScroll)
                btn.Size = UDim2.new(1, -6, 0, 50)
                btn.Text = ""
                btn.BackgroundColor3 = usable and C_CARTA or C_PANEL
                btn.AutoButtonColor = usable
                btn.ZIndex = 53
                esquina(btn, 10)
                borde(btn, C_LINEA, 1, usable and 0.25 or 0.6)
                degradado(btn, 232)
                if usable then
                        hoverTarjeta(btn, C_CARTA, C_SEL)
                end

                -- [V5] Icono REAL: puente SKILL_ICONS_MAP del juego + registro
                -- abilityIcons. Si el juego no tiene icono de esa habilidad, cae
                -- al tile de letra (nunca un hueco vacío).
                local icon = aplicarIconoHabilidad(btn, skillName, 32, not usable)
                icon.Position = UDim2.new(0, 9, 0, 9)
                icon.ZIndex = 54

                local nombre = nuevaCajaTexto("TextLabel", btn)
                nombre.Size = UDim2.new(1, -140, 1, 0)
                nombre.Position = UDim2.new(0, 52, 0, 0)
                nombre.Text = string.upper(skillName)
                nombre.TextColor3 = usable and C_TEXTO or C_SUAVE
                nombre.TextSize = 15
                nombre.ZIndex = 54

                local chip = nuevoChip(btn, isNative and "NATIVA" or "EN USO", C_SUAVE)
                chip.Position = UDim2.new(1, -58, 0.5, -11)
                chip.ZIndex = 54

                -- Si NO la tiene de base, ni en otra ranura, permite equiparla
                if usable then
                        btn.MouseButton1Click:Connect(function()
                                cloudData["Loadout_" .. currentSelectedCharacter .. "_" .. slotKey] = skillName
                                saveConfigEvent:FireServer("Loadout_" .. currentSelectedCharacter .. "_" .. slotKey, skillName)
                                loadCharacterConfig(currentSelectedCharacter)
                                pickerOverlay.Visible = false
                        end)
                end
        end

        pickerOverlay.Visible = true
end

-- ═════════════════ LÓGICA: PANEL DE DETALLE ═════════════════
loadCharacterConfig = function(charName)
        currentSelectedCharacter = charName
        selectedCharLabel.Text = string.upper(charName)
        selectedCharLabel.TextColor3 = C_ORO

        -- [V5] EXE: el kit del EXE es FIJO (así lo define el dispatcher del
        -- juego) y no se personaliza. El subtítulo lo dice claro.
        local esExe = EXE_SLOTS_CONFIG[charName] ~= nil
        detailSubLabel.Text = esExe and "KIT FIJO DEL EXE - NO PERSONALIZABLE" or "RANURAS DE HABILIDAD"
        detailSubLabel.TextColor3 = esExe and C_ROJO or C_ORO_CL

        local iconId = dataStorage.requestAsset("characterIcons", charName, 1)
        if iconId then
                detailPortrait.Image = "rbxassetid://" .. tostring(iconId)
                detailPortrait.Visible = true
                placaRetrato.Visible = true
        else
                detailPortrait.Visible = false
                placaRetrato.Visible = false
        end

        for _, child in ipairs(slotContainer:GetChildren()) do
                if child:IsA("GuiObject") then child:Destroy() end
        end

        local slotsConfig = CHARACTER_SLOTS_CONFIG[charName] or EXE_SLOTS_CONFIG[charName] or {}
        for i, slotData in ipairs(slotsConfig) do
                if slotData.isHeader then
                        local headerLabel = nuevaCajaTexto("TextLabel", slotContainer)
                        headerLabel.Size = UDim2.new(1, -6, 0, 20)
                        headerLabel.Text = slotData.name
                        headerLabel.TextColor3 = C_ORO_CL
                        headerLabel.Font = Enum.Font.FredokaOne
                        headerLabel.TextSize = 11
                        headerLabel.LayoutOrder = i
                        continue
                end

                local btn = Instance.new("ImageButton", slotContainer)
                btn.Size = UDim2.new(1, -6, 0, 48)
                btn.BackgroundColor3 = slotData.locked and C_PANEL or C_CARTA
                btn.BorderSizePixel = 0
                btn.LayoutOrder = i
                btn.ZIndex = 2
                esquina(btn, 10)
                degradado(btn, 232)

                local placa = nuevaPlaca(btn, 40, 10, C_VACIO, 0.3)
                placa.Position = UDim2.new(0, 4, 0, 4)
                placa.ZIndex = 3

                local icon = Instance.new("ImageLabel", placa)
                icon.Size = UDim2.new(1, -10, 1, -10)
                icon.Position = UDim2.new(0, 5, 0, 5)
                icon.BackgroundTransparency = 1
                icon.ZIndex = 4

                local title = nuevaCajaTexto("TextLabel", btn)
                title.Size = UDim2.new(1, -140, 0, 16)
                title.Position = UDim2.new(0, 52, 0, 7)
                title.Text = nombreLimpio(slotData.name)
                title.TextColor3 = slotData.locked and C_SUAVE or C_TEXTO
                title.Font = Enum.Font.FredokaOne
                title.TextSize = 12
                title.ZIndex = 3

                local skillName = nuevaCajaTexto("TextLabel", btn)
                skillName.Size = UDim2.new(1, -140, 0, 17)
                skillName.Position = UDim2.new(0, 52, 0, 25)
                skillName.TextSize = 13
                skillName.ZIndex = 3

                local equipName = "Nativa"
                if not slotData.locked then
                        equipName = cloudData["Loadout_" .. charName .. "_" .. slotData.slotKey] or "Nativa"
                end

                local esExeSlot = slotData.skill ~= nil
                if esExeSlot then
                        -- [V5] EXE: icono, tecla y nombre REALES del kit fijo
                        -- (verbatim del dispatcher). La segunda línea es lo que
                        -- muestra el HUD del juego.
                        local asset = dataStorage.requestAsset("abilityIcons", slotData.iconKey)
                        if asset then
                                icon.Image = "rbxassetid://" .. tostring(asset)
                        else
                                icon:Destroy()
                                local tile = nuevoTileLetra(placa, slotData.skill, 30, 14)
                                tile.Position = UDim2.new(0, 5, 0, 5)
                        end
                        skillName.Text = string.upper(slotData.skill)
                        skillName.TextColor3 = C_TEXTO
                        borde(btn, C_LINEA, 1, 0.35)
                elseif equipName == "Nativa" then
                        skillName.Text = slotData.locked and "[Bloqueada/Nativa]" or "Habilidad Nativa"
                        skillName.TextColor3 = C_SUAVE
                        icon.Image = "rbxassetid://" .. tostring(iconId or "")
                        borde(btn, C_LINEA, 1, 0.35)
                else
                        skillName.Text = string.upper(equipName)
                        skillName.TextColor3 = C_ORO
                        icon:Destroy()
                        local nuevo = aplicarIconoHabilidad(placa, equipName, 30, false)
                        nuevo.Position = UDim2.new(0, 5, 0, 5)
                        borde(btn, C_ORO, 1.2, 0.4)
                end

                local chip
                if esExeSlot then
                        -- [V5] La TECLA REAL del kit (F/E/R/Q/C/X, verbatim
                        -- del dispatcher) en chip rojo: así se lee de un
                        -- vistazo que esas teclas son del EXE y no se tocan.
                        local tecla = teclaDe(slotData.name)
                        if tecla then
                                chip = nuevoChip(btn, tecla, C_ROJO)
                        end
                elseif slotData.locked then
                        chip = nuevoChip(btn, "NATIVA", C_SUAVE)
                else
                        local tecla = teclaDe(slotData.name)
                        if tecla then
                                chip = nuevoChip(btn, tecla, C_ORO)
                        end
                end
                if chip then
                        chip.Position = UDim2.new(1, -58, 0.5, -11)
                        chip.ZIndex = 3
                end

                if not slotData.locked then
                        hoverTarjeta(btn, C_CARTA, C_SEL)
                        btn.MouseButton1Click:Connect(function()
                                openAbilityPicker(slotData.slotKey)
                        end)
                else
                        btn.AutoButtonColor = false
                        btn.Active = false
                end
        end
        slotContainer.Visible = true
end

-- ═════════════════ LISTA DE PERSONAJES ═════════════════
local function buildCharacterList()
        for _, child in ipairs(charScroll:GetChildren()) do
                if child:IsA("TextButton") then child:Destroy() end
        end

        local survivors = dataStorage.requestAsset("characters", "survivors") or {"tails", "knuckles", "amy", "cream", "sally", "shadow", "rouge", "metalsonic", "silver", "blaze", "sonic", "vanilla", "fiona", "maria", "whisper", "tangle", "lilac"}

        for i, charName in ipairs(survivors) do
                local btn = Instance.new("TextButton", charScroll)
                btn.Size = UDim2.new(1, -6, 0, 44)
                btn.BackgroundColor3 = C_CARTA
                btn.Text = ""
                btn.LayoutOrder = i
                esquina(btn, 10)
                degradado(btn, 232)
                local stroke = borde(btn, C_LINEA, 1, 0.25)

                -- Barra dorada que aparece en el personaje seleccionado
                local barraSel = Instance.new("Frame", btn)
                barraSel.Name = "BarraSel"
                barraSel.Size = UDim2.new(0, 4, 1, -16)
                barraSel.Position = UDim2.new(0, 5, 0.5, -14)
                barraSel.BackgroundColor3 = C_ORO
                barraSel.BorderSizePixel = 0
                barraSel.Visible = false
                esquina(barraSel, 2)

                -- [V5] Retrato montado sobre placa (profundidad)
                local iconId = dataStorage.requestAsset("characterIcons", charName, 1)
                if iconId then
                        local placa = nuevaPlaca(btn, 38, 10, C_VACIO, 0.25)
                        placa.Position = UDim2.new(0, 9, 0.5, -19)
                        local icon = Instance.new("ImageLabel", placa)
                        icon.Size = UDim2.new(1, -10, 1, -10)
                        icon.Position = UDim2.new(0, 5, 0, 5)
                        icon.BackgroundTransparency = 1
                        icon.Image = "rbxassetid://" .. tostring(iconId)
                end

                local nameLabel = nuevaCajaTexto("TextLabel", btn)
                nameLabel.Size = UDim2.new(1, -56, 1, 0)
                nameLabel.Position = UDim2.new(0, 54, 0, 0)
                nameLabel.Text = string.upper(charName)
                nameLabel.Font = Enum.Font.FredokaOne
                nameLabel.TextSize = 13

                hoverTarjeta(btn, C_CARTA, C_SEL, stroke)

                btn.MouseButton1Click:Connect(function()
                        for _, child in ipairs(charScroll:GetChildren()) do
                                if child:IsA("TextButton") then
                                        child:SetAttribute("Sel", false)
                                        child.BackgroundColor3 = C_CARTA
                                        child:FindFirstChildOfClass("UIStroke").Transparency = 0.25
                                        child:FindFirstChildOfClass("UIStroke").Color = C_LINEA
                                        local barra = child:FindFirstChild("BarraSel")
                                        if barra then barra.Visible = false end
                                end
                        end
                        btn:SetAttribute("Sel", true)
                        btn.BackgroundColor3 = C_SEL
                        stroke.Transparency = 0
                        stroke.Color = C_ORO_CL
                        barraSel.Visible = true
                        loadCharacterConfig(charName)
                end)
        end

        -- [V5] Sección EXE: el Tails Doll vuelve a la lista (pedido de la
        -- dueña). Kit fijo del dispatcher; retrato real del registro del
        -- juego (characterIcons.tailsdoll existe en dataStorage).
        local sep = nuevaCajaTexto("TextLabel", charScroll)
        sep.Size = UDim2.new(1, -6, 0, 18)
        sep.Text = "- EXE -"
        sep.TextColor3 = C_ROJO
        sep.Font = Enum.Font.FredokaOne
        sep.TextSize = 10
        sep.TextXAlignment = Enum.TextXAlignment.Center
        sep.LayoutOrder = #survivors + 1

        local exeNames = {}
        for exeName in pairs(EXE_SLOTS_CONFIG) do
                table.insert(exeNames, exeName)
        end
        table.sort(exeNames)

        for j, exeName in ipairs(exeNames) do
                local btn = Instance.new("TextButton", charScroll)
                btn.Size = UDim2.new(1, -6, 0, 44)
                btn.BackgroundColor3 = C_CARTA
                btn.Text = ""
                btn.LayoutOrder = #survivors + 1 + j
                esquina(btn, 10)
                degradado(btn, 232)
                local stroke = borde(btn, C_LINEA, 1, 0.25)

                local barraSel = Instance.new("Frame", btn)
                barraSel.Name = "BarraSel"
                barraSel.Size = UDim2.new(0, 4, 1, -16)
                barraSel.Position = UDim2.new(0, 5, 0.5, -14)
                barraSel.BackgroundColor3 = C_ROJO
                barraSel.BorderSizePixel = 0
                barraSel.Visible = false
                esquina(barraSel, 2)

                local iconId = dataStorage.requestAsset("characterIcons", exeName, 1)
                if iconId then
                        local placa = nuevaPlaca(btn, 38, 10, C_VACIO, 0.25, C_ROJO, 1.5, 0.3)
                        placa.Position = UDim2.new(0, 9, 0.5, -19)
                        local icon = Instance.new("ImageLabel", placa)
                        icon.Size = UDim2.new(1, -10, 1, -10)
                        icon.Position = UDim2.new(0, 5, 0, 5)
                        icon.BackgroundTransparency = 1
                        icon.Image = "rbxassetid://" .. tostring(iconId)
                end

                local nameLabel = nuevaCajaTexto("TextLabel", btn)
                nameLabel.Size = UDim2.new(1, -56, 1, 0)
                nameLabel.Position = UDim2.new(0, 54, 0, 0)
                nameLabel.Text = string.upper(exeName)
                nameLabel.Font = Enum.Font.FredokaOne
                nameLabel.TextSize = 13

                hoverTarjeta(btn, C_CARTA, C_SEL, stroke)

                btn.MouseButton1Click:Connect(function()
                        for _, child in ipairs(charScroll:GetChildren()) do
                                if child:IsA("TextButton") then
                                        child:SetAttribute("Sel", false)
                                        child.BackgroundColor3 = C_CARTA
                                        child:FindFirstChildOfClass("UIStroke").Transparency = 0.25
                                        child:FindFirstChildOfClass("UIStroke").Color = C_LINEA
                                        local barra = child:FindFirstChild("BarraSel")
                                        if barra then barra.Visible = false end
                                end
                        end
                        btn:SetAttribute("Sel", true)
                        btn.BackgroundColor3 = C_SEL
                        stroke.Transparency = 0
                        stroke.Color = C_ORO_CL
                        barraSel.Visible = true
                        loadCharacterConfig(exeName)
                end)
        end

        charScroll.CanvasSize = UDim2.new(0, 0, 0, charLayout.AbsoluteContentSize.Y + 6)
end

buildCharacterList()

if isMinimized then
        charScroll.Visible = false
        detailFrame.Visible = false
        lineaOro.Visible = false
        haloOro.Visible = false
end

print("[LOADOUT SYSTEM] Panel listo — V5 «Vacío Dorado»: iconos reales + Tails Doll.")
