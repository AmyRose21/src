local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local assetsFolder = ServerStorage:FindFirstChild("assets")
local globalFolder = game:GetService("ServerScriptService"):FindFirstChild("global")
local signalsFolder = globalFolder and globalFolder:FindFirstChild("signals")
local roundStarted = signalsFolder and signalsFolder:FindFirstChild("roundStarted")

-- Eventos Remotos
local remotes = ReplicatedStorage:FindFirstChild("remotes")
local infectRemote = remotes:FindFirstChild("infect")

-- Creación del Remote Event si no existe
local soulTestRemote = remotes:FindFirstChild("SoulContinueTest")
if not soulTestRemote then
	soulTestRemote = Instance.new("RemoteEvent")
	soulTestRemote.Name = "SoulContinueTest"
	soulTestRemote.Parent = remotes
end

-- ============ CONFIGURACIÓN DE TIEMPOS ============
local FADE_IN_DURATION = 2.0    
local PRE_CRACK_PAUSE = 2.0     
local CRACK_TWEEN_DUR = 0.1     
local CRACK_STATE_TIME = 1.9    
local BOUNCE_TIME = 1.0         
local FADE_OUT_DUR = 1.0        

-- Tiempos de Restauración (Determinación EXACTOS)
local RESTORE_JOIN_DUR = 2.0      -- 1. Tiempo en que las mitades tardan en unirse
local RESTORE_LOWER_DUR = 2.0     -- 2. Tiempo en bajar hacia el pecho de Amy
local RESTORE_REVIVE_DELAY = 1.0  -- 3. Segundos antes de levantarse

local SPLIT_DISTANCE = 0.6      
local EXPLOSION_POWER_MIN = 30  
local EXPLOSION_POWER_MAX = 55  
local PARTICLE_BURST_COUNT = 40 

-- SONIDOS
local SOUND_CRACK = "rbxassetid://109963305841862"   
local SOUND_SHATTER = "rbxassetid://100240433746262" 
local SOUND_RESTORE = "rbxassetid://109963305841862"  
-- ===================================================

if roundStarted then
	roundStarted.Event:Connect(function()
		for _, player in ipairs(Players:GetPlayers()) do
			player:SetAttribute("SoulTimesBroken", 0)
		end
	end)
end

-- Diccionarios para evitar bugs y corazones infinitos flotando
local activeSouls = {}
local waitingSouls = {}

local function shatterSoul(soulModel, allParts, light, pivotCFrame)
	local heartFolder = soulModel:FindFirstChild("HeartPieces")
	if not heartFolder then return end

	local particles = heartFolder:FindFirstChild("SoulParticles")
	if particles and particles:IsA("ParticleEmitter") then
		local burst = particles:Clone()
		burst.Name = "BurstParticles"
		burst.Parent = heartFolder
		burst:Emit(PARTICLE_BURST_COUNT)
		Debris:AddItem(burst, 3)
	end

	if light and light:IsA("Light") then
		TweenService:Create(light, TweenInfo.new(0.3), {Brightness = 0, Range = 0}):Play()
	end

	local shatterSfx = Instance.new("Sound")
	shatterSfx.Name = "SoulShatterSfx"
	shatterSfx.SoundId = SOUND_SHATTER
	shatterSfx.Volume = 4
	shatterSfx.RollOffMaxDistance = 150
	shatterSfx.Parent = heartFolder 
	shatterSfx:Play()
	Debris:AddItem(shatterSfx, 4)

	local bouncyPhysics = PhysicalProperties.new(1, 0.4, 0.65, 1, 1)
	local centerPos = pivotCFrame.Position

	for _, part in ipairs(allParts) do
		part:BreakJoints()
		part.Anchored = false
		part.CanCollide = true
		part.CustomPhysicalProperties = bouncyPhysics

		local outwardDir = (part.Position - centerPos).Unit
		if outwardDir.Magnitude == 0 or outwardDir ~= outwardDir then 
			outwardDir = Vector3.new(math.random(-10,10)/10, 1, math.random(-10,10)/10).Unit 
		end

		local explosionDir = (outwardDir + Vector3.new(0, 1.5, 0)).Unit
		local power = math.random(EXPLOSION_POWER_MIN, EXPLOSION_POWER_MAX)

		part.AssemblyLinearVelocity = explosionDir * power
		part.AssemblyAngularVelocity = Vector3.new(math.random(-30, 30), math.random(-30, 30), math.random(-30, 30))
	end

	task.wait(BOUNCE_TIME)

	local fadeOutInfo = TweenInfo.new(FADE_OUT_DUR, Enum.EasingStyle.Linear)
	for _, part in ipairs(allParts) do
		TweenService:Create(part, fadeOutInfo, {Transparency = 1}):Play()
	end

	task.wait(FADE_OUT_DUR + 0.1)
	if soulModel then soulModel:Destroy() end
end

local function restoreSoul(player, soulData)
	local soulModel = soulData.soulModel
	local allParts = soulData.allParts
	local originalStates = soulData.originalStates
	local character = player.Character

	-- Asegurar que las piezas sigan ancladas durante el proceso de restauración
	for _, part in ipairs(allParts) do
		part.Anchored = true
		part.AssemblyLinearVelocity = Vector3.zero
		part.AssemblyAngularVelocity = Vector3.zero
	end

	-- 1. Unir el corazón (Tarda 2 Segundos)
	local joinTweenInfo = TweenInfo.new(RESTORE_JOIN_DUR, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for _, part in ipairs(allParts) do
		TweenService:Create(part, joinTweenInfo, {CFrame = originalStates[part].CFrame}):Play()
	end

	local healSfx = Instance.new("Sound")
	healSfx.SoundId = SOUND_RESTORE
	healSfx.Volume = 3
	healSfx.Parent = soulModel.PrimaryPart or allParts[1]
	healSfx:Play()
	Debris:AddItem(healSfx, 6)

	task.wait(RESTORE_JOIN_DUR) -- Pausa de 2 Segundos

	-- 2. Bajar el corazón hacia el pecho de Amy (Tarda 2 Segundos)
	if character then
		-- [ARREGLO DE PRECISIÓN]: Buscamos la carpeta "torso" y luego el MeshPart "torso"
		local torsoFolder = character:FindFirstChild("torso")
		local chestPart = torsoFolder and torsoFolder:FindFirstChild("torso")

		-- Fallback de seguridad (por si usas otra skin que no tenga esa estructura exacta)
		if not chestPart or not chestPart:IsA("BasePart") then
			chestPart = character:FindFirstChild("HumanoidRootPart")
		end

		if chestPart then
			local lowerTweenInfo = TweenInfo.new(RESTORE_LOWER_DUR, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			for _, part in ipairs(allParts) do
				local offset = originalStates[part].CFrame.Position - soulData.pivotCFrame.Position
				local targetPos = chestPart.Position + offset
				local targetCFrame = CFrame.new(targetPos) * originalStates[part].CFrame.Rotation

				TweenService:Create(part, lowerTweenInfo, {CFrame = targetCFrame}):Play()
			end
		end
	end

	task.wait(RESTORE_LOWER_DUR) -- Pausa de 2 Segundos

	-- 3. Desaparecer el alma visualmente
	for _, part in ipairs(allParts) do
		part.Transparency = 1
	end
	if soulData.light then soulData.light.Brightness = 0 end

	-- 4. Pausa de 1 Segundo extra antes de revivir a Amy (Como solicitaste)
	task.wait(RESTORE_REVIVE_DELAY)

	-- 5. Levantar a Amy y curarla
	if character then
		local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")
		if displayPlayers then
			local playerDisplay = displayPlayers:FindFirstChild(player.Name)
			if playerDisplay then
				local hp = playerDisplay:FindFirstChild("health")
				if hp then 
					hp.Value = hp:GetAttribute("maxHealth") or 100 
				end
			end
		end
	end

	-- [ARREGLO DE SINCRONIZACIÓN]: Enviamos la señal al cliente para levantar a Amy en su pantalla
	if soulTestRemote then
		soulTestRemote:FireClient(player, "WakeUp")
	end

	-- Asegurarnos de que el personaje esté vivo para el sistema de rondas
	if character then
		if character:HasTag("dead") then character:RemoveTag("dead") end
		if not character:HasTag("alive") then character:AddTag("alive") end
	end
	player:RemoveTag("WaitingForSoul")
	if soulModel then soulModel:Destroy() end
end
local function animateSoul(player: Player, soulModel: Model, isContinueMode: boolean)
	local heartFolder = soulModel:FindFirstChild("HeartPieces")
	if not heartFolder then return end

	local leftParts = {}
	local rightParts = {}
	local allParts = {}
	local originalStates = {} 

	local pivotCFrame = soulModel:GetPivot()

	for _, part in ipairs(heartFolder:GetChildren()) do
		if part:IsA("BasePart") then
			part.Anchored = true 
			part.Transparency = 1 
			table.insert(allParts, part)
			originalStates[part] = { CFrame = part.CFrame }

			local localPos = pivotCFrame:ToObjectSpace(part.CFrame).Position
			if localPos.X < -0.01 then
				table.insert(leftParts, part)
			elseif localPos.X > 0.01 then
				table.insert(rightParts, part)
			else
				if localPos.Y >= 0 then
					table.insert(leftParts, part)
				else
					table.insert(rightParts, part)
				end
			end
		end
	end

	local light = heartFolder:FindFirstChild("SoulGlow")
	local originalBrightness = 8
	if light and light:IsA("Light") then
		originalBrightness = light.Brightness
		light.Brightness = 0
	end

	local fadeInInfo = TweenInfo.new(FADE_IN_DURATION, Enum.EasingStyle.Linear)
	for _, part in ipairs(allParts) do
		TweenService:Create(part, fadeInInfo, {Transparency = 0}):Play()
	end
	if light and light:IsA("Light") then
		TweenService:Create(light, fadeInInfo, {Brightness = originalBrightness}):Play()
	end
	task.wait(FADE_IN_DURATION)

	task.wait(PRE_CRACK_PAUSE)

	local rightVector = pivotCFrame.RightVector 
	local crackTweenInfo = TweenInfo.new(CRACK_TWEEN_DUR, Enum.EasingStyle.Linear)

	for _, part in ipairs(leftParts) do
		TweenService:Create(part, crackTweenInfo, {CFrame = originalStates[part].CFrame - (rightVector * SPLIT_DISTANCE)}):Play()
	end
	for _, part in ipairs(rightParts) do
		TweenService:Create(part, crackTweenInfo, {CFrame = originalStates[part].CFrame + (rightVector * SPLIT_DISTANCE)}):Play()
	end

	local crackSfx = Instance.new("Sound")
	crackSfx.Name = "SoulCrackSfx"
	crackSfx.SoundId = SOUND_CRACK
	crackSfx.Volume = 3
	crackSfx.RollOffMaxDistance = 150
	crackSfx.Parent = leftParts[1] or heartFolder
	crackSfx:Play()
	Debris:AddItem(crackSfx, 3)

	if isContinueMode then
		
		waitingSouls[player] = {
			soulModel = soulModel,
			leftParts = leftParts,
			rightParts = rightParts,
			allParts = allParts,
			originalStates = originalStates,
			light = light,
			pivotCFrame = pivotCFrame
		}
		return
	else
		-- Muerte normal, estalla después de 1.9s
		task.wait(CRACK_STATE_TIME)
		shatterSoul(soulModel, allParts, light, pivotCFrame)
	end
end

-- ================= EVENTOS REMOTOS =================

if soulTestRemote then
	soulTestRemote.OnServerEvent:Connect(function(player, action, value)
		if action == "ToggleTestMode" then
			player:SetAttribute("TestSoulContinue", value)
		end
	end)
end

-- RECIBIR ÓRDENES DE LA PANTALLA CONTINUE (Restore o Shatter)
if infectRemote then
	infectRemote.OnServerEvent:Connect(function(player, action)
		local soulData = waitingSouls[player]
		if soulData then
			waitingSouls[player] = nil

			local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")
			local playerDisplay = displayPlayers and displayPlayers:FindFirstChild(player.Name)
			if playerDisplay and playerDisplay:FindFirstChild("infected") then
				playerDisplay.infected:Destroy()
			end

			if action == "Shatter" then
				-- Si se rinde, quitamos la protección para que el juego termine
				player:RemoveTag("WaitingForSoul") 
				shatterSoul(soulData.soulModel, soulData.allParts, soulData.light, soulData.pivotCFrame)
			elseif action == "Restore" then
				-- Si continua, NO quitamos la protección todavía. Se quitará al final de la animación.
				task.spawn(restoreSoul, player, soulData)
			end
		end
	end)
end

CollectionService:GetInstanceAddedSignal("dead"):Connect(function(character)
	if not character or not character:IsA("Model") then return end
	local player = Players:GetPlayerFromCharacter(character)
	if not player then return end

	-- Hacemos que amyspectr SIEMPRE active el alma, y los demás necesiten el atributo
	local isAmyPrime = character:GetAttribute("IsAmyPrime") == true or character:HasTag("amyspectr")
	local isFrontier = character:HasTag("amyrosefrontier") or character:HasTag("amy") or character:HasTag("amyspectr")
	if isAmyPrime and isFrontier then
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		if not rootPart then return end

		local det = character:GetAttribute("DeterminationMeter") or 0
		local isTestMode = player:GetAttribute("TestSoulContinue") == true
		local isContinueMode = (isAmyPrime or det >= 100 or isTestMode)
		if isContinueMode then
			-- [NUEVO] Poner la protección INSTANTANEAMENTE al morir
			player:AddTag("WaitingForSoul")

			character:SetAttribute("DeterminationMeter", 0)
			local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")
			local playerDisplay = displayPlayers and displayPlayers:FindFirstChild(player.Name)
			if playerDisplay then
				local inf = Instance.new("BoolValue")
				inf.Name = "infected"
				inf.Value = true
				inf.Parent = playerDisplay
			end
		end

		local timesBroken = player:GetAttribute("SoulTimesBroken") or 0
		timesBroken = timesBroken + 1
		player:SetAttribute("SoulTimesBroken", timesBroken)

		-- ANTI-DUPLICADOS (Destruye el alma vieja si había una)
		if activeSouls[player] and activeSouls[player].Parent then
			activeSouls[player]:Destroy()
		end

		local soulTemplate = assetsFolder and assetsFolder:FindFirstChild("UndertaleSoul")
		if soulTemplate then
			local soul = soulTemplate:Clone()
			activeSouls[player] = soul -- Guardamos la referencia para el Anti-Duplicados

			local heartFolder = soul:FindFirstChild("HeartPieces")
			if heartFolder then
				for _, part in ipairs(heartFolder:GetChildren()) do
					if part:IsA("BasePart") then part.Transparency = 1 end
				end
			end

			soul:PivotTo(rootPart.CFrame * CFrame.new(0, 0, -1.5))
			soul.Parent = workspace

			task.spawn(animateSoul, player, soul, isContinueMode)
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	if player:HasTag("WaitingForSoul") then
		player:RemoveTag("WaitingForSoul") -- [NUEVO] Limpieza por si se desconecta
	end

	local soulData = waitingSouls[player]
	if soulData then
		if soulData.soulModel then soulData.soulModel:Destroy() end
		waitingSouls[player] = nil
	end
	if activeSouls[player] then
		if activeSouls[player].Parent then activeSouls[player]:Destroy() end
		activeSouls[player] = nil
	end
end)