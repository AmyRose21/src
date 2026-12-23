local shadow = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")

local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local modules = ServerScriptService:FindFirstChild("modules")

local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local replication = require(serverGameFolder:FindFirstChild("replication"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local cooldowns = require(modules:FindFirstChild("cooldowns"))

-- ==========================================
-- CONSTANTES Y CONFIGURACIÓN
-- ==========================================
local CONSTANTS = {
	HOMING_ATTACK_PRIME_DURATION = 5,
	HOMING_ATTACK_TIMER_NAME = "homingAttackTimer",

	CD_HOMING = 25,
	CD_HOMING_SHADY = 10,
	CD_BOOST = 30,

	HOMING_KNOCKBACK = 65,
	HOMING_KB_DURATION = 0.55,
	HOMING_STUN = 2,
	HOMING_STUN_SHADY = 3,

	BOOST_PUSH_KNOCKBACK = 70,
	BOOST_PUSH_KB_DURATION = 0.85,
	BOOST_PUSH_STUN = 2
}

-- ==========================================
-- FUNCIONES AUXILIARES
-- ==========================================
local function playShadowHomingSound(player: Player, soundType: string)
	local char = player.Character
	if not char then return end

	local isLilac = player:GetAttribute("SelectedShadySkin") == "Lilac" or char:HasTag("lilac")
	if isLilac then
		local torsoFolder = char:FindFirstChild("torso")
		local torso = torsoFolder and torsoFolder:FindFirstChild("torso")
		if torso then
			local customName = soundType .. "_Lilac"
			local customSfx = torso:FindFirstChild(customName)
			if not customSfx then
				customSfx = Instance.new("Sound")
				customSfx.Name = customName
				if soundType == 'homingAttackStart' then
					customSfx.SoundId = "rbxassetid://79988719989212"
				elseif soundType == 'homingAttack' then
					customSfx.SoundId = "rbxassetid://70743563978441"
				end
				customSfx.Volume = 2.5
				customSfx.RollOffMinDistance = 15
				customSfx.RollOffMaxDistance = 1000
				customSfx.Parent = torso
			end
			soundEffects.playSound(player, customName)
			return
		end
	end
	soundEffects.playSound(player, soundType)
end

local function applyStunToTarget(attackerPlayer: Player, attackerChar: Model, victimChar: Model, isShady: boolean, kbStrength: number, stunDuration: number, kbDuration: number, stunKey: string)
	local victimPlayer = Players:GetPlayerFromCharacter(victimChar)
	local targetEntity = victimPlayer or (victimChar:HasTag("decoy") and victimChar) or nil
	if not targetEntity then return end

	-- [EXE-IFRAME V2] Anti-toque: este golpe atraviesa de largo al EXE en
	-- iframe (el homing de Shadow es excepción y conecta normal).
	if stunning.ExeIframeBlocks(targetEntity, attackerChar, stunKey) then return end

	if victimChar:HasTag("blocking") then
		victimChar:RemoveTag("blocking")
		soundEffects.playSound(attackerPlayer, 'blocked')
	else
		local attackerHrp = attackerChar:FindFirstChild("HumanoidRootPart")
		local kbVec = attackerHrp and (attackerHrp.CFrame.LookVector * kbStrength) or Vector3.new(0, 0, 0)

		stunning.ApplyStun(targetEntity, stunDuration, attackerChar, {
			vector = kbVec,
			power = Vector3.new(20000, 0, 20000),
			duration = kbDuration
		}, stunKey)

		soundEffects.playSound(attackerPlayer, 'secondaryHomingAttackStun')
		soundEffects.playSound(attackerPlayer, 'homingAttackStun')
	end
end

-- ==========================================
-- HABILIDADES DE SHADOW / SHADY / LILAC
-- ==========================================
function shadow.homingAttack(player: Player): ()
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, CONSTANTS.HOMING_ATTACK_TIMER_NAME) then return end

	local character = player.Character
	if not character then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end

	if not game:GetService("RunService"):IsStudio() then
		if not character:HasTag("in-game") or (not character:HasTag("shadow") and not character:HasTag("lilac")) then return end
	end

	local displayPlayerFolder = displayPlayers:FindFirstChild(player.Name)
	if not displayPlayerFolder then return end
	if displayPlayerFolder:FindFirstChild(CONSTANTS.HOMING_ATTACK_TIMER_NAME) or character:GetAttribute("IsHomingAttackPrimed") then return end

	character:SetAttribute("IsHomingAttackPrimed", true)
	if not character:HasTag("invincibility") then
		character:AddTag("invincibility")
	end

	playShadowHomingSound(player, 'homingAttackStart')
	soundEffects.playSound(player, 'homingAttackStart')

	local homingTimer = Instance.new("IntValue")
	homingTimer.Name = CONSTANTS.HOMING_ATTACK_TIMER_NAME
	homingTimer.Value = CONSTANTS.HOMING_ATTACK_PRIME_DURATION
	homingTimer.Parent = displayPlayerFolder

	task.spawn(function()
		local timeLeft = CONSTANTS.HOMING_ATTACK_PRIME_DURATION
		while homingTimer and homingTimer.Parent and timeLeft > 0 do
			if not character or not character.Parent or not character:GetAttribute("IsHomingAttackPrimed") then
				break
			end
			task.wait(1)
			timeLeft -= 1
			if homingTimer and homingTimer.Parent then
				homingTimer.Value = timeLeft
			end
		end

		if homingTimer and homingTimer.Parent and timeLeft <= 0 then
			homingTimer:Destroy()
		end
	end)
end

function shadow.homingAttackState(player: Player, state: string): ()
	if not player or not player.Parent then return end
	local character = player.Character
	if not character then return end

	if state == "attacking" then
		replication.handleReplication(nil, "setHomingAttack", character)
		playShadowHomingSound(player, 'homingAttack')
		soundEffects.playSound(player, 'homingAttack')
	end
end

function shadow.homingAttackTarget(attackerPlayer: Player, victimCharacterModel: Model): ()
	if not attackerPlayer or not attackerPlayer.Parent or not victimCharacterModel or not victimCharacterModel.Parent then return end

	local attackerCharacter = attackerPlayer.Character
	if not attackerCharacter then return end

	if victimCharacterModel == attackerCharacter then return end
	if not (victimCharacterModel:HasTag("exe") or victimCharacterModel:HasTag("minion") or victimCharacterModel:HasTag("decoy")) then return end

	local isShady = attackerCharacter:GetAttribute("IsShady") == true
	local currentKnockbackStrength = isShady and (CONSTANTS.HOMING_KNOCKBACK * 1.5) or CONSTANTS.HOMING_KNOCKBACK
	local currentStunDuration = isShady and CONSTANTS.HOMING_STUN_SHADY or CONSTANTS.HOMING_STUN

	applyStunToTarget(
		attackerPlayer, 
		attackerCharacter, 
		victimCharacterModel, 
		isShady, 
		currentKnockbackStrength, 
		currentStunDuration, 
		CONSTANTS.HOMING_KB_DURATION, 
		"ShadowHoming"
	)

	replication.handleReplication(nil, "stopHomingAttack", attackerCharacter)
end

function shadow.boost(player: Player): ()
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, "shadowBoostCooldown") then return end

	local character = player.Character
	if not character then return end

	if not game:GetService("RunService"):IsStudio() then
		if not character:HasTag("in-game") or (not character:HasTag("shadow") and not character:HasTag("lilac")) then return end
	end

	if not character:HasTag("invincibility") then
		character:AddTag("invincibility")
	end

	soundEffects.playSound(player, 'dash')
	character:SetAttribute("IsBoosting", true)
end

function shadow.boostState(player: Player, state: string): ()
	if not player or not player.Parent then return end
	local character = player.Character
	if not character then return end

	if state == "landing" then
		character:SetAttribute("IsBoostLanding", true)
		soundEffects.playSound(player, 'landing')
	elseif state == "landed" then
		if character:HasTag("invincibility") then
			character:RemoveTag("invincibility")
		end
		replication.handleReplication(nil, "forcedLandingParticles", character)
		character:SetAttribute("IsBoostLanding", nil)
		soundEffects.playSound(player, 'forcedLanding')
	end
end

function shadow.boostPush(player: Player, charactersToPush: {Model}): ()
	if not player or not player.Parent then return end
	local attackerCharacter = player.Character
	if not attackerCharacter then return end
	local attackerHrp = attackerCharacter:FindFirstChild("HumanoidRootPart")
	if not attackerHrp then return end

	if typeof(charactersToPush) ~= "table" then return end

	for _, victimCharacterModel in ipairs(charactersToPush) do
		if victimCharacterModel and victimCharacterModel.Parent then
			if not (victimCharacterModel:HasTag("exe") or victimCharacterModel:HasTag("decoy")) then continue end

			local victimHrp = victimCharacterModel:FindFirstChild("HumanoidRootPart")
			if victimHrp then
				local direction = (victimHrp.Position - attackerHrp.Position).Unit
				if direction.Magnitude < 0.1 then direction = attackerHrp.CFrame.LookVector end

				local victimPlayer = Players:GetPlayerFromCharacter(victimCharacterModel)
				local targetEntity = victimPlayer or (victimCharacterModel:HasTag("decoy") and victimCharacterModel) or nil

				if targetEntity and not stunning.ExeIframeBlocks(targetEntity, attackerCharacter, "ShadowBoost") then -- [EXE-IFRAME V2] anti-toque
					if victimCharacterModel:HasTag("blocking") then
						victimCharacterModel:RemoveTag("blocking")
						soundEffects.playSound(player, 'blocked')
					else
						stunning.ApplyStun(targetEntity, CONSTANTS.BOOST_PUSH_STUN, attackerCharacter, {
							vector = direction * CONSTANTS.BOOST_PUSH_KNOCKBACK,
							power = Vector3.new(20000, 0, 20000),
							duration = CONSTANTS.BOOST_PUSH_KB_DURATION
						}, "ShadowBoost")
						soundEffects.playSound(player, 'hit')
					end
				end
			end
		end
	end
end

function shadow.cancelHomingAttack(player: Player): ()
	if not player or not player.Parent then return end
	local character = player.Character

	if character and character.Parent then
		if character:HasTag("invincibility") then
			character:RemoveTag("invincibility")
		end
		character:SetAttribute("IsHomingAttackPrimed", nil)
	end

	local isShady = character and character:GetAttribute("IsShady") == true
	local cooldownTime = isShady and CONSTANTS.CD_HOMING_SHADY or CONSTANTS.CD_HOMING
	cooldowns.createCooldown(player, "shadowHomingAttackCooldown", cooldownTime)

	soundEffects.stopSound(player, 'homingAttackStart')
end

function shadow.cancelBoost(player: Player): ()
	if not player or not player.Parent then return end
	local character = player.Character

	if character and character.Parent then
		if character:HasTag("invincibility") then
			character:RemoveTag("invincibility")
		end
		character:SetAttribute("IsBoosting", nil)
		character:SetAttribute("IsBoostLanding", nil)
	end

	cooldowns.createCooldown(player, "shadowBoostCooldown", CONSTANTS.CD_BOOST)
end

return shadow