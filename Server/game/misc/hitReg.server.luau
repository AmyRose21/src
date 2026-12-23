local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")

local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local assetFolder = ServerStorage:FindFirstChild("assets")
local globalFolder = ServerScriptService:FindFirstChild("global")
local signalsFolder = globalFolder:FindFirstChild("signals")
local remotes = ReplicatedStorage:WaitForChild("remotes")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local gamemodeValue = settingsDisplay:WaitForChild("gamemode")

local rounds = require(serverGameFolder:FindFirstChild("rounds"))
local stun = require(serverGameFolder:FindFirstChild("stunning"))
local replication = require(serverGameFolder:FindFirstChild("replication"))
local guiModule = require(serverGameFolder:FindFirstChild("gui"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local tortureState = require(serverGameFolder:FindFirstChild("tortureState")) -- [TD-TORTURA] vida sombra del subconsciente

local hitRegRemote = remotes:WaitForChild("hitReg")

local CONSTANTS = {
	MAX_VALID_HIT_DISTANCE = 25,
	HIT_COOLDOWN_DURATION = 0.3,
	GRAB_COOLDOWN_DURATION = 0.3,
	KNOCKBACK_ON_BLOCK_DURATION = 1.5,
	KNOCKBACK_ON_BLOCK_MAGNITUDE = 45,
	KNOCKBACK_ON_BLOCK_POWER = Vector3.new(30000, 0, 30000),
	BLOCK_STUN_DURATION = 0.35,
	BUZZSAW_HIT_INTERVAL = 25
}

local DAMAGE_VALUES = {
	sonicexe = 45,
	kolossos = 65,
	kolossos_grab = 15,
	tailsdoll = 40,
	exe = 15,
	minion = 15,
	turret_minion_damage = 34
}

local DAMAGE_RESISTANCE = {
	metalsonic = { Normal = 0.50, LMS = 0.75, Super = 0.80 },
	default    = { Normal = 0.00, LMS = 0.50, Super = 0.20 }
}

local R6_STANDARD_PART_NAMES = {
	["Head"] = true, ["Torso"] = true, ["Left Arm"] = true, ["Right Arm"] = true,
	["Left Leg"] = true,["Right Leg"] = true, ["HumanoidRootPart"] = true
}

local grabCooldown: { [Player]: number } = {}
local hitCooldown: { [number]: number } = {}
local playersInBleedout: { [number]: boolean } = {}
local damageCoroutines: { [number]: thread } = {}
local playersWithSpeedBoost: { [number]: boolean } = {}
local activeWelds: { [Model]: {any} } = {}

local function calculateAttackDamage(attackerChar: Model, targetChar: Model): number
	local damage = 0
	if attackerChar:HasTag("sonicexe") then
		damage = DAMAGE_VALUES.sonicexe
	elseif attackerChar:HasTag("kolossos") then
		if attackerChar:HasTag("canGrabPunch") then
			damage = DAMAGE_VALUES.kolossos_grab
		else
			damage = DAMAGE_VALUES.kolossos
		end
	elseif attackerChar:HasTag("tailsdoll") then
		damage = DAMAGE_VALUES.tailsdoll
	elseif attackerChar:HasTag("exe") then
		damage = DAMAGE_VALUES.exe
	elseif attackerChar:HasTag("minion") then
		damage = DAMAGE_VALUES.minion
	end

	local damageMultiplier = attackerChar:GetAttribute("DamageDealtReduced") and 0.5 or 1
	damage = damage * damageMultiplier

	local resistanceProfile = DAMAGE_RESISTANCE["default"]
	if targetChar:HasTag("metalsonic") then
		resistanceProfile = DAMAGE_RESISTANCE["metalsonic"]
	end

	local reduction = resistanceProfile.Normal
	local isLMS = ReplicatedStorage:GetAttribute("LMSActive") == true

	if targetChar:HasTag("HorrorLMS") then
		reduction = 0.20
	elseif isLMS then
		reduction = resistanceProfile.LMS
	elseif targetChar:HasTag("Super") then
		reduction = resistanceProfile.Super
	end

	return damage * (1 - reduction)
end

local function ApagarAura(character)
	local highlight = character:FindFirstChild("AtaqueHighlight")
	if highlight then highlight:Destroy() end
end

local function handleBlockInteraction(attackerChar: Model, targetChar: Model, attackerPlayer: Player, targetPlayer: Player, storedAttackerPos: Vector3?)
	targetChar:RemoveTag("blocking")

	if targetChar:GetAttribute("IsAmyPrime") == true or targetChar:GetAttribute("DivaDoll") == true then
		ApagarAura(targetChar) -- Apagamos aura protectora

		local targetTorsoFolder = targetChar:FindFirstChild("torso")
		local targetTorso = (targetTorsoFolder and targetTorsoFolder:FindFirstChild("torso")) or targetChar:FindFirstChild("HumanoidRootPart")
		if targetTorso then
			local blockSfx = Instance.new("Sound")
			blockSfx.SoundId = "rbxassetid://4516507682"
			blockSfx.Volume = 3.5
			blockSfx.RollOffMaxDistance = 250
			blockSfx.Parent = targetTorso
			blockSfx:Play()
			Debris:AddItem(blockSfx, 2)
			replication.handleReplication(nil, "playSound", targetChar, blockSfx)
		end

		local highlight = targetChar:FindFirstChild("AtaqueHighlight")
		if highlight then
			highlight.FillTransparency = 0
			task.delay(0.15, function()
				if highlight then highlight.FillTransparency = 0.8 end
			end)
		end

		local atkRoot = attackerChar:FindFirstChild("HumanoidRootPart")
		local tgtRoot = targetChar:FindFirstChild("HumanoidRootPart")

		if atkRoot and tgtRoot then
			local exp = Instance.new("Explosion")
			exp.BlastRadius = 0
			exp.Position = atkRoot.Position
			exp.Parent = workspace

			local s = Instance.new("Sound")
			s.SoundId = "rbxassetid://116037707937664"
			s.Volume = 2.5
			s.Parent = atkRoot
			s:Play()
			Debris:AddItem(s, 3)

			local horizontalDir = (atkRoot.Position - tgtRoot.Position).Unit
			local flatDir = Vector3.new(horizontalDir.X, 0, horizontalDir.Z)
			if flatDir.Magnitude < 0.01 then flatDir = tgtRoot.CFrame.LookVector end
			flatDir = flatDir.Unit

			local kbVector = (flatDir * 135) + Vector3.new(0, 45, 0)
			local kbInfo = {
				vector = kbVector,
				duration = 0.35, -- Impulso inicial corto
				power = Vector3.new(50000, 40000, 50000),
				bypassTween = true -- Inercia libre
			}
			stun.ApplyStun(attackerPlayer, CONSTANTS.BLOCK_STUN_DURATION + 2.55, targetPlayer, kbInfo, "KnucklesCounter")
			stun.Ragdoll(attackerPlayer, 1)
		else
			stun.ApplyStun(attackerPlayer, CONSTANTS.BLOCK_STUN_DURATION + 2.55, targetPlayer, nil, "KnucklesCounter")
		end
	else
		-- [BLOQUEO NORMAL DE KNUCKLES] - Conserva el frenado suave
		soundEffects.playSound(targetPlayer, "blocked")
		soundEffects.playSound(targetPlayer, "secondaryBlocked")
		local attackerHrp = attackerChar:FindFirstChild("HumanoidRootPart") :: BasePart
		local targetHrp = targetChar:FindFirstChild("HumanoidRootPart") :: BasePart
		-- [FIX]: Error tipográfico "attackerHrpand" eliminado. ¡M1 vuelve a funcionar!
		local attackerPos = storedAttackerPos or (attackerHrp and attackerHrp.Position)
		if attackerPos and targetHrp then
			local survivorToExeDir = (attackerPos - targetHrp.Position).Unit
			local exeToSurvivorDir = (targetHrp.Position - attackerPos).Unit
			stun.ApplyStun(targetPlayer, CONSTANTS.KNOCKBACK_ON_BLOCK_DURATION, attackerPlayer, {
				vector = exeToSurvivorDir * CONSTANTS.KNOCKBACK_ON_BLOCK_MAGNITUDE,
				duration = CONSTANTS.KNOCKBACK_ON_BLOCK_DURATION,
				power = CONSTANTS.KNOCKBACK_ON_BLOCK_POWER
			})
			stun.ApplyStun(attackerPlayer, CONSTANTS.BLOCK_STUN_DURATION + 2.55, targetPlayer, {
				vector = survivorToExeDir * CONSTANTS.KNOCKBACK_ON_BLOCK_MAGNITUDE,
				duration = CONSTANTS.KNOCKBACK_ON_BLOCK_DURATION,
				power = CONSTANTS.KNOCKBACK_ON_BLOCK_POWER
			}, "KnucklesCounter")
		end
	end
end

local function handleTurretDamage(attackerChar: Model, turret: Model)
	local turretSettings = turret:FindFirstChild("settings")
	if not turretSettings then return end

	local turretHealth = turretSettings:FindFirstChild("health") :: NumberValue
	local turretFunctional = turretSettings:FindFirstChild("functional") :: BoolValue
	if not turretHealth then return end

	local damage = 0
	if attackerChar:HasTag("minion") then
		local damageMult = attackerChar:GetAttribute("DamageDealtReduced") and 0.5 or 1
		damage = DAMAGE_VALUES.turret_minion_damage * damageMult

		if turretFunctional and turretFunctional.Value == false then return end

		turretHealth.Value -= damage
		replication.handleReplication(nil, "damageTurret", turret)

		if turretHealth.Value <= 0 then
			turretHealth.Value = 0
			if turretFunctional then turretFunctional.Value = false end
			soundEffects.playTurretSound(turret, 'destroyed')
			replication.handleReplication(nil, "explodeTurret", turret)
			turret.Name = "destroyedTurret"
			turret:RemoveTag("turret")
		end
	else
		turretHealth.Value = 0
		if turretFunctional then turretFunctional.Value = false end
		replication.handleReplication(nil, "damageTurret", turret)
		replication.handleReplication(nil, "explodeTurret", turret)
		turret.Name = "destroyedTurret"
		turret:AddTag("destroyedTurret")
		turret:RemoveTag("turret")

		local base = turret:FindFirstChild("base")
		if base and base:FindFirstChild("welds") then base.welds:Destroy() end

		soundEffects.playTurretSound(turret, 'fireSound')
		task.delay(5, function()
			soundEffects.playTurretSound(turret, 'destroyed')
			if turret and turret.Parent then turret:Destroy() end
		end)
	end
end

local function initiateGrab(attackerPlayer: Player, targetPlayer: Player, attackerChar: Model, targetChar: Model, initialDamage: number)
	if not grabCooldown[attackerPlayer] then grabCooldown[attackerPlayer] = 0 end
	if os.clock() - grabCooldown[attackerPlayer] < CONSTANTS.GRAB_COOLDOWN_DURATION then return end
	grabCooldown[attackerPlayer] = os.clock()

	if targetChar:HasTag("CarryingAmy") then
		local sonicModule = require(game.ServerScriptService.game.abilities.sonic)
		if sonicModule and sonicModule.peelOutDrop then
			sonicModule.peelOutDrop(targetPlayer)
		end
	end

	local grabberDisplay = displayPlayers:FindFirstChild(attackerPlayer.Name)
	local targetDisplay = displayPlayers:FindFirstChild(targetPlayer.Name)
	if not grabberDisplay or not targetDisplay then return end

	if grabberDisplay:FindFirstChild("grabbing") or targetDisplay:FindFirstChild("grabbed") or targetDisplay:FindFirstChild("grabbing") then return end

	local shieldHealth = targetDisplay:FindFirstChild("shieldHealth") :: IntValue
	if shieldHealth and shieldHealth.Value > 0 then
		shieldHealth.Value = 0
		shieldHealth:Destroy()
		return
	end

	local torso = attackerChar:FindFirstChild("torso")
	local grabPart = torso and torso:FindFirstChild("grabPart")

	local targetNeck = nil
	local realTorso = targetChar:FindFirstChild("Torso")
	if realTorso then targetNeck = realTorso:FindFirstChild("Neck") end
	if not targetNeck then
		local folderTorso = targetChar:FindFirstChild("torso")
		targetNeck = folderTorso and folderTorso:FindFirstChild("neck")
	end

	if not (torso and grabPart and targetNeck) then return end

	if not attackerChar:HasTag("canGrabPunch") then attackerChar:AddTag("canGrabPunch") end

	local grabbingVal = Instance.new("BoolValue", grabberDisplay); grabbingVal.Name = "grabbing"; grabbingVal.Value = true
	local grabbedVal = Instance.new("BoolValue", targetDisplay); grabbedVal.Name = "grabbed"; grabbedVal.Value = true
	attackerChar:AddTag("grabbing")
	targetChar:AddTag("grabbed")

	local targetHum = targetChar:FindFirstChild("Humanoid") :: Humanoid
	if targetHum then targetHum.PlatformStand = true end

	for name, _ in pairs(R6_STANDARD_PART_NAMES) do
		local part = targetChar:FindFirstChild(name) :: BasePart
		if part then part.Massless = true end
	end

	local grabMotor = Instance.new("Motor6D")
	grabMotor.Name = targetPlayer.Name
	grabMotor.Part0 = grabPart
	grabMotor.Part1 = targetNeck
	if targetChar:HasTag("eggman") then
		grabMotor.C0 = CFrame.new(0, -4, -4) * CFrame.Angles(-math.rad(-80), math.rad(180), math.rad(180))
	else
		grabMotor.C0 = CFrame.new(0, 0, 0)
	end
	grabMotor.Parent = grabPart

	Debris:AddItem(grabMotor, 999)
	Debris:AddItem(grabbingVal, 999)
	Debris:AddItem(grabbedVal, 999)

	local isGrabbing = true
	local function cleanupGrab()
		if not isGrabbing then return end
		isGrabbing = false
		if attackerChar.Parent then attackerChar:RemoveTag("grabbing"); attackerChar:RemoveTag("canGrabPunch") end
		if targetChar.Parent then targetChar:RemoveTag("grabbed") end
		if grabbingVal.Parent then grabbingVal:Destroy() end
		if grabbedVal.Parent then grabbedVal:Destroy() end
		if grabMotor.Parent then grabMotor:Destroy() end
		if targetHum and targetHum.Parent then targetHum.PlatformStand = false end
		if targetChar.Parent then
			for name, _ in pairs(R6_STANDARD_PART_NAMES) do
				local part = targetChar:FindFirstChild(name) :: BasePart
				if part then part.Massless = false end
			end
		end
	end

	local conns = {}
	local function disconnectAll() for _, c in pairs(conns) do c:Disconnect() end end
	conns[1] = attackerPlayer.AncestryChanged:Connect(function(_, p) if not p then cleanupGrab(); disconnectAll() end end)
	conns[2] = targetPlayer.AncestryChanged:Connect(function(_, p) if not p then cleanupGrab(); disconnectAll() end end)
	conns[3] = Players.PlayerRemoving:Connect(function(p) if p == attackerPlayer or p == targetPlayer then cleanupGrab(); disconnectAll() end end)

	task.spawn(function()
		local damageMult = attackerChar:GetAttribute("DamageDealtReduced") and 0.5 or 1
		while isGrabbing do
			if not (attackerPlayer.Parent and targetPlayer.Parent and attackerChar.Parent and targetChar.Parent) then cleanupGrab(); break end

			local targetStats = displayPlayers:FindFirstChild(targetPlayer.Name)
			if not targetStats then cleanupGrab(); break end

			local tHealth = targetStats:FindFirstChild("health") :: NumberValue
			local tBlood = targetStats:FindFirstChild("blood") :: NumberValue
			if targetChar:HasTag("dead") or targetStats:GetAttribute("isDead") then cleanupGrab(); break end
			if targetChar:HasTag("recentlyRevived") then cleanupGrab(); break end
			if targetChar:HasTag("heatWaveTarget") or attackerChar:HasTag("heatWaveTarget") then cleanupGrab(); break end

			if not grabMotor.Parent then cleanupGrab(); break end

			local stunCheck = guiModule.getPlayerStats(targetPlayer, {"stunned"})
			if attackerChar:HasTag("stunned") or (stunCheck and stunCheck.stunned) then cleanupGrab(); break end

			if tHealth and tHealth.Value > 0 then
				tHealth.Value = math.max(0, tHealth.Value - (5 * damageMult))
				task.wait(1)
			elseif tBlood and tBlood.Value > 0 then
				tBlood.Value = math.max(0, tBlood.Value - (3 * damageMult))
				task.wait(0.35)
			else
				cleanupGrab(); break
			end
		end
		disconnectAll()
	end)
end

local function handleSlashAttack(attackerPlayer: Player, targetPlayer: Player, attackerChar: Model, targetChar: Model, damageMult: number)
	soundEffects.playSound(attackerPlayer, "slash")

	-- [TD-TORTURA MENTAL] Slash dentro del subconsciente: daño plano a la
	-- vida sombra (sin bleedout real, que escribiría la vida de verdad).
	if tortureState.hasShadow(targetPlayer) then
		replication.handleReplication(targetPlayer, "hitAnimation")
		replication.handleReplication(targetPlayer, "setHurtFrame")
		replication.handleReplication(nil, "bloodyHitParticles", targetChar)
		tortureState.damageShadow(targetPlayer, 30)
		return
	end
	replication.handleReplication(targetPlayer, "hitAnimation")

	local targetDisplay = displayPlayers:FindFirstChild(targetPlayer.Name)
	if not targetDisplay or targetDisplay:FindFirstChild("slashBleedout") then return end

	local shieldHealth = targetDisplay:FindFirstChild("shieldHealth") :: IntValue
	local blocked = false
	if shieldHealth and shieldHealth.Value > 0 then
		if shieldHealth.Value >= 1 then
			shieldHealth.Value -= 1
			blocked = true
		else
			shieldHealth.Value = 0
		end
		if shieldHealth.Value <= 0 then shieldHealth:Destroy() end
	end
	if blocked then return end

	replication.handleReplication(targetPlayer, "setHurtFrame")
	replication.handleReplication(nil, "bloodyHitParticles", targetChar)

	local bleedVal = Instance.new("BoolValue", targetDisplay)
	bleedVal.Name = "slashBleedout"
	targetChar:AddTag("slashBleedout")
	targetChar:AddTag("bleeding")

	local hitGui = targetPlayer.PlayerGui
	local statsConfig = hitGui and hitGui:FindFirstChild("stats")
	if statsConfig then
		local currentWalk = statsConfig:GetAttribute("walkingSpeed") or 16
		local currentRun = statsConfig:GetAttribute("runningSpeed") or 25
		guiModule.changePlayerStats(targetPlayer, {
			walkingSpeed = currentWalk - 5,
			runningSpeed = currentRun - 10
		})
	end

	playersInBleedout[targetPlayer.UserId] = true
	damageCoroutines[targetPlayer.UserId] = task.spawn(function()
		while playersInBleedout[targetPlayer.UserId] and bleedVal.Parent do
			if targetChar:HasTag("dead") or targetDisplay:GetAttribute("isDead") then break end
			local tHealth = targetDisplay:FindFirstChild("health") :: NumberValue
			if not tHealth or tHealth.Value <= 0 then break end

			-- [TD-TORTURA MENTAL] Bleedout que empezó fuera: si el objetivo fue
			-- arrastrado al subconsciente, el tick va a su vida sombra.
			if tortureState.hasShadow(targetPlayer) then
				tortureState.damageShadow(targetPlayer, 1 * damageMult)
				task.wait(0.085)
				continue
			end

			local dmg = 1 * damageMult

			local evasionMeter = targetDisplay:FindFirstChild("evasionMeter") :: NumberValue
			if evasionMeter and evasionMeter.Value > 0 then
				local absorb = math.min(evasionMeter.Value, dmg)
				evasionMeter.Value -= absorb
				dmg -= absorb
			end

			local sShield = targetDisplay:FindFirstChild("shieldHealth") :: IntValue
			if sShield and sShield.Value > 0 then
				local absorb = math.min(sShield.Value, dmg)
				sShield.Value -= absorb
				dmg = 0
				if sShield.Value <= 0 then sShield:Destroy() end
			end

			if dmg > 0 then
				local tempHealth = tHealth:GetAttribute("temporalHealth") or 0
				if tempHealth > 0 then
					local absorbed = math.min(tempHealth, dmg)
					tHealth:SetAttribute("temporalHealth", tempHealth - absorbed)
					dmg -= absorbed
				end
				if dmg > 0 then
					tHealth.Value -= dmg
				end
			end
			task.wait(0.085)
		end
		if targetPlayer and targetPlayer.Parent and playersInBleedout[targetPlayer.UserId] then
			local sStats = targetPlayer.PlayerGui:FindFirstChild("stats")
			if sStats then
				local currentWalk = sStats:GetAttribute("walkingSpeed") or 11
				local currentRun = sStats:GetAttribute("runningSpeed") or 15
				guiModule.changePlayerStats(targetPlayer, {
					walkingSpeed = currentWalk + 5,
					runningSpeed = currentRun + 10
				})
			end
		end
		playersInBleedout[targetPlayer.UserId] = nil
	end)

	bleedVal.AncestryChanged:Connect(function()
		if not bleedVal.Parent then playersInBleedout[targetPlayer.UserId] = nil end
	end)
end

local function processDamageEffect(playerWhoHit: Player, attackerChar: Model, targetChar: Model, weaponRange: number, storedAttackerPos: Vector3?)
	if not playerWhoHit or not playerWhoHit.Parent or not attackerChar or not targetChar then return end

	local targetPlayer = Players:GetPlayerFromCharacter(targetChar)
	local attackDamage = calculateAttackDamage(attackerChar, targetChar)
	local damageMultiplier = attackerChar:GetAttribute("DamageDealtReduced") and 0.5 or 1

	-- [TD-TORTURA MENTAL] Objetivo arrastrado al subconsciente: el daño va a
	-- su vida sombra; la barra que ven los demás no se mueve hasta el final
	-- del efecto (o hasta que quede incapacitado, que se refleja al instante).
	if targetPlayer and tortureState.hasShadow(targetPlayer) then
		local redirectedDamage = (attackDamage or 0) * damageMultiplier
		if redirectedDamage > 0 then
			local attackerDisplay = displayPlayers:FindFirstChild(playerWhoHit.Name)
			if attackerDisplay then
				local dmgVal = attackerDisplay:FindFirstChild("stats") and attackerDisplay.stats:FindFirstChild("damage") :: NumberValue
				if dmgVal then
					dmgVal.Value += redirectedDamage
				end
			end
			replication.handleReplication(targetPlayer, "hitAnimation")
			replication.handleReplication(targetPlayer, "setHurtFrame")
			replication.handleReplication(nil, "bloodyHitParticles", targetChar)
			tortureState.damageShadow(targetPlayer, redirectedDamage)
		end
		return
	end

	local attackerHrp = attackerChar:FindFirstChild("HumanoidRootPart") :: BasePart
	local attackerPos = storedAttackerPos or (attackerHrp and attackerHrp.Position)

	if attackerChar:HasTag("vanilla") then
		if targetPlayer and attackerChar:HasTag("canGrabExe") then
			local vanillaModule = require(game.ServerScriptService.game.abilities.vanilla)
			vanillaModule.initiateGrab(playerWhoHit, targetPlayer, attackerChar, targetChar)
			return
		end
	end

	if attackerChar:HasTag("kolossos") then
		if targetPlayer and attackerChar:HasTag("canGrab") and attackerChar:HasTag("grabCheck") then
			local targetDisplay = displayPlayers:FindFirstChild(targetPlayer.Name)
			local evasionMeter = targetDisplay and targetDisplay:FindFirstChild("evasionMeter")

			if evasionMeter and evasionMeter.Value >= 45 then
				evasionMeter.Value -= 45
				attackerChar:RemoveTag("canGrab")
				attackerChar:RemoveTag("grabCheck")
				soundEffects.createSound(playerWhoHit, "miss", { soundId = "rbxassetid://4612375233" }):Play()
				replication.handleReplication(nil, "evadeAnimation", targetChar)
				return
			end

			local grabDamage = DAMAGE_VALUES.kolossos_grab * damageMultiplier
			initiateGrab(playerWhoHit, targetPlayer, attackerChar, targetChar, grabDamage)
			return
		end
	end

	if targetPlayer and attackerChar:HasTag("canHit") and attackerChar:HasTag("slashing") and attackerChar:HasTag("tailsdoll") then
		local targetDisplay = displayPlayers:FindFirstChild(targetPlayer.Name)
		local evasionMeter = targetDisplay and targetDisplay:FindFirstChild("evasionMeter")

		if evasionMeter and evasionMeter.Value > 0 then
			evasionMeter.Value = math.max(0, evasionMeter.Value - 30)
			attackerChar:RemoveTag("canHit")
			soundEffects.createSound(playerWhoHit, "miss", { soundId = "rbxassetid://4612375233" }):Play()
			replication.handleReplication(nil, "evadeAnimation", targetChar)
			return
		end
		handleSlashAttack(playerWhoHit, targetPlayer, attackerChar, targetChar, damageMultiplier)
		return
	end

	if targetPlayer and attackDamage > 0 then
		local attackerDisplay = displayPlayers:FindFirstChild(playerWhoHit.Name)
		local targetDisplay = displayPlayers:FindFirstChild(targetPlayer.Name)

		if attackerDisplay then
			local dmgVal = attackerDisplay:FindFirstChild("stats") and attackerDisplay.stats:FindFirstChild("damage") :: NumberValue
			if dmgVal then dmgVal.Value += attackDamage end
		end

		if targetDisplay then
			local healthValue = targetDisplay:FindFirstChild("health") :: NumberValue
			local shieldHealth = targetDisplay:FindFirstChild("shieldHealth") :: IntValue
			local evasionMeter = targetDisplay:FindFirstChild("evasionMeter") :: NumberValue
			local remainingDamage = attackDamage

			if evasionMeter and evasionMeter.Value > 0 then
				local evaCost = remainingDamage
				evasionMeter.Value = math.max(0, evasionMeter.Value - evaCost)
				remainingDamage = 0
				if attackerChar:HasTag("canHit") then attackerChar:RemoveTag("canHit") end
				replication.handleReplication(nil, "evadeAnimation", targetChar)
			end

			if shieldHealth and shieldHealth.Value > 0 then
				shieldHealth.Value -= remainingDamage
				remainingDamage = 0
				if shieldHealth.Value <= 0 then shieldHealth:Destroy() end
			end

			if remainingDamage > 0 and healthValue then
				local tempHealth = healthValue:GetAttribute("temporalHealth") or 0
				if tempHealth > 0 then
					local absorbed = math.min(tempHealth, remainingDamage)
					healthValue:SetAttribute("temporalHealth", tempHealth - absorbed)
					remainingDamage -= absorbed
				end
			end

			if remainingDamage > 0 then
				replication.handleReplication(targetPlayer, "hitAnimation")
				if healthValue then
					healthValue.Value = math.max(0, healthValue.Value - remainingDamage)
				end

				replication.handleReplication(targetPlayer, "setHurtFrame")
				replication.handleReplication(nil, "bloodyHitParticles", targetChar)

				task.spawn(function()
					pcall(function()
						local torsoFolder = attackerChar:FindFirstChild("torso")
						local torsoPart = torsoFolder and torsoFolder:FindFirstChild("torso")
						local soundToPlay = nil

						if torsoPart then
							if attackerChar:HasTag("minion") then
								soundToPlay = torsoPart:FindFirstChild("minionHit")
							else
								soundToPlay = torsoPart:FindFirstChild("hit")
							end
						end

						if soundToPlay then
							local pitch = 1
							if targetChar:HasTag("metalsonic") and attackerChar:HasTag("kolossos") then pitch = 0.75 end
							soundEffects.createSound(playerWhoHit, "hit", {
								soundId = soundToPlay.SoundId,
								playbackSpeed = pitch,
								volume = soundToPlay.Volume
							}):Play()
						end
					end)
				end)

				local wounds = targetChar:FindFirstChild("wounds")
				if wounds then
					for _, w in ipairs(wounds:GetChildren()) do
						if w:IsA("Part") and w.Transparency == 1 then w.Transparency = 0 break end
					end
				end

				if not attackerChar:HasTag("minion") then
					if not playersWithSpeedBoost[targetPlayer.UserId] then
						local isGrabbed = targetDisplay:FindFirstChild("grabbed")
						if not isGrabbed then
							playersWithSpeedBoost[targetPlayer.UserId] = true
							task.spawn(function()
								targetChar:AddTag("invincibility")
								targetChar:AddTag("iframes")

								local hitGui = targetPlayer.PlayerGui
								if hitGui and hitGui:FindFirstChild("stats") then
									local statsConfig = hitGui.stats
									local currentWalk = statsConfig:GetAttribute("walkingSpeed") or 16
									local currentRun = statsConfig:GetAttribute("runningSpeed") or 30

									guiModule.changePlayerStats(targetPlayer, {
										walkingSpeed = currentWalk + 6,
										runningSpeed = currentRun + 15
									})

									task.delay(7, function()
										if targetPlayer and targetPlayer.Parent then
											local liveStats = targetPlayer.PlayerGui:FindFirstChild("stats")
											if liveStats then
												local liveWalk = liveStats:GetAttribute("walkingSpeed") or 22
												local liveRun = liveStats:GetAttribute("runningSpeed") or 45
												guiModule.changePlayerStats(targetPlayer, {
													walkingSpeed = math.max(16, liveWalk - 6),
													runningSpeed = math.max(30, liveRun - 15)
												})
											end
										end
									end)
								end
								task.wait(7)
								if targetChar and targetChar.Parent then
									targetChar:RemoveTag("invincibility")
									targetChar:RemoveTag("iframes")
								end
								playersWithSpeedBoost[targetPlayer.UserId] = nil
							end)
						end
					end
				end
			end
		end
	else
		soundEffects.createSound(playerWhoHit, "miss", { soundId = "rbxassetid://4612375233" }):Play()
	end
end

local function executeHit(playerWhoHit: Player, hitObject: Model, clientDistance: any, isDelayedExecution: boolean, storedAttackerPos: Vector3?)
	local attackerChar = playerWhoHit.Character
	local targetChar = hitObject
	if attackerChar == targetChar then return end

	local attackerHrp = attackerChar:FindFirstChild("HumanoidRootPart") :: BasePart
	local targetHrp = targetChar:FindFirstChild("HumanoidRootPart") :: BasePart or targetChar.PrimaryPart
	if not attackerHrp or not targetHrp then return end

	local weaponRange = 13
	if attackerChar:HasTag("kolossos") then weaponRange = 17
	elseif attackerChar:HasTag("tailsdoll") then weaponRange = 15 end

	if targetChar:HasTag("iframes") or targetChar:HasTag("invincibility") then return end
	if targetChar:HasTag("downed") or targetChar:HasTag("dead") then return end
	if attackerChar:HasTag("stunned") then return end

	if gamemodeValue.Value == "teamVsTeam" then
		if (attackerChar:HasTag("team1") and targetChar:HasTag("team1")) or
			(attackerChar:HasTag("team2") and targetChar:HasTag("team2")) then
			return
		end
	end

	-- [EXE-IFRAME V2] ANTI-TOQUE: el melee básico pasa de largo sobre un EXE
	-- en iframe (de rodillas o de pie): ni daño, ni bloqueo consumido, ni
	-- sonidos, ni partículas. Las excepciones (Frontier/Specter de pie, etc.)
	-- viven dentro de ExeIframeBlocks; el "miss" lo pone la puerta central.
	if stun.ExeIframeBlocks(targetChar, attackerChar, nil) then
		return
	end

	if targetChar:GetAttribute("EpitaphActive") and not isDelayedExecution then
		local delayTime = 2.5 
		local capturedAttackerPos = attackerHrp.Position
		soundEffects.createSound(playerWhoHit, "miss", { soundId = "rbxassetid://4612375233" }):Play()

		task.delay(delayTime, function()
			if not targetChar or not targetChar.Parent or not attackerChar or not attackerChar.Parent then return end
			local newTargetHrp = targetChar:FindFirstChild("HumanoidRootPart")
			if newTargetHrp then
				local currentDistance = (newTargetHrp.Position - capturedAttackerPos).Magnitude
				if currentDistance <= (weaponRange + 8) then
					executeHit(playerWhoHit, targetChar, clientDistance, true, capturedAttackerPos)
				else
					replication.handleReplication(nil, "evadeAnimation", targetChar)
				end
			end
		end)
		return 
	end

	local attackerPosForCalc = isDelayedExecution and storedAttackerPos or attackerHrp.Position
	local targetPlayer = Players:GetPlayerFromCharacter(targetChar)
	if not targetPlayer and targetChar:HasTag("Dummy") and game:GetService("RunService"):IsStudio() then
		targetPlayer = _G.GetPlayerProxy(targetChar)
	end

	if targetPlayer and stun and targetChar:HasTag("blocking") then
		local isSalleBlock = false
		local failedSalleBlock = false
		local customHammer = targetPlayer:GetAttribute("CustomHammerName")

		if customHammer and string.lower(customHammer) == "salle" then
			local hammerOrientation = targetPlayer:GetAttribute("HammerOrientation") or "Front"

			local rawDir = attackerPosForCalc - targetHrp.Position
			local flatDir = Vector3.new(rawDir.X, 0, rawDir.Z)

			local dirToAttacker = targetHrp.CFrame.LookVector
			if flatDir.Magnitude >= 0.1 then
				dirToAttacker = flatDir.Unit
			end

			local dot = targetHrp.CFrame.LookVector:Dot(dirToAttacker)

			if hammerOrientation == "Front" and dot > 0.15 then
				isSalleBlock = true
			elseif hammerOrientation == "Back" and dot < -0.15 then
				isSalleBlock = true
			else
				failedSalleBlock = true
			end
		end

		if not failedSalleBlock then
			handleBlockInteraction(attackerChar, targetChar, playerWhoHit, targetPlayer, attackerPosForCalc)

			replication.handleReplication(targetPlayer, "hardBlock")

			if isSalleBlock then
				targetChar:AddTag("blocking")
			end
			return 
		end
	end

	if type(clientDistance) == "number" then
		if clientDistance > weaponRange + 5 then return end
	else
		clientDistance = (attackerPosForCalc - targetHrp.Position).Magnitude
	end

	local serverDist = (attackerPosForCalc - targetHrp.Position).Magnitude
	local attackerStats = displayPlayers:FindFirstChild(playerWhoHit.Name)
	local pingVal = attackerStats and attackerStats:FindFirstChild("ping")
	local attackerPing = pingVal and pingVal.Value or 100
	local maxPingSeconds = math.clamp(attackerPing, 0, 400) / 1000

	local targetSpeed = targetHrp.AssemblyLinearVelocity.Magnitude
	local desyncMargin = 30
	local maxServerTolerance = weaponRange + (targetSpeed * maxPingSeconds) + desyncMargin

	if serverDist > maxServerTolerance then return end

	if targetChar:HasTag("decoy") then
		-- [V22 CLON] Espejo FIEL: un puñetazo básico de superviviente hace 0 de
		-- daño contra el EXE real (solo suena "miss" y NADA baja de la barra)
		-- -> contra el clon debe pasar EXACTAMENTE lo mismo, o lo delataría.
		-- El daño de verdad llega por las habilidades, que ya se espejan en
		-- stunning.luau (stun.MirrorDecoyDamage).
		soundEffects.createSound(playerWhoHit, "miss", { soundId = "rbxassetid://4612375233" }):Play()
		return
	end

	if targetChar:HasTag("turret") then
		handleTurretDamage(attackerChar, targetChar)
		return
	end

	if attackerChar:HasTag("charging") and attackerChar:HasTag("kolossos") then return end

	processDamageEffect(playerWhoHit, attackerChar, targetChar, weaponRange, attackerPosForCalc)
end

hitRegRemote.OnServerEvent:Connect(function(playerWhoHit: Player, hitObject: Model, clientDistance: any)
	if not playerWhoHit or not hitObject or not playerWhoHit.Character then return end
	if not hitObject:IsA("Model") then return end -- [SEGURIDAD] higiene: hitObject siempre Model

	if not hitCooldown[playerWhoHit.UserId] then hitCooldown[playerWhoHit.UserId] = 0 end
	if os.clock() - hitCooldown[playerWhoHit.UserId] < CONSTANTS.HIT_COOLDOWN_DURATION then return end
	if playerWhoHit.Character:HasTag("stunned") then return end

	hitCooldown[playerWhoHit.UserId] = os.clock()

	executeHit(playerWhoHit, hitObject, clientDistance, false)
end)

Players.PlayerRemoving:Connect(function(player)
	hitCooldown[player.UserId] = nil
	if damageCoroutines[player.UserId] then task.cancel(damageCoroutines[player.UserId]) damageCoroutines[player.UserId] = nil end
	playersInBleedout[player.UserId] = nil
	playersWithSpeedBoost[player.UserId] = nil
	-- [FIX MEMORIA] grabCooldown usa claves Player: sin esto quedaba colgada
	-- por cada jugador que se desconectara en plena ronda.
	grabCooldown[player] = nil
end)
-- [NUEVO: PUENTE PURSUITCORE] ================================================
-- Senal "pursuitDamageRequested" (si-falta en global/signals). La dispara:
--   * pursuitHost (validador DealDamage) cuando un movimiento PursuitCore
--     (Quick Swing / Wingbeat / cualquier moveset copiado) golpea a alguien.
--   * healthBridge al capturar un Humanoid:TakeDamage hecho por un modulo
--     PursuitCore copiado sobre cualquier personaje.
-- El listener aplica EXACTAMENTE la misma cadena que executeHit:
-- evasion -> escudo -> temporalHealth -> health + heridas visibles +
-- setHurtFrame + hitAnimation. Cero logica nueva inventada: mismo orden,
-- mismos efectos, una sola resta por golpe.
-- ==============================================================================
do
	local existingSignal = signalsFolder:FindFirstChild("pursuitDamageRequested")
	if not existingSignal or not existingSignal:IsA("BindableEvent") then
		local ev = Instance.new("BindableEvent")
		ev.Name = "pursuitDamageRequested"
		ev.Parent = signalsFolder
	end
	local pursuitSignal = signalsFolder:FindFirstChild("pursuitDamageRequested") :: BindableEvent

	pursuitSignal.Event:Connect(function(playerWhoHit: Player?, targetChar: Model?, damageAmount: number?)
		if not playerWhoHit or not playerWhoHit.Parent then return end
		if not targetChar or not targetChar.Parent then return end
		if type(damageAmount) ~= "number" or damageAmount <= 0 then return end
		if targetChar == playerWhoHit.Character then return end

		local targetPlayer = Players:GetPlayerFromCharacter(targetChar)
		if not targetPlayer then return end

		-- victimas protegidas: mismo criterio que executeHit
		if targetChar:HasTag("iframes") or targetChar:HasTag("invincibility")
			or targetChar:HasTag("dead") or targetChar:HasTag("downed") then
			return
		end

		local attackerDisplay = displayPlayers:FindFirstChild(playerWhoHit.Name)
		local targetDisplay = displayPlayers:FindFirstChild(targetPlayer.Name)

		if attackerDisplay then
			local statsFolder = attackerDisplay:FindFirstChild("stats")
			if statsFolder then
				local dmgVal = statsFolder:FindFirstChild("damage")
				if dmgVal and dmgVal:IsA("NumberValue") then
					dmgVal.Value += damageAmount
				end
			end
		end

		if targetDisplay then
			local healthValue = targetDisplay:FindFirstChild("health")
			local shieldHealth = targetDisplay:FindFirstChild("shieldHealth")
			local evasionMeter = targetDisplay:FindFirstChild("evasionMeter")
			local remainingDamage = damageAmount

			-- 1) evasion (consume todo el golpe como en executeHit)
			if evasionMeter and evasionMeter.Value > 0 then
				local evaCost = remainingDamage
				evasionMeter.Value = math.max(0, evasionMeter.Value - evaCost)
				remainingDamage = 0
				if playerWhoHit.Character and playerWhoHit.Character:HasTag("canHit") then
					playerWhoHit.Character:RemoveTag("canHit")
				end
				replication.handleReplication(nil, "evadeAnimation", targetChar)
			end

			-- 2) escudo
			if shieldHealth and shieldHealth.Value > 0 then
				shieldHealth.Value -= remainingDamage
				remainingDamage = 0
				if shieldHealth.Value <= 0 then shieldHealth:Destroy() end
			end

			-- 3) temporalHealth
			if remainingDamage > 0 and healthValue then
				local tempHealth = healthValue:GetAttribute("temporalHealth") or 0
				if tempHealth > 0 then
					local absorbed = math.min(tempHealth, remainingDamage)
					healthValue:SetAttribute("temporalHealth", tempHealth - absorbed)
					remainingDamage -= absorbed
				end
			end

			-- 4) vida real + efectos (identico a executeHit)
			if remainingDamage > 0 then
				replication.handleReplication(targetPlayer, "hitAnimation")
				if healthValue then
					healthValue.Value = math.max(0, healthValue.Value - remainingDamage)
				end
				replication.handleReplication(targetPlayer, "setHurtFrame")
				replication.handleReplication(nil, "bloodyHitParticles", targetChar)

				local wounds = targetChar:FindFirstChild("wounds")
				if wounds then
					for _, w in ipairs(wounds:GetChildren()) do
						if w:IsA("Part") and w.Transparency == 1 then w.Transparency = 0 break end
					end
				end
			end
		end
	end)
end
