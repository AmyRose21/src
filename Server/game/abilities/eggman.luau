--!strict

-- Top
local eggman = {}

-- Services
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

-- Reference
local isStudio = RunService:IsStudio()
local localStorage = ReplicatedStorage:WaitForChild("localStorage")
local assetsFolder = ServerStorage:FindFirstChild("assets")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local gameFolder = workspace:WaitForChild("game")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local modules = ServerScriptService:FindFirstChild("modules")

-- Modules
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local guiModule = require(serverGameFolder:FindFirstChild("gui"))
local replication = require(serverGameFolder:FindFirstChild("replication"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local dataStorage = require(serverGameFolder:FindFirstChild("dataStorage"))
local cooldowns = require(modules.cooldowns)

-- Variables
local exeNames = { "sonicexe", "kolossos", "tailsdoll" }
local cooldownNames = {
	25, -- zapper
	40, -- jetpack
	10, -- turret
}

local processingZapper = {} -- Anti-Multi Beam  

local function startLoopForTurret(turretClone: any, turretPosition)
    print("🛠️ [TURRET DEBUG] Iniciando startLoopForTurret para", turretClone.Name)
    if turretClone:GetAttribute("IsLoopActive") then
        warn("⚠️ [TURRET DEBUG] Loop ya estaba activo.")
        return
    end

    turretClone:SetAttribute("IsLoopActive", true)

    local turretSettings = turretClone:FindFirstChild("settings")
    if not turretSettings then
        warn("❌ [TURRET DEBUG] No se encontró 'settings'.")
        turretClone:SetAttribute("IsLoopActive", nil)
        return
    end

    local turretTarget = turretSettings:FindFirstChild("target")
    local turretHealth = turretSettings:FindFirstChild("health")
    local turretFunctional: any = turretSettings:FindFirstChild("functional")
    if not turretTarget or not turretHealth or not turretFunctional then
        warn("❌ [TURRET DEBUG] Faltan variables internas (target, health, functional).")
        turretClone:SetAttribute("IsLoopActive", nil)
        return
    end

    local fixedTurretWorldPosition
    if turretClone.PrimaryPart then
        fixedTurretWorldPosition = turretClone.PrimaryPart.Position
    else
        fixedTurretWorldPosition = turretPosition
    end

    local searchRadius = 100
    if not turretClone.Parent then
        warn("❌ [TURRET DEBUG] La torreta no tiene Parent.")
        turretClone:SetAttribute("IsLoopActive", nil)
        return
    end

    local affectedPlayers = {}

    local function cleanupAffectedPlayers()
        for model, _ in pairs(affectedPlayers) do
            if model and model.Parent then
                local playerFromModel = Players:GetPlayerFromCharacter(model)
                if playerFromModel then
                    local currentSlowCount = model:GetAttribute("TurretSlowCount") or 0
                    if currentSlowCount > 0 then
                        model:SetAttribute("TurretSlowCount", 0)
                        local savedBaseWalkSpeed = model:GetAttribute("BaseWalkSpeed")
                        local savedBaseRunSpeed = model:GetAttribute("BaseRunSpeed")
                        if savedBaseWalkSpeed and savedBaseRunSpeed then
                            guiModule.changePlayerStats(playerFromModel, {
                                walkingSpeed = savedBaseWalkSpeed,
                                runningSpeed = savedBaseRunSpeed
                            })
                            model:SetAttribute("BaseWalkSpeed", nil)
                            model:SetAttribute("BaseRunSpeed", nil)
                        end
                    end
                end
            end
        end
        affectedPlayers = {}
    end

    print("✅ [TURRET DEBUG] Entrando al bucle while principal...")
    while turretClone.Parent and turretClone:HasTag("turret") and turretHealth.Value >= 1 do
        local isLMS = ReplicatedStorage:GetAttribute("LMSActive") == true
        
        if turretFunctional and turretFunctional.Value == false then
            break
        end

        local foundTargetThisScan = false
        local partsInZone = workspace:GetPartBoundsInRadius(fixedTurretWorldPosition, searchRadius)
        local processedModels = {}
        
        for _, partInZone in ipairs(partsInZone) do
            local model = partInZone:FindFirstAncestorWhichIsA("Model")
            local isInGame = not isStudio and model:HasTag("in-game") or true
            
            if model and model:HasTag("exe") and isInGame and model ~= turretClone and not processedModels[model] then
                processedModels[model] = true

                if model:HasTag("invisible") then
                    continue
                end

                local humanoid = model:FindFirstChildOfClass("Humanoid")
                local playerFromModel = Players:GetPlayerFromCharacter(model)
                
                if not playerFromModel and model:HasTag("Dummy") and isStudio then
                    playerFromModel = _G.GetPlayerProxy(model)
                end
                
                if humanoid and playerFromModel then
                    local characterRootPart = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
                    if characterRootPart then
                        local distance = (fixedTurretWorldPosition - characterRootPart.Position).Magnitude
                        
                        if distance <= searchRadius then
                            local rayParams = RaycastParams.new()
                            rayParams.FilterType = Enum.RaycastFilterType.Exclude
                            rayParams.FilterDescendantsInstances = {turretClone, model}

                            local rayDir = (characterRootPart.Position - fixedTurretWorldPosition).Unit * distance
                            local rayResult = workspace:Raycast(fixedTurretWorldPosition, rayDir, rayParams)
                            
                            if rayResult then
                                continue
                            end

                            turretTarget.Value = model.Name
                            foundTargetThisScan = true
                            affectedPlayers[model] = true

                            local currentSlowCount = model:GetAttribute("TurretSlowCount") or 0
                            local isExe = model:HasTag("exe")
                            local exeName, exeRunSpeed
                            if isExe then
                                for _, name in ipairs(exeNames) do
                                    if model:HasTag(name) then
                                        exeName = name
                                        break
                                    end
                                end
                                
                                if exeName then
                                    local success, requestSpeedBoosts = pcall(function()
                                        return dataStorage.requestAsset("speedsBoosts")
                                    end)
                                    
                                    if success and requestSpeedBoosts then
                                        for i, v in pairs(requestSpeedBoosts) do
                                            if v[2] == exeName then
                                                exeRunSpeed = v[1]
                                                break
                                            end
                                        end
                                    else
                                        warn("❌ [TURRET DEBUG] Error llamando a dataStorage.requestAsset")
                                    end
                                end
                            end
                            
                            if currentSlowCount == 0 then
                                local currentStats = guiModule.getPlayerStats(playerFromModel, { "walkingSpeed", "runningSpeed" })
                                model:SetAttribute("BaseWalkSpeed", currentStats.walkingSpeed)
                                model:SetAttribute("BaseRunSpeed", exeRunSpeed or currentStats.runningSpeed)
                            end

                            local newSlowCount = currentSlowCount + 1
                            model:SetAttribute("TurretSlowCount", newSlowCount)

                            local baseWalkSpeed = model:GetAttribute("BaseWalkSpeed") or 0
                            local baseRunSpeed = model:GetAttribute("BaseRunSpeed") or 0
                            local newWalkSpeed = baseWalkSpeed - (newSlowCount * 0.75)
                            local newRunSpeed = baseRunSpeed - (newSlowCount * 2.5)

                            newWalkSpeed = math.max(newWalkSpeed, 0)
                            newRunSpeed = math.max(newRunSpeed, 0)

                            guiModule.changePlayerStats(playerFromModel, {
                                walkingSpeed = newWalkSpeed,
                                runningSpeed = newRunSpeed
                            })

                            replication.handleReplication(nil, "shootTurret", turretClone)
                            soundEffects.playTurretSound(turretClone, 'shot')
							turretHealth.Value -= 1
							local targetPlayer = Players:GetPlayerFromCharacter(model)
							local targetEntity = targetPlayer or (model:HasTag("decoy") and model) or nil

							-- Aplicar Daño puro (sin stun) a la víctima
							if targetEntity then
								stunning.ApplyDamage(targetEntity, "EggmanTurret")
							end

							if targetPlayer then
								replication.handleReplication(nil, "setHighlightColors", model, Color3.fromRGB(255, 0, 0))
                                replication.handleReplication(nil, "showHighlight", model, 0)
    
                                task.delay(2, function()
                                    if model and model.Parent then
                                        replication.handleReplication(nil, "hideHighlight", model)
                                    end
                                end)
                            end
                            
                            if turretHealth.Value <= 0 then
                                turretHealth.Value = 0
                                turretFunctional.Value = false
                            end

                            task.delay(0.66, function()
                                if not model or not model.Parent or not playerFromModel then
                                    return
                                end

                                local countAfterShot = model:GetAttribute("TurretSlowCount") or 0
                                if countAfterShot > 0 then
                                    local updatedSlowCount = countAfterShot - 1
                                    model:SetAttribute("TurretSlowCount", updatedSlowCount)

                                    if updatedSlowCount == 0 then
                                        local savedBaseWalkSpeed = model:GetAttribute("BaseWalkSpeed")
                                        local savedBaseRunSpeed = model:GetAttribute("BaseRunSpeed")
                                        if savedBaseWalkSpeed and savedBaseRunSpeed then
                                            guiModule.changePlayerStats(playerFromModel, {
                                                walkingSpeed = savedBaseWalkSpeed,
                                                runningSpeed = savedBaseRunSpeed
                                            })

                                            model:SetAttribute("BaseWalkSpeed", nil)
                                            model:SetAttribute("BaseRunSpeed", nil)
                                        end
                                    end
                                end
                            end)

                            break
                        end
                    end
                end
            end
        end

        if not foundTargetThisScan then
            if turretTarget.Value ~= "none" then
                turretTarget.Value = "none"
            end
        end

        task.wait(math.max(0.8, 2.8 - (turretHealth.Value / 100 * 2)))
    end

    cleanupAffectedPlayers()

    if turretClone and turretClone.Parent then
        turretClone:SetAttribute("IsLoopActive", nil)
    end
end





function eggman.zapper(player: Player): ()
	if not player or not player.Character then
		return
	end

	if cooldowns.isOnCooldown(player, "eggmanZapperCooldown") then
		return
	end

	local character = player.Character
	local zapperModel = assetsFolder:FindFirstChild("zapper"):Clone()
	if not character:HasTag("eggman") then
		return
	end

	local arm1 = character:FindFirstChild("arm1")
	if not arm1 then
		return
	end

	local displayPlayer = displayPlayers:FindFirstChild(player.Name)
	if not displayPlayer then
		return
	end

	local handFolder = arm1:FindFirstChild("hand")
	local handMesh: any = handFolder:FindFirstChild("hand")
	if zapperModel then 
		local zapperHandle = zapperModel:FindFirstChild("handle")
		local zapperBarrel = zapperModel:FindFirstChild("barrel")
		local zapperEffectsPosition = zapperBarrel:FindFirstChild("position")
		local motor6D = Instance.new("Motor6D")
		motor6D.Name = "lower"
		motor6D.Part0 = handMesh
		motor6D.Part1 = zapperHandle
		motor6D.C0 = CFrame.new()
		motor6D.C1 = CFrame.new() * CFrame.Angles(0, 0, 90)
		motor6D.Parent = handMesh

		zapperModel.Name = "zapper"
		zapperModel.Parent = arm1

		local toChangeColors = zapperModel:FindFirstChild("color")
		if toChangeColors then
			for _, child in pairs(toChangeColors:GetChildren()) do
				if child:IsA("MeshPart") then
					task.spawn(function()
						local tweenInfo = TweenInfo.new(
							1.55,
							Enum.EasingStyle.Sine,
							Enum.EasingDirection.InOut,
							0,
							false,
							0
						)

						local tween = TweenService:Create(child, tweenInfo, { Color = Color3.fromRGB(0, 255, 255) })

						tween:Play()
					end)
				end
			end

			task.wait(1.75)
			
			zapperBarrel.light.Enabled = true
			zapperEffectsPosition.charged.Enabled = true
			zapperEffectsPosition.electricity.Enabled = true
			zapperEffectsPosition.smallSparks.Enabled = true
			zapperEffectsPosition.sparks.Enabled = true

			local canShoot = Instance.new("Part")
			canShoot.Name = "canShoot"
			canShoot.Parent = displayPlayer

			local zapperTimer = Instance.new("IntValue")
			zapperTimer.Name = "zapperTimer"
			zapperTimer.Value = 16
			zapperTimer.Parent = displayPlayer
			
			soundEffects.playSound(player, "zapperLightning")
			soundEffects.playSound(player, "zapperActivated")

			task.spawn(function()
				while true do
					if zapperTimer.Value <= 0 then
						soundEffects.stopSound(player, "zapperLightning")
						soundEffects.stopSound(player, "zapperActivated")
						cooldowns.createCooldown(player, "eggmanZapperCooldown", cooldownNames[1])
						canShoot:Destroy()
						zapperTimer:Destroy()
						zapperModel:Destroy()
						break
					end

					zapperTimer.Value = zapperTimer.Value - 1
					wait(1)
				end
			end)
		end
	end
end

function eggman.shootZapper(player: Player, zapperTarget: any, boltPosition: Vector3): ()
	if not player or not player.Character then
		return
	end

	-- [FIX MULTI-SHOT] Bloqueo inmediato
	if processingZapper[player] then return end
	processingZapper[player] = true

	local character = player.Character
	if not character:HasTag("eggman") then
		processingZapper[player] = nil
		return
	end

	local arm1 = character:FindFirstChild("arm1")
	if not arm1 then
		processingZapper[player] = nil
		return
	end

	local displayPlayer = displayPlayers:FindFirstChild(player.Name)
	if not displayPlayer then
		processingZapper[player] = nil
		return
	end

	local zapperModel = arm1:FindFirstChild("zapper")
	local zapperBarrel: any = zapperModel and zapperModel:FindFirstChild("barrel")
	local zapperEffectsPosition: any = zapperBarrel and zapperBarrel:FindFirstChild("position")

	local toChangeColors = zapperModel and zapperModel:FindFirstChild("color") 
	if toChangeColors then
		for _, child in pairs(toChangeColors:GetChildren()) do
			if child:IsA("MeshPart") then
				task.spawn(function()
					local tweenInfo = TweenInfo.new(
						1.55,
						Enum.EasingStyle.Sine,
						Enum.EasingDirection.InOut,
						0,
						false,
						0
					)

					local tween = TweenService:Create(child, tweenInfo, { Color = Color3.fromRGB(0, 0, 0) })

					tween:Play()
				end)
			end
		end
	end

	local zapperPosition: any = zapperModel and zapperBarrel.Position
	local calculatedMagnitude = zapperPosition and (boltPosition - zapperPosition).Magnitude
	if calculatedMagnitude then
		soundEffects.stopSound(player, "zapperLightning")
		soundEffects.stopSound(player, "zapperActivated")
		replication.handleReplication(nil, "zapperLaser", character, { boltPosition, calculatedMagnitude, zapperTarget, true, true })
	end

	if zapperTarget and zapperTarget.Parent then
		local targetPlayer = Players:GetPlayerFromCharacter(zapperTarget)
		if targetPlayer and targetPlayer ~= player then
			local targetCharacter = zapperTarget
			if targetCharacter then
				local humanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
				if humanoid then
					if targetCharacter:HasTag("exe") or targetCharacter:HasTag("decoy") then
						replication.handleReplication(nil, "zapperStun", targetCharacter)

						-- Efecto Veneno: Reducir vida continuamente durante el efecto (3 segundos = 6 ticks)
						local targetEntity = targetPlayer or (targetCharacter:HasTag("decoy") and targetCharacter) or nil
						if targetEntity then
							task.spawn(function()
								for i = 1, 6 do
									if not targetCharacter or not targetCharacter.Parent or targetCharacter:HasTag("dead") then break end
									stunning.ApplyDamage(targetEntity, "EggmanZapper")
									task.wait(0.5)
								end
							end)
						end
					end
				end
			end
		end
	end
	
	if zapperEffectsPosition then
		zapperEffectsPosition.charged.Enabled = false
		zapperEffectsPosition.electricity.Enabled = false
		zapperEffectsPosition.smallSparks.Enabled = false
		zapperEffectsPosition.sparks.Enabled = false
	end

	task.spawn(function()
		wait(1.75)
		
		-- [FIX] Liberar bloqueo cuando la animación termina
		processingZapper[player] = nil

		if zapperModel and zapperModel.Parent then
			zapperModel:Destroy()
		end

		local canShoot = displayPlayer:FindFirstChild("canShoot")
		if canShoot then
			canShoot:Destroy()
		end

		local zapperTime = displayPlayer:FindFirstChild("zapperTimer")
		if zapperTime then
			zapperTime:Destroy()
		end
	end)
end


function eggman.jetpack(player: Player): ()
	if not player or not player.Character then
		return
	end
	
	if cooldowns.isOnCooldown(player, "eggmanJetpackCooldown") then
		return
	end

	local character = player.Character
	if not character:HasTag("eggman") then
		return
	end
	
	--[REWORK 1] Aumento de velocidad de duración corta (4 segundos)
	if character:HasTag("eggmanJetpackBoost") then
		return
	end
	
	character:AddTag("eggmanJetpackBoost")
	soundEffects.playSound(player, "activeJetpack")
	
	local eggmanTorso = character:FindFirstChild("torso")
	local eggmanJetpack = eggmanTorso and eggmanTorso:FindFirstChild("jetpack")
	replication.handleReplication(nil, "jetpackParticles", eggmanJetpack)
	
	task.delay(4, function()
		if character and character.Parent then
			character:RemoveTag("eggmanJetpackBoost")
		end
		replication.handleReplication(nil, "stopJetpackParticles", eggmanJetpack)
	end)

	cooldowns.createCooldown(player, "eggmanJetpackCooldown", cooldownNames[2])
end

function eggman.useJetpack(player: Player, jetpackPower: number): ()
	-- Función en desuso (mantener vacía para evitar errores de red de clientes no actualizados)
end

function eggman.turret(player: Player, turretPosition: Vector3): ()
	if not player or not player.Parent then
		return
	end
	
	if cooldowns.isOnCooldown(player, "eggmanTurretCooldown") then
		return
	end

	local character: any = player.Character
	if not character:HasTag("eggman") then
		return
	end

	local displayPlayer = displayPlayers:FindFirstChild(player.Name)
	if not displayPlayer then
		return
	end

	local allTurrets = #CollectionService:GetTagged("turret")
	if allTurrets >= 8 then
		return
	end

	local turretClone = assetsFolder:FindFirstChild("turret"):Clone()
	local turretCFrame = CFrame.new(turretPosition) * CFrame.Angles(math.rad(90), 0, 0)
	turretClone:AddTag("turret")
	turretClone:PivotTo(turretCFrame)
	turretClone.Name = "" .. player.Name .. "'s turret"
	turretClone.Parent = gameFolder
	soundEffects.playTurretSound(turretClone, 'placed')
	
	coroutine.wrap(function()
		startLoopForTurret(turretClone, turretPosition)
	end)()
	
	cooldowns.createCooldown(player, "eggmanTurretCooldown", cooldownNames[3])
end

function eggman.repairTurret(player: Player, turretToRepair: any): ()
	if not player or not player.Parent then
		return
	end
	local character: any = player.Character
	local isEggman = character:HasTag("eggman")
	local isTails = character:HasTag("tails")
	if not isEggman then
		if not isTails then
			return
		end
	end

	local turretSettings = turretToRepair:FindFirstChild("settings")
	if turretSettings then
		local turretHealth = turretSettings:FindFirstChild("health")
		if turretHealth then
			local turretFunctional = turretSettings:FindFirstChild("functional")
			local healthToGive = turretHealth.Value + (isEggman and 12 or isTails and 6)
			if turretHealth.Value < 100 then
				replication.handleReplication(nil, "repairTurret", turretToRepair)
				soundEffects.playTurretSound(turretToRepair, 'repaired')
				turretHealth.Value = healthToGive
			end

			if turretHealth.Value >= 100 then
				turretHealth.Value = 100

				if turretFunctional then
					if turretFunctional.Value == true then
						return
					end
	
					soundEffects.playTurretSound(turretToRepair, 'fullyRepaired')
					
					-- [FIX CRÍTICO] PRIMERO decimos que es funcional, LUEGO arrancamos el bucle.
					-- Así el bucle no se suicida al nacer.
					turretFunctional.Value = true
					
					coroutine.wrap(function()
						startLoopForTurret(turretToRepair, turretToRepair:GetPivot().Position)
					end)()
				end
			end
		end
	end
end

function eggman.removeTurret(player: Player, turretToRemove: any): ()
	if not player or not player.Parent then
		return
	end

	local character: any = player.Character
	if not character:HasTag("eggman") then
		return
	end

	if not character:HasTag("in-game") then
		return
	end
	
	
	turretToRemove:Destroy()
	cooldowns.createCooldown(player, "eggmanTurretCooldown", cooldownNames[3])
end

function eggman.cancelZapper(player: Player): ()
	-- [FIX] Limpiar bloqueo al cancelar
	processingZapper[player] = nil
	cooldowns.createCooldown(player, "eggmanZapperCooldown", cooldownNames[1])
end

return eggman