-- [SESION 21E→21F] SISTEMA DEBUG DE DANTE v2 (CLIENTE) — "¿por qué no salto?"
-- v2: TRAZADOR DE FRAMES. El panel v1 (4 Hz) no puede ver una carrera a nivel
--     frame: la señal Jumping dispara (por eso "detecta el salto" y suena) pero
--     el ESTADO puede ser deshabilitado/revertido en el mismo frame y el impulso
--     nunca se aplica. El trampolín sube porque escribe velocidad POR FUERA de
--     la máquina de estados (su propio comentario: "el Humanoid en Running fija
--     su velocidad Y a 0 y le ganaba el pulso" — MISMO bug, otra puerta).
-- ==============================================================================
-- QUÉ ES: diagnóstico EN VIVO del salto de Dante, 100% SOLO LECTURA (jamás
-- escribe en el Humanoid, en stats ni en nada del personaje; verificado por
-- script: 0 escrituras). No arregla: EXPLICA. Nada depende de él.
--
-- CAPAS:
--  1. PANEL HUD (arriba-izquierda, arrastrable, solo con tag "pursuitcore"):
--     veredicto SALTO OK / SALTO BLOQUEADO + las 13 compuertas + CULPABLE.
--  2. TRAZADOR DE FRAMES [NUEVO v2]: al dispararse la señal Jumping captura
--     22 frames de Heartbeat (~0.37 s) con TODO lo que decide el salto:
--     estado del humanoid, estado Jumping habilitado, JumpPower, velocidad Y,
--     canJump y suelo. Al terminar, AUTODIAGNÓSTICO por firma:
--       FIRMA A: el estado Jumping fue DESACTIVADO a nivel frame (writers
--                conocidos: default.luau handler de canJump — deshabilita en
--                CUALQUIER cambio con cooldown activo — y el cooldown 1.8 s).
--                El guard re-habilita cada 0.5 s: salto solo cuando el input
--                cae en la ventana habilitada ("rara ocasión sí salta").
--       FIRMA B: canJump=false o JumpPower=0 JUSTO en el frame del salto
--                (writers: movement.luau canJump=false→JumpPower=0; el
--                InputControl copiado de PursuitCore, caja negra).
--       FIRMA C: el estado SÍ entró (Jumping/Freefall) pero la velocidad Y
--                nunca despegó — impulso cancelado en el frame (el bug del
--                trampolín: Running clava Y=0).
--       FIRMA D: salto REAL (velocidad Y máxima > 8).
--       FIRMA E: señal disparada, todo en verde, y la máquina de estados
--                ignoró el salto (input no llegó al Humanoid correcto).
--  3. LOG de eventos con hora (ring 120): saltos, despegues, cambios de
--     canJump/canMove/isDead/isDowned/isStunned, JumpPower/UseJumpPower,
--     knockback, muertes, transiciones de estado durante el trazado.
--     Prefijo [DANTE-DEBUG] en consola.
--
-- TECLAS: F9 ocultar/mostrar panel · F8 imprimir REPORTE COMPLETO (compuertas
-- + último trazado frame a frame + eventos, listo para copiar/pegar).
--
-- Rollback: borrar este archivo. Nada más.
-- ==============================================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService") -- [S28] faltaba en S27: los tags salian vacios por un error tragado por pcall

local localPlayer = Players.LocalPlayer

-- ============================== CONFIG ======================================
local PREFIX = "[DANTE-DEBUG] "
local PANEL_REFRESH = 0.25 -- s: refresco del HUD (4/seg)
local LOG_MAX = 120 -- eventos en memoria
local FAIL_QUIET = 1.0 -- s sin despegarse = salto fallido

-- Trazador: 22 frames ~ 0.37 s a 60 fps (cubre la señal + impulso + pifia)
local TRACE_FRAMES = 22
local TRACE_WINDOW = 0.4 -- s (tope de tiempo por si los fps caen)
local TRACE_COOLDOWN = 0.3 -- s entre trazados (mantener Space no spamea)
local LIFTOFF_VEL = 8 -- velocidad Y que cuenta como despegue real

local LEGIT_TAGS = { "downed", "stunned", "dead", "knocked", "grabbed", "ragdolled" }

-- ============================== ESTADO ======================================
local logRing = {}
local logIdx = 0
local panel, panelRoot = nil, nil
local verdictLabel, gatesLabel, hintLabel, traceLabel = nil, nil, nil, nil
local panelVisible = true
local lastGateSnapshot = ""
local jumpAttemptAt = nil
local lastFailReport = 0
local lastTraceVerdict = "— (todavía no saltaste con el panel activo)"
local lastTraceLines = {} -- frames del último trazado (para el reporte F8)

local function logEvent(text: string, silent: boolean?)
	logIdx += 1
	logRing[(logIdx % LOG_MAX) + 1] = { t = os.clock(), text = text }
	if not silent then
		print(PREFIX .. text)
	end
end

-- Nombre corto de estado para las líneas del trazado
local STATE_SHORT = {
	[Enum.HumanoidStateType.Running] = "RUN",
	[Enum.HumanoidStateType.Jumping] = "JMP",
	[Enum.HumanoidStateType.Freefall] = "FALL",
	[Enum.HumanoidStateType.Landed] = "LAND",
	[Enum.HumanoidStateType.Climbing] = "CLMB",
	[Enum.HumanoidStateType.Physics] = "PHYS",
	[Enum.HumanoidStateType.Swimming] = "SWIM",
	[Enum.HumanoidStateType.Ragdoll] = "RAGD",
	[Enum.HumanoidStateType.FallingDown] = "FALLDN",
	[Enum.HumanoidStateType.GettingUp] = "GETUP",
	[Enum.HumanoidStateType.Dead] = "DEAD",
	[Enum.HumanoidStateType.Seated] = "SIT",
	[Enum.HumanoidStateType.PlatformStanding] = "PSTAND",
}
local function stateShort(state): string
	return STATE_SHORT[state] or (tostring(state):match("%w+%.?%w*$") or "?")
end

-- ====================== LECTURA DE COMPUERTAS (solo lectura) ================
local function readGates(character: Instance, humanoid: Humanoid, hrp: BasePart)
	local gates = {}
	local stats = localPlayer.PlayerGui:FindFirstChild("stats")

	table.insert(gates, {
		name = "1. Vida > 0",
		ok = humanoid.Health > 0,
		detail = string.format("Health=%.1f", humanoid.Health),
	})

	local activeLegit = {}
	for _, tag in ipairs(LEGIT_TAGS) do
		if character:HasTag(tag) then
			table.insert(activeLegit, tag)
		end
	end
	table.insert(gates, {
		name = "2. Sin estado legítimo",
		ok = #activeLegit == 0,
		detail = #activeLegit > 0 and ("tag: " .. table.concat(activeLegit, ",")) or "sin tags",
	})

	table.insert(gates, {
		name = "3. Cuerpo sin anclar",
		ok = not hrp.Anchored,
		detail = "HRP.Anchored=" .. tostring(hrp.Anchored),
	})

	local canMove = stats and stats:GetAttribute("canMove")
	table.insert(gates, {
		name = "4. Movimiento habilitado",
		ok = canMove ~= false,
		detail = "stats.canMove=" .. (canMove == nil and "nil" or tostring(canMove)),
	})

	for _, attrName in ipairs({ "isDead", "isDowned", "isStunned" }) do
		local v = stats and stats:GetAttribute(attrName)
		table.insert(gates, {
			name = string.format("5. stats.%s = false", attrName),
			ok = v ~= true,
			detail = attrName .. "=" .. (v == nil and "nil" or tostring(v)),
		})
	end

	table.insert(gates, {
		name = "8. UseJumpPower = true",
		ok = humanoid.UseJumpPower ~= false,
		detail = "UseJumpPower=" .. tostring(humanoid.UseJumpPower),
	})

	local jpAttr = stats and stats:GetAttribute("jumpPower")
	table.insert(gates, {
		name = "9. JumpPower > 0",
		ok = humanoid.JumpPower > 0,
		detail = string.format("JumpPower=%.1f (stats.jumpPower=%s)", humanoid.JumpPower,
			jpAttr == nil and "nil" or string.format("%.0f", jpAttr)),
	})

	local canJump = stats and stats:GetAttribute("canJump")
	table.insert(gates, {
		name = "10. stats.canJump = true",
		ok = canJump ~= false,
		detail = "canJump=" .. (canJump == nil and "nil" or tostring(canJump)),
	})

	local jumpingEnabled = humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping)
	table.insert(gates, {
		name = "11. Estado Jumping activo",
		ok = jumpingEnabled,
		detail = "Jumping=" .. (jumpingEnabled and "ON" or "OFF (cooldown 1.8s o canJump=false)"),
	})

	local onFloor = humanoid.FloorMaterial ~= Enum.Material.Air
	local kb = hrp:FindFirstChild("knockback") or hrp:FindFirstChild("knockbackOrientation")
	table.insert(gates, {
		name = "12. En suelo, sin knockback",
		ok = onFloor and not kb,
		detail = string.format("suelo=%s knockback=%s", onFloor and "sí" or "aire", kb and "ACTIVO" or "no"),
	})

	table.insert(gates, {
		name = "13. De pie, controles OK",
		ok = not humanoid.PlatformStand and not (humanoid.Sit and humanoid.SeatPart == nil),
		detail = string.format("PlatformStand=%s Sit=%s", tostring(humanoid.PlatformStand), tostring(humanoid.Sit)),
	})

	return gates, stats
end

-- ====================== CLASIFICADOR DE FIRMAS (puro) =======================
-- Analiza los frames capturados y devuelve { firma, veredicto, ayuda }.
-- ORDEN de decisión: D (real) > C (entró pero cancelado) > A (estado apagado)
-- > B (atributos a 0 en frame) > E (ignorado con todo verde).
local function classifyTrace(frames)
	local enteredJumpState = false
	local maxVelY = 0
	local maxJh = 0 -- [S28] pico de JumpHeight en el trazado
	local disabledAtFrame = nil -- primer frame con estado Jumping DEShabilitado
	local canJumpFalseAtFrame = nil
	local jpZeroAtFrame = nil
	local leftGround = false

	for i, f in ipairs(frames) do
		if f.state == Enum.HumanoidStateType.Jumping or f.state == Enum.HumanoidStateType.Freefall then
			enteredJumpState = true
		end
		if f.velY > maxVelY then
			maxVelY = f.velY
		end
		if (f.jh or -1) > maxJh then
			maxJh = f.jh
		end
		if not f.floor then
			leftGround = true
		end
		if disabledAtFrame == nil and f.enabled == false then
			disabledAtFrame = i
		end
		if canJumpFalseAtFrame == nil and f.canJump == false then
			canJumpFalseAtFrame = i
		end
		if jpZeroAtFrame == nil and (f.jp or 0) <= 0 then
			jpZeroAtFrame = i
		end
	end

	if maxVelY >= LIFTOFF_VEL or leftGround then
		return {
			firma = "D",
			veredicto = string.format("SALTO REAL ✔ (vel Y máx=%.1f)", maxVelY),
			ayuda = "El impulso físico se aplicó. Si aun así no lo ves subir, es colisión/anclaje visual, no el salto.",
		}
	end

	-- [S28] FIRMA F: espejismo UseJumpPower. Con UseJumpPower=false el motor
	-- salta segun JumpHeight; si JumpHeight=0 el impulso es CERO aunque
	-- JumpPower muestre 60. La señal entra, el estado entra, la física no.
	local useJpFalseAt = nil
	local jhZeroAt = nil
	local pinYAt = nil
	for i, f in ipairs(frames) do
		if useJpFalseAt == nil and f.useJP == false then
			useJpFalseAt = i
		end
		if jhZeroAt == nil and (f.jh or -1) <= 0.01 then
			jhZeroAt = i
		end
		if pinYAt == nil and f.pinY then
			pinYAt = i
		end
	end
	if useJpFalseAt ~= nil or jhZeroAt ~= nil then
		return {
			firma = "F",
			veredicto = string.format("ESPEJISMO DE SALTO (UseJumpPower=false en f%s, JumpHeight=%.1f) — impulso real 0",
				useJpFalseAt and tostring(useJpFalseAt) or "-", maxJh),
			ayuda = "El motor salta por JumpHeight (no por JumpPower) cuando UseJumpPower=false. Con JumpHeight en 0, JumpPower=60 es un número muerto: la señal entra, el estado Jumping entra, pero el impulso físico es cero. El guard S28 lo repara en vivo (UseJumpPower=true + JumpPower oficial).",
		}
	end
	if pinYAt ~= nil then
		return {
			firma = "G",
			veredicto = string.format("CONSTRAINT CLAVANDO VELOCIDAD Y (desde f%s: %s)",
				tostring(pinYAt), frames[pinYAt] and frames[pinYAt].pinY or "?"),
			ayuda = "Un LinearVelocity/BodyVelocity del HRP tiene fuerza en Y y velocidad Y=0: cada frame anula el impulso del salto. El guard S28 lo desactiva durante el intento de salto (con aviso en consola).",
		}
	end
	if enteredJumpState then
		return {
			firma = "C",
			veredicto = string.format("ESTADO ENTRÓ PERO IMPULSO CANCELADO (vel Y máx=%.1f)", maxVelY),
			ayuda = "El humanoid pasó a Jumping/Freefall pero la velocidad Y nunca despegó. Revisa useJP/jh/pinY en los frames: si useJP=false o jh=0 es FIRMA F (espejismo), si pinY=... es FIRMA G (constraint). Si todo está verde, es el bug del trampolín (Running clava velY=0).",
		}
	end

	if disabledAtFrame ~= nil then
		return {
			firma = "A",
			veredicto = string.format("ESTADO JUMPING DESACTIVADO EN EL FRAME %d DE %d", disabledAtFrame, #frames),
			ayuda = "La señal de salto se disparó, pero el estado Jumping fue apagado a nivel frame. Writers conocidos: (1) default.luau — su handler de canJump deshabilita el estado en CUALQUIER cambio del atributo una vez que saltaste (aunque el cambio sea a true, si el cooldown 1.8 s está activo); (2) el cooldown de 1.8 s post-aterrizaje del propio TD; (3) el InputControl copiado de PursuitCore (Backpack) escribe canJump. El guard re-habilita cada 0.5 s: por eso salta SOLO a veces — el input gana la carrera únicamente cuando cae en la ventana habilitada.",
		}
	end

	if canJumpFalseAtFrame ~= nil or jpZeroAtFrame ~= nil then
		return {
			firma = "B",
			veredicto = string.format("ATRIBUTO MUERTO EN EL FRAME DEL SALTO (canJump=false en f%s, JumpPower=0 en f%s)",
				canJumpFalseAtFrame and tostring(canJumpFalseAtFrame) or "-",
				jpZeroAtFrame and tostring(jpZeroAtFrame) or "-"),
			ayuda = "canJump se puso en false o JumpPower en 0 justo en el frame del impulso. Writers conocidos: movement.luau (canJump=false → JumpPower=0 en el mismo callback) y el InputControl copiado de PursuitCore (ReplicatedStorage.CharacterMovesets, caja negra) que escribe canJump.",
		}
	end

	return {
		firma = "E",
		veredicto = "SEÑAL DISPARADA Y MÁQUINA DE ESTADOS LA IGNORÓ (todo verde)",
		ayuda = "Todo estaba habilitado y aún así el humanoid nunca entró a Jumping. Sospechar del input: ¿llega al Humanoid del proxy o lo está recibiendo otro humanoid (el rig titere)? Revisar que la cámara/controles apunten al Character real.",
	}
end

-- ============================ PANEL HUD =====================================
local function buildPanel()
	local gui = Instance.new("ScreenGui")
	gui.Name = "DanteDebugPanel"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 9000
	gui.Parent = localPlayer:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.Name = "Main"
	frame.AnchorPoint = Vector2.new(0, 0)
	frame.Position = UDim2.new(0, 8, 0, 8)
	frame.Size = UDim2.new(0, 320, 0, 412)
	frame.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(70, 70, 90)
	stroke.Transparency = 0.4
	stroke.Parent = frame

	verdictLabel = Instance.new("TextLabel")
	verdictLabel.Name = "Veredicto"
	verdictLabel.Size = UDim2.new(1, -16, 0, 34)
	verdictLabel.Position = UDim2.new(0, 8, 0, 6)
	verdictLabel.BackgroundTransparency = 1
	verdictLabel.Font = Enum.Font.Code
	verdictLabel.TextSize = 20
	verdictLabel.TextXAlignment = Enum.TextXAlignment.Left
	verdictLabel.TextColor3 = Color3.fromRGB(120, 255, 140)
	verdictLabel.Text = "SALTO OK"
	verdictLabel.Parent = frame

	gatesLabel = Instance.new("TextLabel")
	gatesLabel.Name = "Compuertas"
	gatesLabel.Size = UDim2.new(1, -16, 1, -142)
	gatesLabel.Position = UDim2.new(0, 8, 0, 44)
	gatesLabel.BackgroundTransparency = 1
	gatesLabel.Font = Enum.Font.Code
	gatesLabel.TextSize = 12
	gatesLabel.TextXAlignment = Enum.TextXAlignment.Left
	gatesLabel.TextYAlignment = Enum.TextYAlignment.Top
	gatesLabel.TextWrapped = true
	gatesLabel.RichText = true
	gatesLabel.TextColor3 = Color3.fromRGB(210, 210, 220)
	gatesLabel.Text = ""
	gatesLabel.Parent = frame

	-- [v2] Último trazado: firma + veredicto (2 líneas)
	traceLabel = Instance.new("TextLabel")
	traceLabel.Name = "Trazador"
	traceLabel.Size = UDim2.new(1, -16, 0, 46)
	traceLabel.Position = UDim2.new(0, 8, 1, -78)
	traceLabel.BackgroundTransparency = 1
	traceLabel.Font = Enum.Font.Code
	traceLabel.TextSize = 11
	traceLabel.TextXAlignment = Enum.TextXAlignment.Left
	traceLabel.TextYAlignment = Enum.TextYAlignment.Top
	traceLabel.TextWrapped = true
	traceLabel.TextColor3 = Color3.fromRGB(255, 210, 120)
	traceLabel.Text = "TRAZADOR: —"
	traceLabel.Parent = frame

	hintLabel = Instance.new("TextLabel")
	hintLabel.Name = "Hint"
	hintLabel.Size = UDim2.new(1, -16, 0, 22)
	hintLabel.Position = UDim2.new(0, 8, 1, -28)
	hintLabel.BackgroundTransparency = 1
	hintLabel.Font = Enum.Font.Code
	hintLabel.TextSize = 11
	hintLabel.TextXAlignment = Enum.TextXAlignment.Left
	hintLabel.TextColor3 = Color3.fromRGB(130, 130, 150)
	hintLabel.Text = "F9 ocultar · F8 reporte en consola"
	hintLabel.Parent = frame

	local dragging, dragStart, startPos = false, nil, nil
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
		end
	end)
	frame.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch)
		then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)

	panelRoot, panel = gui, frame
end

local function renderGates(gates)
	local allOk, firstBad = true, nil
	for _, g in ipairs(gates) do
		if not g.ok then
			allOk = false
			if not firstBad then
				firstBad = g
			end
		end
	end

	if allOk then
		verdictLabel.Text = "SALTO OK — todas las compuertas abiertas"
		verdictLabel.TextColor3 = Color3.fromRGB(120, 255, 140)
	else
		verdictLabel.Text = "SALTO BLOQUEADO"
		verdictLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
	end

	local lines = {}
	for _, g in ipairs(gates) do
		local mark = g.ok and "OK" or "XX"
		table.insert(lines, string.format(
			'<font color="#%s">%s</font> %s <font color="#888899">— %s</font>',
			(g.ok and "82dc8c" or "ff6e6e"), mark, g.name, g.detail
		))
	end
	if firstBad then
		table.insert(lines, "")
		table.insert(lines, string.format(
			'<font color="#ff6e6e">>>> CULPABLE: %s (%s)</font>',
			firstBad.name, firstBad.detail
		))
	end
	gatesLabel.Text = table.concat(lines, "\n")

	return allOk, firstBad
end

-- ============================ REPORTE =======================================
local function buildReport(gates, firstBad): string
	local parts = { "[DANTE-DEBUG REPORTE] " .. localPlayer.Name .. " — " .. os.date("%H:%M:%S") }
	for _, g in ipairs(gates) do
		table.insert(parts, string.format("%s %s [%s] %s",
			g.ok and "OK" or "XX", g.name, g.detail, g.ok and "" or "<-- CULPABLE"))
	end
	if not firstBad then
		table.insert(parts, "VEREDICTO COMPUERTAS: TODAS ABIERTAS")
	end
	table.insert(parts, "--- Último trazado de frames (firma " .. (lastTraceVerdict:match("^FIRMA (%a)") or "?") .. ") ---")
	for _, line in ipairs(lastTraceLines) do
		table.insert(parts, line)
	end
	table.insert(parts, lastTraceVerdict)
	table.insert(parts, "--- Últimos eventos ---")
	local shown = math.min(LOG_MAX, logIdx)
	for i = shown, 1, -1 do
		local entry = logRing[((logIdx - (shown - i)) % LOG_MAX) + 1]
		if entry then
			table.insert(parts, string.format("%s | %s",
				os.date("%H:%M:%S", math.floor(entry.t)), entry.text))
		end
	end
	return table.concat(parts, "\n")
end

local function currentGates()
	local character = localPlayer.Character
	if not character or not character.Parent then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not hrp or not hrp:IsA("BasePart") then
		return nil
	end
	return readGates(character, humanoid, hrp)
end

local function printReport()
	local gates = currentGates()
	if not gates then
		logEvent("REPORTE: sin personaje activo (¿en respawn?)")
		return
	end
	local _, firstBad = renderGates(gates)
	print(PREFIX .. "REPORTE COMPLETO (copiá y pegá esto al chat):\n" .. buildReport(gates, firstBad))
end

-- ============================ TRAZADOR DE FRAMES ============================
local tracing = false
local traceCooldownUntil = 0

local function startTrace(character: Instance, humanoid: Humanoid, hrp: BasePart)
	if tracing or os.clock() < traceCooldownUntil then
		return
	end
	tracing = true
	local traceStart = os.clock()
	local stats = localPlayer.PlayerGui:FindFirstChild("stats")
	local frames = {}
	local finished = false

	local function finish()
		if finished then
			return
		end
		finished = true
		traceCooldownUntil = os.clock() + TRACE_COOLDOWN
		tracing = false

		if #frames < 3 then
			-- personaje destruido a mitad de trazado: no concluye nada
			return
		end

		local result = classifyTrace(frames)
		lastTraceVerdict = string.format("FIRMA %s: %s — %s", result.firma, result.veredicto, result.ayuda)

		-- líneas frame a frame (para el HUD corto y el reporte F8 completo)
		lastTraceLines = {}
		for i, f in ipairs(frames) do
			table.insert(lastTraceLines, string.format(
				"f%02d +%03dms %s en=%d jp=%.0f velY=%+.1f canJump=%s suelo=%s useJP=%s jh=%.1f hip=%.2f anc=%s%s",
				i, math.floor((f.t - traceStart) * 1000), stateShort(f.state),
				f.enabled and 1 or 0, f.jp or 0, f.velY,
				f.canJump == nil and "n/d" or tostring(f.canJump),
				f.floor and "sí" or "no",
				f.useJP == nil and "?" or tostring(f.useJP),
				f.jh or -1, f.hip or -1, f.anc and "SÍ" or "no",
				(f.pinY and (" pinY=" .. f.pinY) or "")
			))
		end

		-- [SESION 27] CONTEXTO DEL CHARACTER antes de los frames: la proxima
		-- captura es concluyente por si sola (tags, atributo del puente, clase).
		local ctxChar = character
		local ctxTags = {}
		pcall(function()
			ctxTags = CollectionService:GetTags(ctxChar)
		end)
		local ctxOk, ctxAdapter = pcall(function()
			return ctxChar:GetAttribute("HasPursuitAdapter")
		end)
		local ctxHum = ctxChar and ctxChar:FindFirstChildOfClass("Humanoid")
		local ctxHrp = ctxChar and ctxChar:FindFirstChild("HumanoidRootPart")
		local ctxUseJP, ctxJh, ctxHip = "?", "?", "?"
		pcall(function()
			ctxUseJP = tostring(ctxHum.UseJumpPower)
			ctxJh = string.format("%.1f", ctxHum.JumpHeight)
			ctxHip = string.format("%.2f", ctxHum.HipHeight)
		end)
		print(PREFIX .. string.format(
			"CONTEXTO: char='%s' clase=%s adapter=%s tags=[%s] keepJumpActive-entra=%s | useJP=%s jh=%s hip=%s anc=%s",
			tostring(ctxChar and ctxChar.Name), tostring(ctxChar and ctxChar.ClassName),
			tostring(ctxOk and ctxAdapter or "?"),
			table.concat(ctxTags, ","),
			tostring(ctxChar ~= nil and (ctxChar:HasTag("pursuitcore")
				or (ctxOk and ctxAdapter == true)) ),
			ctxUseJP, ctxJh, ctxHip, tostring(ctxHrp and ctxHrp.Anchored)))

		-- consola: un bloque por trazado (nada de spam por frame)
		print(PREFIX .. "TRAZADO DE SALTO (" .. #frames .. " frames):")
		for _, line in ipairs(lastTraceLines) do
			print(PREFIX .. "  " .. line)
		end
		print(PREFIX .. ">>> " .. lastTraceVerdict)
		logEvent(string.format("Trazado: FIRMA %s — %s", result.firma, result.veredicto), true)
	end

	local conn
	conn = RunService.Heartbeat:Connect(function()
		if not character.Parent or not humanoid.Parent then
			conn:Disconnect()
			finish()
			return
		end
		-- [S28] Punto ciego del espejismo: JumpPower=60 con UseJumpPower=false
		-- y JumpHeight=0 es un SEÑUELO — el motor aplica impulso 0. Tambien
		-- registramos HipHeight/WalkSpeed/Anchored y los constraints Y.
		local useJP, jh = true, -1
		pcall(function()
			useJP = humanoid.UseJumpPower
			jh = humanoid.JumpHeight
		end)
		local pinnedY = {}
		pcall(function()
			for _, ch in ipairs(hrp:GetChildren()) do
				if ch:IsA("LinearVelocity") and ch.Enabled
					and ch.MaxAxesForce.Y > 0 and math.abs(ch.VectorVelocity.Y) < 0.01 then
					table.insert(pinnedY, ch.Name)
				elseif ch:IsA("BodyVelocity") and ch.MaxForce.Y > 0
					and math.abs(ch.Velocity.Y) < 0.01 then
					table.insert(pinnedY, ch.Name)
				end
			end
		end)
		table.insert(frames, {
			t = os.clock(),
			state = humanoid:GetState(),
			enabled = humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping),
			jp = humanoid.JumpPower,
			velY = hrp.AssemblyLinearVelocity.Y,
			canJump = stats and stats:GetAttribute("canJump"),
			useJP = useJP,
			jh = jh,
			hip = humanoid.HipHeight,
			ws = humanoid.WalkSpeed,
			anc = hrp.Anchored,
			pinY = #pinnedY > 0 and table.concat(pinnedY, "|") or nil,
			floor = humanoid.FloorMaterial ~= Enum.Material.Air,
		})
		if #frames >= TRACE_FRAMES or os.clock() - traceStart > TRACE_WINDOW then
			conn:Disconnect()
			finish()
		end
	end)
end

-- ============================ EVENTOS =======================================
local function wireCharacterEvents(character: Instance)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		character.ChildAdded:Connect(function(child)
			if child:IsA("Humanoid") then
				wireCharacterEvents(character)
			end
		end)
		return
	end
	local hrp = character:WaitForChild("HumanoidRootPart", 5)

	humanoid.Jumping:Connect(function(isActive)
		if isActive ~= true then
			return
		end
		jumpAttemptAt = os.clock()
		logEvent("Señal de salto (Space/A)")
		if hrp then
			startTrace(character, humanoid, hrp)
		end
	end)

	humanoid.StateChanged:Connect(function(old, new)
		if new == Enum.HumanoidStateType.Freefall then
			if jumpAttemptAt and os.clock() - jumpAttemptAt < 0.5 then
				logEvent("DESPEGUE: Freefall tras señal de salto ✔")
			end
			jumpAttemptAt = nil
		elseif tracing then
			-- durante un trazado, cada transición importa (con milisegundos)
			logEvent(string.format("Estado %s -> %s", stateShort(old), stateShort(new)), true)
		end
	end)

	humanoid.Died:Connect(function()
		logEvent("!! HUMANOID MURIÓ (si nadie lo pidió, es la REGLA DE ORO rota — S21d)")
	end)

	local stats = localPlayer.PlayerGui:FindFirstChild("stats")
	if stats then
		for _, attrName in ipairs({ "canJump", "canMove", "isDead", "isDowned", "isStunned" }) do
			stats:GetAttributeChangedSignal(attrName):Connect(function()
				logEvent(string.format("stats.%s -> %s", attrName, tostring(stats:GetAttribute(attrName))))
			end)
		end
	else
		localPlayer.PlayerGui.ChildAdded:Connect(function(child)
			if child.Name == "stats" then
				wireCharacterEvents(character)
			end
		end)
	end

	humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
		logEvent(string.format("JumpPower -> %.1f", humanoid.JumpPower))
	end)
	humanoid:GetPropertyChangedSignal("UseJumpPower"):Connect(function()
		logEvent(string.format("UseJumpPower -> %s", tostring(humanoid.UseJumpPower)))
	end)

	if hrp then
		hrp.ChildAdded:Connect(function(child)
			if child.Name == "knockback" or child.Name == "knockbackOrientation" then
				logEvent("Knockback ACTIVO (canJump se apaga mientras dure)")
			end
		end)
	end
end

-- ============================ DETECCIÓN DE SALTO FALLIDO ====================
local function detectFailedJump()
	if not jumpAttemptAt then
		return
	end
	local now = os.clock()
	if now - jumpAttemptAt > FAIL_QUIET then
		jumpAttemptAt = nil
		if now - lastFailReport > 3 then
			lastFailReport = now
			logEvent("SALTO FALLIDO: 1 s sin despegar tras la señal. Reporte:")
			printReport()
		end
	end
end

-- ============================ BUCLE PRINCIPAL ===============================
local function tick()
	local character = localPlayer.Character
	local isPursuit = character and character.Parent and character:HasTag("pursuitcore")
	if panelRoot then
		panelRoot.Enabled = panelVisible and (isPursuit == true)
	end
	if not isPursuit then
		return
	end

	if not panel then
		buildPanel()
	end

	local gates = currentGates()
	if not gates then
		return
	end

	local allOk, firstBad = renderGates(gates)
	local snapshot = table.concat((function()
		local marks = {}
		for _, g in ipairs(gates) do
			table.insert(marks, g.ok and "1" or "0")
		end
		return marks
	end)(), "")

	if snapshot ~= lastGateSnapshot then
		if lastGateSnapshot ~= "" then
			if allOk then
				logEvent("Compuertas: TODAS ABIERTAS")
			elseif firstBad then
				logEvent(string.format("Compuertas: BLOQUEO en '%s' (%s)", firstBad.name, firstBad.detail))
			end
		end
		lastGateSnapshot = snapshot
	end

	-- [v2] línea del trazador en el HUD (firma + veredicto, sin la ayuda larga)
	if traceLabel then
		local firma = lastTraceVerdict:match("^(FIRMA %a)") or "TRAZADOR"
		local corto = lastTraceVerdict:match("^FIRMA %a: ([^—]+)") or lastTraceVerdict
		traceLabel.Text = firma .. " · " .. corto:gsub("%s+$", "")
	end

	detectFailedJump()
end

-- ============================ TECLAS ========================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.F9 then
		panelVisible = not panelVisible
		if panelRoot then
			panelRoot.Enabled = panelVisible
		end
		logEvent("Panel " .. (panelVisible and "visible" or "oculto"))
	elseif input.KeyCode == Enum.KeyCode.F8 then
		printReport()
	end
end)

local function onCharacter(character: Instance)
	lastGateSnapshot = ""
	jumpAttemptAt = nil
	lastTraceVerdict = "— (todavía no saltaste con el panel activo)"
	lastTraceLines = {}
	logEvent("Personaje nuevo: " .. character.Name)
	wireCharacterEvents(character)
end

if localPlayer.Character then
	onCharacter(localPlayer.Character)
end
localPlayer.CharacterAdded:Connect(onCharacter)

task.spawn(function()
	while true do
		task.wait(PANEL_REFRESH)
		local ok, err = pcall(tick)
		if not ok then
			warn(PREFIX .. "error interno no fatal: " .. tostring(err))
		end
	end
end)

logEvent("Sistema debug de Dante v2 activo (trazador de frames + F9 panel + F8 reporte). Solo lectura.")
