--!strict

-- Top
local tails = {}

-- Services
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Reference
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")

-- Modules
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local stunModule = require(serverGameFolder:FindFirstChild("stunning"))
local replication = require(serverGameFolder:FindFirstChild("replication")) 
local cooldowns = require(game.ServerScriptService.modules.cooldowns)

-- Variables
local cooldownNames = {
	30,
	22 -- [OM TAILS] Cooldown base del cañón
}

local ARM_CANNON_STUN_DURATION = 8 --[OM TAILS] Stun total por impactar
local ARM_CANNON_KNOCKBACK_STRENGTH = 55
local ARM_CANNON_KNOCKBACK_UP_STRENGTH = 5
local ARM_CANNON_KNOCKBACK_DURATION = 0.45 

local shotDebounce = {}

-- here is sound effect handling for tails (glide -> tiredglide -> cancelGlide)
function tails.glide(player: Player): ()
	if cooldowns.isOnCooldown(player, "tailsGlideCooldown") then
		return
	end
	soundEffects.playSound(player, "glide")
end

function tails.tiredGlide(player: Player): ()
	if not player or not player.Character then
		return
	end
	
	local character = player.Character
	local torsoFolder = character:FindFirstChild("torso")
	local torsoMesh = torsoFolder and torsoFolder:FindFirstChild("torso")
	local audioGlide = torsoMesh:FindFirstChild("glide")
	if audioGlide and audioGlide:IsA("Sound") then
		audioGlide.PlaybackSpeed = 0.6
	end
	
	soundEffects.stopSound(player, "glide")
	soundEffects.playSound(player, "glide")
end

function tails.cancelGlide(player: Player, remainingEnergy: any): ()
	if not player or not player.Character then
		return
	end

	local character = player.Character
	local torsoFolder = character:FindFirstChild("torso")
	local torsoMesh = torsoFolder and torsoFolder:FindFirstChild("torso")
	local audioGlide = torsoMesh:FindFirstChild("glide")
	if audioGlide and audioGlide:IsA("Sound") then
		audioGlide.PlaybackSpeed = 1
	end
	
	soundEffects.stopSound(player, "glide") 
    
    local energyVal = 0
    if type(remainingEnergy) == "number" then
        energyVal = math.clamp(remainingEnergy, 0, 100)
    end

    local energyPercent = energyVal / 100 
    local maxCooldown = cooldownNames[1] 
    local minCooldown = 6.0              
    local usedPercent = 1 - energyPercent
    local calculatedCooldown = minCooldown + ((maxCooldown - minCooldown) * usedPercent)
    calculatedCooldown = math.floor(calculatedCooldown * 10) / 10
    
	cooldowns.createCooldown(player, "tailsGlideCooldown", calculatedCooldown)
end

function tails.useArmCannon(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local character: any = player.Character
	if not character:HasTag("tails") then
		return
	end

	local displayPlayer = displayPlayers:WaitForChild(player.Name)
	if not displayPlayer then
		return
	end

	local arm1 = player.Character:FindFirstChild("arm1")
	if not arm1 then
		return
	end
	
	if cooldowns.isOnCooldown(player, "tailsArmCannonCooldown") then
		return
	end

	local armCannon = arm1:FindFirstChild("armCannon")
	
	shotDebounce[player] = false

	task.spawn(function()
		soundEffects.playSound(player, 'cannonCharge')
		replication.handleReplication(nil, "cannonParticles", armCannon)

		--[OM TAILS] Carga de 5s, o 1.5s en Solo
		local isSolo = ReplicatedStorage:GetAttribute("LMSActive") == true
		local chargeTime = isSolo and 1.5 or 5.0
		
		task.wait(chargeTime)

		local cancelledCheck = displayPlayer:FindFirstChild("tailsArmCannonCooldown")
		if cancelledCheck or character:HasTag("canceledArmCannon") then
			replication.handleReplication(nil, "stopCannonParticles", armCannon)
			return
		end

		replication.handleReplication(nil, "chargedCannonParticles", armCannon)

		local canShoot = Instance.new("Part")
		canShoot.Name = "canShoot"
		canShoot.Parent = displayPlayer

		local cannonTimer = Instance.new("IntValue")
		cannonTimer.Name = "cannonTimer"
		cannonTimer.Value = 16
		cannonTimer.Parent = displayPlayer
		
		soundEffects.playSound(player, 'cannonReady')
		soundEffects.playSound(player, 'cannonEnabled')
		
		task.spawn(function()
			while true do
				if not cannonTimer or not cannonTimer.Parent or cannonTimer.Value <= 0 then
					soundEffects.stopSound(player, 'cannonReady')
					soundEffects.stopSound(player, 'cannonEnabled')
					
					-- Si expiró el tiempo sin disparar, aplicar el cooldown de 15s
					if not shotDebounce[player] then
					    cooldowns.createCooldown(player, "tailsArmCannonCooldown", cooldownNames[2])
					end
					
					replication.handleReplication(nil, "stopCannonParticles", armCannon)
					if canShoot then canShoot:Destroy() end
					if cannonTimer then cannonTimer:Destroy() end
					break
				end

				cannonTimer.Value = cannonTimer.Value - 1
				task.wait(1)
			end
		end)
	end)
end

function tails.armCannonAboutToShoot(player: Player): ()
    if shotDebounce[player] then return end
	replication.handleReplication(nil, "armCannonAboutToShoot", player.Character)
	soundEffects.playSound(player, 'cannonAboutToShoot')
end

function tails.cannonShoot(player: Player, laserPosition: any, targetInstance: Instance?): ()
	local displayPlayer = displayPlayers:FindFirstChild(player.Name)
	if not displayPlayer then return end

    local character = player.Character
    if not character then return end
    
    -- [OM TAILS] Registrar el disparo e iniciar la limpieza visual de UI
    if not shotDebounce[player] then
        shotDebounce[player] = true
        
        local arm1 = character:FindFirstChild("arm1")
        local armCannon = arm1 and arm1:FindFirstChild("armCannon")
        if armCannon then
            replication.handleReplication(nil, "stopCannonParticles", armCannon)
        end
        soundEffects.playSound(player, 'cannonshotnew')
        soundEffects.stopSound(player, 'cannonEnabled')
        
        local canShoot = displayPlayer:FindFirstChild("canShoot")
        if canShoot then canShoot:Destroy() end
        local cannonTimer = displayPlayer:FindFirstChild("cannonTimer")
        if cannonTimer then cannonTimer:Destroy() end

        -- Colocar en cooldown de 15s DESPUÉS de que terminen los 4s del láser
        task.delay(4, function()
            cooldowns.createCooldown(player, "tailsArmCannonCooldown", cooldownNames[2])
        end)
    end

    -- Lógica de impacto constante
    if targetInstance and targetInstance.Parent then
		local targetCharacter = if targetInstance:IsA("Model") then targetInstance else targetInstance:FindFirstAncestorOfClass("Model")
		if targetCharacter then
		    local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
		    local stunTarget = targetPlayer or (targetCharacter:HasTag("decoy") and targetCharacter) or nil
		    
		    if stunTarget and stunTarget ~= player then 
		        local humanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
			    local attackerHrp = character:FindFirstChild("HumanoidRootPart")
			    local targetHrp = targetCharacter:FindFirstChild("HumanoidRootPart")
			    
			    if humanoid and attackerHrp and targetHrp then
				    local direction = (targetHrp.Position - attackerHrp.Position).Unit
				    local knockbackVector = direction * ARM_CANNON_KNOCKBACK_STRENGTH + Vector3.new(0, ARM_CANNON_KNOCKBACK_UP_STRENGTH, 0)

				    local knockbackInfo = {
					    vector = knockbackVector,
					    power = Vector3.new(15000, 0, 15000),
					    duration = ARM_CANNON_KNOCKBACK_DURATION 
				    }

				    if targetCharacter:HasTag("exe") or targetCharacter:HasTag("decoy") then
                        -- [OM TAILS] "they can be pushed back if you keep the beam on them, but this will NOT increase stuntimes"
                        local isAlreadyStunned = targetCharacter:HasTag("stunned")
                        
                        if not isAlreadyStunned and not stunModule.ExeIframeBlocks(stunTarget, character, "TailsLaser") then -- [EXE-IFRAME V2] anti-toque
					        stunModule.ApplyStun(stunTarget, ARM_CANNON_STUN_DURATION, character, knockbackInfo, "TailsLaser")
							
							-- [FIX SONIDO] Reproduce el impacto SOLO cuando se aplica el stun inicial
							soundEffects.playSound(player, "hit")
							soundEffects.playSound(stunTarget, "Impact")
                        else
                            -- Solo aplica el empuje constante sin aumentar la duración del stun de 6s
                            stunModule.ApplyStun(stunTarget, 0.1, character, knockbackInfo)
                        end
				    end
			    end
		    end
		end
	end
end

function tails.cancelArmCannon(player: Player): ()
    local justShot = shotDebounce[player]

	if not player or not player.Parent then return end
	
	local character: any = player.Character
	local displayPlayer = displayPlayers:FindFirstChild(player.Name)
	if displayPlayer then
		if not character:HasTag("canceledArmCannon") then
			character:AddTag("canceledArmCannon")
		end
		
		task.spawn(function()
			task.wait(3)
			if character:HasTag("canceledArmCannon") then
				character:RemoveTag("canceledArmCannon")
			end
		end)
		
		local arm1 = character:FindFirstChild("arm1")
		if arm1 then
			local armCannon = arm1:FindFirstChild("armCannon")
			if armCannon then
				replication.handleReplication(nil, "stopCannonParticles", armCannon)
			end
		end
		soundEffects.stopSound(player, 'cannonEnabled')
		
		local canShoot = displayPlayer:FindFirstChild("canShoot")
		if canShoot then canShoot:Destroy() end

		local cannonTimer = displayPlayer:FindFirstChild("cannonTimer")
		if cannonTimer then cannonTimer:Destroy() end
	end

    if justShot then
        return -- El cooldown ya se aplicó en cannonShoot tras los 4s, no sobrescribir.
    end

	cooldowns.createCooldown(player, "tailsArmCannonCooldown", cooldownNames[2])
end

return tails