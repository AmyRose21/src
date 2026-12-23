--!nonstrict
-- ═══════════════════════════════════════════════════════════════════════════
-- FinalEscapeFix.client.luau  (LocalScript → StarterGui/client/)
-- [FIX MODO FINAL ESCAPE — LADO CLIENTE]
--
-- Arregla, SOLO en el modo Final Escape:
--   1) MÚSICA: al saltar de zona no sonaba nada (o la del lobby). El que era
--      perseguido al escapar quedaba con isBeingChased=true para siempre (el
--      loop del servidor solo mira jugadores in-game), y la música principal
--      quedaba pausada. Aquí se limpia el estado de persecución, se apaga la
--      música de chase y se fuerza la música de la zona nueva.
--   2) CÁMARA: al escapar quedabas en modo espectador (viendo a otro jugador)
--      y la transición de zona ocultaba el GUI pero NUNCA devolvía la cámara:
--      "no veía a mi personaje en el spawn". Aquí se restaura.
--   3) SELECCIÓN: el soundtrack "finalEscape" NO existe en dataStorage, así
--      que durante la selección de personajes sonaba la música del lobby.
--      Aquí se fuerza el tema de selección DEL MAPA (mapa.."_selection"),
--      igual que en modo normal.
--
-- El servidor avisa cada salto de zona con el RemoteEvent
-- ReplicatedStorage.finalEscapeZone (lo crea rounds.luau en runtime).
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

local function getHud()
        local pg = localPlayer:FindFirstChild("PlayerGui")
        if not pg then return nil end
        local gui = pg:FindFirstChild("gui")
        return gui and gui:FindFirstChild("hud")
end

local function mapaActual()
        local gameFolder = workspace:FindFirstChild("game")
        local currentMap = gameFolder and gameFolder:FindFirstChild("currentMap")
        if not currentMap then return "lobby" end
        local f = currentMap:FindFirstChildOfClass("Folder")
        return f and f.Name or "lobby"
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

local function estaSiendoPerseguido()
        local stats = getStats()
        return stats and stats:GetAttribute("isBeingChased") == true
end

local function lmsActiva()
        return ReplicatedStorage:GetAttribute("LMSActive") == true
end

-- ── 1) Refresco completo al saltar de zona ─────────────────────────────────

local function refrescarZona(mapName)
        task.spawn(function()
                if typeof(mapName) ~= "string" or mapName == "" then return end

                -- Esperar a que la carpeta del mapa exista de verdad en currentMap
                local gameFolder = workspace:FindFirstChild("game")
                local currentMap = gameFolder and gameFolder:FindFirstChild("currentMap")
                if currentMap then
                        local t0 = os.clock()
                        while not currentMap:FindFirstChild(mapName) and os.clock() - t0 < 10 do
                                task.wait(0.25)
                        end
                end

                -- a) Limpiar persecución clavada + apagar música de chase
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

                -- b) Restaurar cámara propia + cerrar espectador
                pcall(function()
                        local cam = workspace.CurrentCamera
                        local char = localPlayer.Character
                        local hum = char and char:FindFirstChild("Humanoid")
                        if cam and hum then
                                cam.CameraType = Enum.CameraType.Custom
                                cam.CameraSubject = hum
                        end
                        local hud = getHud()
                        local spectate = hud and hud:FindFirstChild("spectate")
                        if spectate then
                                spectate.Visible = false
                        end
                end)

                -- c) Refrescar entorno (cielo, ambiente, filtros) + música de la zona
                pcall(function()
                        local fn = getEnviromentFunc("requestEnviroment")
                        if fn then
                                fn(mapName, "regular")
                        end
                end)

                task.wait(0.3)

                pcall(function()
                        local key = (MUSICA_POR_ZONA == "selection") and (mapName .. "_selection") or mapName
                        forzarSonido(key)
                end)
        end)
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

        guardar(zoneRemote.OnClientEvent:Connect(function(mapName)
                if typeof(mapName) ~= "string" then return end
                refrescarZona(mapName)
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
