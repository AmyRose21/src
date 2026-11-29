-- Script para controlar el efecto pulsante de las Chaos Emeralds
-- Versión simplificada y robusta

local emeraldNames = {
	"blue_emerald",
	"silver_emerald", 
	"purple_emerald",
	"red_emerald",
	"yellow_emerald",
	"green_emerald",
	"cyan_emerald"
}

-- Función para iniciar la animación de un PulsingAura
local function startPulsingAnimation(emerald)
	local aura = emerald:FindFirstChild("PulsingAura")
	if not aura then return end
	
	local chaosEmerald = emerald:FindFirstChild("ChaosEmerald")
	if not chaosEmerald then return end
	
	-- Variables para la animación
	local maxSize = 4.5
	local minSize = 2.5
	local minTransparency = 0.6
	local maxTransparency = 0.9
	local speed = 2
	local time = 0
	
	-- Iniciar la animación del pulso
	task.spawn(function()
		while aura and aura.Parent do
			time = time + (0.03 * speed)
			
			-- Calcular el tamaño pulsante usando seno
			local pulseFactor = (math.sin(time) + 1) / 2
			local currentSize = minSize + (maxSize - minSize) * pulseFactor
			local currentTransparency = minTransparency + (maxTransparency - minTransparency) * pulseFactor
			
			-- Aplicar cambios
			aura.Size = Vector3.new(currentSize, currentSize, currentSize)
			aura.Transparency = currentTransparency
			local auraLight = aura:FindFirstChild("AuraLight")
			if auraLight then
				auraLight.Brightness = 2 + pulseFactor * 2
				auraLight.Range = 15 + pulseFactor * 6
			end
			
			task.wait(0.03)
		end
	end)
end

-- Esperar a que el workspace esté completamente cargado
task.wait(1)

-- Iniciar animaciones para todas las esmeraldas existentes
for _, emeraldName in emeraldNames do
	local emerald = workspace:FindFirstChild(emeraldName)
	if emerald then
		startPulsingAnimation(emerald)
	end
end

-- Crear auras para esmeraldas que se agreguen en el futuro
workspace.ChildAdded:Connect(function(child)
	for _, emeraldName in emeraldNames do
		if child.Name == emeraldName and child:IsA("Model") then
			task.wait(0.5)
			startPulsingAnimation(child)
			break
		end
	end
end)