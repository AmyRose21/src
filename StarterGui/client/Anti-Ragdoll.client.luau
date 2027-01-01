-- [[ ANTI-RAGDOLL HYBRID SYSTEM (GLOBAL) ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

warn("⚠️ [INICIO] El script Anti-Ragdoll híbrido ha comenzado a leerse...")

local Connection = nil
local StateConnection = nil -- [S76] reaccion inmediata a FallingDown / Ragdoll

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

	-- [S76 · FIX "SE TIRAN EN RAGDOLL"] Dos causas en la version anterior:
	--   (1) Para levantar al personaje hacia ChangeState(Running) desde FallingDown / Ragdoll,
	--       y el motor NO acepta esa transicion: desde "tirado" la unica salida legal es
	--       GettingUp. El personaje se quedaba en el suelo hasta que el motor se levantaba solo.
	--   (2) Solo REACCIONABA a la caida (una vez ya tirado). Ahora, mientras el juego no pida
	--       una fisica forzada (ragdoll de stun, agarres...), los estados FallingDown y Ragdoll
	--       van DESACTIVADOS: el personaje no puede "tropezar". En cuanto el juego pone uno de
	--       esos tags, se vuelven a activar para que el ragdoll de stun siga igual.
	local isRestrictedNow
	isRestrictedNow = function()
		-- EXCEPCIONES: el juego quiere una fisica forzada (ragdoll de stun, Grab, Pickup, etc.)
		return character:HasTag("ragdolled")
			or character:HasTag("Pickup")
			or character:HasTag("grabbed")
			or character:HasTag("trophyGrabbed") -- [GRAB-V2] trofeos de la dueña
			or character:HasTag("SilverGrabbed")
			or character:HasTag("chokeGrabbed")
			or character:HasTag("pushed")
	end

	local function setTripStatesEnabled(enabled)
		pcall(function()
			humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, enabled)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, enabled)
		end)
	end
	local tripStatesEnabled = nil -- nil = aun no aplicado

	local function recoverIfTripped()
		if isRestrictedNow() then
			return
		end
		local state = humanoid:GetState()
		if state == Enum.HumanoidStateType.Ragdoll
			or state == Enum.HumanoidStateType.FallingDown
			or state == Enum.HumanoidStateType.PlatformStanding then
			-- salida legal del estado "tirado": levantarse (GettingUp). Running desde ahi se ignora.
			rootPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end

	-- reaccion inmediata (sin esperar al siguiente Heartbeat)
	StateConnection = humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.FallingDown
			or newState == Enum.HumanoidStateType.Ragdoll
			or newState == Enum.HumanoidStateType.PlatformStanding then
			recoverIfTripped()
		end
	end)

	-- 2. DESCONECTAR EL ANTERIOR (Si existía)
	if Connection then Connection:Disconnect() end

	-- 3. BUCLE DE PROTECCIÓN (Heartbeat)
	Connection = RunService.Heartbeat:Connect(function()
		if not character.Parent or humanoid.Health <= 0 then
			if Connection then Connection:Disconnect() end
			if StateConnection then StateConnection:Disconnect() end
			return
		end

		local isRestricted = isRestrictedNow()

		if isRestricted then
			gyro.MaxTorque = Vector3.new(0, 0, 0) -- Apagar giroscopio temporalmente para permitir stuns/arrastres
			if tripStatesEnabled ~= true then
				tripStatesEnabled = true
				setTripStatesEnabled(true) -- el ragdoll de stun necesita esos estados
			end
			return
		else
			gyro.MaxTorque = Vector3.new(9e9, 0, 9e9) -- Encender para mantener erguido
			-- (tambien si OTRO script re-activo por su cuenta los estados de tropezar)
			local tripBackOn = humanoid:GetStateEnabled(Enum.HumanoidStateType.FallingDown)
				or humanoid:GetStateEnabled(Enum.HumanoidStateType.Ragdoll)
			if tripStatesEnabled ~= false or tripBackOn then
				tripStatesEnabled = false
				setTripStatesEnabled(false) -- no se puede tropezar
			end
		end

		-- A. Mantener el Gyro orientado (Solo afecta X y Z gracias al MaxTorque Y = 0)
		gyro.CFrame = CFrame.new(rootPart.Position, rootPart.Position + rootPart.CFrame.LookVector)

		-- B. Forzar estados
		humanoid.PlatformStand = false
		humanoid.Sit = false

		-- Si aun asi esta tirado (p. ej. un script lo forzo), se levanta por la via legal
		recoverIfTripped()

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