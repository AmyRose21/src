local abilities = {}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local guiModule = require(serverGameFolder:FindFirstChild("gui"))
local replication = require(serverGameFolder:FindFirstChild("replication"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local helpers = require(script.Parent:WaitForChild("thiefHelpers"))

-- [FIX SALLY/CAOSBLAST] Cooldowns enforcement en servidor + utilidades seguras
local cooldowns = nil
do
	local modulesFolder = ServerScriptService:FindFirstChild("modules")
	local cdScript = modulesFolder and modulesFolder:FindFirstChild("cooldowns")
	if cdScript then
		cooldowns = require(cdScript)
	end
end
local remotesFolder = ReplicatedStorage:FindFirstChild("remotes")
local thiefRemote = remotesFolder and remotesFolder:FindFirstChild("SpellThiefRemote")

local function isOnCd(player: Player, cdName: string): boolean
	if cooldowns then
		return cooldowns.isOnCooldown(player, cdName)
	end
	return false
end

local function startCd(player: Player, cdName: string, duration: number)
	if cooldowns then
		cooldowns.createCooldown(player, cdName, duration)
	end
end

-- [FIX ANTI-STUCK] Coloca una instancia en un CFrame sin importar si es Model o BasePart
local function placeInstanceAt(obj: Instance, cf: CFrame)
	if obj:IsA("Model") then
		obj:PivotTo(cf)
	elseif obj:IsA("BasePart") then
		obj.CFrame = cf
	end
end
local R6_STANDARD_PART_NAMES = {
	["Head"] = true, ["Torso"] = true, ["Left Arm"] = true, ["Right Arm"] = true,
	["Left Leg"] = true, ["Right Leg"] = true, ["HumanoidRootPart"] = true
}

local function EncenderAura(character)
	if not character then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root then
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://98927749630618"
		s.Volume = 2
		s.Parent = root
		s:Play()
		Debris:AddItem(s, 2)
	end

	local highlight = character:FindFirstChild("AtaqueHighlight") or Instance.new("Highlight")
	highlight.Name = "AtaqueHighlight"
	highlight.Adornee = character
	highlight.FillColor = Color3.fromRGB(255, 255, 255)
	highlight.FillTransparency = 0.8
	highlight.Parent = character
end

local function ApagarAura(character)
	if not character then return end
	local highlight = character:FindFirstChild("AtaqueHighlight")
	if highlight then highlight:Destroy() end
end

-- ═════════════════════════════════════════════════════════════════════════
-- [FIX ESCUDO LADRONA / PERSONALIZAR HABILIDADES] Escudo y Compartir
-- Escudo para el motor universal de hechizos. Antes estas dos fases NO
-- existían aquí: al castearlas (robadas con V por la Ladrona, o equipadas
-- desde el panel de personalización en Tails/Eggman/...) el servidor solo
-- respondía "Fase de habilidad no implementada: shield" y NO PASABA NADA.
-- Mecánicas espejo de sally.luau (activateShield / shieldShare), sin el
-- gate de tags de Sally: hasta aquí solo llega quien ya pasó el gate de
-- spellThief.luau (ladrona real / hechizo equipado en su loadout /
-- defaults de Sally). El escudo de este motor es el básico ("shield");
-- los tipos fire/water se eligen con switchShields en el kit nativo de
-- Sally y por este camino no viajan. Cooldowns: sallyShieldCooldown y
-- sallyShieldShareCooldown (el HUD ya los mapea a los botones shield /
-- shieldShare equipados, y ApplyCustomCooldown ya los crea desde el cliente).
-- ═════════════════════════════════════════════════════════════════════════

local ESCUDO_LADRONA = {
	HP_SELF = 45, HP_SELF_LMS = 60, HP_SHARED = 30,
	DUR_SELF = 7, DUR_SELF_LMS = 12, DUR_SHARED = 7,
	CD_SHIELD = 25, CD_SHARE = 25,
	RADIO_APUNTE = 30, RADIO_CERCA = 25,
}

local function romperEscudoLadrona(targetPlayer, shieldName, shieldHealthValue, cooldownPlayer, cdName, cdDur)
	if cooldownPlayer and cooldownPlayer.Parent then
		startCd(cooldownPlayer, cdName, cdDur)
	end
	local targetChar = targetPlayer and targetPlayer.Character
	if targetChar then
		replication.handleReplication(nil, "cancel shield", targetChar, {shieldName, cooldownPlayer and cooldownPlayer.Character})
	end
	if shieldHealthValue and shieldHealthValue.Parent then
		shieldHealthValue:Destroy()
	end
	local abilitiesRemote = remotesFolder and remotesFolder:FindFirstChild("abilities")
	if abilitiesRemote then
		if cdName == "sallyShieldCooldown" then
			abilitiesRemote:FireClient(targetPlayer, "deactivateShield")
		elseif cdName == "sallyShieldShareCooldown" then
			abilitiesRemote:FireClient(cooldownPlayer, "deactivateShieldShare")
		end
	end
end

abilities["shield"] = function(player, character, hrp, targetPos, extraArg)
	if not player or not player.Parent then return end
	if not character or not hrp then return end
	if isOnCd(player, "sallyShieldCooldown") then return end
	if character:HasTag("dead") or character:HasTag("downed") then return end

	local displayPlayersFolder = ReplicatedStorage:FindFirstChild("displayPlayers")
	local displayer = displayPlayersFolder and displayPlayersFolder:FindFirstChild(player.Name)
	if not displayer or displayer:FindFirstChild("shieldHealth") then return end

	local isLMS = ReplicatedStorage:GetAttribute("LMSActive") == true
	local shieldHealth = Instance.new("IntValue")
	shieldHealth.Name = "shieldHealth"
	shieldHealth.Value = isLMS and ESCUDO_LADRONA.HP_SELF_LMS or ESCUDO_LADRONA.HP_SELF
	shieldHealth.Parent = displayer

	soundEffects.playSound(player, "devicePressed")

	task.spawn(function()
		local abilitiesRemote = remotesFolder and remotesFolder:FindFirstChild("abilities")
		local duration = isLMS and ESCUDO_LADRONA.DUR_SELF_LMS or ESCUDO_LADRONA.DUR_SELF
		if abilitiesRemote then
			abilitiesRemote:FireClient(player, "shield", duration)
		end
		replication.handleReplication(nil, "shield", character, character)

		while duration > 0 do
			if not shieldHealth or not shieldHealth.Parent or shieldHealth.Value <= 0 then
				romperEscudoLadrona(player, "shield", shieldHealth, player, "sallyShieldCooldown", ESCUDO_LADRONA.CD_SHIELD)
				return
			end
			duration -= 1
			task.wait(1)
		end
		if shieldHealth and shieldHealth.Parent then
			romperEscudoLadrona(player, "shield", shieldHealth, player, "sallyShieldCooldown", ESCUDO_LADRONA.CD_SHIELD)
		end
	end)
end

abilities["shieldShare"] = function(player, character, hrp, targetPos, extraArg)
	if not player or not player.Parent then return end
	if not character or not hrp then return end
	if isOnCd(player, "sallyShieldShareCooldown") then return end
	if character:HasTag("dead") or character:HasTag("downed") then return end

	local displayPlayersFolder = ReplicatedStorage:FindFirstChild("displayPlayers")
	if not displayPlayersFolder then return end

	-- Objetivo: aliado (no EXE, vivo, sin escudo ya colocado) más cercano a
	-- donde apunta el ratón; si el apunte no cae cerca de nadie, el aliado
	-- más cercano a la ladrona (para que el hechizo no falle por apuntar mal).
	local function buscarAliado(origen, radio)
		local mejor, mejorDist = nil, radio
		for _, otro in ipairs(Players:GetPlayers()) do
			if otro ~= player and otro.Parent then
				local otroChar = otro.Character
				local otroHrp = otroChar and otroChar:FindFirstChild("HumanoidRootPart")
				if otroHrp and otroChar and not otroChar:HasTag("exe") and not otroChar:HasTag("decoy")
					and not otroChar:HasTag("dead") and not otroChar:HasTag("downed") then
					local otroDisplay = displayPlayersFolder:FindFirstChild(otro.Name)
					if otroDisplay and not otroDisplay:FindFirstChild("shieldHealth") then
						local d = (otroHrp.Position - origen).Magnitude
						if d < mejorDist then
							mejor, mejorDist = otro, d
						end
					end
				end
			end
		end
		return mejor
	end

	local objetivo = nil
	if typeof(targetPos) == "Vector3" then
		objetivo = buscarAliado(targetPos, ESCUDO_LADRONA.RADIO_APUNTE)
	end
	if not objetivo then
		objetivo = buscarAliado(hrp.Position, ESCUDO_LADRONA.RADIO_CERCA)
	end
	if not objetivo then return end

	local objetivoChar = objetivo.Character
	if not objetivoChar then return end
	local objetivoDisplay = displayPlayersFolder:FindFirstChild(objetivo.Name)
	if not objetivoDisplay or objetivoDisplay:FindFirstChild("shieldHealth") then return end

	soundEffects.playSound(player, "devicePressed")

	local shieldHealth = Instance.new("IntValue")
	shieldHealth.Name = "shieldHealth"
	shieldHealth.Value = ESCUDO_LADRONA.HP_SHARED
	shieldHealth.Parent = objetivoDisplay

	-- Buff de velocidad momentáneo para las dos (espejo de sally.shieldShare)
	local function buffVelocidad(targetP)
		local tChar = targetP.Character
		if not tChar or tChar:HasTag("SallyShieldBuff") then return end
		tChar:AddTag("SallyShieldBuff")
		guiModule.changePlayerStats(targetP, {
			walkingSpeed = 26,
			runningSpeed = 45
		})
		local buffId = tick()
		tChar:SetAttribute("LatestSharedSpeedBuffId", buffId)
		task.delay(2.5, function()
			if targetP and targetP.Character and targetP.Character:GetAttribute("LatestSharedSpeedBuffId") == buffId then
				targetP.Character:RemoveTag("SallyShieldBuff")
				guiModule.changePlayerStats(targetP, {
					walkingSpeed = 16,
					runningSpeed = 30
				})
			end
		end)
	end

	buffVelocidad(player)
	buffVelocidad(objetivo)

	task.spawn(function()
		local abilitiesRemote = remotesFolder and remotesFolder:FindFirstChild("abilities")
		local duration = ESCUDO_LADRONA.DUR_SHARED
		if abilitiesRemote then
			abilitiesRemote:FireClient(objetivo, "shield", duration)
		end
		replication.handleReplication(nil, "shield", objetivoChar, character)

		while duration > 0 do
			if not shieldHealth or not shieldHealth.Parent or shieldHealth.Value <= 0 then
				romperEscudoLadrona(objetivo, "shield", shieldHealth, player, "sallyShieldShareCooldown", ESCUDO_LADRONA.CD_SHARE)
				return
			end
			duration -= 1
			task.wait(1)
		end
		if shieldHealth and shieldHealth.Parent then
			romperEscudoLadrona(objetivo, "shield", shieldHealth, player, "sallyShieldShareCooldown", ESCUDO_LADRONA.CD_SHARE)
		end
	end)
end

abilities["flyStart"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	if not character:HasTag("flying") then
		character:AddTag("flying")
	end
	local assetsFolder = game:GetService("ServerStorage"):FindFirstChild("assets")
	if assetsFolder then
		local tarotEffectTemplate = assetsFolder:FindFirstChild("Tarot effect")
		if tarotEffectTemplate and not hrp:FindFirstChild("Thief_TarotEffect") then
			local tarotClone = tarotEffectTemplate:Clone()
			tarotClone.Name = "Thief_TarotEffect"
			tarotClone.Parent = hrp
			if tarotClone:IsA("ParticleEmitter") then
				tarotClone.Enabled = true
			else
				for _, descendant in pairs(tarotClone:GetDescendants()) do
					if descendant:IsA("ParticleEmitter") then descendant.Enabled = true end
				end
			end
		end
	end
	if character:GetAttribute("IsAmyPrime") or character:HasTag("amyrosefrontier") then
		helpers.playGlobalSound(hrp, "rbxassetid://123380949470010", 2.5, 15, 10000, "Thief_FlyStart")
		local AMY_FLY_VOICES = {
			"rbxassetid://140316680226918", "rbxassetid://133190584470995",
			"rbxassetid://132137497444676", "rbxassetid://128889033223371"
		}
		local voice = AMY_FLY_VOICES[math.random(1, #AMY_FLY_VOICES)]
		helpers.playGlobalSound(hrp, voice, 3, 15, 10000, "Thief_FlyVoice")
		local loopFly = Instance.new("Sound")
		loopFly.Name = "Thief_FlyLoop"
		loopFly.SoundId = "rbxassetid://137400140305743"
		loopFly.Volume = 1.5
		loopFly.Looped = true
		local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
		if sfxGroup then loopFly.SoundGroup = sfxGroup end
		loopFly.Parent = hrp
		loopFly:Play()
		Debris:AddItem(loopFly, 5.5)
	else
		helpers.playGlobalSound(hrp, "rbxassetid://8208593535", 2.5, 15, 10000, "Thief_FlyStart")
		local loopFly = Instance.new("Sound")
		loopFly.Name = "Thief_FlyLoop"
		loopFly.SoundId = "rbxassetid://9064077163"
		loopFly.Volume = 1.5
		loopFly.Looped = true
		local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
		if sfxGroup then loopFly.SoundGroup = sfxGroup end
		loopFly.Parent = hrp
		loopFly:Play()
		Debris:AddItem(loopFly, 5.5)
	end
end

abilities["flyEnd"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	if character:HasTag("flying") then
		character:RemoveTag("flying")
	end
	local activeTarotEffect = hrp:FindFirstChild("Thief_TarotEffect")
	if activeTarotEffect then
		if activeTarotEffect:IsA("ParticleEmitter") then
			activeTarotEffect.Enabled = false
		else
			for _, descendant in pairs(activeTarotEffect:GetDescendants()) do
				if descendant:IsA("ParticleEmitter") then descendant.Enabled = false end
			end
		end
		Debris:AddItem(activeTarotEffect, 2)
	end
	local loopFly = hrp:FindFirstChild("Thief_FlyLoop")
	if loopFly then
		TweenService:Create(loopFly, TweenInfo.new(0.3), {Volume = 0}):Play()
		Debris:AddItem(loopFly, 0.4)
	end
end

abilities["punch"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	helpers.playGlobalSound(hrp, "rbxassetid://2174941179", 1.25, 25, 100, "Thief_Swing", 1)
	if not character:HasTag("invincibility") then
		character:AddTag("invincibility")
	end
	task.delay(0.25, function()
		if not character or not character.Parent then return end
		if character:HasTag("invincibility") then
			character:RemoveTag("invincibility")
		end
		local origin = hrp.Position
		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Exclude
		overlapParams.FilterDescendantsInstances = {character}
		overlapParams.MaxParts = 10
		local parts = workspace:GetPartBoundsInRadius(origin, 12.5, overlapParams)
		local processedChars = {}
		for _, part in ipairs(parts) do
			local targetChar = part.Parent
			if targetChar and targetChar:IsA("Model") and not processedChars[targetChar] then
				local targetHrp = targetChar:FindFirstChild("HumanoidRootPart")
				local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
				if targetHrp and targetHum and targetHum.Health > 0 and (targetChar:HasTag("exe") or targetChar:HasTag("decoy")) then
					processedChars[targetChar] = true
					local targetPlayer = Players:GetPlayerFromCharacter(targetChar)
					local targetEntity = targetPlayer or (targetChar:HasTag("decoy") and targetChar) or nil
					if targetEntity then
						if targetChar:HasTag("blocking") then
							targetChar:RemoveTag("blocking")
							soundEffects.playSound(targetEntity, "blocked")
							local dir = (hrp.Position - targetHrp.Position).Unit
							if dir.Magnitude < 0.01 then dir = hrp.CFrame.LookVector end
							stunning.ApplyStun(player, 1.5, targetChar, {
								vector = dir * 45 + Vector3.new(0, 15, 0),
								duration = 0.5,
								power = Vector3.new(20000, 0, 20000)
							})
							helpers.playGlobalSound(hrp, "rbxassetid://5086517804", 1, 35, 10000, "Thief_Stun", 1)
							break
						else
							local dir = (targetHrp.Position - origin).Unit
							if dir.Magnitude < 0.01 then dir = hrp.CFrame.LookVector end
							stunning.ApplyStun(targetEntity, 2, character, {
								vector = dir * 45,
								duration = 0.5,
								power = Vector3.new(15000, 0, 15000)
							}, "KnucklesPunch")
							helpers.playGlobalSound(hrp, "rbxassetid://2900319240", 2, 35, 10000, "Thief_Hit", 1)
							helpers.playGlobalSound(targetHrp, "rbxassetid://5086517804", 1, 35, 10000, "Thief_Stun", 1)
							break
						end
					end
				end
			end
		end
	end)
end

abilities["block"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	soundEffects.playSound(player, "blocking")
	if character:HasTag("blocking") then return end
	character:AddTag("blocking")

	EncenderAura(character)

	local addedHitbox, addedMotor = nil, nil
	local torsoFolder = character:FindFirstChild("torso")
	local actualTorsoPart = torsoFolder and torsoFolder:FindFirstChild("torso")
	if torsoFolder and actualTorsoPart and hrp then
		local oldHitbox = torsoFolder:FindFirstChild("blockHitbox")
		if oldHitbox then oldHitbox:Destroy() end
		local oldMotor = hrp:FindFirstChild("blockHitbox")
		if oldMotor then oldMotor:Destroy() end
		local dummy = game:GetService("ServerStorage"):FindFirstChild("characters") and game:GetService("ServerStorage").characters:FindFirstChild("knuckles")
		if dummy and dummy:FindFirstChild("torso") and dummy.torso:FindFirstChild("blockHitbox") then
			local sourceHitbox = dummy.torso.blockHitbox
			local sourceMotor = dummy:FindFirstChild("HumanoidRootPart") and dummy.HumanoidRootPart:FindFirstChild("blockHitbox")
			if sourceMotor then
				addedHitbox = sourceHitbox:Clone()
				addedHitbox.Parent = torsoFolder
				addedHitbox.CFrame = actualTorsoPart.CFrame
				addedMotor = Instance.new("Motor6D")
				addedMotor.Name = "blockHitbox"
				addedMotor.Part0 = hrp
				addedMotor.Part1 = addedHitbox
				addedMotor.C0 = sourceMotor.C0
				addedMotor.C1 = sourceMotor.C1
				addedMotor.Parent = hrp
			end
		end
	end
	task.spawn(function()
		local durationLimit = 15
		while durationLimit > 0 and character and character.Parent do
			if not character:HasTag("blocking") then break end
			durationLimit -= 1
			task.wait(0.1)
		end
		if character and character.Parent then
			if character:HasTag("blocking") then character:RemoveTag("blocking") end
			ApagarAura(character)
			if addedHitbox then addedHitbox:Destroy() end
			if addedMotor then addedMotor:Destroy() end
			helpers.triggerWheeeeePassive(player, character)
		end
	end)
end

abilities["push"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	helpers.playGlobalSound(hrp, "rbxassetid://8741569477", 0.8, 25, 10000, "Thief_PushBoost", 1)
	local loopSound = Instance.new("Sound")
	loopSound.Name = "Thief_PushRocket"
	loopSound.SoundId = "rbxassetid://4454997815"
	loopSound.Volume = 1
	loopSound.RollOffMinDistance = 10
	loopSound.RollOffMaxDistance = 10000
	loopSound.RollOffMode = Enum.RollOffMode.Inverse
	loopSound.Looped = true
	local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
	if sfxGroup then loopSound.SoundGroup = sfxGroup end
	loopSound.Parent = hrp
	loopSound:Play()
	Debris:AddItem(loopSound, 3)
	character:AddTag("pushing")
	local pushHitbox = Instance.new("Part")
	pushHitbox.Name = "pushHitbox"
	pushHitbox.Size = Vector3.new(3.25, 5.5, 3.75)
	pushHitbox.Transparency = 1
	pushHitbox.CanCollide = false
	pushHitbox.Massless = true
	pushHitbox.Parent = character
	local motor = Instance.new("Motor6D")
	motor.Name = "pushHitboxWeld"
	motor.Part0 = hrp
	motor.Part1 = pushHitbox
	motor.C0 = CFrame.new(0, -0.3, 0)
	motor.Parent = hrp
	local activeWelds = {}
	local hitDebounce = {}
	local lv = Instance.new("LinearVelocity")
	lv.Name = "pushBoost"
	lv.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
	lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	lv.MaxAxesForce = Vector3.new(50000, 0, 50000)
	lv.Parent = hrp
	local hum = character:FindFirstChildOfClass("Humanoid")
	local function updatePushVel()
		if not lv or not lv.Parent then return end
		if hum and hum.MoveDirection.Magnitude > 0 then
			lv.VectorVelocity = hum.MoveDirection * 75
		else
			lv.VectorVelocity = hrp.CFrame.LookVector * 75
		end
	end
	updatePushVel()
	local steerConn
	steerConn = RunService.Heartbeat:Connect(function() 
		if not lv or not lv.Parent then
			if steerConn then steerConn:Disconnect() end
			return
		end
		updatePushVel()
	end)

	local touchConn = pushHitbox.Touched:Connect(function(hit)
		local targetCharacter = hit:FindFirstAncestorOfClass("Model")
		if not targetCharacter or not targetCharacter:FindFirstChild("Humanoid") then return end
		if targetCharacter == character then return end
		if not targetCharacter:HasTag("exe") and not targetCharacter:HasTag("decoy") then return end
		if targetCharacter:HasTag("stunned") then return end
		if #activeWelds > 0 then return end
		if hitDebounce[targetCharacter] then return end
		hitDebounce[targetCharacter] = true
		local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
		if targetRoot then
			helpers.playGlobalSound(targetRoot, "rbxassetid://9117969717", 3, 10, 10000, "Thief_PushHit", 1)
			if not targetCharacter:HasTag("stunned") then targetCharacter:AddTag("stunned") end
			if not character:HasTag("iframes") then
				character:AddTag("invincibility")
				character:AddTag("iframes")
			end
			targetCharacter:AddTag("pushed")

			local targetPlayer = Players:GetPlayerFromCharacter(targetCharacter)
			if not targetPlayer and targetCharacter:HasTag("Dummy") and RunService:IsStudio() then
				targetPlayer = _G.GetPlayerProxy(targetCharacter)
			end

			local tEntity = targetPlayer or (targetCharacter:HasTag("decoy") and targetCharacter) or nil
			if tEntity then
				stunning.ApplyDamage(tEntity, "MetalSonicPush")
			end

			local targetHum = targetCharacter:FindFirstChildOfClass("Humanoid")
			if targetHum then targetHum.PlatformStand = true end
			for _, part in ipairs(targetCharacter:GetChildren()) do
				if part:IsA("BasePart") then
					part.Massless = true
					if part.Name == "HumanoidRootPart" or part.Name == "Torso" then
						part.CanCollide = false
						part.CanQuery = false
					end
				end
			end
			local pushMotor = Instance.new("Motor6D")
			pushMotor.Name = "ThiefPushWeld"
			pushMotor.Part0 = pushHitbox
			pushMotor.Part1 = targetRoot
			local offsetDistance = 2.5 
			local C0_offset_from_hitbox = CFrame.new(0, 0, -offsetDistance) 
			local joint_world_cframe = pushHitbox.CFrame * C0_offset_from_hitbox
			local target_final_pos_world = joint_world_cframe.Position
			local desired_target_world_cframe_aligned_with_push = CFrame.new(target_final_pos_world) * joint_world_cframe.Rotation
			local rotation_to_face_away = CFrame.Angles(0, math.rad(180), 0)
			local desired_target_world_cframe_facing_away = desired_target_world_cframe_aligned_with_push * rotation_to_face_away
			local C1_calculated = desired_target_world_cframe_facing_away:ToObjectSpace(joint_world_cframe)
			pushMotor.C0 = C0_offset_from_hitbox
			pushMotor.C1 = C1_calculated
			pushMotor.Parent = pushHitbox
			local pushedValue = nil
			if targetPlayer then
				local displayPlayers = game:GetService("ReplicatedStorage"):FindFirstChild("displayPlayers")
				local targetDisplayer = displayPlayers and displayPlayers:FindFirstChild(targetPlayer.Name)
				if targetDisplayer then
					pushedValue = Instance.new("BoolValue")
					pushedValue.Name = "pushed"
					pushedValue.Value = true
					pushedValue.Parent = targetDisplayer
				end
				guiModule.changePlayerStats(targetPlayer, { stunned = true })
			end
			table.insert(activeWelds, {weld = pushMotor, target = targetCharacter, pushedValue = pushedValue})
		end
	end)
	task.delay(3, function()
		if steerConn then steerConn:Disconnect() end
		if touchConn then touchConn:Disconnect() end
		if not character or not character.Parent then return end
		if character:HasTag("pushing") then character:RemoveTag("pushing") end
		if pushHitbox then pushHitbox:Destroy() end
		if lv then lv:Destroy() end
		if character:HasTag("iframes") then
			character:RemoveTag("invincibility")
			character:RemoveTag("iframes")
		end
		if loopSound then loopSound:Destroy() end
		for _, data in ipairs(activeWelds) do
			local targetChar = data.target
			local w = data.weld
			if w then w:Destroy() end
			if data.pushedValue then data.pushedValue:Destroy() end
			if targetChar and targetChar.Parent then
				if targetChar:HasTag("stunned") then targetChar:RemoveTag("stunned") end
				if targetChar:HasTag("pushed") then targetChar:RemoveTag("pushed") end
				for _, part in ipairs(targetChar:GetChildren()) do
					if part:IsA("BasePart") then
						part.Massless = false
						if part.Name == "HumanoidRootPart" or part.Name == "Torso" then
							part.CanCollide = true
							part.CanQuery = true
						end
					end
				end
				local tRoot = targetChar:FindFirstChild("HumanoidRootPart")
				local tHum = targetChar:FindFirstChildOfClass("Humanoid")
				if tRoot then
					local rayParams = RaycastParams.new()
					rayParams.FilterDescendantsInstances = { targetChar }
					rayParams.FilterType = Enum.RaycastFilterType.Blacklist
					local attachment0 = Instance.new("Attachment")
					attachment0.Parent = tRoot
					local worldAttachment = Instance.new("Attachment")
					worldAttachment.Parent = workspace.Terrain
					worldAttachment.WorldPosition = tRoot.Position
					local alignOri = Instance.new("AlignOrientation")
					alignOri.Attachment0 = attachment0
					alignOri.Attachment1 = worldAttachment
					alignOri.RigidityEnabled = true
					alignOri.MaxTorque = math.huge
					alignOri.Parent = tRoot
					local result = workspace:Raycast(tRoot.Position, Vector3.new(0, -10, 0), rayParams)
					if result then
						local heightOffset = tHum and tHum.HipHeight or 2
						tRoot.CFrame = CFrame.new(result.Position + Vector3.new(0, heightOffset, 0), result.Position + Vector3.new(0, heightOffset, 0) + tRoot.CFrame.LookVector)
					end
					task.delay(0.35, function()
						if alignOri then alignOri:Destroy() end
						if attachment0 then attachment0:Destroy() end
						if worldAttachment then worldAttachment:Destroy() end
					end)
				end
				if tHum then
					tHum.PlatformStand = false
					tHum:ChangeState(Enum.HumanoidStateType.Running)
				end
				local targetPlayer = Players:GetPlayerFromCharacter(targetChar)
				if not targetPlayer and targetChar:HasTag("Dummy") and RunService:IsStudio() then
					targetPlayer = _G.GetPlayerProxy(targetChar)
				end
				local tEntity = targetPlayer or (targetChar:HasTag("decoy") and targetChar) or nil
				if tEntity then
					if targetPlayer then guiModule.changePlayerStats(targetPlayer, { stunned = false }) end
					stunning.ApplyStun(tEntity, 1.25, player, nil)
				end
			end
		end
	end)
end

abilities["selfDestruct"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	helpers.playGlobalSound(hrp, "rbxassetid://6783209805", 2.7, 40, 10000, "Thief_SDWarning", 1)
	character:AddTag("selfDestructing")
	task.delay(3, function()
		if not character or not character.Parent then return end
		if character:HasTag("selfDestructing") then
			character:RemoveTag("selfDestructing")
			if character:HasTag("exe") or not character:HasTag("alive") then return end
			helpers.playGlobalSound(hrp, "rbxassetid://142070127", 3, 40, 10000, "Thief_Explosion", 1)
			local explosionFx = Instance.new("Explosion")
			explosionFx.BlastRadius = 0
			explosionFx.BlastPressure = 0
			explosionFx.Position = hrp.Position
			explosionFx.Parent = workspace
			for _, p in ipairs(Players:GetPlayers()) do
				local c = p.Character
				if c and c:HasTag("exe") then
					local cRoot = c:FindFirstChild("HumanoidRootPart")
					if cRoot then
						local dist = (cRoot.Position - hrp.Position).Magnitude
						if dist <= 50 then
							local dir = (cRoot.Position - hrp.Position).Unit
							local kbInfo = {
								vector = dir * 65 + Vector3.new(0, 15, 0),
								duration = 0.5,
								power = Vector3.new(25000, 25000, 25000)
							}
							stunning.ApplyStun(p, 6, character, kbInfo, "MetalSonicSelfDestruct")
							helpers.playGlobalSound(cRoot, "rbxassetid://5086517804", 1, 35, 10000, "Thief_Stun", 1)
						end
					end
				end
			end
			local displayer = ReplicatedStorage.displayPlayers:FindFirstChild(player.Name)
			local hp = displayer and displayer:FindFirstChild("health")
			if hp then hp.Value = 0 end
		end
	end)
end

abilities["boost"] = function(player, character, hrp, targetPos, extraArg)
	if not character then return end
	character:AddTag("invincibility")
	task.delay(1.5, function()
		if character and character.Parent then character:RemoveTag("invincibility") end
	end)
	helpers.playGlobalSound(hrp, "rbxassetid://8741569477", 0.8, 25, 10000, "Thief_BoostStart", 1)
end

abilities["boostLand"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	if character:HasTag("invincibility") then character:RemoveTag("invincibility") end
	replication.handleReplication(nil, "forcedLandingParticles", character)
	helpers.playGlobalSound(hrp, "rbxassetid://135773513465179", 2, 15, 10000, "Thief_BoostLand", 1)
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = {character}
	local parts = workspace:GetPartBoundsInRadius(hrp.Position, 25, overlapParams)
	local hitTargets = {}
	for _, part in ipairs(parts) do
		local model = part.Parent
		if model and (model:HasTag("exe") or model:HasTag("decoy")) and not hitTargets[model] then
			hitTargets[model] = true
			local targetPlayer = Players:GetPlayerFromCharacter(model)
			local targetEntity = targetPlayer or (model:HasTag("decoy") and model) or nil
			if targetEntity then
				local targetHrp = model:FindFirstChild("HumanoidRootPart")
				local dir = targetHrp and (targetHrp.Position - hrp.Position).Unit or hrp.CFrame.LookVector
				if dir.Magnitude < 0.1 then dir = hrp.CFrame.LookVector end
				local kbInfo = {
					vector = dir * 70,
					power = Vector3.new(20000, 0, 20000),
					duration = 0.85
				}
				-- [EXE-IFRAME V2] Anti-toque: silenciamos el impacto si el EXE estaba
				-- en iframe (la puerta central ya bloqueó el golpe).
				local _, exeWhiffed = stunning.ApplyStun(targetEntity, 2, character, kbInfo, "ShadowBoost")
				if targetPlayer and not exeWhiffed then
					soundEffects.playSound(targetPlayer, 'hit')
				end
			end
		end
	end
end

abilities["speedRadius"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	soundEffects.playSound(player, 'speedRadius')
	if not character:HasTag("speedRadius") then
		character:AddTag("speedRadius")
		replication.handleReplication(nil, "setSpeedRadiusParticles", character)
		task.spawn(function()
			local affectedPlayers = {}
			while character and character.Parent and character:HasTag("speedRadius") do
				local sourceRootPart = character:FindFirstChild("HumanoidRootPart")
				if not sourceRootPart then break end
				local currentTickAffected = {}
				local playersInRange = {}
				for _, targetPlayer in ipairs(Players:GetPlayers()) do
					if targetPlayer == player then continue end
					local targetCharacter = targetPlayer.Character
					if targetCharacter and targetCharacter.Parent and not targetCharacter:HasTag("exe") then
						local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
						if targetRoot then
							local dist = (sourceRootPart.Position - targetRoot.Position).Magnitude
							if dist <= 55 then
								playersInRange[targetPlayer.UserId] = targetCharacter
							end
						end
					end
				end
				for userId, char in pairs(playersInRange) do
					if not char:HasTag("speedRadiusBoost") then
						char:AddTag("speedRadiusBoost")
						replication.handleReplication(nil, "setSpeedRadiusParticles", char)
					end
					currentTickAffected[userId] = true
					affectedPlayers[userId] = true
				end
				for userId, _ in pairs(affectedPlayers) do
					if not currentTickAffected[userId] then
						local p = Players:GetPlayerByUserId(userId)
						if p and p.Character then p.Character:RemoveTag("speedRadiusBoost") end
						affectedPlayers[userId] = nil
					end
				end
				task.wait(0.5)
			end
			for userId, _ in pairs(affectedPlayers) do
				local p = Players:GetPlayerByUserId(userId)
				if p and p.Character then p.Character:RemoveTag("speedRadiusBoost") end
			end
		end)
		task.delay(8, function()
			if character and character.Parent and character:HasTag("speedRadius") then
				character:RemoveTag("speedRadius")
			end
		end)
	end
end

abilities["barrier"] = function(player, character, hrp, targetPos, extraArg)
	if not targetPos then return end
	local localStorage = game:GetService("ReplicatedStorage"):FindFirstChild("localStorage")
	local barrierModel = localStorage and localStorage:FindFirstChild("barrier")
	if barrierModel then
		local barrier = barrierModel:Clone()
		barrier.CFrame = CFrame.new(targetPos)
		barrier.Name = player.Name .. "'s Thief Barrier"
		barrier.Transparency = 0
		barrier.Parent = workspace
		if barrier:FindFirstChild("barrier") then barrier.barrier:Play() end
		barrier:AddTag("barrier")
		replication.handleReplication(nil, "setBarrier", barrier)
		task.delay(5, function()
			if barrier then barrier:Destroy() end
		end)
	end
end

abilities["barrierPlace"] = function(player, character, hrp, targetPos, extraArg)
	local placeCFrame = targetPos
	if not placeCFrame then return end
	local localStorage = game:GetService("ReplicatedStorage"):FindFirstChild("localStorage")
	local barrierModel = localStorage and localStorage:FindFirstChild("barrier")
	if barrierModel then
		local barrier = barrierModel:Clone()
		barrier.CFrame = placeCFrame
		barrier.Name = player.Name .. "'s Thief Barrier"
		barrier.Transparency = 0
		barrier.Parent = workspace
		if barrier:FindFirstChild("barrier") then
			barrier.barrier:Play()
		end
		barrier:AddTag("barrier")
		replication.handleReplication(nil, "setBarrier", barrier)
		task.delay(5, function()
			if barrier and barrier.Parent then barrier:Destroy() end
		end)
	end
end

abilities["barrierCancel"] = function(player, character, hrp, targetPos, extraArg)
end

abilities["grappleEquip"] = function(player, character, hrp, targetPos, extraArg)
	if not hrp then return end
	helpers.playGlobalSound(hrp, "rbxassetid://7405483764", 1.5, 10, 10000, "Thief_GrappleEquip", 1)
end

abilities["grappleShoot"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp or not targetPos then return end
	helpers.playGlobalSound(hrp, "rbxassetid://4780469887", 2.5, 100, 10000, "Thief_GrappleShoot", 1)
	local dist = (targetPos - hrp.Position).Magnitude
	local beamPart = Instance.new("Part")
	beamPart.Color = Color3.fromRGB(0, 0, 0)
	beamPart.Material = Enum.Material.Neon
	beamPart.Anchored = true
	beamPart.CanCollide = false
	beamPart.CanQuery = false
	beamPart.Size = Vector3.new(0.15, 0.15, dist)
	beamPart.CFrame = CFrame.lookAt(hrp.Position, targetPos) * CFrame.new(0, 0, -dist / 2)
	beamPart.Parent = workspace
	Debris:AddItem(beamPart, 0.2)

	local targetChar = extraArg
	if targetChar and targetChar:IsA("Model") and targetChar:FindFirstChild("HumanoidRootPart") then
		local tPlayer = Players:GetPlayerFromCharacter(targetChar)
		local tEntity = tPlayer or (targetChar:HasTag("decoy") and targetChar) or nil
		if tEntity then
			stunning.ApplyDamage(tEntity, 15)
		end
		if targetChar:HasTag("kolossos") and targetChar:HasTag("exe") and targetChar:HasTag("blocking") then
			helpers.pullThiefToTarget(character, targetChar)
		else
			helpers.pullTargetToThief(character, targetChar)
		end
	end
end

abilities["grappleCancel"] = function(player, character, hrp, targetPos, extraArg)
end

abilities["remoteTrap"] = function(player, character, hrp, targetPos, extraArg)
	if not targetPos then return end
	local serverAssetsFolder = game:GetService("ServerStorage"):FindFirstChild("assets")
	if not serverAssetsFolder then return end
	local trapModel = serverAssetsFolder:FindFirstChild("remoteTrap")
	if not trapModel then return end
	local trapClone = trapModel:Clone()
	trapClone.Name = "" .. player.Name .. "'s Thief RemoteTrap"
	trapClone:PivotTo(CFrame.new(targetPos))
	trapClone:AddTag("activeTrap")
	trapClone:AddTag("remoteTrap")
	trapClone:AddTag("structure")
	trapClone.Parent = workspace
	if trapClone:FindFirstChild("metal") and trapClone.metal:FindFirstChild("placed") then
		trapClone.metal.placed:Play()
	end
	task.spawn(function()
		local triggered = false
		local detectionRate = 0.1
		local REMOTE_TRAP_DETECTION_RANGE = 14
		local REMOTE_TRAP_SUCTION_DURATION = 1.2
		local REMOTE_TRAP_KNOCKBACK_STRENGTH = 60
		local REMOTE_TRAP_KNOCKBACK_DURATION = 0.8
		local REMOTE_TRAP_KNOCKBACK_POWER = Vector3.new(20000, 20000, 20000)
		local REMOTE_TRAP_STUN_DURATION = 2
		while trapClone.Parent and not triggered do
			task.wait(detectionRate)
			local trapCenter = trapClone.PrimaryPart and trapClone.PrimaryPart.Position or trapClone:GetPivot().Position
			if not trapCenter then break end
			local potentialTargets = CollectionService:GetTagged("exe")
			for _, enemy in ipairs(potentialTargets) do
				if enemy and enemy.Parent and not enemy:HasTag("dead") and not enemy:HasTag("stunned") then
					local hrpEnemy = enemy:FindFirstChild("HumanoidRootPart")
					local humEnemy = enemy:FindFirstChildOfClass("Humanoid")
					if hrpEnemy and humEnemy then
						local dist = (hrpEnemy.Position - trapCenter).Magnitude
						if dist <= REMOTE_TRAP_DETECTION_RANGE then
							triggered = true
							if trapClone:FindFirstChild("metal") then
								if trapClone.metal:FindFirstChild("warning") then trapClone.metal.warning:Play() end
								if trapClone.metal:FindFirstChild("beep") then trapClone.metal.beep:Play() end
							end
							local suctionConnection
							local suctionEndTime = tick() + REMOTE_TRAP_SUCTION_DURATION
							suctionConnection = RunService.Heartbeat:Connect(function()
								if tick() >= suctionEndTime or not hrpEnemy or not hrpEnemy.Parent or not trapClone or not trapClone.Parent then
									if suctionConnection then suctionConnection:Disconnect() end
									return
								end
								local currentTrapPos = trapClone.PrimaryPart and trapClone.PrimaryPart.Position or trapClone:GetPivot().Position
								if currentTrapPos then
									local vecToCenter = currentTrapPos - hrpEnemy.Position
									local distToCenter = vecToCenter.Magnitude
									if distToCenter > 2.5 then
										local forceStrength = 70 + ((REMOTE_TRAP_DETECTION_RANGE - distToCenter) * 4)
										local dir = vecToCenter.Unit
										hrpEnemy.AssemblyLinearVelocity = (dir * forceStrength) + Vector3.new(0, 5, 0)
									else
										hrpEnemy.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
										local currentY = hrpEnemy.Position.Y
										hrpEnemy.CFrame = hrpEnemy.CFrame:Lerp(CFrame.new(currentTrapPos.X, currentY, currentTrapPos.Z) * hrpEnemy.CFrame.Rotation, 0.2)
									end
								end
							end)
							task.wait(REMOTE_TRAP_SUCTION_DURATION)
							if suctionConnection then suctionConnection:Disconnect() end
							if trapClone and trapClone.Parent then
								if trapClone:FindFirstChild("metal") then
									if trapClone.metal:FindFirstChild("explosion") then trapClone.metal.explosion:Play() end
									local trapParticles = trapClone.metal:FindFirstChild("particles")
									if trapParticles then
										for _, p in pairs(trapParticles:GetChildren()) do p.Enabled = true end
										task.delay(0.5, function()
											for _, p in pairs(trapParticles:GetChildren()) do p.Enabled = false end
										end)
									end
								end
								for _, k in pairs(trapClone:GetChildren()) do
									if k:IsA("MeshPart") then k.Transparency = 1 end
								end
								if enemy and enemy.Parent then
									local finalHRP = enemy:FindFirstChild("HumanoidRootPart")
									local finalTrapPos = trapClone.PrimaryPart and trapClone.PrimaryPart.Position or trapClone:GetPivot().Position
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
											local targetEntity = targetPlayer or (enemy:HasTag("decoy") and enemy) or nil
											if targetEntity then
												stunning.ApplyStun(targetEntity, REMOTE_TRAP_STUN_DURATION, character, kbInfo, "RougeC4")
												if targetPlayer then soundEffects.playSound(targetPlayer, "stun") end
											end
										end
									end
								end
								task.delay(3, function()
									if trapClone then trapClone:Destroy() end
								end)
							end
							break
						end
					end
				end
			end
		end
	end)
end

abilities["sensors"] = function(player, character, hrp, targetPos, extraArg)
	if not targetPos then return end
	local serverAssetsFolder = game:GetService("ServerStorage"):FindFirstChild("assets")
	if not serverAssetsFolder then return end
	local sensorModel = serverAssetsFolder:FindFirstChild("sensor"):Clone()
	for _, part in ipairs(sensorModel:GetDescendants()) do
		if part:IsA("BasePart") then part.Anchored = true; part.CanCollide = false end
	end
	local modelCF, modelSize = sensorModel:GetBoundingBox()
	local currentPivot = sensorModel:GetPivot()
	local distFromPivotToBase = currentPivot.Position.Y - (modelCF.Position.Y - modelSize.Y / 2)
	local sensorcastParams = RaycastParams.new()
	sensorcastParams.FilterType = Enum.RaycastFilterType.Exclude
	sensorcastParams.FilterDescendantsInstances = { sensorModel, character }
	local rayOrigin = targetPos + Vector3.new(0, 4, 0)
	local rayDirection = Vector3.new(0, -10, 0)
	local result = workspace:Raycast(rayOrigin, rayDirection, sensorcastParams)
	local finalY = result and ((result.Position.Y + distFromPivotToBase) - 0.9) or ((targetPos.Y + distFromPivotToBase) - 0.9)
	local finalPosition = Vector3.new(targetPos.X, finalY, targetPos.Z)
	local taggedSensors = CollectionService:GetTagged("" .. player.Name .. "'s spellThief_sensor")
	if #taggedSensors >= 10 then
		local oldest = taggedSensors[1]
		if oldest then oldest:Destroy() end
	end
	sensorModel.Name = "" .. player.Name .. "'s spellThief_sensor" .. tostring(#taggedSensors + 1)
	sensorModel:PivotTo(CFrame.new(finalPosition))
	sensorModel:AddTag("" .. player.Name .. "'s spellThief_sensor")
	sensorModel:AddTag("sensor")
	sensorModel.Parent = workspace
	if sensorModel:FindFirstChild("main") and sensorModel.main:FindFirstChild("placed") then
		sensorModel.main.placed:Play()
	end
	task.spawn(function()
		while task.wait(0.1) do
			if not sensorModel or not sensorModel.Parent then break end
			local sensorPos = sensorModel.PrimaryPart and sensorModel.PrimaryPart.Position or sensorModel:GetPivot().Position
			if not sensorPos then break end
			for _, p in ipairs(Players:GetPlayers()) do
				local c = p.Character
				if not c or c == character then continue end
				local l_hrp = c:FindFirstChild("HumanoidRootPart")
				if not l_hrp then continue end
				local distance = (sensorPos - l_hrp.Position).Magnitude
				if distance <= 25 then
					if c:HasTag("exe") and not c:HasTag("dead") and not c:HasTag("indicated") then
						c:AddTag("indicated")
						task.spawn(function()
							task.wait(12)
							if c and c.Parent then c:RemoveTag("indicated") end
						end)
						local beep = Instance.new("Sound")
						beep.SoundId = "rbxassetid://9113399562"
						beep.Volume = 2
						beep.RollOffMinDistance = 50
						beep.RollOffMaxDistance = 200
						beep.Parent = sensorModel.PrimaryPart or sensorModel:FindFirstChildWhichIsA("BasePart")
						beep:Play()
						if sensorModel:FindFirstChild("main") then
							local spark = Instance.new("ParticleEmitter")
							spark.Texture = "rbxassetid://243098098"
							spark.Color = ColorSequence.new(Color3.fromRGB(255, 50, 50))
							spark.Size = NumberSequence.new(0.5, 0)
							spark.Lifetime = NumberRange.new(0.5)
							spark.Speed = NumberRange.new(15)
							spark.SpreadAngle = Vector2.new(360, 360)
							spark.Parent = sensorModel.main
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
	end)
end

abilities["flashbang"] = function(player, character, hrp, targetPos, extraArg)
	if not targetPos then return end
	local serverAssetsFolder = game:GetService("ServerStorage"):FindFirstChild("assets")
	if not serverAssetsFolder then return end
	local flashbangModel = serverAssetsFolder:FindFirstChild("flashbang")
	if not flashbangModel then return end
	local flashbangClone = flashbangModel:Clone()
	local flashbangNeon = flashbangClone:FindFirstChild("neon")
	flashbangClone.Name = player.Name .. "_ThiefFlashbang"
	flashbangClone:PivotTo(CFrame.new(targetPos))
	flashbangClone.Parent = workspace
	replication.handleReplication(nil, "tweenFlashbangPosition", { targetPos.X, targetPos.Y, targetPos.Z })
	if flashbangNeon and flashbangNeon:FindFirstChild("armed") then
		flashbangNeon.armed:Play()
	end
	if flashbangNeon then
		local sparks = flashbangNeon:FindFirstChild("sparks")
		if sparks and sparks:FindFirstChild("sparks") then
			sparks.sparks.Enabled = true
		end
	end
	task.delay(0.7, function()
		if flashbangClone and flashbangClone.Parent and flashbangNeon then
			if flashbangNeon:FindFirstChild("explosion") then
				flashbangNeon.explosion:Play()
			end
			local sparks = flashbangNeon:FindFirstChild("sparks")
			if sparks then
				if sparks:FindFirstChild("sparks") then sparks.sparks.Enabled = false end
				if sparks:FindFirstChild("explosion") then sparks.explosion.Enabled = true end
				if sparks:FindFirstChild("radius") then sparks.radius.Enabled = true end
				if sparks:FindFirstChild("circle") then sparks.circle.Enabled = true end
			end
			if flashbangClone:FindFirstChild("metal") then flashbangClone.metal.Transparency = 1 end
			flashbangNeon.Transparency = 1
			if flashbangClone:FindFirstChild("top") then flashbangClone.top.Transparency = 1 end
			local overlapParams = OverlapParams.new()
			overlapParams.FilterType = Enum.RaycastFilterType.Exclude
			overlapParams.FilterDescendantsInstances = { flashbangClone, character }
			local hitbox = flashbangClone:FindFirstChild("hitbox")
			if hitbox then
				local partsInHitbox = workspace:GetPartsInPart(hitbox, overlapParams)
				local processed = {}
				for _, partInstance in ipairs(partsInHitbox) do
					local model = partInstance.Parent
					if model and model:IsA("Model") and not processed[model] then
						processed[model] = true
						local targetPlayer = Players:GetPlayerFromCharacter(model)
						if targetPlayer and model ~= character then
							if CollectionService:HasTag(model, "exe") or CollectionService:HasTag(model, "decoy") then
								replication.handleReplication(targetPlayer, "blinded")
								task.spawn(function()
									task.wait(3.7)
									if targetPlayer then
										replication.handleReplication(targetPlayer, "dazed")
									end
								end)
							end
						end
					end
				end
			end
		end
		task.spawn(function()
			task.wait(0.6)
			if sparks then
				if sparks:FindFirstChild("explosion") then sparks.explosion.Enabled = false end
				if sparks:FindFirstChild("radius") then sparks.radius.Enabled = false end
				if sparks:FindFirstChild("circle") then sparks.circle.Enabled = false end
			end
			task.wait(0.6)
			if flashbangClone then flashbangClone:Destroy() end
		end)
	end)
end

abilities["speedBoost"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	helpers.playGlobalSound(hrp, "rbxassetid://6007425121", 2)
	character:AddTag("thiefSpeedPhase1")
	if not character:HasTag("spellThiefHealing") then
		character:AddTag("iframes")
		character:AddTag("invincibility")
	end
	task.delay(6, function()
		if not character or not character.Parent then return end
		character:RemoveTag("thiefSpeedPhase1")
		if character:HasTag("iframes") then character:RemoveTag("iframes") end
		if character:HasTag("invincibility") then character:RemoveTag("invincibility") end
		character:AddTag("thiefSpeedPhase2")
		task.delay(6, function()
			if character and character.Parent then character:RemoveTag("thiefSpeedPhase2") end
		end)
	end)
end

abilities["overheal"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	helpers.playGlobalSound(hrp, "rbxassetid://6007425121", 2)
	character:AddTag("spellThiefHealing")
	local displayer = ReplicatedStorage.displayPlayers:FindFirstChild(player.Name)
	local healthObj = displayer and displayer:FindFirstChild("health")
	local isSolo = ReplicatedStorage:GetAttribute("LMSActive") == true
	local function applyThiefHeal(hObj, amount)
		local maxHP = hObj:GetAttribute("maxHealth") or 100
		local missing = maxHP - hObj.Value
		if missing > 0 then
			if amount <= missing then hObj.Value += amount
			else
				hObj.Value = maxHP
				local over = amount - missing
				local temp = hObj:GetAttribute("temporalHealth") or 0
				hObj:SetAttribute("temporalHealth", math.min(20, temp + over))
			end
		else
			local temp = hObj:GetAttribute("temporalHealth") or 0
			hObj:SetAttribute("temporalHealth", math.min(20, temp + amount))
		end
	end
	if isSolo then
		if healthObj and healthObj.Value > 0 then applyThiefHeal(healthObj, math.random(3, 5)) end
		replication.handleReplication(nil, "healed", character)
		task.delay(1.2, function()
			if character and character.Parent then character:RemoveTag("spellThiefHealing") end
		end)
	else
		if healthObj and healthObj.Value > 0 then applyThiefHeal(healthObj, 15) end
		replication.handleReplication(nil, "healed", character)
		task.spawn(function()
			local duration = 7
			local hasHealedOthers = false
			while duration > 0 and character:HasTag("spellThiefHealing") do
				if not character or not character.Parent then break end
				if character:HasTag("dead") or character:HasTag("downed") or character:HasTag("stunned") then break end
				local targetsHealedCount = 0
				local charRoot = character:FindFirstChild("HumanoidRootPart")
				if charRoot then
					for _, survivor in ipairs(CollectionService:GetTagged("alive")) do
						if survivor and survivor.Parent and survivor ~= character then
							local survRoot = survivor:FindFirstChild("HumanoidRootPart")
							if survRoot and (survRoot.Position - charRoot.Position).Magnitude <= 35 and not survivor:HasTag("metalsonic") then
								targetsHealedCount += 1
								hasHealedOthers = true
								local survPlayer = Players:GetPlayerFromCharacter(survivor)
								if survPlayer then
									local survDisplay = ReplicatedStorage.displayPlayers:FindFirstChild(survPlayer.Name)
									local sHealth = survDisplay and survDisplay:FindFirstChild("health")
									if sHealth then
										applyThiefHeal(sHealth, 10)
										replication.handleReplication(nil, "healed", survivor)
									end
								end
							end
						end
					end
				end
				if targetsHealedCount == 0 then
					if not hasHealedOthers then task.wait(1.2) end
					break
				end
				task.wait(1)
				duration -= 1
			end
			if character and character.Parent then character:RemoveTag("spellThiefHealing") end
		end)
	end
end

abilities["slide"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	helpers.playGlobalSound(hrp, "rbxassetid://6007425121", 2)
	soundEffects.playSound(player, 'slide')
	character:AddTag("invincibility")
	character:AddTag("iframes")
	task.delay(0.8, function()
		if player and player.Parent then
			soundEffects.stopSound(player, 'slide')
		end
	end)
	task.delay(1.2, function()
		if character and character.Parent then
			if character:HasTag("invincibility") then character:RemoveTag("invincibility") end
			if character:HasTag("iframes") then character:RemoveTag("iframes") end
		end
	end)
end

abilities["heatWave"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp or not targetPos then return end
	helpers.playGlobalSound(hrp, "rbxassetid://6007425121", 2)
	local serverAssetsFolder = game:GetService("ServerStorage"):FindFirstChild("assets")
	if not serverAssetsFolder then return end
	local projTemplate = serverAssetsFolder:FindFirstChild("heatWaveProjectile")
	local wallTemplate = serverAssetsFolder:FindFirstChild("blazeFireWall")
	if not projTemplate or not wallTemplate then return end
	local lookDir = (Vector3.new(targetPos.X, hrp.Position.Y, targetPos.Z) - hrp.Position).Unit
	if lookDir.Magnitude < 0.1 then lookDir = hrp.CFrame.LookVector end
	hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + lookDir)
	local fireWall = wallTemplate:Clone()
	local wallPos = hrp.Position + lookDir * 5
	fireWall.Anchored = true; fireWall.CanCollide = false; fireWall.CanQuery = false
	fireWall:PivotTo(CFrame.lookAt(wallPos, wallPos + lookDir))
	fireWall.Parent = character
	for _, v in pairs(fireWall:GetChildren()) do
		if v:IsA("ParticleEmitter") then v:Emit(30) end
	end
	Debris:AddItem(fireWall, 2)
	local projectile = projTemplate:Clone()
	if projectile:FindFirstChild("sound") then projectile.sound:Play() end
	local startPos = hrp.Position + Vector3.new(0, 2.5, 0) + lookDir * -4
	local projCFrame = CFrame.lookAt(startPos, startPos + lookDir) * CFrame.Angles(math.rad(90), 0, 0)
	projectile.CFrame = projCFrame
	projectile.Parent = workspace
	local HEAT_WAVE_RADIUS = 15
	local HEAT_WAVE_DISTANCE = 200
	local HEAT_WAVE_SPEED = 50
	local radiusPart = Instance.new("Part")
	radiusPart.Name = "HeatwaveRadius"
	radiusPart.Shape = Enum.PartType.Cylinder
	radiusPart.Size = Vector3.new(0.5, HEAT_WAVE_RADIUS, HEAT_WAVE_RADIUS)
	radiusPart.Transparency = 1; radiusPart.Anchored = false; radiusPart.CanCollide = false; radiusPart.Massless = true
	radiusPart.CFrame = projectile.CFrame * CFrame.Angles(0, 0, math.rad(90))
	radiusPart.Parent = projectile
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = radiusPart; weld.Part1 = projectile; weld.Parent = projectile
	local endPos = startPos + lookDir * HEAT_WAVE_DISTANCE
	local travelTime = HEAT_WAVE_DISTANCE / HEAT_WAVE_SPEED
	local tween = TweenService:Create(projectile, TweenInfo.new(travelTime, Enum.EasingStyle.Linear), {
		CFrame = CFrame.new(endPos) * projectile.CFrame.Rotation
	})
	tween:Play()
	Debris:AddItem(projectile, travelTime)
	task.spawn(function()
		local trackedEntities = {}
		local entityWelds = {}
		local anchoredRoots = {}
		local overlapParams = OverlapParams.new()
		overlapParams.FilterDescendantsInstances = { character }
		overlapParams.FilterType = Enum.RaycastFilterType.Exclude
		while projectile.Parent do
			for targetEntity, w in pairs(entityWelds) do
				if not (w and w.Parent) then
					entityWelds[targetEntity] = nil
					continue
				end
				local targetChar = targetEntity:IsA("Player") and targetEntity.Character or targetEntity
				local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
				if targetRoot then
					targetRoot.CanCollide = true; targetRoot.CanQuery = true
					local hitWall = false
					for _, part in pairs(targetRoot:GetTouchingParts()) do
						if part.Anchored and part.CanCollide and part ~= projectile and part.Name ~= "Terrain" then
							hitWall = true
							break
						end
					end
					if hitWall then
						targetRoot.Anchored = true
						table.insert(anchoredRoots, { Part = targetRoot, OriginalCollide = targetRoot.CanCollide, Entity = targetEntity })
						w:Destroy()
						entityWelds[targetEntity] = nil
						trackedEntities[targetEntity] = "collided"
						helpers.playGlobalSound(targetRoot, "rbxassetid://9113225979", 2)
					end
				end
			end
			local partsInRadius = workspace:GetPartsInPart(radiusPart, overlapParams)
			for _, part in ipairs(partsInRadius) do
				local model = part.Parent
				if model and (model:HasTag("exe") or model:HasTag("decoy")) then
					local targetPlayer = Players:GetPlayerFromCharacter(model)
					local targetEntity = targetPlayer or (model:HasTag("decoy") and model) or nil
					local targetRoot = model:FindFirstChild("HumanoidRootPart")
					if targetEntity and targetRoot and not trackedEntities[targetEntity] then
						trackedEntities[targetEntity] = "welded"
						local newWeld = Instance.new("Weld")
						newWeld.Part0 = projectile; newWeld.Part1 = targetRoot
						newWeld.C1 = CFrame.Angles(math.rad(90), 0, math.rad(180))
						newWeld.Parent = projectile
						entityWelds[targetEntity] = newWeld
						if not model:HasTag("heatWaveTarget") then model:AddTag("heatWaveTarget") end
						helpers.playGlobalSound(hrp, "rbxassetid://134171392550921", 2)
						helpers.playGlobalSound(hrp, "rbxassetid://9113399562", 2)
						if targetPlayer then guiModule.changePlayerStats(targetPlayer, { stunned = true }) end
						if model:HasTag("decoy") then stunning.ApplyStun(model, 1, character) end
					end
				end
			end
			task.wait()
		end
		local function finalizeStun(entity)
			local entChar = entity:IsA("Player") and entity.Character or entity
			if entChar then
				if entChar:HasTag("heatWaveTarget") then entChar:RemoveTag("heatWaveTarget") end
				if entity:IsA("Player") then guiModule.changePlayerStats(entity, { stunned = false }) end
				stunning.ApplyStun(entity, 1.25, character, nil, "BlazeHeatWave")
			end
		end
		for _, data in ipairs(anchoredRoots) do
			local r = data.Part
			if r and r.Parent then
				r.Anchored = false; r.CanCollide = data.OriginalCollide
				finalizeStun(data.Entity)
			end
		end
		for targetEntity, _ in pairs(entityWelds) do
			local entChar = targetEntity:IsA("Player") and targetEntity.Character or targetEntity
			if entChar then
				local r = entChar:FindFirstChild("HumanoidRootPart")
				if r then r.Anchored = false; r.CanCollide = true; finalizeStun(targetEntity) end
			end
		end
	end)
end

abilities["fireTornado"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	helpers.playGlobalSound(hrp, "rbxassetid://6007425121", 2)
	if character:HasTag("thiefSpinning") then return end
	character:AddTag("thiefSpinning")
	if not character:HasTag("invincibility") then character:AddTag("invincibility") end
	local torsoFolder = character:FindFirstChild("torso")
	local actualTorsoPart = torsoFolder and torsoFolder:FindFirstChild("torso")
	local collisionPart = torsoFolder and torsoFolder:FindFirstChild("collision")
	local addedEffects = {}
	if torsoFolder and actualTorsoPart and collisionPart and hrp then
		local oldHitbox = torsoFolder:FindFirstChild("fireTornadoHitbox")
		if oldHitbox then oldHitbox:Destroy() end
		local oldMotor = hrp:FindFirstChild("fireTornadoMotor")
		if oldMotor then oldMotor:Destroy() end
		for _, pName in ipairs({"specks", "fire", "spikes"}) do
			local oldParticle = collisionPart:FindFirstChild(pName)
			if oldParticle then oldParticle:Destroy() end
		end
		local hitboxAsset = game:GetService("ServerStorage").assets:FindFirstChild("fireTornadoHitbox")
		local spinHitbox = nil
		if hitboxAsset then
			spinHitbox = hitboxAsset:Clone()
			spinHitbox.Parent = torsoFolder
			spinHitbox.CFrame = actualTorsoPart.CFrame
			table.insert(addedEffects, spinHitbox)
			local motor = Instance.new("Motor6D")
			motor.Name = "fireTornadoMotor"
			motor.Part0 = actualTorsoPart
			motor.Part1 = spinHitbox
			motor.C0 = actualTorsoPart.CFrame:ToObjectSpace(spinHitbox.CFrame)
			motor.C1 = CFrame.new()
			motor.Parent = hrp
			table.insert(addedEffects, motor)
		end
		local charsFolder = game:GetService("ServerStorage"):FindFirstChild("characters")
		local blazeDummy = charsFolder and charsFolder:FindFirstChild("blaze")
		if blazeDummy then
			local blazeCol = blazeDummy:FindFirstChild("torso") and blazeDummy.torso:FindFirstChild("collision")
			if blazeCol then
				for _, pName in ipairs({"specks", "fire", "spikes"}) do
					local p = blazeCol:FindFirstChild(pName)
					if p then
						local pClone = p:Clone()
						pClone.Enabled = false
						pClone.Parent = collisionPart
						table.insert(addedEffects, pClone)
					end
				end
			end
		end
	end
	replication.handleReplication(nil, "setFireTornadoParticles", character)
	task.spawn(function()
		local lastHitTimes = {}
		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Exclude
		overlapParams.FilterDescendantsInstances = { character }
		local startTime = tick()
		local maxDuration = 3.2
		local connection
		connection = RunService.Heartbeat:Connect(function()
			if tick() - startTime > maxDuration or not character or not character.Parent or not character:HasTag("thiefSpinning") then
				if connection then connection:Disconnect() end
				if character and character.Parent then
					if character:HasTag("thiefSpinning") then character:RemoveTag("thiefSpinning") end
					if character:HasTag("invincibility") then character:RemoveTag("invincibility") end
				end
				for _, effect in ipairs(addedEffects) do
					if effect and effect.Parent then effect:Destroy() end
				end
				return
			end
			local hum = character:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then return end
			local currentRoot = character:FindFirstChild("HumanoidRootPart")
			if not currentRoot then return end
			local currentTorso = character:FindFirstChild("torso") or currentRoot
			local currentSpinHitbox = currentTorso:FindFirstChild("fireTornadoHitbox")
			if currentSpinHitbox then
				local parts = workspace:GetPartsInPart(currentSpinHitbox, overlapParams)
				for _, part in ipairs(parts) do
					local model = part.Parent
					if model and model:IsA("Model") and (model:HasTag("exe") or model:HasTag("decoy")) then
						local victimPlayer = Players:GetPlayerFromCharacter(model)
						local targetEntity = victimPlayer or (model:HasTag("decoy") and model) or nil
						if targetEntity and targetEntity ~= player then
							local debounceKey = victimPlayer and victimPlayer.UserId or model
							local currentTime = tick()
							if not lastHitTimes[debounceKey] or (currentTime - lastHitTimes[debounceKey] > 1.25) then
								lastHitTimes[debounceKey] = currentTime
								local victimRoot = model:FindFirstChild("HumanoidRootPart")
								local knockVector = victimRoot and (victimRoot.Position - currentRoot.Position).Unit * 25 or currentRoot.CFrame.LookVector * 25
								stunning.ApplyStun(targetEntity, 1.25, player, {vector = knockVector, duration = 0.45}, "BlazeTornado")
								soundEffects.playSound(player, 'stun')
								if not character:GetAttribute("TornadoSpeedBuff") then
									character:SetAttribute("TornadoSpeedBuff", true)
									local stats = player.PlayerGui and player.PlayerGui:FindFirstChild("stats")
									if stats then
										local currentWalk = stats:GetAttribute("walkingSpeed") or 16
										local currentRun = stats:GetAttribute("runningSpeed") or 30
										guiModule.changePlayerStats(player, { walkingSpeed = currentWalk + 8, runningSpeed = currentRun + 12 })
										task.delay(3, function()
											if character and character.Parent then
												character:SetAttribute("TornadoSpeedBuff", nil)
												guiModule.changePlayerStats(player, { walkingSpeed = currentWalk, runningSpeed = currentRun })
											end
										end)
									end
								end
							end
						end
					end
				end
			end
		end)
	end)
end

abilities["armCannonCharge"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local cannon = helpers.getOrEquipCannon(character)
	local torsoFolder = character:FindFirstChild("torso")
	local actualTorso = (torsoFolder and torsoFolder:FindFirstChild("torso")) or hrp
	if cannon then
		helpers.setCannonVisibility(cannon, true)
		replication.handleReplication(nil, "cannonParticles", cannon)
	end
	helpers.playGlobalSound(actualTorso, "rbxassetid://9063170284", 3, 15, 9999.999, "Thief_cannonEnabled", 2)
end

abilities["armCannonCancel"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local cannon = character:FindFirstChild("arm1") and character.arm1:FindFirstChild("armCannon")
	local torsoFolder = character:FindFirstChild("torso")
	local actualTorso = (torsoFolder and torsoFolder:FindFirstChild("torso")) or hrp
	if cannon then
		replication.handleReplication(nil, "stopCannonParticles", cannon)
		helpers.setCannonVisibility(cannon, false)
	end
	local sfx1 = actualTorso:FindFirstChild("Thief_cannonEnabled") or hrp:FindFirstChild("Thief_cannonEnabled")
	if sfx1 then sfx1:Destroy() end
	local sfx2 = actualTorso:FindFirstChild("Thief_cannonReady") or hrp:FindFirstChild("Thief_cannonReady")
	if sfx2 then sfx2:Destroy() end
end

abilities["armCannonEnd"] = abilities["armCannonCancel"]

abilities["armCannonReady"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local cannon = character:FindFirstChild("arm1") and character.arm1:FindFirstChild("armCannon")
	local torsoFolder = character:FindFirstChild("torso")
	local actualTorso = (torsoFolder and torsoFolder:FindFirstChild("torso")) or hrp
	if cannon then
		replication.handleReplication(nil, "chargedCannonParticles", cannon)
	end
	local sfx1 = actualTorso:FindFirstChild("Thief_cannonEnabled") or hrp:FindFirstChild("Thief_cannonEnabled")
	if sfx1 then sfx1:Destroy() end
	helpers.playGlobalSound(actualTorso, "rbxassetid://376107717", 3, 12.919, 2535.894, "Thief_cannonReady", 1.5)
end

abilities["armCannonAboutToShoot"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local torsoFolder = character:FindFirstChild("torso")
	local actualTorso = (torsoFolder and torsoFolder:FindFirstChild("torso")) or hrp
	replication.handleReplication(nil, "armCannonAboutToShoot", character)
	local sfx2 = actualTorso:FindFirstChild("Thief_cannonReady") or hrp:FindFirstChild("Thief_cannonReady")
	if sfx2 then sfx2:Destroy() end
end

abilities["armCannonShoot"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local cannon = character:FindFirstChild("arm1") and character.arm1:FindFirstChild("armCannon")
	local torsoFolder = character:FindFirstChild("torso")
	local actualTorso = (torsoFolder and torsoFolder:FindFirstChild("torso")) or hrp
	if cannon then
		replication.handleReplication(nil, "stopCannonParticles", cannon)
	end
	helpers.playGlobalSound(actualTorso, "rbxassetid://86342441238630", 3.5, 25, 10000)
end

abilities["syncThiefBeam"] = function(player, character, hrp, targetPos, extraArg)
	if targetPos then
		replication.handleReplication(nil, "syncTailsBeam", character, targetPos)
	end
end

abilities["armCannonHit"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local targetChar = extraArg
	if targetChar and targetChar:IsA("Model") and (targetChar:HasTag("exe") or targetChar:HasTag("decoy")) then
		local targetPlayer = Players:GetPlayerFromCharacter(targetChar)
		local stunTarget = targetPlayer or (targetChar:HasTag("decoy") and targetChar) or nil
		if stunTarget and targetChar ~= character then
			local targetHrp = targetChar:FindFirstChild("HumanoidRootPart")
			local tTorsoFolder = targetChar:FindFirstChild("torso")
			local targetTorso = (tTorsoFolder and tTorsoFolder:FindFirstChild("torso")) or targetHrp
			if targetHrp then
				local dir = (targetHrp.Position - hrp.Position).Unit
				local kbVec = dir * 55 + Vector3.new(0, 5, 0)
				local kbInfo = {
					vector = kbVec,
					power = Vector3.new(15000, 0, 15000),
					duration = 0.45
				}
				local isAlreadyStunned = targetChar:HasTag("stunned")
				if not isAlreadyStunned then
					local _, exeWhiffed = stunning.ApplyStun(stunTarget, 8, character, kbInfo, "TailsLaser") -- [EXE-IFRAME V2]
					if not exeWhiffed then
						helpers.playGlobalSound(targetTorso, "rbxassetid://117106568138300", 3.5, 25, 10000)
						soundEffects.playSound(player, "hit")
					end
				else
					stunning.ApplyStun(stunTarget, 0.1, character, kbInfo)
				end
			end
		end
	end
end

abilities["homingAttackStart"] = function(player, character, hrp, targetPos, extraArg)
	if not hrp then return end
	helpers.playGlobalSound(hrp, "rbxassetid://7699333859", 1.5)
end

abilities["homingAttack"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	helpers.playGlobalSound(hrp, "rbxassetid://162460823", 1.5)
	if character:HasTag("thiefHoming") then return end
	character:AddTag("thiefHoming")
	character:AddTag("invincibility")
	local torsoFolder = character:FindFirstChild("torso")
	if hrp and torsoFolder then
		local homingHitbox = torsoFolder:FindFirstChild("homingAttackHitbox")
		if not homingHitbox then
			local hitboxAsset = game:GetService("ServerStorage").assets:FindFirstChild("homingAttackHitbox")
			if hitboxAsset then
				homingHitbox = hitboxAsset:Clone()
				homingHitbox.Name = "homingAttackHitbox"
				homingHitbox.Parent = torsoFolder
				homingHitbox.CFrame = hrp.CFrame
				homingHitbox.Massless = true
				homingHitbox.CanCollide = false
				homingHitbox.CanQuery = true
				homingHitbox.CanTouch = false
				local motor = Instance.new("Motor6D")
				motor.Name = "homingAttackMotor"
				motor.Part0 = hrp
				motor.Part1 = homingHitbox
				motor.C0 = CFrame.new()
				motor.C1 = CFrame.new()
				motor.Parent = hrp
				task.delay(1.2, function()
					if homingHitbox then homingHitbox:Destroy() end
					if motor then motor:Destroy() end
					if character and character.Parent then
						if character:HasTag("thiefHoming") then character:RemoveTag("thiefHoming") end
						if character:HasTag("invincibility") then character:RemoveTag("invincibility") end
					end
				end)
			end
		end
	end
end

abilities["homingAttackHit"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local targetEntity = extraArg
	if targetEntity and targetEntity:IsA("Model") and (targetEntity:HasTag("exe") or targetEntity:HasTag("decoy")) then
		local victimPlayer = Players:GetPlayerFromCharacter(targetEntity)
		local stunTarget = victimPlayer or (targetEntity:HasTag("decoy") and targetEntity) or nil
		if stunTarget then
			local victimHRP = targetEntity:FindFirstChild("HumanoidRootPart")
			local knockVector = hrp.CFrame.LookVector * 65
			if victimHRP then knockVector = (victimHRP.Position - hrp.Position).Unit * 65 end
			local kbInfo = { vector = knockVector, duration = 0.55, power = Vector3.new(20000, 0, 20000) }
			stunning.ApplyStun(stunTarget, 2, player, kbInfo, "ShadowHoming")
			soundEffects.playSound(player, 'stun')
			helpers.playGlobalSound(hrp, "rbxassetid://5086517804", 2)
		end
	end
	if character and character.Parent then
		if character:HasTag("thiefHoming") then character:RemoveTag("thiefHoming") end
		if character:HasTag("invincibility") then character:RemoveTag("invincibility") end
	end
	local torsoFolder = character:FindFirstChild("torso")
	if torsoFolder then
		local oldHitbox = torsoFolder:FindFirstChild("homingAttackHitbox")
		if oldHitbox then oldHitbox:Destroy() end
	end
	local oldMotor = hrp:FindFirstChild("homingAttackMotor")
	if oldMotor then oldMotor:Destroy() end
end

abilities["peelOutPickup"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local targetModel = extraArg
	if not targetModel or not targetModel:FindFirstChild("HumanoidRootPart") then return end
	if targetModel:HasTag("eggman") or targetModel:HasTag("metalsonic") then return end
	targetModel:RemoveTag("canPlay")
	targetModel:AddTag("CarriedByThief")
	character:AddTag("CarryingAmy")
	targetModel:AddTag("iframes")
	targetModel:AddTag("invincibility")
	local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
	if targetPlayer then
		local displayers = game:GetService("ReplicatedStorage"):FindFirstChild("displayPlayers")
		local targetDisplayer = displayers:FindFirstChild(targetPlayer.Name)
		if targetDisplayer then
			local pickupVal = Instance.new("BoolValue")
			pickupVal.Name = "ThiefPickup"
			pickupVal.Value = true
			pickupVal.Parent = targetDisplayer
		end
		guiModule.changePlayerStats(targetPlayer, { canMove = false, canJump = false })
	end
	local targetHum = targetModel:FindFirstChildOfClass("Humanoid")
	if targetHum then
		targetHum.PlatformStand = true
		targetHum.AutoRotate = false
	end
	for _, part in ipairs(targetModel:GetChildren()) do
		if part:IsA("BasePart") then
			part.Massless = true
			local lName = string.lower(part.Name)
			if R6_STANDARD_PART_NAMES[part.Name] or lName == "collision" then
				part.CanCollide = false
			end
		end
	end
	local targetRoot = targetModel.HumanoidRootPart
	local weld = Instance.new("Motor6D")
	weld.Name = "ThiefCarryWeld"
	weld.Part0 = hrp
	weld.Part1 = targetRoot
	weld.C0 = CFrame.new(0, 1.2, 1.5) * CFrame.Angles(0, math.rad(180), 0)
	weld.Parent = hrp
	local targetAnimator = targetHum and targetHum:FindFirstChildOfClass("Animator")
	if targetAnimator then
		local fallAnim = Instance.new("Animation")
		fallAnim.AnimationId = "rbxassetid://128080596905385"
		local track = targetAnimator:LoadAnimation(fallAnim)
		track.Priority = Enum.AnimationPriority.Action4
		track:Play(0.1)
	end
end

abilities["peelOutDrop"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	character:RemoveTag("CarryingAmy")
	local weld = hrp:FindFirstChild("ThiefCarryWeld")
	local targetModel = weld and weld.Part1 and weld.Part1.Parent
	if weld then weld:Destroy() end
	for _, child in ipairs(hrp:GetChildren()) do
		if child.Name == "ThiefCarryWeld" then child:Destroy() end
	end
	if targetModel then
		targetModel:RemoveTag("CarriedByThief")
		targetModel:RemoveTag("iframes")
		targetModel:RemoveTag("invincibility")
		targetModel:AddTag("canPlay")
		for _, part in ipairs(targetModel:GetChildren()) do
			if part:IsA("BasePart") then
				part.Massless = false
				local lName = string.lower(part.Name)
				if R6_STANDARD_PART_NAMES[part.Name] or lName == "collision" then
					part.CanCollide = true
				end
			end
		end
		local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
		if targetPlayer then
			local displayers = game:GetService("ReplicatedStorage"):FindFirstChild("displayPlayers")
			local targetDisplayer = displayers:FindFirstChild(targetPlayer.Name)
			if targetDisplayer and targetDisplayer:FindFirstChild("ThiefPickup") then
				targetDisplayer.ThiefPickup:Destroy()
			end
			guiModule.changePlayerStats(targetPlayer, { canMove = true, canJump = true })
		end
		local targetHum = targetModel:FindFirstChildOfClass("Humanoid")
		if targetHum then
			targetHum.PlatformStand = false
			targetHum.AutoRotate = true
			targetHum:ChangeState(Enum.HumanoidStateType.GettingUp)
			local targetAnimator = targetHum:FindFirstChildOfClass("Animator")
			if targetAnimator then
				for _, track in ipairs(targetAnimator:GetPlayingAnimationTracks()) do
					if track.Animation.AnimationId == "rbxassetid://128080596905385" then
						track:Stop(0.2)
					end
				end
			end
		end
		local targetRoot = targetModel:FindFirstChild("HumanoidRootPart")
		if targetRoot then
			targetRoot.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity + Vector3.new(0, 60, 0)
		end
	end
end

abilities["dropDashStart"] = function(player, character, hrp, targetPos, extraArg)
	if not character then return end
	if not character:HasTag("invincibility") then character:AddTag("invincibility") end
	if not character:HasTag("iframes") then character:AddTag("iframes") end
	local dashSound = Instance.new("Sound")
	dashSound.Name = "DropDashSfx"
	dashSound.SoundId = "rbxassetid://89334943746523"
	dashSound.Volume = 2
	dashSound.RollOffMinDistance = 15
	dashSound.RollOffMaxDistance = 150
	dashSound.Parent = hrp
	dashSound:Play()
	Debris:AddItem(dashSound, 4)
end

abilities["dropDashHit"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local targetModel = extraArg
	if targetModel and (targetModel:HasTag("exe") or targetModel:HasTag("decoy")) then
		local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
		local stunTarget = targetPlayer or (targetModel:HasTag("decoy") and targetModel) or nil
		if stunTarget then
			local targetHrp = targetModel:FindFirstChild("HumanoidRootPart")
			if targetModel:HasTag("blocking") then
				targetModel:RemoveTag("blocking")
				soundEffects.playSound(stunTarget, "blocked")
				if hrp and targetHrp then
					local dir = (hrp.Position - targetHrp.Position).Unit
					if dir.Magnitude < 0.1 then dir = targetHrp.CFrame.LookVector end
					stunning.ApplyStun(player, 1.5, targetModel, {
						vector = dir * 55 + Vector3.new(0, 15, 0),
						duration = 0.5,
						power = Vector3.new(20000, 20000, 20000)
					})
					soundEffects.playSound(player, "stun")
				end
			else
				if hrp and targetHrp then
					local dir = (targetHrp.Position - hrp.Position).Unit
					if dir.Magnitude < 0.1 then dir = hrp.CFrame.LookVector end
					local kbInfo = {
						vector = dir * 65 + Vector3.new(0, 15, 0),
						duration = 0.5,
						power = Vector3.new(20000, 20000, 20000)
					}
					local _, exeWhiffed = stunning.ApplyStun(stunTarget, 2.5, character, kbInfo, "SonicDropDash") -- [EXE-IFRAME V2]
					if not exeWhiffed then
						soundEffects.playSound(player, "hit")
						soundEffects.playSound(stunTarget, "stun")
					end
				end
			end
		end
	end
end

abilities["dropDashEnd"] = function(player, character, hrp, targetPos, extraArg)
	if not character then return end
	if character:HasTag("invincibility") then character:RemoveTag("invincibility") end
	if character:HasTag("iframes") then character:RemoveTag("iframes") end
end

abilities["peelOutStart"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local chargeSfx = hrp:FindFirstChild("PeelOutChargeSfx")
	if chargeSfx then chargeSfx:Destroy() end
	local dashSound = Instance.new("Sound")
	dashSound.Name = "PeelOutSfx"
	dashSound.SoundId = "rbxassetid://87950730503128"
	dashSound.Volume = 3
	dashSound.RollOffMinDistance = 15
	dashSound.RollOffMaxDistance = 200
	dashSound.Parent = hrp
	dashSound:Play()
	Debris:AddItem(dashSound, 3)
end

abilities["peelOutDashEnded"] = function(player, character, hrp, targetPos, extraArg)
	if not character then return end
	if character:HasTag("peelingOut") then
		character:RemoveTag("peelingOut")
	end
end

abilities["caosSpearShoot"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp or not targetPos then return end

	local chaosFolder = game:GetService("ReplicatedStorage"):FindFirstChild("chaosSpear")
	local spearModelTemplate = chaosFolder and chaosFolder:FindFirstChild("lilac")

	if not spearModelTemplate then 
		warn("[Chaos Spear] No se encontró el modelo en ReplicatedStorage.chaosSpear.lilac") 
		return 
	end

	task.spawn(function()
		for i = 1, 3 do
			if not character or not character.Parent or character:HasTag("dead") then break end

			local spearModel = spearModelTemplate:Clone()
			local mainSpear = spearModel:FindFirstChild("spear")
			local hitbox = spearModel:FindFirstChild("hitbox")

			if not mainSpear or not hitbox then return end

			local startPos = hrp.Position + Vector3.new(0, 1.5, 0) + hrp.CFrame.LookVector * 2
			local dir = (targetPos - startPos).Unit
			if dir.Magnitude < 0.01 then dir = hrp.CFrame.LookVector end

			if i > 1 then
				local spreadX = math.random(-35, 35) / 1000
				local spreadY = math.random(-35, 35) / 1000
				local spreadZ = math.random(-35, 35) / 1000
				dir = (dir + Vector3.new(spreadX, spreadY, spreadZ)).Unit
			end

			local targetCFrame = CFrame.lookAt(startPos, startPos + dir)
			spearModel:PivotTo(targetCFrame)
			spearModel.Parent = workspace

			for _, desc in ipairs(spearModel:GetDescendants()) do
				if desc:IsA("BasePart") then
					desc.Anchored = false
					desc.CanCollide = false
					desc.Massless = true
				end
			end

			local att0 = Instance.new("Attachment", mainSpear)
			local bv = Instance.new("LinearVelocity")
			bv.Attachment0 = att0
			bv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			bv.MaxAxesForce = Vector3.new(1e5, 1e5, 1e5)
			bv.VectorVelocity = dir * 210
			bv.Parent = mainSpear

			local alignOri = Instance.new("AlignOrientation")
			alignOri.Mode = Enum.OrientationAlignmentMode.OneAttachment
			alignOri.Attachment0 = att0
			alignOri.CFrame = CFrame.lookAt(Vector3.zero, dir)
			alignOri.RigidityEnabled = true
			alignOri.Parent = mainSpear

			local smokeAtt = mainSpear:FindFirstChild("smoke")
			if smokeAtt then
				local smokeP = smokeAtt:FindFirstChild("smokeparticle")
				if smokeP then smokeP.Enabled = true end
			end

			helpers.playGlobalSound(hrp, "rbxassetid://6007425121", 2.5)

			game:GetService("Debris"):AddItem(spearModel, 2)

			local connection
			connection = game:GetService("RunService").Heartbeat:Connect(function()
				if not spearModel or not spearModel.Parent or not hitbox or not hitbox.Parent then 
					if connection then connection:Disconnect() end
					return
				end

				local overlap = OverlapParams.new()
				overlap.FilterType = Enum.RaycastFilterType.Exclude
				overlap.FilterDescendantsInstances = {character, spearModel}

				local hits = workspace:GetPartsInPart(hitbox, overlap)
				local hasHit = false
				local hitCFrame = hitbox.CFrame

				for _, hit in ipairs(hits) do
					local model = hit:FindFirstAncestorOfClass("Model")
					if model and model:HasTag("exe") and not model:HasTag("dead") then
						local exePlayer = game:GetService("Players"):GetPlayerFromCharacter(model)
						local targetEntity = exePlayer or (model:HasTag("decoy") and model) or nil
						if targetEntity then
							local kbInfo = {
								vector = dir * 65 + Vector3.new(0, 15, 0),
								duration = 0.5,
								power = Vector3.new(30000, 30000, 30000)
							}
							require(game:GetService("ServerScriptService").game.stunning).ApplyStun(targetEntity, 3.5, character, kbInfo, "ShadowHoming")
							if exePlayer then
								require(game:GetService("ServerScriptService").game.soundEffects).playSound(exePlayer, "stun")
							end
						end
						hasHit = true
						break
					elseif hit.CanCollide and hit.Transparency < 1 and hit.Name ~= "HumanoidRootPart" then
						hasHit = true
						break
					end
				end

				if hasHit then
					local realExp = Instance.new("Explosion")
					realExp.Position = hitCFrame.Position
					realExp.BlastRadius = 0
					realExp.BlastPressure = 0
					realExp.DestroyJointRadiusPercent = 0
					realExp.ExplosionType = Enum.ExplosionType.NoCraters
					realExp.Parent = workspace

					local vfxFolder = game:GetService("ServerStorage"):FindFirstChild("Musicas y sonidos y VFX")
					local impactTemplate = nil
					if vfxFolder and vfxFolder:FindFirstChild("VFX") then
						impactTemplate = vfxFolder.VFX:FindFirstChild("ChaosSpearImpact")
					end

					if impactTemplate then
						local impactClone = impactTemplate:Clone()
						impactClone:PivotTo(CFrame.new(hitCFrame.Position))
						impactClone.Parent = workspace

						for _, p in ipairs(impactClone:GetDescendants()) do
							if p:IsA("BasePart") then
								p.Anchored = true
								p.CanCollide = false
							elseif p:IsA("ParticleEmitter") then
								p:Emit(25)
							end
						end
						game:GetService("Debris"):AddItem(impactClone, 3)
					end

					local impactPart = Instance.new("Part")
					impactPart.Transparency = 1
					impactPart.Anchored = true
					impactPart.CanCollide = false
					impactPart.CFrame = hitCFrame
					impactPart.Parent = workspace
					game:GetService("Debris"):AddItem(impactPart, 1.5)

					helpers.playGlobalSound(impactPart, "rbxassetid://3751516969", 2.5, 15, 150)

					spearModel:Destroy()
					if connection then connection:Disconnect() end
				end
			end)

			task.wait(0.2)
		end
	end)
end

abilities["caosBlast"] = function(player, character, hrp, targetPos, extraArg)
	if not player or not player.Parent then return end
	if not character or not hrp then return end

	-- [OPTIMIZACION] Cooldown verificado en el SERVIDOR (antes solo cliente:
	-- un remote directo podia disparar blasts de radio 40 en loop = lag masivo)
	if isOnCd(player, "lilacCaosBlastCooldown") then return end

	-- [OPTIMIZACION] Guard anti-cargas concurrentes durante los 2.2s
	if character:GetAttribute("IsChargingCaosBlast") then return end
	character:SetAttribute("IsChargingCaosBlast", true)

	task.spawn(function()
		local chargeEnded = false
		local function endCharge()
			if chargeEnded then return end
			chargeEnded = true
			if character and character.Parent then
				character:SetAttribute("IsChargingCaosBlast", nil)
			end
		end

		local sStorage = game:GetService("ServerStorage")
		local soundVfxFolder = sStorage:FindFirstChild("Musicas y sonidos y VFX")
		if not soundVfxFolder then endCharge() return end

		local chargerTemplate = soundVfxFolder:FindFirstChild("Caos blast charger")
		if not chargerTemplate then
			warn("[Chaos Blast] No se encontró el cargador en ServerStorage['Musicas y sonidos y VFX']")
			endCharge()
			return
		end

		local charger = chargerTemplate:Clone()
		for _, desc in ipairs(charger:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Anchored = false
				desc.CanCollide = false
				desc.CanTouch = false
				desc.CanQuery = false
				desc.Massless = true
			end
		end

		local chargerPart = charger:IsA("Model") and (charger.PrimaryPart or charger:FindFirstChildWhichIsA("BasePart")) or charger
		if chargerPart and chargerPart:IsA("BasePart") then
			chargerPart.CFrame = hrp.CFrame
			charger.Parent = character

			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hrp
			weld.Part1 = chargerPart
			weld.Parent = chargerPart
		else
			-- [FIX] Plantilla sin BasePart usable: no se suelda, pero la carga
			-- sigue (sonido/particulas) en lugar de morir con un error
			charger.Parent = character
		end

		for _, p in ipairs(charger:GetDescendants()) do
			if p:IsA("ParticleEmitter") then p.Enabled = true end
		end

		local chargeSound = charger:FindFirstChildOfClass("Sound")
		if chargeSound then
			chargeSound:Play()
		else
			helpers.playGlobalSound(hrp, "rbxassetid://90869204522496", 2)
		end

		local isCancelled = false
		local connection
		connection = character.Destroying:Connect(function()
			isCancelled = true
			if connection then connection:Disconnect() end
		end)

		task.wait(2.2)
		if connection then connection:Disconnect() end

		local wasCancelled = isCancelled or not character.Parent or character:HasTag("dead") or character:HasTag("downed") or character:HasTag("stunned")
		if charger then charger:Destroy() end

		if wasCancelled then
			-- [FIX JUSTICIA] Avisar al cliente para que NO aplique el cooldown
			-- de 35s ni la animacion de explosion de una carga que fallo
			if thiefRemote and player.Parent then
				thiefRemote:FireClient(player, "CaosBlastCancelled")
			end
			endCharge()
			return
		end

		local attacksFolder = soundVfxFolder:FindFirstChild("VFX") and soundVfxFolder.VFX:FindFirstChild("Attacks")
		local blastTemplate = attacksFolder and attacksFolder:FindFirstChild("ChaosBlast")
		if not blastTemplate then
			warn("[Chaos Blast] No se encontró el objeto ChaosBlast en ServerStorage.VFX.Attacks")
			if thiefRemote and player.Parent then
				thiefRemote:FireClient(player, "CaosBlastCancelled")
			end
			endCharge()
			return
		end

		local blastPart = blastTemplate:Clone()
		if blastPart:IsA("BasePart") then
			blastPart.Anchored = true
			blastPart.CanCollide = false
		end
		placeInstanceAt(blastPart, hrp.CFrame)
		blastPart.Parent = workspace

		local expSound = blastPart:FindFirstChild("Sound") or blastPart:FindFirstChildOfClass("Sound", true)
		if expSound then
			expSound:Play()
		else
			helpers.playGlobalSound(blastPart:IsA("BasePart") and blastPart or hrp, "rbxassetid://142070127", 3, 25, 10000)
		end

		for _, p in ipairs(blastPart:GetDescendants()) do
			if p:IsA("ParticleEmitter") then
				p.Enabled = true
				p:Emit(40)
			end
		end
		game:GetService("Debris"):AddItem(blastPart, 4)

		-- [OPTIMIZACION] El cooldown se crea en el servidor al EJECUTARSE el
		-- blast (no al empezar la carga): una carga cancelada no cuesta nada
		startCd(player, "lilacCaosBlastCooldown", 35)
		endCharge()

		local BLAST_RADIUS = 40
		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Exclude
		overlapParams.FilterDescendantsInstances = { character }

		local potentialTargets = workspace:GetPartBoundsInRadius(hrp.Position, BLAST_RADIUS, overlapParams)
		local processedModels = {}
		local teamTag = character:HasTag("team1") and "team1" or character:HasTag("team2") and "team2" or nil

		for _, part in ipairs(potentialTargets) do
			local model = part.Parent
			if model and model:IsA("Model") and not processedModels[model] then
				if model:HasTag("exe") or model:HasTag("decoy") or model:HasTag("minion") then
					if model:HasTag("dead") or model:HasTag("invincibility") then continue end
					processedModels[model] = true

					local isAlly = false
					if teamTag then
						local mTeam = model:HasTag("team1") and "team1" or model:HasTag("team2") and "team2" or nil
						if mTeam == teamTag then isAlly = true end
					end

					if not isAlly then
						local tHrp = model:FindFirstChild("HumanoidRootPart")
						local targetPlayer = game:GetService("Players"):GetPlayerFromCharacter(model)
						local targetEntity = targetPlayer or (model:HasTag("decoy") and model) or nil

						if tHrp and targetEntity then
							local direction = (tHrp.Position - hrp.Position).Unit
							if direction.Magnitude < 0.01 then direction = hrp.CFrame.LookVector end

							local kbInfo = {
								vector = direction * 95 + Vector3.new(0, 30, 0),
								duration = 0.65,
								power = Vector3.new(45000, 30000, 45000),
								bypassTween = true
							}

							local _, exeWhiffed = stunning.ApplyStun(targetEntity, 3.5, character, kbInfo, "DarkFlash") -- [EXE-IFRAME V2]
							if not exeWhiffed then
								stunning.Ragdoll(targetEntity, 2)
								soundEffects.playSound(player, "hit")
								if targetPlayer then soundEffects.playSound(targetPlayer, "stun") end
							end
						end
					end
				end
			end
		end

		-- [OPTIMIZACION] Antes habia un require() DENTRO de este bucle (por cada
		-- jugador cercano); ahora usa el modulo replication ya importado arriba
		for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
			local pChar = p.Character
			if pChar and pChar:FindFirstChild("HumanoidRootPart") then
				local dist = (pChar.HumanoidRootPart.Position - hrp.Position).Magnitude
				if dist <= 80 then
					local shakePower = math.clamp(10 - (dist / 8), 2, 10)
					replication.handleReplication(p, "shakeScreen", 6, shakePower, shakePower * 1.5)
				end
			end
		end
	end)
end

abilities["slashCounter"] = function(player, character, hrp, targetPos, extraArg)
	if not player or not player.Parent then return end
	if not character or not hrp then return end
	if character:HasTag("blocking") or character:HasTag("thiefCounter") then return end

	-- [FIX] Cooldown verificado y creado en el SERVIDOR (antes solo cliente)
	if isOnCd(player, "thiefSlashCounterCooldown") then return end
	startCd(player, "thiefSlashCounterCooldown", 20)

	helpers.playGlobalSound(hrp, "rbxassetid://6007425121", 2, 25, 10000, "CounterCast", 1)
	character:AddTag("thiefCounter")
	character:AddTag("SlashCounterReady")

	local addedHitbox, addedMotor = nil, nil
	local torsoFolder = character:FindFirstChild("torso")
	local actualTorsoPart = torsoFolder and torsoFolder:FindFirstChild("torso")

	if torsoFolder and actualTorsoPart and hrp then
		local dummy = game:GetService("ServerStorage"):FindFirstChild("characters") and game:GetService("ServerStorage").characters:FindFirstChild("knuckles")
		if dummy and dummy:FindFirstChild("torso") and dummy.torso:FindFirstChild("blockHitbox") then
			local sourceHitbox = dummy.torso.blockHitbox
			local sourceMotor = dummy:FindFirstChild("HumanoidRootPart") and dummy.HumanoidRootPart:FindFirstChild("blockHitbox")
			if sourceMotor then
				addedHitbox = sourceHitbox:Clone()
				addedHitbox.Parent = torsoFolder
				addedHitbox.CFrame = actualTorsoPart.CFrame
				addedMotor = Instance.new("Motor6D")
				addedMotor.Name = "blockHitbox"
				addedMotor.Part0 = hrp
				addedMotor.Part1 = addedHitbox
				addedMotor.C0 = sourceMotor.C0
				addedMotor.C1 = sourceMotor.C1
				addedMotor.Parent = hrp
			end
		end
	end

	character:AddTag("blocking")
	EncenderAura(character)

	local hum = character:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	local blockTrack = nil

	if animator then
		local blockAnim = Instance.new("Animation")
		blockAnim.AnimationId = "rbxassetid://111029729162534"
		blockTrack = animator:LoadAnimation(blockAnim)
		blockTrack.Priority = Enum.AnimationPriority.Action4
		blockTrack:Play(0.1)
	end

	local maxDuration = 2.5
	local connection = nil

	local function cleanUpCounter()
		if character and character.Parent then
			if character:HasTag("thiefCounter") then character:RemoveTag("thiefCounter") end
			if character:HasTag("SlashCounterReady") then character:RemoveTag("SlashCounterReady") end
			if character:HasTag("blocking") then character:RemoveTag("blocking") end
		end
		ApagarAura(character)
		if addedHitbox then addedHitbox:Destroy() end
		if addedMotor then addedMotor:Destroy() end
		if blockTrack then blockTrack:Stop(0.2) end
		if connection then connection:Disconnect() end
	end

	task.delay(maxDuration, function()
		if character and character.Parent and character:HasTag("SlashCounterReady") then
			cleanUpCounter()
		end
	end)

	connection = CollectionService:GetInstanceRemovedSignal("blocking"):Connect(function(char)
		if char == character and character:HasTag("SlashCounterReady") then
			if connection then connection:Disconnect() end

			ApagarAura(character)
			if blockTrack then blockTrack:Stop(0.1) end

			task.wait()

			if not character or not character.Parent then return end

			character:RemoveTag("SlashCounterReady")
			character:RemoveTag("thiefCounter")

			character:AddTag("invincibility")
			character:AddTag("iframes")

			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.Anchored = true

			local playerInstance = Players:GetPlayerFromCharacter(character)
			if playerInstance then
				guiModule.changePlayerStats(playerInstance, { canMove = false, canJump = false })
			end

			for _, child in ipairs(hrp:GetChildren()) do
				if child.Name == "knockback" or child.Name == "knockbackOrientation" then
					child:Destroy()
				end
			end
			if character:HasTag("stunned") then character:RemoveTag("stunned") end
			if playerInstance then
				guiModule.changePlayerStats(playerInstance, { stunned = false })
			end

			if addedHitbox then addedHitbox:Destroy() end
			if addedMotor then addedMotor:Destroy() end

			-- [FIX] Busqueda del atacante: exe, minion Y decoy (antes solo "exe":
			-- un golpe de minion/decoy disparaba el counter contra el rival equivocado)
			local attackerModel = nil
			local minDst = 25
			for _, enemyTag in ipairs({ "exe", "minion", "decoy" }) do
				for _, enemy in ipairs(CollectionService:GetTagged(enemyTag)) do
					if enemy ~= character and enemy:IsA("Model") then
						local eHrp = enemy:FindFirstChild("HumanoidRootPart")
						if eHrp then
							local dist = (eHrp.Position - hrp.Position).Magnitude
							if dist < minDst then
								minDst = dist
								attackerModel = enemy
							end
						end
					end
				end
			end

			local attackerHrp = attackerModel and attackerModel:FindFirstChild("HumanoidRootPart")
			local targetPlayer = attackerModel and Players:GetPlayerFromCharacter(attackerModel)
			local targetEntity = targetPlayer or (attackerModel and attackerModel:HasTag("decoy") and attackerModel) or nil
			local targetHum = attackerModel and attackerModel:FindFirstChildOfClass("Humanoid")
			local targetAnimator = targetHum and targetHum:FindFirstChildOfClass("Animator")
			local frozenTracks = {}

			-- [FIX ANTI-STUCK] Restauracion garantizada: aunque cualquier VFX o
			-- plantilla falle, NADIE queda anclado, congelado o sin poder moverse.
			-- (Antes: un error tras hrp.Anchored = true dejaba a Sally clavada
			-- para siempre Y al EXE anclado con las animaciones congeladas)
			local function restoreSelf()
				if character and character.Parent then
					character:RemoveTag("invincibility")
					character:RemoveTag("iframes")
					hrp.Anchored = false
					if playerInstance then
						guiModule.changePlayerStats(playerInstance, { canMove = true, canJump = true })
					end
				end
			end

			local function restoreAttacker()
				for t, spd in pairs(frozenTracks) do
					if t then
						pcall(function()
							t:AdjustSpeed(spd)
						end)
					end
				end
				if attackerHrp and attackerHrp.Parent then
					attackerHrp.Anchored = false
				end
			end

			local comboOk = (attackerHrp ~= nil and targetEntity ~= nil)

			if not comboOk then
				restoreSelf()
				return
			end

			for _, child in ipairs(attackerHrp:GetChildren()) do
				if child.Name == "knockback" or child.Name == "knockbackOrientation" then
					child:Destroy()
				end
			end
			attackerHrp.AssemblyLinearVelocity = Vector3.zero

			-- [FIX] Vector plano seguro: .Unit de un vector casi cero produce NaN
			-- (teleporteaba a NaN y rompia el CFrame). Se normaliza con fallback.
			local exeLook = attackerHrp.CFrame.LookVector
			local flatVec = Vector3.new(exeLook.X, 0, exeLook.Z)
			local flatExeLook = flatVec.Magnitude >= 0.01 and flatVec.Unit or Vector3.new(0, 0, 1)

			local tpPos = attackerHrp.Position - (flatExeLook * 4.5)
			hrp.CFrame = CFrame.lookAt(tpPos, tpPos - flatExeLook)

			attackerHrp.Anchored = true

			if targetAnimator then
				for _, t in ipairs(targetAnimator:GetPlayingAnimationTracks()) do
					if t.Speed > 0 then
						frozenTracks[t] = t.Speed
						t:AdjustSpeed(0)
					end
				end
			end

			local vfxFolder = game:GetService("ServerStorage"):FindFirstChild("Musicas y sonidos y VFX")
			local vfxClone = nil

			-- [FIX ANTI-STUCK] Todo el VFX va protegido: si una plantilla es un
			-- Model (antes .CFrame sobre un Model mataba el hilo y dejaba a los
			-- dos jugadores anclados para siempre), ahora se coloca seguro o se
			-- omite, y el combo sigue
			pcall(function()
				local vfxTemplate = vfxFolder and vfxFolder:FindFirstChild("slash counter")
				if vfxTemplate then
					vfxClone = vfxTemplate:Clone()
					local vfxPart = vfxClone:IsA("BasePart") and vfxClone or vfxClone:FindFirstChildWhichIsA("BasePart")
					if vfxPart then
						vfxPart.CFrame = attackerHrp.CFrame
						if vfxClone:IsA("BasePart") then
							local weld = Instance.new("WeldConstraint")
							weld.Part0 = attackerHrp
							weld.Part1 = vfxClone
							weld.Parent = vfxClone
						end
						vfxClone.Parent = attackerHrp
					end

					local att = vfxClone:FindFirstChild("Attachment")
					if att then
						local pe = att:FindFirstChild("BigStar1")
						if pe and pe:IsA("ParticleEmitter") then pe:Emit(8) end
					end
				end
			end)

			helpers.playGlobalSound(attackerHrp, "rbxassetid://9113225979", 3, 15, 10000, "CounterSlashHit", 1)
			helpers.playGlobalSound(attackerHrp, "rbxassetid://116037707937664", 2.5, 15, 10000, "CounterImpact", 1)

			task.spawn(function()
				local elapsedTime = 0
				while elapsedTime < 1.5 do
					if not attackerHrp or not attackerHrp.Parent then break end
					local randomPitch = math.random(90, 120) / 100
					helpers.playGlobalSound(attackerHrp, "rbxassetid://3751516969", 2, 15, 10000, "CounterComboHit", randomPitch)
					task.wait(0.2)
					elapsedTime += 0.2
				end
			end)

			task.wait(1.5)

			if vfxClone then
				pcall(function()
					vfxClone:Destroy()
				end)
			end

			restoreSelf()
			restoreAttacker()

			if attackerHrp and attackerHrp.Parent then
				pcall(function()
					local finalVfxTemplate = vfxFolder and vfxFolder:FindFirstChild("Impactofinal.")
					if finalVfxTemplate then
						local finalVfxClone = finalVfxTemplate:Clone()
						if finalVfxClone:IsA("BasePart") then
							finalVfxClone.Anchored = true
							finalVfxClone.CanCollide = false
						end
						placeInstanceAt(finalVfxClone, CFrame.lookAt(attackerHrp.Position, attackerHrp.Position + flatExeLook))
						finalVfxClone.Parent = workspace

						local attMain = finalVfxClone:FindFirstChild("Main")
						if attMain then
							local sw1 = attMain:FindFirstChild("Shockwave1")
							if sw1 and sw1:IsA("ParticleEmitter") then sw1:Emit(5) end
						end
						Debris:AddItem(finalVfxClone, 2)
					end
				end)

				-- [EXE-IFRAME V2] Anti-toque: el remate del counter pasa de largo si
				-- el objetivo está en iframe (sin impacto final, sin stun, sin ragdoll).
				if stunning.ExeIframeBlocks(targetEntity, character, "AmyCounter") then return end

				local exeTorsoFolder = attackerModel:FindFirstChild("torso")
				local exeTorsoPart = exeTorsoFolder and exeTorsoFolder:FindFirstChild("torso") or attackerHrp
				helpers.playGlobalSound(exeTorsoPart, "rbxassetid://127131379802571", 2.5, 25, 10000, "CounterFinalImpact", 1)

				stunning.ApplyStun(targetEntity, 3.5, character, {
					vector = flatExeLook * 120 + Vector3.new(0, 25, 0),
					duration = 0.35,
					power = Vector3.new(50000, 40000, 50000),
					bypassTween = true
				}, "AmyCounter")

				stunning.Ragdoll(targetEntity, 3.5)

				if targetPlayer then
					soundEffects.playSound(targetPlayer, "stun")
				end
			end
		end
	end)
end

abilities["ringBlade"] = function(player, character, hrp, targetPos, extraArg)
	if not player or not player.Parent then return end
	if not character or not hrp then return end

	-- [FIX DAGA DE ENERGIA] Cooldown verificado y creado en el SERVIDOR.
	-- ANTES: el mapa de cooldowns del cliente ni siquiera tenia "ringBlade"
	-- (se podia spamear cada 0.5s) y el servidor nunca comprobaba nada.
	if isOnCd(player, "sallyRingBladeCooldown") then return end
	startCd(player, "sallyRingBladeCooldown", 18)

	character:AddTag("ringBlade")
	character:AddTag("invincibility")
	character:AddTag("iframes")

	helpers.playGlobalSound(hrp, "rbxassetid://9113225979", 2.2, 15, 10000, "Thief_RingBladeSlash", 1.2)

	local hitTargets = {}
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = {character}

	task.spawn(function()
		local startTime = tick()
		-- [FIX] Radio 7.5 -> 9.5: el dash viaja a 175 studs/s y con el radio
		-- antiguo podia atravesar objetivos entre muestras sin golpearlos
		while tick() - startTime < 0.5 and character.Parent and character:HasTag("ringBlade") do
			local parts = workspace:GetPartBoundsInRadius(hrp.Position, 9.5, overlapParams)
			for _, part in ipairs(parts) do
				local model = part.Parent
				if model and model:IsA("Model") and (model:HasTag("exe") or model:HasTag("decoy")) then
					if not model:HasTag("dead") and not hitTargets[model] then
						hitTargets[model] = true

						local targetPlayer = Players:GetPlayerFromCharacter(model)
						local targetEntity = targetPlayer or (model:HasTag("decoy") and model) or nil

						if targetEntity then
							-- [FIX] model.PrimaryPart podia ser nil (decoys) y el
							-- error mataba el bucle de golpes en pleno dash
							local tHrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
							if tHrp then
								local direction = (tHrp.Position - hrp.Position).Unit
								if direction.Magnitude < 0.1 then direction = hrp.CFrame.LookVector end

								local kbInfo = {
									vector = direction * 80 + Vector3.new(0, 5, 0),
									duration = 1,
									power = Vector3.new(30000, 20000, 30000)
								}

								local _, exeWhiffed = stunning.ApplyStun(targetEntity, 2.5, character, kbInfo, "KnucklesPunch") -- [EXE-IFRAME V2]

								if not exeWhiffed then
									helpers.playGlobalSound(tHrp, "rbxassetid://3751516969", 2.5, 15, 10000, "Thief_RingBladeHit", 1)
									if targetPlayer then
										soundEffects.playSound(targetPlayer, "stun")
									end
								end
							end
						end
					end
				end
			end
			task.wait(0.05)
		end

		if character and character.Parent then
			character:RemoveTag("ringBlade")
			character:RemoveTag("invincibility")
			character:RemoveTag("iframes")
		end
	end)
end

abilities["spinSlashHit"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local targetModel = targetPos
	if not targetModel or typeof(targetModel) ~= "Instance" or not targetModel:IsA("Model") then return end

	local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
	local targetEntity = targetPlayer or (targetModel:HasTag("decoy") and targetModel) or nil
	if not targetEntity then return end

	local targetHrp = targetModel:FindFirstChild("HumanoidRootPart")
	if not targetHrp then return end

	if targetModel:HasTag("blocking") then
		targetModel:RemoveTag("blocking")
		if targetPlayer then soundEffects.playSound(targetPlayer, "blocked") end
	end

	local spinVfx = Instance.new("Part")
	spinVfx.Name = "SpinSlashVFX"
	spinVfx.Shape = Enum.PartType.Cylinder
	spinVfx.Size = Vector3.new(0.5, 12, 12)
	spinVfx.Color = Color3.fromRGB(0, 200, 255)
	spinVfx.Material = Enum.Material.Neon
	spinVfx.Transparency = 0.2
	spinVfx.Anchored = true
	spinVfx.CanCollide = false
	spinVfx.CanQuery = false
	spinVfx.Massless = true
	spinVfx.CFrame = targetHrp.CFrame * CFrame.Angles(0, 0, math.rad(90))
	spinVfx.Parent = workspace

	local tweenInfo = TweenInfo.new(1.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
	TweenService:Create(spinVfx, tweenInfo, {
		Size = Vector3.new(0.1, 26, 26),
		CFrame = spinVfx.CFrame * CFrame.Angles(math.rad(360 * 4), 0, 0),
		Transparency = 1
	}):Play()

	local sfx = Instance.new("Sound")
	sfx.SoundId = "rbxassetid://89334943746523"
	sfx.Volume = 2.5
	sfx.Pitch = 1.3
	sfx.Parent = targetHrp
	sfx:Play()

	Debris:AddItem(sfx, 2)
	Debris:AddItem(spinVfx, 1.5)

	task.spawn(function()
		for i = 1, 4 do
			if not targetModel or not targetModel.Parent or not character or not character.Parent then break end
			if i < 4 then
				local kbInfo = { vector = Vector3.new(0, 2, 0), duration = 0.25, power = Vector3.new(10000, 0, 10000) }
				stunning.ApplyStun(targetEntity, 0.4, character, kbInfo, "KnucklesPunch")
				helpers.playGlobalSound(targetHrp, "rbxassetid://2900319240", 1.5, 15, 10000, "SpinSlashMini", 1.5)
				task.wait(0.3)
			else
				local dir = (targetHrp.Position - hrp.Position).Unit
				if dir.Magnitude < 0.1 then dir = hrp.CFrame.LookVector end
				local kbInfo = { vector = dir * 75 + Vector3.new(0, 25, 0), duration = 0.6, power = Vector3.new(30000, 20000, 30000) }
				stunning.ApplyStun(targetEntity, 3.0, character, kbInfo, "ShadowHoming")
				helpers.playGlobalSound(targetHrp, "rbxassetid://5086517804", 2.5, 15, 10000, "SpinSlashFinal", 1)
			end
		end
	end)
end

abilities["grandSlamMiss"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local impactPos = targetPos
	if not impactPos or typeof(impactPos) ~= "Vector3" then return end

	helpers.playGlobalSound(hrp, "rbxassetid://100240433746262", 3.5, 30, 10000, "GrandSlamImpact", 0.7)

	local exp = Instance.new("Explosion")
	exp.Position = impactPos
	exp.BlastRadius = 0
	exp.BlastPressure = 0
	exp.Parent = workspace

	local vfxFolder = game:GetService("ServerStorage"):FindFirstChild("Musicas y sonidos y VFX")
	if vfxFolder and vfxFolder:FindFirstChild("Impactofinal.") then
		local vfx = vfxFolder["Impactofinal."]:Clone()
		vfx.CFrame = CFrame.new(impactPos)
		vfx.Parent = workspace
		for _, p in ipairs(vfx:GetDescendants()) do
			if p:IsA("ParticleEmitter") then p:Emit(50) end
		end
		Debris:AddItem(vfx, 3)
	end
end

abilities["grandSlamPrep"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local targetModel = targetPos
	if not targetModel or typeof(targetModel) ~= "Instance" or not targetModel:IsA("Model") then return end
	local targetHrp = targetModel:FindFirstChild("HumanoidRootPart")
	if targetHrp then
		targetHrp.Anchored = true
		task.delay(1, function()
			if targetHrp and targetHrp.Parent then targetHrp.Anchored = false end
		end)
	end
end

abilities["grandSlamHit"] = function(player, character, hrp, targetPos, extraArg)
	if not character or not hrp then return end
	local targetModel = targetPos
	if not targetModel or typeof(targetModel) ~= "Instance" or not targetModel:IsA("Model") then return end

	local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
	local targetEntity = targetPlayer or (targetModel:HasTag("decoy") and targetModel) or nil
	if not targetEntity then return end

	local targetHrp = targetModel:FindFirstChild("HumanoidRootPart")
	if not targetHrp then return end

	targetHrp.Anchored = false 

	if targetModel:HasTag("blocking") then
		targetModel:RemoveTag("blocking")
		if targetPlayer then soundEffects.playSound(targetPlayer, "blocked") end
	end

	local kbInfo = { 
		vector = Vector3.new(0, -250, 0),
		duration = 0.5, 
		power = Vector3.new(0, 50000, 0) 
	}
	stunning.ApplyStun(targetEntity, 5.0, character, kbInfo, "AmyHammer")

	helpers.playGlobalSound(targetHrp, "rbxassetid://100240433746262", 3.5, 30, 10000, "GrandSlamImpact", 0.7)

	local exp = Instance.new("Explosion")
	exp.Position = targetHrp.Position
	exp.BlastRadius = 0
	exp.BlastPressure = 0
	exp.Parent = workspace

	local vfxFolder = game:GetService("ServerStorage"):FindFirstChild("Musicas y sonidos y VFX")
	if vfxFolder and vfxFolder:FindFirstChild("Impactofinal.") then
		local vfx = vfxFolder["Impactofinal."]:Clone()
		vfx.CFrame = CFrame.new(targetHrp.Position)
		vfx.Parent = workspace
		for _, p in ipairs(vfx:GetDescendants()) do
			if p:IsA("ParticleEmitter") then p:Emit(50) end
		end
		Debris:AddItem(vfx, 3)
	end
end

return abilities