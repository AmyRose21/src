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
-- [S50] SALTOS (aclaracion de la duena tras ver el S49 en su video):
--   * TODO salto -> animacion "jump": parado, caminando O CORRIENDO. El S49
--     mostraba "fall" desde el despegue en los saltos corriendo y NO es lo
--     que ella quiere: el salto corriendo debe verse igual que los demas.
--   * "fall" queda SOLO para caidas reales: resortes/anillos que te lanzan
--     por el aire (no disparan estado Jumping), caidas de borde y la parte
--     final de un salto (tras JUMP_MIN_TIME en el aire).
--   * Deteccion por EVENTO (Humanoid.StateChanged -> Jumping), igual que el
--     animator del juego con los personajes de TD (whenJumping), con fundido
--     de 0.05s y un minimo de 0.3s en pantalla.
--
-- [S54 · PARTE 2] HABILIDADES (Quick Swing / Wingbeat). El abilityBasics/dante
-- habla con este animador por ATRIBUTOS del rig (uno solo anima, nunca dos):
--   rig.DanteAnimOverride = "wingbeatPrepare" | "wingbeatLeap" | "wingbeatHit"
--        -> CAPA de habilidad (prio Action) que suena ENCIMA de la locomocion
--           hasta que la habilidad pone el atributo en nil (ver S55 abajo).
--   rig.DanteAnimOverlay  = "swing1" | "swing2"
--        -> animacion de un solo golpe como CAPA (prio Action4) sobre parada /
--           caminar; el animador la lanza y re pone el atributo en nil.
--   Ids: dataStorage.animations.dante con el MISMO nombre de clave
--   (swing1, swing2, wingbeatPrepare, wingbeatLeap, wingbeatHit).
--   Muerte/downed/stun/grab cortan la capa de habilidad al instante.
--
-- [S55 · FIX 5 · ANIMACIONES DE UN FOTOGRAMA] La duena reporto (4a vez) que
--   wingbeatPrepare y wingbeatHit "no se ven": son poses de UN fotograma en
--   bucle. En Roblox esas animaciones reportan AnimationTrack.Length = 0, el
--   mismo valor que una pista sin contenido. Los fixes anteriores (2, 3 y 4)
--   seguian usando "Length > 0" como prueba de vida (cada vez en otro momento)
--   y por eso la pose se sustitua por la de parada. Reglas nuevas:
--   1. La pista PROPIA del estado pedido se reproduce SIEMPRE que exista
--      (LoadAnimation ok); Length ya no decide nada para las habilidades.
--   2. La animacion de habilidad es una CAPA sobre la locomocion: la pista
--      base (parada / caminar / caer...) NO se detiene. Si el asset esta
--      muerto o aun descargando, el cuerpo sigue animando la base (nunca
--      pose T) y la pose aparece en cuanto el contenido llega.
--   3. track.Looped no se escribe en las pistas de habilidad (el asset trae
--      su bucle); la red de re-lanzado (cada frame) sostiene los estados
--      preparar / saltar / golpe si el motor termina la pista.
--   4. Un estado de muerte / downed / stun / agarre corta la capa en el mismo
--      frame (misma prioridad Action: no deben mezclarse).
--
-- [S56 · BRAZOS EN LA PREPARACION] La duena reporto que, parado (idle), la
--   animacion de parada HACIA BAJAR EL BRAZO durante la pose de preparacion y
--   que los brazos del lanzamiento se veian distintos al juego de origen.
--   Causa verificada en codigo: la pista de idle corria en prioridad ACTION,
--   no Core. Por que: en su dataStorage «stunned» usa la MISMA id que «idle»
--   (114242084724321), asi que los dos estados comparten UNA pista, y
--   applyTrackSettings elevaba esa pista compartida a Action al configurar
--   «stunned». La capa de habilidad tambien era Action -> MISMA prioridad:
--   Roblox NO garantiza cual gana (mezcla por peso), y como S55 deja la base
--   sonando debajo de la capa, el brazo seguia a la parada. El Hit se veia
--   bien porque su base es caer/saltar (Core, id propia).
--   Reglas S56:
--   1. Una pista COMPARTIDA por varios estados recibe la prioridad MAS BAJA
--      de todos (idle compartida con stunned = Core). Nunca sube por prestarse.
--   2. Las capas de habilidad sostenidas van en Action2, por ENCIMA de todo
--      estado base (muerte/agarre son Action y siguen cortando la capa).
--   3. El LANZAMIENTO se reproduce UNA vez como en el original (v2:Play()):
--      su bucle es el del asset. Solo las poses de 1 fotograma (preparar,
--      golpe) reciben el agarre de bucle del motor y la red de re-lanzado.
--
-- [S57 · ARREGLO "YA NO REPRODUCE LAS ANIMACIONES"] La duena reporto que con
--   el S56 Dante NO animaba NADA (ni parada, ni caminar, ni saltos; tampoco
--   el dummy de seleccion) y que en el S54 si lo hacia. Causa encontrada y
--   reproducida: la regla 1 del S56 comparaba dos EnumItem con "<"
--   (p < cur) y el motor de Roblox NO permite comparar enumes con
--   < <= > >= (error "attempt to compare EnumItem < EnumItem"). Como
--   «stunned» usa la MISMA id que «idle», la comparacion se ejecutaba AL
--   ARRANCAR la sesion (pickTracks -> applyTrackPriorities): el hilo moria
--   ahi, antes de reproducir la parada y antes de marcar la sesion como
--   lista, y el heartbeat la ignoraba para siempre. Reglas S57:
--   1. El orden de dos prioridades se compara por su NUMERO de orden
--      (PRIORITY_RANK), nunca con el EnumItem.
--   2. La pasada de prioridades es solo ORDEN: si falla por cualquier motivo,
--      avisa UNA vez y el cuerpo sigue animando (como en el S54). Un error
--   "cosmetico" nunca debe dejar a Dante sin animaciones.
--
-- [S58 · ANIMACIONES DE HABILIDAD POR TAGS (arreglo definitivo pedido por la
-- duena)] Las animaciones del Golpe de Alas ya no se piden por el atributo
-- DanteAnimOverride: son TAGS de CollectionService sobre el rig visible.
-- Mientras una tag exista, su animacion se MANTIENE; en cuanto se quita, se
-- suelta. Asi la animacion vive seguro hasta que se cumple el requisito
-- (tocar el suelo, morir, quedar aturdido...), que es cuando la habilidad
-- quita la tag:
--     DanteAnimPreparar -> wingbeatPrepare  pose de 1 fotograma EN BUCLE
--     DanteAnimLanzar   -> wingbeatLeap     un solo pase (como el original)
--     DanteAnimHit      -> wingbeatHit      pose EN BUCLE hasta tocar el suelo
--   Reglas:
--   1. Una tag puesta = la capa de habilidad suena ENCIMA de la locomocion
--      (Action2). Las poses de 1 fotograma se aferran con el bucle del motor
--      (track.Looped = true en su pista exclusiva; la documentacion oficial
--      lista AnimationTrack.Looped como ReadWrite) y ademas se re-lanzan cada
--      frame si el motor terminara la pista. Nunca dependen de Length.
--   2. Muerte / downed / stun / agarre cortan la capa EN ESE FRAME; si el
--      cuerpo se recupera y la tag sigue puesta, la capa vuelve sola.
--   3. Si hay varias tags manda: golpe > lanzar > preparar.
--   4. El atributo DanteAnimOverride sigue aceptado como respaldo (un modulo
--      viejo), pero las tags mandan sobre el.
--   5. rig.DanteAnimState (panel F8) muestra la animacion que SUENA de verdad.
--
-- VALIDACION (estados NORMALES): cada estado usa el primer candidato cuya
-- pista carga. Las ids de OTRO dueño "cargan" pero quedan en Length 0 -> se
-- re-evalua a los ~2.5s y ~6s y se cambia al siguiente candidato vivo (cambio
-- en caliente). Si NINGUN candidato vive, el estado cae a un hermano vivo:
-- nunca mas T. Todo se reporta en consola con prefijo [DANTE-ANIMATOR].
--
-- DEBUG: rig.DanteAnimState (lo lee el panel F8 del DanteMovementDebug) y
-- rig.DanteAnimateBuild = "<BUILD>-ext" (chequeo de instalacion del panel).
-- ============================================================================

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local BUILD = "S58"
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

-- [S50] Salto: minimo de tiempo que la animacion "jump" se mantiene en
-- pantalla desde que empieza el salto (el estado Jumping del engine dura
-- ~0.3s con JumpPower 60, pero un salto corto soltando la tecla dura menos
-- y la animacion se cortaba antes de verse).
local JUMP_MIN_TIME = 0.3
-- [S50] Fundido de entrada por estado (el resto usa 0.15s). El salto entra
-- rapido como en el animator del juego (whenJumping usa 0.05).
local FADE_IN = {
        jump = 0.05,
}

-- [S54] Estados de HABILIDAD (Parte 2): los piden los modulos de dante por el
-- atributo DanteAnimOverride (cuerpo completo) / DanteAnimOverlay (capa).
-- Las ids vienen de dataStorage.animations.dante con el mismo nombre de
-- clave; no hay ids por defecto (las publica la duena desde RBX_ANIMSAVES).
local ABILITY_STATES = {
        "swing1", "swing2", "wingbeatPrepare", "wingbeatLeap", "wingbeatHit",
}
-- [S56] La habilidad MANTIENE punteria, salto y golpe mientras dura el
-- override (la de golpe "se mantiene hasta tocar el suelo", como en el juego
-- de origen). De ellos, solo las POSES DE UN FOTOGRAMA (preparar, golpe) necesitan
-- el agarre de bucle del motor (Looped = true en su pista exclusiva: el
-- asset puede perder la marca al publicarse) y la red de re-lanzado por
-- frame (un motor que termina en el acto una pista de 0 s). El LANZAMIENTO es
-- una animacion de varios fotogramas que el original reproduce UNA vez
-- (v2:Play(); nada escribe su bucle): aqui igual, su bucle es el del asset.
-- (S55 forzaba el bucle tambien en el salto y este se REPETIA durante el
-- vuelo: los brazos "se veian diferentes" al juego de origen.)
local ABILITY_POSE_HOLD = {
        wingbeatPrepare = true,
        wingbeatHit = true,
}

-- [S58] TAGS de animacion (CollectionService) sobre el rig -> estado de
-- habilidad. Mientras la tag exista la animacion se mantiene (ver cabecera).
local ABILITY_TAGS = {
        DanteAnimPreparar = "wingbeatPrepare",
        DanteAnimLanzar = "wingbeatLeap",
        DanteAnimHit = "wingbeatHit",
}
-- Si hay varias tags a la vez, manda la primera de esta lista.
local ABILITY_TAG_ORDER = { "wingbeatHit", "wingbeatLeap", "wingbeatPrepare" }

-- Estados que este animador maneja (y su hermano si ningun candidato vive).
-- [S50] no existe "sprintJump": TODO salto usa "jump"; "fall" solo caidas.
local STATE_KEYS = {
        "idle", "walk", "run", "jump", "fall",
        "crawl", "downed", "die", "stunned", "grabbed",
        -- [S54] habilidades
        "swing1", "swing2", "wingbeatPrepare", "wingbeatLeap", "wingbeatHit",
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
        -- [S55] las habilidades NO tienen hermano: su pista propia suena como
        -- capa y, si no existe, la locomocion sigue debajo (ver FIX 5)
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
        -- [S56] habilidades sostenidas: Action2, por ENCIMA de cualquier estado
        -- base (muerte/agarre son Action). Misma prioridad que la base =
        -- mezcla en el motor (el brazo de la parada dentro de la pose).
        wingbeatPrepare = Enum.AnimationPriority.Action2,
        wingbeatLeap = Enum.AnimationPriority.Action2,
        wingbeatHit = Enum.AnimationPriority.Action2,
        swing1 = Enum.AnimationPriority.Action4,
        swing2 = Enum.AnimationPriority.Action4,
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
        -- [S54] habilidades (misma clave en dataStorage.animations.dante)
        for _, key in ipairs(ABILITY_STATES) do
                addCandidate(candidates, key, firstIdFrom(anims, key), "dataStorage")
        end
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
local ABILITY_STATE_SET = {}
for _, name in ipairs(ABILITY_STATES) do
        ABILITY_STATE_SET[name] = true
end

-- Prioridades de los estados NORMALES (S56). Los estados de habilidad NO se
-- tocan aqui: se configuran en refreshAbilityTracks, cuando ya se sabe si la
-- pista es exclusiva del estado o una compartida.
-- [S56] REGLA DE LA PISTA COMPARTIDA: una misma pista usada por varios
-- estados (misma id en dataStorage: «stunned» = «idle»; o prestada por el
-- hermano: downed/crawl -> idle) recibe la prioridad MAS BAJA de todos
-- ellos. Antes se le escribia la prioridad del ULTIMO estado que la pidiera
-- (stunned = Action) y la parada corria en Action, empata con la capa de
-- habilidad y el brazo seguia al idle dentro de la pose de preparacion.
-- [S57] NUMERO DE ORDEN de cada prioridad. El motor NO deja comparar dos
-- EnumItem con < <= > >= ("attempt to compare EnumItem < EnumItem"): el
-- orden se calcula con esta tabla y los enumes SOLO se asignan.
local PRIORITY_RANK = {
        [Enum.AnimationPriority.Idle] = 0,
        [Enum.AnimationPriority.Core] = 1,
        [Enum.AnimationPriority.Movement] = 2,
        [Enum.AnimationPriority.Action] = 3,
        [Enum.AnimationPriority.Action2] = 4,
        [Enum.AnimationPriority.Action3] = 5,
        [Enum.AnimationPriority.Action4] = 6,
}

local function priorityRank(p): number
        local rank = PRIORITY_RANK[p]
        if rank ~= nil then
                return rank
        end
        -- respaldo (enum no listado): su indice numerico oficial
        local okNum, value = pcall(function()
                return (p :: any).Value
        end)
        if okNum and type(value) == "number" then
                return value
        end
        return 1 -- desconocida = Core
end

local function applyTrackPriorities(session)
        -- [S57] RED DE SEGURIDAD: esta pasada solo ORDENA prioridades. Si algo
        -- falla aqui (como el "<" del S56), antes el hilo de arranque moria y
        -- la sesion NUNCA quedaba lista -> Dante sin animaciones. Ahora avisa
        -- una vez y el cuerpo sigue animando.
        local ok, err = pcall(function()
                local lowest = {} -- [track] = prioridad mas baja entre sus estados
                for _, state in ipairs(STATE_KEYS) do
                        local t = session.tracks[state]
                        if t and not ABILITY_STATE_SET[state] then
                                local p = TRACK_PRIORITY[state] or Enum.AnimationPriority.Core
                                local cur = lowest[t]
                                if cur == nil or priorityRank(p) < priorityRank(cur) then
                                        lowest[t] = p
                                end
                        end
                end
                for t, p in pairs(lowest) do
                        t.Priority = p
                end
        end)
        if not ok and not session.priorityErrorNoted then
                session.priorityErrorNoted = true
                warn(PREFIX .. " no se pudieron ordenar las prioridades (el cuerpo anima igual): " .. tostring(err))
        end
end

-- [S54 · FIX 2 · POSE T] Una pista puede estar COMPARTIDA: la misma id en dos
-- estados (S55: ya no existen pistas prestadas). Las pistas de
-- habilidad solo reciben su PRIORIDAD cuando son EXCLUSIVAS del estado; una
-- compartida nunca se toca. Antes el hermano "idle" recibia Looped=false (por
-- un override resuelto a hermano, o por un tajo superpuesto) y, al terminar su
-- ciclo de parada, el cuerpo quedaba en pose T para siempre.
-- [S54 · FIX 4] El bucle (track.Looped) NUNCA se escribe aqui: el juego de
-- origen no lo escribe (AnimHandler del dump = solo LoadAnimation) y el asset
-- publicado trae el suyo (la de golpe es en bucle y por eso "se mantiene
-- hasta tocar el suelo"). El que un estado sostenido no se caiga si su asset
-- no trae bucle lo cubre el re-play del heartbeat (ABILITY_POSE_HOLD).
local function refreshAbilityTracks(session)
        local owners = {} -- [track] = cuantos estados la usan
        for _, state in ipairs(STATE_KEYS) do
                local t = session.tracks[state]
                if t then
                        owners[t] = (owners[t] or 0) + 1
                end
        end
        session.exclusive = {}
        for _, state in ipairs(ABILITY_STATES) do
                local t = session.tracks[state]
                local exclusive = t ~= nil and owners[t] == 1
                session.exclusive[state] = exclusive
                if t and exclusive then
                        t.Priority = TRACK_PRIORITY[state] or Enum.AnimationPriority.Core
                end
        end
end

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
                                session.tracks[state] = t
                                session.trackSource[state] = c.source
                                break
                        end
                end
        end
        applyTrackPriorities(session) -- [S56] pistas compartidas = prioridad mas baja
        refreshAbilityTracks(session) -- [S54] tras el reparto: ¿exclusiva o compartida?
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
                                        if session.baseTrack == current then
                                                current:Stop(0.1)
                                                t:Play(0.1)
                                                session.baseTrack = t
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

        -- estados sin NINGUNA pista viva -> hermano vivo (nunca pose T).
        -- [S54 · FIX 4] Los estados de HABILIDAD no se prestan aqui: el Length
        -- de una animacion recien cargada llega ASINCRONO (0 hasta que baja el
        -- contenido) y este pase corria a los ticks 25/60 (2.5 s / 6 s); si el
        -- asset tardaba mas, el estado quedaba PRESTADO al hermana idle PARA
        -- SIEMPRE aunque su propia pista ya estuviera viva -> punteria y golpe
        -- se veian como idle ("no se reproduce"). [S55] las habilidades ya no
        -- tienen hermano: su pista propia suena como CAPA sobre la base
        -- (startOverrideLayer) y, si no existe, la locomocion sigue.
        for _, state in ipairs(STATE_KEYS) do
                if session.tracks[state] and not stateHasLiveTrack(session, state) then
                        if ABILITY_STATE_SET[state] then
                                continue -- habilidad: resolucion dinamica al usar
                        end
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
        applyTrackPriorities(session) -- [S56] tras cambiar/prestar pistas
        refreshAbilityTracks(session) -- [S54] tras prestar hermanos: exclusividad actualizada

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
                        if ABILITY_STATE_SET[state] then
                                -- [S55] una pose de un fotograma reporta 0 s (no es un error)
                                table.insert(parts, state .. ":0s(pose de 1 fotograma o descargando)")
                        else
                                table.insert(parts, state .. ":MUERTA(" .. tostring(list[1] and list[1].id) .. ")")
                        end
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

-- [S54] para la capa de golpe (swing1/swing2) y su conexion de fin
local function stopOverlay(session)
        local t = session.overlayTrack
        session.overlayTrack = nil
        if session.overlayConn then
                pcall(function() session.overlayConn:Disconnect() end)
                session.overlayConn = nil
        end
        if t and t.IsPlaying then
                pcall(function() t:Stop(0.1) end)
        end
end

-- [S55] estados que cortan cualquier capa de habilidad (su animacion es
-- Action, la misma prioridad que la capa: no deben mezclarse)
local PREEMPT_STATES = { die = true, downed = true, crawl = true, stunned = true, grabbed = true }

-- [S55] atributo de depuracion: la capa de habilidad si la hay, si no la base
local function updateAnimStateAttribute(session)
        session.rig:SetAttribute("DanteAnimState", session.override or session.baseState or "idle")
end

-- [S55] CAPA DE HABILIDAD (FIX 5). La pista propia del estado pedido suena
-- ENCIMA de la pista base, que sigue reproduciendose. Sin pistas prestadas:
-- si la propia no existe (id no cargable) la locomocion sigue y se avisa.
local function stopOverrideLayer(session, fade)
        local t = session.overrideTrack
        session.overrideTrack = nil
        if t and t.IsPlaying then
                pcall(function() t:Stop(fade or 0.15) end)
        end
end

-- [S58] muerte / downed / stun / agarre cortan la capa de habilidad. Se
-- recuerda el corte (layerPreempted) para reponer la capa en el heartbeat si
-- el cuerpo se recupera y la tag (o el atributo) sigue pedida.
local function cutAbilityLayer(session)
        session.override = nil
        session.overrideRequested = nil
        session.layerPreempted = true
        stopOverrideLayer(session, 0.1)
        updateAnimStateAttribute(session)
end

local function startOverrideLayer(session, requested: string)
        stopOverrideLayer(session, 0.1)
        local t = session.tracks[requested]
        -- sin pista propia, pista compartida con un estado base (misma id) o
        -- cuerpo ya en muerte/downed/stun/agarre: no hay nada que superponer
        if not t or t == session.baseTrack or not session.exclusive[requested]
                or PREEMPT_STATES[session.baseState or ""] then
                return
        end
        session.overrideTrack = t
        -- [S55 · idea del FIX 6 del chat paralelo] un estado SOSTENIDO se
        -- aferra con el bucle del MOTOR en su pista exclusiva: la pose se
        -- mantiene aunque el asset haya perdido su marca de bucle al
        -- publicarse (las de preparar / golpe son poses de 1 fotograma). Nunca
        -- en una pista compartida ni en los tajos de un solo pase.
        if ABILITY_POSE_HOLD[requested] then
                t.Looped = true
        end
        local ok, err = pcall(function() t:Play(0.1, 1) end)
        if not ok then
                session.overrideTrack = nil
                warn(PREFIX .. " no se pudo reproducir la animacion de '" .. requested .. "': " .. tostring(err))
        end
end

-- [S55] ESTADO BASE: locomocion / vida. Ya no mira el override (la capa de
-- habilidad suena encima); la base siempre sigue al estado fisico del proxy.
local function setBaseState(session, stateName: string)
        if session.baseState == stateName then
                return
        end
        local newTrack = session.tracks[stateName]
        if not newTrack then
                return
        end
        -- muerte / downed / stun / agarre cortan la capa de golpe (un solo pase):
        -- el tajo no sigue sonando encima de la animacion de muerte
        if session.overlayTrack and PREEMPT_STATES[stateName] then
                stopOverlay(session)
        end
        if session.baseTrack and session.baseTrack ~= newTrack then
                session.baseTrack:Stop(0.15)
        end
        -- [S50] fundido de entrada por estado (el salto entra en 0.05s)
        if session.baseTrack ~= newTrack then
                newTrack:Play(FADE_IN[stateName] or 0.15)
        end
        session.baseTrack = newTrack
        session.baseState = stateName
        updateAnimStateAttribute(session)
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

-- [S50] registra el inicio de un salto (siempre "jump": ver cabecera).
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

        -- [S55] la habilidad en curso ya NO sustituye este calculo: su animacion
        -- es una capa encima (startOverrideLayer) y la base sigue al cuerpo
        local state = humanoid:GetState()

        if state == Enum.HumanoidStateType.Freefall then
                -- [S50] todo salto se mantiene en pantalla el minimo de
                -- tiempo aunque el engine ya haya pasado a caer (un salto
                -- corto soltando la tecla dura menos que la animacion);
                -- despues de eso, y en cualquier caida sin salto (resortes,
                -- bordes), manda "fall".
                if session.jumpKind == "jump" and session.jumpStartedAt
                        and os.clock() - session.jumpStartedAt < JUMP_MIN_TIME then
                        return "jump"
                end
                return "fall"
        end

        if state == Enum.HumanoidStateType.Jumping then
                -- [S50] TODO salto (parado, caminando o corriendo) -> "jump".
                -- Solo se registra la primera vez que se ve el salto.
                if not session.jumpStartedAt then
                        noteJump(session, "jump")
                end
                return "jump"
        end

        if state == Enum.HumanoidStateType.Climbing or state == Enum.HumanoidStateType.Swimming then
                return "walk"
        end

        -- [S50] en el suelo: olvida el salto anterior (cada salto nuevo se
        -- vuelve a registrar, tanto si lo ve el evento como el sondeo)
        if session.jumpStartedAt then
                session.jumpStartedAt = nil
                session.jumpKind = nil
        end

        if humanoid.MoveDirection.Magnitude > 0.1 then
                -- [S58] con canRun=false el TD camina (aunque isRunning siga true, p. ej.
                -- durante la punteria del Golpe de Alas): el cuerpo no puede "correr"
                local isRunning = session.statsGui ~= nil and session.statsGui:GetAttribute("isRunning") == true
                        and session.statsGui:GetAttribute("canRun") ~= false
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
        local state = session.baseState
        if state and session.tracks[state] and session.baseTrack ~= session.tracks[state] then
                if session.baseTrack then
                        session.baseTrack:Stop(0.1)
                end
                session.tracks[state]:Play(0.1)
                session.baseTrack = session.tracks[state]
                updateAnimStateAttribute(session)
        end
end

-- ------------------------------------------------------ salto por evento ----
-- [S50] El salto se detecta con el EVENTO del Humanoid del proxy (igual que
-- el animator del juego hace con los personajes de TD: whenJumping), sin
-- esperar al siguiente sondeo de 0.1s. TODO salto -> "jump" al instante,
-- corriendo incluido (la duena lo confirmo con su video del S49).
local function onProxyStateChanged(session, newState)
        if newState == Enum.HumanoidStateType.Jumping then
                if not session.alive or not session.ready or not session.isProxyMode then
                        return
                end
                noteJump(session, "jump")
                local ok, err = pcall(setBaseState, session, "jump")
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

                -- [S55] red de la capa de habilidad, CADA FRAME (no solo al tick
                -- de 0.1 s): si el cuerpo pasa a muerte / downed / stun / agarre,
                -- la capa se corta en ese frame (misma prioridad que su animacion:
                -- no deben mezclarse).
                -- [S55] red de la capa de habilidad, CADA FRAME (no solo al tick
                -- de 0.1 s): si el cuerpo pasa a muerte / downed / stun / agarre,
                -- la capa se corta en ese frame (misma prioridad que su animacion:
                -- no deben mezclarse). [S58] se recuerda el corte para reponer la
                -- capa si el cuerpo se recupera y la tag sigue puesta.
                if session.override and session.overrideTrack then
                        local okState, physical = pcall(computeState, session)
                        if okState and physical and PREEMPT_STATES[physical] then
                                cutAbilityLayer(session)
                                setBaseState(session, physical)
                        end
                end

                -- [S58] red por frame de la capa de habilidad: una pose
                -- SOSTENIDA (preparar / golpe) cuya pista se detuvo (asset sin
                -- bucle propio, o de un fotograma que el motor termina en el
                -- acto) se vuelve a lanzar sin fundido mientras su tag exista
                -- (o el atributo de respaldo). Si el asset trae bucle, la pista
                -- nunca se detiene sola y esto no dispara. El LANZAMIENTO no
                -- entra aqui: se reproduce una vez, como en el original.
                if session.overrideTrack and ABILITY_POSE_HOLD[session.override or ""]
                        and not session.overrideTrack.IsPlaying then
                        session.overrideTrack:Play(0)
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
                        bindProxyState(session) -- [S50]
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
                        -- [S55] muerte / downed / stun / agarre cortan la capa de
                        -- habilidad (el modulo tambien la quita al cancelar la
                        -- habilidad; esto es la red de seguridad del animador)
                        if session.override and PREEMPT_STATES[stateName] then
                                cutAbilityLayer(session)
                        end
                        setBaseState(session, stateName)
                end

                -- [S58] la tag sigue puesta y el cuerpo ya NO esta en muerte /
                -- downed / stun / agarre: la capa vuelve (solo si el corte lo
                -- hizo la muerte/downed/stun/agarre, no el fin natural del pase)
                if session.layerPreempted and not PREEMPT_STATES[session.baseState or ""] then
                        session.layerPreempted = false
                        local requested = session.tagRequested or session.attrRequested
                        if requested then
                                startOverrideLayer(session, requested)
                                session.overrideRequested = requested
                                session.override = session.overrideTrack and requested or nil
                                updateAnimStateAttribute(session)
                        end
                end
        end
end)

-- ----------------------------------------------- habilidades (S55) ----
-- rig.DanteAnimOverlay = "swing1" | "swing2": capa de un solo golpe
local function playOverlay(session, name: string)
        session.rig:SetAttribute("DanteAnimOverlay", nil) -- re-armar: el proximo disparo vuelve a saltar
        local t = session.tracks[name]
        -- [S55] sin pista propia o con la pista COMPARTIDA con otro estado (misma
        -- id): nada que superponer; la locomocion sigue y esa pista no se toca
        -- (tocarla era la causa de la pose T de los fixes 2-4)
        if not t or not session.exclusive[name] then
                return -- sin id publicada: el golpe sale sin animacion propia
        end
        if t == session.baseTrack or t == session.overrideTrack then
                return -- es la misma pista que ya suena: nada que superponer
        end
        stopOverlay(session)
        t.Priority = Enum.AnimationPriority.Action4
        t.Looped = false -- un solo pase (pista exclusiva del estado)
        session.overlayTrack = t
        t:Play(0.1, 1)
        session.overlayConn = t.Stopped:Connect(function()
                if session.overlayTrack == t then
                        session.overlayTrack = nil
                end
                if session.overlayConn then
                        session.overlayConn:Disconnect()
                        session.overlayConn = nil
                end
        end)
end

-- [S58] Pone en marcha (o detiene) la capa de habilidad PEDIDA: la de la
-- tag en curso o, si no hay ninguna, la del atributo de respaldo.
local function applyOverrideRequest(session, requested: string?)
        session.overrideRequested = requested
        session.layerPreempted = false
        if not requested then
                -- [S55] la capa se detiene con un fundido y la base (que nunca
                -- se detuvo) queda a la vista: no hay nada que restaurar
                session.override = nil
                stopOverrideLayer(session, 0.15)
                updateAnimStateAttribute(session)
                return
        end
        stopOverlay(session) -- la capa de cuerpo completo sustituye al tajo
        startOverrideLayer(session, requested)
        -- [S57] solo cuenta como capa activa la que SUENA de verdad: sin pista
        -- propia (id sin publicar) o con el cuerpo en muerte/downed/stun/agarre
        -- no hay capa, la base sigue mandando y DanteAnimState (panel F8)
        -- muestra la verdad. Antes el panel decia "wingbeatPrepare" con el
        -- cuerpo en parada.
        session.override = session.overrideTrack and requested or nil
        -- [S58] pedida con el cuerpo en muerte/downed/stun/agarre: queda
        -- pendiente y el heartbeat la pone en marcha cuando el cuerpo se recupere
        if not session.overrideTrack and PREEMPT_STATES[session.baseState or ""] then
                session.layerPreempted = true
        end
        updateAnimStateAttribute(session)
end

-- [S58] recorre las tags de animacion presentes en el rig y pide la de mayor
-- prioridad (golpe > lanzar > preparar); si no queda ninguna, respeta el
-- atributo de respaldo (DanteAnimOverride).
local function refreshTagOverride(session)
        local requested = nil
        for _, state in ipairs(ABILITY_TAG_ORDER) do
                if session.tagHeld[state] then
                        requested = state
                        break
                end
        end
        session.tagRequested = requested
        applyOverrideRequest(session, requested or session.attrRequested)
end

-- rig.DanteAnimOverride = estado de habilidad | nil
-- [S58] RESPALDO: las tags (DanteAnim*) mandan sobre este atributo; solo se
-- aplica cuando no hay ninguna tag puesta.
local function onOverrideAttribute(session, name: any)
        local requested = if (name == nil or name == "" or name == false) then nil else tostring(name)
        if requested and not ABILITY_STATE_SET[requested] then
                warn(PREFIX .. " estado de habilidad desconocido '" .. requested .. "': se ignora.")
                return
        end
        if requested then
                local t = session.tracks[requested]
                if not t then
                        -- [S55] sin pista propia (LoadAnimation fallo): la locomocion sigue
                        -- sonando debajo y se avisa UNA vez por estado y sesion
                        session.missingWarned = session.missingWarned or {}
                        if not session.missingWarned[requested] then
                                session.missingWarned[requested] = true
                                warn(string.format(
                                        "%s La animacion de '%s' no tiene pista (id ausente o no cargable). Mientras tanto el cuerpo sigue con su animacion normal. Revisa su id en dataStorage.animations.dante.",
                                        PREFIX,
                                        requested
                                ))
                        end
                elseif t.Length == 0 then
                        -- [S55] informativo, UNA vez por estado y sesion: 0 s = pose de un
                        -- fotograma (lo normal en preparar / golpe) o contenido descargandose.
                        -- En ambos casos la pista suena como capa encima de la base.
                        session.zeroNoted = session.zeroNoted or {}
                        if not session.zeroNoted[requested] then
                                session.zeroNoted[requested] = true
                                print(string.format(
                                        "%s '%s': la animacion reporta 0 s (pose de 1 fotograma o descarga en curso): se muestra como capa sobre la locomocion.",
                                        PREFIX,
                                        requested
                                ))
                        end
                end
        end
        session.attrRequested = requested
        if session.tagRequested then
                return -- [S58] hay una tag de animacion puesta: ella manda
        end
        applyOverrideRequest(session, requested)
end

-- --------------------------------------------------------- ciclo de vida ----
local function stopSession(session)
        if not session.alive then
                return
        end
        session.alive = false
        if session.baseTrack then
                pcall(function()
                        session.baseTrack:Stop(0.1)
                end)
        end
        stopOverrideLayer(session, 0.1) -- [S55]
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
        if session.proxyStateConn then -- [S50]
                pcall(function()
                        session.proxyStateConn:Disconnect()
                end)
                session.proxyStateConn = nil
        end
        for _, c in ipairs(session.attrConns or {}) do -- [S54]
                pcall(function() c:Disconnect() end)
        end
        session.attrConns = {}
        stopOverlay(session)
        session.override = nil
        session.overrideRequested = nil
        session.tagHeld = {} -- [S58]
        session.tagRequested = nil
        session.attrRequested = nil
        session.layerPreempted = false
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
                baseTrack = nil, -- [S55] pista de locomocion / vida (siempre suena)
                baseState = nil,
                overrideTrack = nil, -- [S55] capa de habilidad (sona encima de la base)
                missingWarned = {}, -- [S55] estados sin pista ya avisados
                zeroNoted = {}, -- [S55] estados de 0 s ya comentados
                priorityErrorNoted = false, -- [S57] fallo del orden de prioridades ya avisado
                character = nil,
                proxyHumanoid = nil,
                isProxyMode = false,
                statsGui = nil,
                rigParentConn = nil,
                rigDestroyingConn = nil,
                proxyStateConn = nil, -- [S50] StateChanged del Humanoid del proxy
                proxyStateHumanoid = nil,
                jumpStartedAt = nil, -- [S50] instante del salto en curso
                jumpKind = nil, -- [S50] siempre "jump" mientras ese salto dure
                override = nil, -- [S54] estado de habilidad que manda (resolved)
                overrideRequested = nil, -- [S54] nombre pedido por la habilidad
                exclusive = {}, -- [S54] estado de habilidad -> su pista no la usa ningun otro estado
                overlayTrack = nil, -- [S54] capa swing1/swing2
                overlayConn = nil,
                attrConns = {}, -- [S54] listeners de atributos del rig
                tagHeld = {}, -- [S58] estados de habilidad cuya tag esta puesta en el rig
                tagRequested = nil, -- [S58] estado pedido por la tag de mayor prioridad
                attrRequested = nil, -- [S58] estado pedido por el atributo de respaldo
                layerPreempted = false, -- [S58] la capa se corto por muerte/downed/stun/agarre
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
                -- [S54] atributos de habilidades (abilityBasics/dante -> animador)
                rig:SetAttribute("DanteAnimOverride", nil)
                rig:SetAttribute("DanteAnimOverlay", nil)
                table.insert(session.attrConns, rig:GetAttributeChangedSignal("DanteAnimOverride"):Connect(function()
                        if not session.alive or not session.ready then
                                return
                        end
                        onOverrideAttribute(session, rig:GetAttribute("DanteAnimOverride"))
                end))
                table.insert(session.attrConns, rig:GetAttributeChangedSignal("DanteAnimOverlay"):Connect(function()
                        local overlayName = rig:GetAttribute("DanteAnimOverlay")
                        if not session.alive or not session.ready or overlayName == nil or overlayName == "" then
                                return
                        end
                        local ok, err = pcall(playOverlay, session, tostring(overlayName))
                        if not ok then
                                warn(PREFIX .. " error al animar el golpe: " .. tostring(err))
                        end
                end))
                -- [S58] TAGS de animacion (abilityBasics/dante/wingbeat -> animador).
                -- CollectionService emite una señal global por tag: solo se mira
                -- la instancia que es ESTE rig.
                for tag, state in pairs(ABILITY_TAGS) do
                        table.insert(session.attrConns, CollectionService:GetInstanceAddedSignal(tag):Connect(function(inst)
                                if inst ~= session.rig or not session.alive or not session.ready then
                                        return
                                end
                                session.tagHeld[state] = true
                                refreshTagOverride(session)
                        end))
                        table.insert(session.attrConns, CollectionService:GetInstanceRemovedSignal(tag):Connect(function(inst)
                                if inst ~= session.rig or not session.alive then
                                        return
                                end
                                session.tagHeld[state] = nil
                                if session.ready then
                                        refreshTagOverride(session)
                                end
                        end))
                end
                refreshProxyMode(session)
                bindProxyState(session) -- [S50]

                local dsResult = buildSessionCandidates(session)
                if dsResult == "sin-entrada" then
                        warn(PREFIX .. " El dataStorage del cliente no tiene la entrada animations.dante: usando cajones/defaults. Pega la version nueva de StarterGui > client > dataStorage.")
                elseif dsResult == "ok" then
                        -- [S57] el dataStorage ya estaba: darlo por visto. Antes la
                        -- marca solo se ponia en el heartbeat, asi que el primer tick
                        -- volvia a cargar TODAS las pistas (dos cargas por animacion)
                        -- y reiniciaba la parada 0.1 s despues de nacer.
                        session.dataStorageSeen = true
                end

                pickTracks(session)
                setBaseState(session, "idle")
                reportSummary(session, false)

                -- arranque completo: el heartbeat puede animar esta sesion
                session.ready = true

                -- [S58] tags de animacion puestas ANTES de que la sesion estuviera
                -- lista (habilidad usada nada mas morphar): se aplican ahora
                for tag, state in pairs(ABILITY_TAGS) do
                        if rig:HasTag(tag) then
                                session.tagHeld[state] = true
                        end
                end
                if next(session.tagHeld) then
                        refreshTagOverride(session)
                end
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

print(PREFIX .. " Animador EXTERNO de Dante " .. BUILD .. " cargado (StarterGui > client > DanteAnimator). Ya NO hace falta pegar nada dentro del rig: esperando el DanteRig del jugador / dummies de seleccion. [S57] prioridades comparadas por numero (el S56 comparaba enumes y dejaba a Dante sin animar); idle en Core, capas de habilidad en Action2, lanzamiento a un pase como el original. [S58] animaciones de habilidad por TAGS (DanteAnimPreparar / DanteAnimLanzar / DanteAnimHit sobre el rig): se mantienen mientras la tag exista.")
