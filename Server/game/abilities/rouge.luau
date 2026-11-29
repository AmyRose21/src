--!strict 
 
-- Top
local rouge = {}

-- Services
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Debris = game:GetService("Debris")

-- Reference
local serverAssetsFolder = ServerStorage:FindFirstChild("assets")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local remotesFolder = ReplicatedStorage:WaitForChild("remotes")
local modules = ServerScriptService:FindFirstChild("modules")
local isStudio = RunService:IsStudio()

-- Modules
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local replication = require(serverGameFolder:FindFirstChild("replication"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local cooldowns = require(modules.cooldowns)
local verifyPlayerPos = require(game.ServerScriptService.modules.verifyPlayerMagnitude)

-- Variables
local abilitiesRemote = remotesFolder:WaitForChild("abilities")
local cooldownNames = {
	0.7, -- sensor
	13, -- slide
	23, -- flashbang
	20, -- remote trap activation (Ahora cooldown de colocación)
	5 -- remote trap deactivation (unused)
}
local REMOTE_TRAP_STUN_DURATION = 2
local REMOTE_TRAP_KNOCKBACK_STRENGTH = 60
local REMOTE_TRAP_KNOCKBACK_DURATION = 0.8
local REMOTE_TRAP_DETECTION_RANGE = 14 -- Rango para activar la succión
local REMOTE_TRAP_SUCTION_DURATION = 1.2 -- Tiempo que tarda succionando antes de explotar
local REMOTE_TRAP_KNOCKBACK_POWER = Vector3.new(20000, 20000, 20000) 

-- Helper para posición segura
local function getPosition(model: Model?): Vector3?
	if model and model.PrimaryPart then
		return model.PrimaryPart.Position
	elseif model then
		return model:GetPivot().Position
	end
	return nil
end

local function startSensorLoop(sensorModel: Model): ()
	if not sensorModel then return end
	
	while task.wait(0.1) do
		if not sensorModel.Parent then break end
		
		local sensorPos = getPosition(sensorModel)
		if not sensorPos then break end

		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			if not character then continue end
			
			local hrp = character:FindFirstChild("HumanoidRootPart") :: Part
			if not hrp then continue end
			
 			local sensorRange = 25
			local distance = (sensorPos - hrp.Position).Magnitude
			
			if distance <= sensorRange then
				if character:HasTag("exe") and not character:HasTag("dead") and not character:HasTag("indicated") then
					character:AddTag("indicated")
					
					task.spawn(function()
						task.wait(12)
						if character and character.Parent then
							character:RemoveTag("indicated")
						end
					end)

					local beep = Instance.new("Sound")
					beep.SoundId = "rbxassetid://9113399562"
					beep.Volume = 2
					beep.RollOffMinDistance = 50
					beep.RollOffMaxDistance = 200
					beep.Parent = sensorModel.PrimaryPart or sensorModel:FindFirstChildWhichIsA("BasePart")
					beep:Play()

					if sensorModel:FindFirstChild("main") then
						local main = sensorModel.main
						local spark = Instance.new("ParticleEmitter")
						spark.Texture = "rbxassetid://243098098"
						spark.Color = ColorSequence.new(Color3.fromRGB(255, 50, 50))
						spark.Size = NumberSequence.new(0.5, 0)
						spark.Lifetime = NumberRange.new(0.5)
						spark.Speed = NumberRange.new(15)
						spark.SpreadAngle = Vector2.new(360, 360)
						spark.Parent = main
						spark:Emit(30)
					end

					task.delay(12, function()
						if sensorModel then sensorModel:Destroy() end
					end)
					
					return 
				end
			end
		end 
	end
end

function rouge.placeSensor(player: Player, sensorPosition: Vector3): ()
	local function applyCooldownAndExit()
		cooldowns.createCooldown(player, 'rougeSensorCooldown', cooldownNames[1])
	end

	if not player or not player.Parent then return end
	local character = player.Character :: Model
	if not character then return end
	
	if not isStudio then
		if not character:HasTag("in-game") or not character:HasTag("rouge") then return end
	end
	
	if cooldowns.isOnCooldown(player, 'rougeSensorCooldown') then return end

	local taggedSensors = CollectionService:GetTagged("" .. player.Name .. "'s sensor")
	if #taggedSensors >= 10 then applyCooldownAndExit() return end
	if not verifyPlayerPos(player, sensorPosition) then applyCooldownAndExit() return end
	
	local sensorModel = serverAssetsFolder:FindFirstChild("sensor"):Clone()
    
	for _, part in ipairs(sensorModel:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
		end
	end
    
	local modelCF, modelSize = sensorModel:GetBoundingBox()
	local currentPivot = sensorModel:GetPivot()
	local distFromPivotToBase = currentPivot.Position.Y - (modelCF.Position.Y - modelSize.Y / 2)
	
	local sensorcastParams = RaycastParams.new()
	sensorcastParams.FilterType = Enum.RaycastFilterType.Exclude
	sensorcastParams.FilterDescendantsInstances = { sensorModel, character }
	
	local rayOrigin = sensorPosition + Vector3.new(0, 4, 0)
	local rayDirection = Vector3.new(0, -10, 0) 
	
	local result = workspace:Raycast(rayOrigin, rayDirection, sensorcastParams)
	local finalY
	
	if result then
		finalY = (result.Position.Y + distFromPivotToBase) - 0.9
	else
		finalY = (sensorPosition.Y + distFromPivotToBase) - 0.9
	end
	
	local finalPosition = Vector3.new(sensorPosition.X, finalY, sensorPosition.Z)
	
	sensorModel.Name = "" .. player.Name .. "'s sensor" .. tostring(#taggedSensors + 1)
	sensorModel:PivotTo(CFrame.new(finalPosition))
	sensorModel:AddTag("" .. player.Name .. "'s sensor")
	sensorModel:AddTag("sensor")
	sensorModel.Parent = workspace
	
	if sensorModel:FindFirstChild("main") and sensorModel.main:FindFirstChild("placed") then
		sensorModel.main.placed:Play()
	end
	
	coroutine.wrap(function()
		startSensorLoop(sensorModel)
	end)()
	
	applyCooldownAndExit()
end


function rouge.remoteTrap(player: Player, trapPosition: Vector3): ()
	if not player or not player.Parent then return end
	local character: any = player.Character
	if not character then return end
	
	if not isStudio then
		if not character:HasTag("in-game") or not character:HasTag("rouge") then return end
	end
	
	if cooldowns.isOnCooldown(player, "rougeRemoteTrapCooldown") then return end
	
	-- Crear la Trampa
	local trapModel = serverAssetsFolder:FindFirstChild("remoteTrap"):Clone()
	trapModel.Name = "" .. player.Name .. "'s remote trap"
	trapModel:PivotTo(CFrame.new(trapPosition))
	trapModel:AddTag("activeTrap")
	trapModel:AddTag("remoteTrap")
	trapModel:AddTag("structure")
	trapModel:AddTag("" .. player.Name .. "'s remote trap")
	trapModel.Parent = workspace
	trapModel.metal.placed:Play()

	-- Lógica de Auto-Detonación (Gravedad)
	task.spawn(function()
		local triggered = false
		local detectionRate = 0.1
		
		while trapModel.Parent and not triggered do
			task.wait(detectionRate)
			
			local trapCenter = getPosition(trapModel)
			if not trapCenter then break end

			local potentialTargets = CollectionService:GetTagged("exe")
			
			for _, enemy in ipairs(potentialTargets) do
				if enemy and enemy.Parent and not enemy:HasTag("dead") and not enemy:HasTag("stunned") then
					local hrp = enemy:FindFirstChild("HumanoidRootPart")
					local hum = enemy:FindFirstChild("Humanoid")
					
					if hrp and hum then
						local dist = (hrp.Position - trapCenter).Magnitude
						if dist <= REMOTE_TRAP_DETECTION_RANGE then
							-- !! DETECTADO !! --
							triggered = true
							
							trapModel.metal.warning:Play()
							if trapModel.metal:FindFirstChild("beep") then
								trapModel.metal.beep:Play()
							end
							
							-- [SUCCIÓN ESTILO AMY HAMMER SPIN]
							local suctionConnection
							local suctionEndTime = tick() + REMOTE_TRAP_SUCTION_DURATION
							
							suctionConnection = RunService.Heartbeat:Connect(function()
								-- Limpieza
								if tick() >= suctionEndTime or not hrp or not hrp.Parent or not trapModel or not trapModel.Parent then
									if suctionConnection then suctionConnection:Disconnect() end
									return
								end

								local currentTrapPos = getPosition(trapModel)
								if currentTrapPos then
									-- Calculamos vector hacia la trampa
									local vecToCenter = currentTrapPos - hrp.Position
									local dist = vecToCenter.Magnitude
									
									-- LÓGICA ANTI-ORBITA:
									if dist > 2.5 then
										-- Si está lejos (> 2.5 studs), jalamos con fuerza
										local forceStrength = 70 + ((REMOTE_TRAP_DETECTION_RANGE - dist) * 4)
										local dir = vecToCenter.Unit
										
										-- Jalamos hacia el centro y un poco hacia arriba (Y=5) para evitar fricción con el suelo
										hrp.AssemblyLinearVelocity = (dir * forceStrength) + Vector3.new(0, 5, 0)
									else
										-- Si está muy cerca (< 2.5 studs), FRENAMOS EN SECO
										-- Esto evita que se pase de largo y empiece a dar vueltas
										hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
										
										-- Opcional: Centrado forzoso suave (teletransporte micro para centrar perfecto)
										local currentY = hrp.Position.Y
										hrp.CFrame = hrp.CFrame:Lerp(CFrame.new(currentTrapPos.X, currentY, currentTrapPos.Z) * hrp.CFrame.Rotation, 0.2)
									end
								end
							end)

							-- Esperar detonación
							task.wait(REMOTE_TRAP_SUCTION_DURATION)
							
							if suctionConnection then 
								suctionConnection:Disconnect() 
								suctionConnection = nil
							end
							
							-- Explosión
							if trapModel and trapModel.Parent then
								trapModel.metal.explosion:Play()
								
								for _, k in pairs(trapModel:GetChildren()) do
									if k:IsA("MeshPart") then k.Transparency = 1 end
								end
								
								local metalPart = trapModel:FindFirstChild("metal")
								if metalPart then
									local trapParticles = metalPart:FindFirstChild("particles")
									if trapParticles then
										for _, k in pairs(trapParticles:GetChildren()) do k.Enabled = true end
										task.delay(0.5, function()
											for _, k in pairs(trapParticles:GetChildren()) do k.Enabled = false end
										end)
									end
								end
								
								-- DAÑO FINAL (FIXED LINE)
								if enemy and enemy.Parent then
									-- Verificamos HRP nuevamente
									local finalHRP = enemy:FindFirstChild("HumanoidRootPart")
									local finalTrapPos = getPosition(trapModel)
									
									if finalHRP and finalTrapPos then
										local finalDist = (finalHRP.Position - finalTrapPos).Magnitude
										
										if finalDist <= REMOTE_TRAP_DETECTION_RANGE + 5 then
											local kbDir = (finalHRP.Position - finalTrapPos).Unit
											if kbDir.Magnitude < 0.1 then kbDir = Vector3.new(0,1,0) end
											
											local kbVector = kbDir * REMOTE_TRAP_KNOCKBACK_STRENGTH + Vector3.new(0, 35, 0)
											local kbInfo = {
												vector = kbVector,
												duration = REMOTE_TRAP_KNOCKBACK_DURATION,
												power = REMOTE_TRAP_KNOCKBACK_POWER
											}
											
											local targetPlayer = Players:GetPlayerFromCharacter(enemy)
											if targetPlayer then
												stunning.ApplyStun(targetPlayer, REMOTE_TRAP_STUN_DURATION, character, kbInfo, "RougeC4")
											end
										end
									end
								end
								
								task.delay(3, function()
									if trapModel then trapModel:Destroy() end
								end)
								
								cooldowns.createCooldown(player, "rougeRemoteTrapCooldown", cooldownNames[4])
							end
							
							break 
						end
					end
				end
			end
		end
	end)
end

function rouge.deactivateRemoteTrap(player: Player): ()
	if not player or not player.Parent then return end
	
	local remoteTrapsToDeactivate = CollectionService:GetTagged("" .. player.Name .. "'s remote trap")
	if remoteTrapsToDeactivate then
		for _, k in pairs(remoteTrapsToDeactivate) do
			k:RemoveTag("activeTrap")
			k.metal.deactivated:Play()
			k.heart.Color = Color3.fromRGB(0, 0, 0)
            task.delay(1, function() k:Destroy() end)
		end
	end
	cooldowns.createCooldown(player, "rougeRemoteTrapCooldown", cooldownNames[5])
end

function rouge.flashbang(player: Player, flashbangPosition: Vector3): ()
	if not player or not player.Parent then
		return
	end
	
	local character: any = player.Character
	if not isStudio then
		if not character:HasTag("in-game") then
			return
		end

		if not character:HasTag("rouge") then
			return
		end
	end
	
	if cooldowns.isOnCooldown(player, "rougeFlashbangCooldown") then
		return
	end
	
	local flashbangModel = serverAssetsFolder:FindFirstChild("flashbang")
	local flashbangClone = flashbangModel and flashbangModel:Clone()
	local flashbangNeon = flashbangClone:FindFirstChild("neon")
	flashbangClone:PivotTo(CFrame.new(flashbangPosition))
	flashbangClone.Parent = workspace
	
	replication.handleReplication(nil, "tweenFlashbangPosition", {
		flashbangPosition.X,
		flashbangPosition.Y,
		flashbangPosition.Z
	})
	
	abilitiesRemote:FireClient(player, "activateFlashbang")
	
	flashbangClone.neon.armed:Play()
	
	if flashbangNeon then
		local sparks = flashbangNeon:FindFirstChild("sparks")
		if sparks then
			sparks.sparks.Enabled = true
		end
	end
	
	task.wait(0.7)
	
	if flashbangNeon then
		local sparks = flashbangNeon:FindFirstChild("sparks")
		if sparks then
			flashbangClone.neon.explosion:Play()
			sparks.sparks.Enabled = false
			
			flashbangClone.metal.Transparency = 1
			flashbangClone.neon.Transparency = 1
			flashbangClone.top.Transparency = 1
			sparks.explosion.Enabled = true
			sparks.radius.Enabled = true
			sparks.circle.Enabled = true
		end
	end
		
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Blacklist
	overlapParams.FilterDescendantsInstances = { flashbangClone, character }

	local partsInHitbox = workspace:GetPartsInPart(flashbangClone.hitbox, overlapParams)
	for _, partInstance in ipairs(partsInHitbox) do
		local model = partInstance.Parent
		if model then
			local targetPlayer = Players:GetPlayerFromCharacter(model)
			if targetPlayer and model ~= character then
				if CollectionService:HasTag(model, "exe") then
					replication.handleReplication(targetPlayer, "blinded")
					task.spawn(function()
						task.wait(3.7)
						replication.handleReplication(targetPlayer, "dazed")
					end)
					break
				end
			end
		end
	end
		
	task.spawn(function()		
		local sparks = flashbangNeon:FindFirstChild("sparks")
		if sparks then
			task.wait(0.6)
			
			sparks.explosion.Enabled = false
			sparks.radius.Enabled = false
			sparks.circle.Enabled = false
			
			task.wait(0.6)
			
			flashbangClone:Destroy()
		end
	end)
	
	abilitiesRemote:FireClient(player, "deactivateFlashbang")
	cooldowns.createCooldown(player, "rougeFlashbangCooldown", cooldownNames[3])
end

function rouge.slide(player: Player): () 
	soundEffects.playSound(player, 'slide');

	-- [FIX IFRAMES] Aplicar etiquetas en el servidor para que el hitReg las detecte
	local character = player.Character
	if character then
		character:AddTag("invincibility")
		character:AddTag("iframes")

		-- Red de seguridad: Quitar etiquetas automáticamente si el cliente falla en cancelar
		task.delay(1.2, function()
			if character and character.Parent then
				if character:HasTag("invincibility") then character:RemoveTag("invincibility") end
				if character:HasTag("iframes") then character:RemoveTag("iframes") end
			end
		end)
	end
end

function rouge.stopSlideSound(player: Player): () 
	soundEffects.stopSound(player, 'slide');
end

function rouge.cancelSlide(player: Player): () 
	-- [FIX IFRAMES] Quitar etiquetas cuando termina la habilidad
	local character = player.Character
	if character then
		if character:HasTag("invincibility") then character:RemoveTag("invincibility") end
		if character:HasTag("iframes") then character:RemoveTag("iframes") end
	end

	cooldowns.createCooldown(player, "rougeSlideCooldown", cooldownNames[2])
end

return rouge