--!strict
-- Server/game/abilities/silver.luau
-- Recodificado: Telekinesis Física con Atracción Visual (Pull).
-- FIX: Silver ya no se teletransporta al EXE; el EXE es arrastrado hacia Silver antes de soldarse.

local silver = {}

-- // SERVICIOS //
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")

-- // REFERENCIAS //
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local assetsFolder = ServerStorage:FindFirstChild("assets")
local localStorage = ReplicatedStorage:WaitForChild("localStorage")
local modules = ServerScriptService:FindFirstChild("modules")
local isStudio = RunService:IsStudio()
local remotes = ReplicatedStorage:WaitForChild("remotes")
local abilitiesRemote = remotes:WaitForChild("abilities")

-- // MÓDULOS //
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local replication = require(serverGameFolder:FindFirstChild("replication"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local cooldowns = require(modules:FindFirstChild("cooldowns"))

-- // CONSTANTES //
local CONSTANTS = {
	ORB_SPEED = 180, 
	ORB_MISS_COOLDOWN = 5,
	ORB_HIT_COOLDOWN = 25, 
	
	ORB_THROW_FORCE = 140,
	ORB_STUN_AFTER_THROW = 2.5,
	
	MASH_REQUIRED = 8,
	ENDLAG_DURATION = 1,
	MAX_HOLD_TIME = 10,
	PULL_DURATION = 0.45, -- Tiempo que tarda el EXE en llegar a Silver
	
	RADIUS_SIZE = 55,
	RADIUS_DURATION = 8,
	BARRIER_DURATION = 5,
	
	CD_RADIUS = 25,
	CD_BARRIER = 29
}

-- Estado global de agarres
local silverActiveGrabs = {}

-- // FUNCIONES AUXILIARES //

local function cleanupHandOrb(character: Model)
	local arm2 = character:FindFirstChild("arm2")
	if arm2 then
		local hand2 = arm2:FindFirstChild("hand") and arm2.hand:FindFirstChild("hand2")
		if hand2 then
			if hand2:FindFirstChild("handOrb") then hand2.handOrb:Destroy() end
			if hand2:FindFirstChild("handOrbWeld") then hand2.handOrbWeld:Destroy() end
		end
	end
end

local function releaseExe(player: Player, mashedOut: boolean)
	local grabData = silverActiveGrabs[player]
	if not grabData then return end
	
	local char = player.Character
	local exe = grabData.target
	
	--[FIX DESINCRONIZACIÓN] Avisar al cliente que el agarre terminó para que limpie su UI
	abilitiesRemote:FireClient(player, "silverGrabEnded")
	
	-- 1. Limpiar Weld y Tags
	if grabData.weld then grabData.weld:Destroy() end
	if char then char:RemoveTag("SilverHolding") end
	
	-- 2. Restaurar Exe
	if exe then 
		exe:RemoveTag("SilverGrabbed")
		
		local exePlayer: any = Players:GetPlayerFromCharacter(exe)
		
		-- [FIX DUMMY]
		if not exePlayer and exe:HasTag("Dummy") and game:GetService("RunService"):IsStudio() then
			exePlayer = _G.GetPlayerProxy(exe)
		end
		
		if exePlayer then
			local displayer = displayPlayers:FindFirstChild(exePlayer.Name)
			if displayer and displayer:FindFirstChild("Psychokinesis") then
				displayer.Psychokinesis:Destroy() 
			end
		end

		local targetHum = exe:FindFirstChild("Humanoid")
		if targetHum then targetHum.PlatformStand = false end
		
		-- Restaurar físicas
		for _, p in ipairs(exe:GetChildren()) do
			if p:IsA("BasePart") then 
				p.Massless = false
				if p.Name == "HumanoidRootPart" or p.Name == "Torso" or p.Name == "UpperTorso" or p.Name == "LowerTorso" then
					p.CanCollide = true
				end
			end
		end
	end

	-- 3. Limpiar Conexiones
	for _, conn in ipairs(grabData.connections) do conn:Disconnect() end
	silverActiveGrabs[player] = nil

	-- 4. Aplicar Cooldown
	cooldowns.createCooldown(player, "silverOrbCooldown", CONSTANTS.ORB_HIT_COOLDOWN)

	if mashedOut and char then
		stunning.ApplyStun(player, CONSTANTS.ENDLAG_DURATION, nil)
		soundEffects.playSound(player, "stun")
	end
end

-- // HABILIDADES //

function silver.startOrb(player: Player)
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, "silverOrbCooldown") then return end

	local character = player.Character
	if not character then return end
	
	if character:HasTag("SilverHolding") then return end
	
	local arm2 = character:FindFirstChild("arm2")
	local hand2 = arm2 and arm2:FindFirstChild("hand") and arm2.hand:FindFirstChild("hand2")
	
	if hand2 then
		cleanupHandOrb(character)
		local orb = assetsFolder:FindFirstChild("handOrb"):Clone()
		local weld = Instance.new("Weld")
		weld.Name = "handOrbWeld"
		weld.Part0 = hand2
		weld.Part1 = orb
		weld.Parent = hand2
		orb.Anchored = false
		orb.Parent = hand2
		
		if not character:HasTag("chargingOrb") then
			character:AddTag("chargingOrb")
			replication.handleReplication(nil, "setOrbStartUpParticles", character)
			soundEffects.playSound(player, 'activeOrb')
		end
	end
end

function silver.throwOrb(player: Player, targetPosition: Vector3)
	if not player or not player.Parent then return end
	local character = player.Character
	if not character then return end

	-- FASE 2: LANZAMIENTO DEL EXE (THROW)
	if character:HasTag("SilverHolding") then
		local grabData = silverActiveGrabs[player]
		if not grabData then return end

		local exe = grabData.target
		local targetHrp = exe:FindFirstChild("HumanoidRootPart")
		local exePlayer: any = Players:GetPlayerFromCharacter(exe)
		
		-- [FIX DUMMY] Compatibilidad
		if not exePlayer and exe:HasTag("Dummy") and game:GetService("RunService"):IsStudio() then
			exePlayer = _G.GetPlayerProxy(exe)
		end
		
		-- [FIX GRAVEDAD PROPIO] Darle el valor "SilverThrown" para que default.luau NO lo ancle, SIN accionar animaciones de Metal Sonic
		if exePlayer then
			local displayer = displayPlayers:FindFirstChild(exePlayer.Name)
			if displayer then
				local thrownVal = Instance.new("BoolValue")
				thrownVal.Name = "SilverThrown"
				thrownVal.Value = true
				thrownVal.Parent = displayer
				Debris:AddItem(thrownVal, CONSTANTS.ORB_STUN_AFTER_THROW) -- Se borra cuando termina el stun
			end
		end
		
		-- Destruir Weld para soltarlo
		if grabData.weld then grabData.weld:Destroy() end
		
		-- Buscas la función 'silver.throwOrb' y modificas la sección FASE 2: LANZAMIENTO DEL EXE

		if targetHrp then
			local rootPart = character:FindFirstChild("HumanoidRootPart")
			-- [FIX] Usar targetPosition enviado por el cliente para la dirección
			local dir = (targetPosition - rootPart.Position).Unit
			
			-- [MODIFICACION REPLICACION CLIENTE]
			-- Calculamos el vector final aquí, pero se lo mandamos al cliente.
			local finalVelocity = dir * CONSTANTS.ORB_THROW_FORCE + Vector3.new(0, 15, 0)
			
			if exePlayer then
				-- Le decimos al cliente del EXE: "Empújate con esta fuerza"
				replication.handleReplication(exePlayer, "silverThrow", finalVelocity)
			else
				-- Fallback para Dummies (NPCs) que no tienen cliente, lo aplicamos en servidor
				targetHrp.AssemblyLinearVelocity = finalVelocity
			end
			
			task.delay(0.2, function()
				if exePlayer then
					stunning.ApplyStun(exePlayer, CONSTANTS.ORB_STUN_AFTER_THROW, character, nil, "SilverOrb")
					soundEffects.playSound(player, "stun")
				end
				local targetHum = exe:FindFirstChild("Humanoid")
				if targetHum then targetHum.PlatformStand = false end
				for _, p in ipairs(exe:GetChildren()) do
					if p:IsA("BasePart") then p.Massless = false end
				end
			end)
		end
		
		soundEffects.playSound(player, 'thrown')
		releaseExe(player, false) 
		return
	end

	-- FASE 1: DISPARO DE PROYECTIL (SHOOT) - Sin cambios aquí
	if cooldowns.isOnCooldown(player, "silverOrbCooldown") then return end
	if not character:HasTag("chargingOrb") then return end

	cleanupHandOrb(character)
	character:RemoveTag("chargingOrb")
	soundEffects.stopSound(player, 'activeOrb')
	soundEffects.playSound(player, 'thrown')

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end

	local orbProjectile = Instance.new("Part")
	orbProjectile.Name = "orb"
	orbProjectile.Size = Vector3.new(2.5, 2.5, 2.5)
	orbProjectile.Shape = Enum.PartType.Ball
	orbProjectile.Material = Enum.Material.Neon
	orbProjectile.Color = Color3.fromRGB(0, 255, 255)
	orbProjectile.CanCollide = false
	orbProjectile.Anchored = false
	orbProjectile.CFrame = rootPart.CFrame + rootPart.CFrame.LookVector * 4
	orbProjectile.Parent = workspace
	
	-- Dirección hacia donde apuntó el cliente en Fase 1
	local dir = (targetPosition - rootPart.Position).Unit
	orbProjectile.AssemblyLinearVelocity = dir * CONSTANTS.ORB_SPEED
	
	local bf = Instance.new("BodyForce", orbProjectile)
	bf.Force = Vector3.new(0, orbProjectile:GetMass() * workspace.Gravity, 0)

	replication.handleReplication(nil, "setOrbProjectileEffects")

	task.spawn(function()
		local hit = false
		local startTime = tick()
		local lastPosition = orbProjectile.Position
		
		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.FilterDescendantsInstances = {character, orbProjectile}
		rayParams.IgnoreWater = true
		
		while tick() - startTime < 1.5 and not hit and orbProjectile.Parent do
			local currentPos = orbProjectile.Position
			local rayDir = currentPos - lastPosition
			local dist = rayDir.Magnitude
			
			if dist > 0 then
				local rayResult = workspace:Raycast(lastPosition, rayDir.Unit * (dist + 1), rayParams)
				
				if rayResult then
					local hitInstance = rayResult.Instance
					local model = hitInstance:FindFirstAncestorOfClass("Model")
					
					-- 1. IMPACTO CON EXE
					if model and model ~= character and model:HasTag("exe") and not model:HasTag("SilverGrabbed") then
						local targetPlayer: any = Players:GetPlayerFromCharacter(model)
						
						-- [FIX DUMMY]
						if not targetPlayer and model:HasTag("Dummy") and game:GetService("RunService"):IsStudio() then
							targetPlayer = _G.GetPlayerProxy(model)
						end
						
						if targetPlayer then
							hit = true
							orbProjectile:Destroy()
							
							local targetHrp = model:FindFirstChild("HumanoidRootPart")
							if targetHrp then
								character:AddTag("SilverHolding")
								model:AddTag("SilverGrabbed")
								
								-- Configurar Value para el cliente
								local displayer = displayPlayers:FindFirstChild(targetPlayer.Name)
								if displayer then
									local val = Instance.new("BoolValue")
									val.Name = "Psychokinesis" 
									val.Value = true
									val.Parent = displayer
								end
								
								-- [ATRACCIÓN] FASE DE JALADO (PULL)
								-- Hacemos al Exe fantasma inmediatamente
								local targetHum = model:FindFirstChild("Humanoid")
								if targetHum then targetHum.PlatformStand = true end
								for _, p in ipairs(model:GetChildren()) do
									if p:IsA("BasePart") then 
										p.Massless = true 
										p.CanCollide = false 
									end
								end
								
								-- Bucle de atracción suave
								local pullTime = 0
								local startPullPos = targetHrp.Position
								
								while pullTime < CONSTANTS.PULL_DURATION and character and model and character.Parent and model.Parent do
									if not targetHrp then break end
									local dt = RunService.Heartbeat:Wait()
									pullTime += dt
									local alpha = math.min(pullTime / CONSTANTS.PULL_DURATION, 1)
									
									-- Posición objetivo: Frente a Silver
									local goalPos = rootPart.CFrame:ToWorldSpace(CFrame.new(0, 4, -8)).Position
									
									-- Interpolación
									local currentLerp = startPullPos:Lerp(goalPos, alpha)
									targetHrp.CFrame = CFrame.lookAt(currentLerp, rootPart.Position)
									targetHrp.AssemblyLinearVelocity = Vector3.zero
								end
								
								-- Crear Weld (AHORA que ya están cerca)
								if character.Parent and model.Parent then
									local weld = Instance.new("Weld")
									weld.Name = "PsychokinesisWeld"
									weld.Part0 = rootPart
									weld.Part1 = targetHrp
									weld.C0 = CFrame.new(0, 4, -8)
									weld.Parent = targetHrp
									
									local grabData = {
										weld = weld,
										target = model,
										mashCount = 0,
										connections = {}
									}
									silverActiveGrabs[player] = grabData
									
									-- [[!]] AÑADIR ESTA LÍNEA AQUÍ [[!]]
									abilitiesRemote:FireClient(player, "silverGrabSuccess")
									
									-- Listeners de escape
									if targetHum then
										table.insert(grabData.connections, targetHum:GetPropertyChangedSignal("Jump"):Connect(function()
											if targetHum.Jump then
												grabData.mashCount += 1
												if grabData.mashCount >= CONSTANTS.MASH_REQUIRED then
													releaseExe(player, true) 
												end
											end
										end))
									end
									
									table.insert(grabData.connections, CollectionService:GetInstanceAddedSignal("stunned"):Connect(function(stunnedChar)
										-- [FIX STUN] Soltar al EXE si Silver O el EXE son aturdidos
										if stunnedChar == model or stunnedChar == character then
											releaseExe(player, false) 
										end
									end))
									
									task.delay(CONSTANTS.MAX_HOLD_TIME, function()
										if character:HasTag("SilverHolding") then
											releaseExe(player, false)
										end
									end)
								end
							end
							return 
						end
					end
					
					-- 2. IMPACTO CON ENTORNO
					if hitInstance.CanCollide and hitInstance.Transparency < 1 and hitInstance.Name ~= "HumanoidRootPart" then
						hit = true
						orbProjectile.Anchored = true
						orbProjectile.Transparency = 1
						orbProjectile.Position = rayResult.Position
						
						replication.handleReplication(nil, "orbProjectileImpact", nil, orbProjectile)
						cooldowns.createCooldown(player, "silverOrbCooldown", CONSTANTS.ORB_MISS_COOLDOWN)
						
						Debris:AddItem(orbProjectile, 1)
						return
					end
				end
			end
			
			lastPosition = currentPos
			RunService.Heartbeat:Wait()
		end
		
		-- [[!]] CAMBIO: Evita el cooldown de fallo si ya se agarró a alguien
		if not hit and orbProjectile.Parent then
			orbProjectile:Destroy()
			-- Solo aplicar cooldown si Silver NO está en medio de un agarre
			if not character:HasTag("SilverHolding") then
				cooldowns.createCooldown(player, "silverOrbCooldown", CONSTANTS.ORB_MISS_COOLDOWN)
			end
		end
	end)
end





function silver.cancelOrb(player: Player)
	local char = player.Character
	if char and char:HasTag("SilverHolding") then
		releaseExe(player, false)
	else
		cooldowns.createCooldown(player, "silverOrbCooldown", CONSTANTS.ORB_MISS_COOLDOWN)
	end
	
	if char then
		cleanupHandOrb(char)
		char:RemoveTag("chargingOrb")
	end
end

-- Otras habilidades sin cambios
function silver.speedRadius(player: Player)
	if not player or not player.Parent then return end
	local character = player.Character
	if not character or not character.Parent then return end
	if not isStudio then
		if not character:HasTag("in-game") or not character:HasTag("silver") then return end
	end
	if character:HasTag("speedRadius") then return end
	
	character:AddTag("speedRadius")
	replication.handleReplication(nil, "setSpeedRadiusParticles", character)
	soundEffects.playSound(player, 'speedRadius')

	task.spawn(function()
		local affectedPlayers = {} 
		while character and character.Parent and character:HasTag("speedRadius") do
			local sourceRootPart = character:FindFirstChild("HumanoidRootPart")
			if not sourceRootPart then break end
			
			local currentTickAffected = {}
			local playersInRange = {}
			
			for _, targetPlayer in ipairs(Players:GetPlayers()) do
				if targetPlayer == player then continue end 
				local targetCharacter = targetPlayer.Character
				if targetCharacter and targetCharacter.Parent and not targetCharacter:HasTag("exe") then
					local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
					if targetRoot then
						local dist = (sourceRootPart.Position - targetRoot.Position).Magnitude
						if dist <= CONSTANTS.RADIUS_SIZE then
							playersInRange[targetPlayer.UserId] = targetCharacter
						end
					end
				end
			end
			
			for userId, char in pairs(playersInRange) do
				if not char:HasTag("speedRadiusBoost") then
					char:AddTag("speedRadiusBoost")
					replication.handleReplication(nil, "setSpeedRadiusParticles", char)
				end
				currentTickAffected[userId] = true
				affectedPlayers[userId] = true
			end
			
			for userId, _ in pairs(affectedPlayers) do
				if not currentTickAffected[userId] then
					local p = Players:GetPlayerByUserId(userId)
					if p and p.Character then p.Character:RemoveTag("speedRadiusBoost") end
					affectedPlayers[userId] = nil
				end
			end
			task.wait(CONSTANTS.RADIUS_CHECK_INTERVAL)
		end
		
		for userId, _ in pairs(affectedPlayers) do
			local p = Players:GetPlayerByUserId(userId)
			if p and p.Character then p.Character:RemoveTag("speedRadiusBoost") end
		end
		if character then character:RemoveTag("speedRadius") end
	end)

	task.delay(CONSTANTS.RADIUS_DURATION, function()
		if character and character:HasTag("speedRadius") then character:RemoveTag("speedRadius") end
		cooldowns.createCooldown(player, "silverSpeedRadiusCooldown", CONSTANTS.CD_RADIUS)
	end)
end

function silver.barrier(player: Player)
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, "silverBarrierCooldown") then return end
	
	local displayer = displayPlayers:FindFirstChild(player.Name)
	if displayer then
		local t = Instance.new("IntValue")
		t.Name = "barrierTimer"
		t.Value = CONSTANTS.BARRIER_DURATION
		t.Parent = displayer
		
		task.spawn(function()
			while t.Parent and t.Value > 0 do
				task.wait(1)
				t.Value -= 1
			end
			if t.Parent then
				t:Destroy()
				cooldowns.createCooldown(player, "silverBarrierCooldown", CONSTANTS.CD_BARRIER)
			end
		end)
	end
end

function silver.placeBarrier(player: Player, pos: CFrame)
	if not player or not player.Parent then return end
	local displayer = displayPlayers:FindFirstChild(player.Name)
	if not displayer then return end
	
	local timer = displayer:FindFirstChild("barrierTimer")
	if timer then timer:Destroy() end
	
	local barrier = localStorage:FindFirstChild("barrier"):Clone()
	barrier.CFrame = pos
	barrier.Name = player.Name .. "'s barrier"
	barrier.Transparency = 0
	barrier.Parent = workspace
	barrier.barrier:Play()
	barrier:AddTag("barrier")
	replication.handleReplication(nil, "setBarrier", barrier)
	
	task.delay(CONSTANTS.BARRIER_DURATION, function()
		if barrier then barrier:Destroy() end
	end)
	
	cooldowns.createCooldown(player, "silverBarrierCooldown", CONSTANTS.CD_BARRIER)
end

function silver.cancelBarrier(player: Player)
	cooldowns.createCooldown(player, "silverBarrierCooldown", CONSTANTS.CD_BARRIER)
	local displayer = displayPlayers:FindFirstChild(player.Name)
	if displayer and displayer:FindFirstChild("barrierTimer") then
		displayer.barrierTimer:Destroy()
	end
end

return silver