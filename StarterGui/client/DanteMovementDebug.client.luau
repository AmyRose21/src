-- ============================================================================
-- [DANTE PARTE 1 - DEBUG DE MOVIMIENTO] DanteMovementDebug (CLIENTE) v3
-- ============================================================================
-- Monitor ESPECIAL de todo tipo de movimiento de Dante para cazar DEFASES
-- (desincronizaciones) y saber exactamente DONDE y CUANDO se genera el error.
--
-- v3 (S42) — fix del bug "no entra en estado de correr, camina lento":
--   * CAUSA RAIZ: el flujo "morphed" del TD (animator/init.luau) se COLGABA
--     en playerSounds.setPlayerSounds -> character:WaitForChild("leg1")
--     (partes que solo tienen los dummy TD). Al colgarse, NUNCA se ejecutaba
--     movement.setRunningMechanic (el cableado de LeftShift/L2/boton run)
--     ni los listeners de stats -> Dante no corria y caminaba a la
--     velocidad vieja de stats (1.3 heredado de slows de rondas pasadas).
--     El morph S42 ahora crea leg1/leg2 centinela (morphs.server.luau [8]).
--   * GUARDIAN de stats (siempre activo): autocura walkingSpeed/runningSpeed
--     rotos (< 10 / nil) y canRun/canMove/canJump sin inicializar.
--   * SPRINT DE RESPALDO: si tras 3s el flujo del TD sigue sin cablearse
--     (no existe el boton "run" del hud), se enlaza un sprint propio con la
--     MISMA logica del TD (hold o toggle segun runToggle; mismos guards de
--     canRun/canMove/isDowned/isDead/isStunned/Climbing). Es inocuo si el
--     flujo propio ya esta cableado (efectos idempotentes).
--   * RIG_STATE_HIJACK refinado: salir de Physics al SALTAR es normal
--     (Running/Jumping/Freefall/Landed/GettingUp/Climbing... = silencio);
--     solo se alertan estados de verdad raros (Seated/Ragdoll/Dead/...).
--   * Rig root robusto: busqueda profunda + PrimaryPart + reintento 10Hz
--     (arregla el "SIN RIG"/"root 0.00" del panel con rigs de raiz anidada).
--   * Panel: nuevas lineas "Flujo TD" (si el flujo del cliente esta cableado)
--     y "Stats" (walk/run/isRunning vivos).
--
-- v2 (S41): arreglos tras el reporte "dice 1.7 y el cuerpo de Dante es 2.2":
--   * El panel ahora muestra AMBOS valores por separado:
--       - "Hip proxy (fisica)": HipHeight del avatar invisible que lleva la
--       fisica (se calcula para dejar los pies de Dante en el piso; desde S57
--       el HRP del proxy lleva el alto del root del rig, asi que coincide con
--       el Hip del cuerpo: 2.2. Antes era 1.7 porque el root media 2.0).
--       - "Cuerpo (rig)": HipHeight del Humanoid del rig R15 de Dante (el
--       2.2 de la spec). Si alguien lo toca: alerta CUERPO ALTERADO.
--       - "Pies": la formula completa (rig Hip + root/2) para verificar.
--   * FIX RACE (bug real v1): el tag "dante" se añade ANTES de parentar el
--     rig, asi que el monitor v1 leia DanteRig=nil y mostraba "SIN RIG" y
--     "Anim: -" PARA SIEMPRE aunque el rig estuviera perfecto. Ahora el rig
--     se espera de forma asincrona (hasta 20s) y se enlaza al aparecer.
--   * FIX baseline: DanteBaselineHip se lee cuando de verdad existe (antes
--     se capturaba el valor PRE-morph del avatar y generaba alertas falsas).
--   * ATASCADO/JUMP_BLOCKED ahora clasifican la pendiente: >=60 grados es
--     PARED casi vertical (el engine bloquea caminar/saltar ahi, NO es bug
--     de Dante); <45 grados en suelo caminable si es un bug REAL (cuna).
--
-- Vigila (solo cuando el jugador local es Dante):
--   1. Estados del Humanoid del proxy (walk/run/sprint/jump/fall/climb/seated...)
--   2. WalkSpeed / JumpPower / HipHeight / PlatformStand con alertas si se
--      quedan a 0 o desvian SIN stun/downed/dead (bug "camina pero no salta")
--   3. EL RIG: soldadura (offset HRP proxy vs HRP rig), colisiones ON,
--      transparencias, encogidos de tamaño, abduccion a RigBuffer (firma del
--      parche anti-R15), estado del Humanoid del rig (debe ser Physics) y
--      HipHeight del CUERPO (debe mantenerse en el valor de la spec)
--   4. DEFASES: animacion vs movimiento real (DanteAnimState), atasco con
--      input activo (cuna en pendientes) con material del suelo + pendiente,
--      salto pedido sin velocidad vertical (JUMP_BLOCKED)
--   5. Atributos de stats del TD (walkingSpeed/runningSpeed/jumpPower/...)
--   6. [S42] Flujo TD (legs + boton run), guardián de stats y sprint de
--      respaldo si el flujo del juego sigue colgado
--   7. [S43] SALTO: autocura de JumpPower en cliente (el juego solo devuelve
--      el salto leyendo stats.jumpPower AL TERMINAR un stun, en el CLIENTE;
--      si ese flujo no corre, aqui se cura igual) + fila Salto en el panel
--      + raycast de pendiente EXCLUYENDO el propio cuerpo (el 75.7 fijo era
--      la cola/cuerpo del rig, no una pared del mapa)
--      la cola/cuerpo del rig, no una pared del mapa)
--   8. [S44] SALTO (fin del "camina pero no salta"): el Humanoid del RIG se
--      neutraliza EN EL CLIENTE (Physics + estados de apoyo desactivados):
--      su fuerza de mantenerse de pie pineaba el ensamblaje (proxy+rig
--      soldados) y mataba el salto del proxy con JumpPower 60 y velY -0.0.
--      Ademas: RESCATE fisico del impulso si el salto sigue bloqueado sin
--      causa legitima + JUMP_BLOCKED ampliado (UseJumpPower/JumpHeight/
--      estado del rig) + guardas del modo de salto (UseJumpPower=false =
--      JumpPower ignorado por el engine)--
-- Salida: consola con prefijo [DANTE-DEBUG] + panel HUD en pantalla (F8 lo
-- muestra/oculta). Apagar logs/avisos: workspace:SetAttribute("DanteDebug", false)
-- (el guardián de stats y el sprint de respaldo siguen funcionando: son el FIX).
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local PREFIX = "[DANTE-DEBUG]"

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

-- [S73 · DEPURACION APAGADA] La duena ya no necesita el monitor. El archivo se conserva
-- completo: para volver a encenderlo (panel F8, avisos y sus guardianes automaticos de
-- stats / salto / sprint de respaldo) cambia este false por true. Mientras este en false el
-- script termina aqui y no conecta nada.
local DEBUG_ACTIVO = true -- [S75] encendido de nuevo a peticion de la duena (era false desde S73)
if not DEBUG_ACTIVO then
	return
end

-- [S45] build visible: TODOS los archivos Dante reportan su version (panel,
-- banner de consola y atributos de workspace). Si tu consola o tu panel
-- dice otra cosa que "S45", el script instalado en Studio es una version
-- VIEJA y el fix del salto NO esta corriendo (S43 y S44 se reportaron
-- rotos mientras el script nuevo nunca llego a ejecutarse).
-- [S46] ANIMACIONES: este debug subio a S46 pero morphs y debug-servidor
-- siguen siendo validos desde S45 (no cambio nada de salto/movilidad).
-- La fila "Anim" ahora muestra el build del DanteAnimate del rig y avisa
-- si falta (pose T) o si es la version vieja S40 (no lee el dataStorage).
-- [S47] POSE T DEFINITIVA: el animador de Dante ahora es EXTERNO (StarterGui
-- > client > DanteAnimator): ya NO se pega nada dentro del rig. La fila
-- "Anim" muestra el build del animador que esta mandando (p.ej. "S50-ext"
-- = externo, "S46" = interno del rig) y avisa si NO hay ninguno.
-- [S49] CUERPO SIN COLISION EN CLIENTE: el servidor ya ponia CanCollide=false
-- a todas las partes del rig, pero el motor de Roblox puede volver a
-- activar la colision de las extremidades de un Humanoid EN EL CLIENTE (que
-- es quien simula el personaje). Hasta S47 aqui solo se AVISABA; ahora la
-- colision se desactiva en el acto en el cliente (aviso + barrido por
-- frame). Sintomas que perseguia: al caminar el cuerpo se desplazaba un
-- poco de lado a cada paso y en escalones se atrancaba con inclinaciones y
-- deslizamiento lento (los personajes normales de TD no lo hacen).
-- [S57] ESCALONES Y MOVIMIENTO RARO (video del 29-12): dos causas, dos fixes.
--   (1) El motor fuerza CanCollide=true CADA FRAME en Torso/Cabeza/HRP del
--       Humanoid del rig; el barrido de la S49 corria ANTES del paso de fisica
--       y el motor lo deshacia dentro del paso -> el cuerpo del lobo chocaba
--       con el mundo. Ahora morphs mete todo el rig (menos la hitbox) en el
--       grupo de colision "DanteBodyGhost", que no choca con nada: el grupo
--       manda sobre cualquier CanCollide. Aqui se VERIFICA el grupo; el
--       barrido por frame queda solo como respaldo si el grupo faltara.
--   (2) El HRP del proxy (lo unico que choca) tenia la base a 1.68 del piso:
--       el motor no deja caminar por encima de lo que pasa por debajo de esa
--       base, asi que todo escalon entre 1.68 y la cadera real (2.2) frenaba
--       a Dante ("como si las piernas no alcanzaran"). morphs S57 acorta el
--       HRP sin mover su centro: base en la cadera, HipHeight = 2.2.
--   Nuevo: diagnostico de ESCALON cuando esta atascado (altura real del
--   obstaculo delante, medida con rayos) y fila "Cuerpo colision" en el panel.
local SCRIPT_BUILD = "S75"

local connections = {}
local heartbeatConn = nil
local monitoredCharacter = nil
local panelVisible = true
local latest = {
        state = "-",
        speed = "-",
        target = "-",
        jump = "-",
        ground = "-",
        slope = "-",
        hip = "-",
        cuerpo = "-",
        pies = "-",
        rigOffset = "-",
        ghost = "-",
        anim = "-",
        stuck = "-",
        flujo = "-",
        statsLine = "-",
}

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

local function track(connection)
        table.insert(connections, connection)
        return connection
end

-- Clasificacion de pendiente para ATASCADO/JUMP_BLOCKED: separa bug real
-- (cuna en suelo caminable) del comportamiento normal del engine en paredes
-- casi verticales (>=60 grados NO se puede caminar ni saltar pegado a ellas).
local function classifySlope(slope: number): (string, string)
        if slope < 0 then
                return "?", ""
        end
        if slope >= 60 then
                return "PARED", " - PARED casi vertical: el engine BLOQUEA caminar/saltar aqui, NO es bug de Dante"
        elseif slope >= 45 then
                return "BORDE", " - limite caminable del engine (~45-60 grados)"
        end
        return "SUELO", " - SUELO CAMINABLE: BUG REAL (cuna), revisar"
end

-- [S57] ESCALON: alturas (studs sobre los pies) a las que se lanzan los rayos
-- horizontales cuando Dante esta atascado. La altura del escalon que lo frena
-- queda entre la mas alta que SI golpea y la mas baja que NO.
local OBSTACLE_HEIGHTS = { 0.2, 0.5, 0.8, 1.0, 1.2, 1.5, 1.75, 2.0, 2.2, 2.5, 3.0, 3.5, 4.0 }

-- ------------------------------------------------------------- panel HUD ---
local panelGui = nil
local panelLabels = {}
local fallbackGui = nil -- [S42] boton run de respaldo (movil) si el flujo TD colgado
local fallbackActionBound = false -- [S42] si el sprint de respaldo quedo enlazado

local function buildPanel()
        if panelGui then
                return
        end
        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        if not playerGui then
                return
        end

        panelGui = Instance.new("ScreenGui")
        panelGui.Name = "DanteDebugPanel"
        panelGui.ResetOnSpawn = false
        panelGui.IgnoreGuiInset = false
        panelGui.DisplayOrder = 50

        local frame = Instance.new("Frame")
        frame.Name = "Panel"
        frame.Size = UDim2.new(0, 270, 0, 324)
        frame.Position = UDim2.new(0, 10, 0, 120)
        frame.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
        frame.BackgroundTransparency = 0.25
        frame.BorderSizePixel = 0
        frame.Active = true
        frame.Draggable = true
        frame.Parent = panelGui

        local header = Instance.new("TextLabel")
        header.Name = "Header"
        header.Size = UDim2.new(1, 0, 0, 22)
        header.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        header.BorderSizePixel = 0
        header.Text = "DANTE · DEBUG MOVIMIENTO (F8) · " .. SCRIPT_BUILD
        header.TextColor3 = Color3.fromRGB(120, 220, 255)
        header.Font = Enum.Font.Code
        header.TextSize = 13
        header.Parent = frame

        local keys = { "state", "speed", "target", "jump", "ground", "slope", "hip", "cuerpo", "pies", "rigOffset", "ghost", "anim", "stuck", "flujo", "statsLine" }
        local titles = {
                state = "Estado",
                speed = "Velocidad",
                target = "Objetivo",
                jump = "Salto",
                ground = "Suelo",
                slope = "Pendiente",
                hip = "Hip proxy",
                cuerpo = "Cuerpo (rig)",
                pies = "Pies",
                rigOffset = "Rig offset",
                ghost = "Cuerpo colision",
                anim = "Anim",
                stuck = "Atasco",
                flujo = "Flujo TD",
                statsLine = "Stats",
        }
        for i, key in ipairs(keys) do
                local label = Instance.new("TextLabel")
                label.Name = key
                label.Size = UDim2.new(1, -8, 0, 18)
                label.Position = UDim2.new(0, 6, 0, 22 + (i - 1) * 19)
                label.BackgroundTransparency = 1
                label.Text = titles[key] .. ": -"
                label.TextColor3 = Color3.fromRGB(230, 230, 230)
                label.TextXAlignment = Enum.TextXAlignment.Left
                label.Font = Enum.Font.Code
                label.TextSize = 12
                label.Parent = frame
                panelLabels[key] = label
        end

        panelGui.Parent = playerGui
end

local function destroyPanel()
        if panelGui then
                panelGui:Destroy()
                panelGui = nil
        end
        panelLabels = {}
end

local function refreshPanel()
        if not panelGui then
                return
        end
        local mapping = {
                state = "Estado",
                speed = "Velocidad",
                target = "Objetivo",
                jump = "Salto",
                ground = "Suelo",
                slope = "Pendiente",
                hip = "Hip proxy",
                cuerpo = "Cuerpo (rig)",
                pies = "Pies",
                rigOffset = "Rig offset",
                ghost = "Cuerpo colision",
                anim = "Anim",
                stuck = "Atasco",
                flujo = "Flujo TD",
                statsLine = "Stats",
        }
        for key, label in pairs(panelLabels) do
                label.Text = mapping[key] .. ": " .. tostring(latest[key])
        end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
                return
        end
        if input.KeyCode == Enum.KeyCode.F8 then
                panelVisible = not panelVisible
                if panelGui then
                        panelGui.Enabled = panelVisible
                end
                log("Panel " .. (panelVisible and "visible" or "oculto"))
        end
end)

-- ---------------------------------------------------------- monitoreo ------
local function stopMonitoring()
        for _, connection in ipairs(connections) do
                pcall(function()
                        connection:Disconnect()
                end)
        end
        connections = {}
        if heartbeatConn then
                pcall(function()
                        heartbeatConn:Disconnect()
                end)
                heartbeatConn = nil
        end
        -- [S42] limpieza del sprint de respaldo (si estaba activo)
        if fallbackActionBound then
                pcall(function()
                        ContextActionService:UnbindAction("danteRunFallback")
                end)
                fallbackActionBound = false
        end
        if fallbackGui then
                pcall(function()
                        fallbackGui:Destroy()
                end)
                fallbackGui = nil
        end
        monitoredCharacter = nil
        destroyPanel()
end

local function startMonitoring(character)
        stopMonitoring()
        monitoredCharacter = character

        local humanoid = character:WaitForChild("Humanoid", 5)
        local hrp = character:WaitForChild("HumanoidRootPart", 5)
        if not humanoid or not hrp or not character.Parent then
                return
        end

        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        local stats = playerGui and playerGui:FindFirstChild("stats")

        -- [S43] pendiente del suelo REAL: el raycast EXCLUYE al propio personaje.
        -- Antes golpeaba la cola/cuerpo del rig de Dante y leia ~75.7 grados en
        -- CUALQUIER mapa (falso "PARED" en cada JUMP_BLOCKED/ATASCADO).
        local groundRayParams = RaycastParams.new()
        groundRayParams.FilterType = Enum.RaycastFilterType.Exclude
        groundRayParams.FilterDescendantsInstances = { character }

        -- [S57] medicion del escalon que frena a Dante: rayos horizontales en
        -- la direccion del input, a varias alturas sobre los pies (de abajo
        -- hacia arriba), excluyendo al propio personaje. Un escalon detiene los
        -- rayos bajos y deja pasar los altos, asi que su altura esta entre la
        -- mas alta que SI golpea y la mas baja que NO.
        --   (-1, -1) nada que frene desde el suelo; (4.0, 4.0) pared (golpea
        --   hasta arriba); (min, max) escalon entre ambos.
        local function scanObstacleAhead(): (number, number)
                local dir = humanoid.MoveDirection
                if dir.Magnitude < 0.1 then
                        return -1, -1
                end
                local forward = Vector3.new(dir.X, 0, dir.Z).Unit
                local feetY = hrp.Position.Y - (humanoid.HipHeight + hrp.Size.Y * 0.5)
                local count = #OBSTACLE_HEIGHTS
                -- primera altura (de abajo arriba) cuyo rayo NO golpea: el
                -- escalon mide entre la anterior y esa. Si todas golpean es una
                -- pared; si la mas baja ya pasa, no hay escalon desde el suelo.
                for i, h in ipairs(OBSTACLE_HEIGHTS) do
                        local origin = Vector3.new(hrp.Position.X, feetY + h, hrp.Position.Z)
                        if not Workspace:Raycast(origin, forward * 3.0, groundRayParams) then
                                if i == 1 then
                                        return -1, -1
                                end
                                return OBSTACLE_HEIGHTS[i - 1], OBSTACLE_HEIGHTS[i]
                        end
                end
                return OBSTACLE_HEIGHTS[count], OBSTACLE_HEIGHTS[count]
        end

        -- [v2] baseline: el morph escribe DanteBaselineHip AL FINAL del attach
        -- (despues del tag). Como este monitor se activa CON el tag, el atributo
        -- aun no existe: se espera de forma asincrona y se actualiza al aparecer.
        local baselineHip = kitAttr(character, "DanteBaselineHip") or humanoid.HipHeight
        for _, attrName in ipairs({ "DanteBaselineHip", "TheKitBaselineHip" }) do
        track(character:GetAttributeChangedSignal(attrName):Connect(function()
                local attr = kitAttr(character, "DanteBaselineHip")
                if attr then
                        baselineHip = attr
                        log("Baseline Hip del proxy = " .. string.format("%.3f", baselineHip) .. " (valor calculado por el morph)")
                end
        end))
        end

        buildPanel()
        -- [S75] el titulo nombra al personaje vigilado (Dante o The Kit)
        local panelHeader = panelGui and panelGui:FindFirstChild("Header", true)
        if panelHeader and panelHeader:IsA("TextLabel") then
                panelHeader.Text = monitoredName(character) .. " · DEBUG MOVIMIENTO (F8) · " .. SCRIPT_BUILD
        end
        -- [S45] banner de BUILD + validacion cruzada de instalacion: el morph
        -- y el debug del servidor publican su version en atributos de
        -- workspace; si alguno falta o difiere, hay archivos mezclados o
        -- viejos y los guardianes correspondientes NO estan corriendo.
        local morphsBuild = Workspace:GetAttribute("DanteMorphsBuild")
        local svDebugBuild = Workspace:GetAttribute("DanteDebugSvBuild")
        log("BUILD " .. SCRIPT_BUILD .. " ACTIVO (cliente). Si esta linea no aparece al morfar a Dante, el DanteMovementDebug instalado es una version VIEJA: reemplazalo por el del zip S50.")
        -- [S46] S46 solo cambia ANIMACIONES (DanteAnimate + animator del juego);
        -- los fixes de salto/movilidad viven en morphs y debug-servidor desde
        -- S45: se alerta solo si son MAS VIEJOS que S45 o no reportan build.
        local function buildNumber(value)
                return tonumber(string.match(tostring(value or ""), "S(%d+)"))
        end
        local morphsNum = buildNumber(morphsBuild)
        local svDebugNum = buildNumber(svDebugBuild)
        -- [S57] el fix de escalones/colision vive en morphs S57 (grupo fantasma
        -- + HRP acortado): con un morphs mas viejo el cuerpo vuelve a chocar y
        -- el proxy vuelve a subir solo hasta 1.68.
        if morphsNum ~= nil and svDebugNum ~= nil and morphsNum >= 45 and svDebugNum >= 45 and morphsNum < 57 then
                alert(string.format(
                        "INSTALACION INCOMPLETA (S57): cliente %s, morphs %s, debug-servidor %s. El fix de ESCALONES y del CUERPO SIN COLISION vive en morphs S57 (grupo fantasma + HRP acortado): reemplaza Server/game/morphs.server.luau por el del zip S57. Mientras tanto corre el barrido por frame de respaldo.",
                        SCRIPT_BUILD,
                        tostring(morphsBuild),
                        tostring(svDebugBuild)
                ))
        end
        if morphsNum == nil or morphsNum < 45 or svDebugNum == nil or svDebugNum < 45 then
                alert(string.format(
                        "INSTALACION INCOMPLETA: cliente %s, morphs %s, debug-servidor %s (nil = archivo viejo sin reemplazar). Los fixes de salto/movilidad (S43-S45) NO estan corriendo: reemplaza los scripts del zip en sus rutas (morphs y debug-servidor minimo S45).",
                        SCRIPT_BUILD,
                        tostring(morphsBuild),
                        tostring(svDebugBuild)
                ))
        end
        log("Monitor activo (baseline Hip proxy=" .. string.format("%.3f", baselineHip) .. ", estado inicial " .. tostring(humanoid:GetState()) .. ")")

        -- 1) estados del humanoid del proxy: TODO movimiento que haga Dante
        track(humanoid.StateChanged:Connect(function(oldState, newState)
                log("estado: " .. tostring(oldState) .. " -> " .. tostring(newState))
        end))

        -- 2) WalkSpeed: si cae a 0 sin causa legitima, algo lo bloquea
        track(humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
                local isFrozen =
                        character:HasTag("downed") or character:HasTag("stunned") or character:HasTag("dead")
                        or character:HasTag("grabbed") or character:HasTag("trophyGrabbed") or character:HasTag("ragdolled") or humanoid.Health <= 0
                if humanoid.WalkSpeed == 0 and not isFrozen then
                        alert("WalkSpeed=0 SIN stun/downed/grab/dead (movimiento bloqueado por algo mas)")
                end
        end))

        -- JumpPower: el clasico "camina pero no salta"
        track(humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
                local isFrozen =
                        character:HasTag("downed") or character:HasTag("stunned") or character:HasTag("dead")
                        or character:HasTag("grabbed") or character:HasTag("trophyGrabbed") or character:HasTag("ragdolled") or humanoid.Health <= 0
                if humanoid.JumpPower <= 0 and not isFrozen then
                        alert("JumpPower=" .. tostring(humanoid.JumpPower) .. " SIN stun/downed/grab/dead (bug de salto; el guardian lo autocurara en <0.2s)")
                end
        end))

        -- [S44] modo de salto del proxy: si UseJumpPower se voltea a false, el
        -- engine IGNORA el JumpPower (usa JumpHeight) y el salto muere con
        -- estado Jumping y velY -0.0 sin que el panel lo muestre. Se vigila y
        -- se restaura (el juego solo lo pone a true, nunca a false).
        if humanoid.UseJumpPower ~= true then
                humanoid.UseJumpPower = true
                log("[S44] UseJumpPower era false al enlazar el monitor -> true (modo JumpPower).")
        end
        track(humanoid:GetPropertyChangedSignal("UseJumpPower"):Connect(function()
                if humanoid.UseJumpPower ~= true and humanoid.Health > 0 and not character:HasTag("dead") then
                        humanoid.UseJumpPower = true
                        alert("USEJUMPPOWER HIJACK: alguien puso UseJumpPower=false (el JumpPower quedaria ignorado por el engine) -> restaurado a true.")
                end
        end))

        -- [v2] HipHeight del PROXY (fisica invisible): desviaciones respecto al
        -- baseline calculado por el morph. Es la altura del avatar invisible para
        -- que los PIES de Dante toquen el piso (desde S57 = Hip del cuerpo, 2.2).
        track(humanoid:GetPropertyChangedSignal("HipHeight"):Connect(function()
                -- releer baseline: el morph escribe Hip y atributo en el mismo frame
                -- del servidor; si la propiedad llega antes que el atributo al
                -- cliente, sin esto habria una alerta falsa.
                local attr = kitAttr(character, "DanteBaselineHip")
                if attr then
                        baselineHip = attr
                end
                local hip = humanoid.HipHeight
                if math.abs(hip - baselineHip) > 0.05 then
                        alert(string.format(
                                "HIP PROXY DESVIADO: %.3f (baseline %.3f) - la fisica del avatar se movio; el cuerpo visible no cambia",
                                hip,
                                baselineHip
                        ))
                end
        end))

        -- PlatformStand / Sit atascados
        track(humanoid:GetPropertyChangedSignal("PlatformStand"):Connect(function()
                if humanoid.PlatformStand and humanoid.Health > 0 and not character:HasTag("dead") then
                        log("PlatformStand=true (si dura mucho sin causa, es un congelamiento)")
                end
        end))

        -- 3) EL RIG: soldadura, colisiones, tamaño, RigBuffer, estado Physics
        -- [v2] FIX RACE: el tag "dante" se añade ANTES de parentar el rig, asi
        -- que aqui todavia NO existe. Se espera de forma asincrona (hasta 20s)
        -- y todos los watchers del rig se enganchan al aparecer el modelo.
        local rigRef, rigRootRef, rigHumanoidRef = nil, nil, nil
        local rigSpecHip = nil
        -- [S57] estado compartido bindRig -> Heartbeat sobre la proteccion del
        -- cuerpo: grupo esperado, partes protegidas, partes sin proteger (para
        -- el barrido de respaldo) y la hitbox del TD (nunca en el grupo).
        local ghostInfo = {
                group = kitAttr(character, "DanteBodyGhost") or "DanteBodyGhost",
                protectedCount = 0,
                unprotected = {},
                hitbox = nil,
        }

        local function bindRig(rig)
                rigRef = rig
                -- [S42] raiz robusta: hijo directo -> busqueda profunda -> PrimaryPart
                -- (arregla el "SIN RIG"/"root 0.00" del panel en rigs de raiz anidada;
                -- el Heartbeat reintenta cada 0.1s si aun no aparece)
                rigRootRef = rig:FindFirstChild("HumanoidRootPart") or rig:FindFirstChild("HumanoidRootPart", true) or rig.PrimaryPart
                rigHumanoidRef = rig:FindFirstChildOfClass("Humanoid")
                local proxyRoot = character:FindFirstChild("HumanoidRootPart")

                -- [v2] Hip del CUERPO de Dante (el 2.2 de la spec). El morph guarda
                -- el valor original en el atributo DanteRigHipSpec; si falta, se toma
                -- el del momento del enlace.
                rigSpecHip = kitAttr(character, "DanteRigHipSpec") or (rigHumanoidRef and rigHumanoidRef.HipHeight) or nil

                if rigHumanoidRef then
                        -- [S44] NEUTRALIZACION EN CLIENTE del Humanoid del rig (aqui
                        -- vive la simulacion del ensamblaje: proxy + rig soldados).
                        -- El ChangeState(Physics) del SERVIDOR (morphs [4]) no pega en
                        -- un humanoide simulado por el cliente, y un Humanoid del rig
                        -- despierto en Running aplica su fuerza de mantenerse-de-pie
                        -- sobre el ensamblaje COMPLETO: ancla la velocidad Y y mata el
                        -- salto del proxy aunque JumpPower sea 60, stats 60 y el estado
                        -- entre en Jumping con velY -0.0 (el clasico "camina pero no
                        -- salta", reportado desde S42). En S41 esto se alertaba como
                        -- RIG_STATE_HIJACK ("sali de psi" al saltar); en S42 se
                        -- whitelisteo por error y el pin quedo libre. Fin de la fuga.
                        local RIG_PUPPET_DISABLE = {
                                Enum.HumanoidStateType.Running,
                                Enum.HumanoidStateType.RunningNoPhysics,
                                Enum.HumanoidStateType.StrafingNoPhysics,
                                Enum.HumanoidStateType.GettingUp,
                                Enum.HumanoidStateType.Jumping,
                                Enum.HumanoidStateType.Freefall,
                                Enum.HumanoidStateType.Landed,
                                Enum.HumanoidStateType.Seated,
                                Enum.HumanoidStateType.Swimming,
                        }
                        local function forcePuppetPhysics()
                                pcall(function()
                                        for _, rigState in ipairs(RIG_PUPPET_DISABLE) do
                                                rigHumanoidRef:SetStateEnabled(rigState, false)
                                        end
                                        rigHumanoidRef:ChangeState(Enum.HumanoidStateType.Physics)
                                end)
                        end
                        forcePuppetPhysics()
                        log("[S44] Humanoid del rig neutralizado EN CLIENTE (Physics forzado + estados de apoyo desactivados): su fuerza de pie era el pin que mataba el salto.")
                        local lastHijackAlert = 0
                        track(rigHumanoidRef.StateChanged:Connect(function(_, newState)
                                if newState ~= Enum.HumanoidStateType.Physics and rigHumanoidRef.Parent then
                                        forcePuppetPhysics()
                                        if os.clock() - lastHijackAlert > 2 then
                                                lastHijackAlert = os.clock()
                                                alert("RIG_STATE_HIJACK: el Humanoid del rig salio de Physics -> " .. tostring(newState) .. " (re-neutralizado en cliente; este pin era el que mataba el salto).")
                                        end
                                end
                        end))

                        -- [v2] EL guardián del cuerpo: si algo toca el HipHeight del rig
                        -- (el 2.2), alerta inmediata. Esto es lo que el dueño pregunta
                        -- cuando ve "1.7" en el panel y sabe que el cuerpo es 2.2.
                        track(rigHumanoidRef:GetPropertyChangedSignal("HipHeight"):Connect(function()
                                local h = rigHumanoidRef.HipHeight
                                if rigSpecHip and math.abs(h - rigSpecHip) > 0.05 then
                                        alert(string.format(
                                                "CUERPO ALTERADO: el Hip del rig de Dante ahora es %.3f (deberia ser %.3f) - algo modifico el cuerpo visible",
                                                h,
                                                rigSpecHip
                                        ))
                                end
                        end))
                end

                -- [S57] CUERPO SIN COLISION, A PRUEBA DEL MOTOR. El motor fuerza
                -- CanCollide=true cada frame en Torso/Cabeza/HRP del Humanoid del
                -- rig; el barrido de la S49 (antes del paso de fisica) no podia
                -- ganarle. Ahora morphs mete el rig en el grupo fantasma
                -- "DanteBodyGhost" (no choca con nada). Aqui se VERIFICA:
                --   - partes en el grupo -> protegidas, no se tocan (0 escrituras);
                --   - partes SIN grupo (morphs viejo, registro fallido) -> barrido
                --     de respaldo de la S49 para esas partes;
                --   - la hitbox "collision" nunca entra al grupo (los raycasts del
                --     juego deben verla) y se mantiene sin colision por barrido.
                ghostInfo.group = kitAttr(character, "DanteBodyGhost") or ghostInfo.group
                ghostInfo.protectedCount = 0
                ghostInfo.unprotected = {}
                ghostInfo.hitbox = nil
                for _, part in ipairs(rig:GetDescendants()) do
                        if part:IsA("BasePart") then
                                if part.Name == "collision" then
                                        ghostInfo.hitbox = part
                                elseif part.CollisionGroup == ghostInfo.group then
                                        ghostInfo.protectedCount += 1
                                else
                                        table.insert(ghostInfo.unprotected, part)
                                end
                                track(part:GetPropertyChangedSignal("Transparency"):Connect(function()
                                        if part.Transparency >= 0.5 and part.Name ~= "Hurtbox" then
                                                log("parte del rig '" .. part.Name .. "' ahora transparencia " .. tostring(part.Transparency))
                                        end
                                end))
                                track(part:GetPropertyChangedSignal("Size"):Connect(function()
                                        if part.Size.Magnitude < 0.35 then
                                                alert("SIZE SHRINK en parte del rig '" .. part.Name .. "' -> " .. tostring(part.Size) .. " (firma del parche anti-R15)")
                                        end
                                end))
                        end
                end
                if #ghostInfo.unprotected == 0 then
                        log(string.format(
                                "[S57] Cuerpo de Dante protegido por el grupo fantasma '%s' (%d partes, sin colision a prueba del motor). Hitbox 'collision' fuera del grupo (visible para los ataques).",
                                ghostInfo.group,
                                ghostInfo.protectedCount
                        ))
                else
                        alert(string.format(
                                "CUERPO SIN GRUPO FANTASMA: %d partes del rig NO estan en '%s' (%d si). Causa: morphs anterior a S57 o registro del grupo fallido. Activo el barrido por frame de respaldo (S49) - reemplaza morphs.server.luau por el del zip S57.",
                                #ghostInfo.unprotected,
                                ghostInfo.group,
                                ghostInfo.protectedCount
                        ))
                end
                -- [S57] barrido por frame SOLO para lo no protegido por el grupo
                -- (la hitbox siempre; el resto solo si el grupo fantasma fallo).
                -- Las partes del grupo fantasma no se tocan: el grupo ya impide
                -- la colision aunque el motor ponga CanCollide=true.
                local lastCollisionAlert = 0
                local collisionReverts = 0
                track(RunService.Stepped:Connect(function()
                        local hitbox = ghostInfo.hitbox
                        if hitbox and hitbox.Parent and hitbox.CanCollide then
                                hitbox.CanCollide = false
                        end
                        if #ghostInfo.unprotected == 0 then
                                return
                        end
                        for _, part in ipairs(ghostInfo.unprotected) do
                                if part.CanCollide and part.Parent then
                                        collisionReverts += 1
                                        part.CanCollide = false
                                end
                        end
                        if collisionReverts > 0 and os.clock() - lastCollisionAlert > 3 then
                                lastCollisionAlert = os.clock()
                                alert(string.format(
                                        "COLISION ON en el cuerpo del rig -> desactivada por el BARRIDO DE RESPALDO [S49] (%d reversiones; sin grupo fantasma el motor la vuelve a activar dentro del paso de fisica).",
                                        collisionReverts
                                ))
                        end
                end))
                -- piezas anadidas mas tarde dentro del rig: protegidas si traen el
                -- grupo (morphs las mete por DescendantAdded), barrido si no
                track(rig.DescendantAdded:Connect(function(obj)
                        if obj:IsA("BasePart") and obj.Parent then
                                if obj.Name == "collision" then
                                        ghostInfo.hitbox = obj
                                elseif obj.CollisionGroup ~= ghostInfo.group then
                                        table.insert(ghostInfo.unprotected, obj)
                                else
                                        ghostInfo.protectedCount += 1
                                end
                        end
                end))
                track(rig.AncestryChanged:Connect(function()
                        local rigBuffer = character:FindFirstChild("RigBuffer")
                        if rigBuffer and rig:IsDescendantOf(rigBuffer) then
                                alert("RIGBUFFER ABDUCTION: el rig fue movido a RigBuffer (parche anti-R15 golpeando)")
                        end
                end))

                -- [v2] LOG DE LA FORMULA COMPLETA (una sola vez, al enlazar):
                -- explica el 1.7 del proxy vs el 2.2 del cuerpo de Dante.
                if rigHumanoidRef and rigRootRef and rigRootRef:IsA("BasePart") and proxyRoot then
                        local rigHip = rigHumanoidRef.HipHeight
                        local rigRootY = rigRootRef.Size.Y
                        local feetOffset = rigHip + rigRootY * 0.5
                        local proxyRootY = proxyRoot.Size.Y
                        local expectedProxyHip
                        if humanoid.RigType == Enum.HumanoidRigType.R15 then
                                expectedProxyHip = feetOffset - proxyRootY * 0.5
                        else
                                expectedProxyHip = feetOffset - 1.0
                        end
                        local ok = math.abs(humanoid.HipHeight - expectedProxyHip) <= 0.05
                        log(string.format(
                                "FORMULA [S57]: cuerpo rig Hip %.3f + root %.2f/2 = PIES %.3f | proxy %s root %.2f de alto -> Hip %.3f (esperado %.3f) -> %s. HipHeight = Hip del CUERPO (%.3f): el proxy sube escalones de hasta esa altura sin saltar; el CUERPO de Dante sigue en %.3f.",
                                rigHip,
                                rigRootY,
                                feetOffset,
                                tostring(humanoid.RigType),
                                proxyRootY,
                                humanoid.HipHeight,
                                expectedProxyHip,
                                ok and "CORRECTO (pies al piso)" or "DEFASE: el proxy no coincide con los pies del rig",
                                humanoid.HipHeight,
                                rigHip
                        ))
                        if not ok then
                                alert(string.format(
                                        "DEFASE GROUNDING: proxy Hip %.3f pero los pies del rig piden %.3f (Dante flota o se hunde)",
                                        humanoid.HipHeight,
                                        expectedProxyHip
                                ))
                        end
                end
                log("Rig de Dante enlazado al monitor (" .. tostring(rigHumanoidRef and "con Humanoid" or "SIN Humanoid") .. ").")
        end

        task.spawn(function()
                local waited = 0
                while character.Parent do
                        local rig = findMonitoredRig(character)
                        if rig then
                                bindRig(rig)
                                return
                        end
                        if waited >= 20 then
                                alert("SIN RIG tras 20s: el personaje tiene tag dante/thekit pero NO tiene hijo 'DanteRig' / 'TheKitRig' (el morph no adjunto el cuerpo de Dante)")
                                return
                        end
                        task.wait(0.25)
                        waited += 0.25
                end
        end)

        -- 4) integridad del salto: pedido sin velocidad vertical.
        -- [S43] raycast de pendiente excluyendo el propio cuerpo (el 75.7 fijo
        -- era la cola del rig, no una pared) + autocura si el JumpPower murio
        -- con un stun que el juego no restauro.
        -- [S44] diagnostico completo (UseJumpPower/JumpHeight/estado del rig)
        -- + RESCATE FISICO del impulso: si el salto sigue bloqueado sin causa
        -- legitima, se aplica el impulso a mano desde el cliente (dueno de la
        -- fisica). El pin original: el Humanoid del RIG despierto en Running
        -- (su fuerza de pie anclaba el ensamblaje) - neutralizado en bindRig.
        track(humanoid.Jumping:Connect(function(active)
                if active then
                        local jumpPowerAtRequest = humanoid.JumpPower
                        local jpStatAtRequest = stats and stats:GetAttribute("jumpPower")
                        if jumpPowerAtRequest <= 0 then
                                local specJump = (typeof(jpStatAtRequest) == "number" and jpStatAtRequest > 0) and jpStatAtRequest or 60
                                humanoid.UseJumpPower = true
                                humanoid.JumpPower = specJump
                                warn(PREFIX .. " ⚠ SALTO AUTOCURADO al pedirlo: JumpPower 0 -> " .. string.format("%.0f", specJump) .. " (stun del servidor sin restaurar). El siguiente salto deberia funcionar.")
                        end
                        task.delay(0.15, function()
                                if hrp.Parent and humanoid.Parent and character.Parent then
                                        local velNow = hrp.AssemblyLinearVelocity
                                        local velY = velNow.Y
                                        -- [S44] congelado legitimo: no diagnosticar ni rescatar
                                        -- durante stun/downed/dead/grab/trophy/ragdoll/superform
                                        -- ni con canJump=false del propio juego.
                                        local isFrozenNow =
                                                character:HasTag("downed") or character:HasTag("stunned") or character:HasTag("dead")
                                                or character:HasTag("grabbed") or character:HasTag("trophyGrabbed") or character:HasTag("ragdolled")
                                                or humanoid.Health <= 0
                                                or (stats and stats:GetAttribute("canJump") == false)
                                                or character:GetAttribute("IsSuperForm") == true
                                                or character:HasTag("Super")
                                        local humStateNow = humanoid:GetState()
                                        if velY < 15
                                                and humStateNow ~= Enum.HumanoidStateType.Freefall
                                                and humStateNow ~= Enum.HumanoidStateType.Swimming
                                                and not isFrozenNow then
                                                local ray = Workspace:Raycast(hrp.Position, Vector3.new(0, -8, 0), groundRayParams)
                                                local slope = ray and math.deg(math.acos(math.clamp(ray.Normal.Y, -1, 1))) or -1
                                                local _, extra = classifySlope(slope)
                                                -- [S44] RESCATE FISICO: el estado entro en Jumping pero el
                                                -- ensamblaje no se mueve (velY ~0). Se aplica el impulso a
                                                -- mano desde el cliente (dueno de la fisica): el salto SALE
                                                -- sea cual sea la causa restante, y el aviso queda con todos
                                                -- los datos para diagnosticar.
                                                local rescuePower = jumpPowerAtRequest > 0 and jumpPowerAtRequest
                                                        or (typeof(jpStatAtRequest) == "number" and jpStatAtRequest > 0) and jpStatAtRequest
                                                        or 60
                                                hrp.AssemblyLinearVelocity = Vector3.new(velNow.X, rescuePower, velNow.Z)
                                                warn(PREFIX .. string.format(
                                                        " ⚠ JUMP_BLOCKED + RESCATADO (" .. SCRIPT_BUILD .. "): salto pedido, velY=%.1f, JumpPower %.1f (stats %s, UseJumpPower %s, JumpHeight %.2f, rigHum %s, suelo %s, pendiente %.1f%s). Impulso manual %.0f aplicado.",
                                                        velY,
                                                        jumpPowerAtRequest,
                                                        typeof(jpStatAtRequest) == "number" and string.format("%.0f", jpStatAtRequest) or "NIL",
                                                        tostring(humanoid.UseJumpPower),
                                                        humanoid.JumpHeight,
                                                        tostring(rigHumanoidRef and rigHumanoidRef.Parent and rigHumanoidRef:GetState() or "SIN RIG"),
                                                        tostring(humanoid.FloorMaterial),
                                                        slope,
                                                        extra,
                                                        rescuePower
                                                ))
                                                -- [S44] verificacion del rescate: si el ensamblaje SIGUE pineado
                                                -- tras el impulso manual, hay una fuerza externa sujetandolo:
                                                -- este mensaje trae los datos para identificarla.
                                                task.delay(0.2, function()
                                                        if hrp.Parent and character.Parent then
                                                                local velAfter = hrp.AssemblyLinearVelocity.Y
                                                                local stAfter = humanoid:GetState()
                                                                if velAfter < 10 and stAfter ~= Enum.HumanoidStateType.Freefall then
                                                                        alert(string.format(
                                                                                "RESCATE INSUFICIENTE: velY %.1f tras impulso manual %.0f (hay una FUERZA pineando el ensamblaje; datos: UseJumpPower %s, JumpHeight %.2f, rigHum %s). Reportar este mensaje tal cual.",
                                                                                velAfter,
                                                                                rescuePower,
                                                                                tostring(humanoid.UseJumpPower),
                                                                                humanoid.JumpHeight,
                                                                                tostring(rigHumanoidRef and rigHumanoidRef.Parent and rigHumanoidRef:GetState() or "SIN RIG")
                                                                        ))
                                                                end
                                                        end
                                                end)
                                        end
                                end
                        end)
                end
        end))

        -- 5) atributos de stats del TD
        if stats then
                local statNames = {
                        "walkingSpeed", "runningSpeed", "jumpPower", "isRunning", "isDowned",
                        "isStunned", "canMove", "canRun", "canJump", "currentSpeed",
                }
                for _, statName in ipairs(statNames) do
                        track(stats:GetAttributeChangedSignal(statName):Connect(function()
                                log("stat " .. statName .. " = " .. tostring(stats:GetAttribute(statName)))
                        end))
                end
        end

        -- 5-bis) [S42] FLUJO TD: DETECCION + SPRINT DE RESPALDO
        -- El flujo "morphed" del TD (animator/init.luau) se colgaba en
        -- playerSounds.setPlayerSounds -> character:WaitForChild("leg1")
        -- (partes que solo tienen los dummy TD), y con el flujo colgado el
        -- sprint (movement.setRunningMechanic: LeftShift/L2/boton run) y los
        -- listeners de stats JAMAS se cableaban. El morph S42 crea leg1/leg2
        -- centinela, pero si por cualquier motivo el flujo sigue colgado
        -- (morph viejo sin actualizar, etc.), aqui se detecta y se activa un
        -- respaldo con la MISMA logica del TD (hold o toggle segun runToggle,
        -- mismos guards). Es inocuo si el flujo propio ya esta cableado.
        local function isGameSprintWired(): boolean
                local playerGuiRef = LocalPlayer:FindFirstChild("PlayerGui")
                local guiScreen = playerGuiRef and playerGuiRef:FindFirstChild("gui")
                local hud = guiScreen and guiScreen:FindFirstChild("hud")
                return hud ~= nil and hud:FindFirstChild("run") ~= nil
        end

        local function canDanteRunNow(): boolean
                return stats ~= nil
                        and stats:GetAttribute("canRun") == true
                        and stats:GetAttribute("canMove") == true
                        and stats:GetAttribute("isDowned") ~= true
                        and stats:GetAttribute("isDead") ~= true
                        and stats:GetAttribute("isStunned") ~= true
                        and humanoid:GetState() ~= Enum.HumanoidStateType.Climbing
        end

        local function fallbackRunSpeed()
                if stats then
                        stats:SetAttribute("isRunning", true)
                end
                if canDanteRunNow() then
                        local runSpeed = stats and stats:GetAttribute("runningSpeed")
                        humanoid.WalkSpeed = (typeof(runSpeed) == "number" and runSpeed > 0) and runSpeed or 30
                end
        end

        local function fallbackWalkSpeed()
                if stats then
                        stats:SetAttribute("isRunning", false)
                end
                if canDanteRunNow() then
                        local walkSpeed = stats and stats:GetAttribute("walkingSpeed")
                        humanoid.WalkSpeed = (typeof(walkSpeed) == "number" and walkSpeed > 0) and walkSpeed or 16
                end
        end

        -- [S42] isRunning (venga del TD o del respaldo) siempre se refleja en el
        -- proxy: cubre el caso de flujo colgado sin listeners del juego.
        if stats then
                track(stats:GetAttributeChangedSignal("isRunning"):Connect(function()
                        if stats:GetAttribute("isRunning") == true then
                                if canDanteRunNow() then
                                        local runSpeed = stats:GetAttribute("runningSpeed")
                                        humanoid.WalkSpeed = (typeof(runSpeed) == "number" and runSpeed > 0) and runSpeed or 30
                                end
                        else
                                if canDanteRunNow() then
                                        local walkSpeed = stats:GetAttribute("walkingSpeed")
                                        humanoid.WalkSpeed = (typeof(walkSpeed) == "number" and walkSpeed > 0) and walkSpeed or 16
                                end
                        end
                end))
        end

        task.delay(3, function()
                if not character.Parent or not stats or monitoredCharacter ~= character then
                        return
                end
                local hasLegs = character:FindFirstChild("leg1") ~= nil
                if isGameSprintWired() and hasLegs then
                        log("Flujo TD cableado OK (boton run + leg1 presentes): sprint del juego activo.")
                        return
                end
                -- El flujo del TD sigue colgado: activar el sprint de respaldo.
                if not fallbackActionBound then
                        fallbackActionBound = true
                        local useToggle = false
                        pcall(function()
                                local displayStatsFolder = ReplicatedStorage:FindFirstChild("displayStats")
                                local myDisplay = displayStatsFolder and displayStatsFolder:FindFirstChild(LocalPlayer.Name)
                                local settingsFolder = myDisplay and myDisplay:FindFirstChild("settings")
                                local runToggle = settingsFolder and settingsFolder:FindFirstChild("runToggle")
                                useToggle = runToggle ~= nil and runToggle.Value == true
                        end)
                        local toggleState = false
                        ContextActionService:BindAction("danteRunFallback", function(_, inputState)
                                if inputState == Enum.UserInputState.Begin then
                                        if useToggle then
                                                toggleState = not toggleState
                                                if toggleState then
                                                        fallbackRunSpeed()
                                                else
                                                        fallbackWalkSpeed()
                                                end
                                        else
                                                fallbackRunSpeed()
                                        end
                                elseif inputState == Enum.UserInputState.End then
                                        if not useToggle then
                                                fallbackWalkSpeed()
                                        end
                                end
                        end, false, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL2)
                        -- boton movil de respaldo (mismo icono runButton del TD; el
                        -- boton del juego siempre alterna, este igual)
                        if UserInputService.TouchEnabled then
                                local playerGuiRef = LocalPlayer:FindFirstChild("PlayerGui")
                                if playerGuiRef and not fallbackGui then
                                        local btnGui = Instance.new("ScreenGui")
                                        btnGui.Name = "DanteRunFallback"
                                        btnGui.ResetOnSpawn = false
                                        btnGui.DisplayOrder = 5
                                        local btn = Instance.new("ImageButton")
                                        btn.Name = "runButton"
                                        btn.Size = UDim2.new(0, 72, 0, 72)
                                        btn.Position = UDim2.new(1, -95, 1, -170)
                                        btn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
                                        btn.BackgroundTransparency = 0.35
                                        btn.Image = "rbxassetid://9341634922"
                                        btn.ScaleType = Enum.ScaleType.Fit
                                        btn.Parent = btnGui
                                        btnGui.Parent = playerGuiRef
                                        btn.MouseButton1Click:Connect(function()
                                                toggleState = not toggleState
                                                if toggleState then
                                                        fallbackRunSpeed()
                                                else
                                                        fallbackWalkSpeed()
                                                end
                                        end)
                                        fallbackGui = btnGui
                                end
                        end
                        warn(PREFIX .. " ⚠ FLUJO TD COLGADO (sin boton run/leg1 tras 3s): playerSounds se quedo esperando las legs del dummy. Sprint de RESPALDO activo (LeftShift/L2/boton). Con el morph S42 no deberia pasar: revisar version de morphs.server.luau.")
                end
        end)

        -- 6) bucle 10 Hz: defases, atascos y panel
        local stuckAccumulator = 0
        local lowWalkTicks = 0
        local lastDefaseAlert = 0
        local lastAnimatorAlert = 0
        local monitorStartedAt = os.clock()
        local panelAccumulator = 0
        heartbeatConn = RunService.Heartbeat:Connect(function(deltaTime)
                if not character.Parent or not humanoid.Parent or not hrp.Parent then
                        return
                end

                panelAccumulator += deltaTime
                if panelAccumulator < 0.1 then
                        return
                end
                panelAccumulator = 0

                local moving = humanoid.MoveDirection.Magnitude > 0.1
                local vel = hrp.AssemblyLinearVelocity
                local hSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
                local isFrozen =
                        character:HasTag("downed") or character:HasTag("stunned") or character:HasTag("dead")
                        or character:HasTag("grabbed") or character:HasTag("trophyGrabbed") or character:HasTag("ragdolled") or humanoid.Health <= 0

                -- [S42] GUARDIAN de stats: si el flujo del TD esta colgado, nadie
                -- corrige valores rotos (p.ej. el walkingSpeed 1.3 heredado de
                -- slows de rondas anteriores). Autocura tras 2s continuos para
                -- no pisar slows legitimos (trap 0.82 -> 13, bleedout -> 11).
                if stats and not isFrozen then
                        local w = stats:GetAttribute("walkingSpeed")
                        if typeof(w) == "number" and w > 0 and w < 10 then
                                lowWalkTicks += 1
                                if lowWalkTicks >= 20 then
                                        stats:SetAttribute("walkingSpeed", 16)
                                        if humanoid.WalkSpeed < 10 then
                                                humanoid.WalkSpeed = 16
                                        end
                                        warn(PREFIX .. " ⚠ STATS ROTO autocurado: walkingSpeed " .. string.format("%.2f", w) .. " -> 16 (resto de la ronda anterior; el flujo del TD debio colgarse).")
                                        lowWalkTicks = 0
                                end
                        else
                                lowWalkTicks = 0
                                if typeof(w) ~= "number" then
                                        stats:SetAttribute("walkingSpeed", 16)
                                        if humanoid.WalkSpeed < 10 then
                                                humanoid.WalkSpeed = 16
                                        end
                                end
                        end
                        local r = stats:GetAttribute("runningSpeed")
                        if typeof(r) ~= "number" then
                                stats:SetAttribute("runningSpeed", 30)
                        elseif r > 0 and r < 20 then
                                stats:SetAttribute("runningSpeed", 30)
                        end
                        if stats:GetAttribute("canRun") == nil then
                                stats:SetAttribute("canRun", true)
                        end
                        if stats:GetAttribute("canMove") == nil then
                                stats:SetAttribute("canMove", true)
                        end
                        if stats:GetAttribute("canJump") == nil then
                                stats:SetAttribute("canJump", true)
                        end
                        -- [S43] SALTO: stats.jumpPower es lo que lee el restaurador del
                        -- juego (movement.luau) para devolver el salto tras un stun; sin
                        -- el atributo, el restore falla y el salto queda en 0 SIEMPRE.
                        local j = stats:GetAttribute("jumpPower")
                        if typeof(j) ~= "number" or j <= 0 then
                                j = 60
                                stats:SetAttribute("jumpPower", j)
                        end
                        -- [S43] JumpPower del proxy muerto sin causa legitima: el servidor
                        -- del juego lo pone a 0 al aturdir y SOLO el cliente del juego lo
                        -- restaura (si ese flujo esta roto, nadie). Autocura aquí.
                        if humanoid.JumpPower <= 0
                                and character:GetAttribute("IsSuperForm") ~= true
                                and not character:HasTag("Super")
                                and stats:GetAttribute("canJump") ~= false then
                                humanoid.UseJumpPower = true
                                humanoid.JumpPower = j
                                warn(PREFIX .. " ⚠ SALTO AUTOCURADO: JumpPower 0 -> " .. string.format("%.0f", j) .. " (el stun del servidor no fue restaurado por el juego).")
                        end
                end

                -- [S42] rig root robusto: reintentar la busqueda profunda si
                -- bindRig no lo encontro (arregla "Rig offset: SIN RIG")
                if rigRef and (not rigRootRef or not rigRootRef.Parent) then
                        local root = rigRef:FindFirstChild("HumanoidRootPart", true) or rigRef.PrimaryPart
                        if root and root:IsA("BasePart") and root.Parent then
                                rigRootRef = root
                                log("Rig root encontrado (busqueda profunda): " .. root:GetFullName())
                        end
                end

                -- panel: valores vivos
                latest.state = tostring(humanoid:GetState())
                latest.speed = string.format("%.1f", hSpeed)
                local target = 0
                local running = false
                if stats then
                        running = stats:GetAttribute("isRunning") == true
                        target = running and stats:GetAttribute("runningSpeed") or stats:GetAttribute("walkingSpeed")
                end
                latest.target = moving and (tostring(target) .. (running and " (run)" or " (walk)")) or "-"

                -- [S43+S44] fila Salto: JumpPower vivo + spec de stats + MODO
                -- (UseJumpPower=false = el JumpPower se ignora) + JumpHeight +
                -- estado del Humanoid del rig (el pin del salto)
                do
                        local jpLive = humanoid.JumpPower
                        local jpStat = stats and stats:GetAttribute("jumpPower")
                        local jpSpecText = typeof(jpStat) == "number" and string.format("%.0f", jpStat) or "nil"
                        local ujpText = humanoid.UseJumpPower == true and "UJP ok" or "UJP OFF!!"
                        local jhText = string.format("JH %.1f", humanoid.JumpHeight)
                        local rigHumText = (rigHumanoidRef and rigHumanoidRef.Parent) and tostring(rigHumanoidRef:GetState()) or "sin rig"
                        if jpLive <= 0 then
                                latest.jump = string.format("%.0f !! BLOQUEADO (spec %s, %s, %s)", jpLive, jpSpecText, ujpText, jhText)
                        else
                                latest.jump = string.format("%.0f (spec %s, %s, %s, rig %s)", jpLive, jpSpecText, ujpText, jhText, rigHumText)
                        end
                end
                -- [S42] panel: estado del flujo TD y stats vivos
                local hasLeg1 = character:FindFirstChild("leg1") ~= nil
                local wired = isGameSprintWired()
                if wired and hasLeg1 then
                        latest.flujo = "OK (TD cableado)"
                elseif hasLeg1 then
                        latest.flujo = "legs OK, sin boton run (respaldo)"
                else
                        latest.flujo = "sin leg1 (respaldo activo)"
                end
                if stats then
                        local wLine = stats:GetAttribute("walkingSpeed")
                        local rLine = stats:GetAttribute("runningSpeed")
                        latest.statsLine = string.format(
                                "w=%s r=%s corriendo=%s",
                                typeof(wLine) == "number" and string.format("%.0f", wLine) or "nil",
                                typeof(rLine) == "number" and string.format("%.0f", rLine) or "nil",
                                tostring(stats:GetAttribute("isRunning") == true)
                        )
                else
                        latest.statsLine = "sin stats"
                end

                -- [S57] fila Cuerpo colision: grupo fantasma (proteccion real) o
                -- barrido de respaldo
                if rigRef then
                        if #ghostInfo.unprotected == 0 then
                                latest.ghost = string.format("grupo fantasma (%d partes)", ghostInfo.protectedCount)
                        else
                                latest.ghost = string.format("SIN GRUPO: barrido (%d partes)", #ghostInfo.unprotected)
                        end
                else
                        latest.ghost = "-"
                end

                latest.ground = tostring(humanoid.FloorMaterial)

                local ray = Workspace:Raycast(hrp.Position, Vector3.new(0, -8, 0), groundRayParams)
                local slope = ray and math.deg(math.acos(math.clamp(ray.Normal.Y, -1, 1))) or -1
                latest.slope = string.format("%.1f", slope)

                -- [v2] Hip del PROXY + baseline (fisica invisible del avatar)
                local attrHip = kitAttr(character, "DanteBaselineHip")
                if attrHip then
                        baselineHip = attrHip
                end
                if math.abs(humanoid.HipHeight - baselineHip) > 0.05 then
                        latest.hip = string.format("%.3f !! base %.3f", humanoid.HipHeight, baselineHip)
                else
                        latest.hip = string.format("%.3f (base %.3f)", humanoid.HipHeight, baselineHip)
                end

                -- [v2] CUERPO de Dante: el HipHeight del rig R15 (el 2.2 de la spec)
                if rigHumanoidRef and rigHumanoidRef.Parent then
                        local h = rigHumanoidRef.HipHeight
                        if rigSpecHip and math.abs(h - rigSpecHip) > 0.05 then
                                latest.cuerpo = string.format("%.3f ALTERADO (debe %.3f)", h, rigSpecHip)
                        else
                                latest.cuerpo = string.format("%.3f OK (root %.2f)", h, rigRootRef and rigRootRef.Size.Y or 0)
                        end
                else
                        latest.cuerpo = "SIN RIG"
                end

                -- [v2] PIES: la formula completa HRP del rig -> suelo
                if rigHumanoidRef and rigRootRef and rigRootRef.Parent then
                        latest.pies = string.format(
                                "%.3f (=%.2f+%.2f/2)",
                                rigHumanoidRef.HipHeight + rigRootRef.Size.Y * 0.5,
                                rigHumanoidRef.HipHeight,
                                rigRootRef.Size.Y
                        )
                else
                        latest.pies = "-"
                end

                if rigRootRef and rigRootRef.Parent then
                        local offset = (rigRootRef.Position - hrp.Position).Magnitude
                        latest.rigOffset = string.format("%.3f", offset)
                        if offset > 0.2 and os.clock() - lastDefaseAlert > 3 then
                                lastDefaseAlert = os.clock()
                                alert(string.format("DEFASE soldadura: el rig esta a %.3f studs del HRP del proxy", offset))
                        end
                else
                        latest.rigOffset = "SIN RIG"
                end

                -- [S47] fila Anim: el animador es EXTERNO (StarterGui > client >
                -- DanteAnimator): NO hace falta ningun script dentro del rig.
                -- Muestra el build que reporta el rig (p.ej. "S50-ext" = externo,
                -- "S46" = interno del rig) y avisa si no hay NINGUNO.
                local animatorChild = rigRef and rigRef:FindFirstChild("DanteAnimate")
                local animBuild = rigRef and (rigRef:GetAttribute("DanteAnimateBuild") or rigRef:GetAttribute("TheKitAnimateBuild"))
                local animState = rigRef and (rigRef:GetAttribute("DanteAnimState") or rigRef:GetAttribute("TheKitAnimState"))
                if animBuild then
                        latest.anim = (animState or "?") .. " · " .. tostring(animBuild)
                elseif rigRef and animatorChild then
                        -- hay un interno pero nunca reporto build: viejo/roto
                        latest.anim = (animState or "-") .. " · interno sin build"
                        if os.clock() - lastAnimatorAlert > 10 then
                                lastAnimatorAlert = os.clock()
                                alert("DanteAnimate interno SIN build (S40 viejo/roto): instala el animador EXTERNO (LocalScript 'DanteAnimator' en StarterGui > client, zip S50) — el externo lo apaga y toma el mando.")
                        end
                elseif rigRef then
                        -- gracia de 6s: el externo tarda unos segundos en
                        -- encontrar el rig (replicacion) y leer el dataStorage
                        if os.clock() - monitorStartedAt < 6 then
                                latest.anim = "esperando..."
                        else
                                latest.anim = "SIN ANIMADOR"
                                if os.clock() - lastAnimatorAlert > 10 then
                                        lastAnimatorAlert = os.clock()
                                        alert("SIN ANIMADOR: falta el animador EXTERNO (crear LocalScript 'DanteAnimator' en StarterGui > client y pegarle el del zip S50). Ya NO se pega nada dentro del rig -> cuerpo en pose T.")
                                end
                        end
                else
                        latest.anim = "-"
                end
                if animState then
                        local mismatch = nil
                        if moving and hSpeed > 5 and animState == "idle" then
                                mismatch = "moviendose a " .. string.format("%.1f", hSpeed) .. " con anim idle"
                        elseif not moving and hSpeed < 1 and (animState == "walk" or animState == "run") then
                                mismatch = "parado con anim " .. animState
                        end
                        if mismatch and os.clock() - lastDefaseAlert > 3 then
                                lastDefaseAlert = os.clock()
                                log("DEFASE animacion: " .. mismatch)
                        end
                end

                -- atasco: input activo pero velocidad ~0 (la cuna de pendientes)
                if moving and hSpeed < 1 and not isFrozen then
                        stuckAccumulator += 0.1
                        -- [S57] ESCALON: altura real del obstaculo delante (rayos
                        -- horizontales a varias alturas sobre los pies). Si el
                        -- obstaculo es MAS BAJO que HipHeight y aun asi se atasca,
                        -- el que choca es el CUERPO (grupo fantasma ausente).
                        local lowBound, highBound = scanObstacleAhead()
                        local maxStep = humanoid.HipHeight
                        latest.stuck = string.format("%.1fs", stuckAccumulator)
                        if lowBound >= 0 then
                                latest.stuck = string.format("%.1fs (obstaculo %.1f-%.1f, sube hasta %.1f)", stuckAccumulator, lowBound, highBound, maxStep)
                        end
                        if stuckAccumulator > 1.5 then
                                local clase, extra = classifySlope(slope)
                                local stepText
                                if lowBound < 0 then
                                        stepText = " | ESCALON: ningun obstaculo delante a la altura del cuerpo (no es un escalon: revisa friccion, suelo o otra fuerza)"
                                elseif lowBound >= OBSTACLE_HEIGHTS[#OBSTACLE_HEIGHTS] then
                                        stepText = " | ESCALON: pared o escalon de MAS de 4 studs delante (salta o rodea)"
                                elseif lowBound >= maxStep then
                                        stepText = string.format(" | ESCALON: obstaculo de %.2f a %.2f studs, MAS ALTO que el paso del proxy (%.2f): es normal, hay que saltar", lowBound, highBound, maxStep)
                                elseif highBound <= maxStep then
                                        stepText = string.format(" | ESCALON: obstaculo de %.2f a %.2f studs, mas BAJO que el paso del proxy (%.2f) -> BUG REAL: el CUERPO esta chocando (revisa 'Cuerpo colision' en el panel)", lowBound, highBound, maxStep)
                                else
                                        stepText = string.format(" | ESCALON: obstaculo de %.2f a %.2f studs, justo en el limite del paso del proxy (%.2f)", lowBound, highBound, maxStep)
                                end
                                alert(string.format(
                                        "ATASCADO/%s: input moviendo, velocidad %.2f, suelo %s, pendiente %.1f, estado %s%s%s",
                                        clase,
                                        hSpeed,
                                        tostring(humanoid.FloorMaterial),
                                        slope,
                                        tostring(humanoid:GetState()),
                                        extra,
                                        stepText
                                ))
                                stuckAccumulator = 0
                        end
                else
                        stuckAccumulator = 0
                        latest.stuck = "-"
                end

                refreshPanel()
        end)
end

-- --------------------------------------------------------- activacion ------
local pendingTagConnection = nil

local function watchCharacter(character)
        if isMonitoredCharacter(character) then
                startMonitoring(character)
                return
        end
        if pendingTagConnection then
                pcall(function()
                        pendingTagConnection:Disconnect()
                end)
                pendingTagConnection = nil
        end
        -- [S75] una sola conexion por personaje que escucha los dos tags
        local function onTagged(tagged)
                if tagged == character then
                        if pendingTagConnection then
                                pendingTagConnection:Disconnect()
                                pendingTagConnection = nil
                        end
                        startMonitoring(character)
                end
        end
        local first = true
        for _, tagName in ipairs(MONITORED_TAGS) do
                local connection = CollectionService:GetInstanceAddedSignal(tagName):Connect(onTagged)
                if first then
                        pendingTagConnection = connection
                        first = false
                else
                        table.insert(connections, connection)
                end
        end
end

LocalPlayer.CharacterAdded:Connect(function(character)
        watchCharacter(character)
end)

LocalPlayer.CharacterRemoving:Connect(function()
        stopMonitoring()
end)

if LocalPlayer.Character then
        watchCharacter(LocalPlayer.Character)
end

print("[DANTE-DEBUG] Monitor de movimiento de Dante y The Kit (cliente S75) cargado. Panel: F8. Logs/avisos: workspace:SetAttribute('DanteDebug', false). S57: el cuerpo del rig va en el grupo fantasma (verificado aqui; barrido de respaldo solo si falta), el HRP del proxy tiene la base en la cadera real (HipHeight = Hip del cuerpo) y el aviso de ATASCADO mide la altura real del escalon delante. S50: todo salto usa la animacion jump. S44: el Humanoid del rig se neutraliza EN CLIENTE (era el pin que mataba el salto). El GUARDIAN de stats, el SPRINT DE RESPALDO, el GUARDIAN DE SALTO y la NEUTRALIZACION DEL RIG siguen activos aunque el debug este apagado.")
