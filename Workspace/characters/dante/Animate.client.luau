--!strict
-- [SESION 33] ANIMATE DE DANTE — REVIVIDO ================================
-- [SESION 34] FIX WALK/RUN: el RUN salia caminando y el cambio llegaba
-- tarde. Causas: (a) Stats.Sprinting se leia del RIG pero vive en el PROXY
-- (pursuitBridge la crea en el personaje; las abilities escriben alli);
-- (b) umbral fijo 23 disparaba run con el walk real de Dante (sube por
-- LMS/bonus); (c) la decision dependia solo de la velocidad medida, no de
-- la intencion (isRunning, que cambia con la tecla). Ahora: Sprinting del
-- proxy + isRunning/canRun oficiales del TD + umbral adaptativo.
-- El Animate original venia de una copia del juego (UniversalSynSaveInstance)
-- y su codigo estaba VACIO: solo sobrevivieron los cajones (idle, walk, run,
-- jump, fall, sit, die, downed...) con los ids de las animaciones.
-- Este script reemplaza el cerebro perdido: lee esos mismos cajones y
-- reproduce la animacion que corresponde segun el estado de movimiento.
--
-- ARQUITECTURA PURSUIT (rig-titere): el rig va anidado dentro del personaje
-- del jugador (el "proxy" es quien se mueve). Si el rig esta dentro de un
-- personaje, los estados se leen del Humanoid del PROXY; si el rig esta
-- suelto (escenario/tienda), se leen de su propio Humanoid.
-- ============================================================================

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer

local rig = script.Parent
if not rig or not rig:IsA("Model") then
	return
end

local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
if not rigHumanoid then
	return
end

-- --------------------------------------------------------------------------
-- Lectura de cajones — 4 formatos:
--   A) NumberValue con el id
--   B) contenedor con hijas Animation (se elige una al azar)
--   C) el cajon ES la Animation
--   D) StringValue con "rbxassetid://..." o el numero
-- --------------------------------------------------------------------------
local function animationFromDrawer(drawer: Instance?): Animation?
	if not drawer then
		return nil
	end
	if drawer:IsA("Animation") then
		return drawer
	end
	local variants = {}
	for _, child in ipairs(drawer:GetChildren()) do
		if child:IsA("Animation") then
			table.insert(variants, child)
		end
	end
	if #variants > 0 then
		return variants[math.random(1, #variants)]
	end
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
			if string.find(value, "rbxassetid://", 1, true) then
				local anim = Instance.new("Animation")
				anim.AnimationId = value
				return anim
			end
			local num = tonumber(value)
			if num and num > 0 then
				local anim = Instance.new("Animation")
				anim.AnimationId = "rbxassetid://" .. tostring(math.floor(num))
				return anim
			end
		end
	end
	return nil
end

local function findDrawer(stateName: string): Instance?
	local drawer = script:FindFirstChild(stateName)
	if drawer then
		return drawer
	end
	return script:FindFirstChild(string.upper(stateName))
end

-- --------------------------------------------------------------------------
-- Fuente de estados: Humanoid del PROXY si el rig esta dentro de un
-- personaje; si no, el propio Humanoid del rig.
-- --------------------------------------------------------------------------
local proxyHumanoid: Humanoid? = nil
local proxyRoot: BasePart? = nil
do
	local holder = rig.Parent
	if holder and holder:IsA("Model") then
		local hum = holder:FindFirstChildOfClass("Humanoid")
		if hum and hum ~= rigHumanoid then
			proxyHumanoid = hum
			proxyRoot = holder:FindFirstChild("HumanoidRootPart")
		end
	end
end
local sourceHumanoid = proxyHumanoid or rigHumanoid
local sourceRoot = proxyRoot or rig:FindFirstChild("HumanoidRootPart")

-- --------------------------------------------------------------------------
-- Motor de reproduccion
-- --------------------------------------------------------------------------
local SPEED_THRESHOLD = 2 -- studs/s: menos = parado
local AIR_Y_THRESHOLD = 12 -- studs/s verticales: salto / caida
local JUMP_RISE_MIN = 5 -- velY minima para considerar que aun SUBE (jump); menos = fall
local LOOP_STATES = { idle = true, walk = true, run = true, fall = true, downed = true }

local animator = rigHumanoid:FindFirstChildOfClass("Animator")
if not animator then
	animator = Instance.new("Animator")
	animator.Parent = rigHumanoid
end

local tracks: { [string]: any } = {}
local current: any = nil
local currentState: string? = nil
local stopped = false

-- --------------------------------------------------------------------------
-- PRECARGA: cargar TODAS las animaciones de los cajones al arrancar.
-- Asi nunca hay delay/T-pose esperando que un track cargue a mitad de juego.
-- --------------------------------------------------------------------------
local PRELOAD_PRIORITIES = {
	die = Enum.AnimationPriority.Action,
	downed = Enum.AnimationPriority.Action,
	sit = Enum.AnimationPriority.Action,
}
local function preloadTrack(stateName: string, animation: Animation)
	local okLoad, loaded = pcall(function()
		return animator:LoadAnimation(animation)
	end)
	if not okLoad or not loaded then
		return false -- id que no carga (archivado/bloqueado): se ignora
	end
	tracks[stateName] = loaded
	pcall(function()
		loaded.Priority = PRELOAD_PRIORITIES[stateName]
			or Enum.AnimationPriority.Movement
	end)
	return true
end

do
	local loadedCount, failedCount = 0, 0
	local failedList = {}
	for _, drawer in ipairs(script:GetChildren()) do
		if drawer.Name ~= "PlayEmote" and drawer.Name ~= "ScaleDampeningPercent" then
			local animation = animationFromDrawer(drawer)
			if animation then
				if preloadTrack(drawer.Name, animation) then
					loadedCount += 1
				else
					failedCount += 1
					table.insert(failedList, drawer.Name)
				end
			end
		end
	end
	print(string.format("[Animate][Dante] precarga: %d animaciones listas, %d fallidas%s",
		loadedCount, failedCount, #failedList > 0 and (" (" .. table.concat(failedList, ", ") .. ")") or ""))
end
-- momento del ultimo input de salto del jugador (señal Jump del proxy)
local lastJumpSignal = 0
local JUMP_SIGNAL_WINDOW = 1.2 -- s: la animacion jump solo vale si el salto fue pedido por el jugador

local function setState(newState: string)
	if stopped or currentState == newState then
		return
	end
	local animation = animationFromDrawer(findDrawer(newState))
	-- alias walk <-> run (rigs que solo traen uno de los dos)
	if not animation and (newState == "walk" or newState == "run") then
		local aliasName = (newState == "walk") and "run" or "walk"
		animation = animationFromDrawer(findDrawer(aliasName))
	end
	-- cortar el track anterior SIEMPRE que cambia el estado
	if current and current.IsPlaying then
		pcall(function()
			current:Stop(0.2)
		end)
	end
	current = nil
	currentState = newState
	if not animation then
		return -- estado sin id en los cajones: T-pose del ESTADO
	end
	local track = tracks[newState]
	if not track then
		-- fallback: si la precarga fallo para este estado, intentar una vez mas
		local okLoad, loaded = pcall(function()
			return animator:LoadAnimation(animation)
		end)
		if not okLoad or not loaded then
			return -- id que no carga
		end
		track = loaded
		tracks[newState] = track
	end
	pcall(function()
		track.Priority = (newState == "die" or newState == "downed" or newState == "sit")
			and Enum.AnimationPriority.Action
			or Enum.AnimationPriority.Movement
	end)
	pcall(function()
		if not track.IsPlaying then
			track:Play(0.2)
		end
	end)
	current = track
end

local function evaluate()
	if stopped then
		return
	end
	local holder = rig.Parent
	-- MUERTE/DOWNED: el juego no usa Humanoid.Health, marca con TAGS
	-- ("dead" / "downed") en el personaje proxy o en el propio rig.
	if holder and holder:IsA("Model") then
		if holder:HasTag("dead") or rig:HasTag("dead") then
			setState("die")
			return
		end
		if holder:HasTag("downed") or rig:HasTag("downed") then
			setState("downed")
			return
		end
	end
	if sourceHumanoid.Health <= 0 then
		setState("die")
		return
	end
	-- OJO: Humanoid.Seated es un EVENTO (siempre truthy). Usar SeatPart.
	if sourceHumanoid.SeatPart then
		setState("sit")
		return
	end
	if sourceRoot then
		local velY = 0
		local okV, v = pcall(function()
			return sourceRoot.AssemblyLinearVelocity.Y
		end)
		if okV and type(v) == "number" then
			velY = v
		end
		-- AIRE: solo si FloorMaterial == Air (sin suelo bajo los pies).
		-- NO usar velY como criterio de aire: en rampas empinadas la componente
		-- vertical al caminar supera los umbrales y disparaba jump/fall en suelo.
		local airborne = (sourceHumanoid.FloorMaterial == Enum.Material.Air)
		if airborne then
			-- jump SOLO si el jugador pidio saltar hace poco (input real).
			-- Lanzamientos externos (trampolin, knockback, impulsos) van a fall directo.
			local recentJump = (os.clock() - lastJumpSignal) < JUMP_SIGNAL_WINDOW
			if recentJump and velY > JUMP_RISE_MIN then
				setState("jump")
			else
				setState("fall")
			end
			return
		end
	end
	local speed = 0
	local okS, sp = pcall(function()
		return sourceHumanoid.MoveDirection.Magnitude * sourceHumanoid.WalkSpeed
	end)
	if okS and type(sp) == "number" then
		speed = sp
	end
	-- walk vs run [SESION 34] — 3 senales en orden de autoridad:
	-- 1) Stats.Sprinting del PROXY (rig.Parent): pursuitBridge crea la carpeta
	--    Stats en el PERSONAJE y las abilities de Dante (Wingbeat/Leap) escriben
	--    alli Character.Stats.Sprinting. [ANTES se leia la del RIG: la senal
	--    que importa vive en el proxy, no en el rig => nunca llegaba].
	--    El Stats propio del rig solo se consulta si va suelto (escenario).
	-- 2) Sprint OFICIAL del juego: atributos isRunning/canRun en PlayerGui.stats,
	--    exactamente lo que lee el animator del TD => mismo criterio y MISMO
	--    INSTANTE que el resto del juego (cambia con la tecla Shift, no cuando
	--    la velocidad termina de subir). isRunning==false => walk (regla TD),
	--    isRunning==true con canRun~=false => run.
	-- 3) Respaldo por velocidad ADAPTATIVO: run solo si la velocidad supera
	--    claramente la de caminar (walkingSpeed * 1.25). [ANTES el 23 fijo
	--    disparaba run con el walk alto de Dante => "run en vez de walk"].
	--    Sin el atributo se conserva el umbral clasico 23.
	local holderModel = rig.Parent
	local sprinting = false
	if holderModel and holderModel:IsA("Model") then
		-- proxy presente: SU Stats es la senal viva del juego
		local stats = holderModel:FindFirstChild("Stats")
		local spr = stats and stats:FindFirstChild("Sprinting")
		if spr then
			local okSpr, sprVal = pcall(function()
				return (spr :: any).Value
			end)
			if okSpr and sprVal == true then
				sprinting = true
			end
		end
	else
		-- rig suelto (escenario/tienda): su propio Stats es la unica fuente
		local stats = rig:FindFirstChild("Stats")
		local spr = stats and stats:FindFirstChild("Sprinting")
		if spr then
			local okSpr, sprVal = pcall(function()
				return (spr :: any).Value
			end)
			if okSpr and sprVal == true then
				sprinting = true
			end
		end
	end
	-- sprint oficial del TD: solo si el rig vive dentro de MI personaje
	local gameStats = nil
	if proxyHumanoid and localPlayer and holderModel == localPlayer.Character then
		local pg = localPlayer:FindFirstChildOfClass("PlayerGui")
		gameStats = pg and pg:FindFirstChild("stats") or nil
	end
	local isRunningAttr = nil
	local canRunAttr = nil
	local runThreshold = 23
	if gameStats then
		isRunningAttr = gameStats:GetAttribute("isRunning")
		canRunAttr = gameStats:GetAttribute("canRun")
		local walkAttr = gameStats:GetAttribute("walkingSpeed")
		if type(walkAttr) == "number" and walkAttr > 0 then
			runThreshold = walkAttr * 1.25
		end
	end
	if speed < SPEED_THRESHOLD then
		setState("idle")
	elseif sprinting then
		-- una ability (Wingbeat/Leap) fuerza el run: manda sobre todo
		setState("run")
	elseif speed >= 40 then
		-- tier sprint del TD (WalkSpeed>=40 en updateAnimations) => run
		setState("run")
	elseif gameStats and (isRunningAttr == false or canRunAttr == false) then
		-- regla del animator del TD: no corre o no puede correr => walk
		setState("walk")
	elseif gameStats and isRunningAttr == true and canRunAttr ~= false then
		-- Shift apretado (y con estamina): run EN EL INSTANTE de la tecla
		setState("run")
	elseif speed >= runThreshold then
		-- sin senales del juego: umbral adaptativo (o el clasico 23)
		setState("run")
	else
		setState("walk")
	end
end

-- senales del Humanoid fuente
sourceHumanoid.Running:Connect(evaluate)
sourceHumanoid.StateChanged:Connect(function(_, new)
	-- registrar el input de salto real del jugador (estado Jumping del proxy)
	if new == Enum.HumanoidStateType.Jumping then
		lastJumpSignal = os.clock()
	end
	evaluate()
end)
-- respaldo: algunos sistemas de movimiento nunca entran en estado Jumping,
-- pero si marcan Humanoid.Jump = true al recibir el input
sourceHumanoid:GetPropertyChangedSignal("Jump"):Connect(function()
	if (sourceHumanoid :: any).Jump then
		lastJumpSignal = os.clock()
	end
end)
sourceHumanoid.Died:Connect(function()
	setState("die")
end)

-- [SESION 34] reaccion INMEDIATA al sprint del juego: isRunning cambia con
-- la tecla, ANTES de que la velocidad termine de subir — sin esto el cambio
-- walk->run llegaba al ritmo del proximo evento de velocidad (tarde).
task.spawn(function()
	local plr = Players.LocalPlayer
	if not plr then
		return
	end
	-- solo importa si el rig vive dentro de MI personaje (rig de tienda no)
	if rig.Parent ~= plr.Character then
		return
	end
	local pg = plr:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end
	local gameStats = pg:WaitForChild("stats", 10)
	if not gameStats then
		return
	end
	for _, attrName in ipairs({ "isRunning", "canRun", "walkingSpeed" }) do
		pcall(function()
			gameStats:GetAttributeChangedSignal(attrName):Connect(function()
				evaluate()
			end)
		end)
	end
end)

-- evaluador periodico + re-launch de tracks loop que se mueren
RunService.Heartbeat:Connect(function()
	if stopped then
		return
	end
	if current and LOOP_STATES[currentState or ""] and not current.IsPlaying then
		currentState = nil -- forzar re-set
	end
	evaluate()
end)

-- apagarse si el rig sale del arbol
rig.AncestryChanged:Connect(function(_, newParent)
	if not newParent then
		stopped = true
		if current and current.IsPlaying then
			pcall(function()
				current:Stop(0.1)
			end)
		end
	end
end)

setState("idle")
print("[Animate][Dante] cerebro revivido — leyendo cajones de " .. rig.Name)