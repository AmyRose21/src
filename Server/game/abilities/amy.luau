local amy = {}
amy.internal = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

local remotesFolder = ReplicatedStorage:WaitForChild("remotes")
local abilityRemote = remotesFolder:WaitForChild("abilities")
local assetsFolder = ServerStorage:WaitForChild("assets")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local serverModulesFolder = ServerScriptService:FindFirstChild("modules")
local skinsFolder = ServerStorage:FindFirstChild("skins") and ServerStorage.skins:FindFirstChild("amy")

local cooldowns = require(serverModulesFolder:FindFirstChild("cooldowns"))
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local replication = require(serverGameFolder:FindFirstChild("replication"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local guiModule = require(serverGameFolder:FindFirstChild("gui"))
local AmyMusicManager = require(serverModulesFolder:FindFirstChild("AmyMusicManager"))

local isStudio = RunService:IsStudio()
local AMY_SUPER_COLOR = Color3.fromRGB(255, 190, 220)

local CONSTANTS = {
	COOLDOWN_SPIN = 27,
	COOLDOWN_ATTACK = 23,
	COOLDOWN_THROW = 20,
	COOLDOWN_ROLL = 15,
	COOLDOWN_ROLL_PRIME = 2,
	SPIN_TAG = "hammerSpinning",
	SPIN_STUN_DURATION = 1.25,
	SPIN_KNOCKBACK = 55,
	SPIN_KNOCKBACK_PRIME = 82.5,
	SPIN_KB_DURATION = 0.65,
	SPIN_RADIUS_PRIME = 45,
	ATTACK_STUN_EXE = 2,
	ATTACK_KNOCKBACK = 30,
	ATTACK_KB_DURATION = 0.25,
	ATTACK_RANGE = 13,
	ATTACK_ANGLE_DOT = 0.15,
	THROW_STUN = 3.75,
	THROW_KNOCKBACK = 135,
	THROW_KB_DURATION = 0.5,
	THROW_HIT_RADIUS = 4.5,
	THROW_STUN_PRIME = 5,
	THROW_KNOCKBACK_PRIME = 185,
	AURA_RANGE = 60,
	AURA_WALK_SPEED = 20,
	AURA_RUN_SPEED = 38
}

local COOLDOWN_NAMES = {
	SPIN = "amyHammerSpinCooldown",
	ATTACK = "amyHammerAttackCooldown",
	THROW = "amyHammerThrowCooldown",
	ROLL = "amyRollCooldown"
}

-- Función local para limpiar conexiones de forma segura y evitar fugas de memoria
local function cleanupConnections(conns)
	for _, conn in ipairs(conns) do
		if conn and typeof(conn) == "RBXScriptConnection" and conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(conns)
end

local function getNearestTarget(startPos: Vector3, range: number): Model?
	local nearestTarget = nil
	local nearestDist = range
	for _, target in ipairs(CollectionService:GetTagged("exe")) do
		if target:IsA("Model") and not target:HasTag("dead") and not target:HasTag("stunned") then
			local hrp = target:FindFirstChild("HumanoidRootPart")
			local hum = target:FindFirstChildOfClass("Humanoid")
			if hrp and hum and hum.Health > 0 then
				local dist = (hrp.Position - startPos).Magnitude
				if dist < nearestDist then
					nearestDist = dist
					nearestTarget = target
				end
			end
		end
	end
	return nearestTarget
end

local function applySuperAuraAtPosition(position: Vector3, ownerPlayer: Player, hammerRef: Model)
	if not ownerPlayer then return end
	if hammerRef and hammerRef:GetAttribute("AuraSpawned") then return end
	if hammerRef then hammerRef:SetAttribute("AuraSpawned", true) end

	local char = ownerPlayer.Character
	if not char or (not char:GetAttribute("IsSuperForm") and not AmyMusicManager.isSuper()) then return end

	local auraName = ownerPlayer.Name .. "_SuperAura"
	local oldAura = workspace:FindFirstChild(auraName)
	if oldAura then oldAura:Destroy() end

	local auraVisual = Instance.new("Part")
	auraVisual.Name = auraName
	auraVisual.Shape = Enum.PartType.Cylinder
	auraVisual.Color = AMY_SUPER_COLOR
	auraVisual.Material = Enum.Material.Neon
	auraVisual.Transparency = 0.85
	auraVisual.Anchored = true
	auraVisual.CanCollide = false
	auraVisual.Massless = true
	auraVisual.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	auraVisual.Parent = workspace
	Debris:AddItem(auraVisual, 45)

	TweenService:Create(auraVisual, TweenInfo.new(1.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.5, CONSTANTS.AURA_RANGE * 2, CONSTANTS.AURA_RANGE * 2)
	}):Play()

	local boostedPlayers = {}
	local lastHealTime = 0
	local loopConnection

	local function cleanupAuraEffects()
		if loopConnection then loopConnection:Disconnect() loopConnection = nil end
		if auraVisual and auraVisual.Parent then auraVisual:Destroy() end
		for plr, _ in pairs(boostedPlayers) do
			if plr and plr.Parent then
				guiModule.changePlayerStats(plr, { walkingSpeed = 16, runningSpeed = 30 })
			end
		end
		table.clear(boostedPlayers)
	end

	auraVisual.Destroying:Connect(cleanupAuraEffects)

	loopConnection = RunService.Heartbeat:Connect(function()
		if not auraVisual or not auraVisual.Parent then cleanupAuraEffects() return end
		local centerPos = auraVisual.Position
		local currentTime = tick()
		local currentInAura = {}

		for _, enemy in ipairs(CollectionService:GetTagged("exe")) do
			local hrp = enemy:FindFirstChild("HumanoidRootPart")
			if hrp and (hrp.Position - centerPos).Magnitude <= CONSTANTS.AURA_RANGE then
				local playerEnemy = Players:GetPlayerFromCharacter(enemy)
				if playerEnemy then
					guiModule.changePlayerStats(playerEnemy, { walkingSpeed = 16 * 0.8, runningSpeed = 40 * 0.8 }, 0.15)
					enemy:SetAttribute("DamageDealtReduced", true)
					enemy:SetAttribute("VulnerableStun", true)
				end
			else
				enemy:SetAttribute("DamageDealtReduced", nil)
				enemy:SetAttribute("VulnerableStun", nil)
			end
		end

		for _, survivor in ipairs(CollectionService:GetTagged("alive")) do
			local hrp = survivor:FindFirstChild("HumanoidRootPart")
			if hrp and (hrp.Position - centerPos).Magnitude <= CONSTANTS.AURA_RANGE then
				local plrSurvivor = Players:GetPlayerFromCharacter(survivor)
				if plrSurvivor then
					if currentTime - lastHealTime > 0.5 then
						local displayer = displayPlayers:FindFirstChild(plrSurvivor.Name)
						if displayer then
							local health = displayer:FindFirstChild("health")
							if health and health.Value < health:GetAttribute("maxHealth") then
								health.Value = math.min(health.Value + 2, health:GetAttribute("maxHealth"))
								replication.handleReplication(plrSurvivor, "healing", survivor)
							end
						end
					end
					if not boostedPlayers[plrSurvivor] then
						guiModule.changePlayerStats(plrSurvivor, { walkingSpeed = CONSTANTS.AURA_WALK_SPEED, runningSpeed = CONSTANTS.AURA_RUN_SPEED })
						boostedPlayers[plrSurvivor] = true
					end
					currentInAura[plrSurvivor] = true

					local pCds = cooldowns.getPlrCooldowns(plrSurvivor)
					if pCds then
						for name, _ in pairs(pCds) do
							cooldowns.decreaseCooldown(plrSurvivor, name, 0.03)
						end
					end
				end
			end
		end

		for plr, _ in pairs(boostedPlayers) do
			if not currentInAura[plr] then
				guiModule.changePlayerStats(plr, { walkingSpeed = 16, runningSpeed = 30 })
				boostedPlayers[plr] = nil
			end
		end

		if currentTime - lastHealTime > 0.5 then lastHealTime = currentTime end
	end)
end

-- ==========================================
-- SISTEMA DE MARTILLOS (SKINS Y AVATARES)
-- ==========================================
local function setupAvatarAsHammer(clone, isCustom, ownerPlayer)
	-- [v3] Preferencias leidas del Player DUENO (la Amy), la misma fuente
	-- que hitReg.luau usa para el bloqueo direccional. El original las leia
	-- del CLONE (que nunca las tiene) -> los ajustes DE ESPALDAS / T-POSE
	-- de la GUI no tenian ningun efecto real. Fallback: attr del modelo.
	local orientationPref = (ownerPlayer and ownerPlayer:GetAttribute("HammerOrientation")) or clone:GetAttribute("HammerOrientation") or "Front"
	local posePref = (ownerPlayer and ownerPlayer:GetAttribute("HammerPose")) or clone:GetAttribute("HammerPose") or "TPose"
	local hum = clone:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.PlatformStand = true
		hum.EvaluateStateMachine = false
	end

	for _, v in ipairs(clone:GetDescendants()) do
		if v:IsA("Script") or v:IsA("LocalScript") or v:IsA("BodyMover") or v:IsA("LinearVelocity") or v:IsA("AlignOrientation") then
			v:Destroy()
		elseif v:IsA("BasePart") then
			v.Anchored = false
			v.CanCollide = false
			v.CanTouch = false
			v.CanQuery = false
			v.Massless = true
			v.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0)
		elseif v:IsA("Motor6D") then
			local isHammerInternal = (v.Part0 and v.Part0:IsDescendantOf(clone)) and (v.Part1 and v.Part1:IsDescendantOf(clone))
			if not isHammerInternal then
				v.C0 = v.C0 * v.Transform
				v.Transform = CFrame.new()
			end
		end
	end

	local root = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
	if root then
		local lower = clone:FindFirstChild("lower") or Instance.new("Part")
		lower.Name = "lower"; lower.Size = Vector3.new(0.1, 0.1, 0.1); lower.Transparency = 1; lower.CanCollide = false; lower.Massless = true; lower.Parent = clone
		local hammerMain = clone:FindFirstChild("hammerMain") or Instance.new("Part")
		hammerMain.Name = "hammerMain"; hammerMain.Size = Vector3.new(2,4,2); hammerMain.Transparency = 1; hammerMain.CanCollide = false; hammerMain.Massless = true; hammerMain.Parent = clone
		local hammerHitbox = clone:FindFirstChild("hammerHitbox") or Instance.new("Part")
		hammerHitbox.Name = "hammerHitbox"; hammerHitbox.Size = Vector3.new(4,6,4); hammerHitbox.Transparency = 1; hammerHitbox.CanCollide = false; hammerHitbox.Massless = true; hammerHitbox.Parent = clone

		local angleOffset = (orientationPref == "Back") and CFrame.Angles(0, math.rad(180), 0) or CFrame.new()
		lower.CFrame = root.CFrame * CFrame.new(0, -1.5, 0) * angleOffset
		hammerMain.CFrame = root.CFrame
		hammerHitbox.CFrame = root.CFrame

		local w1 = Instance.new("WeldConstraint", lower); w1.Part0 = lower; w1.Part1 = root
		local w2 = Instance.new("WeldConstraint", hammerMain); w2.Part0 = hammerMain; w2.Part1 = root
		local w3 = Instance.new("WeldConstraint", hammerHitbox); w3.Part0 = hammerHitbox; w3.Part1 = root
		clone.PrimaryPart = root

		if posePref == "TPose" and not isCustom then
			-- [v3] T-pose unificado R6+R15: el original solo encontraba las
			-- articulaciones de R6 ("Torso" > "Right Shoulder" con espacio).
			-- Los rigs R15 (UpperTorso > "RightShoulder" sin espacio) se
			-- quedaban con los brazos caidos: el cuerpo-victima R15 se veia
			-- como media tabla hundida en la Amy. Ahora se busca la
			-- articulacion por nombre en todo el clone y se conserva su
			-- anclaje (C0.Position), solo se fuerza la rotacion a 90 grados.
			-- En R6 el resultado es identico al anterior.
			local function findJoint(name)
				local j = clone:FindFirstChild(name, true)
				if j and j:IsA("Motor6D") then return j end
				return nil
			end
			local rs = findJoint("Right Shoulder") or findJoint("RightShoulder")
			local ls = findJoint("Left Shoulder") or findJoint("LeftShoulder")
			if rs then rs.C0 = CFrame.new(rs.C0.Position) * CFrame.Angles(0, 0, math.rad(90)) end
			if ls then ls.C0 = CFrame.new(ls.C0.Position) * CFrame.Angles(0, 0, math.rad(-90)) end
		end
	end
	return clone
end

local function getSkinHammer(player: Player, assetType: "Hand" | "Projectile"): Model
	local defaultAsset = (assetType == "Hand") and assetsFolder:FindFirstChild("hammerHand") or assetsFolder:FindFirstChild("hammer")

	-- 1. Hammer Player
	local hammerPlayerName = player:GetAttribute("PlayerHammerName")
	if hammerPlayerName then
		local targetPlayer = Players:FindFirstChild(hammerPlayerName)
		if targetPlayer and targetPlayer.Character then
			local wasArchivable = targetPlayer.Character.Archivable
			targetPlayer.Character.Archivable = true
			local clone = targetPlayer.Character:Clone()
			targetPlayer.Character.Archivable = wasArchivable
			return setupAvatarAsHammer(clone, false, player) -- [v3] prefs del dueno
		end
	end

	-- 2. Custom Hammer
	local customHammerName = player:GetAttribute("CustomHammerName")
	if customHammerName then
		local collection = ServerStorage:FindFirstChild("HammerCollection")
		if collection then
			local targetHammer = collection:FindFirstChild(customHammerName)
			if targetHammer and targetHammer:IsA("Model") then
				if targetHammer:FindFirstChildOfClass("Humanoid") then
					return setupAvatarAsHammer(targetHammer:Clone(), true, player) -- [v3] prefs del dueno
				else
					local clone = targetHammer:Clone()
					for _, v in ipairs(clone:GetDescendants()) do
						if v:IsA("Script") or v:IsA("LocalScript") then v:Destroy() end
						if v:IsA("BasePart") then
							v.Anchored = false; v.CanCollide = false; v.CanTouch = false; v.CanQuery = false; v.Massless = true
							v.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0)
						end
					end
					local root = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart")
					if root then
						local lower = clone:FindFirstChild("lower") or Instance.new("Part")
						lower.Name = "lower"; lower.Size = Vector3.new(0.1, 0.1, 0.1); lower.Transparency = 1; lower.CanCollide = false; lower.Massless = true; lower.Parent = clone
						lower.CFrame = root.CFrame
						local w1 = Instance.new("WeldConstraint", lower); w1.Part0 = lower; w1.Part1 = root

						local hammerMain = clone:FindFirstChild("hammerMain") or Instance.new("Part")
						hammerMain.Name = "hammerMain"; hammerMain.Size = Vector3.new(2,4,2); hammerMain.Transparency = 1; hammerMain.CanCollide = false; hammerMain.Massless = true; hammerMain.Parent = clone
						hammerMain.CFrame = root.CFrame
						local w2 = Instance.new("WeldConstraint", hammerMain); w2.Part0 = hammerMain; w2.Part1 = root

						local hammerHitbox = clone:FindFirstChild("hammerHitbox") or Instance.new("Part")
						hammerHitbox.Name = "hammerHitbox"; hammerHitbox.Size = Vector3.new(4,6,4); hammerHitbox.Transparency = 1; hammerHitbox.CanCollide = false; hammerHitbox.Massless = true; hammerHitbox.Parent = clone
						hammerHitbox.CFrame = root.CFrame
						local w3 = Instance.new("WeldConstraint", hammerHitbox); w3.Part0 = hammerHitbox; w3.Part1 = root

						clone.PrimaryPart = root
						if assetType == "Projectile" then root.CFrame = root.CFrame * CFrame.Angles(math.rad(90), 0, 0) end
					end
					return clone
				end
			end
		end
	end

	-- 3. Spectr Hammer
	local character = player.Character
	if character and character:HasTag("amyspectr") then
		local spectrModel = ServerStorage:FindFirstChild("characters") and ServerStorage.characters:FindFirstChild("amyspectr")
		if spectrModel then
			local customHammer = spectrModel:FindFirstChild("arm1") and spectrModel.arm1:FindFirstChild("hammer")
			if customHammer then
				local clone = customHammer:Clone()
				if assetType == "Hand" and not clone:FindFirstChild("lower") then
					local lower = Instance.new("Part"); lower.Name = "lower"; lower.Size = Vector3.new(0.1, 0.1, 0.1)
					lower.Transparency = 1; lower.CanCollide = false; lower.Parent = clone
					if clone.PrimaryPart then
						lower.CFrame = clone.PrimaryPart.CFrame
						local w = Instance.new("WeldConstraint", lower); w.Part0 = lower; w.Part1 = clone.PrimaryPart
					end
				end
				return clone
			end
		end
	end

	-- 3.5 [LEGACY] Hammer del morph amylegacy (Amy TD 1.0): espejo de la
	-- rama Spectr. Con el dummy actualizado (Legacy/ARGON), arm1.hammer ya es
	-- un Model completo (lower/hammerMain/hammerHitbox) listo para clonar.
	if character and character:HasTag("amylegacy") then
		local charactersFolder = ServerStorage:FindFirstChild("characters")
		local legacyModel = if charactersFolder then charactersFolder:FindFirstChild("amylegacy") else nil
		if legacyModel then
			local legacyHammer = legacyModel:FindFirstChild("arm1") and legacyModel.arm1:FindFirstChild("hammer")
			if legacyHammer then
				local clone = legacyHammer:Clone()
				if assetType == "Hand" and not clone:FindFirstChild("lower") then
					local lower = Instance.new("Part"); lower.Name = "lower"; lower.Size = Vector3.new(0.1, 0.1, 0.1)
					lower.Transparency = 1; lower.CanCollide = false; lower.Parent = clone
					if clone.PrimaryPart then
						lower.CFrame = clone.PrimaryPart.CFrame
						local w = Instance.new("WeldConstraint", lower); w.Part0 = lower; w.Part1 = clone.PrimaryPart
					end
				end
				return clone
			end
		end
	end

	-- 4. Amy Skin Hammer
	local selectedSkin = player:GetAttribute("SelectedAmySkin")
	if selectedSkin and skinsFolder then
		local skinModel = skinsFolder:FindFirstChild(selectedSkin)
		if skinModel then
			local customHammer = skinModel:FindFirstChild("arm1") and skinModel.arm1:FindFirstChild("hammer")
			if customHammer then
				local clone = customHammer:Clone()
				if assetType == "Hand" and not clone:FindFirstChild("lower") then
					local lower = Instance.new("Part"); lower.Name = "lower"; lower.Size = Vector3.new(0.1, 0.1, 0.1)
					lower.Transparency = 1; lower.CanCollide = false; lower.Parent = clone
					if clone.PrimaryPart then
						lower.CFrame = clone.PrimaryPart.CFrame
						local w = Instance.new("WeldConstraint", lower); w.Part0 = lower; w.Part1 = clone.PrimaryPart
					end
				end
				return clone
			end
		end
	end

	-- 5. Default
	return defaultAsset:Clone()
end

function amy.internal.reEquipHammer(player: Player)
	local character = player.Character
	if not character or not (character:HasTag("amy") or character:HasTag("amylegacy") or character:HasTag("amyrosefrontier") or character:HasTag("amyspectr")) then return end

	local arm1 = character:FindFirstChild("arm1")
	if not arm1 then return end
	local handFolder = arm1:FindFirstChild("hand")
	local handMesh = handFolder and handFolder:FindFirstChild("hand")
	if not handMesh then return end

	local existingHammer = arm1:FindFirstChild("hammer")
	if existingHammer then existingHammer:Destroy() end

	local hammerToHand = getSkinHammer(player, "Hand")
	local part1Target = nil
	local isSpectr = character:HasTag("amyspectr")
	local motor6D = Instance.new("Motor6D")

	if isSpectr then
		part1Target = hammerToHand:FindFirstChild("hammerHitbox")
		motor6D.Name = "handleMain"
		motor6D.C0 = CFrame.new(-0.311, 0.054, 1.167) * CFrame.Angles(math.rad(0), math.rad(-95), math.rad(-85))
		motor6D.C1 = CFrame.new()
	else
		part1Target = hammerToHand:FindFirstChild("lower")
		motor6D.Name = "lower"
		motor6D.C0 = CFrame.new(-0.451, 0.014, -0.013) * CFrame.Angles(0, 0, math.rad(-90))
		motor6D.C1 = CFrame.new()
	end

	if not part1Target then
		hammerToHand:Destroy()
		motor6D:Destroy()
		return
	end

	motor6D.Part0 = handMesh
	motor6D.Part1 = part1Target
	motor6D.Parent = handMesh
	hammerToHand.Name = "hammer"
	hammerToHand.Parent = arm1

	abilityRemote:FireClient(player, "resetAbilities")
end

-- [FIX MARTILLO LANZADO] El rig del EXE (y su clon) guarda las partes
-- DENTRO de sub-modelos (arm1, torso, iris, pupils...): el viejo
-- hit:FindFirstAncestorOfClass("Model") devolvía ese sub-model SIN el
-- tag "exe" y el golpe se descartaba en silencio aunque el martillo
-- tocara al exe de lleno. Esto sube por los ancestros hasta dar con el
-- Model etiquetado de verdad (exe o decoy), sin importar el anidamiento.
local function findTaggedExeAncestor(inst: Instance): Model?
	local cur = inst
	while cur and cur ~= workspace do
		if cur:IsA("Model") and (cur:HasTag("exe") or cur:HasTag("decoy")) then
			return cur
		end
		cur = cur.Parent
	end
	return nil
end

function amy.internal.launchArcProjectile(instance: any, startPos: Vector3, targetPos: Vector3, arcHeight: number, duration: number, ignoreList: {Instance}, throwerPlayer: Player, onHitCharacterCallback: ((hitPart: BasePart, projectileInstance: Instance, attackingPlayer: Player) -> ())?, homingTarget: Model?)
	if not instance or not instance.Parent then return end
	local primary = instance:IsA("Model") and (instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart")) or instance
	if not primary then return end

	local isSpectr = throwerPlayer.Character and throwerPlayer.Character:HasTag("amyspectr")
	local att0 = Instance.new("Attachment", primary)
	att0.Position = Vector3.new(0, 3, 0)
	local att1 = Instance.new("Attachment", primary)
	att1.Position = Vector3.new(0, -3, 0)

	local trail = Instance.new("Trail", primary)
	trail.Attachment0 = att0
	trail.Attachment1 = att1
	trail.Color = ColorSequence.new(isSpectr and Color3.fromRGB(255, 150, 220) or Color3.fromRGB(255, 105, 180))
	trail.Lifetime = 0.35
	trail.MinLength = 0.1
	trail.LightEmission = 0.8
	trail.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})

	for _, part in ipairs(instance:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.Massless = false
		end
	end

	primary.CanCollide = true
	primary.CustomPhysicalProperties = PhysicalProperties.new(1, 0.4, 0.75, 1, 1)

	if throwerPlayer.Character then
		for _, charPart in ipairs(throwerPlayer.Character:GetDescendants()) do
			if charPart:IsA("BasePart") then
				local ncc = Instance.new("NoCollisionConstraint")
				ncc.Part0 = primary
				ncc.Part1 = charPart
				ncc.Parent = primary
			end
		end
	end

	local dir = (targetPos - startPos).Unit
	local throwSpeed = 130
	if instance:IsA("Model") then
		instance:PivotTo(CFrame.new(startPos, startPos + dir))
	else
		instance.CFrame = CFrame.new(startPos, startPos + dir)
	end

	primary.AssemblyLinearVelocity = (dir * throwSpeed) + Vector3.new(0, arcHeight * 2.2, 0)
	primary.AssemblyAngularVelocity = primary.CFrame.RightVector * 40 + primary.CFrame.LookVector * 15

	local hitTargets = {}
	local isSettled = false
	local startTime = tick()
	local conns = {}

	local function triggerImpact(hitPosition: Vector3)
		if isSettled then return end
		isSettled = true
		cleanupConnections(conns)

		primary.Anchored = true
		primary.CanCollide = false
		primary.AssemblyLinearVelocity = Vector3.zero
		primary.AssemblyAngularVelocity = Vector3.zero
		trail.Enabled = false

		local groundParams = RaycastParams.new()
		groundParams.FilterType = Enum.RaycastFilterType.Exclude
		groundParams.FilterDescendantsInstances = {instance, throwerPlayer.Character}
		local ray = workspace:Raycast(hitPosition + Vector3.new(0, 1, 0), Vector3.new(0, -100, 0), groundParams)
		local auraSpawnPos = ray and ray.Position or hitPosition
		local finalPosition = ray and (ray.Position + Vector3.new(0, 1.5, 0)) or hitPosition
		local uprightAngles = CFrame.Angles(math.rad(-90), 0, 0)
		if isSpectr then uprightAngles = CFrame.Angles(math.rad(90), 0, 0) end

		if instance:IsA("Model") then
			instance:PivotTo(CFrame.new(finalPosition) * uprightAngles)
		else
			instance.CFrame = CFrame.new(finalPosition) * uprightAngles
		end
		applySuperAuraAtPosition(auraSpawnPos, throwerPlayer, instance)
	end

	conns[1] = primary.Touched:Connect(function(hit)
		if isSettled then return end
		if not onHitCharacterCallback then return end
		-- [FIX] ignorar TODO descendiente de la lista (antes solo comparaba
		-- la instancia exacta y las partes del martillo/lanzador colaban)
		local ignored = false
		for _, ig in ipairs(ignoreList) do
			if hit == ig or (typeof(ig) == "Instance" and hit:IsDescendantOf(ig)) then
				ignored = true
				break
			end
		end
		if ignored then return end
		-- [FIX] ancestro etiquetado de verdad (rigs anidados del exe/decoy)
		local characterHit = findTaggedExeAncestor(hit)
		if characterHit and not hitTargets[characterHit] then
			local hrp = characterHit:FindFirstChild("HumanoidRootPart")
			-- [FIX] el rig del exe es GRANDE: puede tocarle una mano o la cola
			-- con la raíz a más de 8 studs. Vale la raíz cercana O haberle
			-- tocado una parte de verdad (el martillo voló contra él)
			local nearRoot = hrp and (hrp.Position - primary.Position).Magnitude <= CONSTANTS.THROW_HIT_RADIUS + 3.5
			local touchedPart = (hit.Position - primary.Position).Magnitude <= 9
			if hrp and (nearRoot or touchedPart) then
				hitTargets[characterHit] = true
				onHitCharacterCallback(hrp, instance, throwerPlayer)
				triggerImpact(primary.Position)
				return
			end
		end
	end)

	conns[2] = RunService.Heartbeat:Connect(function()
		if not instance or not instance.Parent or isSettled then
			cleanupConnections(conns)
			return
		end
		local currentPos = primary.Position

		if homingTarget and homingTarget.Parent then
			local targetHrp = homingTarget:FindFirstChild("HumanoidRootPart")
			if targetHrp then
				local homingDir = (targetHrp.Position - currentPos).Unit
				primary.AssemblyLinearVelocity = primary.AssemblyLinearVelocity:Lerp(homingDir * throwSpeed, 0.1)
			end
		end

		local elapsed = tick() - startTime

		-- [FIX MARTILLO LANZADO] Barrido de proximidad: Touched a veces no
		-- dispara con partes de rigs morfeados (CanCollide=false o física
		-- simulada por el cliente). Si el martillo pasa a menos de
		-- THROW_HIT_RADIUS+4 de un exe/decoy, el golpe cuenta IGUAL
		-- ("aunque el martillo lo toque, le duele"). hitTargets evita
		-- dobles golpes y triggerImpact limpia todo al primer impacto.
		if onHitCharacterCallback and elapsed > 0.05 then
			for _, hitTag in ipairs({"exe", "decoy"}) do
			for _, targetChar in ipairs(CollectionService:GetTagged(hitTag)) do
				if typeof(targetChar) == "Instance" and targetChar:IsA("Model")
					and targetChar.Parent and not hitTargets[targetChar]
					and not targetChar:HasTag("invincibility") then
					local targetHrp = targetChar:FindFirstChild("HumanoidRootPart")
					if targetHrp and (targetHrp.Position - currentPos).Magnitude <= CONSTANTS.THROW_HIT_RADIUS + 4 then
						hitTargets[targetChar] = true
						onHitCharacterCallback(targetHrp, instance, throwerPlayer)
						triggerImpact(primary.Position)
						return
					end
				end
			end
			end
		end

		if elapsed > 0.8 and primary.AssemblyLinearVelocity.Magnitude < 5 then
			triggerImpact(currentPos)
		elseif elapsed > 8 then
			triggerImpact(currentPos)
		end
	end)
end

-- ==========================================
-- HABILIDADES DE AMY
-- ==========================================
function amy.amyBoost(player: Player): ()
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, "amyBoostCooldown") then return end
	local character = player.Character
	if not character then return end
	if not isStudio and not (character:HasTag("amy") or character:HasTag("amylegacy") or character:HasTag("amyrosefrontier") or character:HasTag("amyspectr")) then return end

	abilityRemote:FireAllClients(player, "activateAmyBoost")
	replication.handleReplication(nil, "activateAmyBoostGhost", character)

	task.spawn(function()
		character:AddTag("speedBoostEnabled")
		if not character:HasTag("iframes") then
			character:AddTag("iframes")
			character:AddTag("invincibility")
		end
		task.wait(20)
		if not character or not character.Parent then return end
		character:RemoveTag("speedBoostEnabled")
		if character:HasTag("iframes") then character:RemoveTag("iframes") end
		if character:HasTag("invincibility") then character:RemoveTag("invincibility") end
		character:AddTag("boostedSpeedEnabled")
		task.delay(1, function()
			if character then character:RemoveTag("boostedSpeedEnabled") end
		end)
		abilityRemote:FireAllClients(player, "deactivateAmyBoost")
		replication.handleReplication(nil, "deactivateAmyBoostGhost", character)
		cooldowns.createCooldown(player, "amyBoostCooldown", 60)
	end)
end

function amy.cancelAmyBoost(player: Player): ()
	local character = player.Character
	if character then
		character:RemoveTag("boostedSpeedEnabled")
		character:RemoveTag("speedBoostEnabled")
		character:RemoveTag("iframes")
		character:RemoveTag("invincibility")
		replication.handleReplication(nil, "deactivateAmyBoostGhost", character)
	end
	cooldowns.createCooldown(player, "amyBoostCooldown", 75)
end

function amy.hammerSpin(player: Player): ()
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, COOLDOWN_NAMES.SPIN) then return end
	local character = player.Character
	if not character then return end

	local isPrime = character:GetAttribute("IsAmyPrime") or character:GetAttribute("IsSuperForm")
	if not isStudio and not (character:HasTag("amy") or character:HasTag("amylegacy") or character:HasTag("amyrosefrontier") or character:HasTag("amyspectr")) then return end
	if isPrime and character:HasTag(CONSTANTS.SPIN_TAG) then
		amy.cancelHammerSpin(player)
		return
	end
	if character:HasTag(CONSTANTS.SPIN_TAG) then return end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not isPrime and humanoid and humanoid.FloorMaterial == Enum.Material.Air then return end

	character:AddTag(CONSTANTS.SPIN_TAG)
	character:AddTag("invincibility")

	if humanoid then
		if not character:GetAttribute("OriginalHipHeight") then
			character:SetAttribute("OriginalHipHeight", humanoid.HipHeight)
		end
		humanoid.HipHeight = 2.0
	end

	if isPrime and humanoid and humanoid.FloorMaterial == Enum.Material.Air then
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if hrp then
			local slowFall = Instance.new("LinearVelocity")
			slowFall.Name = "AmySlowFall"
			slowFall.Attachment0 = hrp:FindFirstChildOfClass("Attachment")
			slowFall.VectorVelocity = Vector3.new(0, -10, 0)
			slowFall.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			slowFall.MaxAxesForce = Vector3.new(0, 15000, 0)
			slowFall.Parent = hrp
		end
	end

	task.spawn(function()
		local lastHitTimes = {}
		local conns = {}
		local spinSoundTask = task.spawn(function()
			while character:HasTag(CONSTANTS.SPIN_TAG) do
				local torso = character:FindFirstChild("torso")
				if torso and torso:FindFirstChild("torso") then
					local spinSound = torso.torso:FindFirstChild("hammerSpin")
					if spinSound then spinSound.PlaybackSpeed = 0.6 + math.random() * 0.4 end
				end
				soundEffects.playSound(player, 'hammerSpin')
				task.wait(0.3)
			end
		end)

		local arm1 = character:FindFirstChild("arm1")
		if arm1 and arm1:FindFirstChild("hammer") then
			local col = arm1.hammer:FindFirstChild("hammerColision")
			if col and col:FindFirstChild("trail") then col.trail.Enabled = true end
		end

		-- [AC-V1.1] Gracia de succión: la succión Prime (hasta ~170 studs/s
		-- cerca del radio) mueve a los EXE sin tag propio; se les marca
		-- «acPhysGrace» mientras dura el jalón para que el guardián de
		-- movimiento no los frene ni los tire hacia atrás.
		local sucionHasta = {}

		local function liberarSucion(enemigo)
			task.delay(0.3, function()
				if not enemigo or not enemigo.Parent then
					return
				end
				local hasta = sucionHasta[enemigo]
				if hasta and hasta > tick() then
					liberarSucion(enemigo) -- sigue siendo jalado: re-agendar
				elseif enemigo:HasTag("acPhysGrace") then
					enemigo:RemoveTag("acPhysGrace")
					sucionHasta[enemigo] = nil
				end
			end)
		end

		while character:HasTag(CONSTANTS.SPIN_TAG) do
			if not (player.Parent and character.Parent and humanoid.Health > 0) then
				amy.cancelHammerSpin(player)
				break
			end
			local torso = character:FindFirstChild("torso") or character:FindFirstChild("HumanoidRootPart")
			local spinHitbox = torso and torso:FindFirstChild("hammerSpinHitbox")
			local attackerHRP = character:FindFirstChild("HumanoidRootPart")

			if spinHitbox and attackerHRP then
				local overlapParams = OverlapParams.new()
				overlapParams.FilterType = Enum.RaycastFilterType.Exclude
				overlapParams.FilterDescendantsInstances = { character }

				if isPrime then
					for _, enemy in ipairs(CollectionService:GetTagged("exe")) do
						local eHrp = enemy:FindFirstChild("HumanoidRootPart")
						if eHrp and not enemy:HasTag("dead") and not enemy:HasTag("PullImmunity") then
							local dist = (eHrp.Position - attackerHRP.Position).Magnitude
							if dist <= CONSTANTS.SPIN_RADIUS_PRIME and dist > 5 then
								local forceStrength = 70 + ((CONSTANTS.SPIN_RADIUS_PRIME - dist) * 2.5)
								local direction = (attackerHRP.Position - eHrp.Position).Unit
								eHrp.AssemblyLinearVelocity = (direction * forceStrength) + Vector3.new(0, 5, 0)
								-- [AC-V1.1] Marcar al jalado mientras dure la succión.
								sucionHasta[enemy] = tick() + 0.4
								if not enemy:HasTag("acPhysGrace") then
									enemy:AddTag("acPhysGrace")
									liberarSucion(enemy)
								end
							end
						end
					end
				end

				for _, partHit in ipairs(workspace:GetPartsInPart(spinHitbox, overlapParams)) do
					local modelHit = partHit.Parent
					if modelHit and modelHit:IsA("Model") and (modelHit:HasTag("exe") or modelHit:HasTag("decoy")) then
						local playerHit = Players:GetPlayerFromCharacter(modelHit)
						local stunTarget = playerHit or (modelHit:HasTag("decoy") and modelHit) or nil
						if stunTarget and not stunning.ExeIframeBlocks(stunTarget, player, "AmySpin") then -- [EXE-IFRAME V2] anti-toque (el giro de cualquier Amy atraviesa)
							if modelHit:HasTag("blocking") then
								modelHit:RemoveTag("blocking")
								soundEffects.playSound(player, 'blocked')
							else
								local now = tick()
								local targetKey = playerHit and playerHit.UserId or modelHit
								if not lastHitTimes[targetKey] or (now - lastHitTimes[targetKey] > CONSTANTS.SPIN_STUN_DURATION) then
									lastHitTimes[targetKey] = now
									local kbStrength = isPrime and CONSTANTS.SPIN_KNOCKBACK_PRIME or CONSTANTS.SPIN_KNOCKBACK
									local victimHRP = modelHit:FindFirstChild("HumanoidRootPart")
									local kbDir = victimHRP and (victimHRP.Position - attackerHRP.Position).Unit or attackerHRP.CFrame.LookVector
									stunning.ApplyStun(stunTarget, CONSTANTS.SPIN_STUN_DURATION, player, {
										vector = kbDir * kbStrength,
										duration = CONSTANTS.SPIN_KB_DURATION
									}, "AmySpin")
									soundEffects.playSound(player, 'stun')
									soundEffects.playSound(player, 'secondaryStun')
									if isPrime then
										modelHit:AddTag("PullImmunity")
										task.delay(2, function() if modelHit then modelHit:RemoveTag("PullImmunity") end end)
									end
								end
							end
						end
					end
				end
			else
				amy.cancelHammerSpin(player)
				break
			end
			task.wait(0.1)
		end
	end)
end

function amy.cancelHammerSpin(player: Player): ()
	local character = player.Character
	if character then
		character:RemoveTag("invincibility")
		character:RemoveTag(CONSTANTS.SPIN_TAG)
		local hum = character:FindFirstChildOfClass("Humanoid")
		local origHip = character:GetAttribute("OriginalHipHeight")
		if hum and origHip then
			hum.HipHeight = origHip
			character:SetAttribute("OriginalHipHeight", nil)
		end
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:FindFirstChild("AmySlowFall") then
			hrp.AmySlowFall:Destroy()
		end
		local arm1 = character:FindFirstChild("arm1")
		if arm1 and arm1:FindFirstChild("hammer") then
			local col = arm1.hammer:FindFirstChild("hammerColision")
			if col and col:FindFirstChild("trail") then col.trail.Enabled = false end
		end
	end
	cooldowns.createCooldown(player, COOLDOWN_NAMES.SPIN, CONSTANTS.COOLDOWN_SPIN)
end

-- [SEGURIDAD FIX-1] Estado de counter/bounce por jugador. Sin esto, un
-- exploiter podía quedarse con el tag "invincibility" para siempre
-- (counterStart sin timeout) y golpear a cualquier EXE desde cualquier
-- distancia del mapa (counterHit/bounceHit sin ventana ni distancia).
local hammerAttackStates = {} -- [Player] = { counter, counterToken, bounce, bounceToken }
local HAMMER_COUNTER_WINDOW = 2.5     -- ventana útil del counter (el cliente usa 2s)
local HAMMER_COUNTER_INV_TIMEOUT = 2.6 -- red de seguridad del servidor
local HAMMER_BOUNCE_WINDOW = 4        -- el rebote aéreo puede durar unos segundos
-- [S71 · FIX COUNTER AMY PRIME] El cliente detecta CUALQUIER parte del EXE a 9
-- studs de la raíz de Amy (GetPartBoundsInRadius); el servidor medía raíz a
-- raíz con un tope de 12. Con un EXE grande (Kolossos: partes lejanas de su
-- raíz) el cliente veía el golpe y el servidor lo rechazaba por distancia.
-- 18 studs cubre ese desfase; sigue siendo un alcance corto validado.
local HAMMER_HIT_MAX_DIST = 18        -- el cliente detecta cualquier parte a 9; margen para EXEs grandes + ping

function amy.hammerAttack(player: Player, actionType: string?, targetModel: Model?): ()
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, COOLDOWN_NAMES.ATTACK) and actionType ~= "bounceHit" and actionType ~= "counterHit" then return end
	local character = player.Character
	if not character then return end

	-- [TD-V1 FIX EXPLOIT] Solo el kit de Amy puede usar el martillo
	-- (mismo patrón que ya usan hammerSpin/pickUpHammer del juego)
	if not isStudio and not (character:HasTag("amy") or character:HasTag("amylegacy") or character:HasTag("amyrosefrontier") or character:HasTag("amyspectr")) then return end
	local root = character:FindFirstChild("HumanoidRootPart")

	-- [SEGURIDAD FIX-1] Validación dura del objetivo cuando la action lo usa.
	local targetValido = false
	if actionType == "counterHit" or actionType == "bounceHit" then
		if typeof(targetModel) == "Instance" and targetModel:IsA("Model")
			and (targetModel:HasTag("exe") or targetModel:HasTag("decoy")) then
			targetValido = true
		end
		if not targetValido then return end
	end

	-- [SEGURIDAD FIX-1] Distancia real servidor<->objetivo (<= 12 studs).
	local function dentroDeAlcance(): boolean
		if not root then return false end
		local tRoot = targetModel and targetModel:FindFirstChild("HumanoidRootPart")
		if not tRoot then return false end
		return (tRoot.Position - root.Position).Magnitude <= HAMMER_HIT_MAX_DIST
	end

	-- [SEGURIDAD FIX-1] Estado por jugador (se crea limpio).
	local function estado()
		local e = hammerAttackStates[player]
		if not e then
			e = { counter = nil, counterToken = 0, bounce = nil, bounceToken = 0 }
			hammerAttackStates[player] = e
		end
		return e
	end

	if actionType == "normal" then
		soundEffects.playSound(player, 'swing')
		task.wait(0.25)
		local origin = root and root.Position or character:GetPivot().Position
		local lookVec = root and root.CFrame.LookVector or character:GetPivot().LookVector
		for _, otherPlayer in ipairs(Players:GetPlayers()) do
			if otherPlayer == player then continue end
			local targetChar = otherPlayer.Character
			if targetChar and targetChar.Parent and (targetChar:HasTag("exe") or targetChar:HasTag("decoy")) then
				local targetHrp = targetChar:FindFirstChild("HumanoidRootPart")
				if targetHrp and not targetChar:HasTag("invincibility") then
					local dist = (targetHrp.Position - origin).Magnitude
					if dist <= CONSTANTS.ATTACK_RANGE then
						local dirToTarget = (targetHrp.Position - origin).Unit
						if lookVec:Dot(dirToTarget) > CONSTANTS.ATTACK_ANGLE_DOT then
							local stunTarget = otherPlayer or (targetChar:HasTag("decoy") and targetChar) or nil
						if stunTarget and not stunning.ExeIframeBlocks(stunTarget, character, "AmyHammer") then -- [EXE-IFRAME V2] anti-toque
								if targetChar:HasTag("blocking") then
									targetChar:RemoveTag("blocking")
									soundEffects.playSound(player, 'blocked')
								else
									stunning.ApplyStun(stunTarget, CONSTANTS.ATTACK_STUN_EXE, character, {
										vector = dirToTarget * CONSTANTS.ATTACK_KNOCKBACK,
										duration = CONSTANTS.ATTACK_KB_DURATION
									}, "AmyHammer")
									soundEffects.playSound(player, 'hit')
									soundEffects.playSound(player, 'stun')
								end
								break
							end
						end
					end
				end
			end
		end
		cooldowns.createCooldown(player, COOLDOWN_NAMES.ATTACK, CONSTANTS.COOLDOWN_ATTACK)

	elseif actionType == "counterStart" then
		-- [SEGURIDAD FIX-1] No se puede refrescar un counter ya activo.
		local e = estado()
		if e.counter and (tick() - e.counter) <= HAMMER_COUNTER_WINDOW then return end
		e.counter = tick()
		e.counterToken += 1
		local miToken = e.counterToken

		if root then
			local flash = Instance.new("ParticleEmitter")
			flash.Texture = "rbxassetid://243098098"
			flash.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
			flash.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 20), NumberSequenceKeypoint.new(1, 0)})
			flash.Transparency = NumberSequence.new(0)
			flash.Lifetime = NumberRange.new(0.3)
			flash.Speed = NumberRange.new(0)
			flash.EmitCount = 1
			flash.Parent = root
			flash:Emit(1)
			Debris:AddItem(flash, 1)
			character:AddTag("invincibility")
		end

		-- [SEGURIDAD FIX-1] Red de seguridad: el servidor quita la invencibilidad
		-- él solo, aunque el cliente nunca envíe counterHit/counterEnd.
		task.delay(HAMMER_COUNTER_INV_TIMEOUT, function()
			if hammerAttackStates[player] and hammerAttackStates[player].counterToken == miToken then
				local char = player.Character
				if char and char.Parent and char:HasTag("invincibility") then
					char:RemoveTag("invincibility")
				end
				hammerAttackStates[player].counter = nil
			end
		end)

	elseif actionType == "counterHit" then
		-- [SEGURIDAD FIX-1] Exige counter ACTIVO y objetivo cercano.
		local e = estado()
		if not (e.counter and (tick() - e.counter) <= HAMMER_COUNTER_WINDOW) then return end
		if not dentroDeAlcance() then return end
		e.counter = nil -- un counter = un golpe

		character:RemoveTag("invincibility")
		if targetModel and (targetModel:HasTag("exe") or targetModel:HasTag("decoy")) then
			local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
			local stunTarget = targetPlayer or (targetModel:HasTag("decoy") and targetModel) or nil
			if stunTarget and not stunning.ExeIframeBlocks(stunTarget, character, "AmyCounter") then -- [EXE-IFRAME V2] anti-toque
				if targetModel:HasTag("blocking") then
					targetModel:RemoveTag("blocking")
					soundEffects.playSound(stunTarget, "blocked")
					local tRoot = targetModel:FindFirstChild("HumanoidRootPart")
					local dir = root and tRoot and (root.Position - tRoot.Position).Unit or Vector3.new(0,0,1)
					stunning.ApplyStun(player, 1.5, targetModel, {
						vector = dir * 45 + Vector3.new(0, 15, 0),
						duration = 0.5,
						power = Vector3.new(25000, 25000, 25000)
					})
					soundEffects.playSound(player, "stun")
				else
					local tRoot = targetModel:FindFirstChild("HumanoidRootPart")
					if tRoot and root then
						local horizontalDir = (tRoot.Position - root.Position).Unit
						local flatDir = Vector3.new(horizontalDir.X, 0, horizontalDir.Z)
						if flatDir.Magnitude < 0.01 then flatDir = root.CFrame.LookVector end
						flatDir = flatDir.Unit
						local kbVector = (flatDir * 120) + Vector3.new(0, 25, 0)
						stunning.ApplyStun(stunTarget, 3.5, character, {
							vector = kbVector,
							duration = 0.35,
							power = Vector3.new(50000, 40000, 50000),
							bypassTween = true
						}, "AmyCounter")
						stunning.Ragdoll(stunTarget, 2)
					else
						stunning.ApplyStun(stunTarget, 3.5, character, nil, "AmyCounter")
						stunning.Ragdoll(stunTarget, 2)
					end
					soundEffects.playSound(player, "hit")
					soundEffects.playSound(player, "stun")
				end
			end
		end
		cooldowns.createCooldown(player, COOLDOWN_NAMES.ATTACK, CONSTANTS.COOLDOWN_ATTACK)

	elseif actionType == "counterEnd" then
		-- [SEGURIDAD FIX-1] Limpiar estado siempre.
		local e = estado()
		e.counter = nil
		character:RemoveTag("invincibility")
		cooldowns.createCooldown(player, COOLDOWN_NAMES.ATTACK, CONSTANTS.COOLDOWN_ATTACK)

	elseif actionType == "bounceStart" then
		-- [SEGURIDAD FIX-1] Registrar la ventana del rebote.
		local e = estado()
		e.bounce = tick()
		e.bounceToken += 1
		soundEffects.playSound(player, 'swing')

	elseif actionType == "bounceHit" then
		-- [SEGURIDAD FIX-1] Exige bounce ACTIVO y objetivo cercano.
		local e = estado()
		if not (e.bounce and (tick() - e.bounce) <= HAMMER_BOUNCE_WINDOW) then return end
		if not dentroDeAlcance() then return end

		if targetModel and (targetModel:HasTag("exe") or targetModel:HasTag("decoy")) then
			local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
			local stunTarget = targetPlayer or (targetModel:HasTag("decoy") and targetModel) or nil
			if stunTarget and not stunning.ExeIframeBlocks(stunTarget, character, "AmyCounter") then -- [EXE-IFRAME V2] anti-toque
				if targetModel:HasTag("blocking") then
					targetModel:RemoveTag("blocking")
					soundEffects.playSound(stunTarget, "blocked")
					local tRoot = targetModel:FindFirstChild("HumanoidRootPart")
					local dir = root and tRoot and (root.Position - tRoot.Position).Unit or Vector3.new(0,0,1)
					stunning.ApplyStun(player, 1.5, targetModel, {
						vector = dir * 45 + Vector3.new(0, 15, 0),
						duration = 0.5,
						power = Vector3.new(25000, 25000, 25000)
					})
					soundEffects.playSound(player, "stun")
				else
					stunning.ApplyStun(stunTarget, 3, character, {
						vector = Vector3.new(0, -40, 0),
						duration = 0.3,
						power = Vector3.new(15000, 20000, 15000)
					}, "AmyCounter")
					soundEffects.playSound(player, "hit")
					soundEffects.playSound(player, "stun")
				end
			end
		end

	elseif actionType == "bounceLand" then
		-- [SEGURIDAD FIX-1] Cerrar la ventana del rebote.
		local e = estado()
		e.bounce = nil
		if root then
			soundEffects.playSound(player, "forcedLanding")
		end
		cooldowns.createCooldown(player, COOLDOWN_NAMES.ATTACK, CONSTANTS.COOLDOWN_ATTACK)
	end
end

function amy.throwHammer(player: Player, aimPosition: Vector3, desiredArcHeight: number?): ()
	if not player or not player.Parent then return end
	if cooldowns.isOnCooldown(player, COOLDOWN_NAMES.THROW) then return end

	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not head then return end

	-- [TD-V1 FIX EXPLOIT] Solo el kit de Amy puede usar el martillo
	-- (mismo patrón que ya usan hammerSpin/pickUpHammer del juego)
	if not isStudio and not (character:HasTag("amy") or character:HasTag("amylegacy") or character:HasTag("amyrosefrontier") or character:HasTag("amyspectr")) then return end

	local isPrime = character:GetAttribute("IsAmyPrime") or character:GetAttribute("IsSuperForm")
	local isSpectr = character:HasTag("amyspectr")
	local arm1 = character:FindFirstChild("arm1")
	if arm1 then
		local handHammer = arm1:FindFirstChild("hammer")
		if handHammer then handHammer:Destroy() end
		local handMesh = arm1:FindFirstChild("hand") and arm1.hand:FindFirstChild("hand")
		if handMesh and handMesh:FindFirstChild("lower") then handMesh.lower:Destroy() end
	end

	abilityRemote:FireClient(player, "clearAbilities")

	local hammerProjectile = getSkinHammer(player, "Hand")
	local ignoreList = { hammerProjectile, character }

	if hammerProjectile:IsA("Model") then
		if not hammerProjectile.PrimaryPart then
			hammerProjectile.PrimaryPart = hammerProjectile:FindFirstChild("hammerMain") or hammerProjectile:FindFirstChildOfClass("BasePart")
		end
		for _, part in ipairs(hammerProjectile:GetDescendants()) do
			if part:IsA("BasePart") then part.Anchored = true end
		end
	else
		hammerProjectile.Anchored = true
	end

	hammerProjectile:AddTag(player.Name .. "'s projectile")
	hammerProjectile.Name = "pickUpHammer"
	hammerProjectile.Parent = workspace

	soundEffects.playSound(player, 'throw')

	local startPosition = head.Position
	local dir = (aimPosition - startPosition).Unit
	if dir.Magnitude < 0.1 then dir = head.CFrame.LookVector end

	local maxRange = 250
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = ignoreList
	rayParams.IgnoreWater = true

	local targetPos = startPosition + dir * maxRange
	local hit = workspace:Raycast(startPosition, dir * maxRange, rayParams)
	if hit then targetPos = hit.Position end

	local dist = (targetPos - startPosition).Magnitude
	local height = desiredArcHeight or math.clamp(dist / 6, 2, 15)
	if dist < 3 then height = dist / 3 end
	local duration = math.max(dist / 315, 0.1)

	local angleOffset = CFrame.Angles(math.rad(-90), 0, 0)
	if isSpectr then angleOffset = CFrame.Angles(math.rad(90), 0, 0) end
	if hammerProjectile:IsA("Model") then
		hammerProjectile:PivotTo(CFrame.new(startPosition, targetPos) * angleOffset)
	else
		hammerProjectile.CFrame = CFrame.new(startPosition, targetPos) * angleOffset
	end

	local homingTarget = isPrime and getNearestTarget(startPosition, 250) or nil

	local function onImpact(hitPart, projectile, thrower)
		if not hitPart or not hitPart.Parent then return end
		local hitModel = hitPart.Parent
		local hitPlayer = Players:GetPlayerFromCharacter(hitModel)
		if not hitPlayer and hitModel:HasTag("Dummy") and isStudio then
			hitPlayer = _G.GetPlayerProxy(hitModel)
		end
		local stunTarget = hitPlayer or (hitModel:HasTag("decoy") and hitModel) or nil

		if stunTarget and (hitModel:HasTag("exe") or hitModel:HasTag("decoy")) and not stunning.ExeIframeBlocks(stunTarget, character, "AmyThrow") then
			if isPrime then
				hitModel:RemoveTag("iframes")
				hitModel:RemoveTag("invincibility")
				hitModel:RemoveTag("blocking")
			end
			if hitModel:HasTag("blocking") then
				hitModel:RemoveTag("blocking")
				soundEffects.playSound(player, 'blocked')
			else
				local kbStrength = isPrime and CONSTANTS.THROW_KNOCKBACK_PRIME or CONSTANTS.THROW_KNOCKBACK
				local stunDur = isPrime and CONSTANTS.THROW_STUN_PRIME or CONSTANTS.THROW_STUN
				local rawDir = hitModel:GetPivot().Position - projectile:GetPivot().Position
				local kbDir = Vector3.new(rawDir.X, 0, rawDir.Z).Unit
				if kbDir.X ~= kbDir.X then
					kbDir = character.PrimaryPart and character.PrimaryPart.CFrame.LookVector or Vector3.new(0,0,1)
				end
				local kbVec = kbDir * kbStrength + Vector3.new(0, 15, 0)
				stunning.ApplyStun(stunTarget, stunDur, character, {
					vector = kbVec,
					duration = CONSTANTS.THROW_KB_DURATION,
					power = Vector3.new(30000, 25000, 30000)
				}, "AmyThrow")
				soundEffects.playSound(player, 'hit')
				soundEffects.playSound(player, 'stun')
			end
		end
	end

	amy.internal.launchArcProjectile(
		hammerProjectile,
		startPosition,
		targetPos,
		height,
		duration,
		ignoreList,
		player,
		onImpact,
		homingTarget
	)
	cooldowns.createCooldown(player, COOLDOWN_NAMES.THROW, CONSTANTS.COOLDOWN_THROW)
end

function amy.pickUpHammer(player: Player): ()
	if not player or not player.Parent then return end
	local character = player.Character
	if not character or not (character:HasTag("amy") or character:HasTag("amylegacy") or character:HasTag("amyrosefrontier") or character:HasTag("amyspectr")) then return end

	local isPrime = character:GetAttribute("IsAmyPrime") or character:GetAttribute("IsSuperForm")
	local hammers = CollectionService:GetTagged(player.Name .. "'s projectile")
	if #hammers == 0 then return end

	local hammerInstance = hammers[1]
	local auraName = player.Name .. "_SuperAura"
	local aura = workspace:FindFirstChild(auraName)
	if aura then aura:Destroy() end

	if hammerInstance then hammerInstance:Destroy() end

	amy.internal.reEquipHammer(player)

	if isPrime then
		cooldowns.forceEndCooldown(player, COOLDOWN_NAMES.SPIN)
		cooldowns.forceEndCooldown(player, COOLDOWN_NAMES.ATTACK)
		cooldowns.forceEndCooldown(player, COOLDOWN_NAMES.THROW)
	end
end

function amy.Roll(player: Player): ()
	local character = player.Character
	if character and not character:HasTag("invincibility") then
		character:AddTag("invincibility")
	end
end

function amy.cancelHammerAttack(player: Player): ()
	cooldowns.createCooldown(player, COOLDOWN_NAMES.ATTACK, CONSTANTS.COOLDOWN_ATTACK)
end

function amy.cancelHammerThrow(player: Player): ()
	cooldowns.createCooldown(player, COOLDOWN_NAMES.THROW, CONSTANTS.COOLDOWN_THROW)
end

function amy.cancelRoll(player: Player): ()
	local character = player.Character
	local isPrime = character and (character:GetAttribute("IsAmyPrime") or character:GetAttribute("IsSuperForm"))
	if isPrime then
		task.delay(1.5, function()
			if character and character:HasTag("invincibility") then
				character:RemoveTag("invincibility")
			end
		end)
		cooldowns.createCooldown(player, COOLDOWN_NAMES.ROLL, CONSTANTS.COOLDOWN_ROLL_PRIME)
	else
		if character then character:RemoveTag("invincibility") end
		cooldowns.createCooldown(player, COOLDOWN_NAMES.ROLL, CONSTANTS.COOLDOWN_ROLL)
	end
end

-- Limpieza y Auto-Equipamiento
task.spawn(function()
	while task.wait(1) do
		local allAmys = {}
		for _, tag in ipairs({"amy", "amylegacy", "amyrosefrontier", "amyspectr"}) do
			for _, v in ipairs(CollectionService:GetTagged(tag)) do table.insert(allAmys, v) end
		end
		for _, character in ipairs(allAmys) do
			local player = Players:GetPlayerFromCharacter(character)
			if player then
				local arm1 = character:FindFirstChild("arm1")
				if arm1 then
					local hasHammer = arm1:FindFirstChild("hammer") ~= nil
					-- [FIX multi-Amy] el original miraba CUALQUIER proyectil por nombre global:
					-- si una Amy tenia su hammer en el suelo, NINGUNA otra Amy se re-equipaba.
					-- Ahora cada Amy solo ve SU proyectil (mismo tag que crea throwHammer L921).
					local hasProjectile = #CollectionService:GetTagged(player.Name .. "'s projectile") > 0
					if not hasHammer and not hasProjectile then
						amy.internal.reEquipHammer(player)
					end
				end
			end
		end
	end
end)

CollectionService:GetInstanceAddedSignal("morphed"):Connect(function(char)
	if char:HasTag("amy") or char:HasTag("amylegacy") or char:HasTag("amyrosefrontier") or char:HasTag("amyspectr") then
		task.wait(0.2)
		local playerInstance = Players:GetPlayerFromCharacter(char)
		if playerInstance then
			amy.internal.reEquipHammer(playerInstance)
		end
	end
end)

return amy