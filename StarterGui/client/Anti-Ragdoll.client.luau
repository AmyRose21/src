-- [[ ANTI-RAGDOLL HYBRID SYSTEM (GLOBAL) ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

warn("⚠️ [INICIO] El script Anti-Ragdoll híbrido ha comenzado a leerse...")

local Connection = nil

local function ActivarProteccion(character)
	warn("✅ [DETECTADO] Nuevo personaje encontrado: " .. character.Name)

	-- Esperamos al humanoide de forma segura (sin congelar todo el script)
	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then
		warn("⏳ Esperando al Humanoid...")
		humanoid = character:WaitForChild("Humanoid", 10)
	end

	local rootPart = character:FindFirstChild("HumanoidRootPart")

	if not humanoid or not rootPart then
		warn("❌ ERROR: No se encontró Humanoid o RootPart. Abortando.")
		return
	end

	warn("🛡️ [ACTIVADO] Protección Anti-Ragdoll lista en el personaje.")

	-- 1. ANCLA DE ESTABILIDAD (BodyGyro de tu versión antigua)
	-- Si ya existe uno viejo, lo borramos para evitar duplicados
	local oldGyro = rootPart:FindFirstChild("AntiRagdollGyro")
	if oldGyro then oldGyro:Destroy() end

	local gyro = Instance.new("BodyGyro")
	gyro.Name = "AntiRagdollGyro"
	gyro.P = 9e9
	-- [FIX ROTACIÓN ANDROID] Eje Y en 0 para no pelear contra el AutoRotate del Humanoid
	gyro.MaxTorque = Vector3.new(9e9, 0, 9e9) 
	gyro.CFrame = rootPart.CFrame
	gyro.Parent = rootPart

	-- 2. DESCONECTAR EL ANTERIOR (Si existía)
	if Connection then Connection:Disconnect() end

	-- 3. BUCLE DE PROTECCIÓN (Heartbeat)
	Connection = RunService.Heartbeat:Connect(function()
		if not character.Parent or humanoid.Health <= 0 then
			if Connection then Connection:Disconnect() end
			return
		end

		-- EXCEPCIONES: Si el juego realmente quiere aplicar una física forzada por habilidad (Grab, Pickup, etc.)
		local isRestricted = character:HasTag("ragdolled") 
			or character:HasTag("Pickup") 
			or character:HasTag("grabbed") 
			or character:HasTag("trophyGrabbed") -- [GRAB-V2] trofeos de la dueña
			or character:HasTag("SilverGrabbed") 
			or character:HasTag("chokeGrabbed")
			or character:HasTag("pushed")

		if isRestricted then
			gyro.MaxTorque = Vector3.new(0, 0, 0) -- Apagar giroscopio temporalmente para permitir stuns/arrastres
			return
		else
			gyro.MaxTorque = Vector3.new(9e9, 0, 9e9) -- Encender para mantener erguido
		end

		-- A. Mantener el Gyro orientado (Solo afecta X y Z gracias al MaxTorque Y = 0)
		gyro.CFrame = CFrame.new(rootPart.Position, rootPart.Position + rootPart.CFrame.LookVector)

		-- B. Forzar estados
		humanoid.PlatformStand = false
		humanoid.Sit = false

		-- Si detecta caída o ragdoll, lo fuerza a correr (De tu versión clásica)
		local state = humanoid:GetState()
		if state == Enum.HumanoidStateType.Ragdoll or 
			state == Enum.HumanoidStateType.FallingDown or 
			state == Enum.HumanoidStateType.PlatformStanding then

			humanoid:ChangeState(Enum.HumanoidStateType.Running)
		end

		-- C. Reactivar articulaciones (Motor6D)
		for _, joint in pairs(character:GetDescendants()) do
			if joint:IsA("Motor6D") and joint.Enabled == false then
				joint.Enabled = true
			end
		end
	end)
end

-- --- INICIALIZACIÓN SEGURA ---

if LocalPlayer.Character then
	task.spawn(function()
		ActivarProteccion(LocalPlayer.Character)
	end)
else
	warn("ℹ️ Esperando a que el personaje aparezca por primera vez...")
end

-- Conectar al evento de reaparición
LocalPlayer.CharacterAdded:Connect(function(char)
	task.spawn(function()
		task.wait(0.5) -- Pequeña espera para asegurar que cargó la física
		ActivarProteccion(char)
	end)
end)

warn("🏁 [FIN] Script de protección cargado completamente en memoria.")