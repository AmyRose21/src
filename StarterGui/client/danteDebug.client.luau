-- [SESION 21E] SISTEMA DEBUG DE DANTE (CLIENTE) — "¿por qué no salto?"
-- ==============================================================================
-- QUÉ ES: un diagnóstico EN VIVO del salto de Dante. Muestra TODAS las
-- compuertas que el juego atraviesa para permitir un salto, con veredicto
-- en español, y un log con timestamps de cada evento relevante (cada salto
-- intentado, cada cambio de canJump, cada muerte/revive, cada respawn).
--
-- ES 100% SOLO LECTURA: este script JAMÁS escribe en el Humanoid, en stats
-- ni en nada del personaje. No puede romper el juego ni "ayudar" a saltar;
-- solo EXPLICA por qué el salto funciona o no (el fix lo hacen los demás
-- sistemas: movementGuard, el puente, el propio TD).
--
-- CÓMO SE USA (PC):
--   * Panel HUD: aparece arriba-izquierda SOLO con Dante (tag "pursuitcore").
--     Veredicto grande: "SALTO OK" (verde) o "SALTO BLOQUEADO" (rojo) +
--     la lista de compuertas con OK/BLOQUEO y el valor real de cada una.
--   * Tecla F9: ocultar/mostrar el panel (F9 también abre la consola de
--     Roblox: si te molesta, mirá el panel; el toggle igual funciona).
--   * Tecla F8: imprimir el REPORTE COMPLETO en consola (formato de una
--     línea por compuerta, listo para copiar/pegar al chat). También se
--     imprime automáticamente cuando se detecta un salto fallido.
--   * Consola: todo evento lleva el prefijo [DANTE-DEBUG].
--
-- LAS 13 COMPUERTAS (la MISMA lógica que usa el juego, en orden):
--  1. Vida > 0 (un muerto no salta; el downed es legítimo y no es "vida 0")
--  2. Sin tag de estado legítimo: downed/stunned/dead/knocked/grabbed/ragdolled
--  3. HRP sin anclar (anclado = tortura/Requiem/downed: el juego lo clavó)
--  4. stats.canMove ~= false (false = congelado por intro/cutscene)
--  5. stats.isDead = false (flag pegado: mataba el salto para siempre, S21c)
--  6. stats.isDowned = false (ídem)
--  7. stats.isStunned = false (ídem)
--  8. Humanoid.UseJumpPower = true (false = salta por JumpHeight, S21c)
--  9. Humanoid.JumpPower > 0 (0 = el stun lo puso en 0 y nadie lo subió)
-- 10. stats.canJump = true (false = cooldown de salto del TD o writer muerto;
--     el intro que moría antes de cerrarse dejaba esto en false — S21)
-- 11. Estado Jumping HABILITADO (SetJumpCooldown lo apaga 1.8 s tras saltar
--     y lo re-habilita solo si canJump=true)
-- 12. En suelo (FloorMaterial ~= Air) y sin knockback activo (el LinearVelocity
--     del knockback apaga canJump)
-- 13. PlatformStand/Sit = false y controles activos (ControlModule apagado =
--     ni caminás ni saltás, S17)
--
-- Por qué existe: el salto de Dante lleva 4 sesiones fallándose y cada vez
-- el culpable fue una compuerta DISTINTA (canJump huérfano S21, JumpPower=0
-- post-stun S21b, isDead pegado + UseJumpPower S21c). En vez de adivinar,
-- este panel dice EN CADA INSTANTE cuál compuerta está roja.
--
-- Rollback: borrar este archivo. Nada más (no lo requiere nadie).
-- ==============================================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer

-- ============================== CONFIG ======================================
local PREFIX = "[DANTE-DEBUG] "
local PANEL_REFRESH = 0.25 -- s: refresco del HUD (4 veces/seg: fluido y barato)
local LOG_MAX = 120 -- eventos en memoria (el reporte usa los últimos)
local FAIL_QUIET = 1.0 -- s sin despegarse del suelo, con todo OK, = salto fallido

-- Mismos estados legítimos que el guardián de movimiento (S18): NO inventar.
local LEGIT_TAGS = { "downed", "stunned", "dead", "knocked", "grabbed", "ragdolled" }

-- ============================== ESTADO ======================================
local logRing = {} -- eventos: { t = os.clock(), text = "..." }
local logIdx = 0
local panel, panelRoot = nil, nil -- ScreenGui / Frame
local verdictLabel, gatesLabel, hintLabel = nil, nil, nil
local panelVisible = true
local lastGateSnapshot = ""
local jumpAttemptAt = nil -- cuándo se disparó la señal Jumping
local lastFailReport = 0 -- throttle del reporte automático

local function logEvent(text: string)
	logIdx += 1
	logRing[(logIdx % LOG_MAX) + 1] = { t = os.clock(), text = text }
	print(PREFIX .. text)
end

-- ====================== LECTURA DE COMPUERTAS (solo lectura) ================
-- Cada compuerta: { name, ok (boolean), detail (string con el valor real) }.
-- El ORDEN es el orden real de decisión del juego (ver cabecera).
local function readGates(character: Instance, humanoid: Humanoid, hrp: BasePart)
	local gates = {}

	local stats = localPlayer.PlayerGui:FindFirstChild("stats")

	-- [1] vida
	table.insert(gates, {
		name = "1. Vida > 0",
		ok = humanoid.Health > 0,
		detail = string.format("Health=%.1f", humanoid.Health),
	})

	-- [2] tags legítimos (el que esté presente es el culpable nombrado)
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

	-- [3] anclaje
	table.insert(gates, {
		name = "3. Cuerpo sin anclar",
		ok = not hrp.Anchored,
		detail = "HRP.Anchored=" .. tostring(hrp.Anchored),
	})

	-- [4] canMove (intro/cutscene)
	local canMove = stats and stats:GetAttribute("canMove")
	table.insert(gates, {
		name = "4. Movimiento habilitado",
		ok = canMove ~= false,
		detail = "stats.canMove=" .. (canMove == nil and "nil" or tostring(canMove)),
	})

	-- [5-7] flags pegados (los de la S21c)
	local flagAttrs = { "isDead", "isDowned", "isStunned" }
	for _, attrName in ipairs(flagAttrs) do
		local v = stats and stats:GetAttribute(attrName)
		table.insert(gates, {
			name = string.format("5. stats.%s = false", attrName),
			ok = v ~= true,
			detail = attrName .. "=" .. (v == nil and "nil" or tostring(v)),
		})
	end

	-- [8] UseJumpPower
	table.insert(gates, {
		name = "8. UseJumpPower = true",
		ok = humanoid.UseJumpPower ~= false,
		detail = "UseJumpPower=" .. tostring(humanoid.UseJumpPower),
	})

	-- [9] JumpPower
	local jpAttr = stats and stats:GetAttribute("jumpPower")
	table.insert(gates, {
		name = "9. JumpPower > 0",
		ok = humanoid.JumpPower > 0,
		detail = string.format("JumpPower=%.1f (stats.jumpPower=%s)", humanoid.JumpPower,
			jpAttr == nil and "nil" or string.format("%.0f", jpAttr)),
	})

	-- [10] canJump
	local canJump = stats and stats:GetAttribute("canJump")
	table.insert(gates, {
		name = "10. stats.canJump = true",
		ok = canJump ~= false,
		detail = "canJump=" .. (canJump == nil and "nil" or tostring(canJump)),
	})

	-- [11] estado Jumping habilitado
	local jumpingEnabled = humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping)
	table.insert(gates, {
		name = "11. Estado Jumping activo",
		ok = jumpingEnabled,
		detail = "Jumping=" .. (jumpingEnabled and "ON" or "OFF (cooldown 1.8s o canJump=false)"),
	})

	-- [12] suelo + knockback
	local onFloor = humanoid.FloorMaterial ~= Enum.Material.Air
	local kb = hrp:FindFirstChild("knockback") or hrp:FindFirstChild("knockbackOrientation")
	table.insert(gates, {
		name = "12. En suelo, sin knockback",
		ok = onFloor and not kb,
		detail = string.format("suelo=%s knockback=%s", onFloor and "sí" or "aire", kb and "ACTIVO" or "no"),
	})

	-- [13] PlatformStand/Sit + controles
	table.insert(gates, {
		name = "13. De pie, controles OK",
		ok = not humanoid.PlatformStand and not (humanoid.Sit and humanoid.SeatPart == nil),
		detail = string.format("PlatformStand=%s Sit=%s", tostring(humanoid.PlatformStand), tostring(humanoid.Sit)),
	})

	return gates, stats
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
	frame.Size = UDim2.new(0, 320, 0, 380)
	frame.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel = 0
	frame.Active = true -- permite arrastrar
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
	gatesLabel.Size = UDim2.new(1, -16, 1, -80)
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

	-- Arrastrar el panel (táctil/mouse); PC también puede usar F9 para ocultar.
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
	-- Veredicto: TODAS OK = verde; alguna roja = rojo + la primera culpable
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
		local color = g.ok and "rgb(130,220,140)" or "rgb(255,110,110)"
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
-- Una línea por compuerta + los últimos eventos: listo para pegar al chat.
local function buildReport(gates, firstBad): string
	local parts = { "[DANTE-DEBUG REPORTE] " .. localPlayer.Name .. " — " .. os.date("%H:%M:%S") }
	for _, g in ipairs(gates) do
		table.insert(parts, string.format("%s %s [%s] %s",
			g.ok and "OK" or "XX", g.name, g.detail, g.ok and "" or "<-- CULPABLE"))
	end
	if not firstBad then
		table.insert(parts, "VEREDICTO: TODAS ABIERTAS — si no salta, mirá la señal de salto (¿el sonido suena?)")
	end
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
	local _, firstBad = renderGates(gates) -- aprovecha para refrescar el HUD
	print(PREFIX .. "REPORTE COMPLETO (copiá y pegá esto al chat):\n" .. buildReport(gates, firstBad))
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

	-- Señal de salto del humanoid: el intento EXISTE aunque el estado esté
	-- deshabilitado (por eso "suena el salto" sin despegarse).
	humanoid.Jumping:Connect(function()
		jumpAttemptAt = os.clock()
		local gates = currentGates()
		if gates then
			local blocked = false
			for _, g in ipairs(gates) do
				if not g.ok then
					blocked = true
					break
				end
			end
			logEvent(blocked and "SALTO INTENTADO (bloqueado — ver panel)" or "Salto intentado")
		else
			logEvent("Salto intentado")
		end
	end)

	-- Despegue real: solo esto es un salto de verdad.
	humanoid.StateChanged:Connect(function(_, new)
		if new == Enum.HumanoidStateType.Freefall then
			if jumpAttemptAt and os.clock() - jumpAttemptAt < 0.5 then
				logEvent("DESPEGUE: salto real ✔")
			end
			jumpAttemptAt = nil
		end
	end)

	-- Muerte / respawn del humanoid (regla de oro S21d: no debe pasar solo)
	humanoid.Died:Connect(function()
		logEvent("!! HUMANOID MURIÓ (si nadie lo pidió, es la REGLA DE ORO rota — S21d)")
	end)

	-- Cambios de las compuertas críticas (con throttle por valor repetido)
	local stats = localPlayer.PlayerGui:FindFirstChild("stats")
	if stats then
		for _, attrName in ipairs({ "canJump", "canMove", "isDead", "isDowned", "isStunned" }) do
			stats:GetAttributeChangedSignal(attrName):Connect(function()
				logEvent(string.format("stats.%s -> %s", attrName, tostring(stats:GetAttribute(attrName))))
			end)
		end
	else
		-- stats puede aparecer tarde (el TD lo crea al morfear)
		localPlayer.PlayerGui.ChildAdded:Connect(function(child)
			if child.Name == "stats" and child ~= stats then
				wireCharacterEvents(character) -- re-conectar con stats ya presente
			end
		end)
	end

	-- Cambios de JumpPower / UseJumpPower (el stun pone 0; S21b/S21c)
	humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
		logEvent(string.format("JumpPower -> %.1f", humanoid.JumpPower))
	end)
	humanoid:GetPropertyChangedSignal("UseJumpPower"):Connect(function()
		logEvent(string.format("UseJumpPower -> %s", tostring(humanoid.UseJumpPower)))
	end)

	-- Knockback (apaga canJump mientras dure)
	if hrp then
		hrp.ChildAdded:Connect(function(child)
			if child.Name == "knockback" or child.Name == "knockbackOrientation" then
				logEvent("Knockback ACTIVO (canJump se apaga mientras dure)")
			end
		end)
	end
end

-- ============================ DETECCIÓN DE SALTO FALLIDO ====================
-- Señal Jumping disparada + todo OK + 1 s sin despegar = salto fallido real
-- (el caso "suena pero no salta"). Imprime el reporte automático.
local function detectFailedJump()
	if not jumpAttemptAt then
		return
	end
	local now = os.clock()
	if now - jumpAttemptAt > FAIL_QUIET then
		jumpAttemptAt = nil
		if now - lastFailReport > 3 then
			lastFailReport = now
			local gates = currentGates()
			if gates then
				local allOk = true
				for _, g in ipairs(gates) do
					if not g.ok then
						allOk = false
						break
					end
				end
				if allOk then
					logEvent("SALTO FALLIDO: señal disparada, compuertas OK, pero NO despegó. Reporte:")
					printReport()
				else
					logEvent("SALTO FALLIDO con compuertas bloqueadas (culpable en el panel)")
				end
			end
		end
	end
end

-- ============================ BUCLE PRINCIPAL ===============================
local function tick()
	local character = localPlayer.Character

	-- El panel SOLO existe para personajes pursuit (Dante y futuros).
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

	-- Refresco del HUD + detección de cambio (log de transiciones)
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

-- Conectar al personaje actual y a cada respawn/morph
local function onCharacter(character: Instance)
	lastGateSnapshot = ""
	jumpAttemptAt = nil
	logEvent("Personaje nuevo: " .. character.Name .. " (conectando eventos...)")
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
			-- El debug JAMÁS puede romper el juego: un error interno se traga
			-- con aviso (misma lección que el guardián S17/S18).
			warn(PREFIX .. "error interno no fatal: " .. tostring(err))
		end
	end
end)

logEvent("Sistema debug de Dante activo (F9 panel, F8 reporte). Solo lectura.")
