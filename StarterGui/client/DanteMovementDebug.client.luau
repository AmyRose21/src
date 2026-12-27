-- ============================================================================
-- [DANTE PARTE 1 - DEBUG DE MOVIMIENTO] DanteMovementDebug (CLIENTE)
-- ============================================================================
-- Monitor ESPECIAL de todo tipo de movimiento de Dante para cazar DEFASES
-- (desincronizaciones) y saber exactamente DONDE y CUANDO se genera el error.
--
-- Vigila (solo cuando el jugador local es Dante):
--   1. Estados del Humanoid del proxy (walk/run/sprint/jump/fall/climb/seated...)
--   2. WalkSpeed / JumpPower / HipHeight / PlatformStand con alertas si se
--      quedan a 0 o desvian SIN stun/downed/dead (bug "camina pero no salta")
--   3. EL RIG: soldadura (offset HRP proxy vs HRP rig), colisiones ON,
--      transparencias, encogidos de tamaño, abduccion a RigBuffer (firma del
--      parche anti-R15), y el estado del Humanoid del rig (debe ser Physics)
--   4. DEFASES: animacion vs movimiento real (DanteAnimState), atasco con
--      input activo (cuna en pendientes) con material del suelo + pendiente,
--      salto pedido sin velocidad vertical (JUMP_BLOCKED)
--   5. Atributos de stats del TD (walkingSpeed/runningSpeed/jumpPower/...)
--
-- Salida: consola con prefijo [DANTE-DEBUG] + panel HUD en pantalla (F8 lo
-- muestra/oculta). Apagar todo: workspace:SetAttribute("DanteDebug", false)
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PREFIX = "[DANTE-DEBUG]"

local connections = {}
local heartbeatConn = nil
local monitoredCharacter = nil
local panelVisible = true
local latest = {
	state = "-",
	speed = "-",
	target = "-",
	ground = "-",
	slope = "-",
	hip = "-",
	rigOffset = "-",
	anim = "-",
	stuck = "-",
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

-- ------------------------------------------------------------- panel HUD ---
local panelGui = nil
local panelLabels = {}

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
	frame.Size = UDim2.new(0, 235, 0, 205)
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
	header.Text = "DANTE · DEBUG MOVIMIENTO (F8)"
	header.TextColor3 = Color3.fromRGB(120, 220, 255)
	header.Font = Enum.Font.Code
	header.TextSize = 13
	header.Parent = frame

	local keys = { "state", "speed", "target", "ground", "slope", "hip", "rigOffset", "anim", "stuck" }
	local titles = {
		state = "Estado",
		speed = "Velocidad",
		target = "Objetivo",
		ground = "Suelo",
		slope = "Pendiente",
		hip = "HipHeight",
		rigOffset = "Rig offset",
		anim = "Anim",
		stuck = "Atasco",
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
		ground = "Suelo",
		slope = "Pendiente",
		hip = "HipHeight",
		rigOffset = "Rig offset",
		anim = "Anim",
		stuck = "Atasco",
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
	local baselineHip = character:GetAttribute("DanteBaselineHip") or humanoid.HipHeight

	buildPanel()
	log("Monitor activo (baseline Hip=" .. tostring(baselineHip) .. ", estado inicial " .. tostring(humanoid:GetState()) .. ")")

	-- 1) estados del humanoid del proxy: TODO movimiento que haga Dante
	track(humanoid.StateChanged:Connect(function(oldState, newState)
		log("estado: " .. tostring(oldState) .. " -> " .. tostring(newState))
	end))

	-- 2) WalkSpeed: si cae a 0 sin causa legitima, algo lo bloquea
	track(humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		local isFrozen =
			character:HasTag("downed") or character:HasTag("stunned") or character:HasTag("dead")
			or character:HasTag("grabbed") or character:HasTag("ragdolled") or humanoid.Health <= 0
		if humanoid.WalkSpeed == 0 and not isFrozen then
			alert("WalkSpeed=0 SIN stun/downed/grab/dead (movimiento bloqueado por algo mas)")
		end
	end))

	-- JumpPower: el clasico "camina pero no salta"
	track(humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
		local isFrozen =
			character:HasTag("downed") or character:HasTag("stunned") or character:HasTag("dead")
			or character:HasTag("grabbed") or character:HasTag("ragdolled") or humanoid.Health <= 0
		if humanoid.JumpPower <= 0 and not isFrozen then
			alert("JumpPower=" .. tostring(humanoid.JumpPower) .. " SIN stun/downed/grab/dead (bug de salto)")
		end
	end))

	-- HipHeight: desviaciones respecto al baseline calculado por el morph
	track(humanoid:GetPropertyChangedSignal("HipHeight"):Connect(function()
		local hip = humanoid.HipHeight
		if math.abs(hip - baselineHip) > 0.05 then
			alert(string.format("HipHeight desviado: %.3f (baseline %.3f)", hip, baselineHip))
		end
	end))

	-- PlatformStand / Sit atascados
	track(humanoid:GetPropertyChangedSignal("PlatformStand"):Connect(function()
		if humanoid.PlatformStand and humanoid.Health > 0 and not character:HasTag("dead") then
			log("PlatformStand=true (si dura mucho sin causa, es un congelamiento)")
		end
	end))

	-- 3) EL RIG: soldadura, colisiones, tamaño, RigBuffer, estado Physics
	local rig = character:FindFirstChild("DanteRig")
	local rigRoot = rig and rig:FindFirstChild("HumanoidRootPart")
	local rigHumanoid = rig and rig:FindFirstChildOfClass("Humanoid")

	if rig then
		if rigHumanoid then
			track(rigHumanoid.StateChanged:Connect(function(_, newState)
				if newState ~= Enum.HumanoidStateType.Physics then
					alert("RIG_STATE_HIJACK: el Humanoid del rig salio de Physics -> " .. tostring(newState))
				end
			end))
		end
		for _, part in ipairs(rig:GetDescendants()) do
			if part:IsA("BasePart") then
				track(part:GetPropertyChangedSignal("CanCollide"):Connect(function()
					if part.CanCollide and part.Parent then
						alert("COLISION ON en parte del rig '" .. part.Name .. "' (cuna potencial en pendientes)")
					end
				end))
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
		track(rig.AncestryChanged:Connect(function()
			local rigBuffer = character:FindFirstChild("RigBuffer")
			if rigBuffer and rig:IsDescendantOf(rigBuffer) then
				alert("RIGBUFFER ABDUCTION: el rig fue movido a RigBuffer (parche anti-R15 golpeando)")
			end
		end))
	else
		warn(PREFIX .. " El personaje con tag dante no tiene hijo 'DanteRig' (el morph no adjunto el rig)")
	end

	-- 4) integridad del salto: pedido sin velocidad vertical = cuna en pendiente
	-- un salto legitimo con JumpPower 60 mantiene velY ~30 a los 0.15s
	-- (60 - 196.2*0.15); un salto bloqueado se queda en ~0.
	track(humanoid.Jumping:Connect(function(active)
		if active then
			task.delay(0.15, function()
				if hrp.Parent and humanoid.Parent and character.Parent then
					local velY = hrp.AssemblyLinearVelocity.Y
					if velY < 15 and humanoid:GetState() ~= Enum.HumanoidStateType.Freefall then
						local ray = Workspace:Raycast(hrp.Position, Vector3.new(0, -8, 0))
						local slope = ray and math.deg(math.acos(math.clamp(ray.Normal.Y, -1, 1))) or -1
						alert(string.format(
							"JUMP_BLOCKED: salto pedido pero velY=%.1f (estado %s, suelo %s, pendiente %.1f)",
							velY,
							tostring(humanoid:GetState()),
							tostring(humanoid.FloorMaterial),
							slope
						))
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

	-- 6) bucle 10 Hz: defases, atascos y panel
	local stuckAccumulator = 0
	local lastDefaseAlert = 0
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
			or character:HasTag("grabbed") or character:HasTag("ragdolled") or humanoid.Health <= 0

		-- panel: valores vivos
		latest.state = tostring(humanoid:GetState())
		latest.speed = string.format("%.1f", hSpeed)
		local target = 0
		if stats then
			local running = stats:GetAttribute("isRunning") == true
			target = running and stats:GetAttribute("runningSpeed") or stats:GetAttribute("walkingSpeed")
		end
		latest.target = moving and tostring(target) or "-"
		latest.ground = tostring(humanoid.FloorMaterial)

		local ray = Workspace:Raycast(hrp.Position, Vector3.new(0, -8, 0))
		local slope = ray and math.deg(math.acos(math.clamp(ray.Normal.Y, -1, 1))) or -1
		latest.slope = string.format("%.1f", slope)
		latest.hip = string.format("%.3f", humanoid.HipHeight)

		if rigRoot and rigRoot.Parent then
			local offset = (rigRoot.Position - hrp.Position).Magnitude
			latest.rigOffset = string.format("%.3f", offset)
			if offset > 0.2 and os.clock() - lastDefaseAlert > 3 then
				lastDefaseAlert = os.clock()
				alert(string.format("DEFASE soldadura: el rig esta a %.3f studs del HRP del proxy", offset))
			end
		else
			latest.rigOffset = "SIN RIG"
		end

		local animState = rig and rig:GetAttribute("DanteAnimState")
		latest.anim = animState or "-"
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
			latest.stuck = string.format("%.1fs", stuckAccumulator)
			if stuckAccumulator > 1.5 then
				alert(string.format(
					"ATASCADO/WEDGE: input moviendo, velocidad %.2f, suelo %s, pendiente %.1f, estado %s",
					hSpeed,
					tostring(humanoid.FloorMaterial),
					slope,
					tostring(humanoid:GetState())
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
	if character:HasTag("dante") then
		startMonitoring(character)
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
			startMonitoring(character)
		end
	end)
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

print("[DANTE-DEBUG] Monitor de movimiento de Dante (cliente) cargado. Panel: F8. Apagar: workspace:SetAttribute('DanteDebug', false)")
