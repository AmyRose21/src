--!strict
-- Server/game/abilities/knuckles.luau
-- Recodificado para mayor precisión en combate y arreglo de bloqueo fallido.

local knuckles = {}

-- // SERVICIOS //
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

-- // REFERENCIAS //
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local modules = ServerScriptService:FindFirstChild("modules")
local isStudio = game:GetService("RunService"):IsStudio()

-- // MÓDULOS //
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local replication = require(serverGameFolder:FindFirstChild("replication"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local cooldowns = require(modules:FindFirstChild("cooldowns"))

-- // CONSTANTES //
local COOLDOWNS = {
	PUNCH = 17,
	BLOCK = 21
}

local PUNCH = {
	DELAY = 0.25,
	RANGE = 12.5,
	KNOCKBACK = 45,
	DURATION = 0.5,
	POWER = Vector3.new(15000, 0, 15000),
	STUN_TIME = 2
}

local BLOCK_DURATION = 1.5

-- // VARIABLES DE ESTADO //
local activeBlocks = {} -- [Player] = tick() para validación de cancelación

-- // FUNCIONES INTERNAS //

-- Detectar objetivos eficientemente sin iterar todos los jugadores
local function getTargetsInRadius(origin: Vector3, radius: number, ignoreChar: Model)
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = {ignoreChar}
	overlapParams.MaxParts = 10 

	local parts = Workspace:GetPartBoundsInRadius(origin, radius, overlapParams)
	local foundTargets = {}
	local processedChars = {}

	for _, part in ipairs(parts) do
		local model = part.Parent
		if model and model:IsA("Model") and not processedChars[model] then
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				local player = Players:GetPlayerFromCharacter(model)
				--[NUEVO] Si es un jugador O si es el clon (decoy), lo agregamos como objetivo válido
				if player or model:HasTag("decoy") then
					processedChars[model] = true
					table.insert(foundTargets, player or model) -- Devuelve Player o Model
				end
			end
		end
	end
	return foundTargets
end




-- // HABILIDADES //

function knuckles.punch(player: Player): ()
	if not player or not player.Parent then return end
	
	if cooldowns.isOnCooldown(player, "knucklesPunchCooldown") then return end

	local character = player.Character
	if not character or not character.Parent then return end
	if not isStudio and not character:HasTag("knuckles") then return end

	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	-- Feedback visual inmediato (sonido swing manejado por cliente usualmente, pero aseguramos)
	-- soundEffects.playSound(player, 'swing') 

	-- Hyper-Armor (Invincibilidad) durante el golpe
	if not character:HasTag("invincibility") then
		character:AddTag("invincibility")
	end

	-- Retraso del golpe (Windup)
	task.delay(PUNCH.DELAY, function()
		if not character or not character.Parent then return end
		
		local hitSomething = false
		local origin = hrp.Position
		
		-- Detección Optimizada
		local potentialTargets = getTargetsInRadius(origin, PUNCH.RANGE, character)

		for _, target in ipairs(potentialTargets) do
			-- Detectamos si el target devuelto es Player o Model (El Clon)
			local targetPlayer = typeof(target) == "Instance" and target:IsA("Player") and target or nil
			local targetChar = targetPlayer and targetPlayer.Character or target
			
			if targetChar and (targetChar:HasTag("exe") or targetChar:HasTag("decoy")) then
				local targetHrp = targetChar:FindFirstChild("HumanoidRootPart")
				if targetHrp then
					-- [FIX BLOQUEO] Evaluar si el objetivo está bloqueando
					if targetChar:HasTag("blocking") then
						targetChar:RemoveTag("blocking")
						soundEffects.playSound(targetPlayer or targetChar, "blocked")
						
						-- Castigar a Knuckles por golpear un bloqueo
						local dir = (hrp.Position - targetHrp.Position).Unit
						if dir.Magnitude < 0.01 then dir = hrp.CFrame.LookVector end
						
						local knockbackInfo = {
							vector = dir * 45 + Vector3.new(0, 15, 0),
							duration = 0.5,
							power = Vector3.new(20000, 0, 20000)
						}
						stunning.ApplyStun(player, 1.5, targetChar, knockbackInfo)
						soundEffects.playSound(player, "stun")
						
						hitSomething = true
						break
					else
						local dir = (targetHrp.Position - origin).Unit
						if dir.Magnitude < 0.01 then dir = hrp.CFrame.LookVector end

						local knockbackInfo = {
							vector = dir * PUNCH.KNOCKBACK,
							duration = PUNCH.DURATION,
							power = PUNCH.POWER
						}

						-- Aplicar Efectos al EXE
						-- [EXE-IFRAME V2] Anti-toque: con el EXE en iframe la puerta central
						-- ya bloqueó daño/stun; aquí solo silenciamos el impacto.
						local _, exeWhiffed = stunning.ApplyStun(target, PUNCH.STUN_TIME, character, knockbackInfo, "KnucklesPunch")
						hitSomething = true
						
						soundEffects.stopSound(player, 'swing')
						if not exeWhiffed then
							soundEffects.playSound(player, 'hit')
							soundEffects.playSound(player, 'stun')
						end
						break 
					end
				end
			end
		end
		
		-- Limpieza de Hyper-Armor
		if character:HasTag("invincibility") then
			character:RemoveTag("invincibility")
		end
		
		-- Aplicar Cooldown
		cooldowns.createCooldown(player, "knucklesPunchCooldown", COOLDOWNS.PUNCH)
	end)
end

function knuckles.block(player: Player): ()
	if not player or not player.Parent then return end
	
	local character = player.Character
	if not character then return end
	
	if cooldowns.isOnCooldown(player, "knucklesBlockCooldown") then return end

	-- [FIX BLOQUEO] Añadir etiqueta inmediatamente
	if not character:HasTag("blocking") then
		character:AddTag("blocking")
	end
	
	soundEffects.playSound(player, 'blocking')
	
	-- Identificador único para este bloqueo
	local blockId = tick()
	activeBlocks[player] = blockId
	
	task.delay(BLOCK_DURATION, function()
		-- Solo cancelamos si este sigue siendo el bloqueo activo
		if activeBlocks[player] == blockId then
			local wasIgnored = false
			
			if character and character.Parent and character:HasTag("blocking") then
				character:RemoveTag("blocking")
				wasIgnored = true -- Si el tag sigue ahí, nadie golpeó el bloqueo
			end
			
			-- Reembolso parcial si el bloqueo fue inútil (Opcional, mejora gameplay)
			local finalCd = COOLDOWNS.BLOCK
			if wasIgnored then
				finalCd = finalCd * 0.7 -- 30% menos cooldown si fallaste
			end
			
			cooldowns.createCooldown(player, "knucklesBlockCooldown", finalCd)
		end
	end)
end

function knuckles.cancelPunch(player: Player): ()
	if not player or not player.Parent then return end
	
	local character = player.Character
	if character and character:HasTag("invincibility") then
		character:RemoveTag("invincibility")
	end
	
	cooldowns.createCooldown(player, "knucklesPunchCooldown", COOLDOWNS.PUNCH)
end

function knuckles.cancelBlock(player: Player): ()
	if not player or not player.Parent then return end
	
	local character = player.Character
	if character then
		-- Si cancelamos manualmente, quitamos el tag
		if character:HasTag("blocking") then
			character:RemoveTag("blocking")
		end
		
		if character:HasTag("invincibility") then
			character:RemoveTag("invincibility")
		end
	end
	
	-- Anular el timer automático
	activeBlocks[player] = nil
	
	-- Aplicar cooldown completo por cancelación manual/interrupción
	cooldowns.createCooldown(player, "knucklesBlockCooldown", COOLDOWNS.BLOCK)
	
	-- Asegurar que se quite cualquier stun residual si aplica
	stunning.forceRemoveStun(player)
end

return knuckles