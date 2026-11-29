--!strict
-- Server/game/abilities/cream.luau
-- Recodificado para eficiencia y estabilidad. Mantiene lógica de juego intacta.

local cream = {}

-- // SERVICIOS //
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

-- // REFERENCIAS //
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local remotes = ReplicatedStorage:WaitForChild("remotes")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local modules = ServerScriptService:FindFirstChild("modules")

-- // MÓDULOS //
local replication = require(serverGameFolder:FindFirstChild("replication"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local guiModule = require(serverGameFolder:FindFirstChild("gui"))
local cooldowns = require(modules:FindFirstChild("cooldowns"))

-- // CONSTANTES //
local CONSTANTS = {
	COOLDOWN_SPEED = 28,
	COOLDOWN_HEAL = 15,
	COOLDOWN_FAIL = 5,
	
	SPEED_BOOST_DURATION_PHASE1 = 6,
	SPEED_BOOST_DURATION_PHASE2 = 6,
	
	HEAL_RADIUS = 35,
	HEAL_DURATION = 7,
	HEAL_TICK_RATE = 1,
	HEAL_AMOUNT_TICK = 10,
	HEAL_AMOUNT_BURST = 15,
	HEAL_AMOUNT_SOLO_MIN = 3,
	HEAL_AMOUNT_SOLO_MAX = 5,
}

-- // VARIABLES DE ESTADO //
local abilitiesRemote = remotes:WaitForChild("abilities")
local isCurrentlyHealing = {} 
local processingHeal = {}

-- // FUNCIONES AUXILIARES //

-- Aplica curación priorizando vida roja (real) y desbordando a vida verde (temporal)
local function applyHealWithPriority(healthObj: NumberValue, amount: number)
	if amount <= 0 then return end
	
	local currentHP = healthObj.Value
	local maxHP = healthObj:GetAttribute("maxHealth") or 100
	local missingHP = maxHP - currentHP
	
	if missingHP > 0 then
		-- Si falta vida roja
		if amount <= missingHP then
			-- La cura cabe completa en la vida roja
			healthObj.Value = currentHP + amount
		else
			-- La cura llena la vida roja y sobra para temporal
			healthObj.Value = maxHP
			local overflow = amount - missingHP
			local currentTemp = healthObj:GetAttribute("temporalHealth") or 0
			-- Límite estricto de +20 sobre la vida máxima
			healthObj:SetAttribute("temporalHealth", math.min(20, currentTemp + overflow))
		end
	else
		-- Vida roja llena, todo va a temporal
		local currentTemp = healthObj:GetAttribute("temporalHealth") or 0
		-- Límite estricto de +20 sobre la vida máxima
		healthObj:SetAttribute("temporalHealth", math.min(20, currentTemp + amount))
	end
end

-- // HABILIDADES //

function cream.speedBoost(player: Player): ()
    if not player or not player.Parent then return end
    if cooldowns.isOnCooldown(player, "creamSpeedBoostCooldown") then return end
    
    local character = player.Character
    if not character or not character.Parent then return end
    if not character:HasTag("cream") then return end
    
	-- Evitar duplicación de efectos
	if character:HasTag("speedBoostEnabled") or character:HasTag("boostedSpeedEnabled") then
        return
    end
	
    -- Feedback Inmediato
    abilitiesRemote:FireAllClients(player, "activateSpeedBoost")
    soundEffects.playSound(player, 'speedBoost')
    
    -- Lógica de Fases
    task.spawn(function()
        -- Fase 1: Invulnerabilidad y Velocidad (Tags)
        character:AddTag("speedBoostEnabled")
        if not character:HasTag("healing") then 
            character:AddTag("iframes") 
            character:AddTag("invincibility")
        end
        
        task.wait(CONSTANTS.SPEED_BOOST_DURATION_PHASE1)
        
        if not character or not character.Parent then return end
        
        -- Transición Fase 2: Solo Velocidad
        character:RemoveTag("speedBoostEnabled")
        if character:HasTag("iframes") then character:RemoveTag("iframes") end
		if character:HasTag("invincibility") then character:RemoveTag("invincibility") end
        
        character:AddTag("boostedSpeedEnabled")
        
        task.wait(CONSTANTS.SPEED_BOOST_DURATION_PHASE2)
        
        if not character or not character.Parent then return end
        
        -- Fin de Habilidad
        character:RemoveTag("boostedSpeedEnabled")
        abilitiesRemote:FireAllClients(player, "deactivateSpeedBoost")
        cooldowns.createCooldown(player, "creamSpeedBoostCooldown", CONSTANTS.COOLDOWN_SPEED)
    end)
end

function cream.overheal(player: Player, _): ()
	if not player or not player.Parent then return end
	
	-- Bloqueo de entrada (Debounce)
	if processingHeal[player] then return end
	processingHeal[player] = true

	local function releaseLock()
		processingHeal[player] = nil
	end

	if cooldowns.isOnCooldown(player, "creamOverhealCooldown") then 
		releaseLock() 
		return 
	end

	local character = player.Character
	if not character or not character.Parent then 
		releaseLock() 
		return 
	end

	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	if not humanoid or humanoid.Health <= 0 then 
		releaseLock() 
		return 
	end
	
	-- Evitar stackear curaciones de área
	if isCurrentlyHealing[player] then 
		releaseLock() 
		return 
	end
	
	if not character:HasTag("cream") then 
		releaseLock() 
		return 
	end

	-- Verificar Estado (Solo / LMS)
	local aliveSurvivors = CollectionService:GetTagged("alive")
	local downedSurvivors = CollectionService:GetTagged("downed")
	local isSolo = ReplicatedStorage:GetAttribute("LMSActive") == true

	-- Castigo por uso aéreo (si no es Solo)
	if humanoid.FloorMaterial == Enum.Material.Air and not isSolo then
		cooldowns.createCooldown(player, "creamOverhealCooldown", CONSTANTS.COOLDOWN_HEAL)
		
		-- Feedback visual breve de fallo
		character:AddTag("healing")
		task.delay(0.1, function()
			if character and character.Parent then character:RemoveTag("healing") end
		end)
		
		releaseLock()
		return
	end

	local displayer = displayPlayers:FindFirstChild(player.Name)
	if not displayer then releaseLock() return end
	local creamHealthObj = displayer:FindFirstChild("health")
	if not creamHealthObj then releaseLock() return end

	-- [LÓGICA SOLO] Curación rápida y pequeña
	if isSolo then
		character:AddTag("healing")
		
		local healAmount = math.random(CONSTANTS.HEAL_AMOUNT_SOLO_MIN, CONSTANTS.HEAL_AMOUNT_SOLO_MAX)
		applyHealWithPriority(creamHealthObj, healAmount)
		
		soundEffects.playSound(player, 'healing')
		replication.handleReplication(nil, "healed", character)
		
		task.delay(1.2, function()
			if character and character.Parent then
				character:RemoveTag("healing")
			end
		end)
		
		cooldowns.createCooldown(player, "creamOverhealCooldown", CONSTANTS.COOLDOWN_HEAL)
		
		task.delay(0.5, releaseLock)
		return
	end

	-- [LÓGICA DE EQUIPO] Curación de Área
	isCurrentlyHealing[player] = true
    releaseLock() -- Liberamos el debounce simple
    character:AddTag("healing")
    applyHealWithPriority(creamHealthObj, CONSTANTS.HEAL_AMOUNT_BURST)
    replication.handleReplication(nil, "healed", character)
    task.spawn(function()
        local interrupted = false
        local healthConnection
        
        -- [MODIFICADO] Permitir que el tag "healing" se replique al cliente antes de que el loop evalúe y rompa instantáneamente
        task.wait(0.1)
        
        for i = 1, CONSTANTS.HEAL_DURATION do
            if not character.Parent or
               character:HasTag("dead") or
               character:HasTag("downed") or
               character:HasTag("stunned") or
               interrupted then
                break
            end
            local targetsHealedCount = 0
			local myTeam = character:HasTag("team1") and "team1" or character:HasTag("team2") and "team2" or nil
			
			local charRoot = character:FindFirstChild("HumanoidRootPart")
			if not charRoot then break end

			for _, survivor in ipairs(CollectionService:GetTagged("alive")) do
				if survivor and survivor.Parent and survivor ~= character then
					local survRoot = survivor:FindFirstChild("HumanoidRootPart")
					
					if survRoot then
						local dist = (survRoot.Position - charRoot.Position).Magnitude
						
						if dist <= CONSTANTS.HEAL_RADIUS then
							local survTeam = survivor:HasTag("team1") and "team1" or survivor:HasTag("team2") and "team2" or nil
							local isMetalSonic = survivor:HasTag("metalsonic")
							
							-- Solo curar si es del mismo equipo (o FFA) y no es Metal Sonic
							if (myTeam == survTeam or myTeam == nil) and not isMetalSonic then
								targetsHealedCount += 1
								
								local survPlayer = Players:GetPlayerFromCharacter(survivor)
								if survPlayer then
									local survDisplay = displayPlayers:FindFirstChild(survPlayer.Name)
									if survDisplay then
										local sHealth = survDisplay:FindFirstChild("health")
										if sHealth then
											applyHealWithPriority(sHealth, CONSTANTS.HEAL_AMOUNT_TICK)
											replication.handleReplication(nil, "healed", survivor)
										end
									end
								end
							end
						end
					end
				end
			end
			
			-- Si no cura a nadie, Cream deja de curar (Opcional, basado en lógica original)
			if targetsHealedCount == 0 then
				break
			end
			
			task.wait(CONSTANTS.HEAL_TICK_RATE)
		end
		
		-- Limpieza
		if healthConnection then healthConnection:Disconnect() end
		
		if character.Parent then 
			character:RemoveTag("healing") 
		end
		
		soundEffects.stopSound(player, 'healing')
		
		isCurrentlyHealing[player] = false
		cooldowns.createCooldown(player, "creamOverhealCooldown", CONSTANTS.COOLDOWN_HEAL)
	end)
end

function cream.cancelOverheal(player: Player): ()
	cooldowns.createCooldown(player, "creamOverhealCooldown", CONSTANTS.COOLDOWN_HEAL)
end

return cream