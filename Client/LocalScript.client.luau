local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Registro de alas activas en el Workspace
local activeWings = {}

-- Configuración Física de Resorte para las alas
local TENSION = 30  
local DAMPING = 12  
local TRANSITION_SPEED = 6

-- [NUEVO] Función de búsqueda ascendente para encontrar al personaje sin importar dónde estén soldadas las alas
local function findCharacter(instance)
	local current = instance.Parent
	while current and current ~= workspace do
		if current:IsA("Model") and current:FindFirstChildOfClass("Humanoid") then
			return current
		end
		current = current.Parent
	end
	return nil
end

-- Identificar los huesos de un modelo DoomWings o de la malla Doom directamente
local function getBones(instance)
	local doom = instance
	if instance.Name == "DoomWings" then
		doom = instance:FindFirstChild("Doom")
	end
	if not doom then return nil end

	local r1 = doom:FindFirstChild("Bone")
	local r2 = r1 and r1:FindFirstChild("Bone.001")
	local r3 = r2 and r2:FindFirstChild("Bone.002")
	local r4 = r3 and r3:FindFirstChild("Bone.003")

	local l1 = doom:FindFirstChild("Bone.007")
	local l2 = l1 and l1:FindFirstChild("Bone.006")
	local l3 = l2 and l2:FindFirstChild("Bone.005")
	local l4 = l3 and l3:FindFirstChild("Bone.004")

	if not (r1 and r2 and r3 and r4 and l1 and l2 and l3 and l4) then return nil end

	return {
		r1 = r1, r2 = r2, r3 = r3, r4 = r4,
		l1 = l1, l2 = l2, l3 = l3, l4 = l4
	}
end

-- Registrar un par de alas detectado en el juego
local function registerWings(wingsInstance)
	if activeWings[wingsInstance] then return end

	-- [FIX] Buscar personaje escalando hacia arriba en el explorador
	local character = findCharacter(wingsInstance)
	if not character or not character:IsA("Model") then return end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local bones = getBones(wingsInstance)

	if humanoid and hrp and bones then
		-- Si es el modelo "DoomWings" buscamos su hijo "Doom", si las pusiste sueltas usamos la malla directa
		local doom = wingsInstance.Name == "DoomWings" and wingsInstance:FindFirstChild("Doom") or wingsInstance
		if not doom then return end

		-- Asegurarse de que no estén ancladas físicamente para que las deformaciones ocurran
		pcall(function()
			doom.Anchored = false
			doom.CanCollide = false
			doom.CanQuery = false
		end)

		activeWings[wingsInstance] = {
			char = character,
			hum = humanoid,
			hrp = hrp,
			bones = bones,
			doom = doom,
			lastPos = doom.Position,
			smoothedVelocity = Vector3.zero,
			swaySpring = Vector3.zero,
			swayVelocity = Vector3.zero,
			animWeights = { Hover = 0, Idle = 1, Gliding = 0, FlyingForward = 0, Physics = 0, Dead = 0 },
			currentAnimation = "Idle"
		}

		local destroyConn
		destroyConn = wingsInstance.Destroying:Connect(function()
			destroyConn:Disconnect()
			activeWings[wingsInstance] = nil
		end)
	end
end

-- Escaneo dinámico de alas en el mapa
local function scanForWings(parent)
	for _, child in ipairs(parent:GetChildren()) do
		if (child.Name == "DoomWings" or child.Name == "Doom") and (child:IsA("Model") or child:IsA("BasePart")) then
			task.spawn(registerWings, child)
		end
		scanForWings(child)
	end
end

workspace.DescendantAdded:Connect(function(descendant)
	if (descendant.Name == "DoomWings" or descendant.Name == "Doom") and (descendant:IsA("Model") or descendant:IsA("BasePart")) then
		task.wait(0.2) -- Esperar a que se suelde y cargue en el personaje
		registerWings(descendant)
	end
end)

-- [S69 · RENDIMIENTO] El respaldo de abajo ya no recorre TODO el Workspace
-- instancia por instancia (los mapas tienen 20-47 mil: en movil era un tiron
-- cada 3 segundos, en todos los clientes). Solo pueden registrarse alas que
-- cuelguen de un modelo con Humanoid (findCharacter de arriba), asi que el
-- respaldo mira:
--   · scanCharacters: los modelos con Humanoid de primer nivel del Workspace
--     (los personajes de los jugadores y los NPCs/dummies), unos cientos de
--     instancias en total, cada 3 s igual que antes;
--   · scanContainers: el resto de carpetas/modelos de primer nivel con la
--     busqueda recursiva NATIVA (FindFirstChild recursivo, en C++, sin crear
--     una tabla por instancia), cada 15 s. Encuentra la primera coincidencia
--     de cada nombre por carpeta.
-- workspace.DescendantAdded (arriba) sigue detectando cualquier ala en cuanto
-- aparece, en cualquier parte del Workspace.
local CONTAINER_SCAN_INTERVAL = 15
local WING_NAMES = { "DoomWings", "Doom" }

local function isCharacterModel(instance)
	return instance:IsA("Model") and instance:FindFirstChildOfClass("Humanoid") ~= nil
end

local function scanCharacters()
	for _, child in ipairs(workspace:GetChildren()) do
		if isCharacterModel(child) then
			scanForWings(child)
		end
	end
end

local function scanContainers()
	for _, child in ipairs(workspace:GetChildren()) do
		if not isCharacterModel(child) and (child:IsA("Folder") or child:IsA("Model")) then
			for _, wingName in ipairs(WING_NAMES) do
				local found = child:FindFirstChild(wingName, true)
				if found and (found:IsA("Model") or found:IsA("BasePart")) then
					task.spawn(registerWings, found)
				end
			end
		end
	end
end

task.spawn(function()
	local sinceContainerScan = CONTAINER_SCAN_INTERVAL -- la pasada larga sale ya al inicio
	while true do
		scanCharacters()
		if sinceContainerScan >= CONTAINER_SCAN_INTERVAL then
			sinceContainerScan = 0
			scanContainers()
		end
		sinceContainerScan += 3
		task.wait(3) -- Escaneo de respaldo en segundo plano cada 3s
	end
end)

-- =========================================
-- BUCLE PRINCIPAL DE ANIMACIÓN Y FÍSICAS (RenderStepped)
-- =========================================
RunService.RenderStepped:Connect(function(dt)
	local t = tick()

	for wingsInstance, data in pairs(activeWings) do
		local char = data.char
		local hum = data.hum
		local hrp = data.hrp
		local bones = data.bones
		local doom = data.doom

		if not char.Parent or not hrp.Parent or not hum.Parent or not doom.Parent then
			activeWings[wingsInstance] = nil
			continue
		end

		-- 1. DETECCIÓN AUTOMÁTICA DE ESTADO EN TIEMPO REAL
		local isGrounded = hum.FloorMaterial ~= Enum.Material.Air
		local worldVel = hrp.AssemblyLinearVelocity
		local speed = worldVel.Magnitude
		local isDead = hum.Health <= 0 or char:HasTag("dead") or char:HasTag("downed")
		local isFlying = char:HasTag("flying") or char:HasTag("gliding") or char:GetAttribute("IsSuperForm") == true

		local targetAnim = "Idle"
		if isDead then
			targetAnim = "Dead"
		elseif isFlying then
			targetAnim = (speed > 15) and "FlyingForward" or "Hover"
		elseif not isGrounded then
			targetAnim = "Gliding"
		elseif speed > 2 then
			targetAnim = "Physics"
		else
			targetAnim = "Idle"
		end

		data.currentAnimation = targetAnim

		-- 2. CALCULAR FÍSICAS DE INERCIA (SPRING)
		local rawLocalVel = hrp.CFrame:VectorToObjectSpace(worldVel)
		data.smoothedVelocity = data.smoothedVelocity:Lerp(rawLocalVel, 10 * dt)

		local targetX = math.clamp(data.smoothedVelocity.Y * 1.5, -40, 40)
		local targetY = math.clamp(data.smoothedVelocity.Z * 1.5, -50, 50)
		local targetZ = math.clamp(data.smoothedVelocity.X * 1.2, -35, 35)

		local targetSway = Vector3.new(targetX, targetY, targetZ)
		local accel = (targetSway - data.swaySpring) * TENSION - data.swayVelocity * DAMPING
		data.swayVelocity = data.swayVelocity + accel * dt
		data.swaySpring = data.swaySpring + data.swayVelocity * dt

		-- 3. MEZCLADOR DE ANIMACIONES (BLEND TREE)
		for name, weight in pairs(data.animWeights) do
			local targetWeight = (name == data.currentAnimation) and 1 or 0
			data.animWeights[name] = math.clamp(weight + (targetWeight - weight) * TRANSITION_SPEED * dt, 0, 1)
		end

		local r1x, r1y, r1z, r2x, r2y, r2z, r3x, r3y, r3z, r4x, r4y, r4z = 0,0,0, 0,0,0, 0,0,0, 0,0,0
		local l1x, l1y, l1z, l2x, l2y, l2z, l3x, l3y, l3z, l4x, l4y, l4z = 0,0,0, 0,0,0, 0,0,0, 0,0,0

		-- === [HOVER] ===
		if data.animWeights.Hover > 0.001 then
			local w = data.animWeights.Hover
			local timeAdj = t * 3.5
			local intensity = 25
			local delayOff = 0.4

			r1x += math.rad(math.sin(timeAdj) * intensity) * w
			r2x += math.rad(math.sin(timeAdj - delayOff) * (intensity * 0.8)) * w
			r3x += math.rad(math.sin(timeAdj - delayOff * 2) * (intensity * 0.6)) * w
			r4x += math.rad(math.sin(timeAdj - delayOff * 3) * (intensity * 0.4)) * w

			l1x += math.rad(-math.sin(timeAdj) * intensity) * w
			l2x += math.rad(-math.sin(timeAdj - delayOff) * (intensity * 0.8)) * w
			l3x += math.rad(-math.sin(timeAdj - delayOff * 2) * (intensity * 0.6)) * w
			l4x += math.rad(-math.sin(timeAdj - delayOff * 3) * (intensity * 0.4)) * w
		end

		-- === [IDLE] ===
		if data.animWeights.Idle > 0.001 then
			local w = data.animWeights.Idle
			local timeAdj = t * 1.2
			local intensity = 6
			local delayOff = 0.5
			local baseAngle = -20

			r1x += math.rad(baseAngle + math.sin(timeAdj) * intensity) * w
			r2x += math.rad(math.sin(timeAdj - delayOff) * (intensity * 0.8)) * w
			r3x += math.rad(math.sin(timeAdj - delayOff * 2) * (intensity * 0.6)) * w
			r4x += math.rad(math.sin(timeAdj - delayOff * 3) * (intensity * 0.4)) * w

			l1x += math.rad(-baseAngle - math.sin(timeAdj) * intensity) * w
			l2x += math.rad(-math.sin(timeAdj - delayOff) * (intensity * 0.8)) * w
			l3x += math.rad(-math.sin(timeAdj - delayOff * 2) * (intensity * 0.6)) * w
			l4x += math.rad(-math.sin(timeAdj - delayOff * 3) * (intensity * 0.4)) * w
		end

		-- === [GLIDING] ===
		if data.animWeights.Gliding > 0.001 then
			local w = data.animWeights.Gliding
			local timeAdj = t * 20
			local intensity = 1.5
			local baseAngle = 25

			r1x += math.rad(baseAngle + math.sin(timeAdj) * intensity) * w
			r4x += math.rad(math.sin(timeAdj) * (intensity * 2)) * w

			l1x += math.rad(-baseAngle - math.sin(timeAdj) * intensity) * w
			l4x += math.rad(-math.sin(timeAdj) * (intensity * 2)) * w
		end

		-- === [FLYING FORWARD] ===
		if data.animWeights.FlyingForward > 0.001 then
			local w = data.animWeights.FlyingForward
			local timeAdj = t * 3.0         
			local flapAmplitude = 8         
			local baseAngleX = -5           
			local baseAngleY = -12          
			local delayOff = 0.5            

			r1x += math.rad(baseAngleX + math.sin(timeAdj) * flapAmplitude) * w
			r1y += math.rad(baseAngleY) * w
			r2x += math.rad(math.sin(timeAdj - delayOff) * (flapAmplitude * 0.7)) * w
			r3x += math.rad(math.sin(timeAdj - delayOff * 2) * (flapAmplitude * 0.4)) * w
			r4x += math.rad(math.sin(timeAdj - delayOff * 3) * (flapAmplitude * 0.2)) * w

			l1x += math.rad(-baseAngleX - math.sin(timeAdj) * flapAmplitude) * w
			l1y += math.rad(-baseAngleY) * w
			l2x += math.rad(-math.sin(timeAdj - delayOff) * (flapAmplitude * 0.7)) * w
			l3x += math.rad(-math.sin(timeAdj - delayOff * 2) * (flapAmplitude * 0.4)) * w
			l4x += math.rad(-math.sin(timeAdj - delayOff * 3) * (flapAmplitude * 0.2)) * w
		end

		-- === [PHYSICS] ===
		if data.animWeights.Physics > 0.001 then
			local w = data.animWeights.Physics
			local speedMag = math.abs(data.smoothedVelocity.Z) + math.abs(data.smoothedVelocity.X)
			local walkSpeed = math.clamp(speedMag * 0.4, 3, 15)
			local walkCycle = math.sin(t * walkSpeed) * (speedMag > 2 and 6 or 2)

			r1x += math.rad(walkCycle + data.swaySpring.X) * w
			r1y += math.rad(data.swaySpring.Y) * w
			r1z += math.rad(data.swaySpring.Z) * w
			r2x += math.rad(walkCycle * 0.8) * w
			r2y += math.rad(data.swaySpring.Y * 0.5) * w
			r3x += math.rad(walkCycle * 0.6) * w
			r3y += math.rad(data.swaySpring.Y * 0.3) * w
			r4x += math.rad(walkCycle * 0.4) * w

			l1x += math.rad(-walkCycle - data.swaySpring.X) * w
			l1y += math.rad(-data.swaySpring.Y) * w
			l1z += math.rad(data.swaySpring.Z) * w
			l2x += math.rad(-walkCycle * 0.8) * w
			l2y += math.rad(-data.swaySpring.Y * 0.5) * w
			l3x += math.rad(-walkCycle * 0.6) * w
			l3y += math.rad(-data.swaySpring.Y * 0.3) * w
			l4x += math.rad(-walkCycle * 0.4) * w
		end

		-- === [DEAD / DOWNED] ===
		if data.animWeights.Dead > 0.001 then
			local w = data.animWeights.Dead
			local baseAngleX = -45 -- Alas totalmente caídas
			local baseAngleY = 5   -- Cerradas levemente hacia el cuerpo

			r1x += math.rad(baseAngleX) * w
			r1y += math.rad(baseAngleY) * w
			r2x += math.rad(-15) * w
			r3x += math.rad(-10) * w

			l1x += math.rad(-baseAngleX) * w
			l1y += math.rad(-baseAngleY) * w
			l2x += math.rad(15) * w
			l3x += math.rad(10) * w
		end

		-- 4. APLICAR ÁNGULOS FINALES
		bones.r1.Transform = CFrame.Angles(r1x, r1y, r1z)
		bones.r2.Transform = CFrame.Angles(r2x, r2y, r2z)
		bones.r3.Transform = CFrame.Angles(r3x, r3y, r3z)
		bones.r4.Transform = CFrame.Angles(r4x, r4y, r4z)

		bones.l1.Transform = CFrame.Angles(l1x, l1y, l1z)
		bones.l2.Transform = CFrame.Angles(l2x, l2y, l2z)
		bones.l3.Transform = CFrame.Angles(l3x, l3y, l3z)
		bones.l4.Transform = CFrame.Angles(l4x, l4y, l4z)
	end
end)