--!strict
-- HILL TOP Spring Handler
-- Este script maneja los trampolines del mapa HILL TOP

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Configuración de springs
local SPRING_CONFIG = {
	["flower_spring"] = { bounceHeight = 80, bounceDirection = Vector3.new(0, 1, 0) },
	["flower_spring_powerful"] = { bounceHeight = 120, bounceDirection = Vector3.new(0, 1, 0) },
	["flower_spring_sideways"] = { bounceHeight = 80, bounceDirection = Vector3.new(1, 0.5, 0) },
	["flower_spring_sideways_stronger"] = { bounceHeight = 100, bounceDirection = Vector3.new(1, 0.5, 0) }
}

local cooldownTime = 0.5
local cooldowns = {}

-- Función para reproducir sonido de spring
local function playSpringSound(springPart)
	local sound = springPart:FindFirstChild("SonicSpring")
	if not sound then
		-- Buscar en padres
		local parent = springPart.Parent
		while parent do
			sound = parent:FindFirstChild("SonicSpring")
			if sound then break end
			parent = parent.Parent
		end
	end
	if sound and sound:IsA("Sound") then
		sound:Play()
	end
end

-- Función principal cuando un jugador toca un spring
local function onSpringTouched(springPart, hit, springType)
	local character = hit.Parent
	if not character then return end

	local player = Players:GetPlayerFromCharacter(character)
	if not player then return end

	-- Verificar cooldown
	if cooldowns[player] and os.clock() - cooldowns[player] < cooldownTime then
		return
	end

	-- Buscar HumanoidRootPart
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	-- Obtener configuración del tipo de spring
	local config = SPRING_CONFIG[springType]
	if not config then
		config = SPRING_CONFIG["flower_spring"] -- Default
	end

	-- Reproducir sonido
	playSpringSound(springPart)

	-- Aplicar impulso
	cooldowns[player] = os.clock()
	
	local direction = config.bounceDirection
	-- Rotar la dirección según la orientación del spring
	local springCFrame = springPart.CFrame
	local rotatedDirection = springCFrame:VectorToWorldSpace(direction)
	
	hrp.AssemblyLinearVelocity = Vector3.new(
		rotatedDirection.X * config.bounceHeight,
		rotatedDirection.Y * config.bounceHeight,
		rotatedDirection.Z * config.bounceHeight
	)
	-- [AC-V1] Gracia para el guardián de movimiento (impulso legítimo del spring).
	do local g = player and player.Character; if g then g:AddTag("acPhysGrace"); task.delay(1.5, function() if g and g.Parent then g:RemoveTag("acPhysGrace") end end) end end
end

-- Configurar un spring individual
local function setupSpring(springModel, springType)
	-- Buscar el part que detecta colisiones (Circle o Pad_Polished.Cylinder)
	local hitbox = nil
	
	-- Intentar encontrar el Circle dentro de Spring_Thin
	local springThin = springModel:FindFirstChild("Spring_Thin")
	if springThin then
		hitbox = springThin:FindFirstChild("Circle")
	end
	
	-- Si no encontró, buscar en Pad_Polished.Cylinder
	if not hitbox then
		local padPolished = springModel:FindFirstChild("Pad_Polished")
		if padPolished then
			hitbox = padPolished:FindFirstChild("Cylinder")
		end
	end
	
	if hitbox and hitbox:IsA("BasePart") then
		hitbox.Touched:Connect(function(hit)
			onSpringTouched(hitbox, hit, springType)
		end)
		return true
	end
	
	return false
end

-- Configurar todos los springs del mapa
local function setupAllSprings(mapFolder)
	local count = 0
	
	for springType, _ in pairs(SPRING_CONFIG) do
		for _, springModel in ipairs(mapFolder:GetDescendants()) do
			if springModel.Name == springType and springModel:IsA("Model") then
				if setupSpring(springModel, springType) then
					count = count + 1
				end
			end
			end
		end
	end
	
	print("[HILL TOP] " .. count .. " trampolines configurados correctamente")
	return count
end

-- Monitorear cuando se carga el mapa
local function waitForMap()
	local gameFolder = Workspace:FindFirstChild("game")
	if not gameFolder then return 0 end

	local mapList = gameFolder:FindFirstChild("currentMap")
	if not mapList then return 0 end

	local hillTopMap = mapList:FindFirstChild("HILL TOP")
	if not hillTopMap then return 0 end

	return setupAllSprings(hillTopMap)
end

-- Escuchar cuando se añade un nuevo mapa
Workspace.DescendantAdded:Connect(function(descendant)
	if descendant.Name == "HILL TOP" and descendant.Parent and descendant.Parent.Name == "currentMap" then
		task.wait(1) -- Esperar a que el mapa se cargue completamente
		waitForMap()
	end
end)

-- Intentar configurar si el mapa ya está cargado
task.wait(2)
waitForMap()