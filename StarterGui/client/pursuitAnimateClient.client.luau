--!strict
-- [PURSUITCORE — SESION 32] pursuitAnimateClient (v3) ========================
-- DRIVER DE LOCOMOCION DEL RIG-TITIR— lado CLIENTE.
--
-- POR QUE LA v2.1 (server) NO MOSTRABA NADA AUN FUNCIONANDO PERFECTO:
--   CAUSA RAIZ (S32): las animaciones cargadas por el SERVIDOR sobre un
--   rig cuya ASAMBLEA pertenece al cliente NO REPLICAN. El rig va soldado
--   (WeldConstraint PursuitCoreWeld) al HumanoidRootPart del personaje del
--   jugador => la fisica de la asamblea es del CLIENTE => el track que el
--   servidor cargaba y daba Play "sonaba" solo en el servidor, que no
--   renderiza. T-pose en todas las pantallas aunque el driver estuviera
--   perfecto. EVIDENCIA DEL PROPIO TD: AnimHandler (que SÍ anima las
--   habilidades) vive en StarterGui/GameModules => CLIENTE; y decoyAI
--   anima server-side SOLO tras SetNetworkOwner(nil) (se quita el dueno
--   cliente para que el servidor pueda animar). La v3 usa el MISMO camino
--   que las habilidades: correr donde estan las animaciones que se ven.
--
-- QUE CAMBIA vs v2.1:
--   * Corre en el cliente (StarterPlayerScripts) — el dueño de la fisica
--     del rig: sus tracks SI replican a todos.
--   * Ya no necesita el sampler por posicion: con Humanoid.Running /
--     .StateChanged / .MoveDirection / .Jumping del PROXY (que ahora si
--     disparan, somos el cliente) + fallback a sampler si el evento no
--     llegara. Doble fuente, misma decision.
--   * Se conserva TODO lo de la v2.1: cajones en 4 formatos (A NumberValue
--     con id, B Animation hijas —idle trae 2 variantes, se elige al azar—,
--     C el cajon ES Animation, D StringValue), alias walk<->run, umbral
--     walk/run con Stats del rig (WalkSpeed 16 / RunSpeed 30 => 23),
--     downed/die/sit, prioridades, diagnostico de cajones y verificacion
--     de carga (Length 0 => ids de la cuenta original que tu copia no
--     puede usar; plan B: publicar los KeyframeSequence de
--     ServerStorage.RBX_ANIMSAVES.dante desde TU cuenta).
--   * FIX Looped: si un track anda con Looped=false y es el estado actual
--     (idle/walk/run), se re-lanza al terminar (animaciones de juego
--     robado a veces vienen sin loop y la v2 se quedaba en el ultimo
--     keyframe).
--
-- DEPLOY: el driver vive en StarterPlayerScripts y espera a que el
-- personaje tenga el rig (morphea pursuitCharacter.attach). Se auto-apaga
-- si el personaje deja de tener rig (des-morph) y re-arranca en el
-- siguiente morph. NO toca al driver server (pursuitAnimate.luau queda
-- como neto de seguridad para rigs server-owned, p.ej. decoys; cuando el
-- rig es client-owned el cliente gana siempre por Prioridad de
-- LoadAnimation — ambos dan Play al mismo track id y el resultado es el
-- mismo).
--
--   [S32] Aclaracion sobre el driver server: tras el analisis de S32, el
--   server-side pursuitAnimate queda DISABLED desde el puente para evitar
--   doble trabajo (ver GUIA_S32); este cliente es ahora la fuente unica
--   para personajes de jugador. NO lo borres: es el respaldo para rigs
--   sin cliente dueno.
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local animate = {}

-- constantes de decision (identicas a la v2.1)
local SPEED_THRESHOLD = 2 -- studs/s: menos = parado
local AIR_Y_THRESHOLD = 12 -- studs/s verticales: salto / caida
local SAMPLE_INTERVAL = 0.10 -- fallback sampler (solo si Running no dispara)
local VERIFY_DELAY = 3 -- s: verificacion de carga de ids

-- estados que se animan en bucle (para el fix Looped)
local LOOP_STATES = { idle = true, walk = true, run = true, fall = true, downed = true }

-- un driver por personaje (el local)
local active: any = nil

local function now(): number
	return os.clock()
end

-- --------------------------------------------------------------------------
-- Resolucion de la Animation de un estado — 4 formatos de cajon (v2.1).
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
	local drawer = animateScript:FindFirstChild(stateName)
	if drawer then
		return drawer
	end
	-- grafia alternativa (algunos rigs usan mayuscula)
	local alt = animateScript:FindFirstChild(string.lower(stateName))
	if alt then
		return alt
	end
	return animateScript:FindFirstChild(string.upper(stateName))
end

-- --------------------------------------------------------------------------
-- Estados del rig-titere y decision (misma prioridad que la v2.1)
-- --------------------------------------------------------------------------
local function setState(state: any, newState: string)
	if state.dead or state.currentState == newState then
		return
	end
	local animation = nil
	-- alias walk<->run: rigs que solo traen uno de los dos
	local drawer = findDrawer(state.rig, newState)
	if drawer then
		animation = animationFromDrawer(drawer)
	end
	if not animation and (newState == "walk" or newState == "run") then
		local aliasName = "run"
		if newState == "run" then
			aliasName = "walk"
		end
		local aliasDrawer = findDrawer(state.rig, aliasName)
		if aliasDrawer then
			animation = animationFromDrawer(aliasDrawer)
		end
	end
	-- cortar el anterior SIEMPRE que cambie de estado (aunque el nuevo no
	-- tenga anim: nunca un walk en bucle sobre un estado que ya no es)
	if state.current and state.current.IsPlaying then
		pcall(function()
			state.current:Stop(0.2)
		end)
	end
	state.current = nil
	state.currentState = newState
	if not animation then
		return -- estado sin id en ningun formato: T-pose del ESTADO, no del driver
	end
	local track = state.tracks[newState]
	if not track then
		local okLoad, loaded = pcall(function()
			return state.animator:LoadAnimation(animation)
		end)
		if okLoad and loaded then
			track = loaded
			state.tracks[newState] = track
			-- fix Looped: idle/walk/run/fall/downed deben loopear aunque el
			-- asset venga sin loop (juego robado)
			if LOOP_STATES[newState] and not track.Looped then
				track.Looped = true
			end
		else
			return -- id que no carga (Length 0 lo reporta verifyLoadAfter3s)
		end
	end
	if not track.IsPlaying then
		track:Play(0.2)
	end
	-- re-lanzar si el asset sin loop se muere antes de tiempo (doble red de
	-- seguridad del fix Looped)
	if LOOP_STATES[newState] then
		state.loopGuard = newState
	end
	state.current = track
end

-- --------------------------------------------------------------------------
-- Decision de estado — fuente: eventos del PROXY (somos el cliente) con
-- fallback al sampler de posicion (v2) si los eventos no hablaran.
-- --------------------------------------------------------------------------
local function evaluate(state: any)
	if state.dead then
		return
	end
	local proxy = state.proxyHumanoid
	if not proxy or not proxy.Parent then
		return
	end
	local character = state.character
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
	local rootPart = state.proxyRoot
	if not rootPart or not rootPart.Parent then
		return
	end
	-- aire por velocidad vertical de la asamblea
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
	-- suelo: velocidad horizontal
	local speed = 0
	local okS, sp = pcall(function()
		return proxy.MoveDirection.Magnitude * proxy.WalkSpeed
	end)
	if okS and type(sp) == "number" then
		speed = sp
	end
	if speed <= 0 then
		-- fallback sampler (por si MoveDirection no reporta)
		local p1 = rootPart.Position
		local t1 = now()
		local s = state.sample
		local dt = t1 - s.t
		if dt >= SAMPLE_INTERVAL then
			local d = (Vector3.new(p1.X, 0, p1.Z) - Vector3.new(s.pos.X, 0, s.pos.Z)).Magnitude
			speed = d / dt
			state.sample = { pos = p1, t = t1, speed = speed }
		else
			speed = s.speed
		end
	end
	if speed < SPEED_THRESHOLD then
		setState(state, "idle")
	elseif speed < state.runThreshold then
		setState(state, "walk")
	else
		setState(state, "run")
	end
end

local function startDriver(state: any)
	local connections = state.connections
	-- evaluador periodico (liga con el loopGuard del fix Looped)
	local heartbeatConn = RunService.Heartbeat:Connect(function()
		local t = now()
		-- re-lanzar el track del estado loop si el asset se murio
		if state.loopGuard and state.current and not state.current.IsPlaying then
			state.currentState = nil -- forzar re-set
			state.loopGuard = nil
		end
		if t - state.lastBeat < SAMPLE_INTERVAL then
			return
		end
		state.lastBeat = t
		evaluate(state)
	end)
	table.insert(connections, heartbeatConn)

	-- senales del proxy (en el cliente SI disparan)
	local runningConn
	runningConn = state.proxyHumanoid.Running:Connect(function()
		evaluate(state)
	end)
	table.insert(connections, runningConn)
	local stateChangedConn
	stateChangedConn = state.proxyHumanoid.StateChanged:Connect(function()
		evaluate(state)
	end)
	table.insert(connections, stateChangedConn)
	local diedConn = state.proxyHumanoid.Died:Connect(function()
		setState(state, "die")
	end)
	table.insert(connections, diedConn)

	-- estado inicial
	evaluate(state)
end

-- --------------------------------------------------------------------------
-- [S32] Diagnostico y verificacion (los mismos 2 reportes de la v2.1,
-- ahora desde el cliente — en la consola del CLIENTE (F9 > Client).
-- --------------------------------------------------------------------------
local DIAGNOSTIC_STATES = { "idle", "walk", "run", "jump", "fall", "climb", "sit", "die", "downed" }

local function diagnoseDrawers(rig: Instance)
	local animateScript = rig:FindFirstChild("Animate")
	if not animateScript then
		warn("[DanteAnim v3][CLIENT] el rig NO tiene script Animate — sin cajones que leer. Revisa que el clon llegue completo desde el rig master.")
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
	print("[DanteAnim v3][CLIENT] cajones: " .. table.concat(lines, " | "))
	if found == 0 then
		warn("[DanteAnim v3][CLIENT] NINGUN cajon del Animate del rig tiene id. Llena los cajones del rig MASTER y re-elige a Dante.")
	end
end

local function verifyLoadAfter3s(state: any)
	task.delay(VERIFY_DELAY, function()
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
				"[DanteAnim v3][CLIENT] ids que NO cargaron (track.Length=0): %s. Causa usual: animaciones publicadas por la cuenta del juego ORIGINAL; tu copia no tiene permiso. PLAN B: publica los KeyframeSequence (ServerStorage.RBX_ANIMSAVES.%s) desde TU cuenta (Studio: click derecho > Save to Roblox) y reemplaza los ids en los cajones del rig MASTER.",
				table.concat(failed, ", "), state.rig.Name))
		else
			print(string.format("[DanteAnim v3][CLIENT] verificacion de carga: %d tracks OK (Length>0)", okCount))
		end
	end)
end

-- --------------------------------------------------------------------------
-- Attach: encuentra el rig dentro del personaje local y arranca.
-- Devuelve (rig, rigHumanoid) o (nil, nil).
-- --------------------------------------------------------------------------
local function findRigIn(character: Model)
	-- arquitectura TD pursuit: avatar = proxy fisico, rig anidado = cuerpo
	-- visible (AnimHandler resolveAnimHost usa el mismo patron)
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
			local inner = child:FindFirstChildOfClass("Humanoid")
			if child:FindFirstChild("HumanoidRootPart") then
				return child, inner
			end
		end
	end
	return nil, nil
end

local function attachFor(character: Model)
	if active then
		return
	end
	local rig, rigHumanoid = findRigIn(character)
	if not rig or not rigHumanoid then
		return
	end
	local proxyHumanoid = character:FindFirstChildOfClass("Humanoid")
	if not proxyHumanoid then
		return
	end
	local proxyRoot = character:FindFirstChild("HumanoidRootPart")
	if not proxyRoot or not proxyRoot:IsA("BasePart") then
		return
	end
	-- el Animate interno del rig esta VACIO (save tool) y disabled no esta
	-- (es LocalScript muerto); nada que apagar del lado cliente.

	-- Animator del rig (mismo que usan las habilidades via AnimHandler)
	local animator = rigHumanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = rigHumanoid
	end

	-- umbral walk/run con Stats del rig (dump: WalkSpeed 16 / RunSpeed 30)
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
		runThreshold = SPEED_THRESHOLD -- sin Stats: todo >=2 studs/s es run
	end

	local state = {
		rig = rig,
		rigHumanoid = rigHumanoid,
		animator = animator,
		proxyHumanoid = proxyHumanoid,
		proxyRoot = proxyRoot,
		character = character,
		tracks = {},
		current = nil,
		currentState = nil,
		connections = {},
		sample = { pos = proxyRoot.Position, t = now(), speed = 0 },
		lastBeat = 0,
		runThreshold = runThreshold,
		loopGuard = nil,
		dead = false,
	}

	-- limpieza: el driver muere con el rig o el personaje
	local ancestryConn = rig.AncestryChanged:Connect(function(_, newParent)
		if not newParent then
			animate.stop()
		end
	end)
	table.insert(state.connections, ancestryConn)
	local charAncestry = character.AncestryChanged:Connect(function(_, newParent)
		if not newParent then
			animate.stop()
		end
	end)
	table.insert(state.connections, charAncestry)

	active = state
	startDriver(state)
	diagnoseDrawers(rig)
	verifyLoadAfter3s(state)
	print(string.format("[DanteAnim v3][CLIENT] driver ON para %s (umbral walk/run: %.1f studs/s)",
		rig.Name, runThreshold))
end

function animate.stop()
	local state = active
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
	active = nil
end

-- --------------------------------------------------------------------------
-- Bucle de arranque: esperar personaje, y DENTRO esperar el rig (el morph
-- llega ~1-2 s despues del spawn; tambien cubre re-morphs).
-- --------------------------------------------------------------------------
local function watchCharacter(character: Model)
	-- el rig puede tardar en llegar (morph server-side)
	local rigFound = false
	local conn
	conn = RunService.Heartbeat:Connect(function()
		if not character.Parent then
			conn:Disconnect()
			animate.stop()
			return
		end
		if not active then
			local rig = findRigIn(character)
			if rig then
				rigFound = true
				conn:Disconnect()
				attachFor(character)
				return
			end
		elseif active and active.rig and active.rig.Parent == character then
			conn:Disconnect()
		end
	end)
	-- re-morph: el rig viejo sale del personaje => reiniciar watcher
	character.ChildRemoved:Connect(function(child)
		if active and child == active.rig then
			animate.stop()
			task.defer(function()
				watchCharacter(character)
			end)
		end
	end)
end

if player then
	player.CharacterAdded:Connect(function(character)
		animate.stop()
		task.defer(function()
			watchCharacter(character)
		end)
	end)
	player.CharacterRemoving:Connect(function()
		animate.stop()
	end)
	local character = player.Character
	if character then
		task.defer(function()
			watchCharacter(character)
		end)
	end
end

return animate
