--!strict
-- [PURSUITCORE — SESION 30] pursuitAnimate ===================================
-- DRIVER DE LOCOMOCION estilo psur para el rig-titere de TD.
--
-- POR QUE EXISTE: en el juego original (psur, CharModule.SetChar) el rig
-- ES el personaje: p8.Character = clone, su Humanoid vive y su Animate
-- interno (idle/walk/run/jump/fall/sit/die/downed, hijos NumberValue)
-- dispara solo con los eventos del propio rig. En TD el rig es un TITERE
-- VISUAL: pursuitCharacter.attach lo fuerza a HumanoidStateType.Physics
-- (WalkSpeed=0 + ChangeState(Physics) re-forzado en cada StateChanged) y
-- quien camina es el PROXY del avatar. Consecuencia verificada en juego:
-- el Animate interno del rig NUNCA dispara -> Dante se desliza en T-pose
-- aunque los cajones walk/run tengan sus Animation con IDs.
--
-- QUE HACE ESTE MODULO (logica psur, adaptada a la arquitectura proxy+rig):
--   * Escucha los eventos de LOCOMOCION del HUMANOIDE DEL PROXY (Running,
--     StateChanged, Seated, Died...) — quien de verdad se mueve. Fiel al
--     Animate clasico de psur: los mismos estados (idle/walk/run/jump/
--     fall/climb/sit/die/downed).
--   * Reproduce los tracks en el ANIMATOR DEL RIG (Humanoid del rig,
--     creandolo si falta) — el cuerpo visible.
--   * Lee las Animation de los CAJONES que ya trae el rig: Animate.walk
--     (NumberValue contenedor) -> Animation hija con su AnimationId. Si
--     un cajon no existe o esta vacio, ese estado no anima (nunca rompe).
--   * Tracks con Priority=Core (estandar del Animate clasico) y blend
--     0.2 s. Las anims de habilidad (AnimHandler de TD, Priority=Action
--     si el usuario la fija en Studio) siguen ganando.
--
-- DIFERENCIAS CON EL psur ORIGINAL (a proposito, documentadas):
--   1) Fuente de estados = proxy, salida = rig (en psur eran el mismo).
--   2) downed: en psur lo activa un script del CharScripts; aqui lo lee
--      del tag CollectionService "downed" del personaje (el puente ya lo
--      usa para el guardián de movimiento).
--   3) crawl / toolnone: el rig de Dante no los trae (no hay cajon) ->
--      ignorados.
--
-- ADVERTENCIA RIG ANTERIOR: el Animate interno del rig puede seguir vivo
-- si el usuario NO lo desactivo (pursuitCharacter.attach lo apaga desde
-- esta sesion). Si volviera a activarse, dos escritores sobre el mismo
-- Animator: el que pierde es el que no hace Stop del track previo.
--
-- API:
--   animate.attach(player, rig, proxyHumanoid)  — lo llama attach del
--     puente justo tras soldar el rig. Idempotente por rig.
--   animate.stop(rig) / animate.stopForPlayer(player)
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local animate = {}

-- estado interno del driver (uno por rig; la tabla se declara ad-hoc: los
-- rigs son finitos y viven lo que dura el morph)
local active = {}

local function now(): number
        return os.clock()
end

-- --------------------------------------------------------------------------
-- Busqueda de la Animation de un estado en los cajones del rig.
-- Estructura del rig original: Animate.<estado> (NumberValue contenedor)
-- con la Animation (o varias) de hija. Se acepta tambien que el propio
-- cajon SEA la Animation (rigs retocados) — primero la forma canonica.
-- --------------------------------------------------------------------------
local function findStateAnimation(rig: Instance, stateName: string): Animation?
        local animateScript = rig:FindFirstChild("Animate")
        if not animateScript then
                return nil
        end
        local drawer = animateScript:FindFirstChild(stateName)
        if not drawer then
                return nil
        end
        if drawer:IsA("Animation") then
                return drawer
        end
        for _, child in ipairs(drawer:GetChildren()) do
                if child:IsA("Animation") then
                        return child
                end
        end
        return nil
end

-- Animator del rig, creado si falta (igual que el AnimHandler de psur).
local function ensureAnimator(rigHumanoid: Humanoid): Animator
        local animator = rigHumanoid:FindFirstChildOfClass("Animator")
        if not animator then
                animator = Instance.new("Animator")
                animator.Parent = rigHumanoid
        end
        return animator
end

-- --------------------------------------------------------------------------
-- Cache de tracks por estado. Devuelve nil si el rig no trae animacion
-- para ese estado (el driver simplemente no anima ese estado).
-- --------------------------------------------------------------------------
local function getTrack(state, stateName: string)
        local cached = state.tracks[stateName]
        if cached then
                return cached
        end
        local animation = findStateAnimation(state.rig, stateName)
        if not animation then
                return nil
        end
        local ok, track = pcall(function()
                return state.animator:LoadAnimation(animation)
        end)
        if ok and track then
                track.Priority = Enum.AnimationPriority.Core
                state.tracks[stateName] = track
                return track
        end
        return nil
end

-- --------------------------------------------------------------------------
-- Transicion de estado (comportamiento del Animate clasico): un solo
-- track de locomocion sonando; Stop(0.2) del anterior, Play(0.2) del
-- nuevo. Las tracks de habilidad (creadas por los movesets via el
-- AnimHandler) nunca se tocan aqui.
-- --------------------------------------------------------------------------
local function setState(state, newState: string)
        if state.dead then
                return
        end
        if state.currentState == newState then
                return
        end
        local track = getTrack(state, newState)
        if not track then
                -- sin animacion para este estado: cortar la previa para no
                -- dejar un walk en bucle (peor: deslizamiento en T-pose)
                if state.current and state.current.IsPlaying then
                        state.current:Stop(0.2)
                end
                state.current = nil
                state.currentState = newState
                return
        end
        if state.current and state.current ~= track and state.current.IsPlaying then
                state.current:Stop(0.2)
        end
        if not track.IsPlaying then
                track:Play(0.2)
        end
        state.current = track
        state.currentState = newState
end

local function downedNow(character: Instance): boolean
        return character:HasTag("downed")
end

-- --------------------------------------------------------------------------
-- Evaluacion de estado: prioridades de arriba a abajo. La velocidad para
-- walk/run sale del evento Running (lleva la velocidad viva) o del
-- fallback MoveDirection*WalkSpeed del proxy.
-- --------------------------------------------------------------------------
local WALK_THRESHOLD = 2 -- studs/s: por debajo = idle (umbral clasico)

local function evaluate(state, character: Instance, speed: number?)
        if state.dead then
                return
        end
        local proxy = state.proxyHumanoid
        -- downed gana sobre todo (posicion de cuerpo entero en psur)
        if downedNow(character) then
                setState(state, "downed")
                return
        end
        if proxy.Health <= 0 then
                setState(state, "die")
                return
        end
        if proxy.Seated then
                setState(state, "sit")
                return
        end
        local humState = proxy:GetState()
        if humState == Enum.HumanoidStateType.Jumping then
                setState(state, "jump")
                return
        end
        if humState == Enum.HumanoidStateType.Freefall then
                setState(state, "fall")
                return
        end
        if humState == Enum.HumanoidStateType.Climbing then
                setState(state, "climb")
                return
        end
        -- en suelo (Running/Landed/RunningNoPhysics/None): velocidad
        local spd = speed
        if spd == nil then
                spd = proxy.MoveDirection.Magnitude * proxy.WalkSpeed
        end
        if spd < WALK_THRESHOLD then
                setState(state, "idle")
        else
                setState(state, "run")
        end
end

-- --------------------------------------------------------------------------
-- Driver: conecta eventos del proxy + tags TD -> transiciones del rig.
-- --------------------------------------------------------------------------
local function startDriver(state, character: Instance)
        local proxy = state.proxyHumanoid
        local connections = state.connections

        local function conn(sig, fn)
                table.insert(connections, sig:Connect(fn))
        end

        -- Running lleva la velocidad viva del proxy (walk vs run)
        conn(proxy.Running, function(speed)
                if not downedNow(character) and not proxy.Seated and proxy.Health > 0 then
                        evaluate(state, character, speed)
                else
                        evaluate(state, character)
                end
        end)

        conn(proxy.Jumping, function()
                evaluate(state, character)
        end)

        conn(proxy.StateChanged, function(_, new)
                if new == Enum.HumanoidStateType.Landed
                        or new == Enum.HumanoidStateType.Seated
                        or new == Enum.HumanoidStateType.Dead
                        or new == Enum.HumanoidStateType.Freefall
                        or new == Enum.HumanoidStateType.Jumping
                        or new == Enum.HumanoidStateType.Climbing
                then
                        evaluate(state, character)
                end
        end)

        conn(proxy.Seated, function()
                evaluate(state, character)
        end)

        conn(proxy.Died, function()
                setState(state, "die")
        end)

        -- downed via tag TD (en psur lo hacia un script del CharScripts)
        conn(CollectionService:GetInstanceAddedSignal("downed"), function(inst)
                if inst == character then
                        evaluate(state, character)
                end
        end)
        conn(CollectionService:GetInstanceRemovedSignal("downed"), function(inst)
                if inst == character then
                        evaluate(state, character)
                end
        end)

        -- red de seguridad 2 Hz: el velocity-forcer TD mueve el proxy sin
        -- disparar Running en cada frame (movimiento continuo = un solo
        -- burst), y un PlatformStand flip no siempre llega por evento.
        conn(RunService.Heartbeat, function()
                local t = now()
                if t - state.lastBeat < 0.5 then
                        return
                end
                state.lastBeat = t
                evaluate(state, character)
        end)

        -- estado inicial
        evaluate(state, character)
end

-- --------------------------------------------------------------------------
-- API publica
-- --------------------------------------------------------------------------
function animate.attach(player: Player, rig: Model, proxyHumanoid: Humanoid)
        if not rig or not rig.Parent or not proxyHumanoid or not proxyHumanoid.Parent then
                return
        end
        if active[rig] then
                return -- idempotente por rig
        end
        local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
        if not rigHumanoid then
                return
        end
        local character = rig.Parent
        if not character or not character:IsA("Model") then
                return
        end

        -- apagar el Animate interno del rig: su fuente de eventos (el
        -- Humanoid del propio rig) esta forzada a Physics y nunca dispara,
        -- pero si el usuario lo re-activara en Studio pelearia con este
        -- driver por el mismo Animator. Disabled, no Destroy (el rig master
        -- en ServerStorage conserva su Animate intacto para otros usos).
        local internalAnimate = rig:FindFirstChild("Animate")
        if internalAnimate and internalAnimate:IsA("BaseScript") then
                internalAnimate.Enabled = false
        end

        local state = {
                rig = rig,
                rigHumanoid = rigHumanoid,
                animator = ensureAnimator(rigHumanoid),
                proxyHumanoid = proxyHumanoid,
                tracks = {},
                current = nil,
                currentState = nil,
                connections = {},
                lastBeat = 0,
                dead = false,
        }

        -- limpieza: el driver muere con el rig (AncestryChanged al salir
        -- del character/Workspace), nunca filtra conexiones
        local ancestryConn = rig.AncestryChanged:Connect(function(_, newParent)
                if not newParent then
                        animate.stop(rig)
                end
        end)
        table.insert(state.connections, ancestryConn)

        active[rig] = state
        startDriver(state, character)

        -- aviso unico por attach (facil de buscar en consola de Studio)
        local drawerCount = 0
        local animateScript = rig:FindFirstChild("Animate")
        if animateScript then
                for _ in ipairs(animateScript:GetChildren()) do
                        drawerCount += 1
                end
        end
        print(string.format(
                "[PursuitCore] Animación de %s activa: driver proxy->rig (cajones Animate: %d, estados: idle/walk/run/jump/fall/climb/sit/die/downed).",
                player.Name, drawerCount))
end

function animate.stop(rig: Instance)
        local state = active[rig]
        if not state then
                return
        end
        state.dead = true
        for _, c in ipairs(state.connections) do
                pcall(function()
                        c:Disconnect()
                end)
        end
        if state.current and state.current.IsPlaying then
                pcall(function()
                        state.current:Stop(0.1)
                end)
        end
        active[rig] = nil
end

function animate.stopForPlayer(player: Player)
        for rig in pairs(active) do
                local character = rig.Parent
                if character and character:IsA("Model") then
                        local playerFromChar = Players:GetPlayerFromCharacter(character)
                        if playerFromChar == player then
                                animate.stop(rig)
                end
                end
        end
end

return animate
