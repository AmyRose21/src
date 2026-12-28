-- ============================================================================
-- [DANTE S47] DanteAnimator — animador EXTERNO del rig R15 de Dante
-- ============================================================================
-- FIN DEFINITIVO de la pose T SIN TOCAR EL RIG. Este LocalScript vive en
-- StarterGui > client > DanteAnimator y anima el cuerpo visible de Dante
-- DESDE FUERA: ya NO hay que pegar ningun script dentro del rig.
--
-- QUE PASO CON S46 (por que "SIN ANIMADOR" aunque el Animate tenga info):
-- el animador de S46 iba PEGADO DENTRO del rig como hijo directo llamado
-- "DanteAnimate". Eso dependia de un pegado manual perfecto:
--   * En Studio el rig vive en Workspace.characters.Dante y AL ARRANCAR el
--     juego morphs.server.luau MUEVE la carpeta a ServerStorage.characters
--     (la guia S46 decia "ServerStorage" = en modo edicion no existe ahi).
--   * Si la info se pega en el "Animate" VIEJO del dump (revivir el stub),
--     el morph lo RENOMBRA a "Animate_Drawers" y lo DESACTIVA (bloque [2]
--     del morph) -> el pegado muere y el panel dice "SIN ANIMADOR".
--   * Si se pega en un contenedor/StarterCharacter equivocado, el clon del
--     rig no lo trae.
-- S47 saca el animador del rig por completo: vive en StarterGui > client
-- (la misma carpeta donde ya reemplazaste DanteMovementDebug y dataStorage
-- mil veces) y encuentra el rig el solo. No requiere tocar ServerStorage,
-- ni Workspace.characters, ni el dummy de seleccion.
--
-- COMO ENCUENTRA EL RIG (sin pegar nada dentro):
--   * el hijo "DanteRig" del personaje del jugador local (el morph lo mete
--     al seleccionar a Dante), y
--   * cualquier modelo "dante dummy" que aparezca en el Workspace (preview
--     de la pantalla de seleccion) -> reproduce solo la animacion de parada.
--
-- CONVIVENCIA CON EL ANIMADOR INTERNO (S46): si algun dia el rig trae su
-- propio "DanteAnimate" adentro y este reporta build (atributo
-- DanteAnimateBuild), el externo SE RETIRA (uno solo anima, nunca dos).
-- Si el interno existe pero esta viejo/roto (no reporta build), el externo
-- lo apaga localmente y toma el mando.
--
-- ARQUITECTURA (proxy TD): el rig va ANIDADO dentro del personaje del
-- jugador. La fisica y los estados los lleva el Humanoid del PROXY (avatar
-- invisible); el rig es el cuerpo visible y reproduce SUS animaciones en
-- SU Animator. Este script SOLO anima el rig del jugador local (las
-- animaciones se replican solas al resto de clientes).
--
-- FUENTES DE IDS (en orden de prioridad — igual que S46):
--   1. dataStorage.animations.dante (StarterGui > client > dataStorage)
--      — LUGAR DE EDICION de la duena. Claves: idle / walk / run / jump /
--      fall / land / grabbed / downed (2: downed + crawl) / dead / stunned.
--   2. Cajones del rig: "Animate_Drawers" / "Animate" (override por rig).
--   3. DEFAULT_IDS (las animaciones subidas por la duena — ultima instancia).
--
-- [S49] SALTOS (pedido de la duena):
--   * Salto NORMAL -> animacion "jump". Se detecta con el EVENTO de salto del
--     Humanoid (Humanoid.StateChanged -> Jumping), igual que hace el juego
--     con los personajes de TD (animator/init.luau whenJumping), con fundido
--     rapido de 0.05s y un minimo de 0.3s en pantalla: antes se miraba el
--     estado solo 10 veces por segundo con fundido de 0.15s y el salto se
--     "perdia" a veces.
--   * Salto CORRIENDO -> animacion "fall" (no hay ni se lee ninguna
--     animacion propia de salto-corriendo). "Corriendo" = isRunning de los
--     stats Y velocidad horizontal real por encima de caminar + 4: antes
--     bastaba con tener Shift apretado (o el sprint en modo alternado) para
--     que un salto parado saliera como salto-corriendo.
--
-- VALIDACION: cada estado usa el primer candidato cuya pista carga. Las ids
-- de OTRO dueño "cargan" pero quedan en Length 0 -> se re-evalua a los
-- ~2.5s y ~6s y se cambia al siguiente candidato vivo (cambio en caliente).
-- Si NINGUN candidato vive, el estado cae a un hermano vivo: nunca mas T.
-- Todo se reporta en consola con prefijo [DANTE-ANIMATOR].
--
-- DEBUG: rig.DanteAnimState (lo lee el panel F8 del DanteMovementDebug) y
-- rig.DanteAnimateBuild = "S47-ext" (chequeo de instalacion del panel).
-- ============================================================================

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local BUILD = "S49"
local EXT_BUILD = BUILD .. "-ext"
local PREFIX = "[DANTE-ANIMATOR]"

local LocalPlayer = Players.LocalPlayer

-- ---------------------------------------------------------------- defaults --
-- Animaciones subidas por la duena (cargan en ESTE juego). Ultima instancia:
-- lo normal es que mande dataStorage.animations.dante.
local DEFAULT_IDS = {
        idle = 114242084724321,
        walk = 119704731157430,
        run = 73157125998404,
        jump = 103691164485421,
        fall = 130153371373870,
        crawl = 71615767369070, -- [VIEJA PursuitCore] no carga aqui
        downed = 140045885855455, -- [VIEJA PursuitCore] no carga aqui
        die = 90560338106849,
        stunned = 114242084724321,
        grabbed = 104708347226899, -- generico del juego
}

-- [S49] Salto: minimo de tiempo que la animacion "jump" se mantiene en
-- pantalla desde que empieza el salto (el estado Jumping del engine dura
-- ~0.3s con JumpPower 60, pero un salto corto soltando la tecla dura menos
-- y la animacion se cortaba antes de verse).
local JUMP_MIN_TIME = 0.3
-- [S49] Fundido de entrada por estado (el resto usa 0.15s). El salto entra
-- rapido como en el animator del juego (whenJumping usa 0.05).
local FADE_IN = {
        jump = 0.05,
}

-- Estados que este animador maneja (y su hermano si ningun candidato vive).
-- [S49] ya NO existe el estado "sprintJump": el salto corriendo usa "fall".
local STATE_KEYS = {
        "idle", "walk", "run", "jump", "fall",
        "crawl", "downed", "die", "stunned", "grabbed",
}

local FALLBACK_STATE = {
        crawl = "downed",
        downed = "idle",
        die = "idle",
        stunned = "idle",
        grabbed = "idle",
        fall = "idle",
        jump = "idle",
        walk = "idle",
        run = "walk",
}

local TRACK_PRIORITY = {
        idle = Enum.AnimationPriority.Core,
        walk = Enum.AnimationPriority.Core,
        run = Enum.AnimationPriority.Core,
        jump = Enum.AnimationPriority.Core,
        fall = Enum.AnimationPriority.Core,
        crawl = Enum.AnimationPriority.Action,
        downed = Enum.AnimationPriority.Action,
        die = Enum.AnimationPriority.Action,
        stunned = Enum.AnimationPriority.Action,
        grabbed = Enum.AnimationPriority.Action,
}

-- Nombres alternativos de cajones (el dump original usa mayusculas).
local DRAWER_ALIASES = {
        die = { "die", "dead" },
}

-- -------------------------------------------------- lectura de cajones ------
-- Devuelve un id de animacion desde un "cajon" en cualquiera de los 4
-- formatos del dump original. nil si el cajon no aporta nada util.
local function animationIdFromDrawer(drawer): number?
        if not drawer then
                return nil
        end
        if drawer:IsA("Animation") then
                local id = tonumber(string.match(drawer.AnimationId or "", "%d+"))
                return id
        end
        if drawer:IsA("StringValue") then
                local value = drawer.Value
                if type(value) == "string" and #value > 0 then
                        local num = tonumber(string.match(value, "%d+"))
                        if num and num > 0 then
                                return num
                        end
                end
                return nil
        end
        -- contenedor con hijas Animation: se elige una al azar
        local variants = {}
        for _, child in ipairs(drawer:GetChildren()) do
                if child:IsA("Animation") then
                        local id = tonumber(string.match(child.AnimationId or "", "%d+"))
                        if id then
                                table.insert(variants, id)
                        end
                end
        end
        if #variants > 0 then
                return variants[math.random(1, #variants)]
        end
        -- NumberValue (u otro Value con numero)
        local ok, value = pcall(function()
                return (drawer :: any).Value
        end)
        if ok and type(value) == "number" and value > 0 then
                return math.floor(value)
        end
        return nil
end

-- ------------------------------------------------------------ dataStorage ---
-- Lee la entrada animations.dante del dataStorage del cliente (el lugar donde
-- la duena edita las ids). Devuelve "ok" / "sin-entrada" / "no".
local function firstIdFrom(anims, key: string, index: number?)
        local arr = anims[key]
        if type(arr) ~= "table" then
                return nil
        end
        return tonumber(arr[index or 1])
end

-- ---------------------------------------------------------- sesiones -------
-- Una sesion = un rig animado (el DanteRig del jugador local, o un dummy de
-- seleccion). Todo el estado de pistas vive dentro de la sesion.
local sessions = {} -- rig -> session

local function newCandidatesTable()
        local t = {}
        for _, state in ipairs(STATE_KEYS) do
                t[state] = {}
        end
        return t
end

local function addCandidate(candidates, state: string, id, source: string)
        id = tonumber(id)
        if not id or id <= 0 then
                return false
        end
        id = math.floor(id)
        local list = candidates[state]
        for _, c in ipairs(list) do
                if c.id == id then
                        return false
                end
        end
        table.insert(list, { id = id, source = source })
        return true
end

local function harvestDataStorage(candidates): string
        if not LocalPlayer then
                return "no"
        end
        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        if not playerGui then
                return "no"
        end
        local holder = playerGui:FindFirstChild("client") or playerGui
        local module = holder:FindFirstChild("dataStorage")
        if not module or not module:IsA("ModuleScript") then
                return "no"
        end

        local ok, ds = pcall(require, module)
        if not ok or type(ds) ~= "table" then
                return "no"
        end
        local ok2, anims = pcall(function()
                return ds.requestAsset("animations", "dante")
        end)
        if not ok2 or type(anims) ~= "table" then
                return "sin-entrada"
        end

        addCandidate(candidates, "idle", firstIdFrom(anims, "idle"), "dataStorage")
        addCandidate(candidates, "walk", firstIdFrom(anims, "walk"), "dataStorage")
        addCandidate(candidates, "run", firstIdFrom(anims, "run"), "dataStorage")
        addCandidate(candidates, "jump", firstIdFrom(anims, "jump"), "dataStorage")
        addCandidate(candidates, "fall", firstIdFrom(anims, "fall"), "dataStorage")
        addCandidate(candidates, "crawl", firstIdFrom(anims, "downed", 2), "dataStorage")
        addCandidate(candidates, "downed", firstIdFrom(anims, "downed", 1), "dataStorage")
        addCandidate(candidates, "die", firstIdFrom(anims, "dead"), "dataStorage")
        addCandidate(candidates, "stunned", firstIdFrom(anims, "stunned"), "dataStorage")
        addCandidate(candidates, "grabbed", firstIdFrom(anims, "grabbed"), "dataStorage")
        return "ok"
end

local function harvestDrawers(candidates, container)
        if not container then
                return
        end
        for _, state in ipairs(STATE_KEYS) do
                local names = DRAWER_ALIASES[state] or { state }
                for _, name in ipairs(names) do
                        local drawer = container:FindFirstChild(name)
                        if drawer then
                                local id = animationIdFromDrawer(drawer)
                                if id then
                                        addCandidate(candidates, state, id, "cajon")
                                end
                        end
                end
        end
end

-- Construye la lista completa de candidatos (dataStorage primero).
local function buildSessionCandidates(session)
        session.candidates = newCandidatesTable()
        local res = harvestDataStorage(session.candidates)
        harvestDrawers(session.candidates, session.rig:FindFirstChild("Animate_Drawers"))
        harvestDrawers(session.candidates, session.rig:FindFirstChild("Animate"))
        for _, state in ipairs(STATE_KEYS) do
                addCandidate(session.candidates, state, DEFAULT_IDS[state], "default")
        end
        return res
end

-- ---------------------------------------------------------------- tracks ----
local function loadTrack(session, id: number): AnimationTrack?
        id = math.floor(id)
        if session.trackCache[id] ~= nil then
                return session.trackCache[id] or nil
        end
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://" .. tostring(id)
        local ok, track = pcall(function()
                return session.animator:LoadAnimation(anim)
        end)
        if ok and track then
                session.trackCache[id] = track
                return track
        end
        session.trackCache[id] = false
        if not session.warnedIds[id] then
                session.warnedIds[id] = true
                warn(PREFIX .. " LoadAnimation fallo para id=" .. tostring(id) .. " (animacion inexistente).")
        end
        return nil
end

local function pickTracks(session)
        for _, state in ipairs(STATE_KEYS) do
                session.tracks[state] = nil
                session.trackSource[state] = nil
                for _, c in ipairs(session.candidates[state]) do
                        local t = loadTrack(session, c.id)
                        if t then
                                t.Priority = TRACK_PRIORITY[state] or Enum.AnimationPriority.Core
                                session.tracks[state] = t
                                session.trackSource[state] = c.source
                                break
                        end
                end
        end
end

local function stateHasLiveTrack(session, state: string): boolean
        local t = session.tracks[state]
        return t ~= nil and t.Length > 0
end

-- Sigue la cadena de hermanos hasta encontrar un estado con pista viva.
local function resolveLiveFallback(session, state: string): string?
        local fb = FALLBACK_STATE[state]
        local depth = 0
        while fb and depth < 5 do
                if stateHasLiveTrack(session, fb) then
                        return fb
                end
                fb = FALLBACK_STATE[fb]
                depth += 1
        end
        return nil
end

local function validateTracks(session): boolean
        local changed = {}

        for _, state in ipairs(STATE_KEYS) do
                local current = session.tracks[state]
                if current and current.Length == 0 then
                        -- pista muerta: primer candidato VIVO
                        local deadId = nil
                        for _, c in ipairs(session.candidates[state]) do
                                if session.trackCache[c.id] == current then
                                        deadId = c.id
                                        break
                                end
                        end
                        for _, c in ipairs(session.candidates[state]) do
                                local t = loadTrack(session, c.id)
                                if t and t.Length > 0 then
                                        t.Priority = TRACK_PRIORITY[state] or Enum.AnimationPriority.Core
                                        if session.currentTrack == current then
                                                current:Stop(0.1)
                                                t:Play(0.1)
                                                session.currentTrack = t
                                        end
                                        session.tracks[state] = t
                                        session.trackSource[state] = c.source
                                        changed[state] = true
                                        warn(string.format(
                                                "%s %s: la id %s no es jugable en este juego (subida por otro dueño) -> usando la %s (%s).",
                                                PREFIX,
                                                state,
                                                tostring(deadId),
                                                tostring(c.id),
                                                c.source
                                        ))
                                        break
                                end
                        end
                end
        end

        -- estados sin NINGUNA pista viva -> hermano vivo (nunca pose T)
        for _, state in ipairs(STATE_KEYS) do
                if session.tracks[state] and not stateHasLiveTrack(session, state) then
                        local fb = resolveLiveFallback(session, state)
                        if fb then
                                session.tracks[state] = session.tracks[fb]
                                session.trackSource[state] = (session.trackSource[fb] or "?") .. " (hermano)"
                                changed[state] = true
                                warn(string.format(
                                        "%s El estado '%s' no tiene ninguna animacion jugable (ids viejas de PursuitCore). Se usa la de '%s' mientras tanto: re-sube esa animacion y pon su id en dataStorage.animations.dante.",
                                        PREFIX,
                                        state,
                                        fb
                                ))
                        end
                end
        end

        return next(changed) ~= nil
end

local function reportSummary(session, liveCheck: boolean?)
        local parts = {}
        for _, state in ipairs(STATE_KEYS) do
                local t = session.tracks[state]
                local list = session.candidates[state]
                if not t then
                        if #list > 0 then
                                table.insert(parts, state .. ":sin pista")
                        else
                                table.insert(parts, state .. ":sin ids")
                        end
                elseif liveCheck and not stateHasLiveTrack(session, state) then
                        table.insert(parts, state .. ":MUERTA(" .. tostring(list[1] and list[1].id) .. ")")
                else
                        table.insert(parts, state .. ":" .. tostring(session.trackSource[state]))
                end
        end
        print(PREFIX .. " " .. BUILD .. " externo activo (" .. session.label .. "). " .. table.concat(parts, ", "))
end

-- ------------------------------------------------------- modo de lectura ----
-- Busca el personaje proxy (un Model ancestro con Humanoid directo). Si no
-- existe, el rig esta suelto (dummy de seleccion) y se lee a si mismo.
local function findProxyCharacter(rig)
        local model = rig:FindFirstAncestorWhichIsA("Model")
        while model do
                if model:FindFirstChildOfClass("Humanoid") then
                        return model
                end
                model = model:FindFirstAncestorWhichIsA("Model")
        end
        return nil
end

local function refreshProxyMode(session)
        local character = findProxyCharacter(session.rig)
        session.character = character
        session.proxyHumanoid = character and character:FindFirstChildOfClass("Humanoid") or nil
        session.isProxyMode = character ~= nil and session.proxyHumanoid ~= nil
        session.statsGui = nil
        if session.isProxyMode and LocalPlayer then
                local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
                if playerGui then
                        session.statsGui = playerGui:FindFirstChild("stats")
                end
        end
end

local function setCurrentState(session, stateName: string)
        if session.currentState == stateName then
                return
        end
        local newTrack = session.tracks[stateName]
        if not newTrack then
                return
        end
        if session.currentTrack and session.currentTrack ~= newTrack then
                session.currentTrack:Stop(0.15)
        end
        -- [S49] fundido de entrada por estado (el salto entra en 0.05s)
        newTrack:Play(FADE_IN[stateName] or 0.15)
        session.currentTrack = newTrack
        session.currentState = stateName
        session.rig:SetAttribute("DanteAnimState", stateName)
end

-- Umbral adaptativo: la intencion (isRunning de los stats del TD) manda;
-- sin stats, se dispara run al superar walkingSpeed + 4 medido en el HRP.
local function horizontalSpeed(session): number
        local root = (session.isProxyMode and session.character:FindFirstChild("HumanoidRootPart"))
                or session.rig:FindFirstChild("HumanoidRootPart")
        if not root then
                return 0
        end
        local vel = root.AssemblyLinearVelocity
        return Vector3.new(vel.X, 0, vel.Z).Magnitude
end

-- [S49] "De verdad corriendo": la intencion (isRunning) Y velocidad real por
-- encima de caminar + 4. Con Shift apretado estando parado isRunning es
-- true, pero eso NO es correr (el juego activa isRunning con la tecla).
local function isReallyRunning(session): boolean
        local isRunning = session.statsGui ~= nil and session.statsGui:GetAttribute("isRunning") == true
        if not isRunning then
                return false
        end
        local walkSpeedAttr = session.statsGui and session.statsGui:GetAttribute("walkingSpeed")
        local threshold = (type(walkSpeedAttr) == "number" and walkSpeedAttr or 16) + 4
        return horizontalSpeed(session) > threshold
end

-- [S49] registra el inicio de un salto ("jump" o "fall" si es corriendo).
local function noteJump(session, kind: string)
        session.jumpStartedAt = os.clock()
        session.jumpKind = kind
end

local function computeState(session): string
        if not session.isProxyMode then
                -- rig suelto (dummy de seleccion): solo pose de parada
                return "idle"
        end

        local character = session.character
        local humanoid = session.proxyHumanoid

        -- muerte (tag del TD o salud del proxy)
        if character:HasTag("dead") or humanoid.Health <= 0 then
                return "die"
        end

        -- downed del TD: gateando si hay input, tumbado si no
        if character:HasTag("downed") then
                if humanoid.MoveDirection.Magnitude > 0.1 then
                        return "crawl"
                end
                return "downed"
        end

        -- stun y agarre con animacion propia si existe
        if character:HasTag("stunned") then
                if session.tracks.stunned then
                        return "stunned"
                end
                return "idle"
        end

        if character:HasTag("grabbed") then
                if session.tracks.grabbed then
                        return "grabbed"
                end
                return "idle"
        end

        local state = humanoid:GetState()

        if state == Enum.HumanoidStateType.Freefall then
                -- [S49] el salto NORMAL se mantiene en pantalla el minimo de
                -- tiempo aunque el engine ya haya pasado a caer (un salto
                -- corto soltando la tecla dura menos que la animacion).
                if session.jumpKind == "jump" and session.jumpStartedAt
                        and os.clock() - session.jumpStartedAt < JUMP_MIN_TIME then
                        return "jump"
                end
                return "fall"
        end

        if state == Enum.HumanoidStateType.Jumping then
                -- [S49] salto corriendo -> "fall"; salto normal -> "jump".
                -- Solo se registra el salto la primera vez que se ve.
                local kind = isReallyRunning(session) and "fall" or "jump"
                if not session.jumpStartedAt or session.jumpKind ~= kind then
                        noteJump(session, kind)
                end
                return kind
        end

        if state == Enum.HumanoidStateType.Climbing or state == Enum.HumanoidStateType.Swimming then
                return "walk"
        end

        -- [S49] en el suelo: olvida el salto anterior (cada salto nuevo se
        -- vuelve a registrar, tanto si lo ve el evento como el sondeo)
        if session.jumpStartedAt then
                session.jumpStartedAt = nil
                session.jumpKind = nil
        end

        if humanoid.MoveDirection.Magnitude > 0.1 then
                local isRunning = session.statsGui ~= nil and session.statsGui:GetAttribute("isRunning") == true
                if isRunning then
                        return "run"
                end
                local walkSpeedAttr = session.statsGui and session.statsGui:GetAttribute("walkingSpeed")
                local threshold = (type(walkSpeedAttr) == "number" and walkSpeedAttr or 16) + 4
                if horizontalSpeed(session) > threshold then
                        return "run"
                end
                return "walk"
        end

        return "idle"
end

-- Tras un rebuild de pistas, forzar el cambio en caliente si el estado
-- actual apunta a una pista distinta de la que suena.
local function refreshCurrentTrack(session)
        local state = session.currentState
        if state and session.tracks[state] and session.currentTrack ~= session.tracks[state] then
                if session.currentTrack then
                        session.currentTrack:Stop(0.1)
                end
                session.tracks[state]:Play(0.1)
                session.currentTrack = session.tracks[state]
                session.rig:SetAttribute("DanteAnimState", state)
        end
end

-- ------------------------------------------------------ salto por evento ----
-- [S49] El salto se detecta con el EVENTO del Humanoid del proxy (igual que
-- el animator del juego hace con los personajes de TD: whenJumping), sin
-- esperar al siguiente sondeo de 0.1s. Asi el salto normal siempre muestra
-- su animacion, y el salto corriendo pasa a "fall" desde el primer instante.
local function onProxyStateChanged(session, newState)
        if newState == Enum.HumanoidStateType.Jumping then
                if not session.alive or not session.ready or not session.isProxyMode then
                        return
                end
                local kind = isReallyRunning(session) and "fall" or "jump"
                noteJump(session, kind)
                local ok, err = pcall(setCurrentState, session, kind)
                if not ok then
                        warn(PREFIX .. " error al animar el salto: " .. tostring(err))
                end
        elseif newState == Enum.HumanoidStateType.Landed then
                -- en el suelo: el siguiente salto vuelve a registrarse
                session.jumpStartedAt = nil
                session.jumpKind = nil
        end
end

-- Mantiene la conexion de StateChanged apuntando al Humanoid del proxy
-- actual (el rig suelto -> dummy no tiene; al entrar en un personaje si).
local function bindProxyState(session)
        local hum = session.proxyHumanoid
        if session.proxyStateConn and session.proxyStateHumanoid == hum then
                return
        end
        if session.proxyStateConn then
                pcall(function()
                        session.proxyStateConn:Disconnect()
                end)
                session.proxyStateConn = nil
        end
        session.proxyStateHumanoid = hum
        if hum then
                session.proxyStateConn = hum.StateChanged:Connect(function(_, newState)
                        onProxyStateChanged(session, newState)
                end)
        end
end

-- ------------------------------------------------------------ heartbeat -----
-- Un solo Heartbeat global alimenta todas las sesiones (rig del jugador +
-- dummies de seleccion) a 10 Hz cada una. Las sesiones aun en montaje
-- (session.ready) se ignoran hasta terminar su arranque.
RunService.Heartbeat:Connect(function(deltaTime)
        for _, session in pairs(sessions) do
                if not session.alive or not session.ready
                        or not session.rig.Parent or not session.rigHumanoid
                        or not session.rigHumanoid.Parent then
                        continue
                end

                session.accumulator += deltaTime
                if session.accumulator < 0.1 then
                        continue
                end
                session.accumulator = 0
                session.tickCount += 1

                -- modo proxy: si el rig estaba suelto (dummy) y se metio en un
                -- personaje, o el proxy humanoide murio, re-leer el modo
                if not session.isProxyMode or not (session.proxyHumanoid and session.proxyHumanoid.Parent) then
                        refreshProxyMode(session)
                        bindProxyState(session) -- [S49]
                end

                -- dataStorage tardio: reintentar hasta 15s y reconstruir al hallarlo
                if not session.dataStorageSeen then
                        session.dataStorageAttempts += 1
                        local res = harvestDataStorage(session.candidates)
                        if res == "ok" then
                                session.dataStorageSeen = true
                                buildSessionCandidates(session)
                                pickTracks(session)
                                validateTracks(session)
                                refreshCurrentTrack(session)
                                reportSummary(session, false)
                        elseif res == "sin-entrada" then
                                session.dataStorageSeen = true
                                warn(PREFIX .. " El dataStorage del cliente no tiene la entrada animations.dante: usando cajones/defaults.")
                        elseif session.dataStorageAttempts >= 150 then
                                session.dataStorageSeen = true
                                warn(PREFIX .. " dataStorage del cliente no aparecio en 15s: quedan cajones/defaults.")
                        end
                end

                -- re-validacion: las ids ajenas cargan Length 0 y fallan async
                if session.tickCount == 25 or session.tickCount == 60 then
                        if validateTracks(session) then
                                refreshCurrentTrack(session)
                        end
                        reportSummary(session, true)
                end

                local ok, stateName = pcall(computeState, session)
                if ok and stateName then
                        setCurrentState(session, stateName)
                end
        end
end)

-- --------------------------------------------------------- ciclo de vida ----
local function stopSession(session)
        if not session.alive then
                return
        end
        session.alive = false
        if session.currentTrack then
                pcall(function()
                        session.currentTrack:Stop(0.1)
                end)
        end
        if session.rigParentConn then
                pcall(function()
                        session.rigParentConn:Disconnect()
                end)
        end
        if session.rigDestroyingConn then
                pcall(function()
                        session.rigDestroyingConn:Disconnect()
                end)
        end
        if session.proxyStateConn then -- [S49]
                pcall(function()
                        session.proxyStateConn:Disconnect()
                end)
                session.proxyStateConn = nil
        end
        sessions[session.rig] = nil
end

local function startSession(rig: Model, label: string)
        if sessions[rig] then
                return
        end

        local session = {
                rig = rig,
                label = label,
                alive = true,
                accumulator = 0,
                tickCount = 0,
                dataStorageSeen = false,
                dataStorageAttempts = 0,
                candidates = newCandidatesTable(),
                tracks = {},
                trackSource = {},
                trackCache = {},
                warnedIds = {},
                currentTrack = nil,
                currentState = nil,
                character = nil,
                proxyHumanoid = nil,
                isProxyMode = false,
                statsGui = nil,
                rigParentConn = nil,
                rigDestroyingConn = nil,
                proxyStateConn = nil, -- [S49] StateChanged del Humanoid del proxy
                proxyStateHumanoid = nil,
                jumpStartedAt = nil, -- [S49] instante del salto en curso
                jumpKind = nil, -- [S49] "jump" (normal) o "fall" (corriendo)
        }
        sessions[rig] = session

        -- esperar Humanoid/Animator (el rig puede replicar por partes)
        task.spawn(function()
                local deadline = os.clock() + 5
                local rigHumanoid
                while os.clock() < deadline do
                        if not rig.Parent then
                                stopSession(session)
                                return
                        end
                        rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
                        if rigHumanoid then
                                break
                        end
                        task.wait(0.2)
                end
                if not rigHumanoid or not rig.Parent then
                        stopSession(session)
                        return
                end
                session.rigHumanoid = rigHumanoid
                local animator = rigHumanoid:FindFirstChildOfClass("Animator")
                if not animator then
                        animator = Instance.new("Animator")
                        animator.Parent = rigHumanoid
                end
                session.animator = animator

                -- CONVIVENCIA: un DanteAnimate INTERNO que es LocalScript y reporta
                -- build (S46+ funcionando) manda: el externo se retira (uno solo
                -- anima, nunca dos). Un interno que es Script de SERVIDOR no cuenta
                -- (sus animaciones no se replican al dueno), asi que el externo toma
                -- el mando igual.
                local internalDeadline = os.clock() + 2
                while os.clock() < internalDeadline do
                        if not rig.Parent then
                                stopSession(session)
                                return
                        end
                        local internal = rig:FindFirstChild("DanteAnimate")
                        if internal and internal:IsA("LocalScript") then
                                local build = rig:GetAttribute("DanteAnimateBuild")
                                if build and build ~= EXT_BUILD then
                                        print(PREFIX .. " " .. label .. ": el rig trae su DanteAnimate interno (" .. tostring(build) .. "); el animador externo se retira (uno solo anima).")
                                        stopSession(session)
                                        return
                                end
                                -- presente pero sin build todavia: seguir esperando
                                task.wait(0.2)
                        else
                                -- no hay interno LocalScript: tomar el mando ya
                                break
                        end
                end
                -- interno viejo/roto (existe pero nunca reporta build, o es Script
                -- de servidor): apagarlo en ESTE cliente y tomar el mando
                local internal = rig:FindFirstChild("DanteAnimate")
                if internal and internal:IsA("BaseScript") then
                        pcall(function()
                                internal.Enabled = false
                        end)
                        warn(PREFIX .. " " .. label .. ": DanteAnimate interno sin build (S40 viejo/roto o Script de servidor) -> desactivado localmente; el externo " .. BUILD .. " toma el mando.")
                end

                -- limpieza al perder el rig
                session.rigParentConn = rig.AncestryChanged:Connect(function()
                        if not rig:IsDescendantOf(game) then
                                stopSession(session)
                        end
                end)
                session.rigDestroyingConn = rig.Destroying:Connect(function()
                        stopSession(session)
                end)

                rig:SetAttribute("DanteAnimateBuild", EXT_BUILD)
                refreshProxyMode(session)
                bindProxyState(session) -- [S49]

                local dsResult = buildSessionCandidates(session)
                if dsResult == "sin-entrada" then
                        warn(PREFIX .. " El dataStorage del cliente no tiene la entrada animations.dante: usando cajones/defaults. Pega la version nueva de StarterGui > client > dataStorage.")
                end

                pickTracks(session)
                setCurrentState(session, "idle")
                reportSummary(session, false)

                -- arranque completo: el heartbeat puede animar esta sesion
                session.ready = true
        end)
end

-- ------------------------------------------------- rig del jugador local ----
local pendingTagConnection = nil

local function engageRigWatch(character)
        task.spawn(function()
                local waited = 0
                while character.Parent do
                        local rig = character:FindFirstChild("DanteRig")
                        if rig and rig:IsA("Model") then
                                startSession(rig, "jugador " .. LocalPlayer.Name)
                                return
                        end
                        -- 45s de margen: el tag llega antes que el rig (race conocido)
                        if waited >= 45 then
                                warn(PREFIX .. " el personaje es dante pero no trae hijo 'DanteRig' tras 45s (el morph no adjunto el cuerpo).")
                                return
                        end
                        task.wait(0.25)
                        waited += 0.25
                end
        end)
end

local function watchCharacter(character)
        if character:HasTag("dante") then
                engageRigWatch(character)
                return
        end
        if pendingTagConnection then
                pcall(function()
                        pendingTagConnection:Disconnect()
                end)
                pendingTagConnection = nil
        end
        pendingTagConnection = CollectionService:GetInstanceAddedSignal("dante"):Connect(function(tagged)
                if tagged == character then
                        if pendingTagConnection then
                                pendingTagConnection:Disconnect()
                                pendingTagConnection = nil
                        end
                        engageRigWatch(character)
                end
        end)
end

if LocalPlayer then
        LocalPlayer.CharacterAdded:Connect(function(character)
                watchCharacter(character)
        end)
        if LocalPlayer.Character then
                watchCharacter(LocalPlayer.Character)
        end
end

-- ------------------------------------------- dummies de seleccion (preview) --
-- El dummy de Dante ("dante dummy") se clona al Workspace durante la
-- pantalla de seleccion: un LocalScript dentro de el NO corre (los
-- LocalScripts no se ejecutan en Workspace). Aqui se le anima la parada
-- desde fuera, igual que al rig del jugador.
local DUMMY_NAMES = { ["dante dummy"] = true }

local function maybeStartDummySession(inst)
        if not inst or not inst:IsA("Model") then
                return
        end
        if not DUMMY_NAMES[string.lower(inst.Name)] then
                return
        end
        -- nunca animar rigs dentro del personaje de un jugador (eso lo lleva
        -- la sesion del jugador local)
        local model = inst:FindFirstAncestorWhichIsA("Model")
        while model do
                if Players:GetPlayerFromCharacter(model) then
                        return
                end
                model = model:FindFirstAncestorWhichIsA("Model")
        end
        startSession(inst, "dummy de seleccion")
end

Workspace.DescendantAdded:Connect(maybeStartDummySession)
task.spawn(function()
        -- dummy que ya existia al arrancar este script
        for _, inst in ipairs(Workspace:GetDescendants()) do
                pcall(maybeStartDummySession, inst)
        end
end)

print(PREFIX .. " Animador EXTERNO de Dante " .. BUILD .. " cargado (StarterGui > client > DanteAnimator). Ya NO hace falta pegar nada dentro del rig: esperando el DanteRig del jugador / dummies de seleccion.")
