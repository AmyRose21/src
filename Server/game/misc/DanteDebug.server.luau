-- ============================================================================
-- [DANTE PARTE 1 - DEBUG DE MOVIMIENTO] DanteDebug (SERVIDOR)
-- ============================================================================
-- Espejo del SERVIDOR del monitor de Dante: lo que el servidor (y los demas
-- jugadores) ven de Dante. Detecta defases cliente/servidor y protege el rig.
--
-- Vigila por cada personaje con tag "dante":
--   1. Posicion/velocidad del servidor (1 Hz): atascos con input activo,
--      velocidades fuera de rango (walk 16 / run 30 + tolerancia)
--   2. JumpPower/WalkSpeed a 0 sin stun/downed/dead (bug "camina pero no
--      salta") desde la perspectiva del servidor
--   3. Colisiones del rig re-activadas: REVERTIDAS por el servidor + alerta
--      con el nombre de la parte (revela QUE sistema las re-activa)
--   4. Encogidos de tamaño (firma del parche anti-R15) y abduccion a RigBuffer
--   5. Estado del Humanoid del rig (debe permanecer Physics)
--   6. [S41] FORMULA cuerpo/proxy: log al enganchar (rig Hip + root/2
--      = pies; proxy Hip = pies - root/2) + veredicto, guardian del Hip
--      del CUERPO (CUERPO ALTERADO) y del Hip del proxy (HIP PROXY
--      DESVIADO). El Hip del proxy es la fisica invisible del avatar y
--      NO tiene que coincidir con el 2.2 del cuerpo de Dante.
--   7. [S42] LEGS TD: avisa si faltan leg1/leg2 (sin ellas el flujo del
--      cliente se cuelga en playerSounds y Dante no corre).
--   8. [S42] GUARDIAN servidor de stats: autocura walkingSpeed/runningSpeed
--      rotos (walk<10 -> 16, run<20 -> 30) y canRun/canMove/canJump sin
--      inicializar. Espejo del sanitizador general pero con los valores de
--      la spec de Dante (16/30) y solo si NO esta congelado.
--   9. [S42] RIG_STATE: salir de Physics al saltar (Jumping/Freefall/Landed/...)
--      es NORMAL (confirmado por el dueno); solo se alertan estados raros.
--  10. [S43] JUMP-GUARDIAN: el servidor del juego (stunning.luau) pone
--      JumpPower=0 al aturdir y NUNCA lo restaura (la devolucion es del
--      CLIENTE del juego, leyendo stats.jumpPower al terminar el stun; si
--      ese flujo esta roto/colgado, el salto muere para siempre = bug
--      "jump_blocked"). Aqui se devuelve del lado servidor: stats.jumpPower
--      normalizado (60) + JumpPower del proxy restaurado si esta a 0 sin
--      stun/downed/dead/grab/trophy/super.
--
-- Salida: consola del servidor con prefijo [DANTE-DEBUG-SV].
-- Apagar: workspace:SetAttribute("DanteDebug", false)
-- ============================================================================

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local PREFIX = "[DANTE-DEBUG-SV]"

-- [S75 · THE KIT] El monitor tambien sigue a The Kit: misma arquitectura proxy-rig
-- que Dante (tag "thekit", hijo "TheKitRig", atributos con prefijo "TheKit").
-- Todo lo que abajo dice "Dante" vale para los dos; los textos nombran al personaje.
local MONITORED_TAGS = { "dante", "thekit" }
local function isMonitoredCharacter(character)
        return character:HasTag("dante") or character:HasTag("thekit")
end
local function kitAttr(character, name) -- "DanteXxx" -> DanteXxx (Dante) o TheKitXxx (The Kit)
        local value = character:GetAttribute(name)
        if value == nil and character:HasTag("thekit") then
                value = character:GetAttribute("TheKit" .. name:sub(6))
        end
        return value
end
local function findMonitoredRig(character)
        return character:FindFirstChild("DanteRig") or character:FindFirstChild("TheKitRig")
end
local function monitoredName(character)
        return character:HasTag("thekit") and "THE KIT" or "DANTE"
end

-- [S73 · DEPURACION APAGADA] La duena ya no necesita el monitor del servidor. El archivo se
-- conserva completo: para volver a encenderlo (avisos y sus guardianes automaticos de stats /
-- salto / colisiones del rig) cambia este false por true. Mientras este en false el script
-- termina aqui y no conecta nada.
local DEBUG_ACTIVO = true -- [S75] encendido de nuevo a peticion de la duena (era false desde S73)
if not DEBUG_ACTIVO then
        return
end

-- [S45] build visible para la validacion cruzada de instalacion: el debug
-- del cliente lee este atributo y avisa si hay archivos de Dante mezclados
-- o faltantes (con S43/S44 paso 3 veces: se reporto el bug "otra vez"
-- mientras el fix nuevo jamas llego a ejecutarse en Studio).
local SCRIPT_BUILD = "S75"
Workspace:SetAttribute("DanteDebugSvBuild", SCRIPT_BUILD)

local monitors = {}

local function isDebugEnabled()
        return Workspace:GetAttribute("DanteDebug") ~= false
end

local function log(message)
        if isDebugEnabled() then
                print(PREFIX .. " " .. message)
        end
end

local function alert(message)
        if isDebugEnabled() then
                warn(PREFIX .. " ⚠ " .. message)
        end
end

local function stopMonitor(character)
        local monitor = monitors[character]
        if not monitor then
                return
        end
        monitors[character] = nil
        for _, connection in ipairs(monitor.connections) do
                pcall(function()
                        connection:Disconnect()
                end)
        end
        monitor.alive = false
end

local function track(monitor, connection)
        table.insert(monitor.connections, connection)
end

local function startMonitor(character)
        local player = Players:GetPlayerFromCharacter(character)
        if not player then
                return
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not hrp then
                return
        end

        local monitor = { connections = {}, alive = true }
        monitors[character] = monitor

        -- [S45] validacion cruzada: si el morph del servidor es viejo,
        -- avisar (el morph publica DanteMorphsBuild desde S45).
        local morphsBuild = Workspace:GetAttribute("DanteMorphsBuild")
        -- [S54] como el debug del cliente: el morph es valido desde S45 hacia
        -- arriba (S46-S51 no tocaron la fisica; S54 solo anade la validacion
        -- de la Hurtbox). Se alerta solo si es MAS VIEJO o no reporta build.
        local morphsNum = tonumber(string.match(tostring(morphsBuild or ""), "S(%d+)"))
        if morphsNum == nil or morphsNum < 45 then
                alert("INSTALACION INCOMPLETA (servidor): DanteDebug " .. SCRIPT_BUILD .. " pero morphs=" .. tostring(morphsBuild) .. " (nil = archivo viejo sin reemplazar). Reemplaza Server/game/morphs.server.luau por el del zip S54 (minimo S45).")
        end

        log(
                player.Name
                .. " es " .. monitoredName(character) .. ". Monitor servidor "
                .. SCRIPT_BUILD
                .. " activo (baseline Hip="
                .. tostring(kitAttr(character, "DanteBaselineHip"))
                .. ", pies=" .. tostring(kitAttr(character, "DanteFeetOffset"))
                .. " studs del HRP, cuerpo rig Hip=" .. tostring(kitAttr(character, "DanteRigHipSpec"))
                .. ")."
        )

        -- ---------------------------------------------------------------- rig --
        local function watchRigParts()
                local rig = findMonitoredRig(character)
                if not rig then
                        alert(player.Name .. ": personaje " .. monitoredName(character) .. " SIN hijo DanteRig / TheKitRig (el morph no adjunto el rig).")
                        return
                end

                -- [S41] FORMULA COMPLETA desde el servidor: explica el Hip del proxy
                -- (fisica invisible) frente al Hip del CUERPO de Dante (el 2.2 del
                -- rig). rig Hip + root/2 = pies; proxy Hip = pies - proxyRoot/2 (R15)
                -- o pies - 1.0 (R6: base del Torso).
                local dRoot = rig:FindFirstChild("HumanoidRootPart")
                local dHum = rig:FindFirstChildOfClass("Humanoid")
                local pRoot = character:FindFirstChild("HumanoidRootPart")
                if dRoot and dRoot:IsA("BasePart") and dHum and pRoot then
                        local rigHip = dHum.HipHeight
                        local feetOffset = rigHip + dRoot.Size.Y * 0.5
                        local expectedProxyHip
                        if humanoid.RigType == Enum.HumanoidRigType.R15 then
                                expectedProxyHip = feetOffset - pRoot.Size.Y * 0.5
                        else
                                expectedProxyHip = feetOffset - 1.0
                        end
                        local ok = math.abs(humanoid.HipHeight - expectedProxyHip) <= 0.05
                        log(string.format(
                                "%s: FORMULA cuerpo rig Hip %.3f + root %.2f/2 = PIES %.3f | proxy %s root %.2f -> Hip %.3f (esperado %.3f) -> %s. El Hip del proxy es la fisica invisible; el CUERPO de Dante es %.3f.",
                                player.Name,
                                rigHip,
                                dRoot.Size.Y,
                                feetOffset,
                                tostring(humanoid.RigType),
                                pRoot.Size.Y,
                                humanoid.HipHeight,
                                expectedProxyHip,
                                ok and "CORRECTO (pies al piso)" or "DEFASE (flota o se hunde)",
                                rigHip
                        ))
                        if not ok then
                                alert(string.format(
                                        "%s: DEFASE GROUNDING en el servidor: proxy Hip %.3f pero los pies del rig piden %.3f.",
                                        player.Name,
                                        humanoid.HipHeight,
                                        expectedProxyHip
                                ))
                        end
                end

                -- [S41] Guardian del CUERPO: el Hip del rig (spec guardada por el
                -- morph en DanteRigHipSpec, p.ej. 2.2) no debe moverse JAMAS.
                local specHip = kitAttr(character, "DanteRigHipSpec") or (dHum and dHum.HipHeight) or nil
                if dHum and specHip then
                        track(monitor, dHum:GetPropertyChangedSignal("HipHeight"):Connect(function()
                                local h = dHum.HipHeight
                                if math.abs(h - specHip) > 0.05 and monitor.alive then
                                        alert(string.format(
                                                "%s: CUERPO ALTERADO en el servidor: Hip del rig %.3f (deberia ser %.3f).",
                                                player.Name,
                                                h,
                                                specHip
                                        ))
                                end
                        end))
                end

                for _, part in ipairs(rig:GetDescendants()) do
                        if part:IsA("BasePart") then
                                -- colision re-activada: revertir + alertar (la guardia del morph es por
                                -- parte; esta es el espejo del servidor con nombre y contexto)
                                track(monitor, part:GetPropertyChangedSignal("CanCollide"):Connect(function()
                                        if part.CanCollide and part.Parent and monitor.alive then
                                                alert(
                                                        player.Name
                                                        .. ": colision re-activada en "
                                                        .. part:GetFullName()
                                                        .. " - revertida por el servidor (guardia anti-cuna)."
                                                )
                                                part.CanCollide = false
                                        end
                                end))
                                -- encogido de tamaño: firma del parche anti-R15
                                track(monitor, part:GetPropertyChangedSignal("Size"):Connect(function()
                                        if part.Size.Magnitude < 0.35 and monitor.alive then
                                                alert(
                                                        player.Name
                                                        .. ": parte '"
                                                        .. part.Name
                                                        .. "' reducida a "
                                                        .. tostring(part.Size)
                                                        .. " (firma del parche anti-R15)."
                                                )
                                        end
                                end))
                                -- transparencia forzada (solo log: hay efectos legitimos)
                                track(monitor, part:GetPropertyChangedSignal("Transparency"):Connect(function()
                                        if part.Transparency >= 0.9 and part.Name ~= "Hurtbox" and monitor.alive then
                                                log(player.Name .. ": parte '" .. part.Name .. "' ahora es invisible.")
                                        end
                                end))
                        end
                end

                -- abduccion a RigBuffer (parche anti-R15 golpeando)
                track(monitor, rig.AncestryChanged:Connect(function()
                        local rigBuffer = character:FindFirstChild("RigBuffer")
                        if rigBuffer and rig:IsDescendantOf(rigBuffer) and monitor.alive then
                                alert(player.Name .. ": rig movido a RigBuffer (parche anti-R15 golpeando).")
                        end
                end))

                -- el Humanoid del rig debe permanecer en Physics...
                -- [S42] ...salvo al SALTAR: Jumping/Freefall/Landed/Running/etc
                -- son transiciones normales del titere (el dueno confirmo que el
                -- "salio de psi" era por saltar). Solo se alerta lo raro.
                local RIG_STATES_NORMALES = {
                        [Enum.HumanoidStateType.Physics] = true,
                        [Enum.HumanoidStateType.Jumping] = true,
                        [Enum.HumanoidStateType.Freefall] = true,
                        [Enum.HumanoidStateType.Landed] = true,
                        [Enum.HumanoidStateType.Running] = true,
                        [Enum.HumanoidStateType.RunningNoPhysics] = true,
                        [Enum.HumanoidStateType.StrafingNoPhysics] = true,
                        [Enum.HumanoidStateType.Climbing] = true,
                        [Enum.HumanoidStateType.GettingUp] = true,
                }
                local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
                if rigHumanoid then
                        track(monitor, rigHumanoid.StateChanged:Connect(function(_, newState)
                                if not RIG_STATES_NORMALES[newState] and monitor.alive then
                                        alert(player.Name .. ": estado INESPERADO del rig (no es salto/suelo): " .. tostring(newState))
                                end
                        end))
                end

                -- [S42] LEGS TD: sin leg1/leg2 el flujo "morphed" del cliente se
                -- cuelga en playerSounds (WaitForChild) y Dante se queda sin sprint.
                if not character:FindFirstChild("leg1") or not character:FindFirstChild("leg2") then
                        alert(player.Name .. ": FALTAN las legs de compatibilidad TD (leg1/leg2): el flujo del cliente se colgara en playerSounds (sin correr). Actualizar morphs.server.luau a S42.")
                end
        end
        watchRigParts()

        -- ------------------------------------------------- humanoide del proxy --
        -- JumpPower/WalkSpeed a 0 sin causa legitima (perspectiva servidor)
        local function isFrozen()
                return character:HasTag("downed")
                        or character:HasTag("stunned")
                        or character:HasTag("dead")
                        or character:HasTag("grabbed")
                        or character:HasTag("trophyGrabbed")
                        or character:HasTag("ragdolled")
                        or character:FindFirstChild("stunned") ~= nil
                        or humanoid.Health <= 0
        end

        track(monitor, humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
                if humanoid.JumpPower <= 0 and not isFrozen() and monitor.alive
                        and character:GetAttribute("IsSuperForm") ~= true and not character:HasTag("Super") then
                        alert(player.Name .. ": JumpPower=0 SIN stun/downed/dead (bug 'camina pero no salta'). El JUMP-GUARDIAN lo devolvera en <=2s.")
                end
        end))

        -- [S44] modo de salto del proxy: UseJumpPower=false hace que el engine
        -- ignore el JumpPower (modo JumpHeight) y el salto muere con estado
        -- Jumping y velY -0.0. Se loguea la config inicial y se vigila.
        print(string.format(
                "[DANTE-DEBUG-SV] %s: salto del proxy al enlazar: JumpPower %.1f, UseJumpPower %s, JumpHeight %.2f, WalkSpeed %.1f.",
                player.Name,
                humanoid.JumpPower,
                tostring(humanoid.UseJumpPower),
                humanoid.JumpHeight,
                humanoid.WalkSpeed
        ))
        track(monitor, humanoid:GetPropertyChangedSignal("UseJumpPower"):Connect(function()
                if humanoid.UseJumpPower ~= true and monitor.alive and humanoid.Health > 0 then
                        humanoid.UseJumpPower = true
                        alert(player.Name .. ": USEJUMPPOWER HIJACK -> false (el JumpPower quedaria ignorado por el engine) -> restaurado a true.")
                end
        end))

        track(monitor, humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
                if humanoid.WalkSpeed == 0 and not isFrozen() and monitor.alive then
                        alert(player.Name .. ": WalkSpeed=0 SIN stun/downed/dead (movimiento bloqueado).")
                end
        end))

        -- [S41] Hip del PROXY (avatar invisible con la fisica): desvio frente al
        -- baseline que calculo el morph (DanteBaselineHip). NO confundir con el
        -- Hip del CUERPO de Dante (2.2): ese se vigila en watchRigParts.
        track(monitor, humanoid:GetPropertyChangedSignal("HipHeight"):Connect(function()
                local base = kitAttr(character, "DanteBaselineHip")
                if base and math.abs(humanoid.HipHeight - base) > 0.05 and monitor.alive then
                        alert(string.format(
                                "%s: HIP PROXY DESVIADO en el servidor: %.3f (baseline %.3f).",
                                player.Name,
                                humanoid.HipHeight,
                                base
                        ))
                end
        end))

        track(monitor, humanoid.StateChanged:Connect(function(_, newState)
                if newState == Enum.HumanoidStateType.Dead and monitor.alive then
                        log(player.Name .. " (" .. monitoredName(character) .. ") murio en el servidor.")
                end
        end))

        -- --------------------------------------------------- muestreo 1 Hz -----
        local guardianTicks = 0
        task.spawn(function()
                while monitor.alive and character.Parent and humanoid.Parent and hrp.Parent do
                        task.wait(1)
                        if not (monitor.alive and character.Parent) then
                                break
                        end

                        -- [S42] GUARDIAN servidor de stats (cada 2s): espejo del
                        -- sanitizador general con los valores de la spec de Dante.
                        -- Si el flujo del cliente esta colgado, nadie corrige los
                        -- valores rotos (el 1.3 heredado): se corrigen aqui.
                        guardianTicks += 1
                        if guardianTicks % 2 == 0 and not isFrozen() then
                                local playerGui = player:FindFirstChild("PlayerGui")
                                local statsGui = playerGui and playerGui:FindFirstChild("stats")
                                if statsGui then
                                        local w = statsGui:GetAttribute("walkingSpeed")
                                        if typeof(w) == "number" and w > 0 and w < 10 then
                                                statsGui:SetAttribute("walkingSpeed", 16)
                                                alert(string.format("%s: stats roto autocurado en servidor: walkingSpeed %.2f -> 16 (resto de ronda anterior).", player.Name, w))
                                        elseif typeof(w) ~= "number" then
                                                statsGui:SetAttribute("walkingSpeed", 16)
                                        end
                                        local r = statsGui:GetAttribute("runningSpeed")
                                        if typeof(r) == "number" and r > 0 and r < 20 then
                                                statsGui:SetAttribute("runningSpeed", 30)
                                                alert(string.format("%s: stats roto autocurado en servidor: runningSpeed %.2f -> 30.", player.Name, r))
                                        elseif typeof(r) ~= "number" then
                                                statsGui:SetAttribute("runningSpeed", 30)
                                        end
                                        if statsGui:GetAttribute("canRun") == nil then
                                                statsGui:SetAttribute("canRun", true)
                                        end
                                        if statsGui:GetAttribute("canMove") == nil then
                                                statsGui:SetAttribute("canMove", true)
                                        end
                                        if statsGui:GetAttribute("canJump") == nil then
                                                statsGui:SetAttribute("canJump", true)
                                        end
                                        -- [S43] JUMP-GUARDIAN (1/2): stats.jumpPower es lo que lee el
                                        -- restaurador del CLIENTE del juego (movement.luau: al terminar
                                        -- un stun hace JumpPower = stats.jumpPower). Si el atributo no
                                        -- existe, ese restore falla y el salto queda en 0 para siempre.
                                        local j = statsGui:GetAttribute("jumpPower")
                                        if typeof(j) ~= "number" or j <= 0 then
                                                j = 60
                                                statsGui:SetAttribute("jumpPower", j)
                                                alert(string.format("%s: stats.jumpPower faltante/roto -> %d (el restaurador del cliente del juego lo necesita para devolver el salto tras un stun).", player.Name, j))
                                        end
                                        -- [S43] JUMP-GUARDIAN (2/2): el stun del servidor (stunning.luau)
                                        -- pone JumpPower=0 y NO lo devuelve nunca del lado servidor.
                                        -- Si el cliente del juego tampoco (flujo roto), se devuelve aqui.
                                        -- Se respeta: stun (tag/BoolValue), downed/dead/grab/trophy,
                                        -- canJump=false del propio juego y la cutscene de SuperForm.
                                        if humanoid.JumpPower <= 0
                                                and character:GetAttribute("IsSuperForm") ~= true
                                                and not character:HasTag("Super")
                                                and statsGui:GetAttribute("canJump") ~= false then
                                                humanoid.UseJumpPower = true
                                                humanoid.JumpPower = j
                                                alert(string.format("%s: JUMP-GUARDIAN: JumpPower 0 -> %d (stun del servidor no restaurado por el cliente del juego; salto devuelto del lado servidor).", player.Name, j))
                                        end
                                        if humanoid.WalkSpeed > 0 and humanoid.WalkSpeed < 10 then
                                                humanoid.WalkSpeed = 16
                                                alert(string.format("%s: WalkSpeed del proxy %.1f -> 16 (autocurado en servidor).", player.Name, humanoid.WalkSpeed))
                                        end
                                end
                        end

                        local vel = hrp.AssemblyLinearVelocity
                        local hSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
                        local moving = humanoid.MoveDirection.Magnitude > 0.1

                        if moving and hSpeed < 1 and not isFrozen() then
                                alert(
                                        player.Name
                                        .. ": ATASCADO en el servidor (input activo, velocidad "
                                        .. string.format("%.2f", hSpeed)
                                        .. ", estado " .. tostring(humanoid:GetState())
                                        .. ", suelo " .. tostring(humanoid.FloorMaterial) .. ")."
                                )
                        elseif hSpeed > 45 then
                                log(player.Name .. ": velocidad servidor alta: " .. string.format("%.1f", hSpeed))
                        end
                end
        end)

        -- ---------------------------------------------------------- limpieza ---
        track(monitor, character.AncestryChanged:Connect(function()
                if not character.Parent then
                        stopMonitor(character)
                end
        end))
        track(monitor, humanoid.Died:Connect(function()
                stopMonitor(character)
        end))
end

-- --------------------------------------------------------------- enganche --
for _, tagName in ipairs(MONITORED_TAGS) do
        CollectionService:GetInstanceAddedSignal(tagName):Connect(function(character)
                if character:IsA("Model") then
                        -- el morph termina de configurar todo de forma sincrona; 0.2s de margen
                        task.wait(0.2)
                        -- (si en ese margen el tag ya se fue, p.ej. por un respawn, no se vigila)
                        if isMonitoredCharacter(character) then
                                startMonitor(character)
                        end
                end
        end)

        CollectionService:GetInstanceRemovedSignal(tagName):Connect(function(character)
                stopMonitor(character)
        end)
end

Players.PlayerRemoving:Connect(function(player)
        local character = player.Character
        if character then
                stopMonitor(character)
        end
end)

print("[DANTE-DEBUG-SV] Monitor de movimiento de Dante y The Kit (servidor S75) cargado. Apagar logs/avisos: workspace:SetAttribute('DanteDebug', false). S45: BUILD VISIBLE + validacion cruzada de instalacion (DanteMorphsBuild/DanteDebugSvBuild; desde S54 el morph es valido de S45 en adelante). S54: la Hurtbox del rig pasa a ser la 'collision' del TD (hitbox valida, ver morphs). S44: config de salto (UseJumpPower/JumpHeight) logueada y vigilada; el pin del salto (Humanoid del rig en Running) se neutraliza en el CLIENTE (DanteMovementDebug) y en el morph. El GUARDIAN de stats (S42) y el JUMP-GUARDIAN (S43) siguen activos aunque el debug este apagado.")
