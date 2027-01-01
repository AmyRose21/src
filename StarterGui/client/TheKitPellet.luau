--[[
    📖 TheKitPellet (CLIENTE · SESION 76)

    Bala cosmética de The Kit, dibujada por el CLIENTE. En el juego original la bala
    nace de la raíz del personaje EN EL SERVIDOR (FastCast); en el TD eso produce un
    desfase visible: el servidor ve al personaje unos milisegundos atrás y, al caminar,
    la bala salía por detrás del cuerpo. Ahora:

      * el que dispara la lanza desde el ARMA del rig que ÉL ve (pistol.luau le pasa
        una función de impacto que detecta al EXE y avisa al servidor);
      * los demás jugadores la reciben por "thekitShotVisual" y la dibujan desde el
        arma del rig que ELLOS ven (TheKitPassives), sin detectar nada;
      * el servidor solo valida (ritmo, estado, distancia, línea de visión) y aplica
        el efecto.

    spawn(origin, direction, speed, big, onStep) -> pellet
      origin     Vector3   de dónde sale (boca del arma)
      direction  Vector3   unitario
      speed      number    studs/s (300 normal, 150 cargada)
      big        boolean   bala grande (disparo cargado)
      onStep     función?  (posición de la bala en este paso) -> true para terminarla
                           (impacto); nil = solo dibujo
    La bala se detiene en la primera pared (raycast al mundo) o a MAX_RANGE studs.
]]

local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local pellet = {}

pellet.MAX_RANGE = 400
pellet.STEP = 1 / 120 -- 120 pasos por segundo (2.5 studs por paso a 300)
pellet.COLOR = Color3.fromRGB(255, 255, 0) -- el ChargeShot del rig es Neon amarillo
pellet.SIZE = 0.35
pellet.BIG_SIZE = 1.2
pellet.LIFETIME = 4 -- red de seguridad

local function makeBall(big)
	local ball = Instance.new("Part")
	ball.Name = "TheKitPellet"
	ball.Shape = Enum.PartType.Ball
	ball.Material = Enum.Material.Neon
	ball.Color = pellet.COLOR
	ball.Size = Vector3.new(1, 1, 1) * (big and pellet.BIG_SIZE or pellet.SIZE)
	ball.Anchored = true
	ball.CanCollide = false
	ball.CanQuery = false
	ball.CanTouch = false
	ball.CastShadow = false
	ball.Massless = true
	return ball
end

function pellet.spawn(origin, direction, speed, big, onStep)
	local dir = direction.Unit
	local ball = makeBall(big)
	local position = origin
	ball.CFrame = CFrame.lookAt(position, position + dir)
	ball.Parent = Workspace

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { ball }
	rayParams.RespectCanCollide = true
	rayParams.IgnoreWater = true
	-- nadie que se mueve detiene el dibujo de la bala: solo las paredes
	local function refreshIgnore()
		local ignore = { ball }
		for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
			if player.Character then table.insert(ignore, player.Character) end
		end
		local collectionService = game:GetService("CollectionService")
		for _, tag in ipairs({ "decoy", "morphed" }) do
			for _, model in ipairs(collectionService:GetTagged(tag)) do
				table.insert(ignore, model)
			end
		end
		rayParams.FilterDescendantsInstances = ignore
	end
	refreshIgnore()

	local travelled = 0
	local elapsed = 0
	local connection
	connection = RunService.Heartbeat:Connect(function(deltaTime)
		if not ball.Parent then
			connection:Disconnect()
			return
		end
		local frame = math.min(deltaTime, 0.1) * speed
		elapsed += deltaTime
		local done = elapsed > pellet.LIFETIME
		while frame > 0 and not done and ball.Parent do
			local advance = math.min(frame, speed * pellet.STEP)
			frame -= advance
			local nextPosition = position + dir * advance
			local wall = Workspace:Raycast(position, nextPosition - position, rayParams)
			if wall then
				ball.CFrame = CFrame.lookAt(wall.Position, wall.Position + dir)
				done = true
				break
			end
			position = nextPosition
			travelled += advance
			ball.CFrame = CFrame.lookAt(position, position + dir)
			if onStep and onStep(position, travelled) then
				done = true
				break
			end
			if travelled >= pellet.MAX_RANGE then
				done = true
				break
			end
		end
		if done then
			connection:Disconnect()
			if ball.Parent then
				ball:Destroy()
			end
		end
	end)
	Debris:AddItem(ball, pellet.LIFETIME + 0.5)
	return ball
end

return pellet
