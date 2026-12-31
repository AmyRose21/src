-- Top
local others = {}

-- Services
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local SoundService = game:GetService("SoundService") -- [V23 FIX] faltaba definirlo: el sonido de llegada del teleport del EXE real nunca sonaba

-- Reference
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local globalFolder = ServerScriptService:FindFirstChild("global")
local signalsFolder = globalFolder:FindFirstChild("signals")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local serverAssetFolder = ServerStorage:FindFirstChild("assets")
local modules = ServerScriptService:FindFirstChild("modules")
local gamemodeValue = settingsDisplay:WaitForChild("gamemode")
local isStudio = RunService:IsStudio()

-- Modules
local guiModule = require(serverGameFolder:FindFirstChild("gui"))
local stun = require(serverGameFolder:FindFirstChild("stunning"))
local replication = require(serverGameFolder:FindFirstChild("replication"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local cooldowns = require(modules.cooldowns)
local tortureState = require(serverGameFolder:FindFirstChild("tortureState")) -- [TD-TORTURA] vida sombra del subconsciente

local abilitiesFolder = serverGameFolder:FindFirstChild("abilities") -- [CLON V26] carpeta de las habilidades
local decoyAI = nil -- [CLON V26] cerebro reconstruido del clon (modulo propio)
if abilitiesFolder then
	local decoyAIModule = abilitiesFolder:FindFirstChild("decoyAI")
	if decoyAIModule then
		decoyAI = require(decoyAIModule)
	end
end
local isChoking = {} -- Añade este diccionario arriba junto con los demás

-- Variables
local DEFAULT_HIT_RANGE = 7
local MOVEMENT_COMPENSATION_FACTOR = 0.06
local MAX_HIT_DISTANCE = 30
local isCharging = {}
local isSpindashing = {}
local activeInvisibilityTasks = {}
local KNOCKBACK_ON_BLOCK_DURATION = 1.5
local KNOCKBACK_ON_BLOCK_MAGNITUDE = 45
local KNOCKBACK_ON_BLOCK_POWER = Vector3.new(30000, 0, 30000)
local BLOCK_STUN_DURATION = 0.1
local exeHitboxConfigs = {
	sonicexe = {
		{
			name = "Arm1Hitbox",
			pathRelativeToCharacter = { "arm1", "hitbox" }
		},
		{
			name = "Arm2Hitbox",
			pathRelativeToCharacter = { "arm2", "hitbox" }
		}
	},
	kolossos = {
		{
			name = "Arm1Hitbox",
			pathRelativeToCharacter = { "arm1", "hitbox" }
		},
		{
			name = "Arm2Hitbox",
			pathRelativeToCharacter = { "arm2", "hitbox" }
		}
	},
	tailsdoll = {
		{
			name = "Arm1Hitbox",
			pathRelativeToCharacter = { "arm1", "hitbox" }
		},
		{
			name = "Arm2Hitbox",
			pathRelativeToCharacter = { "arm2", "hitbox" }
		}
	}
}
local R6_STANDARD_PART_NAMES = {
	["Head"] = true,
	["Torso"] = true,
	["Left Arm"] = true,
	["Right Arm"] = true,
	["Left Leg"] = true,
	["Right Leg"] = true,
	["HumanoidRootPart"] = true,
	["iris1"] = true,
	["iris2"] = true,
	["pupil1"] = true,
	["pupil2"] = true,
}
local cooldownNames = {
	16,
	2,
	8, -- laugh cooldown
	5, -- tails doll laugh cooldown
	0.7, -- exe attack
	1.3, -- kolossos attack
	1, -- doll attack
	15, -- doll fly 8
	21, -- kolossos grab 9
	11, -- exe teleport 10
	11, -- [TD-V1] tailsdoll slash CD 11s (antes reutilizaba [1]=16s, pedido de la dueña)
	45, -- [TD-TORTURA] tortura mental CD 45s
}

local function setCharacterPartsTransparency(character: Model, transparencyValue: number, originalTransparencyCondition: number?)
	if not character then
		return
	end
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("UnionOperation") or descendant:IsA("MeshPart") then
			local name = descendant.Name
			local parentName = descendant.Parent and descendant.Parent.Name
			local isStandardR6Part = R6_STANDARD_PART_NAMES[name] == true
			
			if name == "collision" or
				name == "main" or
				name == "hitbox" or
				name == "grabPart" or
				name == "spindashHitbox" or
				name == "spindash" or
				parentName == "spindashChargeFrames" then
				continue
			end
			
			if isStandardR6Part then
				descendant.Transparency = 1
			else
				local isMatch = false
				if originalTransparencyCondition == nil then
					isMatch = true
				elseif originalTransparencyCondition >= 0.9 and descendant.Transparency >= 0.9 then
					isMatch = true
				elseif descendant.Transparency == originalTransparencyCondition then
					isMatch = true
				end
				if isMatch then
					descendant.Transparency = transparencyValue
				end
			end
			
		-- [NUEVO] Ocultar calcomanías de sangre/heridas
		elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
			local lowName = string.lower(descendant.Name)
			if string.find(lowName, "blood") or string.find(lowName, "wound") then
				if transparencyValue >= 0.5 then
					descendant.Transparency = 1 -- Totalmente invisible si el EXE está por encima del 50% de desvanecimiento
				else
					descendant.Transparency = 0 -- Vuelve a ser visible
				end
			end
		end
	end
end

local function _forcePlayerVisible(player: Player)
	local character = player.Character
	if not character then
		return
	end

	if character:HasTag("invisible") then
		character:RemoveTag("invisible")
		soundEffects.playSound(player, "teleport")
		setCharacterPartsTransparency(character, 0, 1)
	end

	local playerTaskInfo = activeInvisibilityTasks[player.UserId]
	if playerTaskInfo then
		if playerTaskInfo.taskCoroutine then
			local currentRunningCoroutine = coroutine.running()
			if playerTaskInfo.taskCoroutine ~= currentRunningCoroutine then
				local status = coroutine.status(playerTaskInfo.taskCoroutine)
				if status == "suspended" or status == "running" or status == "normal" then
					task.cancel(playerTaskInfo.taskCoroutine)
				end
			end
		end

		if playerTaskInfo.timerInstance and playerTaskInfo.timerInstance.Parent then
			playerTaskInfo.timerInstance:Destroy()
		end

		activeInvisibilityTasks[player.UserId] = nil
	end
end

local function endSonicSpindash(player: Player) -- // Force end it ?
	if not isSpindashing[player] then
		return
	end

	local character = player.Character
	if not character then
		return
	end

	local torso = character:FindFirstChild("torso")
	local spindashModel = torso and torso:FindFirstChild("spindash")
	if spindashModel and spindashModel.Transparency == 0 then
		spindashModel.Transparency = 1
	end

	setCharacterPartsTransparency(character, 0, nil)

	-- [S64 · GER] el spindash terminó: fuera el tag de agresividad
	if character:HasTag("spindash") then
		character:RemoveTag("spindash")
	end

	local spindashData = isSpindashing[player]
	if spindashData.connection then
		spindashData.connection:Disconnect()
	end

	isSpindashing[player] = nil
end 

local function endKolossosCharge(player: Player)
	if not isCharging[player] then
		return
	end

	local character = player.Character
	if not character then
		return
	end

	local chargeData = isCharging[player]
	if chargeData.connection then
		chargeData.connection:Disconnect()
	end

	if character:HasTag("charging") then
		character:RemoveTag("charging")
	end

	-- endlag
	player.Character:AddTag("canHit")
	task.delay(1, function()
		player.Character:RemoveTag("canHit")
	end)
	cooldowns.createCooldown(player, "kolossosChargeCooldown", cooldownNames[8])
	isCharging[player] = nil
end

function others.attack(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local character: any = player.Character
	if not character then
		return
	end

	-- [SEGURIDAD FIX-3c] Solo exes/minions usan este M1 (others.attack). Antes
	-- cualquiera podía pedir el tag "canHit" sin ser exe.
	if not isStudio and not (character:HasTag("exe") or character:HasTag("minion")) then
		return
	end

	if not character:HasTag("canHit") then
		character:AddTag("canHit")
	end

	-- [SEGURIDAD FIX-3c] El tag expira solo: sin ventana infinita de "canHit".
	task.delay(2, function()
		if character and character.Parent and character:HasTag("canHit") then
			character:RemoveTag("canHit")
		end
	end)
end

function others.playSwing(player: Player): ()
	local character = player.Character
	if not character then return end

	local torsoFolder = character:FindFirstChild("torso")
	local torsoMesh = torsoFolder and torsoFolder:FindFirstChild("torso")
	local swingSound = torsoMesh and torsoMesh:FindFirstChild("swing")

	if swingSound then
		-- [MODIFICACIÓN] Ajuste de alcance del sonido
		swingSound.RollOffMinDistance = 15  
		swingSound.RollOffMaxDistance = 150 
		swingSound.RollOffMode = Enum.RollOffMode.Linear

		replication.handleReplication(nil, "playSound", character, swingSound)
	end
end

function others.invisibility(player: Player)
	if not player or not player.Parent then
		return
	end 

	local character = player.Character
	if not character then
		return
	end

	-- [SEGURIDAD FIX-3a] Solo el EXE real tiene invisibilidad (others.visible y
	-- others.teleport ya lo comprobaban con el tag sonicexe; esta se quedó sin
	-- el chequeo y cualquier superviviente podía volverse invisible 20s).
	if not isStudio and not character:HasTag("sonicexe") then
		return
	end

	if character:GetAttribute("isStunned") == true or character:HasTag("knocked") then
		return
	end

	local playerDisplayFolder = displayPlayers:FindFirstChild(player.Name)
	if not playerDisplayFolder then
		return
	end

	local cooldownsFolder = playerDisplayFolder:FindFirstChild("cooldowns")
	if cooldownsFolder and cooldownsFolder:FindFirstChild("sonicExeInvisibilityCooldown") then
		return
	end

	if not character:HasTag("canIndicate") then
		character:AddTag("canIndicate")
	end

	character:AddTag("invisible")
	setCharacterPartsTransparency(character, 0.999, nil)

	local invisibilityTimer = Instance.new("IntValue")
	invisibilityTimer.Name = "invisibilityTimer"
	invisibilityTimer.Value = 20
	invisibilityTimer.Parent = playerDisplayFolder

	local timerCoroutine
	timerCoroutine = task.spawn(function()
		while invisibilityTimer.Value > 0 do
			task.wait(1)

			local currentTaskInfo = activeInvisibilityTasks[player.UserId]
			if not invisibilityTimer.Parent or not currentTaskInfo or currentTaskInfo.taskCoroutine ~= timerCoroutine then
				return
			end

			invisibilityTimer.Value = invisibilityTimer.Value - 1
		end

		local currentTaskInfo = activeInvisibilityTasks[player.UserId]
		if currentTaskInfo and currentTaskInfo.taskCoroutine == timerCoroutine then
			_forcePlayerVisible(player)

			if character:HasTag("canIndicate") then
				character:RemoveTag("canIndicate")
			end

			cooldowns.createCooldown(player, "sonicExeInvisibilityCooldown", cooldownNames[1])
		end
	end)

	activeInvisibilityTasks[player.UserId] = {
		taskCoroutine = timerCoroutine,
		timerInstance = invisibilityTimer
	}
end

function others.visible(player: Player)
	if not player or not player.Parent then
		return
	end

	local character = player.Character
	if not character then
		return
	end

	if not isStudio and not character:HasTag("sonicexe") then
		return
	end

	if not character:HasTag("invisible") then
		return
	end

	_forcePlayerVisible(player)

	if character:HasTag("canIndicate") then
		character:RemoveTag("canIndicate")
	end
	
	character:AddTag("canHit")
	cooldowns.createCooldown(player, "sonicExeInvisibilityCooldown", cooldownNames[1])
	task.delay(1, function()
		character:RemoveTag("canHit")
	end)
end

-- [REEMPLAZA ESTA FUNCIÓN COMPLETA EN OTHERS.LUAU]
function others.teleport(player: Player):()
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, "sonicExeTeleportCooldown") then return end
	
	local character = player.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end

	if not isStudio and not character:HasTag("sonicexe") then return end
	if character:HasTag("invisible") then return end

	-- Obtener supervivientes válidos
	local validTargets = {}
	for _, survivor in ipairs(CollectionService:GetTagged("alive")) do
		if survivor ~= character and survivor:FindFirstChild("HumanoidRootPart") and not survivor:HasTag("dead") then
			table.insert(validTargets, survivor)
		end
	end

	if #validTargets > 0 then
		cooldowns.createCooldown(player, "sonicExeTeleportCooldown", 34)
		cooldowns.forceEndCooldown(player, "sonicExeSpindashCooldown")
		
		replication.handleReplication(nil, "godsTrickeryEffect")

		local playerGui = player:FindFirstChild("PlayerGui")
		local prevWalk = 16
		local prevRun = 45
		if playerGui and playerGui:FindFirstChild("stats") then
			prevWalk = playerGui.stats:GetAttribute("walkingSpeed") or 16
			prevRun = playerGui.stats:GetAttribute("runningSpeed") or 45
			guiModule.changePlayerStats(player, {walkingSpeed = 0, runningSpeed = 0})
		end

		-- Desvanecimiento progresivo de 1.6 segundos
		local fadeThread
		fadeThread = task.spawn(function()
			for i = 1, 16 do 
				if not character or not character.Parent then break end
				local alpha = i / 16
				setCharacterPartsTransparency(character, alpha * 0.999, nil)
				task.wait(0.1)
			end
		end)

		-- Retraso del susto (1.8 segundos) y Teletransporte
		task.delay(1.8, function()
			if fadeThread then
				task.cancel(fadeThread)
			end

			guiModule.changePlayerStats(player, {walkingSpeed = prevWalk, runningSpeed = prevRun})

			local target = validTargets[math.random(1, #validTargets)]
			if target and target.Parent then
				local targetHrp = target:FindFirstChild("HumanoidRootPart")
				if targetHrp and character and character.Parent then
					-- Calcular 5 studs a la espalda
					local behindCFrame = targetHrp.CFrame * CFrame.new(0, 0, 4.5)
					local teleportCFrame = CFrame.lookAt(behindCFrame.Position, targetHrp.Position)
					
					-- Mover al EXE
					character:PivotTo(teleportCFrame)
					-- [AC-V1] Gracia para el guardián de movimiento (teleport legítimo del exe).
					do local g = character; if g then g:AddTag("acTpGrace"); task.delay(2.5, function() if g and g.Parent then g:RemoveTag("acTpGrace") end end) end end
					
					-- Hacerlo 100% visible de golpe
					setCharacterPartsTransparency(character, 0, nil)
					
					-- [NUEVO] Crear el sonido de aparición localizado en el Torso del EXE
					local torsoPart = character:FindFirstChild("torso") and character.torso:FindFirstChild("torso") 
						or character:FindFirstChild("Torso") 
						or character.PrimaryPart
						
					if torsoPart then
						local arrivalSound = Instance.new("Sound")
						arrivalSound.Name = "TrickeryArrival"
						arrivalSound.SoundId = "rbxassetid://96576003503177" -- Tu nuevo sonido
						arrivalSound.Volume = 3
						arrivalSound.RollOffMinDistance = 15
						arrivalSound.RollOffMaxDistance = 150 -- Los supervivientes lejanos no lo escucharán, solo los cercanos
						arrivalSound.RollOffMode = Enum.RollOffMode.Linear
						
						-- Enlazar con el SoundGroup de efectos para que respete el volumen del menú
						local sfxGroup = SoundService:FindFirstChild("soundEffects")
						if sfxGroup then
							arrivalSound.SoundGroup = sfxGroup
						end
						
						arrivalSound.Parent = torsoPart
						arrivalSound:Play()
						Debris:AddItem(arrivalSound, 4.5) -- Autolimpieza
					end
				end
			else
				setCharacterPartsTransparency(character, 0, nil)
			end
		end)
		return
	end
	
	cooldowns.createCooldown(player, "sonicExeTeleportCooldown", 5)
end


function others.removeTeleport(player: Player, instanceToRemove: any): ()
	-- Vacía por seguridad
end

function others.block(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local character: any = player.Character
	if not character then
		return
	end

	-- [SEGURIDAD FIX-3b] Solo knuckles/kolossos bloquean. Antes: si no eras
	-- ninguno, cooldownName quedaba nil y el assert de isOnCooldown reventaba
	-- con error por cada intento (spam de errores al log).
	if not isStudio and not (character:HasTag("knuckles") or character:HasTag("kolossos")) then
		return
	end

	local cooldownName, cooldownIndex, blockDurationS = nil, nil, 1.5

	if character:HasTag("kolossos") then
		cooldownName = "kolossosBlockCooldown"
		cooldownIndex = 2
	elseif character:HasTag("knuckles") then
		cooldownName = "knucklesBlockCooldown"
		cooldownIndex = 1
	end

	-- [SEGURIDAD FIX-3b] Doble seguro: nunca pasar un nil a isOnCooldown.
	if not cooldownName then return end
	
	if cooldowns.isOnCooldown(player, cooldownName) then
		return
	end

	if not character:HasTag("blocking") then
		character:AddTag("blocking")
	end

	soundEffects.playSound(player, 'blocking')

	task.spawn(function()
		task.wait(blockDurationS)

		local wasIgnored = false 

		if character and character.Parent and character:HasTag("blocking") then
			character:RemoveTag("blocking")
			wasIgnored = true 
		end

		if cooldownName and cooldownIndex then
			local finalDuration = cooldownNames[cooldownIndex]
			
			if character:HasTag("knuckles") and wasIgnored then
				finalDuration = finalDuration / 2 
			end

			cooldowns.createCooldown(player, cooldownName, finalDuration)
		end
	end)
end

function others.grab(player: Player): ()
	if not player or not player.Parent then
		return
	end

	if cooldowns.isOnCooldown(player, "kolossosGrabCooldown") then
		return
	end

	local character: any = player.Character
	if not character then
		return
	end

	if not isStudio then
		if not character:HasTag("exe") or not character:HasTag("kolossos") then
			return
		end
	end

	if not character:HasTag("canGrab") then
		character:AddTag("canGrab")
		character:AddTag("grabCheck")
	end

	task.spawn(function()
		task.wait(1.0)

		if character:HasTag("canGrab") then
			character:RemoveTag("canGrab")
			character:RemoveTag("grabCheck")
		end
		
		player.Character:AddTag("canHit")
		task.delay(1, function()
			player.Character:RemoveTag("canHit")
		end)

		cooldowns.createCooldown(player, "kolossosGrabCooldown", cooldownNames[9])
	end)
end

function others.spindash(player: Player): ()
	if not player or not player.Parent then
		return
	end

	if cooldowns.isOnCooldown(player, "sonicExeSpindashCooldown") then
		return
	end

	local character: Model = player.Character
	if not isStudio then
		if not character:HasTag("exe") or not character:HasTag("sonicexe") then
			return
		end
	end

	if isSpindashing[player] then
		return
	end

	local torso = character:FindFirstChild("torso")
	local spindashModel = torso and torso:FindFirstChild("spindash")
	local spindashHitbox = torso and torso:FindFirstChild("spindashHitbox")
	if not spindashHitbox then
		return
	end

	if spindashModel and spindashModel.Transparency == 1 then
		spindashModel.Transparency = 0
		setCharacterPartsTransparency(character, 1, nil)
	end

	spindashHitbox.CanTouch = true
	isSpindashing[player] = { connection = nil, hitPlayers = {} }
	-- [S64 · GER] Tag SERVIDOR del spindash. La detección de "EXE agresivo" de
	-- Gold Experience Requiem (RequiemSystem / StandShareSystem) y la música de
	-- persecución (beingChased) ya lo listaban, pero nadie lo ponía: el único
	-- rastro del spindash ("spindashBoost") lo crea el cliente y el servidor
	-- nunca lo ve. Sin este tag el spindash era invisible para GER.
	if not character:HasTag("spindash") then
		character:AddTag("spindash")
	end

	local attackerHrp = character:FindFirstChild("HumanoidRootPart")
	if not attackerHrp then
		if isSpindashing[player] and isSpindashing[player].connection then
			isSpindashing[player].connection:Disconnect()
		end

		if spindashModel and spindashModel.Transparency == 0 then
			spindashModel.Transparency = 1
		end

		setCharacterPartsTransparency(character, 0, nil)
		if character:HasTag("spindash") then character:RemoveTag("spindash") end -- [S64 · GER]
		isSpindashing[player] = nil
		return
	end

	local SPINDASH_DAMAGE = 5
	local QUICK_COOLDOWN_DURATION = 0.25

	local StopCoroutine = false
	
	coroutine.wrap(function()
		while task.wait() do 
			if StopCoroutine then
				if isSpindashing[player] and isSpindashing[player].connection then
					isSpindashing[player].connection:Disconnect();
				end
				break
			end
			
			if not isSpindashing[player] then
				StopCoroutine = true
				return
			end
			
			if player.Character:HasTag("stunned") or stun.IsStunned(player) then
				isSpindashing[player].connection:Disconnect()
				
				if spindashModel and spindashModel.Transparency == 0 then
					spindashModel.Transparency = 1
				end

				setCharacterPartsTransparency(character, 0, nil)
				endSonicSpindash(player) 
				cooldowns.createCooldown(player, "sonicExeSpindashCooldown", cooldownNames[9])
				StopCoroutine = true
			end
		end
	end)()
	
	isSpindashing[player].connection = spindashHitbox.Touched:Connect(function(hit)
		if not isSpindashing[player] then
			return
		end

		local hitPartParent = hit.Parent
		if not hitPartParent then
			return
		end

		local targetCharacter = hitPartParent:FindFirstAncestorOfClass("Model")
		if not targetCharacter then
			return
		end

		if targetCharacter == character then
			return
		end

		local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
		if not targetPlayer then
			return
		end

		local targetHrp = targetCharacter:FindFirstChild("HumanoidRootPart")
		if not targetHrp then
			return
		end

		if targetCharacter:HasTag('iframes') or targetCharacter:HasTag("invincibility")
			or targetCharacter:GetAttribute("GERShield") == true then -- [S64 · GER] escudo de Requiem
			return
        end
		
		-- PROTECCIÓN DE EPITAPH (KING CRIMSON)
		if targetCharacter:GetAttribute("EpitaphActive") then
			soundEffects.createSound(player, "miss", { soundId = "rbxassetid://4612375233" }):Play()
			replication.handleReplication(nil, "evadeAnimation", targetCharacter)
			return
		end
        
        if gamemodeValue.Value == "teamVsTeam" then
            if targetCharacter:HasTag('team1') and character:HasTag('team1') then 
                return
            elseif targetCharacter:HasTag('team2') and character:HasTag('team2') then
                return
            end
        end

		local lastHitTime = isSpindashing[player].hitPlayers[targetPlayer]
		if lastHitTime and (tick() - lastHitTime < QUICK_COOLDOWN_DURATION) then
			return
		end
		
		isSpindashing[player].hitPlayers[targetPlayer] = tick()
		
		local canShowBlood = false
		if not isSpindashing[player].bloodTimers then isSpindashing[player].bloodTimers = {} end
		local lastBlood = isSpindashing[player].bloodTimers[targetPlayer]
		
		if not lastBlood or (tick() - lastBlood > 0.4) then
			isSpindashing[player].bloodTimers[targetPlayer] = tick()
			canShowBlood = true
		end
        
		if stun and targetCharacter:HasTag("blocking") and not targetCharacter:HasTag("exe") then
			local isSalleBlock = false
			local failedSalleBlock = false
			local customHammer = targetPlayer and targetPlayer:GetAttribute("CustomHammerName")
			
			if customHammer and string.lower(customHammer) == "salle" then
				local hammerOrientation = targetPlayer:GetAttribute("HammerOrientation") or "Front"
				local dirToAttacker = (attackerHrp.Position - targetHrp.Position).Unit
				local dot = targetHrp.CFrame.LookVector:Dot(dirToAttacker)
				
				if hammerOrientation == "Front" and dot > 0.15 then
					isSalleBlock = true
				elseif hammerOrientation == "Back" and dot < -0.15 then
					isSalleBlock = true
				else
					failedSalleBlock = true
				end
			end

			-- Ejecutar bloqueo
			if not failedSalleBlock then
				targetCharacter:RemoveTag("blocking")
				soundEffects.playSound(targetPlayer, 'blocked')
				soundEffects.playSound(targetPlayer, 'secondaryBlocked')
				
				local survivorToExeDir = (attackerHrp.Position - targetHrp.Position).Unit
				local exeToSurvivorDir = (targetHrp.Position - attackerHrp.Position).Unit
				local survivorKnockbackVec = exeToSurvivorDir * 45
				local exeKnockbackVec = survivorToExeDir * 45
				
				stun.ApplyStun(targetPlayer, 1.5, player, {
					vector = survivorKnockbackVec, duration = 1.5, power = Vector3.new(30000, 0, 30000)
				})
				stun.ApplyStun(player, 2.55, targetPlayer, {
					vector = exeKnockbackVec, duration = 1.5, power = Vector3.new(30000, 0, 30000)
				})
				
				if isSalleBlock then
					targetCharacter:AddTag("blocking") -- Mantener el escudo de Salle
				end
				
				endSonicSpindash(player)
				return
			end
		end

		if targetCharacter:HasTag("exe") then
			return
		end

		local targetPlayerDisplayFolder = displayPlayers:FindFirstChild(targetPlayer.Name)
		if targetPlayerDisplayFolder then
			local healthValue = targetPlayerDisplayFolder:FindFirstChild("health")
			
			local dynamicSpindashDamage = SPINDASH_DAMAGE
			if healthValue then
				local currentHealth = healthValue.Value
				local maxHealth = healthValue:GetAttribute("maxHealth") or 100
				local healthPercent = math.clamp(currentHealth / maxHealth, 0, 1)
				
				dynamicSpindashDamage = math.floor(5 + (10 * healthPercent))
			end

			local remainingAttackDamage = dynamicSpindashDamage
			
			-- [S71 · ORDEN DEFENSIVO] ESCUDO -> EVASIÓN -> vida temporal -> vida: el escudo absorbe primero el
			-- spindash; la evasión solo esquiva lo que el escudo no cubrió (antes se pagaba primero).
			local sallyShieldHealthObj = targetPlayerDisplayFolder:FindFirstChild("shieldHealth")
			if sallyShieldHealthObj then
				if sallyShieldHealthObj.Value > 0 then
					if remainingAttackDamage >= sallyShieldHealthObj.Value then
						sallyShieldHealthObj.Value = 0
					else
						sallyShieldHealthObj.Value = sallyShieldHealthObj.Value - remainingAttackDamage
					end

					remainingAttackDamage = 0
				end

				if sallyShieldHealthObj.Value <= 0 then
					sallyShieldHealthObj:Destroy()
				end
			end

			if remainingAttackDamage > 0 then
				local evasionMeterObj = targetPlayerDisplayFolder:FindFirstChild("evasionMeter")
				if evasionMeterObj and evasionMeterObj.Value > 0 then
					evasionMeterObj.Value = math.max(0, evasionMeterObj.Value - remainingAttackDamage)
					remainingAttackDamage = 0
					
					soundEffects.createSound(player, "miss", { soundId = "rbxassetid://121381348891986" }):Play()
					replication.handleReplication(nil, "evadeAnimation", targetCharacter) -- [FANTASMA GLOBAL]
				end
				
			end

			if remainingAttackDamage > 0 and healthValue then
				local temporalHealth = healthValue:GetAttribute("temporalHealth")
				if temporalHealth and typeof(temporalHealth) == "number" and temporalHealth > 0 then
					if remainingAttackDamage >= temporalHealth then
						remainingAttackDamage = remainingAttackDamage - temporalHealth
						healthValue:SetAttribute("temporalHealth", 0)
					else
						healthValue:SetAttribute("temporalHealth", temporalHealth - remainingAttackDamage)
						remainingAttackDamage = 0
					end
				end
			end

			replication.handleReplication(targetPlayer, "hitAnimation")

			if remainingAttackDamage > 0 and healthValue then
				replication.handleReplication(targetPlayer, "setHurtFrame")
				if canShowBlood then
					replication.handleReplication(nil, "bloodyHitParticles", targetCharacter)
				end
				
				healthValue.Value = math.max(0, healthValue.Value - remainingAttackDamage)
			end

			local attackerDisplayFolder = displayPlayers:FindFirstChild(player.Name)
			if attackerDisplayFolder then
				local attackerStatsFolder = attackerDisplayFolder:FindFirstChild("stats")
				if attackerStatsFolder then
					local attackerDamageValue = attackerStatsFolder:FindFirstChild("damage")
					if attackerDamageValue then
						attackerDamageValue.Value = attackerDamageValue.Value + dynamicSpindashDamage
					end
				end
			end

		end
	end)
end



local isChoking = {} -- Mantenlo arriba en tu archivo

function others.chargeChoke(player: Player): ()
    if not player or not player.Parent then return end
    if cooldowns.isOnCooldown(player, "sonicExeChargeChokeCooldown") then return end

    local character = player.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not hrp or not humanoid then return end

    cooldowns.createCooldown(player, "sonicExeChargeChokeCooldown", 24)
    character:AddTag("ChargeChokeActive") 
    
    local canceled = false

    task.spawn(function()
        local function playTick()
            if not character.Parent or character:HasTag("stunned") or character:HasTag("dead") or not character:HasTag("ChargeChokeActive") then
                canceled = true
                return
            end
            local tickSound = Instance.new("Sound")
            tickSound.Name = "ChargeChokeTicks"
            tickSound.SoundId = "rbxassetid://102229118319505" -- LOS TICKS
            tickSound.Volume = 2
            tickSound.Parent = hrp
            tickSound:Play()
            Debris:AddItem(tickSound, 1)
            replication.handleReplication(nil, "chargeSmokeEffect", character)
        end

        -- TICK 1 (Inicio)
        playTick()

        -- ESPERA DE 1 SEGUNDO
        local elapsed = 0
        while elapsed < 1 do
            if not character.Parent or character:HasTag("stunned") or character:HasTag("dead") or not character:HasTag("ChargeChokeActive") then
                canceled = true
                break
            end
            task.wait(0.1)
            elapsed += 0.1
        end

        if canceled then others.cancelChargeChoke(player); return end

        -- TICK 2 (A los 1.0s)
        playTick()

        -- ESPERA DE 1.5 SEGUNDOS (Total = 2.5s)
        elapsed = 0
        while elapsed < 1.5 do
            if not character.Parent or character:HasTag("stunned") or character:HasTag("dead") or not character:HasTag("ChargeChokeActive") then
                canceled = true
                break
            end
            task.wait(0.1)
            elapsed += 0.1
        end

        if canceled then others.cancelChargeChoke(player); return end
        
        -- TICK 3 Y VUELO (A los 2.5s)
        playTick()

        -- MÚSICA DE VUELO
        local flightMusic = Instance.new("Sound")
        flightMusic.Name = "ChargeChokeFlightMusic"
        flightMusic.SoundId = "rbxassetid://108264335855923"
        flightMusic.Volume = 2.5
        flightMusic.Parent = hrp
        flightMusic:Play()

        soundEffects.playSound(player, "spindashDrop")

        local hitbox = character:FindFirstChild("torso") and character.torso:FindFirstChild("spindashHitbox") or hrp
        isChoking[player] = { connection = nil, active = false }

        isChoking[player].connection = hitbox.Touched:Connect(function(hit)
            if isChoking[player] and isChoking[player].active then return end
            local targetChar = hit:FindFirstAncestorOfClass("Model")
            
            if targetChar and targetChar ~= character and not targetChar:HasTag("exe") and targetChar:FindFirstChild("Humanoid") then
                
                if targetChar:HasTag("invincibility") or targetChar:HasTag("iframes") or targetChar:GetAttribute("GERShield") == true then return end -- [S64 · GER] escudo de Requiem
                
                if targetChar:GetAttribute("EpitaphActive") then
                    soundEffects.createSound(player, "miss", { soundId = "rbxassetid://4612375233" }):Play()
                    replication.handleReplication(nil, "evadeAnimation", targetChar)
                    return
                end
                
                local targetPlayer = Players:GetPlayerFromCharacter(targetChar)
                if targetPlayer and not targetChar:HasTag("dead") and not targetChar:HasTag("downed") then
                    
                    if targetChar:HasTag("blocking") then
                        targetChar:RemoveTag("blocking")
                        soundEffects.playSound(targetPlayer, 'blocked')
                        soundEffects.playSound(targetPlayer, 'secondaryBlocked')

                        local survivorToExeDir = (hrp.Position - targetChar.PrimaryPart.Position).Unit
                        local exeToSurvivorDir = (targetChar.PrimaryPart.Position - hrp.Position).Unit
                        
                        stun.ApplyStun(targetPlayer, 1.5, player, {
                            vector = survivorToExeDir * -45, 
                            duration = 1.5, 
                            power = Vector3.new(30000, 0, 30000)
                        })
                        stun.ApplyStun(player, 2.85, targetPlayer, {
                            vector = exeToSurvivorDir * -65, 
                            duration = 1.5, 
                            power = Vector3.new(30000, 0, 30000)
                        }, "KnucklesCounter")
                        
                        others.cancelChargeChoke(player)
                        return
                    end
                    
                    -- [S71 · ORDEN DEFENSIVO] El agarre del vuelo respeta las capas defensivas en orden:
                    -- bloqueo manda, luego ESCUDO (se rompe y cierra el vuelo), luego EVASIÓN (coste 45,
                    -- convención de agarres; el vuelo se cierra IGUAL que cuando rompen un escudo), luego
                    -- agarre. Antes la evasión se pagaba primero y el escudo quedaba intacto.
                    isChoking[player].active = true
                    if isChoking[player].connection then isChoking[player].connection:Disconnect() end
                    
                    if character:HasTag("ChargeChokeActive") then character:RemoveTag("ChargeChokeActive") end
                    
                    local attackerDisplay = displayPlayers:FindFirstChild(player.Name)
                    local targetDisplay = displayPlayers:FindFirstChild(targetPlayer.Name)
                    if not attackerDisplay or not targetDisplay then return end

                    local shieldHealth = targetDisplay:FindFirstChild("shieldHealth")
                    if shieldHealth and shieldHealth.Value > 0 then
                        shieldHealth.Value = 0
                        shieldHealth:Destroy()
                        soundEffects.playSound(targetPlayer, "break")
                        cooldowns.createCooldown(player, "sonicExeChargeChokeCooldown", 3)
                        others.cancelChargeChoke(player) 
                        return
                    end

                    local chokeEvasionDisplay = displayPlayers:FindFirstChild(targetPlayer.Name)
                    local chokeEvasionMeter = chokeEvasionDisplay and chokeEvasionDisplay:FindFirstChild("evasionMeter")
                    if chokeEvasionMeter and chokeEvasionMeter.Value > 0 then
                        chokeEvasionMeter.Value = math.max(0, chokeEvasionMeter.Value - 45)
                        local dodgeSound = soundEffects.createSound(player, "miss", { soundId = "rbxassetid://4612375233" })
                        if dodgeSound then dodgeSound:Play() end
                        replication.handleReplication(nil, "evadeAnimation", targetChar)
                        cooldowns.createCooldown(player, "sonicExeChargeChokeCooldown", 3)
                        others.cancelChargeChoke(player)
                        return
                    end
                    
                    local grabbingVal = Instance.new("BoolValue", attackerDisplay); grabbingVal.Name = "grabbing"; grabbingVal.Value = true
                    local grabbedVal = Instance.new("BoolValue", targetDisplay); grabbedVal.Name = "grabbed"; grabbedVal.Value = true
                    
                    character:AddTag("chokeGrabbing")
                    targetChar:AddTag("chokeGrabbed")
                    
                    local targetHum = targetChar:FindFirstChild("Humanoid")
                    if targetHum then targetHum.PlatformStand = true end
                    for name, _ in pairs(R6_STANDARD_PART_NAMES) do
                        local part = targetChar:FindFirstChild(name)
                        if part and part:IsA("BasePart") then part.Massless = true end
                    end
                    
                    hrp.Anchored = true 
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    
                    local torso = character:FindFirstChild("torso")
                    local grabPart = torso and torso:FindFirstChild("grabPart")
                    local targetNeck = targetChar:FindFirstChild("Torso") and targetChar.Torso:FindFirstChild("Neck")
                    if not targetNeck then
                        local folderTorso = targetChar:FindFirstChild("torso")
                        targetNeck = folderTorso and folderTorso:FindFirstChild("neck")
                    end
                    
                    local grabMotor = Instance.new("Motor6D")
                    grabMotor.Name = targetPlayer.Name
                    grabMotor.Part0 = grabPart or hrp
                    grabMotor.Part1 = targetNeck or targetChar.PrimaryPart
                    grabMotor.C0 = grabPart and CFrame.new(0, 0, 0) or CFrame.new(0, -0.5, -2.2) * CFrame.Angles(0, math.rad(180), 0)
                    grabMotor.Parent = grabPart or hrp
                    
                    soundEffects.playSound(player, "hit")
                    
                    task.spawn(function()
                        for i = 1, 5 do
                            if not targetChar or not targetChar.Parent or targetChar:HasTag("dead") or not character.Parent or character:HasTag("dead") or character:HasTag("stunned") then break end
                            
                            local tHealth = targetDisplay:FindFirstChild("health")
                            if tHealth then
                                if tHealth.Value <= 15 then
                                    tHealth.Value = 0 
                                    soundEffects.playSound(player, "hit")
                                    replication.handleReplication(nil, "bloodyHitParticles", targetChar)
                                    break
                                else
                                    tHealth.Value = math.max(0, tHealth.Value - 2)
                                    replication.handleReplication(targetPlayer, "setHurtFrame")
                                    soundEffects.createSound(targetPlayer, "choke", {soundId = "rbxassetid://131293837026312", volume = 1}):Play()
                                end
                            else
                                break
                            end
                            task.wait(1)
                        end
                        
                        if grabbingVal then grabbingVal:Destroy() end
                        if grabbedVal then grabbedVal:Destroy() end
                        if grabMotor then grabMotor:Destroy() end
                        
                        if hrp then hrp.Anchored = false end
                        
                        if character and character.Parent then character:RemoveTag("chokeGrabbing") end
                        if targetChar and targetChar.Parent then
                            targetChar:RemoveTag("chokeGrabbed")
                            local hum = targetChar:FindFirstChild("Humanoid")
                            if hum then hum.PlatformStand = false end
                            for name, _ in pairs(R6_STANDARD_PART_NAMES) do
                                local part = targetChar:FindFirstChild(name)
                                if part and part:IsA("BasePart") then part.Massless = false end
                            end
                        end
                        
                        cooldowns.createCooldown(player, "sonicExeChargeChokeCooldown", 35)
                        others.cancelChargeChoke(player)
                    end)
                end
            end
        end)

        task.delay(7, function()
            if isChoking[player] and not isChoking[player].active then
                others.cancelChargeChoke(player)
            end
        end)
    end)
end

function others.cancelChargeChoke(player: Player): ()
    local character = player.Character
    if character then
        character:RemoveTag("ChargeChokeActive") 
        character:RemoveTag("chokeGrabbing")
        
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.Anchored = false
            local sound1 = hrp:FindFirstChild("ChargeChokeTicks")
            if sound1 then sound1:Destroy() end
            local sound2 = hrp:FindFirstChild("ChargeChokeFlightMusic")
            if sound2 then sound2:Destroy() end
        end
    end
    if isChoking[player] then
        if isChoking[player].connection then isChoking[player].connection:Disconnect() end
        isChoking[player] = nil
    end
    
    cooldowns.createCooldown(player, "sonicExeChargeChokeCooldown", 24)
end



local PathfindingService = game:GetService("PathfindingService")
local stun = require(serverGameFolder:FindFirstChild("stunning"))

function others.decoy(player: Player): ()
	if not player or not player.Parent then return end

	local character: any = player.Character
	if not isStudio then
		if not character:HasTag("exe") or not character:HasTag("sonicexe") then return end
	end
    
	--[DESACTIVA CREAR DECOYS DURANTE LMS TERRIFY MODO]:
	local amysInLmsTrauma = CollectionService:GetTagged("HorrorLMS")
	if #amysInLmsTrauma > 0 then
	   -- Envia una retroalimentación auditiva del porqué en client (Bypass seguro!)
	   soundEffects.playSound(player, "revertedGrapple")
	   return 
	end

	if cooldowns.isOnCooldown(player, "sonicExeDecoyCooldown") then return end

	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end

	if #CollectionService:GetTagged("" .. player.Name .. "'s decoy") >= 1 then return end

	local decoyAsset = serverAssetFolder:FindFirstChild("sonicexeDecoy")
	if decoyAsset then
		local decoyClone = decoyAsset:Clone()
		decoyClone.Name = "" .. player.Name .. "'s decoy"
		decoyClone:AddTag("" .. player.Name .. "'s decoy")
		decoyClone:AddTag("decoy")
		decoyClone:SetAttribute("OwnerUserId", player.UserId) -- [V22] dueño real, para el espejo de vida
		decoyClone:AddTag("exe") 
		
		local animateScript = decoyClone:FindFirstChild("Animate")
		if animateScript then animateScript.Enabled = false end
		
		local spawnCFrame = humanoidRootPart.CFrame
		decoyClone:PivotTo(spawnCFrame + Vector3.new(0, 2, 0))

		-- [V22] VIDA ESPEJO (1/2): si al EXE dueño ya no le queda barra, el clon no se
		-- genera (sería un cadáver congelado). Se referencia SU barra real de vida.
		local ownerDisplay = displayPlayers:FindFirstChild(player.Name)
		local ownerHealthRef = ownerDisplay and ownerDisplay:FindFirstChild("health") or nil
		if ownerHealthRef and ownerHealthRef.Value <= 0 then
			decoyClone:Destroy()
			cooldowns.createCooldown(player, "sonicExeDecoyCooldown", 25)
			return
		end

		decoyClone.Parent = workspace
		
		-- [FIX FLUIDEZ] Forzar al Servidor a ser el dueño absoluto de las físicas del clon.
		for _, part in ipairs(decoyClone:GetDescendants()) do
			if part:IsA("BasePart") then
				local canSet, _ = part:CanSetNetworkOwnership()
				if canSet then
					part:SetNetworkOwner(nil)
				end
			end
		end
		
		--[CLON V26: CEREBRO RECONSTRUIDO] ==========================================
		-- La IA completa del clon vive ahora en su propio modulo:
		-- Server/game/abilities/decoyAI.luau (reconstruccion total pedida por la
		-- duena). Fixes de raiz respecto al V25:
		--  * TRUCO DE DIOS ya no elimina al clon: el lookAt del reposicionamiento
		--    apuntaba a su propio punto (raycast vertical) -> CFrame NaN -> muerte
		--    instantanea. Ahora valida suelo, mira hacia la pista y verifica el
		--    aterrizaje (red de emergencia junto al dueno si se cayera).
		--  * TRAMPOLINES: nunca mas vueltas ni spam de saltos: en el aire cero
		--    input, salto solo en el suelo, y si el TARGET vuela se coloca bajo su
		--    punto de aterrizaje para recibirlo con melee/spindash al caer.
		--  * SPINDASH confiable + FIX de stunning.ApplyStun (antes era un global
		--    inexistente: los golpes del clon nunca aturdieron de verdad).
		--  * Se conserva lo probado: sentidos+memoria+rutas (V23), emboscada
		--    invisible, escaleras (V25), CC congelado (V25), sangre prestada V24
		--    (stunning.luau, intacta), bloqueo con contraataque (V22), retirada,
		--    esquiva y muerte ligera (V22).
		local decoyHum = decoyClone:FindFirstChildOfClass("Humanoid")
		local decoyRoot = decoyClone:FindFirstChild("HumanoidRootPart")
		
		if decoyHum and decoyRoot then
			decoyHum.WalkSpeed = 45
			decoyHum.JumpPower = 60
			-- [V24 SANGRE PRESTADA]: cuerpo propio = 35% de la barra maxima del
			-- dueno (297 de 850). El espejo 1:1 vive en stunning.luau.
			decoyHum.BreakJointsOnDeath = false -- [V22 FIX LAG] muerte en 1 sola pieza
			local decoyPoolMax = 297
			if ownerHealthRef then
				decoyPoolMax = math.floor((ownerHealthRef:GetAttribute("maxHealth") or 850) * 0.35)
			end
			decoyHum.MaxHealth = decoyPoolMax
			decoyHum.Health = decoyPoolMax
			decoyClone:SetAttribute("DecoyPoolMax", decoyPoolMax)
			
			decoyHum:SetStateEnabled(Enum.HumanoidStateType.Climbing, true)
			decoyHum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
			decoyHum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
			
			if decoyAI then
				decoyAI.run(decoyClone, player, ownerHealthRef)
			else
				warn("[CLON V26] Falta Server/game/abilities/decoyAI.luau: instalalo del ZIP o el clon nacera sin cerebro")
			end
		end
		
		local createdSound = soundEffects.createSound(decoyClone, "teleport", {soundId = "rbxassetid://95274448927304", playing = true, volume = 2.5})
		Debris:AddItem(createdSound, 2)
	end
end

function others.fly(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local character: any = player.Character
	if not isStudio then
		if not character:HasTag("exe") then
			return
		end

		if not character:HasTag("tailsdoll") then
			return
		end
	end
	
	if cooldowns.isOnCooldown(player, "tailsdollFlyCooldown") then
		return
	end

	if not character:HasTag("flying") then
		character:AddTag("flying")
	end
	
	-- [DOLL-FLY IFRAME] 1.5 s de anti-toque al despegar (pedido de la dueña):
	-- nadie puede cortarle el arranque con un stun en el primer segundo (se
	-- perdería el vuelo entero + su cooldown). Reusa la ventana "de pie" del
	-- iframe: solo Amy Frontier o Specter la atraviesan (contrajuego intacto).
	stun.GrantTakeoffIframe(character, 1.5)
	
	soundEffects.playSound(player, "startFlying")
	soundEffects.playSound(player, "fly")

	task.spawn(function()
		task.wait(7) -- [DOLL-V2.1] duración del vuelo: 5 s -> 7 s (buff de la dueña)

		if character and character.Parent then
			character:RemoveTag("flying")
		end
		
		soundEffects.stopSound(player, "fly")
	end)
end

function others.slash(player: Player): ()
	if not player or not player.Parent then
		return
    end
    
	local character: any = player.Character
	if not character then
		return
    end
    
	if not isStudio then
		if not character:HasTag("exe") or not character:HasTag("tailsdoll") then
			return
		end
    end

	if not character:HasTag("canHit") then
		character:AddTag("slashing")
		character:AddTag("canHit")

		local displayer = displayPlayers:FindFirstChild(player.Name)
		if displayer then
			task.spawn(function()
                while character:HasTag("slashing") do
                    local isInGame = not isStudio and character:HasTag("in-game") or true
					if character:HasTag("dead")
						or displayer:GetAttribute("isDead") == true
						or character:HasTag("downed")
						or displayer:GetAttribute("isDowned") == true
                        or not isInGame
                    then
                        if character:HasTag("slashBleedout") then
                            local slashBleedoutValue = displayer:FindFirstChild("slashBleedout")
                            if slashBleedoutValue then
                                slashBleedoutValue:Destroy()
                            end

                            character:RemoveTag("slashing")
                            character:RemoveTag("slashBleedout")
                            character:RemoveTag("canHit")
                        end
						break
					end

					task.wait(0.1)
				end
				
				-- endlag
				character:AddTag("canHit")
				task.delay(1, function()
					character:RemoveTag("canHit")
				end)
			end)
		end
	end
end

function others.indicate(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local character: any = player.Character
	if not isStudio then
		if not character:HasTag("exe") then
			return
		end

		if character:HasTag("sonicexe") then
			return
		end

		if character:HasTag("canIndicate") then
			return
		end
	end
	
	local characterName
	if character:HasTag("kolossos") then
		characterName = "kolossos"
	else
		characterName = "tailsdoll"
	end
	
	if cooldowns.isOnCooldown(player, "" .. characterName .. "IndicatorCooldown") then
		return
	end

	if not character:HasTag("canIndicate") then
		character:AddTag("canIndicate")

		task.wait(9)

		if character and character.Parent then
			character:RemoveTag("canIndicate") 

			cooldowns.createCooldown(player, "" .. characterName .. "IndicatorCooldown", cooldownNames[8])
		end
	end
end

-- [TD-TORTURA MENTAL] =========================================================
-- HABILIDAD CUSTOM 1 DEL TAILS DOLL (ocupa el slot de la risa, tecla Q).
-- Pedido de la dueña: el doll arrastra a los supervivientes cercanos a una
-- dimensión subconsciente con 2 facetas:
--   * VISTA DE LOS NO AFECTADOS: el doll y los arrastrados se quedan QUIETOS
--     en el mismo sitio (estatuas congeladas con aura roja). Sus barras de
--     vida NO se mueven durante el efecto.
--   * VISTA DE LOS ARRASTRADOS (y el doll): pelean en una sala negra con
--     luces rojas lejos del mapa. No ven a los demás supervivientes; solo
--     ven las barras de los que están ahí dentro (billboards rojos).
-- El daño dentro va a la VIDA SOMBRA (Server/game/tortureState.luau) y solo
-- se refleja en la realidad al terminar el efecto — o ANTES si la vida
-- sombra de alguien llega a 0: ese vuelve a su sitio y queda incapacitado
-- al instante (flujo downed estándar del juego).
-- Anti-abuso: 1 sesión activa por doll (aguanta NoCd), radio 30 studs, si
-- no hay presas en el área NO se gasta el cooldown.
-- ==============================================================================
local TORTURE_RADIUS = 30 -- radio (studs, plano XZ) para arrastrar supervivientes
local TORTURE_DURATION = 12 -- segundos que dura el subconsciente
local TORTURE_ARENA_CENTER = Vector3.new(0, 2000, 0) -- sala negra (lejos del mapa)
local TORTURE_ARENA_SIZE = 70
local TORTURE_WALL_HEIGHT = 40
local activeTortureSessions: {[number]: any} = {}

local function playTortureSound(rootPart: BasePart, soundId: string, volume: number)
	if not rootPart or not rootPart.Parent then
		return
	end
	local sfx = Instance.new("Sound")
	sfx.SoundId = soundId
	sfx.Volume = volume
	local sfxGroup = SoundService:FindFirstChild("soundEffects")
	if sfxGroup then
		sfx.SoundGroup = sfxGroup
	end
	sfx.Parent = rootPart
	sfx:Play()
	Debris:AddItem(sfx, 5)
end

local function buildTortureArena(arenaCenter: Vector3): Model
	local arena = Instance.new("Model")
	arena.Name = "TailsDollTortureDimension"

	local half = TORTURE_ARENA_SIZE / 2

	local floor = Instance.new("Part")
	floor.Name = "floor"
	floor.Size = Vector3.new(TORTURE_ARENA_SIZE, 4, TORTURE_ARENA_SIZE)
	floor.CFrame = CFrame.new(arenaCenter - Vector3.new(0, 2, 0))
	floor.Anchored = true
	floor.Material = Enum.Material.Slate
	floor.Color = Color3.fromRGB(18, 4, 6)
	floor.Parent = arena

	local ring = Instance.new("Part")
	ring.Name = "ring"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.4, 26, 26)
	ring.CFrame = CFrame.new(arenaCenter + Vector3.new(0, 0.25, 0)) * CFrame.Angles(0, 0, math.rad(90))
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.Material = Enum.Material.Neon
	ring.Color = Color3.fromRGB(255, 0, 40)
	ring.Parent = arena

	local wallSpecs = {
		{CFrame.new(arenaCenter + Vector3.new(0, TORTURE_WALL_HEIGHT / 2, half)), Vector3.new(TORTURE_ARENA_SIZE + 4, TORTURE_WALL_HEIGHT, 2)},
		{CFrame.new(arenaCenter + Vector3.new(0, TORTURE_WALL_HEIGHT / 2, -half)), Vector3.new(TORTURE_ARENA_SIZE + 4, TORTURE_WALL_HEIGHT, 2)},
		{CFrame.new(arenaCenter + Vector3.new(half, TORTURE_WALL_HEIGHT / 2, 0)), Vector3.new(2, TORTURE_WALL_HEIGHT, TORTURE_ARENA_SIZE + 4)},
		{CFrame.new(arenaCenter + Vector3.new(-half, TORTURE_WALL_HEIGHT / 2, 0)), Vector3.new(2, TORTURE_WALL_HEIGHT, TORTURE_ARENA_SIZE + 4)},
	}
	for index, spec in ipairs(wallSpecs) do
		local wall = Instance.new("Part")
		wall.Name = "wall" .. index
		wall.CFrame = spec[1]
		wall.Size = spec[2]
		wall.Anchored = true
		wall.Material = Enum.Material.SmoothPlastic
		wall.Color = Color3.fromRGB(8, 2, 4)
		wall.Transparency = 0.1
		wall.Parent = arena
	end

	local ceiling = Instance.new("Part")
	ceiling.Name = "ceiling"
	ceiling.Size = Vector3.new(TORTURE_ARENA_SIZE + 4, 2, TORTURE_ARENA_SIZE + 4)
	ceiling.CFrame = CFrame.new(arenaCenter + Vector3.new(0, TORTURE_WALL_HEIGHT, 0))
	ceiling.Anchored = true
	ceiling.Material = Enum.Material.SmoothPlastic
	ceiling.Color = Color3.fromRGB(8, 2, 4)
	ceiling.Transparency = 0.1
	ceiling.Parent = arena

	local glow = Instance.new("Part")
	glow.Name = "glow"
	glow.Size = Vector3.new(2, 0.4, 2)
	glow.CFrame = CFrame.new(arenaCenter + Vector3.new(0, 7, 0))
	glow.Anchored = true
	glow.CanCollide = false
	glow.CanQuery = false
	glow.Material = Enum.Material.Neon
	glow.Color = Color3.fromRGB(255, 20, 40)
	glow.Parent = arena

	local glowLight = Instance.new("PointLight")
	glowLight.Color = Color3.fromRGB(255, 40, 60)
	glowLight.Brightness = 1.6
	glowLight.Range = 70
	glowLight.Parent = glow

	local dust = Instance.new("ParticleEmitter")
	dust.Texture = "rbxassetid://243098098"
	dust.Color = ColorSequence.new(Color3.fromRGB(255, 0, 50))
	dust.Size = NumberSequence.new(0.6, 0)
	dust.Rate = 10
	dust.Lifetime = NumberRange.new(2, 4)
	dust.Speed = NumberRange.new(1, 3)
	dust.Parent = floor

	arena.Parent = workspace
	-- [TD-TORTURA FIX V1.1] red de seguridad MUDA (solo geometría). Antes
	-- era +10 y era la ÚNICA limpieza que llegaba a correr: borraba el
	-- suelo con la gente DENTRO y por eso caían desde arriba del mapa.
	-- Ahora el cierre real (timer de 12s + red inteligente de +22s)
	-- siempre va primero; esta red solo evita que la arena quede
	-- flotando en el mapa si absolutamente todo lo demás muriera.
	Debris:AddItem(arena, TORTURE_DURATION + 45)
	return arena
end

-- Barra de vida flotante de la dimensión: solo la ven los que están dentro
-- (MaxDistance) — es la barra del subconsciente que pediste.
local function buildDimensionBar(character: Model, labelText: string, isDoll: boolean)
	local adornee = character:FindFirstChild("Head")
	if not (adornee and adornee:IsA("BasePart")) then
		adornee = character:FindFirstChild("head")
	end
	if not (adornee and adornee:IsA("BasePart")) then
		adornee = character:FindFirstChild("HumanoidRootPart")
	end
	if not (adornee and adornee:IsA("BasePart")) then
		return function() end
	end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "TortureMentalBar"
	billboard.Size = UDim2.new(0, 200, 0, 44)
	billboard.StudsOffset = Vector3.new(0, 3.2, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 110
	billboard.Adornee = adornee
	billboard.Parent = adornee
	-- [TD-TORTURA FIX V1.1] red anti-fuga: si el cierre de sesión fallara
	-- del todo, la barra roja no le queda pegada al jugador para siempre.
	Debris:AddItem(billboard, TORTURE_DURATION + 60)

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, 0, 0.45, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextScaled = true
	nameLabel.TextColor3 = isDoll and Color3.fromRGB(255, 40, 40) or Color3.fromRGB(235, 235, 235)
	nameLabel.TextStrokeTransparency = 0.2
	nameLabel.Text = labelText
	nameLabel.Parent = billboard

	local barBack = Instance.new("Frame")
	barBack.AnchorPoint = Vector2.new(0.5, 1)
	barBack.Position = UDim2.new(0.5, 0, 1, -2)
	barBack.Size = UDim2.new(0.9, 0, 0.38, 0)
	barBack.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	barBack.BorderSizePixel = 0
	barBack.Parent = billboard

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.new(1, 0, 1, 0)
	barFill.BackgroundColor3 = isDoll and Color3.fromRGB(255, 0, 40) or Color3.fromRGB(90, 255, 120)
	barFill.BorderSizePixel = 0
	barFill.Parent = barBack

	return function(shadow: any)
		if not billboard.Parent or not shadow then
			return
		end
		local maxValue = shadow.maxHealth or 100
		local pct = maxValue > 0 and math.clamp(shadow.health / maxValue, 0, 1) or 0
		barFill.Size = UDim2.new(pct, 0, 1, 0)
	end
end

-- Estatua congelada: lo que ven los NO afectados (patrón del decoy del
-- KingCrimson, pero congelada en la pose exacta del momento del casteo).
local function makeTortureStatue(character: Model, playerName: string): Model?
	if not character or not character.Parent then
		return nil
	end
	character.Archivable = true
	local statue = character:Clone()
	character.Archivable = false
	if not statue then
		return nil
	end
	statue.Name = playerName .. "_TortureStatue"
	for _, tag in ipairs(statue:GetTags()) do
		statue:RemoveTag(tag)
	end
	for _, descendant in ipairs(statue:GetDescendants()) do
		if descendant:IsA("Script") or descendant:IsA("LocalScript") then
			descendant:Destroy()
		elseif descendant:IsA("JointInstance") or descendant:IsA("WeldConstraint") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			local lowerName = string.lower(descendant.Name)
			if string.find(lowerName, "hitbox") or string.find(lowerName, "collision") or lowerName == "main" or lowerName == "pad" then
				descendant:Destroy()
			else
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanQuery = false
				descendant.CanTouch = false
			end
		end
	end
	local highlight = Instance.new("Highlight")
	highlight.FillColor = Color3.fromRGB(120, 0, 0)
	highlight.OutlineColor = Color3.fromRGB(255, 0, 40)
	highlight.FillTransparency = 0.65
	highlight.OutlineTransparency = 0.15
	highlight.Parent = statue
	statue.Parent = workspace
	-- [TD-TORTURA FIX V1.1] red anti-fuga: la copia congelada se
	-- autodestruye pase lo que pase — antes, si el cierre fallaba, la
	-- copia quedaba congelada en el mapa PARA SIEMPRE ("eliminar las
	-- copias" garantizado incluso en el peor caso).
	Debris:AddItem(statue, TORTURE_DURATION + 30)
	return statue
end

-- Saca a un participante del subconsciente:
--   "downed" -> reflejó incapacidad ya (vida real a 0, el downed estándar actúa)
--   "sync"   -> fin del efecto: su vida real pasa a ser la vida sombra
--   "lost"   -> su personaje se fue (murió/round): solo limpieza
local function tortureRemoveParticipant(session: any, entry: any, mode: string)
	local participant: Player = entry.player
	tortureState.unregisterShadow(participant)
	if entry.charConn then
		entry.charConn:Disconnect()
		entry.charConn = nil
	end
	if entry.statue and entry.statue.Parent then
		entry.statue:Destroy()
	end
	local character = participant.Character
	-- [TD-TORTURA FIX V1.1] la barra flotante roja del subconsciente vive
	-- pegada a la cabeza del personaje y NADIE la quitaba al salir: la
	-- víctima volvía al mundo real con la barra de la dimensión aún encima
	-- y esa era la única barra que se veía (la real no "volvía"). Se
	-- destruye aquí para que la barra del mapa sea la única visible.
	if character then
		for _, descendant in ipairs(character:GetDescendants()) do
			if descendant:IsA("BillboardGui") and descendant.Name == "TortureMentalBar" then
				descendant:Destroy()
			end
		end
	end
	if character and character.Parent and mode ~= "lost" then
		character:PivotTo(entry.returnCFrame + Vector3.new(0, 3, 0))
		-- [AC-V1] Gracia para el guardián de movimiento (retorno de la dimensión de tortura).
		do local g = character; if g then g:AddTag("acTpGrace"); task.delay(2.5, function() if g and g.Parent then g:RemoveTag("acTpGrace") end end) end end
	end
	if mode == "downed" then
		local displayer = displayPlayers:FindFirstChild(participant.Name)
		local healthValue = displayer and displayer:FindFirstChild("health")
		if healthValue then
			healthValue.Value = 0
		end
	elseif mode == "sync" then
		local displayer = displayPlayers:FindFirstChild(participant.Name)
		local healthValue = displayer and displayer:FindFirstChild("health")
		if healthValue and healthValue.Value > 0 then
			healthValue.Value = math.max(1, entry.shadow.health)
		end
	end
	session.participants[participant.UserId] = nil
end

local function tortureEndSession(session: any)
	if session.ended then
		return
	end
	session.ended = true
	if session.fallbackTimer then
		-- [TD-TORTURA FIX V1.1] BUG CRÍTICO (el que hacía caer a todos
		-- desde arriba del mapa): cuando esta función la dispara el propio
		-- timer de 12s, el hilo que la está ejecutando ES el mismo
		-- session.fallbackTimer, y task.cancel(hilo en ejecución) explota
		-- con "cannot cancel current thread" — el cierre moría ANTES de
		-- devolver a nadie, las copias quedaban, la barra y la vida no se
		-- sincronizaban y a los 22s el Debris borraba el suelo de la arena
		-- con la gente dentro. Mismo guard que usa la invisibilidad (L171).
		local timerThread = session.fallbackTimer
		session.fallbackTimer = nil
		if timerThread ~= coroutine.running() then
			task.cancel(timerThread)
		end
	end
	for _, entry in pairs(session.participants) do
		-- [TD-TORTURA FIX V1.1] pcall: si un participante estuviera roto no
		-- puede arrastrar a los demás — nadie se queda varado en la
		-- dimensión (el exe nunca se deja de mover).
		local ok, err = pcall(tortureRemoveParticipant, session, entry, "sync")
		if not ok then
			warn("[Tortura Mental] fallo devolviendo a un participante: " .. tostring(err))
		end
	end
	if session.arena and session.arena.Parent then
		session.arena:Destroy()
	end
	local dollCharacter = session.doll and session.doll.Character
	local dollRoot = dollCharacter and dollCharacter:FindFirstChild("HumanoidRootPart")
	if dollRoot and dollRoot:IsA("BasePart") then
		playTortureSound(dollRoot, "rbxassetid://110793499789230", 2.5)
	end
	if session.doll and session.doll.Parent then
		cooldowns.createCooldown(session.doll, "tailsdollTortureCooldown", cooldownNames[12])
	end
	if activeTortureSessions[session.dollUserId] == session then
		activeTortureSessions[session.dollUserId] = nil
	end
end

function others.torture(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local character: Model = player.Character
	if not character then
		return
	end

	if not isStudio then
		if not character:HasTag("exe") or not character:HasTag("tailsdoll") then
			return
		end

		if not character:HasTag("in-game") then
			return
		end
	end

	-- Anti-spam: 1 sesión viva por doll (independiente del cooldown)
	if activeTortureSessions[player.UserId] then
		return
	end

	if character:HasTag("downed") or character:HasTag("dead") then
		return
	end

	-- El doll no puede castear desde dentro del subconsciente de otro doll
	if tortureState.hasShadow(player) then
		return
	end

	local displayer = displayPlayers:FindFirstChild(player.Name)
	if not displayer then
		return
	end

	local playerCooldowns = displayer:FindFirstChild("cooldowns")
	if playerCooldowns and playerCooldowns:FindFirstChild("tailsdollTortureCooldown") then
		return
	end

	local dollRoot = character:FindFirstChild("HumanoidRootPart")
	if not dollRoot or not dollRoot:IsA("BasePart") then
		return
	end

	-- Recolectar supervivientes en el área de efecto
	local victims = {}
	for _, scanPlayer in ipairs(Players:GetPlayers()) do
		if scanPlayer ~= player then
			local scanCharacter = scanPlayer.Character
			local scanRoot = scanCharacter and scanCharacter:FindFirstChild("HumanoidRootPart")
			if scanRoot and scanRoot:IsA("BasePart")
				and not scanCharacter:HasTag("exe")
				and not scanCharacter:HasTag("downed")
				and not scanCharacter:HasTag("dead")
				and not tortureState.hasShadow(scanPlayer) then

				local scanDisplayer = displayPlayers:FindFirstChild(scanPlayer.Name)
				local healthValue = scanDisplayer and scanDisplayer:FindFirstChild("health")
				local scanHumanoid = scanCharacter:FindFirstChildOfClass("Humanoid")
				if healthValue and healthValue.Value > 0 and scanHumanoid and scanHumanoid.Health > 0 then
					local flatOffset = (scanRoot.Position - dollRoot.Position) * Vector3.new(1, 0, 1)
					if flatOffset.Magnitude <= TORTURE_RADIUS then
						table.insert(victims, scanPlayer)
					end
				end
			end
		end
	end

	if #victims == 0 then
		return -- sin presas en el área: no se gasta el cooldown
	end

	-- Si otro doll tiene sesión activa, desplazar la arena para no pisarse
	local arenaOffsetX = 0
	for _ in pairs(activeTortureSessions) do
		arenaOffsetX += 250
	end
	local arenaCenter = TORTURE_ARENA_CENTER + Vector3.new(arenaOffsetX, 0, 0)
	local arena = buildTortureArena(arenaCenter)

	local session = {
		doll = player,
		dollUserId = player.UserId,
		participants = {},
		arena = arena,
		ended = false,
		fallbackTimer = nil,
	}

	local function addParticipant(participant: Player, isDoll: boolean, slotCFrame: CFrame): boolean
		local participantCharacter = participant.Character
		if not participantCharacter or not participantCharacter.Parent then
			return false
		end
		local participantRoot = participantCharacter:FindFirstChild("HumanoidRootPart")
		if not participantRoot or not participantRoot:IsA("BasePart") then
			return false
		end
		local participantDisplayer = displayPlayers:FindFirstChild(participant.Name)
		if not participantDisplayer then
			return false
		end
		local participantHealth = participantDisplayer:FindFirstChild("health")
		if not participantHealth then
			return false
		end

		local statue = makeTortureStatue(participantCharacter, participant.Name)
		if not statue then
			return false
		end

		local returnCFrame = participantRoot.CFrame
		local evasionObj = participantDisplayer:FindFirstChild("evasionMeter")
		local shieldObj = participantDisplayer:FindFirstChild("shieldHealth")
		local shadow = {
			health = participantHealth.Value,
			maxHealth = participantHealth:GetAttribute("maxHealth") or 100,
			evasion = (evasionObj and evasionObj.Value) or 0,
			shield = (shieldObj and shieldObj.Value) or 0,
			temporal = participantHealth:GetAttribute("temporalHealth") or 0,
		}

		participantCharacter:PivotTo(slotCFrame)
		-- [AC-V1] Gracia para el guardián de movimiento (entrada a la dimensión de tortura).
		do local g = participantCharacter; if g then g:AddTag("acTpGrace"); task.delay(2.5, function() if g and g.Parent then g:RemoveTag("acTpGrace") end end) end end
		shadow.updateBar = buildDimensionBar(participantCharacter, isDoll and "TAILS DOLL" or participant.DisplayName, isDoll)

		local entry = {
			player = participant,
			isDoll = isDoll,
			statue = statue,
			returnCFrame = returnCFrame,
			shadow = shadow,
			charConn = nil,
		}

		-- Reflejo inmediato: su vida sombra llegó a 0 -> vuelve y cae downed YA
		shadow.onDowned = function()
			if session.ended then
				return
			end
			local currentEntry = session.participants[participant.UserId]
			if not currentEntry then
				return
			end
			tortureRemoveParticipant(session, currentEntry, "downed")
			if isDoll then
				-- El doll perdió el duelo mental: la sesión termina entera
				tortureEndSession(session)
			else
				local anySurvivorLeft = false
				for _, otherEntry in pairs(session.participants) do
					if not otherEntry.isDoll then
						anySurvivorLeft = true
						break
					end
				end
				if not anySurvivorLeft then
					tortureEndSession(session)
				end
			end
		end

		entry.charConn = participantCharacter.AncestryChanged:Connect(function()
			if not participantCharacter.Parent and not session.ended then
				local currentEntry = session.participants[participant.UserId]
				if currentEntry then
					tortureRemoveParticipant(session, currentEntry, "lost")
					if isDoll then
						tortureEndSession(session)
					end
				end
			end
		end)

		tortureState.registerShadow(participant, shadow)
		shadow.updateBar(shadow)
		session.participants[participant.UserId] = entry
		return true
	end

	local center = arenaCenter + Vector3.new(0, 5, 0)
	local dollSlot = CFrame.lookAt(center + Vector3.new(0, 0, -TORTURE_ARENA_SIZE * 0.25), center)
	if not addParticipant(player, true, dollSlot) then
		arena:Destroy()
		return
	end

	for index, victim in ipairs(victims) do
		local angle = (index / #victims) * math.pi * 2
		local slotPosition = center + Vector3.new(math.sin(angle) * 14, 0, math.cos(angle) * 14)
		addParticipant(victim, false, CFrame.lookAt(slotPosition, center + Vector3.new(0, 0, -TORTURE_ARENA_SIZE * 0.25)))
	end

	-- Si al final ninguna presa entró (raro), cerrar de inmediato
	local anySurvivor = false
	for _, entry in pairs(session.participants) do
		if not entry.isDoll then
			anySurvivor = true
			break
		end
	end
	if not anySurvivor then
		tortureEndSession(session)
		return
	end

	-- Sonido de invocación en la estatua del doll (los de afuera lo oyen)
	local dollEntry = session.participants[player.UserId]
	local dollStatue = dollEntry and dollEntry.statue
	local statueRoot = dollStatue and dollStatue:FindFirstChild("HumanoidRootPart")
	if statueRoot and statueRoot:IsA("BasePart") then
		playTortureSound(statueRoot, "rbxassetid://122243052057357", 3)
	end

	activeTortureSessions[player.UserId] = session
	session.fallbackTimer = task.delay(TORTURE_DURATION, function()
		tortureEndSession(session)
	end)

	-- [TD-TORTURA FIX V1.1] RED DE SEGURIDAD INTELIGENTE: si el timer de
	-- 12s muriera por cualquier motivo, 10s después de su hora prevista
	-- esta red CIERRA LA SESIÓN DE VERDAD (todos vuelven a su sitio,
	-- copias y barras fuera, vida sincronizada) en vez de dejar que el
	-- Debris borre el suelo de la arena debajo de ellos y caigan desde
	-- arriba del mapa. Nunca más gente suspendida en Y=2000.
	task.delay(TORTURE_DURATION + 10, function()
		if not session.ended then
			tortureEndSession(session)
		end
		if arena.Parent then
			arena:Destroy()
		end
	end)
end

Players.PlayerRemoving:Connect(function(leavingPlayer: Player)
	for _, session in pairs(activeTortureSessions) do
		if not session.ended then
			local entry = session.participants[leavingPlayer.UserId]
			if entry then
				tortureRemoveParticipant(session, entry, "lost")
				if entry.isDoll then
					tortureEndSession(session)
				end
			elseif leavingPlayer == session.doll then
				tortureEndSession(session)
			end
		end
	end
end)

-- [TD-V1] ============================================================
-- TRAMPA FANTASMA DEL TAILS DOLL (rediseño pedido por la dueña)
--  * La posición la decide el SERVIDOR (raycast bajo el Tails Doll).
--    La posición que envíe el cliente se IGNORA (fix exploit distancia).
--  * Nace INVISIBLE para todos; se materializa (cuerpo + círculo rojo)
--    cuando el primer superviviente entra al rango de efecto.
--  * Daño por proximidad (ya no Touched) + ralentización del 18%
--    mientras el superviviente se mantenga dentro del rango.
--  * Anti-spam servidor: máximo 1 trampa viva por jugador (independiente
--    del cooldown — resiste incluso con NoCd activo).
--  * CanCollide/CanQuery/CanTouch desactivados: solo existe visualmente
--    y por proximidad, no bloquea raycasts de otras habilidades.
-- ====================================================================
local TRAP_SLOW_FACTOR = 0.82 -- 18% de ralentización dentro del círculo [TD-V3: era 15%]
local TRAP_MIN_RANGE = 7 -- radio mínimo de efecto (studs) [TD-V3: era 5]
local TRAP_MAX_RANGE = 12 -- radio máximo de efecto (studs) [TD-V3: era 10]
local TRAP_RANGE_MARGIN = 2 -- [TD-V3 FIX HITBOX] margen del borde del círculo: la
-- detección va por HumanoidRootPart y el cuerpo del superviviente entra al
-- círculo ANTES que su root; sin margen, la orilla exterior del círculo visual
-- quedaba muerta ("partes del círculo que no afectaban", reporte de la dueña).
local TRAP_SCAN_INTERVAL = 0.15 -- frecuencia del escaneo de proximidad (s)
-- [TD-V2] CARGAS (estilo torretas de Eggman, pedido de la dueña): hasta 3
-- trampas colocadas a la vez, cada carga se recarga SOLA en 10 s y la trampa
-- puede esperar OCULTA hasta 60 s (al revelarse sigue viviendo 7 s, exactamente
-- la misma duración revelada de siempre).
local TRAP_HIDDEN_LIFETIME = 60 -- vida máx. OCULTA esperando a alguien (s) [TD-V3: 30 -> 60, dueña]
local TRAP_REVEALED_LIFETIME = 7 -- vida desde que se REVELA (s) (= la de siempre)
local TRAP_MAX_CHARGES = 3 -- cargas máximas del Tails Doll
local TRAP_RECHARGE_SECONDS = 10 -- recarga INDIVIDUAL de cada carga (s)
local TRAP_MAX_ALIVE_PER_DOLL = 3 -- tope de trampas VIVAS a la vez por jugador
local TRAP_PLACE_MIN_INTERVAL = 0.25 -- anti doble-disparo del remote (s)
local activeDollTraps: {[number]: {Instance}} = {} -- [UserId] = { trampas vivas }
local dollTrapChargeBusyUntil: {[number]: {number}} = {} -- [UserId] = { tick en que vuelve cada carga }
local dollTrapLastPlaceAt: {[number]: number} = {} -- [UserId] = tick del último intento

-- Limpia del array las trampas ya destruidas y lo devuelve.
local function getDollAliveTraps(userId: number): {Instance}
	local array = activeDollTraps[userId]
	if not array then
		array = {}
		activeDollTraps[userId] = array
		return array
	end
	for i = #array, 1, -1 do
		if not array[i] or not array[i].Parent then
			table.remove(array, i)
		end
	end
	return array
end

-- Cargas disponibles ahora mismo (con NoCd del panel no se gasta ninguna).
local function dollTrapChargesAvailable(userId: number): number
	local busy = dollTrapChargeBusyUntil[userId]
	if not busy then
		return TRAP_MAX_CHARGES
	end
	local now = tick()
	local stillBusy = 0
	for _, readyAt in ipairs(busy) do
		if readyAt > now then
			stillBusy += 1
		end
	end
	return math.max(0, TRAP_MAX_CHARGES - stillBusy)
end

-- Segundos hasta que vuelva la PRÓXIMA carga (nil = no hay ninguna recargándose).
local function dollTrapNextChargeIn(userId: number): number?
	local busy = dollTrapChargeBusyUntil[userId]
	if not busy then
		return nil
	end
	local now = tick()
	local earliest: number? = nil
	for _, readyAt in ipairs(busy) do
		if readyAt > now and (earliest == nil or readyAt < earliest) then
			earliest = readyAt
		end
	end
	if earliest == nil then
		return nil
	end
	return earliest - now
end

-- Gasta UNA carga: esa carga concreta vuelve a los 10 s (recarga individual).
local function dollTrapConsumeCharge(userId: number)
	if workspace:GetAttribute("NoCd") then
		return -- NoCd: recarga instantánea, no se gasta nada
	end
	local busy = dollTrapChargeBusyUntil[userId]
	if not busy then
		busy = {}
		dollTrapChargeBusyUntil[userId] = busy
	end
	-- [HIGIENE] Fuera las recargas ya vencidas: el array nunca pasa de 3 vivas.
	local now = tick()
	for i = #busy, 1, -1 do
		if busy[i] <= now then
			table.remove(busy, i)
		end
	end
	table.insert(busy, now + TRAP_RECHARGE_SECONDS)
end

-- Sincroniza el botón con las cargas: la cuenta regresiva del HUD solo se
-- enciende cuando NO queda ninguna, y marca lo que falta para la próxima.
local function refreshDollTrapCooldownUI(player: Player)
	local nextIn = dollTrapNextChargeIn(player.UserId)
	if nextIn ~= nil and dollTrapChargesAvailable(player.UserId) == 0 then
		cooldowns.createCooldown(player, "tailsdollTrapCooldown", math.max(0.1, nextIn))
	end
end

-- [FIX MEMORIA] Las tablas de cargas usan claves UserId: fuera al desconectarse.
Players.PlayerRemoving:Connect(function(leavingPlayer: Player)
	activeDollTraps[leavingPlayer.UserId] = nil
	dollTrapChargeBusyUntil[leavingPlayer.UserId] = nil
	dollTrapLastPlaceAt[leavingPlayer.UserId] = nil
end)

function others.trap(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local character: Model = player.Character
	if not character then
		return
	end

	if not isStudio then
		if not character:HasTag("exe") or not character:HasTag("tailsdoll") then
			return
		end

		if not character:HasTag("in-game") then
			return
		end
	end

	-- [TD-V2] Anti doble-disparo del remote: mínimo 0.25 s entre colocaciones
	-- (el cliente no tiene cooldown local en la trampa y puede repicar el envío).
	local placeNow = tick()
	if dollTrapLastPlaceAt[player.UserId] and placeNow - dollTrapLastPlaceAt[player.UserId] < TRAP_PLACE_MIN_INTERVAL then
		return
	end
	dollTrapLastPlaceAt[player.UserId] = placeNow

	-- [TD-V2] Sistema de cargas (estilo torretas de Eggman): sin cargas no hay
	-- trampa. Se refresca la cuenta del botón por si el cooldown viejo se perdió
	-- (NoCd, panel de mods, etc.) y así el HUD siempre dice la verdad.
	if dollTrapChargesAvailable(player.UserId) <= 0 then
		refreshDollTrapCooldownUI(player)
		return
	end

	-- [TD-V2] Tope de trampas VIVAS a la vez (máx. 3): las cargas marcan el
	-- ritmo de recolocación, no el límite simultáneo.
	if #getDollAliveTraps(player.UserId) >= TRAP_MAX_ALIVE_PER_DOLL then
		return
	end

	local trapInstance = serverAssetFolder:FindFirstChild("trap")
	if not trapInstance then
		return
	end

	local displayer = displayPlayers:FindFirstChild(player.Name)
	if not displayer then
		return
	end

	-- [TD-V2] El cooldown fijo se retiró: ahora mandan las cargas (arriba).

	-- [FIX EXPLOIT DE DISTANCIA] El punto de colocación lo calcula el
	-- servidor: raycast desde el HumanoidRootPart del Tails Doll hacia
	-- abajo. Cualquier posición enviada por el cliente se descarta.
	local dollRoot = character:FindFirstChild("HumanoidRootPart")
	if not dollRoot or not dollRoot:IsA("BasePart") then
		return
	end

	local floorParams = RaycastParams.new()
	floorParams.FilterType = Enum.RaycastFilterType.Exclude
	floorParams.FilterDescendantsInstances = {character}
	floorParams.IgnoreWater = true
	local floorHit = workspace:Raycast(dollRoot.Position, Vector3.new(0, -12, 0), floorParams)
	if not floorHit then
		return -- No hay piso debajo: no se coloca ni se gasta cooldown
	end
	local trapPosition = floorHit.Position

	local trapClone = trapInstance:Clone()
	trapClone.CanTouch = false -- [TD-V1] Detección por proximidad, no Touched
	trapClone.CanCollide = false
	trapClone.CanQuery = false -- [TD-V1] La trampa fantasma no intercepta raycasts
	trapClone.Anchored = true
	trapClone.Parent = workspace
	trapClone:PivotTo(CFrame.new(trapPosition))
	trapClone:AddTag("trap")

	-- [TD-V1] MODO FANTASMA: la trampa nace invisible para todos
	local circleUI = trapClone:FindFirstChild("SurfaceGui")
	local circleFrame = circleUI and circleUI:FindFirstChild("CircleFrame")
	local uiStroke = circleFrame and circleFrame:FindFirstChild("UIStroke")

	trapClone.Transparency = 1
	for _, descendant in ipairs(trapClone:GetDescendants()) do
		if descendant:IsA("Decal") or descendant:IsA("Texture") then
			descendant.Transparency = 1
		end
	end
	if circleUI then
		circleUI.Enabled = false
	end

	-- [TD-V3 FIX HITBOX] El radio de efecto ahora CUBRE COMPLETO el círculo
	-- visible: (1) la detección se mide desde el CENTRO REAL de la trampa (el
	-- pivot del asset puede venir descentrado respecto al dibujo y eso dejaba
	-- "zonas muertas" del círculo); (2) margen extra en la orilla (el cuerpo
	-- entra al círculo antes que el HumanoidRootPart); (3) radios mín/máx más
	-- generosos. Reporte de la dueña: "la hitbox tiene partes donde el círculo
	-- no afecta y hay otras partes que sí".
	local partSize = trapClone:IsA("BasePart") and trapClone.Size or Vector3.new(TRAP_MIN_RANGE * 2, 1, TRAP_MIN_RANGE * 2)
	local trapRange = math.clamp(math.max(partSize.X, partSize.Z) / 2 + TRAP_RANGE_MARGIN, TRAP_MIN_RANGE, TRAP_MAX_RANGE)
	-- Centro REAL de la trampa (no el punto de pivot, que puede venir
	-- descentrado en el asset): BasePart -> CFrame.Position, Model -> bbox.
	local trapCenter = trapPosition
	if trapClone:IsA("BasePart") then
		trapCenter = trapClone.CFrame.Position
	else
		local boundsCFrame = trapClone:GetBoundingBox()
		trapCenter = boundsCFrame.Position
	end

	-- [TD-V2] Registrar en el array de trampas vivas del jugador (ahora hay varias).
	table.insert(getDollAliveTraps(player.UserId), trapClone)

	-- [TD-V3] Vida de la trampa con token: OCULTA aguanta hasta 60 s esperando
	-- a alguien; al revelarse se RE-PROGRAMA a 7 s desde ese momento (la misma
	-- duración revelada de siempre) y el timer oculto queda anulado.
	local trapLifeToken = 0
	local function destroyTrap()
		trapLifeToken += 1 -- anula cualquier vida programada pendiente
		if trapClone and trapClone.Parent then
			trapClone:Destroy()
		end
	end
	local function scheduleTrapDeath(seconds: number)
		trapLifeToken += 1
		local myToken = trapLifeToken
		task.delay(seconds, function()
			if trapLifeToken == myToken then
				destroyTrap()
			end
		end)
	end
	scheduleTrapDeath(TRAP_HIDDEN_LIFETIME)

	local playersInRange: {[number]: boolean} = {}
	local slowStates: {[number]: {baseRun: number, lastWrittenRun: number, baseWalk: number, lastWrittenWalk: number}} = {}
	local trapActivated = false

	-- [TD-V1] Restaura la velocidad SOLO si ningún otro sistema (boost,
	-- bleedout, downed) la tocó desde nuestro slow; esos sistemas
	-- gestionan su propio restore y no debemos pisarlos.
	local function restoreTrapSpeed(targetPlayer: Player)
		local slowState = slowStates[targetPlayer.UserId]
		if not slowState then
			return
		end
		local playerGui = targetPlayer:FindFirstChild("PlayerGui")
		local statsFolder = playerGui and playerGui:FindFirstChild("stats")
		if statsFolder then
			if statsFolder:GetAttribute("runningSpeed") == slowState.lastWrittenRun then
				guiModule.changePlayerStats(targetPlayer, {runningSpeed = slowState.baseRun})
			end
			if statsFolder:GetAttribute("walkingSpeed") == slowState.lastWrittenWalk then
				guiModule.changePlayerStats(targetPlayer, {walkingSpeed = slowState.baseWalk})
			end
		end
		slowStates[targetPlayer.UserId] = nil
	end

	-- [TD-V3] Slow del 18% sobre la velocidad viva del superviviente
	-- (patrón del juego: guiModule.changePlayerStats, como el bleedout)
	local function applyTrapSlow(targetPlayer: Player)
		local playerGui = targetPlayer:FindFirstChild("PlayerGui")
		local statsFolder = playerGui and playerGui:FindFirstChild("stats")
		if not statsFolder then
			return
		end
		local baseWalk = statsFolder:GetAttribute("walkingSpeed")
		local baseRun = statsFolder:GetAttribute("runningSpeed")
		if typeof(baseWalk) ~= "number" or typeof(baseRun) ~= "number" then
			return
		end
		local slowedWalk = math.floor(baseWalk * TRAP_SLOW_FACTOR + 0.5)
		local slowedRun = math.floor(baseRun * TRAP_SLOW_FACTOR + 0.5)
		guiModule.changePlayerStats(targetPlayer, {walkingSpeed = slowedWalk, runningSpeed = slowedRun})
		slowStates[targetPlayer.UserId] = {
			baseRun = baseRun,
			lastWrittenRun = slowedRun,
			baseWalk = baseWalk,
			lastWrittenWalk = slowedWalk
		}
	end

	local function releasePlayer(hitPlayer: Player)
		local userId = hitPlayer.UserId
		if not playersInRange[userId] then
			return
		end
		playersInRange[userId] = nil

		local hitCharacter = hitPlayer.Character
		if hitCharacter and hitCharacter:HasTag("bleeding") then
			hitCharacter:RemoveTag("bleeding")
		end
		restoreTrapSpeed(hitPlayer)
	end

	coroutine.wrap(function()
		while trapClone.Parent do
			-- [TD-V2] Higiene de ronda: si el dueño ya no está en juego (murió, salió
			-- o cambió la ronda) sus trampas caen con él; con 60 s ocultas podrían
			-- sobrevivir al fin de ronda y morder a los de la ronda siguiente.
			if not isStudio then
				local ownerCharacter = player.Character
				if not ownerCharacter or not ownerCharacter:HasTag("in-game") then
					destroyTrap()
					break
				end
			end

			for _, scanPlayer in ipairs(Players:GetPlayers()) do
				local scanCharacter = scanPlayer.Character
				local scanRoot = scanCharacter and scanCharacter:FindFirstChild("HumanoidRootPart")

				if scanRoot and scanRoot:IsA("BasePart")
					and not scanCharacter:HasTag("exe")
					and not scanCharacter:HasTag("downed")
					and not scanCharacter:HasTag("dead")
					and not scanCharacter:HasTag("iframes")
					and not scanCharacter:HasTag("invincibility")
					and scanCharacter:GetAttribute("GERShield") ~= true then -- [S64 · GER] escudo de Requiem

					local scanDisplayer = displayPlayers:FindFirstChild(scanPlayer.Name)
					local healthValue = scanDisplayer and scanDisplayer:FindFirstChild("health")
					local scanHumanoid = scanCharacter:FindFirstChildOfClass("Humanoid")

					if healthValue and scanHumanoid and scanHumanoid.Health > 0 then
						-- [TD-V3 FIX HITBOX] Distancia plana contra el CENTRO REAL de la trampa.
						local flatOffset = (scanRoot.Position - trapCenter) * Vector3.new(1, 0, 1)
						local isInRange = flatOffset.Magnitude <= trapRange

						if isInRange and not playersInRange[scanPlayer.UserId] then
							-- [TD-V1] Primer contacto: la trampa se materializa
							if not trapActivated then
								trapActivated = true
								-- [TD-V2] Revelada: desde AHORA vive 7 s (la duración de siempre);
								-- el timer oculto de 60 s queda anulado por el token.
								scheduleTrapDeath(TRAP_REVEALED_LIFETIME)
								TweenService:Create(trapClone, TweenInfo.new(0.3), {Transparency = 0.5}):Play()
								if circleUI then
									circleUI.Enabled = true
								end
								if uiStroke then
									TweenService:Create(uiStroke, TweenInfo.new(0.15, Enum.EasingStyle.Linear), {Transparency = 0.05}):Play()
								end
							end

							playersInRange[scanPlayer.UserId] = true
							if not scanCharacter:HasTag("bleeding") then
								scanCharacter:AddTag("bleeding")
							end
							applyTrapSlow(scanPlayer)

							-- Daño por permanencia (mismas capas que el diseño
							-- original: evasion -> escudo -> vida temporal -> vida)
							coroutine.wrap(function()
								while playersInRange[scanPlayer.UserId] and trapClone.Parent do
									if healthValue.Value <= 0 then
										break
									end

									if scanCharacter:HasTag("downed") or scanCharacter:HasTag("dead") then
										break
									end

									-- [TD-TORTURA] víctima dentro del subconsciente: el tick de
									-- daño va a su vida sombra (la barra real no se mueve)
									if tortureState.hasShadow(scanPlayer) then
										tortureState.damageShadow(scanPlayer, 1)
										task.wait(0.1)
										continue
									end

									local trapDamage = 1

									-- [S71 · ORDEN DEFENSIVO] escudo -> evasión -> vida temporal -> vida (antes la evasión se pagaba primero)
									local sallyShieldHealthObj = scanDisplayer:FindFirstChild("shieldHealth")
									if sallyShieldHealthObj then
										if sallyShieldHealthObj.Value > 0 then
											if trapDamage >= sallyShieldHealthObj.Value then
												sallyShieldHealthObj.Value = 0
											else
												sallyShieldHealthObj.Value = sallyShieldHealthObj.Value - trapDamage
											end

											trapDamage = 0
										end

										if sallyShieldHealthObj.Value <= 0 then
											sallyShieldHealthObj:Destroy()
										end
									end

									local evasionMeterObj = scanDisplayer:FindFirstChild("evasionMeter")
									if evasionMeterObj and evasionMeterObj.Value > 0 then
										local damageToEvasion = math.min(evasionMeterObj.Value, trapDamage)
										evasionMeterObj.Value -= damageToEvasion
										trapDamage -= damageToEvasion
									end
									if trapDamage > 0 and healthValue then
										local temporalHealth = healthValue:GetAttribute("temporalHealth")
										if temporalHealth and typeof(temporalHealth) == "number" and temporalHealth > 0 then
											if trapDamage >= temporalHealth then
												trapDamage = trapDamage - temporalHealth
												healthValue:SetAttribute("temporalHealth", 0)
											else
												healthValue:SetAttribute("temporalHealth", temporalHealth - trapDamage)
												trapDamage = 0
											end
										end

										if trapDamage > 0 then
											healthValue.Value = healthValue.Value - trapDamage
										end
									end

									task.wait(0.1)
								end
							end)()
						elseif not isInRange and playersInRange[scanPlayer.UserId] then
							releasePlayer(scanPlayer)
						end
					elseif playersInRange[scanPlayer.UserId] then
						releasePlayer(scanPlayer)
					end
				elseif playersInRange[scanPlayer.UserId] then
					releasePlayer(scanPlayer)
				end
			end
			task.wait(TRAP_SCAN_INTERVAL)
		end
	end)()

	trapClone.AncestryChanged:Connect(function(): ()
		if not trapClone.Parent then
			for userId, _ in pairs(playersInRange) do
				local trappedPlayer = Players:GetPlayerByUserId(userId)
				if trappedPlayer then
						releasePlayer(trappedPlayer)
					else
						playersInRange[userId] = nil
					end
			end

			-- [TD-V2] Sacar esta trampa del array de vivas del jugador.
			local ownerTraps = activeDollTraps[player.UserId]
			if ownerTraps then
				for i, aliveTrap in ipairs(ownerTraps) do
					if aliveTrap == trapClone then
						table.remove(ownerTraps, i)
						break
					end
				end
			end
		end
	end)

	-- [TD-V2] La vida ya no la lleva el Debris (oculta 30 s / revelada 7 s: ver
	-- scheduleTrapDeath arriba). Gasto la carga usada y, si era la última, enciendo
	-- la cuenta regresiva del botón hasta que vuelva la próxima (recarga individual).
	dollTrapConsumeCharge(player.UserId)
	refreshDollTrapCooldownUI(player)
end

function others.charge(player: Player): ()
	if not player or not player.Parent then
		return
	end

	if cooldowns.isOnCooldown(player, "kolossosChargeCooldown") then
		return
	end

	local character: Model = player.Character
	if not character then
		return
	end

	if not isStudio then
		if not character:HasTag("exe") or not character:HasTag("kolossos") then
			return
		end
	end

	if isCharging[player] then
		return
	end

	if not character:HasTag("charging") then
		character:AddTag("charging")
	end

	task.spawn(function()
		local CHARGE_DURATION = 5.5
		task.delay(CHARGE_DURATION, function()
			if isCharging[player] then
				endKolossosCharge(player)
			end
		end)
	end)

	local torso = character:FindFirstChild("torso")
	local chargeHitbox = torso and torso:FindFirstChild("chargeHitbox")
	if not chargeHitbox or not chargeHitbox:IsA("BasePart") then
		return
	end

	local attackerHrp = character:FindFirstChild("HumanoidRootPart")
	if not attackerHrp or not attackerHrp:IsA("BasePart") then
		return
	end

	-- [NUEVO] Alternar entre 'charging' y 'chargingalt' en Kolossos
	local soundToPlay = (math.random(1, 2) == 1) and "charging" or "chargingalt"
	soundEffects.playSound(player, soundToPlay);
	
	-- Guardamos qué sonido usó para poder cancelarlo correctamente después
	character:SetAttribute("CurrentChargeSound", soundToPlay)

	chargeHitbox.CanTouch = true
	isCharging[player] = { connection = nil, hitPlayers = {} }

	local CHARGE_DAMAGE = 25
	local BOUNCE_UP_FORCE = 85 
	local BOUNCE_AWAY_MULTIPLIER = 45 
	local HIT_DEBOUNCE_DURATION = 2 

	isCharging[player].connection = chargeHitbox.Touched:Connect(function(hit)
		if not isCharging[player] then
			return
		end

		local hitPartParent = hit.Parent
		if not hitPartParent then
			return
		end

		local targetCharacter = hitPartParent:FindFirstAncestorOfClass("Model")
		if not targetCharacter or not targetCharacter.Parent then
			return
		end

		if targetCharacter == character then
			return
		end

		if targetCharacter:HasTag("turret") then
			if character:HasTag("canHit") then
				local turretSettings = targetCharacter:FindFirstChild("settings")
				if turretSettings then
					local turretHealth = turretSettings:FindFirstChild("health")
					local turretFunctional = turretSettings:FindFirstChild("functional")
					if turretHealth then
						turretHealth.Value = 0
					end

					if turretFunctional then
						turretFunctional.Value = false
					end

					replication.handleReplication(nil, "damageTurret", targetCharacter)
					replication.handleReplication(nil, "damageTurret", targetCharacter)
					replication.handleReplication(nil, "explodeTurret", targetCharacter)
					targetCharacter.Name = "destroyedTurret"
					targetCharacter:AddTag("destroyedTurret")
					targetCharacter:RemoveTag("turret")
					soundEffects.playTurretSound(targetCharacter, 'fireSound')
					task.spawn(function()
						task.wait(5)
						soundEffects.playTurretSound(targetCharacter, 'destroyed')
						targetCharacter:Destroy()
					end)
				end
			end
		end

		local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
		if not targetPlayer then
			return
		end

		local targetHrp = targetCharacter:FindFirstChild("HumanoidRootPart")
		if not targetHrp then
			return
		end
		
		if gamemodeValue.Value == "teamVsTeam" then
			if targetCharacter:HasTag('team1') and character:HasTag('team1') then 
				return
			elseif targetCharacter:HasTag('team2') and character:HasTag('team2') then
				return
			end
		end

		if targetCharacter:HasTag('iframes') or targetCharacter:HasTag("invincibility")
			or targetCharacter:GetAttribute("GERShield") == true then -- [S64 · GER] escudo de Requiem
			return
		end
		
		-- PROTECCIÓN DE EPITAPH (KING CRIMSON)
		if targetCharacter:GetAttribute("EpitaphActive") then
			soundEffects.createSound(player, "miss", { soundId = "rbxassetid://4612375233" }):Play()
			replication.handleReplication(nil, "evadeAnimation", targetCharacter)
			return
		end
		
		local lastHitTime = isCharging[player].hitPlayers[targetPlayer]
		if lastHitTime and (tick() - lastHitTime < HIT_DEBOUNCE_DURATION) then
			return
		end

		isCharging[player].hitPlayers[targetPlayer] = tick()

		if targetCharacter:HasTag("blocking") and not targetCharacter:HasTag("exe") then
			local isSalleBlock = false
			local failedSalleBlock = false
			local customHammer = targetPlayer and targetPlayer:GetAttribute("CustomHammerName")
			
			if customHammer and string.lower(customHammer) == "salle" then
				local hammerOrientation = targetPlayer:GetAttribute("HammerOrientation") or "Front"
				local dirToAttacker = (attackerHrp.Position - targetHrp.Position).Unit
				local dot = targetHrp.CFrame.LookVector:Dot(dirToAttacker)
				
				if hammerOrientation == "Front" and dot > 0.15 then
					isSalleBlock = true
				elseif hammerOrientation == "Back" and dot < -0.15 then
					isSalleBlock = true
				else
					failedSalleBlock = true
				end
			end

			-- Ejecutar Bloqueo
			if not failedSalleBlock then
				targetCharacter:RemoveTag("blocking")
				soundEffects.playSound(targetPlayer, 'blocked')
				soundEffects.playSound(targetPlayer, 'secondaryBlocked')
				
				local survivorToExeDir = (attackerHrp.Position - targetHrp.Position).Unit
				local exeToSurvivorDir = (targetHrp.Position - attackerHrp.Position).Unit
				local survivorKnockbackVec = exeToSurvivorDir * 65
				local exeKnockbackVec = survivorToExeDir * 45
				
				stun.ApplyStun(targetPlayer, 1.5, player, {vector = survivorKnockbackVec, duration = 1.5, power = Vector3.new(30000, 0, 30000)})
				stun.ApplyStun(player, 2.55, targetPlayer, {vector = exeKnockbackVec, duration = 1.5, power = Vector3.new(30000, 0, 30000)})
				require(game:GetService("ServerScriptService").game.replication).handleReplication(targetPlayer, "hardBlock")
				
				if isSalleBlock then
					targetCharacter:AddTag("blocking") -- Mantener el escudo de Salle
				end
				
				endKolossosCharge(player)
				return
			end
		end
		
		if character:HasTag("stunned") then
			endKolossosCharge(player)
			return
		end

		if targetCharacter:HasTag("exe") then
			return
		end

		-- [FIX]: Validación exhaustiva para evitar el error 452 (attempt to index nil)
		local targetPlayerDisplayFolder = nil
		if targetPlayer then
			targetPlayerDisplayFolder = displayPlayers:FindFirstChild(targetPlayer.Name)
		end

		-- [REEMPLAZA POR ESTO]
		if targetPlayerDisplayFolder then
			local remainingAttackDamage = CHARGE_DAMAGE

			-- Aplicar reducción de daño de LMS, Metal Sonic y Súper Formas
			local isLMS = ReplicatedStorage:GetAttribute("LMSActive") == true
			local reduction = 0
			if targetCharacter:HasTag("metalsonic") then
				reduction = isLMS and 0.75 or 0.50
			else
				reduction = isLMS and 0.50 or 0.00
			end
			if targetCharacter:HasTag("HorrorLMS") then
				reduction = 0.20
			elseif targetCharacter:HasTag("Super") then
				reduction = 0.20
			end
			remainingAttackDamage = remainingAttackDamage * (1 - reduction)

			local healthValue = targetPlayerDisplayFolder:FindFirstChild("health")
			if not healthValue then
				return
			end

			if targetCharacter:HasTag("downed") or targetCharacter:HasTag("dead") then
				return
			end

			local sallyShieldHealthObj = targetPlayerDisplayFolder:FindFirstChild("shieldHealth")
			if sallyShieldHealthObj and sallyShieldHealthObj.Value > 0 then
				local damageToShield = math.min(sallyShieldHealthObj.Value, remainingAttackDamage)
				sallyShieldHealthObj.Value -= damageToShield
				remainingAttackDamage = 0 
				
				if sallyShieldHealthObj.Value <= 0 then 
					sallyShieldHealthObj:Destroy() 
				end
			end
			
			local evasionMeterObj = targetPlayerDisplayFolder:FindFirstChild("evasionMeter")
			if evasionMeterObj and evasionMeterObj.Value > 0 then
				evasionMeterObj.Value = math.max(0, evasionMeterObj.Value - remainingAttackDamage)
				remainingAttackDamage = 0 
				
				soundEffects.createSound(player, "miss", { soundId = "rbxassetid://121381348891986" }):Play()
				replication.handleReplication(nil, "evadeAnimation", targetCharacter) -- [FANTASMA GLOBAL]N]
			end

			if remainingAttackDamage > 0 then
				local temporalHealth = healthValue:GetAttribute("temporalHealth")
				if temporalHealth and typeof(temporalHealth) == "number" and temporalHealth > 0 then
					if remainingAttackDamage >= temporalHealth then
						remainingAttackDamage = remainingAttackDamage - temporalHealth
						healthValue:SetAttribute("temporalHealth", 0)
					else
						healthValue:SetAttribute("temporalHealth", temporalHealth - remainingAttackDamage)
						remainingAttackDamage = 0
					end
				end
			end

			replication.handleReplication(targetPlayer, "hitAnimation")

			if remainingAttackDamage >= 0 then 
				if remainingAttackDamage > 0 then
					replication.handleReplication(targetPlayer, "setHurtFrame")
					replication.handleReplication(nil, "bloodyHitParticles", targetCharacter)
					healthValue.Value = math.max(0, healthValue.Value - remainingAttackDamage)
				end

				task.spawn(function()
					targetCharacter:AddTag("invincibility")
					targetCharacter:AddTag("iframes")
					
					local currentWalk = 16
					local currentRun = 30
					local hitGui = targetPlayer.PlayerGui
					if hitGui and hitGui:FindFirstChild("stats") then
						currentWalk = hitGui.stats:GetAttribute("walkingSpeed") or 16
						currentRun = hitGui.stats:GetAttribute("runningSpeed") or 30
					end

					guiModule.changePlayerStats(targetPlayer, {
						walkingSpeed = currentWalk + 8, 
						runningSpeed = currentRun + 16
					})

					task.delay(2, function()
						if targetCharacter and targetCharacter.Parent then
							targetCharacter:RemoveTag("invincibility")
							targetCharacter:RemoveTag("iframes")
							
							guiModule.changePlayerStats(targetPlayer, {
								walkingSpeed = currentWalk,
								runningSpeed = currentRun
							})
						end
					end)
				end)
			end

			local attackerDisplayFolder = displayPlayers:FindFirstChild(player.Name)
			if attackerDisplayFolder then
				local attackerStatsFolder = attackerDisplayFolder:FindFirstChild("stats")
				if attackerStatsFolder then
					local attackerDamageValue = attackerStatsFolder:FindFirstChild("damage")
					if attackerDamageValue then
						attackerDamageValue.Value = attackerDamageValue.Value + CHARGE_DAMAGE
					end
				end
			end
		end

		if targetHrp and attackerHrp then
			local directionAwayFromKolossos = (targetHrp.Position - attackerHrp.Position).Unit
			
			if directionAwayFromKolossos.Magnitude < 0.1 then
				directionAwayFromKolossos = attackerHrp.CFrame.LookVector
			end

			local bounceForceVector = Vector3.new(directionAwayFromKolossos.X * BOUNCE_AWAY_MULTIPLIER, BOUNCE_UP_FORCE, directionAwayFromKolossos.Z * BOUNCE_AWAY_MULTIPLIER)
			
			for _, v in pairs(targetHrp:GetChildren()) do
				if v:IsA("LinearVelocity") or v:IsA("BodyVelocity") then v:Destroy() end
			end

			local attachment = Instance.new("Attachment", targetHrp)
			local linearVelocity = Instance.new("LinearVelocity")

			linearVelocity.Attachment0 = attachment
			linearVelocity.MaxAxesForce = Vector3.new(math.huge, math.huge, math.huge)
			linearVelocity.VectorVelocity = bounceForceVector
			linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
			linearVelocity.Parent = targetHrp

			Debris:AddItem(linearVelocity, 0.35) 
			Debris:AddItem(attachment, 0.35)
		end
	end)
end

function others.slashRecover(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local displayer = displayPlayers:FindFirstChild(player.Name)
	if not displayer then
		return
	end

    local character: any = player.Character
    if character:HasTag("slashBleedout") or not character:HasTag("downed") or not character:HasTag("dead") then
        character:RemoveTag("slashBleedout")

        if character:HasTag("bleeding") then
            character:RemoveTag("bleeding")
        end

        local slashBleedoutValue = displayer:FindFirstChild("slashBleedout")
        if slashBleedoutValue then
            slashBleedoutValue:Destroy()
        end

        if player then
            local hitGui = player.PlayerGui
            if hitGui then
                local statsConfig = hitGui:FindFirstChild("stats")
                if statsConfig then
                    local walkSpeedCurrent = statsConfig:GetAttribute("walkingSpeed")
                    local runSpeedCurrent = statsConfig:GetAttribute("runningSpeed")

                    guiModule.changePlayerStats(player, {
                        walkingSpeed = walkSpeedCurrent + 5
                    })
                    guiModule.changePlayerStats(player, {
                        runningSpeed = runSpeedCurrent + 10
                    })
                end
            end
        end
    end
end

function others.chargeImpact(player: Player, impactVector: Vector3, impactInstance: Instance): ()
	if not player or not player.Parent then
		return
	end
	
	local character = player.Character
	if not character then
		return
	end
	
	soundEffects.playSound(player, 'chargeHit');
	
	-- [FIX SONIDO ALTERNO AL CHOCAR]
	-- Le decimos a todos los jugadores del servidor que silencien ambos sonidos de Kolossos
	local activeSound = character:GetAttribute("CurrentChargeSound") or "charging"
	soundEffects.stopSound(player, activeSound);
	character:SetAttribute("CurrentChargeSound", nil)
	soundEffects.stopSound(player, "charging");
	soundEffects.stopSound(player, "chargingalt");
	
	cooldowns.createCooldown(player, "kolossosChargeCooldown", cooldownNames[8])
	
	if impactInstance:HasTag('barrier') then 
		impactInstance.removed:Play()
		impactInstance:AddTag("destroyedBarrier")
		task.wait(0.45)
		impactInstance:Destroy()
	end
end

function others.cancelCharge(player: Player): ()
	local character = player.Character
	
	-- [NUEVO] Detener el sonido exacto que se estaba reproduciendo
	if character then
		local activeSound = character:GetAttribute("CurrentChargeSound") or "charging"
		soundEffects.stopSound(player, activeSound);
		character:SetAttribute("CurrentChargeSound", nil)
		
		-- Seguridad adicional: Forzar la detención de ambos por si acaso
		soundEffects.stopSound(player, "charging");
		soundEffects.stopSound(player, "chargingalt");
	else
		soundEffects.stopSound(player, 'charging');
	end
	
	cooldowns.createCooldown(player, "kolossosChargeCooldown", cooldownNames[8])
end


function others.cancelAttack(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local character: any = player.Character
	if not isStudio then
		if not character:HasTag("exe") then
			return
		end
	end

	local cooldownName
	if character:HasTag("sonicexe") then
		cooldownName = "sonicExeAttackCooldown"
	elseif character:HasTag("kolossos") then
		cooldownName = "kolossosAttackCooldown"
	elseif character:HasTag("tailsdoll") then
		cooldownName = "tailsdollAttackCooldown"
	end

	local cooldownIndex
	if character:HasTag("sonicexe") then
		cooldownIndex = 5
	elseif character:HasTag("kolossos") then
		cooldownIndex = 6
	elseif character:HasTag("tailsdoll") then
		cooldownIndex = 7
	end

	if cooldownName and cooldownIndex then
		if character:HasTag("canHit") then
			character:RemoveTag("canHit")
		end

		cooldowns.createCooldown(player, cooldownName, cooldownNames[cooldownIndex])
	end
end

function others.cancelFly(player: Player): ()
	-- [DOLL-V2.1/AC] Guarda anti-doble-cooldown: el servidor elimina el tag
	-- «flying» 7 s después de la activación aunque el jugador ya hubiera
	-- cancelado a mano; sin esta guarda, esa segunda señal reiniciaba el CD
	-- de 15 s desde cero (bug heredado del vuelo original).
	if cooldowns.isOnCooldown(player, "tailsdollFlyCooldown") then
		return
	end

	cooldowns.createCooldown(player, "tailsdollFlyCooldown", cooldownNames[8])
end

function others.cancelTeleport(player: Player): ()
	cooldowns.createCooldown(player, "sonicExeTeleportCooldown", cooldownNames[10])
end

function others.cancelSlash(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local character: any = player.Character
	if character:HasTag("canHit") then
		character:RemoveTag("slashing")
		character:RemoveTag("canHit")
	end

	-- [TD-V1] CD 16s -> 11s (pedido de la dueña): índice propio [11],
	-- ya no comparte [1]=16 con la invisibilidad del sonic.exe
	cooldowns.createCooldown(player, "tailsdollSlashCooldown", cooldownNames[11])
end

-- [S69 · RISA DE KOLOSSOS RESTAURADA] =========================================
-- El kit del cliente (abilityBasics/kolossos/laugh.luau, tecla Q) pide "laugh" desde
-- siempre, pero el servidor NUNCA tuvo el handler (solo sobrevivia cancelLaugh):
-- la risa no sonaba, el tag "laugh" no se ponía, los demás no veían la animación y el
-- cooldown nunca arrancaba. Reconstrucción fiel al diseño del propio kit ("the server
-- owns the emote -- it tags the character 'laugh'"):
--   1) valida: EXE en partida, no muerto/incierto/agarrado/aturdido, sin risa en curso;
--   2) pone el tag "laugh" (el kit lo espeja y lo suelta al quitarlo);
--   3) suena para TODOS: el Sonido "laugh" del rig si existe (torso.torso.laugh),
--      y si no se crea con el id de la risa de cada EXE (el mismo que usa la
--      pantalla de selección al pasar de ronda);
--   4) reproduce la animación desde el servidor (Animator) a la misma velocidad que
--      el kit (1.15) para que los demás jugadores también la vean;
--   5) al terminar (duración de la animación, o 4 s si no se conoce) suelta el tag y
--      arranca el cooldown (8 s, cooldownNames[3]). cancelLaugh (2.ª pulsación,
--      aturdimiento → ABILITY_TAGS_TO_CANCEL de stunning.luau) la corta antes.
-- El eco del kit (tag quitado → FireServer "cancelLaugh") vuelve a crear el cooldown:
-- createCooldown sobre uno existente solo actualiza el valor, así que es inofensivo.
local LAUGH_SOUND_IDS: { [string]: string } = {
	sonicexe = "rbxassetid://4809228552",
	kolossos = "rbxassetid://4763265782",
	tailsdoll = "rbxassetid://87477214022530",
}
local LAUGH_COOLDOWN_NAMES: { [string]: string } = {
	sonicexe = "sonicExeLaughCooldown",
	kolossos = "kolossosLaughCooldown",
	tailsdoll = "tailsdollLaughCooldown",
}
local LAUGH_ANIMATION_ID = "rbxassetid://115823399223215" -- dataStorage abilityAnimations.sonicExeLaugh (el del kit)
local LAUGH_ANIMATION_SPEED = 1.15 -- la misma velocidad con la que el kit la reproduce
local LAUGH_DEFAULT_DURATION = 4 -- s, si la animación no reporta su longitud
local laughTracks: { [Instance]: AnimationTrack } = {} -- risa en curso, lado servidor

-- si alguien quita el tag por fuera (aturdimiento, muerte, limpieza de ronda), la
-- animación del servidor también se detiene
CollectionService:GetInstanceRemovedSignal("laugh"):Connect(function(laughingCharacter)
	local track = laughTracks[laughingCharacter]
	if track then
		laughTracks[laughingCharacter] = nil
		if track.IsPlaying then
			pcall(function() track:Stop(0.2) end)
		end
	end
end)

function others.laugh(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local character: any = player.Character
	if not character or not character.Parent then
		return
	end

	if not isStudio then
		if not character:HasTag("exe") or not character:HasTag("in-game") then
			return
		end
	end

	if character:HasTag("dead") or character:HasTag("downed") or character:HasTag("stunned")
		or character:HasTag("grabbed") or character:HasTag("ragdolled") then
		return
	end

	local exeName = "sonicexe"
	if character:HasTag("kolossos") then
		exeName = "kolossos"
	elseif character:HasTag("tailsdoll") then
		exeName = "tailsdoll"
	end
	local cooldownName = LAUGH_COOLDOWN_NAMES[exeName]

	-- una risa por vez; cancelLaugh es la vía para cortarla
	if character:HasTag("laugh") then
		return
	end
	if cooldowns.isOnCooldown(player, cooldownName) then
		return
	end

	character:AddTag("laugh")

	-- 3) sonido para todos (creación al vuelo solo si el rig no trae el suyo)
	local createdSound: Sound? = nil
	if not soundEffects.playSound(player, "laugh") then
		createdSound = soundEffects.createSound(player, "laugh", {
			soundId = LAUGH_SOUND_IDS[exeName] or LAUGH_SOUND_IDS.sonicexe,
			volume = 1,
		})
		if createdSound then
			Debris:AddItem(createdSound, 15) -- autolimpieza cuando la risa ha terminado de sonar
			soundEffects.playSound(player, "laugh")
		end
	end

	-- 4) animación replicada: la ven los demás jugadores
	local track: AnimationTrack? = nil
	pcall(function()
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
		if animator then
			local animation = Instance.new("Animation")
			animation.AnimationId = LAUGH_ANIMATION_ID
			local loadedTrack = animator:LoadAnimation(animation)
			loadedTrack:Play(0.2, 1, LAUGH_ANIMATION_SPEED)
			track = loadedTrack
		end
	end)
	if track then
		laughTracks[character] = track
	end

	-- 5) duración = la de la animación (si el motor ya la conoce) o 4 s
	local duration = LAUGH_DEFAULT_DURATION
	if track then
		local waited = 0
		while track.Length <= 0 and waited < 1 do
			task.wait(0.1)
			waited += 0.1
		end
		if track.Length > 0 then
			duration = math.clamp(track.Length / LAUGH_ANIMATION_SPEED, 0.5, 12)
		end
	end

	task.delay(duration, function()
		if laughTracks[character] == track then
			laughTracks[character] = nil
		end
		if track and track.IsPlaying then
			pcall(function() track:Stop(0.2) end)
		end
		if character and character.Parent and character:HasTag("laugh") then
			character:RemoveTag("laugh")
		end
		-- el cooldown empieza cuando la risa termina (natural o cortada)
		if player.Parent then
			cooldowns.createCooldown(player, cooldownName, cooldownNames[3])
		end
	end)
end

function others.cancelLaugh(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local character: any = player.Character
	-- [S69] el kit hace eco con cancelLaugh justo después de que el servidor suelta el
	-- tag (y también tras un respawn): sin personaje no hay nada que hacer (antes
	-- esto erroraba con character nil)
	if not character or not character.Parent then
		return
	end
	if not isStudio then
		if not character:HasTag("exe") then
			return
		end
	end

	local cooldownName
	if character:HasTag("sonicexe") then
		cooldownName = "sonicExeLaughCooldown"
	elseif character:HasTag("kolossos") then
		cooldownName = "kolossosLaughCooldown"
	elseif character:HasTag("tailsdoll") then
		cooldownName = "tailsdollLaughCooldown"
	end

	if character and character.Parent and character:HasTag("laugh") then
		character:RemoveTag("laugh")
	end

	if cooldownName then
		cooldowns.createCooldown(player, cooldownName, cooldownNames[3]) 
	end
end

function others.cancelSpindash(player: Player): ()
	if not player or not player.Parent then
		return
	end

	local character = player.Character
	if not isStudio then
		if not character:HasTag("exe") then
			return
		end

		if not character:HasTag("sonicexe") then
			return
		end
	end

	endSonicSpindash(player)
	cooldowns.createCooldown(player, "sonicExeSpindashCooldown", cooldownNames[9])
end

function others.playSpindashSound(player: Player, soundType: string): ()
	if not player or not player.Parent then
		return
	end

	local character = player.Character
	if not isStudio then
		if not character:HasTag("exe") then
			return
		end

		if not character:HasTag("sonicexe") then
			return
		end
	end

	if soundType == "spindashCollision" then
		coroutine.wrap(function()
			local createdSound = soundEffects.createSound(player, "secondaryStun", {
				soundId = "rbxassetid://75419277489043",
				volume = 0.65,
				playbackSpeed = 1,
				playing = false,
				looped = false,
				rollOffMaxDistance = 10158.333,
				rollOffMinDistance = 35.554
			})

			if createdSound then
				createdSound:Play()
				wait(1)
				createdSound:Stop()
				createdSound:Destroy()
			end
		end)()
	end

	soundEffects.playSound(player, soundType)
end

function others.minionAttack(player: Player): ()
	task.delay(0.5, function() cooldowns.createCooldown(player, "knucklesPunchCooldown", cooldownNames[2]) end)
end

return others