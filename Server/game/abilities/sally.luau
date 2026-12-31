local sally = {}
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local remoteFolder = ReplicatedStorage:WaitForChild("remotes")
local localStorage = ReplicatedStorage:WaitForChild("localStorage")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local globalFolder = ServerScriptService:FindFirstChild("global")
local modules = ServerScriptService:FindFirstChild("modules")
local signalsFolder = globalFolder:FindFirstChild("signals")
local isStudio = RunService:IsStudio()
local forceRemoveShield = signalsFolder:FindFirstChild("forceRemoveShield")
local replication = require(serverGameFolder:FindFirstChild("replication"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local cooldowns = require(modules.cooldowns)
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
-- [S72 · SPEED LEDGER] los aumentos de velocidad de los escudos van por multiplicadores con
-- caducidad (Server/modules/speedEffects.luau); la velocidad base ya no se escribe a mano.
local speedEffects = require(modules:FindFirstChild("speedEffects"))

local CONSTANTS = {
	HP_SELF_NORMAL = 45,
	HP_SELF_LMS = 60,
	HP_SHARED = 30,
	DUR_SELF_NORMAL = 7,
	DUR_SELF_LMS = 12,
	DUR_SHARED = 7,
	CD_SHIELD = 25,
	CD_SHARE = 25,
	EFFECT_WALK_BUFF = 10,
	EFFECT_RUN_BUFF = 20,
	TRAP_RADIUS = 15,
	WATER_IMPACT_RADIUS = 16
}

local ACTION_LIMITS = {
	["shield"] = 1,
	["fireShield"] = 2,
	["waterShield"] = 3
}

local activeShields = {} -- [UserId] = "shieldName"
local shieldActionCounts = {} -- [UserId] = number
local abilitiesRemote = remoteFolder:FindFirstChild("abilities")

local function isLMSMode(): boolean
	return ReplicatedStorage:GetAttribute("LMSActive") == true
end

local function handleShieldBreak(
	playerInstanceForRemote: Player,
	shieldName: string,
	shieldHealthInstance: IntValue?,
	cooldownPlayer: Player,
	cooldownNameStr: string,
	cooldownDuration: number
)
	local finalDuration = cooldownDuration
	if cooldownPlayer.Character and cooldownPlayer.Character:HasTag("sallytrue") then
		finalDuration = 10
	end
	cooldowns.createCooldown(cooldownPlayer, cooldownNameStr, finalDuration)

	local character = cooldownPlayer.Character
	activeShields[cooldownPlayer.UserId] = nil
	shieldActionCounts[cooldownPlayer.UserId] = nil

	local targetCharacter = playerInstanceForRemote.Character
	if targetCharacter and character then
		replication.handleReplication(nil, "cancel shield", targetCharacter, {shieldName, character})
	end

	if cooldownNameStr == "sallyShieldCooldown" then
		abilitiesRemote:FireClient(playerInstanceForRemote, "deactivateShield")
	elseif cooldownNameStr == "sallyShieldShareCooldown" then
		abilitiesRemote:FireClient(cooldownPlayer, "deactivateShieldShare")
	end

	if shieldHealthInstance and shieldHealthInstance.Parent then
		shieldHealthInstance:Destroy()
	end
end

function sally.activateShield(player: Player, shieldName: string)
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, "sallyShieldCooldown") then return end

	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	-- [SEGURIDAD FIX-2] Solo Sally (normal/true/spect) tiene escudo. Antes:
	-- cualquier personaje (¡incluso un EXE!) podía dárselo gratis.
	if not isStudio and not character:HasTag("sally") and not character:HasTag("sallytrue") and not character:HasTag("sallyspect") then return end

	-- [SEGURIDAD FIX-2] Whitelist de nombres (nada de strings libres del
	-- cliente llegando a replication.handleReplication).
	local SHIELD_WHITELIST = { ["shield"] = true, ["fireShield"] = true, ["waterShield"] = true }
	if type(shieldName) ~= "string" or not SHIELD_WHITELIST[shieldName] then return end

	local displayer = displayPlayers:FindFirstChild(player.Name)
	if not displayer or displayer:FindFirstChild("shieldHealth") then return end

	local isLMS = isLMSMode()
	local sallyShieldHealth = Instance.new("IntValue")
	sallyShieldHealth.Value = isLMS and CONSTANTS.HP_SELF_LMS or CONSTANTS.HP_SELF_NORMAL
	sallyShieldHealth.Name = "shieldHealth"
	sallyShieldHealth.Parent = displayer

	soundEffects.playSound(player, "devicePressed")
	activeShields[player.UserId] = shieldName
	shieldActionCounts[player.UserId] = 0

	task.spawn(function()
		local duration = isLMS and CONSTANTS.DUR_SELF_LMS or CONSTANTS.DUR_SELF_NORMAL
		abilitiesRemote:FireClient(player, "shield", duration)
		replication.handleReplication(nil, shieldName, character, character)

		while duration > 0 do
			if not sallyShieldHealth or not sallyShieldHealth.Parent or sallyShieldHealth.Value <= 0 then
				handleShieldBreak(player, shieldName, sallyShieldHealth, player, "sallyShieldCooldown", CONSTANTS.CD_SHIELD)
				return
			end
			if shieldName == "waterShield" then
				local hp = displayer:FindFirstChild("health")
				if hp and hp.Value > 0 and hp.Value < hp:GetAttribute("maxHealth") then
					hp.Value = math.min(hp.Value + 1, hp:GetAttribute("maxHealth"))
				end
			end
			duration -= 1
			task.wait(1)
		end
		if sallyShieldHealth and sallyShieldHealth.Parent then
			handleShieldBreak(player, shieldName, sallyShieldHealth, player, "sallyShieldCooldown", CONSTANTS.CD_SHIELD)
		end
	end)
end

function sally.shieldShare(player: Player, otherPlayerCharacter: Model, shieldName: string)
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, "sallyShieldShareCooldown") then return end

	-- [SEGURIDAD FIX-2] Validación dura de lo que llega del cliente.
	if typeof(otherPlayerCharacter) ~= "Instance" or not otherPlayerCharacter:IsA("Model") then return end
	if type(shieldName) ~= "string" then return end
	local SHIELD_WHITELIST = { ["shield"] = true, ["fireShield"] = true, ["waterShield"] = true }
	if not SHIELD_WHITELIST[shieldName] then return end

	-- [SEGURIDAD FIX-2] Solo Sally (normal/true/spect) puede compartir escudo.
	local callerChar = player.Character
	if not isStudio and callerChar and not callerChar:HasTag("sally") and not callerChar:HasTag("sallytrue") and not callerChar:HasTag("sallyspect") then return end

	local otherPlayer = Players:GetPlayerFromCharacter(otherPlayerCharacter)
	if not otherPlayer or otherPlayerCharacter:HasTag("exe") then return end

	local targetDisplayer = displayPlayers:FindFirstChild(otherPlayer.Name)
	if not targetDisplayer or targetDisplayer:FindFirstChild("shieldHealth") then return end

	soundEffects.playSound(player, "devicePressed")
	local sallyShieldHealth = Instance.new("IntValue")
	sallyShieldHealth.Value = CONSTANTS.HP_SHARED
	sallyShieldHealth.Name = "shieldHealth"
	sallyShieldHealth.Parent = targetDisplayer

	-- [S72 · SPEED LEDGER] Buff de velocidad 26/45 (x1.625 caminar, x1.5 correr) durante 2.5 s.
	-- Antes escribia 26/45 en stats y los "restauraba" a 16/30 con un callback condicionado:
	-- si un golpe del EXE (-5/-10 y luego +5/+10) se cruzaba con el buff, la suma
	-- posterior dejaba la velocidad alta para siempre (speed permanente). Ahora la base no
	-- se toca: el multiplicador caduca solo y no hay nada que restaurar. Un segundo
	-- escudo compartido en menos de 2.5 s renueva el mismo id (no se apila).
	local function applySharedSpeed(targetP)
		speedEffects.apply(targetP, "sallyShieldShare", { walk = 26 / 16, run = 45 / 30, duration = 2.5 })
	end

	applySharedSpeed(player)
	applySharedSpeed(otherPlayer)

	task.spawn(function()
		local duration = CONSTANTS.DUR_SHARED
		abilitiesRemote:FireClient(otherPlayer, "shield", duration)
		replication.handleReplication(nil, shieldName, otherPlayerCharacter, player.Character)

		while duration > 0 do
			if not sallyShieldHealth or sallyShieldHealth.Value <= 0 then
				handleShieldBreak(otherPlayer, shieldName, sallyShieldHealth, player, "sallyShieldShareCooldown", CONSTANTS.CD_SHARE)
				return
			end
			duration -= 1
			task.wait(1)
		end
		if sallyShieldHealth then
			handleShieldBreak(otherPlayer, shieldName, sallyShieldHealth, player, "sallyShieldShareCooldown", CONSTANTS.CD_SHARE)
		end
	end)
end

function sally.doShieldActionEffect(player: Player)
	if not player or not player.Parent then return end
	local character = player.Character
	if not character then return end
	if not isStudio and not character:HasTag("sally") and not character:HasTag("sallytrue") and not character:HasTag("sallyspect") then return end

	local activeShieldName = activeShields[player.UserId]
	if not activeShieldName then return end

	local currentUses = shieldActionCounts[player.UserId] or 0
	local maxUses = ACTION_LIMITS[activeShieldName] or 1
	if currentUses >= maxUses then return end

	shieldActionCounts[player.UserId] = currentUses + 1
	local isLMS = isLMSMode()
	local buffDuration = (activeShieldName == "shield") and (isLMS and 4 or 3) or (isLMS and 3 or 2)

	if character:GetAttribute("ShieldBoostActive") then return end
	character:SetAttribute("ShieldBoostActive", true)

	-- [S72 · SPEED LEDGER] el impulso de la accion del escudo (26/50 = x1.625 caminar,
	-- x1.667 correr) tambien va por multiplicador con caducidad: nada que restaurar.
	speedEffects.apply(player, "sallyShieldAction", { walk = 26 / 16, run = 50 / 30, duration = buffDuration })

	character:AddTag("invincibility")

	local boostId = tick()
	character:SetAttribute("LatestKeepActiveBoostId", boostId)

	task.delay(buffDuration, function()
		if character and character.Parent and character:GetAttribute("LatestKeepActiveBoostId") == boostId then
			character:SetAttribute("ShieldBoostActive", nil)
			if character:HasTag("invincibility") then
				character:RemoveTag("invincibility")
			end
		end
	end)

	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local centerPos = hrp.Position

	if activeShieldName == "fireShield" and isLMS then
		for _, enemy in ipairs(CollectionService:GetTagged("exe")) do
			local eHrp = enemy:FindFirstChild("HumanoidRootPart")
			if eHrp and (eHrp.Position - centerPos).Magnitude <= CONSTANTS.TRAP_RADIUS then
				local enemyPlayer = Players:GetPlayerFromCharacter(enemy)
				if enemyPlayer and not stunning.ExeIframeBlocks(enemyPlayer, character, nil) then -- [EXE-IFRAME V2] anti-toque
					local kbVec = (eHrp.Position - centerPos).Unit * 70
					local kbInfo = {
						vector = kbVec + Vector3.new(0, 10, 0),
						duration = 0.5,
						power = Vector3.new(30000, 30000, 30000)
					}
					stunning.ApplyStun(enemyPlayer, 1.5, character, kbInfo)
					enemy:SetAttribute("IsBurned", true)
					task.delay(3, function()
						if enemy then
							enemy:SetAttribute("IsBurned", nil)
						end
					end)
					soundEffects.playSound(player, "fire")
					soundEffects.playSound(player, "hit")
				end
			end
		end
	elseif activeShieldName == "waterShield" then
		local displayer = displayPlayers:FindFirstChild(player.Name)
		if displayer then
			if displayer:FindFirstChild("slashBleedout") then
				displayer.slashBleedout:Destroy()
			end
		end
		for _, tag in ipairs({"bleeding", "slashBleedout", "slashing"}) do
			if character:HasTag(tag) then
				character:RemoveTag(tag)
			end
		end
		for _, enemy in ipairs(CollectionService:GetTagged("exe")) do
			local eHrp = enemy:FindFirstChild("HumanoidRootPart")
			if eHrp and (eHrp.Position - centerPos).Magnitude <= CONSTANTS.WATER_IMPACT_RADIUS then
				local enemyPlayer = Players:GetPlayerFromCharacter(enemy)
				if enemyPlayer and not enemy:HasTag("stunned") and not enemy:HasTag("invincibility") and not stunning.ExeIframeBlocks(enemyPlayer, character, nil) then -- [EXE-IFRAME V2] anti-toque
					local kbDir = (eHrp.Position - centerPos).Unit
					if kbDir.Magnitude < 0.1 then
						kbDir = hrp.CFrame.LookVector
					end
					local kbInfo = {
						vector = kbDir * 40 + Vector3.new(0, 10, 0),
						duration = 0.5,
						power = Vector3.new(20000, 20000, 20000)
					}
					stunning.ApplyStun(enemyPlayer, 2.5, character, kbInfo)
					soundEffects.playSound(player, "hit")
					soundEffects.playSound(enemyPlayer, "stun")
					replication.handleReplication(nil, "waterSplash", hrp.CFrame)
				end
			end
		end
	end
	replication.handleReplication(nil, "doShieldActionEffect", character, activeShieldName)
	soundEffects.playSound(player, "devicePressed")
end

-- [SALLY SPECTER FIX] The client fires "playShieldSound" when the shield animation reaches its
-- "pressed" marker (abilities/abilityBasics/sally/shield). The dispatcher (game/abilities/init)
-- has always called sally.playShieldSound here, but the function never existed: every shield
-- press of every Sally (normal / true / Specter) threw "attempt to call a nil value" on the
-- server. Nothing extra is played ON PURPOSE: the owner already hears her own click on that
-- marker (torso.devicePressed, client side) and activateShield replicates the sound to
-- everybody when the shield starts. To make the other players hear the marker click as well,
-- replace the body with:  soundEffects.playSound(player, "devicePressed")
function sally.playShieldSound(player: Player)
	if not player or not player.Parent then return end
	if not player.Character then return end
end

forceRemoveShield.Event:Connect(function(player: Player)
	if not player or not player.Parent then return end
	local displayer = displayPlayers:FindFirstChild(player.Name)
	local shieldHealth = displayer and displayer:FindFirstChild("shieldHealth")
	if not shieldHealth then return end

	local activeShieldName = activeShields[player.UserId]
	if activeShieldName then
		handleShieldBreak(player, activeShieldName, shieldHealth, player, "sallyShieldCooldown", CONSTANTS.CD_SHIELD)
	end
end)

return sally