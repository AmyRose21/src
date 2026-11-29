--!strict
-- ServerScriptService/FireTornadoEffect.server.luau
-- Dinamiza automáticamente todos los 'fireTornado' sin generar Memory Leaks

local fireColors = {
	Color3.fromRGB(255, 255, 0),   -- Amarillo brillante
	Color3.fromRGB(255, 200, 0),   -- Amarillo naranja
	Color3.fromRGB(255, 150, 0),   -- Naranja
	Color3.fromRGB(255, 100, 0),   -- Naranja rojizo
	Color3.fromRGB(255, 50, 0),    -- Rojo naranja
	Color3.fromRGB(255, 0, 0),     -- Rojo intenso
}

local activeTornados = {}

-- Registra al tornado en memoria con todo su Setup extraído
local function trackFireTornado(tornadoInstance: Instance)
	if not tornadoInstance:IsA("BasePart") and not tornadoInstance:IsA("Model") then return end
	if activeTornados[tornadoInstance] then return end

	local light = tornadoInstance:FindFirstChild("FireGlow") or tornadoInstance:FindFirstChildWhichIsA("PointLight", true)
	local fireEffect = tornadoInstance:FindFirstChild("FireEffect") or tornadoInstance:FindFirstChildWhichIsA("Fire", true)

	activeTornados[tornadoInstance] = {
		ColorIndex = 1,
		LightComp = light,
		FireComp = fireEffect
	}

	-- Auto limpiarse si Blaze / el servidor lo destruye para que el mapa no tire error de RAM (Memoria suelta)
	local conn: RBXScriptConnection
	conn = tornadoInstance.Destroying:Connect(function()
		activeTornados[tornadoInstance] = nil
		if conn then conn:Disconnect() end
	end)
end

-- Listener principal que vigila al mapa las 24hrs por si uno se activa!
workspace.DescendantAdded:Connect(function(descendant)
	if descendant.Name == "fireTornado" then
		trackFireTornado(descendant)
	end
end)

-- (Fallback): Analizamos si existe de un inicio y por azar del load-queue saltamos un track a algo preexistente.
for _, object in ipairs(workspace:GetDescendants()) do
	if object.Name == "fireTornado" then
		trackFireTornado(object)
	end
end


-- El motor de Pulso 0.1 de Servidor en Segundo plano sin estorbar hilos main. 
task.spawn(function()
	while task.wait(0.1) do
		for tornado, visualData in pairs(activeTornados) do
			if not tornado.Parent then
				activeTornados[tornado] = nil
				continue
			end

			-- Desfilaje ColorIndex al azar y asignativo al arreglo inicial que pediste
			visualData.ColorIndex = visualData.ColorIndex % #fireColors + 1
			local colorSelected = fireColors[visualData.ColorIndex]

			if tornado:IsA("BasePart") then
				tornado.Color = colorSelected
			end

			if visualData.LightComp then
				visualData.LightComp.Color = colorSelected
				visualData.LightComp.Brightness = 2 + (math.random() * 2)
			end

			if visualData.FireComp then
				visualData.FireComp.Color = colorSelected
				visualData.FireComp.SecondaryColor = fireColors[math.random(1, #fireColors)]
			end
		end
	end
end)

print("[VFX] -> Servidor Iniciado y Leyendo FireTornado Dynamicos...")