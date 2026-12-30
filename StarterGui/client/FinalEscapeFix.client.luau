--!nonstrict
-- ═══════════════════════════════════════════════════════════════════════════
-- FinalEscapeFix.client.luau  (LocalScript → StarterGui/client/)  ·  v2.0 [S69]
-- [MODO FINAL ESCAPE — LADO CLIENTE]
--
-- El servidor (rounds.luau) avisa cada salto de zona con el RemoteEvent
-- ReplicatedStorage.finalEscapeZone:  (nombreDelMapa, "prepare")  a TODOS los clientes,
-- en cuanto tiene a los participantes anclados en el mapa nuevo.
--
-- v2.0 [S69 · ARREGLO DEL MODO] — lo que pasaba antes y por qué:
--   · La intro de inicio de ronda (nombre del mapa, "N VS M", consejos y la animación de
--     los personajes corriendo) solo se disparaba con el cronómetro de SELECCIÓN, que no
--     cambia en un salto de zona → nunca salía el nombre del mapa ni la animación.
--   · Al cerrar el espectador, el cliente esconde las barras de vida y NADIE las volvía
--     a mostrar → la zona nueva se jugaba sin HUD de vida.
--   · El aviso llegaba DESPUÉS de soltar a los personajes y con 2 s fijos: en equipos
--     lentos el suelo aún no había llegado y el personaje caía al vacío.
--   · Los espectadores (muertos) no recibían nada: su cielo y su música se quedaban en
--     la zona anterior.
--
-- Qué hace ahora, en orden, al recibir "prepare":
--   1) Limpia la persecución clavada y apaga la música de chase.
--   2) Participantes (su personaje tiene el tag "in-game"): transición blanca que cubre
--      el teletransporte, cierra el espectador, devuelve cámara y HUD (barras de vida,
--      habilidades, cronómetro) y congela el movimiento hasta que acabe la intro.
--   3) Todos: espera a que la carpeta del mapa nuevo exista de verdad en este cliente,
--      aplica el entorno (cielo/ambiente) y la música de la zona (regla de la dueña:
--      tema de SELECCIÓN del mapa).
--   4) Participantes: cuando ya hay suelo colisionable bajo su personaje responde al
--      servidor (nombreDelMapa, "ready") — el servidor los suelta al recibirlo (máx. 3 s)
--      — y reproduce la intro del mapa NUEVO con secondary/intro.playIntro().
--   5) Red de seguridad: si la intro no pudiera reproducirse, el movimiento se devuelve
--      a los 2.5 s; si se quedara clavada, a los 16 s.
--
-- Lo que SE MANTIENE de la v1: la música de selección durante la selección de
-- personaje del modo, la regla "ZONA 1 también" y la configuración de abajo.
-- ═══════════════════════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local SoundService = game:GetService("SoundService")

local localPlayer = Players.LocalPlayer

-- ═════════════════ CONFIG ═════════════════
-- Qué música suena en cada zona del modo Final Escape:
--   "selection" = el tema de SELECCIÓN de ese mapa (el que suena antes de
--                 empezar el round) → la regla que pidió la dueña.
--   "normal"    = el tema normal del mapa.
local MUSICA_POR_ZONA = "selection"
-- Aplicar también la regla a la ZONA 1 (nada más terminar la selección):
local ZONA_1_TAMBIEN = true
-- Si algún día añades un soundtrack propio llamado "finalEscape" a
-- StarterGui/client/dataStorage.luau (soundtracks), pon esto en true para que
-- la selección use ESE tema en vez del tema de selección del mapa.
local TEMA_PROPIO_FINAL_ESCAPE = false
-- [S69] Reproducir la intro de inicio de ronda (nombre del mapa + animación) en
-- cada salto de zona. Es lo que pediste: "no sale el nombre del mapa y la animación".
local INTRO_POR_ZONA = true
-- [S69] Segundos desde "prepare" hasta que aparece la intro. El servidor mantiene a los
-- personajes anclados un mínimo de 2 s mientras los clientes cargan el mapa: la intro
-- entra justo cuando están a punto de soltarse.
local INTRO_RETARDO = 2.2
-- [S69] Cuánto esperar (como máximo) a tener suelo bajo el personaje antes de
-- responder "ready" al servidor.
local READY_TIMEOUT = 10
-- ══════════════════════════════════════════

-- [ANTI-STACK] Si el script re-corre por respawn, matamos las conexiones viejas
local conns = {}
if _G.__FEF_conns then
        for _, c in ipairs(_G.__FEF_conns) do
                pcall(function() c:Disconnect() end)
        end
end
_G.__FEF_conns = conns

local function guardar(c)
        table.insert(conns, c)
        return c
end

-- ── utilidades ──────────────────────────────────────────────────────────────

local function getStats()
        local pg = localPlayer:FindFirstChild("PlayerGui")
        return pg and pg:FindFirstChild("stats")
end

local function getGui()
        local pg = localPlayer:FindFirstChild("PlayerGui")
        return pg and pg:FindFirstChild("gui")
end

local function getHud()
        local gui = getGui()
        return gui and gui:FindFirstChild("hud")
end

local function currentMapFolder()
        local gameFolder = workspace:FindFirstChild("game")
        return gameFolder and gameFolder:FindFirstChild("currentMap")
end

local function mapaActual()
        local currentMap = currentMapFolder()
        if not currentMap then return "lobby" end
        local f = currentMap:FindFirstChildOfClass("Folder")
        return f and f.Name or "lobby"
end

-- [S69] ¿la carpeta del mapa nuevo ya existe en ESTE cliente?
local function mapaEsta(mapName)
        local currentMap = currentMapFolder()
        return currentMap ~= nil and currentMap:FindFirstChild(mapName) ~= nil
end

-- Módulo de entorno del juego (el mismo ModuleScript que usa el resto del
-- cliente; al requerirlo obtenemos la MISMA tabla ya configurada).
local enviromentModule = nil
local function getEnviroment()
        if enviromentModule then
                return enviromentModule
        end
        local ok, mod = pcall(function()
                return require(script.Parent:WaitForChild("enviroment", 10))
        end)
        if ok then
                enviromentModule = mod
        end
        return enviromentModule
end

-- Espera (con timeout) a que setEnviromentSystem ya haya creado las funciones
local function getEnviromentFunc(nombre)
        local t0 = os.clock()
        while os.clock() - t0 < 15 do
                local env = getEnviroment()
                if env and typeof(env[nombre]) == "function" then
                        return env[nombre]
                end
                task.wait(0.5)
        end
        return nil
end

local function forzarSonido(key)
        local fn = getEnviromentFunc("forceSoundtrack")
        if not fn then return end
        pcall(function() fn(key) end)
end

-- [S69] módulos hermanos (misma tabla que usa el resto del cliente: require cachea)
local introModule = nil
local function getIntro()
        if introModule then return introModule end
        local ok, mod = pcall(function()
                return require(script.Parent:WaitForChild("secondary", 10):WaitForChild("intro", 10))
        end)
        if ok and type(mod) == "table" then
                introModule = mod
        end
        return introModule
end

local screenEffectsModule = nil
local function getScreenEffects()
        if screenEffectsModule then return screenEffectsModule end
        local ok, mod = pcall(function()
                return require(script.Parent:WaitForChild("secondary", 10):WaitForChild("clientReplication", 10)
                        :WaitForChild("screenEffects", 10))
        end)
        if ok and type(mod) == "table" and type(mod.setTransition) == "function" then
                screenEffectsModule = mod
        end
        return screenEffectsModule
end

-- [S69] ¿ya hay suelo COLISIONABLE bajo mi personaje en este cliente?
-- (mismo rayo que hace el servidor al soltarlos: 30 studs, solo partes con CanCollide)
local function sueloBajoElPersonaje()
        local char = localPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { char }
        params.RespectCanCollide = true
        return workspace:Raycast(hrp.Position, Vector3.new(0, -30, 0), params) ~= nil
end

local function estaSiendoPerseguido()
        local stats = getStats()
        return stats and stats:GetAttribute("isBeingChased") == true
end

local function lmsActiva()
        return ReplicatedStorage:GetAttribute("LMSActive") == true
end

local function enJuego()
        local char = localPlayer.Character
        return char ~= nil and CollectionService:HasTag(char, "in-game")
end

local function setCanMove(valor)
        local stats = getStats()
        if stats then
                stats:SetAttribute("canMove", valor)
                stats:SetAttribute("canJump", valor)
        end
end

-- ── 1) Salto de zona: "prepare" ─────────────────────────────────────────────

local lastPreparedZone = nil

local function alPrepararZona(mapName)
        if typeof(mapName) ~= "string" or mapName == "" then return end
        if lastPreparedZone == mapName then return end -- idempotente por zona
        lastPreparedZone = mapName
        local tInicio = os.clock()
        local participante = enJuego()

        -- a) persecución clavada + música de chase (todos)
        pcall(function()
                local stats = getStats()
                if stats then
                        stats:SetAttribute("isBeingChased", false)
                end
                local mainSounds = SoundService:FindFirstChild("mainSounds")
                local chase = mainSounds and mainSounds:FindFirstChild("chase")
                if chase then
                        chase:Stop()
                end
        end)

        -- b) participantes: cubrir el teletransporte, cerrar espectador, HUD y cámara, congelar
        if participante then
                pcall(function()
                        local hud = getHud()
                        if hud then
                                local sfx = getScreenEffects()
                                if sfx then
                                        sfx.setTransition(1.5, Color3.fromRGB(255, 255, 255))
                                end
                                local spectate = hud:FindFirstChild("spectate")
                                if spectate then spectate.Visible = false end
                                local selection = hud:FindFirstChild("selection")
                                if selection then selection.Visible = false end
                                local abilities = hud:FindFirstChild("abilities")
                                if abilities then abilities.Visible = true end
                                local timerHud = hud:FindFirstChild("timer")
                                if timerHud then timerHud.Visible = true end
                                local message = hud:FindFirstChild("message")
                                if message then message.Visible = false end
                                -- las barras de vida las esconde el módulo de espectador al
                                -- cerrarse; se vuelven a mostrar aquí (y otra vez un instante
                                -- después, por si ese cierre llegara después)
                                local healthbars = hud:FindFirstChild("healthbars")
                                if healthbars then healthbars.Visible = true end
                                task.delay(0.15, function()
                                        if enJuego() and hud.Parent and healthbars and healthbars.Parent then
                                                healthbars.Visible = true
                                        end
                                end)
                        end
                        local cam = workspace.CurrentCamera
                        local char = localPlayer.Character
                        local hum = char and char:FindFirstChild("Humanoid")
                        if cam and hum then
                                cam.CameraType = Enum.CameraType.Custom
                                cam.CameraSubject = hum
                        end
                end)
                setCanMove(false)
        end

        -- c) todos: esperar la carpeta del mapa nueva → entorno + música de la zona
        task.spawn(function()
                local t0 = os.clock()
                while not mapaEsta(mapName) and os.clock() - t0 < 15 do
                        task.wait(0.25)
                end

                pcall(function()
                        local fn = getEnviromentFunc("requestEnviroment")
                        if fn then
                                -- participantes: modo "regular"; espectadores: "bypass" (su
                                -- estado isDead ignoraría el cambio de mapa)
                                fn(mapName, participante and "regular" or "bypass")
                        end
                end)

                if MUSICA_POR_ZONA == "selection" and not TEMA_PROPIO_FINAL_ESCAPE then
                        task.wait(0.3)
                        if not estaSiendoPerseguido() and not lmsActiva() then
                                forzarSonido(mapName .. "_selection")
                        end
                end
        end)

        -- d) participantes: confirmar "ready" cuando haya suelo, y reproducir la intro
        if participante then
                task.spawn(function()
                        -- confirmación al servidor (suelta el ancla al recibirla)
                        local tReady = os.clock()
                        while not mapaEsta(mapName) or not sueloBajoElPersonaje() do
                                if os.clock() - tReady >= READY_TIMEOUT then break end
                                task.wait(0.1)
                        end
                        if mapaEsta(mapName) and sueloBajoElPersonaje() and enJuego() then
                                pcall(function()
                                        local zoneRemote = ReplicatedStorage:FindFirstChild("finalEscapeZone")
                                        if zoneRemote then
                                                zoneRemote:FireServer(mapName, "ready")
                                        end
                                end)
                        end

                        -- intro del mapa nuevo (misma que al empezar una ronda)
                        if not INTRO_POR_ZONA then
                                setCanMove(true)
                                return
                        end
                        local restante = INTRO_RETARDO - (os.clock() - tInicio)
                        if restante > 0 then
                                task.wait(restante)
                        end
                        local intro = getIntro()
                        -- setIntroStuff define playIntro al cargar el módulo; por si aún no
                        local tIntro = os.clock()
                        while intro and type(intro.playIntro) ~= "function" and os.clock() - tIntro < 5 do
                                task.wait(0.1)
                        end
                        local reproducida = false
                        if intro and type(intro.playIntro) == "function" then
                                local ok, res = pcall(intro.playIntro, 0, mapName)
                                reproducida = ok and res == true
                        end
                        if reproducida then
                                -- la intro devuelve el movimiento al ocultarse; red de seguridad
                                task.delay(16, function()
                                        local hud = getHud()
                                        local introFrame = hud and hud:FindFirstChild("intro")
                                        if not (introFrame and introFrame.Visible) then
                                                setCanMove(true)
                                        end
                                end)
                        else
                                -- sin intro no hay motivo para seguir congelados
                                task.wait(1)
                                setCanMove(true)
                        end
                end)
        end
end

-- ── 2) Música de selección en Final Escape ─────────────────────────────────
-- El soundtrack "finalEscape" no existe en dataStorage, así que el flujo
-- normal deja la música del lobby durante toda la selección. Forzamos el
-- tema de selección del mapa (que sí existe para todos los mapas).

local function musicaDeSeleccion()
        if TEMA_PROPIO_FINAL_ESCAPE then return end
        task.delay(1.5, function()
                local char = localPlayer.Character
                if not char or not char:HasTag("selecting") then return end
                if estaSiendoPerseguido() or lmsActiva() then return end
                forzarSonido(mapaActual() .. "_selection")
        end)
end

-- ── 3) Conexiones ───────────────────────────────────────────────────────────

local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay", 30)
if not settingsDisplay then return end
local gamemodeValue = settingsDisplay:WaitForChild("gamemode", 30)
if not gamemodeValue then return end

local function enFinalEscape()
        return gamemodeValue.Value == "finalEscape"
end

-- Remote de zonas (el servidor lo crea en runtime; reintentar hasta 60s)
task.spawn(function()
        local zoneRemote = nil
        local t0 = os.clock()
        while not zoneRemote and os.clock() - t0 < 60 do
                zoneRemote = ReplicatedStorage:FindFirstChild("finalEscapeZone")
                if not zoneRemote then task.wait(1) end
        end
        if not zoneRemote then return end

        guardar(zoneRemote.OnClientEvent:Connect(function(mapName, phase)
                -- phase = "prepare" (servidor S69) o nil (servidor antiguo): mismo tratamiento
                if phase ~= nil and phase ~= "prepare" then return end
                alPrepararZona(mapName)
        end))
end)

-- Selección de personaje: tag "selecting" en MI personaje
guardar(CollectionService:GetInstanceAddedSignal("selecting"):Connect(function(inst)
        if inst ~= localPlayer.Character then return end
        if not enFinalEscape() then return end
        musicaDeSeleccion()
end))

if localPlayer.Character and localPlayer.Character:HasTag("selecting") and enFinalEscape() then
        musicaDeSeleccion()
end

-- Fin de selección → ZONA 1 con la misma regla de música
guardar(CollectionService:GetInstanceRemovedSignal("selecting"):Connect(function(inst)
        if inst ~= localPlayer.Character then return end
        if not enFinalEscape() then return end
        if not ZONA_1_TAMBIEN or MUSICA_POR_ZONA ~= "selection" then return end

        local mapName = mapaActual()
        task.delay(6, function()
                local char = localPlayer.Character
                if not char or not char:HasTag("in-game") then return end
                if estaSiendoPerseguido() or lmsActiva() then return end

                local gameOverVal = settingsDisplay:FindFirstChild("gameOver")
                if gameOverVal and gameOverVal.Value == true then return end

                forzarSonido(mapName .. "_selection")
        end)
end))

print("[FINAL ESCAPE v2.0] FinalEscapeFix listo · intro por zona: "
        .. (INTRO_POR_ZONA and "sí" or "no") .. " · música: " .. MUSICA_POR_ZONA)
