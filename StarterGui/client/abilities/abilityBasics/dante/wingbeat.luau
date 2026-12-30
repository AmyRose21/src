--[[
    📖 DICCIONARIO NIVEL 4: WINGBEAT (Q) — SESION 54 · DANTE PARTE 2 · S58
    Port de StarterGui/CharacterMovesets/Users/Dante/Wingbeat/init.luau (dump
    PursuitCore nucleo.rar). El original corre en dos lados (Function con
    runservice): aqui la parte del CLIENTE del original es este archivo y la
    del SERVIDOR es Server/game/abilities/dante.luau; hablan por el remote
    "abilities" (el original usaba el remote propio MightAswellJump).

    FLUJO (mismos tiempos/valores que el dump, salvo lo marcado [S58]):
      1. Pulsar Q -> "danteWingbeatStart". PUNTERIA: animacion WingbeatPrepare,
         sin saltar (JumpPower 0 -> stats.canJump=false del TD), sin correr,
         el cuerpo gira cada frame hacia el centro de la camara (si mira al
         suelo, Direccion.Y = 0.2). Dura hasta: clic/R2/tap (confirmar),
         [S58] 6.2 s (el servidor corta a los 6.5: la duena pidio +3 s),
         recibir daño o quedar aturdido (cancelar).
      2. Cancelado -> "danteWingbeatJump"(false, "Cancel") (cd 7.5 en servidor).
         Confirmado -> "danteWingbeatJump"(true): animacion WingbeatLeap (max
         5 s), BodyVelocity = Direccion*80 + (0,20,0) [S58] multiplicado por
         el impulso de camara (cuanto mas mira hacia ARRIBA, hasta x1.5),
         MaxForce 50000, AutoRotate off y mirando a la direccion, y 0.1 s de
         espera ANTES del bucle (el cuerpo despega con el +20 intacto).
      3. VUELO: cada 0.05 s la velocidad baja 15 en Y; [S58] si hay un MURO
         delante (rayo o velocidad real muy por debajo de la pedida) se quita
         el empuje horizontal para que caiga por gravedad en vez de quedarse
         pegado; termina si el rayo al suelo (centro del HRP -> pies, sin
         contar personajes) toca, o si el suelo del Humanoid se mantiene 15
         vueltas; tras un golpe hay 0.5 s de gracia (rebote). Desde 0.2 s del
         salto escanea la caja 7.5x7x7.5 [S58] x1.5 = 11.25x10.5x11.25
         @(0,-0.5,0). Al tocar a una victima: [S58] REBOTA AL INSTANTE
         (velocidad*0.5 horizontal + 100 arriba, mirando a la victima, tag de
         animacion "hit") y la reporta ("danteWingbeatHit"); el servidor
         valida, aturde y dana (eco "danteWingbeatHit") o la rechaza
         ("danteWingbeatMiss": se puede volver a reportar).
      4. Aterrizar -> "danteWingbeatLand". Todo se corta con cancelWingbeat
         (lo llama el framework del TD al quedar downed/dead/stunned/grabbed)
         o con "danteWingbeatEnd" del servidor.

    [S58] ANIMACIONES POR TAGS (peticion de la duena: "arreglo definitivo").
      Las animaciones de la habilidad ya no van por el atributo
      DanteAnimOverride: son TAGS de CollectionService sobre el rig visible
      (character.DanteRig). El DanteAnimator mantiene cada animacion mientras
      su tag exista y la suelta en cuanto se quita:
        DanteAnimPreparar -> wingbeatPrepare (pose en bucle)
        DanteAnimLanzar   -> wingbeatLeap (un pase, como el original)
        DanteAnimHit      -> wingbeatHit (pose en bucle hasta tocar el suelo)
      Solo una a la vez: poner una quita las demas (setAnimTag).

    [S58] ESTADO DE CORRER: la habilidad ya NO escribe stats.isRunning. Solo
      pone stats.canRun=false (el propio TD baja la velocidad a la de
      caminar) y al terminar lo devuelve a true: el mecanico de correr del
      TD re-aplica solo el estado que hubiera (caminando -> caminando,
      corriendo -> corriendo), tambien si el jugador suelta o pulsa Shift
      mientras dura la habilidad.

    DICCIONARIO PursuitCore -> TD:
      Humanoid / HumanoidRootPart  -> los del PROXY invisible (la fisica); las
                                      animaciones van al rig visible por los
                                      TAGS de arriba (los lee DanteAnimator)
      Humanoid.JumpPower = 0 / 60  -> stats.canJump false / true (default.luau
                                      del TD desactiva el estado Jumping)
      Stats.Sprinting=false        -> stats.canRun=false (isRunning no se toca)
      Character.Stats.StunTime > 0 -> tag "stunned" del TD
      Stats.Cooldowns.Wingbeat      -> "danteWingbeatCooldown"
      Hurtbox del LocalHitbox       -> parte "collision"/"blockHitbox" del TD
      workspace.Players (raycast)   -> todos los personajes (jugadores + señuelos)
]]

local wingbeat = {}

local BUILD = "S58"               -- visible en consola al despegar (comprobacion de instalacion)

-- constantes del dump
local AIM_MAX_TIME = 6.2          -- [S58] tiempo maximo de punteria (el servidor corta a los 6.5 s)
local AIM_FRAME_WAIT = 0.004166666666666667
local AIM_MAX_FRAMES = 2000       -- tope de seguridad del bucle (el que manda es el tiempo)
local CONFIRM_GRACE = 0.5         -- original: v5 (0.5 s sin aceptar clic)
local LEAP_SPEED = 80
local LEAP_UP = 20
local CAMERA_IMPULSE_BOOST = 0.5  -- [S58] impulso extra segun cuanto mira la camara hacia ARRIBA (0 -> x1, todo -> x1.5)
local LEAP_ANIM_MAX = 5           -- original: el salto se corta a los 5 s
local LAUNCH_HOLD = 0.1           -- original: task.wait(0.1) entre el salto y el bucle de vuelo
local HIT_DELAY = 0.2             -- original: el servidor espera 0.2 s antes de los hitbox
local HITBOX_SCALE = 1.5          -- [S58] hitbox +50 % (peticion de la duena)
local HITBOX_SIZE = Vector3.new(7.5, 7, 7.5) * HITBOX_SCALE -- 11.25 x 10.5 x 11.25
local HITBOX_OFFSET = CFrame.new(0, -0.5, 0)
local GRAVITY_STEP = 15
local LOOP_WAIT = 0.05
local BOUNCE_UP = 100
local HIT_GRACE = 0.5
local GROUND_FRAMES = 15
local BODY_MAX_FORCE = Vector3.new(50000, 50000, 50000)
local REPEAT_DELAY = 0.3          -- vuelve a reportar una victima si el servidor no la valido
local WALL_RAY_LENGTH = 1.5       -- [S58] rayo horizontal delante del HRP (studs)
local WALL_SPEED_RATIO = 0.5      -- [S58] velocidad real < 50 % de la pedida = algo frena
local WALL_ARM_DELAY = 0.1        -- [S58] tras despegar/rebotar, tiempo antes de juzgar la velocidad
local WALL_CONFIRM_TICKS = 2      -- [S58] lecturas seguidas de muro antes de cortar el empuje
local COOLDOWN_NAME = "danteWingbeatCooldown"

-- [S58] TAGS de animacion (CollectionService) sobre el rig visible
local ANIM_TAGS = {
        preparar = "DanteAnimPreparar",
        lanzar = "DanteAnimLanzar",
        hit = "DanteAnimHit",
}

wingbeat.setWingbeat = function(buttons, shared, shortcuts, cooldownsFolder, abilityRemote, character, stats, humanoid, hrp, collectionService)
        local UserInputService = game:GetService("UserInputService")
        local Players = game:GetService("Players")
        local Workspace = game:GetService("Workspace")
        local CollectionService = game:GetService("CollectionService")
        local camera = Workspace.CurrentCamera

        local active = nil -- la sesion en curso (punteria o vuelo)

        local function getRig()
                local rig = character:FindFirstChild("DanteRig")
                if rig and rig:IsA("Model") then
                        return rig
                end
                return nil
        end

        -- [S58] pone UNA tag de animacion sobre el rig (nil = ninguna) y quita
        -- las demas. El DanteAnimator mantiene la animacion mientras exista.
        local function setAnimTag(name)
                local rig = getRig()
                if not rig then
                        return
                end
                local wanted = name and ANIM_TAGS[name] or nil
                for _, tag in pairs(ANIM_TAGS) do
                        local has = rig:HasTag(tag)
                        if tag == wanted then
                                if not has then
                                        rig:AddTag(tag)
                                end
                        elseif has then
                                rig:RemoveTag(tag)
                        end
                end
        end

        local function isFrozen()
                return character:HasTag("stunned") or character:HasTag("downed")
                        or character:HasTag("dead") or character:HasTag("grabbed")
        end

        -- devuelve los controles. [S58] isRunning no se toco en ningun momento:
        -- al volver canRun a true el TD re-aplica corriendo/caminando solo.
        local function restoreControls(session)
                stats:SetAttribute("canJump", true)  -- original: JumpPower = 60
                stats:SetAttribute("canRun", true)   -- original: Sprinting / CanSprintToggle = true
                if humanoid and humanoid.Parent then
                        humanoid.AutoRotate = true
                end
        end

        -- cierra la sesion y devuelve TODO a su sitio (idempotente)
        local function cleanup(session)
                if session.cleaned then
                        return
                end
                session.cleaned = true
                session.alive = false
                for _, conn in ipairs(session.connections) do
                        pcall(function() conn:Disconnect() end)
                end
                session.connections = {}
                if session.bv and session.bv.Parent then
                        session.bv:Destroy()
                end
                session.bv = nil
                setAnimTag(nil) -- [S58] sin tags: el animador suelta la capa de habilidad
                buttons.wingbeat[1]:SetAttribute("active", false)
                shared.wingbeatActive = false
                restoreControls(session)
                if active == session then
                        active = nil
                end
        end

        -- [original] rebote al validar el golpe (FireClient del dump).
        -- [S58] se aplica EN CUANTO la caja toca a una victima (no espera la
        -- respuesta del servidor, que llegaba con Dante ya en el suelo) y la
        -- pose de golpe se mantiene con su tag hasta tocar el suelo.
        local function onHitConfirm(session, victimPos)
                session.hitDone = true
                session.graceUntil = os.clock() + HIT_GRACE
                session.hitAnim = true
                setAnimTag("hit")
                local bv = session.bv
                if bv and bv.Parent then
                        -- el rebote vuelve a tener empuje horizontal; la vigilancia
                        -- de muro se rearma y, si sigue habiendo muro, lo quita de nuevo
                        bv.MaxForce = BODY_MAX_FORCE
                        bv.Velocity = bv.Velocity * Vector3.new(0.5, 0, 0.5) + Vector3.new(0, BOUNCE_UP, 0)
                        session.wallHit = false
                        session.wallArmedAt = os.clock() + WALL_ARM_DELAY
                end
                local flat = Vector3.new(victimPos.X - hrp.Position.X, 0, victimPos.Z - hrp.Position.Z)
                if flat.Magnitude > 0.05 then
                        hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat)
                end
        end

        -- caja 11.25x10.5x11.25 del original (x1.5): reporta EXE/senuelo con su
        -- "collision" y rebota al momento
        local hitParams = OverlapParams.new()
        hitParams.FilterType = Enum.RaycastFilterType.Exclude
        hitParams.FilterDescendantsInstances = { character }

        local function reportHits(session, now)
                local parts = Workspace:GetPartBoundsInBox(hrp.CFrame * HITBOX_OFFSET, HITBOX_SIZE, hitParams)
                for _, part in ipairs(parts) do
                        if part.Name == "collision" or part.Name == "blockHitbox" then
                                local model = part.Parent and part.Parent.Parent
                                if model and model ~= character and model:IsA("Model")
                                        and (model:HasTag("exe") or model:HasTag("decoy"))
                                        and not model:HasTag("iframes") and not model:HasTag("invincibility")
                                        and not model:HasTag("stunned") and not model:HasTag("dead") then
                                        local last = session.reported[model]
                                        if last == nil or now - last >= REPEAT_DELAY then
                                                session.reported[model] = now
                                                local victimPos = model:GetPivot().Position
                                                onHitConfirm(session, victimPos)
                                                abilityRemote:FireServer("danteWingbeatHit", model)
                                        end
                                        return
                                end
                        end
                end
        end

        local function runWingbeat(session)
                -- [servidor -> cliente] golpe validado / rechazado / corte del servidor
                table.insert(session.connections, abilityRemote.OnClientEvent:Connect(function(action, a)
                        if action == "danteWingbeatHit" then
                                -- [S58] eco de validacion: el rebote ya ocurrio al detectar la
                                -- victima; solo queda rebotar si por alguna razon no ocurrio
                                if active == session and session.phase == "leap" and not session.hitDone
                                        and typeof(a) == "Vector3" then
                                        onHitConfirm(session, a)
                                end
                        elseif action == "danteWingbeatMiss" then
                                -- [S58] el servidor no valido el golpe (iframe, evasion, alcance):
                                -- se puede volver a reportar cuando la caja vuelva a tocar
                                if active == session then
                                        session.hitDone = false
                                end
                        elseif action == "danteWingbeatEnd" then
                                if active == session then
                                        session.serverEnded = true
                                        session.cancel = true
                                end
                        end
                end))

                -- [original] v5 = true (0.5 s sin aceptar input), v7 = false (confirmar)
                local ignoreInput = true
                task.delay(CONFIRM_GRACE, function()
                        ignoreInput = false
                end)
                local confirmFlag = false
                -- confirmar: clic izquierdo / R2 (xbox) / toque (movil). El
                -- original usaba su ClickPrompt con un boton de ataque.
                table.insert(session.connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
                        if ignoreInput or active ~= session or session.phase ~= "aim" or gameProcessed then
                                return
                        end
                        if input.UserInputType == Enum.UserInputType.MouseButton1
                                        or input.KeyCode == Enum.KeyCode.ButtonR2
                                        or input.UserInputType == Enum.UserInputType.Touch then
                                confirmFlag = true
                        end
                end))

                -- [original] WingbeatPrepare + JumpPower 0 mientras apunta.
                -- [S58] isRunning NO se escribe (ver cabecera): con canRun=false
                -- el TD ya camina en vez de correr
                setAnimTag("preparar")
                stats:SetAttribute("canJump", false)
                stats:SetAttribute("canRun", false)
                humanoid.AutoRotate = false -- la punteria manda la rotacion (CFrame cada frame)
                local startHealth = humanoid.Health

                local aimStartedAt = os.clock()
                local n1 = 0
                local direction = nil
                while true do
                        task.wait(AIM_FRAME_WAIT)
                        n1 += 1
                        if active ~= session or not session.alive then
                                return -- ya limpiado (cancelWingbeat)
                        end
                        if not character.Parent or humanoid.Health < startHealth or isFrozen() then
                                session.cancel = true
                        end
                        if session.cancel or confirmFlag or n1 >= AIM_MAX_FRAMES
                                or os.clock() - aimStartedAt >= AIM_MAX_TIME then
                                break
                        end
                        local viewport = camera.ViewportSize / 2
                        local ray = camera:ViewportPointToRay(viewport.X, viewport.Y, 0)
                        direction = ray.Direction
                        -- [S58] cuanto mira la camara hacia ARRIBA (antes de recortar
                        -- la punteria al suelo): es lo que multiplica el impulso
                        session.upAim = math.clamp(direction.Y, 0, 1)
                        if direction.Y < 0 then
                                direction = Vector3.new(direction.X, 0.2, direction.Z)
                        end
                        local flat = Vector3.new(direction.X, 0, direction.Z)
                        if flat.Magnitude > 0.05 then
                                -- (guardia: mirando recto arriba el original generaba NaN)
                                hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat)
                        end
                end
                if active ~= session or not session.alive then
                        return
                end
                if direction == nil then
                        -- la punteria acabo antes de calcular una direccion
                        session.cancel = true
                end

                stats:SetAttribute("canJump", true) -- [original] JumpPower = 60
                if session.cancel or not confirmFlag then
                        if not session.serverEnded then
                                abilityRemote:FireServer("danteWingbeatJump", false, "Cancel")
                        end
                        cleanup(session)
                        return
                end

                task.wait()
                abilityRemote:FireServer("danteWingbeatJump", true, nil)
                -- [original] el servidor espera 0.2 s desde el mensaje del salto
                -- antes de activar los hitbox
                local hitScanStart = os.clock() + HIT_DELAY
                session.phase = "leap"
                setAnimTag("lanzar")
                task.delay(LEAP_ANIM_MAX, function()
                        local rig = getRig()
                        if active == session and rig and rig:HasTag(ANIM_TAGS.lanzar) then
                                setAnimTag(nil) -- original: v2:Stop() a los 5 s
                        end
                end)

                -- [original] BodyVelocity = Direccion * 80 + (0,20,0)
                -- [S58] IMPULSO DE CAMARA: cuanto mas mira la camara hacia arriba,
                -- mayor es el empuje (x1 mirando al horizonte, x1.5 mirando al cenit)
                local bv = Instance.new("BodyVelocity")
                bv.Name = "wingbeatVelocity"
                bv.MaxForce = BODY_MAX_FORCE
                bv.Parent = hrp
                session.bv = bv
                local upAim = session.upAim or 0
                local impulseBoost = 1 + CAMERA_IMPULSE_BOOST * upAim
                session.impulseBoost = impulseBoost
                bv.Velocity = direction * (LEAP_SPEED * impulseBoost) + Vector3.new(0, LEAP_UP * impulseBoost, 0)
                local flat = Vector3.new(direction.X, 0, direction.Z)
                if flat.Magnitude > 0.05 then
                        hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat)
                end
                print(string.format("[DANTE-ABILITIES] Wingbeat %s: despegue (impulso x%.2f, camara %.0f%% hacia arriba).",
                        BUILD, impulseBoost, upAim * 100))

                -- [original] task.wait(0.1) justo despues de MightAswellJump:FireServer(true):
                -- el bucle de vuelo (velocidad -15 por vuelta + rayo al suelo) no
                -- empieza hasta 0.1 s despues del salto. Es lo que deja al cuerpo
                -- subir ~2 studs con el +20 inicial ANTES del primer recorte.
                -- [S54 · FIX 3] sin esta espera el primer -15 ocurre todavia en el
                -- suelo y el vuelo entero muere en ~0.07 s ("acaba muy rapido").
                task.wait(LAUNCH_HOLD)
                if active ~= session or not session.alive then
                        return -- cancelado por el framework o cortado mientras arrancaba
                end

                -- [original] raycast al suelo que ignora a los personajes
                local rayParams = RaycastParams.new()
                rayParams.FilterType = Enum.RaycastFilterType.Exclude
                local exclude = { character }
                for _, plr in ipairs(Players:GetPlayers()) do
                        if plr.Character then table.insert(exclude, plr.Character) end
                end
                for _, decoy in ipairs(CollectionService:GetTagged("decoy")) do
                        table.insert(exclude, decoy)
                end
                rayParams.FilterDescendantsInstances = exclude

                -- [S58] VIGILANCIA DE MURO: el BodyVelocity pide una velocidad
                -- horizontal constante; contra un muro esa orden se convierte en
                -- una fuerza de hasta 50000 que aprieta a Dante contra la pared
                -- y la friccion lo sostiene (se queda "pegado" y baja lentisimo).
                -- Solucion: detectar el muro y dejar de empujar en horizontal; la
                -- velocidad vertical sigue decayendo y cae por gravedad.
                session.wallArmedAt = os.clock() + WALL_ARM_DELAY
                local wallTicks = 0
                local function wallAhead()
                        local commanded = Vector3.new(bv.Velocity.X, 0, bv.Velocity.Z)
                        if commanded.Magnitude < 5 then
                                return false
                        end
                        local unit = commanded.Unit
                        if Workspace:Raycast(hrp.Position, unit * WALL_RAY_LENGTH, rayParams) then
                                return true
                        end
                        local actual = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z)
                        return actual:Dot(unit) < commanded.Magnitude * WALL_SPEED_RATIO
                end
                local function cutHorizontalPush()
                        if session.wallHit then
                                return
                        end
                        session.wallHit = true
                        bv.MaxForce = Vector3.new(0, BODY_MAX_FORCE.Y, 0)
                        bv.Velocity = Vector3.new(0, bv.Velocity.Y, 0)
                        print("[DANTE-ABILITIES] " .. BUILD .. ": Wingbeat contra un muro -> sin empuje horizontal, caida por gravedad.")
                end

                -- [original] bucle de vuelo
                local lastFloor = false
                local rayHit = false
                local floorCount = 0
                while true do
                        if active ~= session or not session.alive then
                                return
                        end
                        bv.Velocity -= Vector3.new(0, GRAVITY_STEP, 0)
                        -- [S58] muro: rayo delante, o velocidad real muy por
                        -- debajo de la pedida, en WALL_CONFIRM_TICKS vueltas seguidas
                        if os.clock() >= (session.wallArmedAt or 0) and not session.wallHit and wallAhead() then
                                wallTicks += 1
                                if wallTicks >= WALL_CONFIRM_TICKS then
                                        cutHorizontalPush()
                                end
                        else
                                wallTicks = 0
                        end
                        -- golpe: puede rebotar y abrir la gracia EN ESTA misma vuelta
                        -- (por eso va antes del rayo al suelo)
                        if not session.hitDone and os.clock() >= hitScanStart then
                                reportHits(session, os.clock())
                        end
                        local inGrace = os.clock() < session.graceUntil
                        local done = false
                        if not inGrace then
                                -- [S57] largo del rayo = centro del HRP -> pies (mitad del
                                -- root + HipHeight). Antes era 1 + HipHeight porque el
                                -- root media 2.0; con el root acortado de S57 la formula
                                -- vieja pasaria 0.5 studs por debajo de los pies y
                                -- cortaria el vuelo antes de tocar suelo.
                                if Workspace:Raycast(hrp.Position, Vector3.new(0, -((hrp.Size.Y * 0.5) + humanoid.HipHeight), 0), rayParams) then
                                        rayHit = true -- (bandera pegajosa, como en el dump)
                                end
                                local floorNow = lastFloor
                                if humanoid.FloorMaterial ~= Enum.Material.Air then
                                        floorNow = true
                                end
                                if floorNow then
                                        floorCount += 1
                                end
                                lastFloor = floorNow
                                done = rayHit or floorCount >= GROUND_FRAMES
                        end
                        task.wait(LOOP_WAIT)
                        if not done then
                                continue
                        end
                        break
                end
                if active ~= session or not session.alive then
                        return
                end

                -- [original] fin del vuelo: AutoRotate, parar el salto, quitar el
                -- BodyVelocity, FireServer(false) y parar WingbeatHit
                humanoid.AutoRotate = true
                bv:Destroy()
                session.bv = nil
                setAnimTag(nil) -- [S58] la pose de golpe termina al tocar el suelo
                if not session.serverEnded then
                        abilityRemote:FireServer("danteWingbeatLand")
                end
                task.wait()
                cleanup(session)
        end

        wingbeat.wingbeat = function(inputState)
                if inputState ~= Enum.UserInputState.Begin then return end
                if active then return end
                if shortcuts.checkForCooldowns(cooldownsFolder, COOLDOWN_NAME) then return end
                shortcuts.secureLocalCooldowns(cooldownsFolder, COOLDOWN_NAME)
                wingbeat.callWingbeat()
        end

        wingbeat.callWingbeat = function()
                local session = {
                        alive = true,
                        phase = "aim",
                        bv = nil,
                        reported = {},
                        graceUntil = 0,
                        connections = {},
                        cleaned = false,
                        serverEnded = false,
                        cancel = false,
                        hitDone = false,           -- [S58] ya reboto / reporto un golpe
                        hitAnim = false,           -- [S58] tag de golpe puesta (se quita al aterrizar)
                        wallHit = false,           -- [S58] el muro ya corto el empuje horizontal
                        wallArmedAt = 0,           -- [S58] desde cuando se juzga la velocidad real (muro)
                        upAim = 0,                 -- [S58] cuanto mira la camara hacia arriba
                        impulseBoost = 1,          -- [S58] multiplicador de despegue (camara)
                }
                active = session
                shared.wingbeatActive = true
                buttons.wingbeat[1]:SetAttribute("active", true)
                abilityRemote:FireServer("danteWingbeatStart")
                task.spawn(runWingbeat, session)
        end

        -- lo llama el framework del TD (setAbilityCooldowns) al quedar downed /
        -- dead / stunned / grabbed / escaped o si el boton se deshabilita
        wingbeat.cancelWingbeat = function()
                local session = active
                if not session then return end
                local phase = session.phase
                local serverEnded = session.serverEnded
                cleanup(session)
                if serverEnded then return end
                if phase == "aim" then
                        abilityRemote:FireServer("danteWingbeatJump", false, "Cancel")
                elseif phase == "leap" then
                        abilityRemote:FireServer("danteWingbeatLand")
                end
        end

        -- diagnostico para el panel F8 (por si se quiere leer el estado)
        wingbeat.getPhase = function()
                return active and active.phase or nil
        end

        -- [S58] diagnostico: multiplicador del ultimo despegue (impulso de camara)
        wingbeat.getLastImpulseBoost = function()
                return active and active.impulseBoost or nil
        end
end

return wingbeat
