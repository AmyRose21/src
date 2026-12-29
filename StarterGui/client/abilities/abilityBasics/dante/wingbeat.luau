--[[
    📖 DICCIONARIO NIVEL 4: WINGBEAT (Q) — SESION 54 · DANTE PARTE 2
    Port de StarterGui/CharacterMovesets/Users/Dante/Wingbeat/init.luau (dump
    PursuitCore nucleo.rar). El original corre en dos lados (Function con
    runservice): aqui la parte del CLIENTE del original es este archivo y la
    del SERVIDOR es Server/game/abilities/dante.luau; hablan por el remote
    "abilities" (el original usaba el remote propio MightAswellJump).

    FLUJO (mismos tiempos/valores que el dump):
      1. Pulsar Q -> "danteWingbeatStart". PUNTERIA: animacion WingbeatPrepare,
         sin saltar (JumpPower 0 -> stats.canJump=false del TD), sin correr,
         el cuerpo gira cada frame hacia el centro de la camara (si mira al
         suelo, Direccion.Y = 0.2). Dura hasta: clic/R2/tap (confirmar), 666
         frames (~2.8 s), recibir daño o quedar aturdido (cancelar).
      2. Cancelado -> "danteWingbeatJump"(false, "Cancel") (cd 10 en servidor).
         Confirmado -> "danteWingbeatJump"(true): animacion WingbeatLeap (max
         5 s), BodyVelocity = Direccion*80 + (0,20,0), MaxForce 50000,
         AutoRotate off y mirando a la direccion, y 0.1 s de espera ANTES del
         bucle (el cuerpo despega con el +20 intacto).
      3. VUELO: cada 0.05 s la velocidad baja 15 en Y; termina si el rayo al
         suelo (1 + HipHeight, sin contar personajes) toca, o si el suelo del
         Humanoid se mantiene 15 vueltas; tras un golpe hay 0.5 s de gracia
         (rebote). Desde 0.2 s del salto escanea la caja 7.5x7x7.5 @(0,-0.5,0)
         y reporta la victima ("danteWingbeatHit") -> el servidor valida, aturde
         y contesta "danteWingbeatHit"(pos) -> rebote: velocidad*0.5 horizontal
         + 100 arriba y mirando a la victima (+ WingbeatHit si esta en el aire).
      4. Aterrizar -> "danteWingbeatLand". Todo se corta con cancelWingbeat
         (lo llama el framework del TD al quedar downed/dead/stunned/grabbed)
         o con "danteWingbeatEnd" del servidor.

    DICCIONARIO PursuitCore -> TD:
      Humanoid / HumanoidRootPart  -> los del PROXY invisible (la fisica); las
                                      animaciones van al rig visible por el
                                      atributo DanteAnimOverride (lo lee DanteAnimator)
      Humanoid.JumpPower = 0 / 60  -> stats.canJump false / true (default.luau
                                      del TD desactiva el estado Jumping)
      Stats.Sprinting=false        -> stats.canRun=false + isRunning=false
      Character.Stats.StunTime > 0 -> tag "stunned" del TD
      Stats.Cooldowns.Wingbeat      -> "danteWingbeatCooldown"
      Hurtbox del LocalHitbox       -> parte "collision"/"blockHitbox" del TD
      workspace.Players (raycast)   -> todos los personajes (jugadores + señuelos)
]]

local v0 = {}

-- constantes del dump
local AIM_MAX_FRAMES = 666
local AIM_FRAME_WAIT = 0.004166666666666667
local CONFIRM_GRACE = 0.5         -- original: v5 (0.5 s sin aceptar clic)
local LEAP_SPEED = 80
local LEAP_UP = 20
local LEAP_ANIM_MAX = 5           -- original: el salto se corta a los 5 s
local LAUNCH_HOLD = 0.1           -- original: task.wait(0.1) entre el salto y el bucle de vuelo
local HIT_DELAY = 0.2             -- original: el servidor espera 0.2 s antes de los hitbox
local HITBOX_SIZE = Vector3.new(7.5, 7, 7.5)
local HITBOX_OFFSET = CFrame.new(0, -0.5, 0)
local GRAVITY_STEP = 15
local LOOP_WAIT = 0.05
local BOUNCE_UP = 100
local HIT_GRACE = 0.5
local GROUND_FRAMES = 15
local BODY_MAX_FORCE = Vector3.new(50000, 50000, 50000)
local REPEAT_DELAY = 0.3          -- vuelve a reportar una victima si el servidor no la valido
local COOLDOWN_NAME = "danteWingbeatCooldown"

v0.setWingbeat = function(buttons, shared, shortcuts, cooldownsFolder, abilityRemote, character, stats, humanoid, hrp, collectionService)
        local UserInputService = game:GetService("UserInputService")
        local Players = game:GetService("Players")
        local Workspace = game:GetService("Workspace")
        local CollectionService = game:GetService("CollectionService")
        local camera = Workspace.CurrentCamera

        local active = nil -- la sesion en curso (punteria o vuelo)

        -- animacion a cuerpo completo del rig visible (override del DanteAnimator)
        local function setOverride(name)
                local rig = character:FindFirstChild("DanteRig")
                if rig and rig:IsA("Model") then
                        rig:SetAttribute("DanteAnimOverride", name or nil)
                end
        end

        local function isFrozen()
                return character:HasTag("stunned") or character:HasTag("downed")
                        or character:HasTag("dead") or character:HasTag("grabbed")
        end

        local function restoreControls()
                stats:SetAttribute("canJump", true)  -- original: JumpPower = 60
                stats:SetAttribute("canRun", true)   -- original: Sprinting / CanSprintToggle = true
                if humanoid and humanoid.Parent then
                        humanoid.AutoRotate = true
                end
        end

        -- cierra la sesion y devuelve TODO a su sitio (idempotente)
        local function cleanup(session)
                if session.cleaned then return end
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
                setOverride(nil)
                buttons.wingbeat[1]:SetAttribute("active", false)
                shared.wingbeatActive = false
                restoreControls()
                if active == session then
                        active = nil
                end
        end

        -- [original] rebote al validar el golpe el servidor (FireClient del dump)
        local function onHitConfirm(session, victimPos)
                session.hitDone = true
                session.graceUntil = os.clock() + HIT_GRACE
                local state = humanoid:GetState()
                if state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping then
                        -- para el salto y reproduce WingbeatHit
                        session.hitAnim = true
                        setOverride("wingbeatHit")
                end
                local bv = session.bv
                if bv and bv.Parent then
                        bv.Velocity = bv.Velocity * Vector3.new(0.5, 0, 0.5) + Vector3.new(0, BOUNCE_UP, 0)
                end
                local flat = Vector3.new(victimPos.X - hrp.Position.X, 0, victimPos.Z - hrp.Position.Z)
                if flat.Magnitude > 0.05 then
                        hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat)
                end
        end

        -- caja 7.5x7x7.5 del original: reporta EXE/senuelo con su "collision"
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
                                                abilityRemote:FireServer("danteWingbeatHit", model)
                                        end
                                end
                        end
                end
        end

        local function runWingbeat(session)
                -- [servidor -> cliente] golpe validado / corte del servidor
                table.insert(session.connections, abilityRemote.OnClientEvent:Connect(function(action, a)
                        if action == "danteWingbeatHit" then
                                if active == session and session.phase == "leap" and typeof(a) == "Vector3" then
                                        onHitConfirm(session, a)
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

                -- [original] WingbeatPrepare + JumpPower 0 mientras apunta
                setOverride("wingbeatPrepare")
                stats:SetAttribute("canJump", false)
                stats:SetAttribute("canRun", false)
                stats:SetAttribute("isRunning", false)
                humanoid.AutoRotate = false -- la punteria manda la rotacion (CFrame cada frame)
                local startHealth = humanoid.Health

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
                        if session.cancel or confirmFlag or n1 >= AIM_MAX_FRAMES then
                                break
                        end
                        local viewport = camera.ViewportSize / 2
                        local ray = camera:ViewportPointToRay(viewport.X, viewport.Y, 0)
                        direction = ray.Direction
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
                setOverride("wingbeatLeap")
                task.delay(LEAP_ANIM_MAX, function()
                        local rig = character and character:FindFirstChild("DanteRig")
                        if active == session and rig and rig:GetAttribute("DanteAnimOverride") == "wingbeatLeap" then
                                setOverride(nil) -- original: v2:Stop() a los 5 s
                        end
                end)

                -- [original] BodyVelocity = Direccion * 80 + (0,20,0)
                local bv = Instance.new("BodyVelocity")
                bv.Name = "wingbeatVelocity"
                bv.MaxForce = BODY_MAX_FORCE
                bv.Parent = hrp
                session.bv = bv
                bv.Velocity = direction * LEAP_SPEED + Vector3.new(0, LEAP_UP, 0)
                local flat = Vector3.new(direction.X, 0, direction.Z)
                if flat.Magnitude > 0.05 then
                        hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat)
                end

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

                -- [original] bucle de vuelo
                local lastFloor = false
                local rayHit = false
                local floorCount = 0
                while true do
                        if active ~= session or not session.alive then
                                return
                        end
                        bv.Velocity -= Vector3.new(0, GRAVITY_STEP, 0)
                        local inGrace = os.clock() < session.graceUntil
                        local floorNow = lastFloor
                        local count = floorCount
                        local done
                        if not inGrace then
                                -- [S57] largo del rayo = centro del HRP -> pies (mitad del
                                -- root + HipHeight). Antes era 1 + HipHeight porque el
                                -- root media 2.0; con el root acortado de S57 la formula
                                -- vieja pasaria 0.5 studs por debajo de los pies y
                                -- cortaria el vuelo antes de tocar suelo.
                                if Workspace:Raycast(hrp.Position, Vector3.new(0, -((hrp.Size.Y * 0.5) + humanoid.HipHeight), 0), rayParams) then
                                        rayHit = true
                                        if session.hitAnim then
                                                -- original: v4:Stop() al tocar suelo
                                                session.hitAnim = false
                                                setOverride(nil)
                                        end
                                end
                                if humanoid.FloorMaterial ~= Enum.Material.Air then
                                        floorNow = true
                                end
                                done = rayHit
                                if floorNow then
                                        count = floorCount + 1
                                        if count >= GROUND_FRAMES then
                                                done = true
                                        end
                                end
                        else
                                done = rayHit
                        end
                        if not session.hitDone and os.clock() >= hitScanStart then
                                reportHits(session, os.clock())
                        end
                        task.wait(LOOP_WAIT)
                        if not done then
                                lastFloor = floorNow
                                floorCount = count
                                continue
                        end
                        if not inGrace then
                                break
                        end
                        floorCount = count
                        lastFloor = floorNow
                end
                if active ~= session or not session.alive then
                        return
                end

                -- [original] fin del vuelo: AutoRotate, parar el salto, quitar el
                -- BodyVelocity, FireServer(false) y parar WingbeatHit
                humanoid.AutoRotate = true
                bv:Destroy()
                session.bv = nil
                if not session.serverEnded then
                        abilityRemote:FireServer("danteWingbeatLand")
                end
                task.wait()
                cleanup(session)
        end

        v0.wingbeat = function(inputState)
                if inputState ~= Enum.UserInputState.Begin then return end
                if active then return end
                if shortcuts.checkForCooldowns(cooldownsFolder, COOLDOWN_NAME) then return end
                shortcuts.secureLocalCooldowns(cooldownsFolder, COOLDOWN_NAME)
                v0.callWingbeat()
        end

        v0.callWingbeat = function()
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
                }
                active = session
                shared.wingbeatActive = true
                buttons.wingbeat[1]:SetAttribute("active", true)
                abilityRemote:FireServer("danteWingbeatStart")
                task.spawn(runWingbeat, session)
        end

        -- lo llama el framework del TD (setAbilityCooldowns) al quedar downed /
        -- dead / stunned / grabbed / escaped o si el boton se deshabilita
        v0.cancelWingbeat = function()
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
        v0.getPhase = function()
                return active and active.phase or nil
        end
end

return v0
