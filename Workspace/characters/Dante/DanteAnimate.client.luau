-- ============================================================================
-- [DANTE PARTE 1] DanteAnimate — animador nativo del rig R15 de Dante
-- ============================================================================
-- Este script vive dentro del rig (el morph lo clona/activa como "DanteAnimate"
-- y renombra el Animate original del dump a "Animate_Drawers" para conservar
-- sus cajones de ids como fuente de datos).
--
-- ARQUITECTURA (proxy TD): el rig va ANIDADO dentro del personaje del jugador.
-- La fisica y los estados los lleva el Humanoid del PROXY (el avatar); el rig
-- es el cuerpo visible y reproduce las animaciones propias de Dante en SU
-- Animator (los Motor6D del rig R15: Tail, Weapon, brazos, piernas...).
-- Si el rig esta suelto (dummy de seleccion / escaparate), lee su propio
-- Humanoid y solo reproduce idle (el que manda ahi es el "controller" del TD).
--
-- FUENTES DE IDS (en orden de prioridad):
--   1. Cajones de "Animate_Drawers" (el Animate original del dump, 4 formatos:
--      NumberValue con id / contenedor con hijas Animation / el cajon ES una
--      Animation / StringValue con "rbxassetid://..." o el numero).
--   2. Cajones pegados directamente dentro de este script.
--   3. DEFAULT_IDS (spec del rig original de PursuitCore):
--      idle 91492825273416, walk 110160786959640, run 91764629779829,
--      jump 129999532164337, SprintJump 82626657604989, fall 82434822065857,
--      crawl 71615767369070, downed 140045885855455, die 135994046136925.
--
-- DEBUG: publica rig.DanteAnimState = "<estado>" en cada cambio para que el
-- DanteMovementDebug (cliente/servidor) detecte defases animacion/movimiento.
-- ============================================================================

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local rig = script.Parent
if not (rig and rig:IsA("Model")) then
	return
end

local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
if not rigHumanoid then
	return
end

local animator = rigHumanoid:FindFirstChildOfClass("Animator")
if not animator then
	animator = Instance.new("Animator")
	animator.Parent = rigHumanoid
end

-- ---------------------------------------------------------------- defaults --
local DEFAULT_IDS = {
	idle = 91492825273416,
	walk = 110160786959640,
	run = 91764629779829,
	jump = 129999532164337,
	sprintJump = 82626657604989,
	fall = 82434822065857,
	crawl = 71615767369070,
	downed = 140045885855455,
	die = 135994046136925,
}

-- -------------------------------------------------- lectura de cajones ------
-- Devuelve un id de animacion desde un "cajon" en cualquiera de los 4 formatos
-- del dump original. nil si el cajon no aporta nada util.
local function animationIdFromDrawer(drawer): number?
	if not drawer then
		return nil
	end
	if drawer:IsA("Animation") then
		local id = tonumber(string.match(drawer.AnimationId or "", "%d+"))
		return id
	end
	if drawer:IsA("StringValue") then
		local value = drawer.Value
		if type(value) == "string" and #value > 0 then
			local num = tonumber(string.match(value, "%d+"))
			if num and num > 0 then
				return num
			end
		end
		return nil
	end
	-- contenedor con hijas Animation: se elige una al azar
	local variants = {}
	for _, child in ipairs(drawer:GetChildren()) do
		if child:IsA("Animation") then
			local id = tonumber(string.match(child.AnimationId or "", "%d+"))
			if id then
				table.insert(variants, id)
			end
		end
	end
	if #variants > 0 then
		return variants[math.random(1, #variants)]
	end
	-- NumberValue (u otro Value con numero)
	local ok, value = pcall(function()
		return (drawer :: any).Value
	end)
	if ok and type(value) == "number" and value > 0 then
		return math.floor(value)
	end
	return nil
end

local IDS = {}
for key, id in pairs(DEFAULT_IDS) do
	IDS[key] = id
end

local function harvestDrawers(container)
	if not container then
		return
	end
	for key in pairs(DEFAULT_IDS) do
		local drawer = container:FindFirstChild(key)
		if drawer then
			local id = animationIdFromDrawer(drawer)
			if id then
				IDS[key] = id
			end
		end
	end
end

-- El Animate original del dump (renombrado por el morph) manda; despues el
-- propio script por si el usuario pegó cajones aca.
harvestDrawers(rig:FindFirstChild("Animate_Drawers"))
harvestDrawers(rig:FindFirstChild("Animate"))
harvestDrawers(script)

-- ---------------------------------------------------------------- tracks ---
local failedIds = {}

local function loadTrack(id: number): AnimationTrack?
	local anim = Instance.new("Animation")
	anim.AnimationId = "rbxassetid://" .. tostring(math.floor(id))
	local ok, track = pcall(function()
		return animator:LoadAnimation(anim)
	end)
	if ok and track then
		return track
	end
	if not failedIds[id] then
		failedIds[id] = true
		warn("[DANTE-ANIMATE] Fallo al cargar la animacion id=" .. tostring(id) .. " (estado " .. tostring(rig:GetAttribute("DanteAnimState")) .. ")")
	end
	return nil
end

local TRACK_PRIORITY = {
	idle = Enum.AnimationPriority.Core,
	walk = Enum.AnimationPriority.Core,
	run = Enum.AnimationPriority.Core,
	jump = Enum.AnimationPriority.Core,
	sprintJump = Enum.AnimationPriority.Core,
	fall = Enum.AnimationPriority.Core,
	crawl = Enum.AnimationPriority.Action,
	downed = Enum.AnimationPriority.Action,
	die = Enum.AnimationPriority.Action,
}

local tracks = {}
for key, id in pairs(IDS) do
	local track = loadTrack(id)
	if track then
		track.Priority = TRACK_PRIORITY[key] or Enum.AnimationPriority.Core
		tracks[key] = track
	end
end

-- ------------------------------------------------------- modo de lectura ---
-- Busca el personaje proxy (un Model ancestro con Humanoid directo). Si no
-- existe, el rig esta suelto (dummy/escaparate) y se lee a si mismo.
local function findProxyCharacter()
	local model = rig:FindFirstAncestorWhichIsA("Model")
	while model do
		if model:FindFirstChildOfClass("Humanoid") then
			return model
		end
		model = model:FindFirstAncestorWhichIsA("Model")
	end
	return nil
end

local character = findProxyCharacter()
local proxyHumanoid = character and character:FindFirstChildOfClass("Humanoid") or nil
local isProxyMode = character ~= nil and proxyHumanoid ~= nil

local localPlayer = Players.LocalPlayer
local statsGui = nil
if isProxyMode and localPlayer then
	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	if playerGui then
		statsGui = playerGui:FindFirstChild("stats")
	end
end

-- ------------------------------------------------------- estado actual -----
local currentState = nil
local currentTrack = nil

local function setCurrentState(stateName: string)
	if currentState == stateName then
		return
	end
	local newTrack = tracks[stateName]
	if not newTrack then
		return
	end
	if currentTrack and currentTrack ~= newTrack then
		currentTrack:Stop(0.15)
	end
	newTrack:Play(0.15)
	currentTrack = newTrack
	currentState = stateName
	rig:SetAttribute("DanteAnimState", stateName)
end

-- Umbral adaptativo (S34): la intencion (isRunning de los stats del TD) manda;
-- sin stats, se dispara run al superar walkingSpeed + 4 medido en el HRP.
local function horizontalSpeed(): number
	local root = (isProxyMode and character:FindFirstChild("HumanoidRootPart")) or rig:FindFirstChild("HumanoidRootPart")
	if not root then
		return 0
	end
	local vel = root.AssemblyLinearVelocity
	return Vector3.new(vel.X, 0, vel.Z).Magnitude
end

local function computeState(): string
	if not isProxyMode then
		-- rig suelto: solo pose de parada (el controller del TD manda ahi)
		return "idle"
	end

	local humanoid = proxyHumanoid

	-- muerte (tag del TD o salud del proxy)
	if character:HasTag("dead") or humanoid.Health <= 0 then
		return "die"
	end

	-- downed del TD: gateando si hay input, tumbado si no
	if character:HasTag("downed") then
		if humanoid.MoveDirection.Magnitude > 0.1 then
			return "crawl"
		end
		return "downed"
	end

	local state = humanoid:GetState()

	-- stun del TD: sin anim propia, pose de parada
	if character:HasTag("stunned") or character:HasTag("grabbed") then
		return "idle"
	end

	if state == Enum.HumanoidStateType.Freefall then
		return "fall"
	end

	if state == Enum.HumanoidStateType.Jumping then
		local isRunning = statsGui ~= nil and statsGui:GetAttribute("isRunning") == true
		if isRunning then
			return "sprintJump"
		end
		return "jump"
	end

	if state == Enum.HumanoidStateType.Climbing or state == Enum.HumanoidStateType.Swimming then
		return "walk"
	end

	if humanoid.MoveDirection.Magnitude > 0.1 then
		local isRunning = statsGui ~= nil and statsGui:GetAttribute("isRunning") == true
		if isRunning then
			return "run"
		end
		local walkSpeedAttr = statsGui and statsGui:GetAttribute("walkingSpeed")
		local threshold = (type(walkSpeedAttr) == "number" and walkSpeedAttr or 16) + 4
		if horizontalSpeed() > threshold then
			return "run"
		end
		return "walk"
	end

	return "idle"
end

-- pose inicial
setCurrentState("idle")

-- ------------------------------------------------------------- bucle 10Hz --
local accumulator = 0
local heartbeatConn
heartbeatConn = RunService.Heartbeat:Connect(function(deltaTime)
	if not rig.Parent or not rigHumanoid.Parent then
		return
	end

	-- si el rig se metio en un personaje despues de nacer suelto (dummy que el
	-- morph re-parenta), re-leer el modo
	if not isProxyMode then
		local maybeCharacter = findProxyCharacter()
		if maybeCharacter then
			character = maybeCharacter
			proxyHumanoid = character:FindFirstChildOfClass("Humanoid")
			isProxyMode = proxyHumanoid ~= nil
			if isProxyMode and localPlayer then
				local playerGui = localPlayer:FindFirstChild("PlayerGui")
				statsGui = playerGui and playerGui:FindFirstChild("stats") or nil
			end
		end
	end

	accumulator += deltaTime
	if accumulator < 0.1 then
		return
	end
	accumulator = 0

	local ok, stateName = pcall(computeState)
	if ok and stateName then
		setCurrentState(stateName)
	end
end)

-- limpieza: nunca dejar animaciones vivas en un rig destruido
rig.Destroying:Connect(function()
	if heartbeatConn then
		heartbeatConn:Disconnect()
		heartbeatConn = nil
	end
	if currentTrack then
		currentTrack:Stop(0.1)
	end
end)
