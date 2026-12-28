-- ============================================================================
-- [DANTE S46] DanteAnimate v2 — animador nativo del rig R15 de Dante
-- ============================================================================
-- Este script vive DENTRO del rig (el morph lo activa como hijo del rig; en
-- Studio va como LocalScript "DanteAnimate" hijo del rig de Dante en
-- ServerStorage.characters.Dante y, opcionalmente, dentro del dummy de
-- seleccion "dante dummy" para que el preview no quede congelado).
--
-- ARQUITECTURA (proxy TD): el rig va ANIDADO dentro del personaje del jugador.
-- La fisica y los estados los lleva el Humanoid del PROXY (avatar invisible);
-- el rig es el cuerpo visible y reproduce SUS animaciones en SU Animator.
-- El animator del juego (StarterGui/client/animator) anima al proxy invisible:
-- para Dante, ESTE script es el unico que anima el cuerpo visible.
--
-- POR QUE ESTABA EN POSE T (bug que arregla S46): las animaciones originales
-- de PursuitCore pertenecen al dueño de ESE juego y en este juego NO cargan
-- (la pista queda en Length 0 = jamas suena). La v1 solo leia los cajones del
-- dump y DEFAULT_IDS viejos (todos ids ajenos). La duena re-subio las
-- animaciones a su cuenta y las coloco en dataStorage.animations.dante — pero
-- la v1 nunca leia el dataStorage. S46 corrige la fuente de ids.
--
-- FUENTES DE IDS (S46, en orden de prioridad):
--   1. dataStorage.animations.dante (StarterGui/client/dataStorage.luau, la
--      entrada "dante" de la tabla animations) — LUGAR DE EDICION. Claves:
--      idle / walk / run / jump / fall / land / grabbed / downed (2: downed +
--      crawl) / dead / stunned / hallucinating, y OPCIONAL:
--      sprintJump = { ID } para el salto corriendo (si falta se usa jump).
--   2. Cajones: "Animate_Drawers", "Animate" del rig o hijos de este script
--      (override por rig pegado en Studio).
--   3. DEFAULT_IDS (las animaciones subidas por la duena — ultima instancia).
--
-- VALIDACION: cada estado elige el primer candidato cuya pista carga. Como
-- las ids ajenas "cargan" pero quedan en Length 0, se re-valua a los ~2.5s y
-- ~6s: pista muerta -> siguiente candidato vivo (cambio en caliente). Si
-- NINGUN candidato vive (downed/crawl siguen siendo ids viejas de PursuitCore
-- salvo que la duena las re-suba), el estado cae a un hermano vivo (idle/run/
-- walk): nunca mas pose T. Todo se reporta en consola con prefijo
-- [DANTE-ANIMATE].
--
-- DEBUG: rig.DanteAnimState = "<estado>" en cada cambio (lo lee el panel del
-- DanteMovementDebug) y rig.DanteAnimateBuild = "S46" (chequeo de instalacion:
-- el panel avisa si el script del rig es una version vieja).
-- ============================================================================

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local BUILD = "S46"

local rig = script.Parent
if not (rig and rig:IsA("Model")) then
        return
end

local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
if not rigHumanoid then
        return
end

local animator = rigHumanoid:FindFirstChildOfClass("Animator")
if not animator then
        animator = Instance.new("Animator")
        animator.Parent = rigHumanoid
end

rig:SetAttribute("DanteAnimateBuild", BUILD)

-- ---------------------------------------------------------------- defaults --
-- [S46] Animaciones subidas por la duena (cargan en ESTE juego). Ultima
-- instancia: lo normal es que mande dataStorage.animations.dante.
-- downed/crawl siguen siendo las de PursuitCore: si la duena las re-sube,
-- basta cambiarlas en dataStorage (downed = { nuevaDowned, nuevaCrawl }).
local DEFAULT_IDS = {
        idle = 114242084724321,
        walk = 119704731157430,
        run = 73157125998404,
        jump = 103691164485421,
        sprintJump = 103691164485421, -- sin anim propia: salto normal
        fall = 130153371373870,
        crawl = 71615767369070, -- [VIEJA PursuitCore] no carga aqui
        downed = 140045885855455, -- [VIEJA PursuitCore] no carga aqui
        die = 90560338106849,
        stunned = 114242084724321,
        grabbed = 104708347226899, -- generico del juego
}

-- Estados que este animador maneja (y su estado hermano si ningun candidato
-- vive: nunca quedarse en pose T).
local STATE_KEYS = {
        "idle", "walk", "run", "jump", "sprintJump", "fall",
        "crawl", "downed", "die", "stunned", "grabbed",
}

local FALLBACK_STATE = {
        sprintJump = "jump",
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

-- Nombres alternativos de cajones (el dump original usa mayusculas).
local DRAWER_ALIASES = {
        sprintJump = { "sprintJump", "SprintJump" },
        die = { "die", "dead" },
}

-- -------------------------------------------------- lectura de cajones ------
-- Devuelve un id de animacion desde un "cajon" en cualquiera de los 4 formatos
-- del dump original. nil si el cajon no aporta nada util.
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

-- ------------------------------------------------ candidatos por estado ------
local candidates = {} -- state -> array de { id = numero, source = string }

local function addCandidate(state: string, id, source: string)
        id = tonumber(id)
        if not id or id <= 0 then
                return false
        end
        id = math.floor(id)
        local list = candidates[state]
        if not list then
                list = {}
                candidates[state] = list
        end
        for _, c in ipairs(list) do
                if c.id == id then
                        return false
                end
        end
        table.insert(list, { id = id, source = source })
        return true
end

-- ---------------------------------------------------- dataStorage (S46) -----
-- Lee la entrada animations.dante del dataStorage del cliente (el lugar donde
-- la duena edita las ids). Devuelve:
--   "ok"          -> el modulo respondio y la entrada dante se leyo
--   "sin-entrada" -> el modulo existe pero NO trae animations.dante (avisa)
--   "no"          -> el modulo todavia no esta disponible (reintentar)
local LocalPlayer = Players.LocalPlayer

local function firstIdFrom(anims, key: string, index: number?)
        local arr = anims[key]
        if type(arr) ~= "table" then
                return nil
        end
        return tonumber(arr[index or 1])
end

local function harvestDataStorage(): string
        local player = LocalPlayer
        if not player then
                return "no"
        end
        local playerGui = player:FindFirstChild("PlayerGui")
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

        addCandidate("idle", firstIdFrom(anims, "idle"), "dataStorage")
        addCandidate("walk", firstIdFrom(anims, "walk"), "dataStorage")
        addCandidate("run", firstIdFrom(anims, "run"), "dataStorage")
        addCandidate("jump", firstIdFrom(anims, "jump"), "dataStorage")
        addCandidate("sprintJump", firstIdFrom(anims, "sprintJump") or firstIdFrom(anims, "sprintjump"), "dataStorage")
        addCandidate("fall", firstIdFrom(anims, "fall"), "dataStorage")
        addCandidate("crawl", firstIdFrom(anims, "downed", 2), "dataStorage")
        addCandidate("downed", firstIdFrom(anims, "downed", 1), "dataStorage")
        addCandidate("die", firstIdFrom(anims, "dead"), "dataStorage")
        addCandidate("stunned", firstIdFrom(anims, "stunned"), "dataStorage")
        addCandidate("grabbed", firstIdFrom(anims, "grabbed"), "dataStorage")
        return "ok"
end

local function harvestDrawers(container)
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
                                        addCandidate(state, id, "cajon")
                                end
                        end
                end
        end
end

local function addDefaults()
        for _, state in ipairs(STATE_KEYS) do
                addCandidate(state, DEFAULT_IDS[state], "default")
        end
end

-- Construye la lista completa de candidatos (dataStorage primero).
local function buildCandidates()
        candidates = {}
        for _, state in ipairs(STATE_KEYS) do
                candidates[state] = {}
        end
        local res = harvestDataStorage()
        harvestDrawers(rig:FindFirstChild("Animate_Drawers"))
        harvestDrawers(rig:FindFirstChild("Animate"))
        harvestDrawers(script)
        addDefaults()
        return res
end

-- ---------------------------------------------------------------- tracks ---
local trackCache = {} -- id -> AnimationTrack | false
local warnedIds = {}

local function loadTrack(id: number): AnimationTrack?
        id = math.floor(id)
        if trackCache[id] ~= nil then
                return trackCache[id] or nil
        end
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://" .. tostring(id)
        local ok, track = pcall(function()
                return animator:LoadAnimation(anim)
        end)
        if ok and track then
                trackCache[id] = track
                return track
        end
        trackCache[id] = false
        if not warnedIds[id] then
                warnedIds[id] = true
                warn("[DANTE-ANIMATE] LoadAnimation fallo para id=" .. tostring(id) .. " (animacion inexistente).")
        end
        return nil
end

local TRACK_PRIORITY = {
        idle = Enum.AnimationPriority.Core,
        walk = Enum.AnimationPriority.Core,
        run = Enum.AnimationPriority.Core,
        jump = Enum.AnimationPriority.Core,
        sprintJump = Enum.AnimationPriority.Core,
        fall = Enum.AnimationPriority.Core,
        crawl = Enum.AnimationPriority.Action,
        downed = Enum.AnimationPriority.Action,
        die = Enum.AnimationPriority.Action,
        stunned = Enum.AnimationPriority.Action,
        grabbed = Enum.AnimationPriority.Action,
}

local tracks = {} -- state -> AnimationTrack
local trackSource = {} -- state -> source del id elegido

local function pickTracks()
        for _, state in ipairs(STATE_KEYS) do
                tracks[state] = nil
                trackSource[state] = nil
                for _, c in ipairs(candidates[state] or {}) do
                        local t = loadTrack(c.id)
                        if t then
                                t.Priority = TRACK_PRIORITY[state] or Enum.AnimationPriority.Core
                                tracks[state] = t
                                trackSource[state] = c.source
                                break
                        end
                end
        end
end

local function stateHasLiveTrack(state: string): boolean
        local t = tracks[state]
        return t ~= nil and t.Length > 0
end

-- Sigue la cadena de hermanos hasta encontrar un estado con pista viva.
local function resolveLiveFallback(state: string): string?
        local fb = FALLBACK_STATE[state]
        local depth = 0
        while fb and depth < 5 do
                if stateHasLiveTrack(fb) then
                        return fb
                end
                fb = FALLBACK_STATE[fb]
                depth += 1
        end
        return nil
end

local currentTrack = nil -- pista sonando ahora (forward declaration de uso)
local currentState = nil

-- Validacion asincrona: las ids ajenas "cargan" pero quedan en Length 0.
local function validateTracks()
        local changed = {}

        for _, state in ipairs(STATE_KEYS) do
                local current = tracks[state]
                if current and current.Length == 0 then
                        -- pista muerta: primer candidato VIVO
                        local deadId = nil
                        for _, c in ipairs(candidates[state] or {}) do
                                if c.id > 0 and trackCache[c.id] == current then
                                        deadId = c.id
                                        break
                                end
                        end
                        for _, c in ipairs(candidates[state] or {}) do
                                local t = loadTrack(c.id)
                                if t and t.Length > 0 then
                                        t.Priority = TRACK_PRIORITY[state] or Enum.AnimationPriority.Core
                                        if currentTrack == current then
                                                current:Stop(0.1)
                                                t:Play(0.1)
                                                currentTrack = t
                                        end
                                        tracks[state] = t
                                        trackSource[state] = c.source
                                        changed[state] = true
                                        warn(string.format(
                                                "[DANTE-ANIMATE] %s: la id %s no es jugable en este juego (subida por otro dueño) -> usando la %s (%s).",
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
                if tracks[state] and not stateHasLiveTrack(state) then
                        local fb = resolveLiveFallback(state)
                        if fb then
                                tracks[state] = tracks[fb]
                                trackSource[state] = (trackSource[fb] or "?") .. " (hermano)"
                                changed[state] = true
                                warn(string.format(
                                        "[DANTE-ANIMATE] El estado '%s' no tiene ninguna animacion jugable (ids viejas de PursuitCore). Se usa la de '%s' mientras tanto: re-sube esa animacion y pon su id en dataStorage.animations.dante.",
                                        state,
                                        fb
                                ))
                        end
                end
        end

        return next(changed) ~= nil
end

-- liveCheck=false: reportar solo la fuente elegida (al arrancar todavia no
-- se sabe si la pista carga — eso tarda); liveCheck=true: ademas marcar las
-- que quedaron en Length 0 (id de otro dueño).
local function reportSummary(liveCheck: boolean?)
        local parts = {}
        for _, state in ipairs(STATE_KEYS) do
                local t = tracks[state]
                local list = candidates[state] or {}
                if not t then
                        if #list > 0 then
                                table.insert(parts, state .. ":sin pista")
                        else
                                table.insert(parts, state .. ":sin ids")
                        end
                elseif liveCheck and not stateHasLiveTrack(state) then
                        table.insert(parts, state .. ":MUERTA(" .. tostring(list[1] and list[1].id) .. ")")
                else
                        table.insert(parts, state .. ":" .. tostring(trackSource[state]))
                end
        end
        print("[DANTE-ANIMATE] " .. BUILD .. " activo. " .. table.concat(parts, ", "))
end

-- ------------------------------------------------------- modo de lectura ---
-- Busca el personaje proxy (un Model ancestro con Humanoid directo). Si no
-- existe, el rig esta suelto (dummy/escaparate) y se lee a si mismo.
local function findProxyCharacter()
        local model = rig:FindFirstAncestorWhichIsA("Model")
        while model do
                if model:FindFirstChildOfClass("Humanoid") then
                        return model
                end
                model = model:FindFirstAncestorWhichIsA("Model")
        end
        return nil
end

local character = findProxyCharacter()
local proxyHumanoid = character and character:FindFirstChildOfClass("Humanoid") or nil
local isProxyMode = character ~= nil and proxyHumanoid ~= nil

local statsGui = nil
if isProxyMode and LocalPlayer then
        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        if playerGui then
                statsGui = playerGui:FindFirstChild("stats")
        end
end

-- ------------------------------------------------------- estado actual -----
local function setCurrentState(stateName: string)
        if currentState == stateName then
                return
        end
        local newTrack = tracks[stateName]
        if not newTrack then
                return
        end
        if currentTrack and currentTrack ~= newTrack then
                currentTrack:Stop(0.15)
        end
        newTrack:Play(0.15)
        currentTrack = newTrack
        currentState = stateName
        rig:SetAttribute("DanteAnimState", stateName)
end

-- Umbral adaptativo (S34): la intencion (isRunning de los stats del TD) manda;
-- sin stats, se dispara run al superar walkingSpeed + 4 medido en el HRP.
local function horizontalSpeed(): number
        local root = (isProxyMode and character:FindFirstChild("HumanoidRootPart")) or rig:FindFirstChild("HumanoidRootPart")
        if not root then
                return 0
        end
        local vel = root.AssemblyLinearVelocity
        return Vector3.new(vel.X, 0, vel.Z).Magnitude
end

local function computeState(): string
        if not isProxyMode then
                -- rig suelto: solo pose de parada (el controller del TD manda ahi)
                return "idle"
        end

        local humanoid = proxyHumanoid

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

        -- [S46] stun y agarre con animacion propia si existe (antes: idle fijo)
        if character:HasTag("stunned") then
                if tracks.stunned then
                        return "stunned"
                end
                return "idle"
        end

        if character:HasTag("grabbed") then
                if tracks.grabbed then
                        return "grabbed"
                end
                return "idle"
        end

        local state = humanoid:GetState()

        if state == Enum.HumanoidStateType.Freefall then
                return "fall"
        end

        if state == Enum.HumanoidStateType.Jumping then
                local isRunning = statsGui ~= nil and statsGui:GetAttribute("isRunning") == true
                if isRunning then
                        return "sprintJump"
                end
                return "jump"
        end

        if state == Enum.HumanoidStateType.Climbing or state == Enum.HumanoidStateType.Swimming then
                return "walk"
        end

        if humanoid.MoveDirection.Magnitude > 0.1 then
                local isRunning = statsGui ~= nil and statsGui:GetAttribute("isRunning") == true
                if isRunning then
                        return "run"
                end
                local walkSpeedAttr = statsGui and statsGui:GetAttribute("walkingSpeed")
                local threshold = (type(walkSpeedAttr) == "number" and walkSpeedAttr or 16) + 4
                if horizontalSpeed() > threshold then
                        return "run"
                end
                return "walk"
        end

        return "idle"
end

-- ---------------------------------------------------------------- arranque --
local dsResult = buildCandidates()
local dataStorageSeen = dsResult ~= "no"
if dsResult == "sin-entrada" then
        warn("[DANTE-ANIMATE] El dataStorage del cliente no tiene la entrada animations.dante: usando cajones/defaults. Pega la version nueva de StarterGui/client/dataStorage.luau.")
end

pickTracks()
setCurrentState("idle")
reportSummary(false)

-- ------------------------------------------------------------- bucle 10Hz --
local accumulator = 0
local tickCount = 0
local dataStorageAttempts = 0
local heartbeatConn

local function refreshCurrentTrack()
        -- tras un rebuild de pistas, forzar el cambio en caliente si el estado
        -- actual apunta a una pista distinta de la que suena
        local state = currentState
        if state and tracks[state] and currentTrack ~= tracks[state] then
                if currentTrack then
                        currentTrack:Stop(0.1)
                end
                tracks[state]:Play(0.1)
                currentTrack = tracks[state]
                rig:SetAttribute("DanteAnimState", state)
        end
end

heartbeatConn = RunService.Heartbeat:Connect(function(deltaTime)
        if not rig.Parent or not rigHumanoid.Parent then
                return
        end

        -- si el rig se metio en un personaje despues de nacer suelto (dummy que el
        -- morph re-parenta), re-leer el modo
        if not isProxyMode then
                local maybeCharacter = findProxyCharacter()
                if maybeCharacter then
                        character = maybeCharacter
                        proxyHumanoid = character:FindFirstChildOfClass("Humanoid")
                        isProxyMode = proxyHumanoid ~= nil
                        if isProxyMode and LocalPlayer then
                                local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
                                statsGui = playerGui and playerGui:FindFirstChild("stats") or nil
                        end
                end
        end

        accumulator += deltaTime
        if accumulator < 0.1 then
                return
        end
        accumulator = 0
        tickCount += 1

        -- [S46] dataStorage tardio: reintentar hasta 15s y reconstruir al hallarlo
        if not dataStorageSeen then
                dataStorageAttempts += 1
                local res = harvestDataStorage()
                if res == "ok" then
                        dataStorageSeen = true
                        buildCandidates()
                        pickTracks()
                        validateTracks()
                        refreshCurrentTrack()
                        reportSummary(false)
                elseif res == "sin-entrada" then
                        dataStorageSeen = true
                        warn("[DANTE-ANIMATE] El dataStorage del cliente no tiene la entrada animations.dante: usando cajones/defaults.")
                elseif dataStorageAttempts >= 150 then
                        dataStorageSeen = true
                        warn("[DANTE-ANIMATE] dataStorage del cliente no aparecio en 15s: quedan cajones/defaults.")
                end
        end

        -- [S46] re-validacion: las ids ajenas cargan Length 0 y fallan async
        if tickCount == 25 or tickCount == 60 then
                if validateTracks() then
                        refreshCurrentTrack()
                end
                reportSummary(true)
        end

        local ok, stateName = pcall(computeState)
        if ok and stateName then
                setCurrentState(stateName)
        end
end)

-- limpieza: nunca dejar animaciones vivas en un rig destruido
rig.Destroying:Connect(function()
        if heartbeatConn then
                heartbeatConn:Disconnect()
                heartbeatConn = nil
        end
        if currentTrack then
                currentTrack:Stop(0.1)
        end
end)
