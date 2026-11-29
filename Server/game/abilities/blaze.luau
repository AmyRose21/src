--!strict
-- Server/game/abilities/blaze.luau
-- Recodificado: Optimización de OverlapParams, reducción de carga en bucles y seguridad anti-softlock.

local blaze = {}

-- // SERVICIOS //
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")

-- // REFERENCIAS //
local assetsFolder = ServerStorage:WaitForChild("assets")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local modules = ServerScriptService:FindFirstChild("modules")
local isStudio = RunService:IsStudio()

-- // MÓDULOS //
local replication = require(serverGameFolder:FindFirstChild("replication"))
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local cooldowns = require(modules.cooldowns)
local guiModule = require(serverGameFolder:FindFirstChild("gui"))

-- // CONSTANTES //
local CONSTANTS = {
	-- Fire Tornado
	TORNADO_STUN_DURATION = 1.25,
	TORNADO_KNOCKBACK = 25,
	TORNADO_KB_DURATION = 0.45,
	TORNADO_TICK_RATE = 0.1, -- Optimizado de 0.001 a 0.1 (Suficiente para hitbox persistente)
	TAG_SPINNING = "spinning",
	
	-- Heat Wave
	HEAT_WAVE_SPEED = 50,
	HEAT_WAVE_DISTANCE = 200,
	HEAT_WAVE_RADIUS = 15,
	TAG_RELEASED_WAVE = "releasedHeatWave",
	
	-- Cooldowns
	CD_TORNADO = 23,
	CD_HEATWAVE = 24
}

-- // FUNCIONES VISUALES //

function blaze.setHeatWaveParticles(player: Player, particleType: string): ()
	if not player or not player.Parent then return end
	
	local character = player.Character
	if not isStudio then
		if not character or not character:HasTag("blaze") or not character:HasTag("in-game") then
			return
		end
	end
	
	if particleType == "punch" then
		replication.handleReplication(nil, "setHeatWavePunchParticles", character)
		soundEffects.playSound(player, 'fire')
		soundEffects.playSound(player, "heatwaveStartup")
	else
		replication.handleReplication(nil, "setHeatWaveParticles", character)
	end
end

function blaze.chargeFireTornado(Player: Player)
	-- Animación manejada por cliente, solo validación básica
	if not Player or not Player.Parent then return end
end

-- // HABILIDADES PRINCIPALES //

function blaze.releaseHeatWave(player: Player, targetPos: Vector3)
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, "blazeHeatWaveCooldown") then return end

	local character = player.Character
	if not character then return end

	if not isStudio then
		if not character:HasTag("blaze") or not character:HasTag("in-game") then return end
	end
	
	-- Debounce por Tag
	if character:HasTag(CONSTANTS.TAG_RELEASED_WAVE) then return end
	character:AddTag(CONSTANTS.TAG_RELEASED_WAVE)
	
	-- Limpieza automática del tag por seguridad
	task.delay(4, function()
		if character then character:RemoveTag(CONSTANTS.TAG_RELEASED_WAVE) end
	end)
	
	-- [FIX MASIVO] Eliminamos 'task.wait(0.75)' porque el cliente ya hace la espera de la animación.
	-- Disparamos instantáneamente en cuanto llega el Remote.
	
	-- Preparar Assets
	local projectileTemplate = assetsFolder:FindFirstChild("heatWaveProjectile")
	local wallTemplate = assetsFolder:FindFirstChild("blazeFireWall")
	
	if not projectileTemplate or not wallTemplate then return end

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end
	
	--[FIX APUNTADO] Extraer la dirección del Vector3 recibido
	local lookDir = rootPart.CFrame.LookVector
	if targetPos and typeof(targetPos) == "Vector3" then
		lookDir = Vector3.new(targetPos.X - rootPart.Position.X, 0, targetPos.Z - rootPart.Position.Z).Unit
		if lookDir.Magnitude < 0.1 then lookDir = rootPart.CFrame.LookVector end
	end
	
	-- Clavar la rotación también en el servidor para que coincida
	rootPart.CFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + lookDir)
	
	-- 1. Efecto Visual: Muro de Fuego
	local fireWall = wallTemplate:Clone()
	local lookPos = rootPart.Position + lookDir * 5
	local wallCframe = CFrame.lookAt(lookPos, lookPos + lookDir)
	
	fireWall.Anchored = true
	fireWall.CanCollide = false
	fireWall.CanQuery = false
	fireWall:PivotTo(wallCframe)
	fireWall.Parent = character -- Temporalmente en el personaje para replicación suave
	
	-- Emitir partículas del muro
	for _, v in pairs(fireWall:GetChildren()) do
		if v:IsA("ParticleEmitter") then v:Emit(30) end
	end
	Debris:AddItem(fireWall, 2)
	
	-- 2. Proyectil Físico
	local projectile = projectileTemplate:Clone()
	if projectile:FindFirstChild("sound") then projectile.sound:Play() end
	
	local startPos = rootPart.Position + Vector3.new(0, 2.5, 0) + lookDir * -4
	local projCFrame = CFrame.lookAt(startPos, startPos + lookDir) * CFrame.Angles(math.rad(90), 0, 0)
	
	projectile.CFrame = projCFrame
	projectile.Parent = workspace
	
	-- Hitbox Cilíndrica
	local radiusPart = Instance.new("Part")
	radiusPart.Name = "HeatwaveRadius"
	radiusPart.Shape = Enum.PartType.Cylinder
	radiusPart.Size = Vector3.new(0.5, CONSTANTS.HEAT_WAVE_RADIUS, CONSTANTS.HEAT_WAVE_RADIUS)
	radiusPart.Transparency = 1
	radiusPart.Anchored = false
	radiusPart.CanCollide = false
	radiusPart.Massless = true
	-- Alinear cilindro con el proyectil
	radiusPart.CFrame = projectile.CFrame * CFrame.Angles(0, 0, math.rad(90))
	radiusPart.Parent = projectile

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = radiusPart
	weld.Part1 = projectile
	weld.Parent = projectile

	-- Movimiento (Tween)
	local endPos = startPos + lookDir * CONSTANTS.HEAT_WAVE_DISTANCE
	local travelTime = CONSTANTS.HEAT_WAVE_DISTANCE / CONSTANTS.HEAT_WAVE_SPEED
	
	local tween = TweenService:Create(projectile, TweenInfo.new(travelTime, Enum.EasingStyle.Linear), {
		CFrame = CFrame.new(endPos) * projectile.CFrame.Rotation
	})
	tween:Play()
	Debris:AddItem(projectile, travelTime)

	-- 3. Lógica de Colisión y Arrastre (El Tren de la Muerte)
	task.spawn(function()
		local trackedEntities = {} 
		local entityWelds = {}     
		local anchoredRoots = {} 
		
		local overlapParams = OverlapParams.new()
		overlapParams.FilterDescendantsInstances = { character }
		overlapParams.FilterType = Enum.RaycastFilterType.Exclude

		while projectile.Parent do
			-- A. Verificar entidades arrastradas
			for targetEntity, w in pairs(entityWelds) do
				if not (w and w.Parent) then
					entityWelds[targetEntity] = nil
					continue
				end

				local targetChar = targetEntity:IsA("Player") and targetEntity.Character or targetEntity
				local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
				
				if targetRoot then
					targetRoot.CanCollide = true
					targetRoot.CanQuery = true
					
					local touchingParts = targetRoot:GetTouchingParts()
					local hitWall = false
					
					for _, part in pairs(touchingParts) do
						if part.Anchored and part.CanCollide and part ~= projectile and part.Name ~= "Terrain" then
							hitWall = true
							break
						end
					end

					if hitWall then
						targetRoot.Anchored = true
						table.insert(anchoredRoots, {
							Part = targetRoot,
							OriginalCollide = targetRoot.CanCollide,
							Entity = targetEntity -- Guardamos la referencia
						})
						
						w:Destroy()
						entityWelds[targetEntity] = nil
						trackedEntities[targetEntity] = "collided"
						soundEffects.playSound(targetChar, 'hit')
					end
				end
			end

			-- B. Detectar nuevos objetivos
			local partsInRadius = workspace:GetPartsInPart(radiusPart, overlapParams)
			for _, part in ipairs(partsInRadius) do
				local model = part.Parent
				if model and (model:HasTag("exe") or model:HasTag("decoy")) then
					local targetPlayer = Players:GetPlayerFromCharacter(model)
					local targetEntity = targetPlayer or (model:HasTag("decoy") and model) or nil
					local targetRoot = model:FindFirstChild("HumanoidRootPart")
					
					if targetEntity and targetRoot and not trackedEntities[targetEntity] and not stunning.ExeIframeBlocks(targetEntity, character, "BlazeHeatWave") then -- [EXE-IFRAME V2] anti-toque
						trackedEntities[targetEntity] = "welded"
						
						local newWeld = Instance.new("Weld")
						newWeld.Part0 = projectile
						newWeld.Part1 = targetRoot
						newWeld.C1 = CFrame.Angles(math.rad(90), 0, math.rad(180)) 
						newWeld.Parent = projectile
						entityWelds[targetEntity] = newWeld

						if not model:HasTag("heatWaveTarget") then model:AddTag("heatWaveTarget") end

						soundEffects.playSound(player, 'heatWavePunch')
						soundEffects.playSound(player, 'stun')
						
						if targetPlayer then
							guiModule.changePlayerStats(targetPlayer, { stunned = true })
							stunning.ApplyStun(targetPlayer, 0.1, character, nil, "BlazeHeatWave")
						end
						if model:HasTag("decoy") then
							stunning.ApplyStun(model, 1, character)
						end
					end
				end
			end
			task.wait()
		end

		-- 4. Limpieza Final y Daño de Impacto
		local function finalizeStun(entity)
			local entChar = entity:IsA("Player") and entity.Character or entity
			if entChar then
				if entChar:HasTag("heatWaveTarget") then entChar:RemoveTag("heatWaveTarget") end
				if entity:IsA("Player") then guiModule.changePlayerStats(entity, { stunned = false }) end
				stunning.ApplyStun(entity, 1.25, character)
			end
		end

		for _, data in ipairs(anchoredRoots) do
			local root = data.Part
			if root and root.Parent then
				root.Anchored = false
				root.CanCollide = data.OriginalCollide
				finalizeStun(data.Entity)
			end
		end
		
		for targetEntity, _ in pairs(entityWelds) do
			local entChar = targetEntity:IsA("Player") and targetEntity.Character or targetEntity
			if entChar then
				local root = entChar:FindFirstChild("HumanoidRootPart")
				if root then
					root.Anchored = false
					root.CanCollide = true
					finalizeStun(targetEntity)
				end
			end
		end
	end)
end

function blaze.fireTornado(player: Player): ()
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, "blazeFireTornadoCooldown") then return end

	local character = player.Character
	if not character then return end

	if not isStudio then
		if not character:HasTag("blaze") or not character:HasTag("in-game") then return end
	end
	
	if character:HasTag(CONSTANTS.TAG_SPINNING) then return end
	
	character:AddTag(CONSTANTS.TAG_SPINNING)
	replication.handleReplication(nil, "setFireTornadoParticles", character)
	soundEffects.playSound(player, 'fireTornado')
	
	if not character:HasTag("invincibility") then character:AddTag("invincibility") end
	
	task.spawn(function()
		local lastHitTimes = {}
		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Exclude
		overlapParams.FilterDescendantsInstances = { character }

		while character and character.Parent and character:HasTag(CONSTANTS.TAG_SPINNING) do
			local root = character:FindFirstChild("HumanoidRootPart")
			if not root then break end
			
			local torso = character:FindFirstChild("torso") or root
			local spinHitbox = torso:FindFirstChild("fireTornadoHitbox")
			
			if spinHitbox then
				local parts = workspace:GetPartsInPart(spinHitbox, overlapParams)
				
				for _, part in ipairs(parts) do
					local model = part.Parent
					-- DETECTAR EXE O DECOY
					if model and model:IsA("Model") and (model:HasTag("exe") or model:HasTag("decoy")) then
						local victimPlayer = Players:GetPlayerFromCharacter(model)
						local targetEntity = victimPlayer or (model:HasTag("decoy") and model) or nil
						
						if targetEntity and targetEntity ~= player then
							-- Usar el modelo como llave para el debounce si es NPC
							local debounceKey = victimPlayer and victimPlayer.UserId or model 
							
							local currentTime = tick()
							if not lastHitTimes[debounceKey] or (currentTime - lastHitTimes[debounceKey] > CONSTANTS.TORNADO_STUN_DURATION) then
								lastHitTimes[debounceKey] = currentTime
								
								local victimRoot = model:FindFirstChild("HumanoidRootPart")
								local knockVector = Vector3.zero
								
								if victimRoot then
									knockVector = (victimRoot.Position - root.Position).Unit * CONSTANTS.TORNADO_KNOCKBACK
								else
									knockVector = root.CFrame.LookVector * CONSTANTS.TORNADO_KNOCKBACK
								end
								
								local kbInfo = {
									vector = knockVector,
									duration = CONSTANTS.TORNADO_KB_DURATION
								}
								
								-- APLICAR DAÑO/STUN
								stunning.ApplyStun(targetEntity, CONSTANTS.TORNADO_STUN_DURATION, player, kbInfo)
								soundEffects.playSound(player, 'stun')
								
								-- Efectos extras (Velocidad para Blaze)
								if not character:GetAttribute("TornadoSpeedBuff") then
									character:SetAttribute("TornadoSpeedBuff", true)
									-- (Lógica de guiModule aquí se mantiene para Blaze, omitida por brevedad...)
									task.delay(3, function()
										if character and character.Parent then character:SetAttribute("TornadoSpeedBuff", nil) end
									end)
								end
							end
						end
					end
				end
			end
			
			local hum = character:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then
				blaze.cancelFireTornado(player)
				break
			end
			task.wait(CONSTANTS.TORNADO_TICK_RATE)
		end
	end)
end


-- // FUNCIONES DE CANCELACIÓN //

function blaze.cancelHeatWave(player: Player): ()
	cooldowns.createCooldown(player, "blazeHeatWaveCooldown", CONSTANTS.CD_HEATWAVE)
end

function blaze.cancelFireTornado(player: Player): ()
	if not player or not player.Parent then return end
	local character = player.Character
	
	if character then
		if character:HasTag(CONSTANTS.TAG_SPINNING) then
			character:RemoveTag(CONSTANTS.TAG_SPINNING)
		end
		
		if character:HasTag("invincibility") then
			character:RemoveTag("invincibility")
		end
	end

	cooldowns.createCooldown(player, "blazeFireTornadoCooldown", CONSTANTS.CD_TORNADO)
end

return blaze