--!strict
-- SuperFormInput.client.luau
-- Detecta la tecla 'P' para Super Form + Tecla 'R' para Vuelo (Super Amy)
-- VERSIÓN FINAL: Movimiento corregido, animaciones sincronizadas con estado.

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
-- [NUEVO] Servicio necesario para detectar el Morph
local CollectionService = game:GetService("CollectionService") 

local LocalPlayer = Players.LocalPlayer
local AMY_PRIME_USER = "AmyRose_Dm0" -- Usuario autorizado

-- ============================================
-- SISTEMA DE DEBUG
-- ============================================
local function debugLog(message, messageType)
	messageType = messageType or "INFO"
	local prefix = "[SUPER FORM INPUT]"

	if messageType == "ERROR" then
		warn(prefix .. " ❌ [" .. messageType .. "] " .. message)
	elseif messageType == "SUCCESS" then
		print(prefix .. " ✅ [" .. messageType .. "] " .. message)
	else
		-- print(prefix .. " ℹ️ [" .. messageType .. "] " .. message) -- Spam reducido
	end
end

if LocalPlayer.Name ~= AMY_PRIME_USER then
	script:Destroy()
	return
end

local REMOTE_NAME = "ToggleSuperForm"
local remoteEvent = ReplicatedStorage:WaitForChild(REMOTE_NAME, 10)


-- ============================================
-- CONFIGURACIÓN DE ANIMACIONES
-- ============================================
local ANIMATION_IDS = {
	Idle   = "rbxassetid://101083175667456",
	Walk   = "rbxassetid://120291453234822",
	Run    = "rbxassetid://121148605182270",
	Spring = "rbxassetid://115367401064228", -- Animación solicitada para subir
	Fall   = "rbxassetid://122287469023726"  -- Animación estándar de caída
}

-- ============================================
-- VARIABLES DE VUELO
-- ============================================
local character = LocalPlayer.Character
local humanoidRootPart = nil
local humanoid = nil
local isFlying = false
local isSuperForm = false
local flightConnection = nil

-- Configuración de Vuelo
local FLIGHT_SPEED = 70
local ASCEND_SPEED = 50
local DESCEND_SPEED = 30
local ACTIVATION_KEY = Enum.KeyCode.R 

-- Gestión de Animaciones
local loadedTracks = {}
local currentAnimName = ""

-- Referencia a Stats (para saber si corre o camina)
local playerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
local statsConfig = playerGui and playerGui:FindFirstChild("stats")

-- ============================================
-- FUNCIONES DE ANIMACIÓN
-- ============================================
local function loadAnimations(humanoid)
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator", humanoid)
	end
	
	loadedTracks = {} -- Limpiar tabla anterior
	
	for name, id in pairs(ANIMATION_IDS) do
		local anim = Instance.new("Animation")
		anim.AnimationId = id
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4 -- Prioridad alta para sobreescribir todo
		track.Looped = true
		loadedTracks[name] = track
	end
end

local function playFlightAnimation(animName)
	if currentAnimName == animName then return end -- No reiniciar si ya suena
	currentAnimName = animName
	
	-- Detener todas las otras
	for name, track in pairs(loadedTracks) do
		if name ~= animName then
			track:Stop(0.2)
		end
	end
	
	-- Reproducir la nueva
	local track = loadedTracks[animName]
	if track then
		track:Play(0.2)
	end
end

local function stopAllFlightAnimations()
	for _, track in pairs(loadedTracks) do
		track:Stop(0.1)
	end
	currentAnimName = ""
end

-- ============================================
-- VERIFICAR SUPER FORM
-- ============================================
-- ============================================
-- VERIFICAR SUPER FORM
-- ============================================
local function checkSuperForm()
	character = LocalPlayer.Character
	if not character then
		debugLog("Personaje no existe", "ERROR")
		return false
	end
	humanoid = character:FindFirstChildOfClass("Humanoid")
	humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoid then
		debugLog("Humanoid no encontrado", "ERROR")
		return false
	end
	if not humanoidRootPart then
		debugLog("HumanoidRootPart no encontrado", "ERROR")
		return false
	end

	local isSuper = character:GetAttribute("IsSuperForm") == true
	-- FIX: Excluir a Spectr de la activación de vuelo base de Prime
	local isPrime = character:GetAttribute("IsAmyPrime") == true and not character:HasTag("amyspectr")
	isSuperForm = isSuper or isPrime
	return isSuperForm
end


-- ============================================
-- LIMPIAR VUELO
-- ============================================
local function cleanupFlight()
	if flightConnection then
		flightConnection:Disconnect()
		flightConnection = nil
	end
	
	if humanoidRootPart and humanoidRootPart:FindFirstChild("superFlyBoost") then
		humanoidRootPart.superFlyBoost:Destroy()
	end
	
	if humanoid and humanoid.Parent then
		humanoid.PlatformStand = false -- Reactivar físicas normales
		humanoid.AutoRotate = true
	end
	
	stopAllFlightAnimations()
	isFlying = false
	debugLog("Vuelo desactivado", "INFO")
end

-- ============================================
-- ACTIVAR VUELO
-- ============================================
local function activateFlight()
	if not checkSuperForm() then return end
	if isFlying then return end
	
	-- Verificar que esté en el aire
	if humanoid.FloorMaterial ~= Enum.Material.Air then
		debugLog("Debes saltar para volar", "INFO")
		return
	end
	
	isFlying = true
	
	-- Preparar animaciones
	loadAnimations(humanoid)
	
	-- Configurar físicas
	humanoid.PlatformStand = true -- Importante: Desactiva el sistema de animación por defecto
	humanoid.AutoRotate = false   -- Controlamos la rotación manualmente
	
	-- Crear LinearVelocity
	local flyVelocity = Instance.new("LinearVelocity")
	flyVelocity.Name = "superFlyBoost"
	flyVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
	flyVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	flyVelocity.MaxAxesForce = Vector3.new(50000, 50000, 50000)
	flyVelocity.Parent = humanoidRootPart
	
	debugLog("Vuelo activado", "SUCCESS")
	
	-- Bucle de Vuelo
	flightConnection = RunService.Heartbeat:Connect(function()
		if not character or not character.Parent or not isSuperForm then
			cleanupFlight()
			return
		end
		
		-- Si toca el suelo, dejar de volar
		if humanoid.FloorMaterial ~= Enum.Material.Air then
			cleanupFlight()
			return
		end
		
		-- Referencia a cámara
		local camera = workspace.CurrentCamera
		local cameraLook = camera and camera.CFrame.LookVector or humanoidRootPart.CFrame.LookVector
		local flatCameraLook = Vector3.new(cameraLook.X, 0, cameraLook.Z).Unit
		local rightVector = flatCameraLook:Cross(Vector3.new(0, 1, 0))
		
		-- Inputs
		local forward = UserInputService:IsKeyDown(Enum.KeyCode.W)
		local backward = UserInputService:IsKeyDown(Enum.KeyCode.S)
		local left = UserInputService:IsKeyDown(Enum.KeyCode.A)
		local right = UserInputService:IsKeyDown(Enum.KeyCode.D)
		
		-- Construir vector horizontal
		local flightDirection = Vector3.new(0, 0, 0)
		local hasHorizontalInput = false
		
		if forward then flightDirection += flatCameraLook hasHorizontalInput = true end
		if backward then flightDirection -= flatCameraLook hasHorizontalInput = true end
		if left then flightDirection -= rightVector hasHorizontalInput = true end
		if right then flightDirection += rightVector hasHorizontalInput = true end
		
		if hasHorizontalInput then
			flightDirection = flightDirection.Unit
			
			-- Rotar personaje hacia donde se mueve
			local targetCFrame = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + flightDirection)
			-- Lerp para suavizar giro
			humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(targetCFrame, 0.2)
		end
		
		-- Inputs Verticales
		local verticalInput = 0
		local isAscending = false
		local isDescending = false
		
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			verticalInput = ASCEND_SPEED
			isAscending = true
		elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			verticalInput = -DESCEND_SPEED
			isDescending = true
		end
		
		-- Aplicar Velocidad
		if hasHorizontalInput or verticalInput ~= 0 then
			flyVelocity.VectorVelocity = (flightDirection * FLIGHT_SPEED) + Vector3.new(0, verticalInput, 0)
		else
			flyVelocity.VectorVelocity = flyVelocity.VectorVelocity * 0.95 -- Frenado suave
		end
		
		-- ============================================
		-- LÓGICA DE ANIMACIÓN (PRIORIDADES)
		-- ============================================
		if hasHorizontalInput then
			-- Prioridad 1: Movimiento Horizontal (Run/Walk)
			local isRunning = true -- Default Super Amy
			if statsConfig and statsConfig:GetAttribute("isRunning") == false then
				isRunning = false
			end
			
			if isRunning then
				playFlightAnimation("Run")
			else
				playFlightAnimation("Walk")
			end
			
		elseif isAscending then
			-- Prioridad 2: Subir sin moverse (Spring)
			playFlightAnimation("Spring")
			
		elseif isDescending then
			-- Prioridad 3: Bajar sin moverse (Fall)
			playFlightAnimation("Fall")
			
		else
			-- Prioridad 4: Quieto (Idle)
			playFlightAnimation("Idle")
		end
	end)
end

-- ============================================
-- DETECTOR DE INPUT
-- ============================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.P then
		local char = LocalPlayer.Character
		-- FIX: No mandar señal de Súper Forma si eres Spectr
		if char and char:GetAttribute("IsAmyPrime") and not char:HasTag("amyspectr") then
			if remoteEvent then remoteEvent:FireServer() end
		end
	end
	if input.KeyCode == ACTIVATION_KEY then
		if not checkSuperForm() then return end
		if isFlying then
			cleanupFlight()
		else
			activateFlight()
		end
	end
end)

-- ============================================
-- DETECTOR DE ESTADO
-- ============================================
LocalPlayer.CharacterAdded:Connect(function(newChar)
	character = newChar
	cleanupFlight()
	task.wait(1)
	-- Actualizar referencia de stats al respawnear
	playerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
	if playerGui then
		statsConfig = playerGui:FindFirstChild("stats")
	end
	checkSuperForm()
end)

-- Monitoreo de pérdida de Super Form
task.spawn(function()
	while task.wait(1) do
		if character and character.Parent then
			local wasSuper = isSuperForm
			checkSuperForm()
			
			if wasSuper and not isSuperForm and isFlying then
				cleanupFlight()
			end
		end
	end
end)