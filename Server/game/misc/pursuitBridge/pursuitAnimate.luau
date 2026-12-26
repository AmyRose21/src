--!strict
-- [PURSUITCORE — SESION 31] pursuitAnimate (REESCRITO) =======================
-- DRIVER DE LOCOMOCION estilo psur para el rig-titere de TD — v2.
--
-- POR QUE LA v1 (S30) NO MOSTRABA NADA AUN INSTALADA PERFECTA (los archivos
-- estaban byte-identicos en GitHub y la T-pose persistio):
--   BUG 1 (el letal): la v1 escuchaba Humanoid.Running / StateChanged /
--   Jumping / MoveDirection DESDE EL SERVIDOR. Esos eventos y propiedades
--   los simula el CLIENTE dueño del personaje — en el servidor NO se
--   disparan ni actualizan para personajes controlados por jugador. El
--   driver server-side nunca veia movimiento => siempre "idle"... y como
--   ni siquiera encontraba los cajones (BUG 2), ni el idle sonaba: T-pose.
--   Evidencia en el propio TD: decoyAI anima server-side SOLO tras
--   SetNetworkOwner(nil); ningun otro server script usa Humanoid.Running.
--   BUG 2: los cajones del Animate del rig son NumberValue cuyo .Value
--   puede SER el animation id (patron psur: "rbxassetid://"..walk.Value);
--   la v1 solo buscaba una Animation HIJA. Ahora se aceptan 4 formatos.
--
-- ARQUITECTURA v2 (server-safe):
--   * Movimiento = SAMPLER POR POSICION del HumanoidRootPart del proxy
--     (la posicion SI replica al servidor): delta entre samples /
--     delta-t = velocidad real observada. Sin eventos de Humanoid, sin
--     MoveDirection, sin GetState — nada que el servidor no pueda ver.
--   * Aire vs suelo = AssemblyLinearVelocity.Y del HRP del proxy
--     (tambien replicado): velY > umbral => jump, velY < -umbral => fall.
--   * Estados: idle (<2 studs/s), run (>=2), jump (subiendo), fall
--     (cayendo), sit (humanoid.Seated SI replica), die (Health<=0),
--     downed (tag TD).
--   * El Animate interno del rig queda DISABLED (su fuente de eventos,
--     su propio Humanoid Physics, nunca dispara; y si el usuario lo
--     re-activara pelearia por el mismo Animator).
--   * Las Animation se buscan en los cajones del rig en 4 formatos:
--       A) Animate.walk = NumberValue con .Value numerico = ID
--          (patron psur) -> "rbxassetid://<Value>"
--       B) Animate.walk = contenedor (cualquier clase) con Animation
--          hija -> la primera
--       C) Animate.walk ES una Animation -> ella misma
--       D) Animate.walk = StringValue/NumberValue con .Value string
--          "rbxassetid://..." o numero -> se usa tal cual
--     Un cajon sin id en ningun formato = ese estado no anima (y el
--     anterior se corta: nunca un walk en bucle sobre T-pose).
--   * Alias: si "run" no tiene id pero "walk" si, se usa walk para run
--     (y viceversa) — rigs que solo traen walk.
--   * DIAGNOSTICO en consola al attach: por cada cajon, que formato se
--     detecto y el id resultante; si NINGUN cajon tiene id => warn con
--     instruccion exacta (el rig master de ServerStorage).
--
-- VERIFICADO ANTES DE ESCRIBIR (S31):
--   - pursuitCharacter.attach llama animateBridge.attach DESPUES de soldar
--     el rig (morphs inyecta L795, attach L1139): el rig y su Animate ya
--     existen al buscar los cajones.
--   - TD no toca los Motor6D del rig (soldadura root-a-root unica,
--     WeldConstraint PursuitCoreWeld); hidePlayerParts busca nombres R6
--     ("Torso", "Left Arm"...) que un rig R15 no tiene.
--   - El Animator se crea en el rigHumanoid; los movesets de habilidad
--     (AnimHandler S30) cargan en el MISMO Animator => mezclas correctas.
--
-- [S31b] CONFIRMADO CON EL DUMP COMPLETO DEL RIG (Workspace.characters.dante,
-- 12498 descendientes): los cajones TIENEN ids via Animation hijas (idle
-- trae Animation1+Animation2 como variantes; walk y run comparten el id
-- 119704731157430; climb/sit = 0 sin asignar) => la hipotesis "cajones
-- vacios" queda DESCARTADA. El Animate interno del rig esta VACIO (la
-- herramienta de copia borro el codigo) => el rig JAMAS pudo auto-animarse
-- en TD; este driver es la unica via. HRP Anchored=true del master ya lo
-- desancla pursuitCharacter.attach (Anchored=false a todos los BaseParts).
-- NUEVO en v2.1:
--   * walk vs run se decide con el Stats del rig (WalkSpeed 16 /
--     RunSpeed 30 => umbral 23 studs/s): caminar = walk, esprintar = run.
--   * Variante al azar entre Animation hijas de un cajon (idle tiene 2,
--     como el Animate clasico de Roblox).
--   * VERIFICACION DE CARGA: 3 s despues del attach, todo track con
--     Length 0 (id que NO cargo) se reporta por consola; si no cargo
--     NINGUNO, warn de ownership de Roblox (ids de la cuenta ORIGINAL no
--     cargan en una copia) + plan B: publicar los KeyframeSequence de
--     ServerStorage.RBX_ANIMSAVES.dante desde TU cuenta y reasignar ids.
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local animate = {}

-- un driver por rig
local active = {}

local function now(): number
        return os.clock()
end

-- --------------------------------------------------------------------------
-- Resolucion de la Animation de un estado — 4 formatos de cajon.
-- Devuelve: Animation lista para LoadAnimation, o nil.
-- --------------------------------------------------------------------------
local function animationFromDrawer(drawer: Instance?): Animation?
        if not drawer then
                return nil
        end
        -- C) el cajon ES la Animation
        if drawer:IsA("Animation") then
                return drawer
        end
        -- B) contenedor con Animation hijas (idle trae Animation1+Animation2
        -- como variantes del Animate clasico) -> una al azar
        local variants = {}
        for _, child in ipairs(drawer:GetChildren()) do
                if child:IsA("Animation") then
                        table.insert(variants, child)
                end
        end
        if #variants > 0 then
                return variants[math.random(1, #variants)]
        end
        -- A/D) el Value del cajon ES el id (numero, o string rbxassetid)
        local ok, value = pcall(function()
                return (drawer :: any).Value
        end)
        if ok then
                if type(value) == "number" and value > 0 then
                        local anim = Instance.new("Animation")
                        anim.AnimationId = "rbxassetid://" .. tostring(math.floor(value))
                        return anim
                end
                if type(value) == "string" and #value > 0 then
                        local v = value
                        if string.find(v, "rbxassetid://", 1, true) then
                                local anim = Instance.new("Animation")
                                anim.AnimationId = v
                                return anim
                        end
                        -- string numerico ("123456") -> id
                        local num = tonumber(v)
                        if num and num > 0 then
                                local anim = Instance.new("Animation")
                                anim.AnimationId = "rbxassetid://" .. tostring(math.floor(num))
                                return anim
                        end
                end
        end
        return nil
end

local function findDrawer(rig: Instance, stateName: string): Instance?
        local animateScript = rig:FindFirstChild("Animate")
        if not animateScript then
                return nil
        end
        return animateScript:FindFirstChild(stateName)
end

-- --------------------------------------------------------------------------
-- Cache de tracks. Alias run<->walk si el principal no tiene id.
-- --------------------------------------------------------------------------
local function getTrack(state, stateName: string)
        if state.tracks[stateName] ~= nil then
                return state.tracks[stateName]
        end
        local animation: Animation? = nil
        local usedAlias: string? = nil
        local drawer = findDrawer(state.rig, stateName)
        animation = animationFromDrawer(drawer)
        if not animation then
                -- alias walk<->run: rigs que solo traen uno de los dos
                local aliasName: string? = nil
                if stateName == "run" then
                        aliasName = "walk"
                elseif stateName == "walk" then
                        aliasName = "run"
                end
                if aliasName then
                        local aliasDrawer = findDrawer(state.rig, aliasName)
                        local aliasAnim = animationFromDrawer(aliasDrawer)
                        if aliasAnim then
                                animation = aliasAnim
                                usedAlias = aliasName
                        end
                end
        end
        if not animation then
                state.tracks[stateName] = nil
                return nil
        end
        local ok, track = pcall(function()
                return state.animator:LoadAnimation(animation)
        end)
        if ok and track then
                track.Priority = Enum.AnimationPriority.Core
                state.tracks[stateName] = track
                state.aliases[stateName] = usedAlias
                return track
        end
        return nil
end

-- --------------------------------------------------------------------------
-- Transicion (Animate clasico): un solo track de locomocion; Stop(0.2)
-- del anterior, Play(0.2) del nuevo.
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

-- --------------------------------------------------------------------------
-- Medicion de movimiento SOLO con datos que replican al servidor:
-- posicion del HRP del proxy (CFrame) y AssemblyLinearVelocity.
-- --------------------------------------------------------------------------
local function observedSpeed(state): number
        local rootPart = state.proxyRoot
        local p0, t0 = state.sample.pos, state.sample.t
        local p1, t1 = rootPart.Position, now()
        local dt = t1 - t0
        if dt <= 0 then
                return state.sample.speed
        end
        local d = Vector3.new(p1.X - p0.X, 0, p1.Z - p0.Z)
        return d.Magnitude / dt
end

local function updateSample(state, speed: number)
        state.sample.pos = state.proxyRoot.Position
        state.sample.t = now()
        state.sample.speed = speed
end

-- --------------------------------------------------------------------------
-- Bucle del driver: sampler periodico (Heartbeat) -> estado -> tracks.
-- --------------------------------------------------------------------------
local SAMPLE_INTERVAL = 0.10 -- 10 Hz: fluido y barato
local SPEED_THRESHOLD = 2    -- studs/s: menos de esto = parado
local AIR_Y_THRESHOLD = 12   -- |velY| studs/s para considerar aire

local function evaluate(state)
        if state.dead then
                return
        end
        local proxy = state.proxyHumanoid
        local rootPart = state.proxyRoot
        if not rootPart or not rootPart.Parent then
                return
        end
        local character = state.character
        -- prioridades
        if character and character:HasTag("downed") then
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
        -- velocidad vertical observada (replicada): aire
        local velY = 0
        local okV, v = pcall(function()
                return rootPart.AssemblyLinearVelocity.Y
        end)
        if okV and type(v) == "number" then
                velY = v
        end
        if velY > AIR_Y_THRESHOLD then
                setState(state, "jump")
                return
        end
        if velY < -AIR_Y_THRESHOLD then
                setState(state, "fall")
                return
        end
        -- velocidad horizontal observada (posicion replicada)
        local speed = observedSpeed(state)
        updateSample(state, speed)
        if speed < SPEED_THRESHOLD then
                setState(state, "idle")
        elseif speed < state.runThreshold then
                -- [S31b] Stats del rig: WalkSpeed 16 / RunSpeed 30 =>
                -- caminar (16) = walk, esprintar (30) = run
                setState(state, "walk")
        else
                setState(state, "run")
        end
end

local function startDriver(state)
        local connections = state.connections
        local heartbeatConn = RunService.Heartbeat:Connect(function()
                local t = now()
                if t - state.lastBeat < SAMPLE_INTERVAL then
                        return
                end
                state.lastBeat = t
                evaluate(state)
        end)
        table.insert(connections, heartbeatConn)

        -- senales que SI sirven en servidor:
        -- Died: si el server mata al proxy, cortar todo con die
        local diedConn = state.proxyHumanoid.Died:Connect(function()
                setState(state, "die")
        end)
        table.insert(connections, diedConn)

        -- downed por tag TD
        local downedAdded = CollectionService:GetInstanceAddedSignal("downed"):Connect(function(inst)
                if inst == state.character then
                        evaluate(state)
                end
        end)
        table.insert(connections, downedAdded)
        local downedRemoved = CollectionService:GetInstanceRemovedSignal("downed"):Connect(function(inst)
                if inst == state.character then
                        evaluate(state)
                end
        end)
        table.insert(connections, downedRemoved)

        -- estado inicial
        evaluate(state)
end

-- --------------------------------------------------------------------------
-- Diagnostico por cajon (una linea al attach; nada mas)
-- --------------------------------------------------------------------------
local DIAGNOSTIC_STATES = { "idle", "walk", "run", "jump", "fall", "climb", "sit", "die", "downed" }

local function diagnoseDrawers(rig: Instance, player: Player)
        local animateScript = rig:FindFirstChild("Animate")
        if not animateScript then
                warn(string.format(
                        "[PursuitCore][Anim] %s: el rig NO tiene script Animate — sin cajones que leer. Si el rig master de ServerStorage.characters.%s trae Animate, revisa que el clon llego completo.",
                        player.Name, rig.Name))
                return
        end
        local found = 0
        local lines = {}
        for _, stateName in ipairs(DIAGNOSTIC_STATES) do
                local drawer = animateScript:FindFirstChild(stateName)
                if not drawer then
                        table.insert(lines, stateName .. "=(-)")
                else
                        local anim = animationFromDrawer(drawer)
                        if anim then
                                found += 1
                                table.insert(lines, stateName .. "=" .. anim.AnimationId)
                        else
                                table.insert(lines, stateName .. "=(vacio)")
                        end
                end
        end
        print("[PursuitCore][Anim] " .. player.Name .. " cajones: " .. table.concat(lines, " | "))
        if found == 0 then
                warn(string.format(
                        "[PursuitCore][Anim] %s: NINGUN cajon del Animate del rig tiene id. Llena los NumberValue del Animate en el rig MASTER (ServerStorage.characters.%s): pon el id numerico en su .Value (ej. 123456) o crea una Animation hija. Despues re-elige a Dante (el clon se re-crea en cada morph).",
                        player.Name, rig.Name))
        end
end

-- --------------------------------------------------------------------------
-- [S31b] Verificacion de carga: 3 s despues del attach, todo track cargado
-- con Length 0 es un id que Roblox NO cargo (típico: ids publicados por la
-- cuenta del juego ORIGINAL, que otra cuenta no puede usar). Reporte por
-- consola + plan B (publicar los KeyframeSequence de RBX_ANIMSAVES propios).
-- --------------------------------------------------------------------------
local function verifyLoadAfter3s(state, player: Player)
        task.delay(3, function()
                if state.dead or not state.animator.Parent then
                        return
                end
                local failed, okCount = {}, 0
                for stateName, track in pairs(state.tracks) do
                        if track then
                                local okLen, length = pcall(function()
                                        return track.Length
                                end)
                                if okLen and length == 0 then
                                        table.insert(failed, stateName .. "=" .. tostring(track.Animation.AnimationId))
                                else
                                        okCount += 1
                                end
                        end
                end
                if #failed > 0 then
                        warn(string.format(
                                "[PursuitCore][Anim] %s: ids que NO cargaron (track.Length=0): %s. Causa usual: son animaciones publicadas por la cuenta del juego ORIGINAL y tu copia no tiene permiso de usarlas. PLAN B: publica los KeyframeSequence del rig (ServerStorage.RBX_ANIMSAVES.%s) como animaciones desde TU cuenta (Roblox Studio: click derecho en el KeyframeSequence > Save to Roblox) y reemplaza los ids en los cajones del rig MASTER.",
                                player.Name, table.concat(failed, ", "), state.rig.Name))
                end
        end)
end

-- --------------------------------------------------------------------------
-- API publica
-- --------------------------------------------------------------------------
function animate.attach(player: Player, rig: Model, proxyHumanoid: Humanoid)
        -- [S32] DRIVER SERVIDOR DESACTIVADO PARA RIGS DE JUGADOR.
        -- Causa raiz de la T-pose: el rig va soldado al HRP del personaje,
        -- la asamblea pertenece al CLIENTE, y las animaciones que carga el
        -- servidor sobre una asamblea client-owned NO REPLICAN a ninguna
        -- pantalla (el propio TD solo anima server-side tras
        -- SetNetworkOwner(nil), ver decoyAI). La v3
        -- (StarterGui/client/pursuitAnimateClient.client.luau) corre en el
        -- cliente dueño y si se ve. Este driver queda como respaldo para
        -- rigs SERVER-owned; el guard decide segun la asamblea real.
        local characterForOwner = rig.Parent
        if characterForOwner and characterForOwner:IsA("Model") then
                local ownerRoot = characterForOwner:FindFirstChild("HumanoidRootPart")
                if ownerRoot and ownerRoot:IsA("BasePart") then
                        local okCan, canSet = pcall(function()
                                return ownerRoot:CanSetNetworkOwnership()
                        end)
                        if okCan and canSet then
                                local okOwner, owner = pcall(function()
                                        return ownerRoot:GetNetworkOwner()
                                end)
                                -- nil = servidor; Player = su cliente
                                if okOwner and owner == nil then
                                        -- server-owned (decoy): el driver SI sirve
                                else
                                        if okOwner and owner ~= nil then
                                                print("[PursuitCore][Anim] rig de " .. player.Name
                                                        .. " es client-owned: driver server omitido (anima la v3 cliente)")
                                        end
                                        return
                                end
                        end
                end
        end
        if not rig or not rig.Parent or not proxyHumanoid or not proxyHumanoid.Parent then
                return
        end
        if active[rig] then
                return
        end
        local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
        if not rigHumanoid then
                return
        end
        local character = rig.Parent
        if not character or not character:IsA("Model") then
                return
        end
        local proxyRoot = character:FindFirstChild("HumanoidRootPart")
        if not proxyRoot or not proxyRoot:IsA("BasePart") then
                return
        end

        -- apagar el Animate interno del rig (nunca dispara: su Humanoid
        -- esta en Physics; y si reviviera pelearia por el mismo Animator)
        local internalAnimate = rig:FindFirstChild("Animate")
        if internalAnimate and internalAnimate:IsA("BaseScript") then
                internalAnimate.Enabled = false
        end

        -- Animator del rig (creado si falta; mismo que usan las habilidades)
        local animator = rigHumanoid:FindFirstChildOfClass("Animator")
        if not animator then
                animator = Instance.new("Animator")
                animator.Parent = rigHumanoid
        end

        -- [S31b] umbral walk/run desde el Stats del rig (dump: WalkSpeed 16,
        -- RunSpeed 30). Sin Stats => todo movimiento es run (como la v2).
        local runThreshold = nil
        do
                local stats = rig:FindFirstChild("Stats")
                local walkVal = stats and stats:FindFirstChild("WalkSpeed")
                local runVal = stats and stats:FindFirstChild("RunSpeed")
                local walkNum, runNum = nil, nil
                if walkVal and walkVal:IsA("NumberValue") then
                        walkNum = walkVal.Value
                end
                if runVal and runVal:IsA("NumberValue") then
                        runNum = runVal.Value
                end
                if type(walkNum) == "number" and type(runNum) == "number"
                        and walkNum > 0 and runNum > walkNum then
                        runThreshold = (walkNum + runNum) / 2
                end
        end
        if not runThreshold then
                runThreshold = SPEED_THRESHOLD -- sin Stats: todo movimiento >=2 studs/s es run
        end

        local state = {
                rig = rig,
                rigHumanoid = rigHumanoid,
                animator = animator,
                proxyHumanoid = proxyHumanoid,
                proxyRoot = proxyRoot,
                character = character,
                tracks = {},
                aliases = {},
                current = nil,
                currentState = nil,
                connections = {},
                sample = { pos = proxyRoot.Position, t = now(), speed = 0 },
                lastBeat = 0,
                runThreshold = runThreshold,
                dead = false,
        }

        -- limpieza: el driver muere con el rig
        local ancestryConn = rig.AncestryChanged:Connect(function(_, newParent)
                if not newParent then
                        animate.stop(rig)
                end
        end)
        table.insert(state.connections, ancestryConn)

        active[rig] = state
        startDriver(state)
        diagnoseDrawers(rig, player)
        verifyLoadAfter3s(state, player)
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
