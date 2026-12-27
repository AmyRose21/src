--!nonstrict
-- [SESION 38 · DANTE NATIVO TD] Server/game/misc/danteAnimator.server.luau
-- Driver de locomocion del rig R15 anidado de Dante (port del
-- pursuitAnimate): el rig va DENTRO del avatar como cuerpo visible y su
-- Humanoid esta en Physics (quien camina es el PROXY del avatar), asi que
-- su Animate interno nunca dispara — sin esto Dante se deslizaba en T-pose.
--
-- Como funciona (mismo patron que el pursuitAnimate, sin puente):
--   * Al verse un personaje con tag "dante" (o rig anidado con Humanoid),
--     se monta el driver: sampler cada 0.10 s sobre el PROXY.
--   * Estados: downed > die > sit > jump/fall (velY) > run/walk/idle
--     (velocidad horizontal observada del proxy; walk < 30 <= run).
--   * Cada estado reproduce el "cajon" del Animate del rig (Animation
--     hijos: idle/walk/run/jump/fall/climb/sit/die) — el rig de Dante los
--     trae como el Animate clasico de Roblox; si un cajon no existe, se
--     queda en el track actual (nunca rompe).
--   * Track cacheado por estado (LoadAnimation UNA vez), transiciones
--     suaves 0.2 s, todo se desconecta al desaparecer el personaje.
-- El que anima ES EL CLIENTE cuando el rig trae Animate interno (S33/34):
-- este driver servidor es solo FALLBACK para rigs sin Animate propio
-- (S38c: los tracks del servidor no gobiernan la pantalla del rig cliente).
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local SAMPLE_INTERVAL = 0.10
local SPEED_THRESHOLD = 2 -- studs/s: menos = parado
local RUN_THRESHOLD = 24  -- entre walk (16) y run (30)
local AIR_Y_THRESHOLD = 12

local function firstAnimationFolder(rig: Instance, stateName: string): Instance?
	local animateScript = rig:FindFirstChild("Animate")
	if not animateScript then
		return nil
	end
	local drawer = animateScript:FindFirstChild(stateName)
	return drawer
end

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

local function isDanteLike(character: Instance): boolean
	if character:HasTag("dante") then
		return true
	end
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
			return true
		end
	end
	return false
end

local function attachAnimator(character: Model)
	if character:FindFirstChild("DanteAnimator") then
		return -- ya montado
	end
	local marker = Instance.new("Folder")
	marker.Name = "DanteAnimator"
	marker.Parent = character

	-- proxy = el avatar (quien camina); rig = el modelo anidado (cuerpo visible)
	local proxyHumanoid = character:FindFirstChildOfClass("Humanoid")
	local proxyRoot = character:FindFirstChild("HumanoidRootPart")
	local rig = nil
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
			rig = child
			break
		end
	end
	if not proxyHumanoid or not proxyRoot or not rig then
		marker:Destroy()
		return
	end

	-- [SESION 38c · T-POSE FIX] DEFERENCIA al driver CLIENTE: si el rig trae su
	-- propio Animate interno (S33/34 — el driver que funciono meses: corre en el
	-- cliente del dueno, lee los estados del PROXY y reproduce los cajones),
	-- este driver servidor NO se monta: los tracks cargados desde el servidor
	-- no gobiernan la pantalla de un rig cuya animacion es cliente, y ademas
	-- pelearian los tracks (T-pose + parpadeos). El driver servidor queda como
	-- FALLBACK para rigs R15 que NO traigan Animate interno.
	local internalAnimate = rig:FindFirstChild("Animate")
	if internalAnimate and internalAnimate:IsA("BaseScript") and not internalAnimate.Disabled then
		marker:Destroy()
		return
	end

	local rigAnimator = rig:FindFirstChildOfClass("Humanoid")
		and (rig:FindFirstChildOfClass("Humanoid") :: any):FindFirstChildOfClass("Animator")
	if not rigAnimator and rig:FindFirstChildOfClass("Humanoid") then
		rigAnimator = Instance.new("Animator")
		rigAnimator.Parent = rig:FindFirstChildOfClass("Humanoid")
	end
	if not rigAnimator then
		marker:Destroy()
		return
	end

	local state: any = {
		currentState = nil,
		current = nil,
		tracks = {},
		lastBeat = 0,
		sample = { pos = proxyRoot.Position, t = os.clock(), speed = 0 },
		connections = {},
		dead = false,
	}

	local function getTrack(stateName: string)
		if state.tracks[stateName] ~= nil then
			return state.tracks[stateName]
		end
		local animation: Animation? = nil
		local drawer = firstAnimationFolder(rig, stateName)
		animation = animationFromDrawer(drawer)
		if not animation then
			-- alias walk<->run: rigs que solo traen uno de los dos
			local alias = (stateName == "run") and "walk" or (stateName == "walk") and "run" or nil
			if alias then
				animation = animationFromDrawer(firstAnimationFolder(rig, alias))
			end
		end
		local track = nil
		if animation then
			local ok, t = pcall(function()
				return rigAnimator:LoadAnimation(animation)
			end)
			if ok then
				track = t
			end
		end
		state.tracks[stateName] = track
		return track
	end

	local function setState(stateName: string)
		if state.currentState == stateName then
			return
		end
		local track = getTrack(stateName)
		if not track then
			if state.current and state.current.IsPlaying then
				state.current:Stop(0.2)
			end
			state.current = nil
			state.currentState = stateName
			return
		end
		if state.current and state.current ~= track and state.current.IsPlaying then
			state.current:Stop(0.2)
		end
		if not track.IsPlaying then
			track:Play(0.2)
		end
		state.current = track
		state.currentState = stateName
	end

	local function observedSpeed(): number
		local p0, t0 = state.sample.pos, state.sample.t
		local p1, t1 = proxyRoot.Position, os.clock()
		local dt = t1 - t0
		if dt <= 0 then
			return state.sample.speed
		end
		local d = Vector3.new(p1.X - p0.X, 0, p1.Z - p0.Z)
		return d.Magnitude / dt
	end

	local function evaluate()
		if state.dead then
			return
		end
		if not proxyRoot.Parent or not rig.Parent then
			return
		end
		if character:HasTag("downed") then
			setState("downed")
			return
		end
		if proxyHumanoid.Health <= 0 then
			setState("die")
			return
		end
		if proxyHumanoid.Seated then
			setState("sit")
			return
		end
		local okV, v = pcall(function()
			return proxyRoot.AssemblyLinearVelocity.Y
		end)
		local velY = okV and v or 0
		if velY > AIR_Y_THRESHOLD then
			setState("jump")
			return
		end
		if velY < -AIR_Y_THRESHOLD then
			setState("fall")
			return
		end
		local speed = observedSpeed()
		state.sample.pos = proxyRoot.Position
		state.sample.t = os.clock()
		state.sample.speed = speed
		if speed < SPEED_THRESHOLD then
			setState("idle")
		elseif speed < RUN_THRESHOLD then
			setState("walk")
		else
			setState("run")
		end
	end

	table.insert(state.connections, RunService.Heartbeat:Connect(function()
		local t = os.clock()
		if t - state.lastBeat < SAMPLE_INTERVAL then
			return
		end
		state.lastBeat = t
		local ok, err = pcall(evaluate)
		if not ok then
			warn("[DanteAnimator] error no fatal: " .. tostring(err))
		end
	end))

	local function teardown()
		state.dead = true
		for _, c in ipairs(state.connections) do
			pcall(function()
				c:Disconnect()
			end)
		end
		state.connections = {}
	end

	table.insert(state.connections, character.AncestryChanged:Connect(function()
		if not character.Parent then
			teardown()
		end
	end))
	table.insert(state.connections, proxyHumanoid.Died:Connect(function()
		setState("die")
	end))
end

-- montar en personajes presentes y futuros. [SESION 38b] La ventana de 6 s
-- tras el spawn NO servia: el morph de Dante llega MINUTOS despues (el
-- jugador elige en el lobby), asi que el driver nunca se montaba y el rig
-- quedaba en T-pose. Disparadores ahora:
--   1) CollectionService tag "dante" (morphs lo añade al montar el rig):
--      senal PERMANENTE — monta sin importar CUANDO se elige a Dante.
--   2) barrido inicial de ya tagueados + CharacterAdded como respaldo.
local function tryMount(character: Model)
	task.defer(function()
		-- el rig anidado llega con el morph (el tag se añade DESPUES del rig)
		for _ = 1, 50 do
			if isDanteLike(character) then
				break
			end
			if not character.Parent then
				return
			end
			task.wait(0.2)
		end
		if isDanteLike(character) then
			attachAnimator(character)
		end
	end)
end

CollectionService:GetInstanceAddedSignal("dante"):Connect(tryMount)
for _, character in ipairs(CollectionService:GetTagged("dante")) do
	tryMount(character)
end
for _, player in ipairs(Players:GetPlayers()) do
	if player.Character then
		tryMount(player.Character)
	end
	player.CharacterAdded:Connect(tryMount)
end
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(tryMount)
end)

print("[DanteAnimator] Driver de locomocion FALLBACK activo (se monta solo si el rig no trae Animate interno; S38c).")
