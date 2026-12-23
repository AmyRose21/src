local sonic = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local TweenService = game:GetService("TweenService")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local modules = ServerScriptService:FindFirstChild("modules")
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local cooldowns = require(modules.cooldowns)
local revives = require(serverGameFolder:FindFirstChild("revives"))
local guiModule = require(serverGameFolder:FindFirstChild("gui"))

local DROP_DASH_COOLDOWN = 22
local PEEL_OUT_COOLDOWN = 30
local SHARED_COOLDOWN = 4
local ANY_SONIC_CAN_CARRY_AMY = true

local activeCarries = {}
local jumpConnections = {}

local R6_STANDARD_PART_NAMES = {
	["Head"] = true, ["Torso"] = true, ["Left Arm"] = true, ["Right Arm"] = true,
	["Left Leg"] = true, ["Right Leg"] = true, ["HumanoidRootPart"] = true
}

-- Oculta el cuerpo para dejar solo la bola (Idéntico a como hace el EXE)
local function setCharacterPartsTransparency(character, transparencyValue)
	if not character then return end
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
			local name = descendant.Name
			local parentName = descendant.Parent and descendant.Parent.Name
			local isStandardR6Part = R6_STANDARD_PART_NAMES[name] == true

			if name == "collision" or
				name == "main" or
				name == "hitbox" or
				name == "grabPart" or
				name == "DropDashMesh" or
				name == "PeelOutMesh" or
				name == "spindash" or -- No ocultar el spindash nativo de Sonic
				parentName == "spindashChargeFrames" then
				continue
			end

			if isStandardR6Part then
				descendant.Transparency = transparencyValue
			else
				if transparencyValue == 1 then
					if not descendant:GetAttribute("SavedTrans") then
						descendant:SetAttribute("SavedTrans", descendant.Transparency)
					end
					descendant.Transparency = 1
				else
					local saved = descendant:GetAttribute("SavedTrans")
					descendant.Transparency = saved or 0
					descendant:SetAttribute("SavedTrans", nil)
				end
			end
		end
	end
end

function sonic.forceDropAmy(amyChar: Model)
	for sPlayer, carryData in pairs(activeCarries) do
		if carryData.target == amyChar then
			sonic.peelOutDrop(sPlayer)
			return true
		end
	end
	return false
end

function sonic.dropDashStart(player: Player)
	local character = player.Character
	if character then
		if not character:HasTag("invincibility") then character:AddTag("invincibility") end
		if not character:HasTag("iframes") then character:AddTag("iframes") end
		character:AddTag("dropDashing")
		setCharacterPartsTransparency(character, 1) -- Ocultar cuerpo de Sonic

		-- [SISTEMA DE SEGURIDAD] Evitar que personajes pequeños raspen el suelo
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			-- Guardamos su altura original si no lo hemos hecho
			if not character:GetAttribute("OriginalHipHeight") then
				character:SetAttribute("OriginalHipHeight", humanoid.HipHeight)
			end
			-- Si es bajito (como Amy, Tails, etc.), lo subimos 0.40 studs para evitar rebotes
			if humanoid.HipHeight <= 1.75 then
				humanoid.HipHeight = humanoid.HipHeight + 0.40
			end
		end
	end

	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		local dashSound = Instance.new("Sound")
		dashSound.Name = "DropDashSfx"
		dashSound.SoundId = "rbxassetid://89334943746523"
		dashSound.Volume = 2
		dashSound.RollOffMinDistance = 15
		dashSound.RollOffMaxDistance = 150
		dashSound.Parent = root
		dashSound:Play()
		game:GetService("Debris"):AddItem(dashSound, 4)

		-- TRAIL
		local att0 = Instance.new("Attachment", root)
		att0.Name = "DropDashAtt0"
		att0.Position = Vector3.new(0, 0.5, 0)
		local att1 = Instance.new("Attachment", root)
		att1.Name = "DropDashAtt1"
		att1.Position = Vector3.new(0, -0.5, 0)

		local trail = Instance.new("Trail", root)
		trail.Name = "SonicTrail"
		trail.Attachment0 = att0
		trail.Attachment1 = att1
		trail.Color = ColorSequence.new(Color3.fromRGB(0, 100, 255))
		trail.Lifetime = 0.4
		trail.Enabled = true

		-- LUZ
		local light = Instance.new("PointLight", root)
		light.Name = "SonicLight"
		light.Color = Color3.fromRGB(0, 150, 255)
		light.Range = 15
		light.Brightness = 3
		light.Enabled = true

		-- COMPORTAMIENTO INTELIGENTE DEL MESH
		local builtInSpindash = character:FindFirstChild("spindash", true)
		if builtInSpindash and builtInSpindash:IsA("BasePart") then
			builtInSpindash.Transparency = 0
		else
			local localStorage = ReplicatedStorage:FindFirstChild("localStorage")
			local baseSpindash = localStorage and localStorage:FindFirstChild("spindash") and localStorage.spindash:FindFirstChild("base")
			local spindashMeshTemplate = baseSpindash and baseSpindash:FindFirstChild("spindashMesh")

			local torsoFolder = character:FindFirstChild("torso")
			local targetTorso = torsoFolder and torsoFolder:FindFirstChild("torso")

			if spindashMeshTemplate and targetTorso then
				local activeSpindashMesh = spindashMeshTemplate:Clone()
				activeSpindashMesh.Name = "DropDashMesh"
				activeSpindashMesh.Transparency = 0
				activeSpindashMesh.CanCollide = false
				activeSpindashMesh.Massless = true

				local weld = Instance.new("Weld")
				weld.Name = "DropDashWeld"
				weld.Part0 = targetTorso
				weld.Part1 = activeSpindashMesh

				local originalMotor = targetTorso:FindFirstChild("spindash") or (torsoFolder and torsoFolder:FindFirstChild("spindash"))
				if originalMotor and originalMotor:IsA("Motor6D") then
					weld.C0 = originalMotor.C0
					weld.C1 = originalMotor.C1
				else
					weld.C0 = CFrame.new()
					weld.C1 = CFrame.new()
				end

				weld.Parent = activeSpindashMesh
				activeSpindashMesh.Parent = character
			end
		end
	end
end

-- Desvanecer suavemente al segundo 6 (1 seg restante)
function sonic.dropDashFade(player: Player)
	local character = player.Character
	if not character then return end

	local builtInSpindash = character:FindFirstChild("spindash", true)
	if builtInSpindash and builtInSpindash:IsA("BasePart") then
		TweenService:Create(builtInSpindash, TweenInfo.new(1, Enum.EasingStyle.Linear), {Transparency = 1}):Play()
	else
		local dropDashMesh = character:FindFirstChild("DropDashMesh")
		if dropDashMesh then
			TweenService:Create(dropDashMesh, TweenInfo.new(1, Enum.EasingStyle.Linear), {Transparency = 1}):Play()
		end
	end
end

function sonic.dropDashHit(player: Player, targetModel: Model)
	local character = player.Character
	if character and targetModel and (targetModel:HasTag("exe") or targetModel:HasTag("decoy")) then
		local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
		local stunTarget = targetPlayer or (targetModel:HasTag("decoy") and targetModel) or nil
		if stunTarget and not stunning.ExeIframeBlocks(stunTarget, character, "SonicDropDash") then -- [EXE-IFRAME V2] anti-toque
			local attackerHrp = character:FindFirstChild("HumanoidRootPart")
			local targetHrp = targetModel:FindFirstChild("HumanoidRootPart")
			if targetModel:HasTag("blocking") then
				targetModel:RemoveTag("blocking")
				soundEffects.playSound(stunTarget, "blocked")
				if attackerHrp and targetHrp then
					local dir = (attackerHrp.Position - targetHrp.Position).Unit
					if dir.Magnitude < 0.1 then dir = targetHrp.CFrame.LookVector end
					stunning.ApplyStun(player, 1.5, targetModel, {
						vector = dir * 55 + Vector3.new(0, 15, 0),
						duration = 0.5,
						power = Vector3.new(20000, 20000, 20000)
					})
					soundEffects.playSound(player, "stun")
				end
			else
				if attackerHrp and targetHrp then
					local dir = (targetHrp.Position - attackerHrp.Position).Unit
					if dir.Magnitude < 0.1 then dir = attackerHrp.CFrame.LookVector end
					local kbInfo = {
						vector = dir * 65 + Vector3.new(0, 15, 0),
						duration = 0.5,
						power = Vector3.new(20000, 20000, 20000)
					}
					stunning.ApplyStun(stunTarget, 2.5, character, kbInfo, "SonicDropDash")
					soundEffects.playSound(player, "hit")
					soundEffects.playSound(stunTarget, "stun")
				end
			end
		end
	end
end

function sonic.dropDashEnd(player: Player)
	local character = player.Character
	local isSolo = false
	if character then
		if character:HasTag("invincibility") then character:RemoveTag("invincibility") end
		if character:HasTag("iframes") then character:RemoveTag("iframes") end
		if character:HasTag("dropDashing") then character:RemoveTag("dropDashing") end

		setCharacterPartsTransparency(character, 0) -- Mostrar cuerpo
		isSolo = game:GetService("ReplicatedStorage"):GetAttribute("LMSActive") == true

		-- [SISTEMA DE SEGURIDAD] Restaurar el HipHeight a su tamaño normal
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			local origHip = character:GetAttribute("OriginalHipHeight")
			if origHip then
				humanoid.HipHeight = origHip
				character:SetAttribute("OriginalHipHeight", nil)
			end
		end

		local builtInSpindash = character:FindFirstChild("spindash", true)
		if builtInSpindash and builtInSpindash:IsA("BasePart") then
			builtInSpindash.Transparency = 1 -- Ocultar nativo
		end

		local root = character:FindFirstChild("HumanoidRootPart")
		if root then
			local trail = root:FindFirstChild("SonicTrail")
			if trail then 
				trail.Enabled = false 
				game:GetService("Debris"):AddItem(trail, 0.5) 
			end

			local att0 = root:FindFirstChild("DropDashAtt0")
			if att0 then att0:Destroy() end
			local att1 = root:FindFirstChild("DropDashAtt1")
			if att1 then att1:Destroy() end

			local light = root:FindFirstChild("SonicLight")
			if light then light:Destroy() end
		end

		local dropDashMesh = character:FindFirstChild("DropDashMesh")
		if dropDashMesh then
			dropDashMesh.Name = "DropDashMesh_Ending"
			TweenService:Create(dropDashMesh, TweenInfo.new(0.3, Enum.EasingStyle.Linear), {Transparency = 1}):Play()
			game:GetService("Debris"):AddItem(dropDashMesh, 0.35)
		end
	end

	cooldowns.createCooldown(player, "sonicDropDashCooldown", DROP_DASH_COOLDOWN)
	if not isSolo then
		local currentCDs = cooldowns.getPlrCooldowns(player)
		local currentPeelOutCD = currentCDs and currentCDs["sonicPeelOutCooldown"] or 0
		if currentPeelOutCD < SHARED_COOLDOWN then
			cooldowns.createCooldown(player, "sonicPeelOutCooldown", SHARED_COOLDOWN)
		end
	end
end

function sonic.peelOutPickup(player: Player, targetModel: Model)
	local sonicChar = player.Character
	if not sonicChar then return end
	if not ANY_SONIC_CAN_CARRY_AMY and not sonicChar:GetAttribute("IsSonicPrime") then return end

	local isDummy = targetModel and (targetModel:HasTag("Dummy") or string.find(targetModel.Name, "Dummy")) and game:GetService("RunService"):IsStudio()
	if not targetModel or (not targetModel:GetAttribute("IsAmyPrime") and not isDummy) then return end

	local sonicRoot = sonicChar:FindFirstChild("HumanoidRootPart")
	local amyRoot = targetModel:FindFirstChild("HumanoidRootPart")
	local amyHum = targetModel:FindFirstChildOfClass("Humanoid")
	if not sonicRoot or not amyRoot or not amyHum then return end

	if targetModel:HasTag("downed") then
		local amyPlayer = Players:GetPlayerFromCharacter(targetModel)
		if amyPlayer then
			revives.attemptRevive(player, targetModel)
		end
	end

	if activeCarries[player] then
		sonic.peelOutDrop(player)
	end

	targetModel:AddTag("Pickup")
	targetModel:AddTag("CarriedBySonic")
	sonicChar:AddTag("CarryingAmy")
	targetModel:AddTag("iframes")
	targetModel:AddTag("invincibility")

	local amyPlayer = Players:GetPlayerFromCharacter(targetModel)
	if not amyPlayer and isDummy then
		if _G.GetPlayerProxy then amyPlayer = _G.GetPlayerProxy(targetModel) end
	end

	local displayers = game:GetService("ReplicatedStorage"):WaitForChild("displayPlayers")
	local sonicDisplayer = displayers:FindFirstChild(player.Name)
	if sonicDisplayer then
		local grabbingVal = Instance.new("BoolValue")
		grabbingVal.Name = "peelOutCarrying"
		grabbingVal.Value = true
		grabbingVal.Parent = sonicDisplayer
	end

	if amyPlayer then
		local amyDisplayer = displayers:FindFirstChild(amyPlayer.Name)
		if amyDisplayer then
			local pickupVal = Instance.new("BoolValue")
			pickupVal.Name = "Pickup"
			pickupVal.Value = true
			pickupVal.Parent = amyDisplayer
		end
		guiModule.changePlayerStats(amyPlayer, { canMove = false, canJump = false })
	end

	for _, part in ipairs(targetModel:GetChildren()) do
		if part:IsA("BasePart") then
			part.Massless = true
			local lName = string.lower(part.Name)
			if lName == "humanoidrootpart" or lName == "torso" or lName == "collision" or lName == "head" then
				part.CanCollide = false
				part.CanQuery = true
			end
		end
	end

	amyHum.PlatformStand = true
	amyHum.AutoRotate = false

	local sonicTorsoFolder = sonicChar:FindFirstChild("torso")
	local amyGrabPart = sonicTorsoFolder and sonicTorsoFolder:FindFirstChild("Amygrab")

	local weld = Instance.new("Motor6D")
	weld.Name = "PeelOutCarryWeld"
	if amyGrabPart then
		weld.Part0 = amyGrabPart
		weld.Part1 = amyRoot
		weld.C0 = CFrame.new()
		weld.C1 = CFrame.new()
	else
		weld.Part0 = sonicRoot
		weld.Part1 = amyRoot
		weld.C0 = CFrame.new(0, 1, 1.5) * CFrame.Angles(0, math.rad(180), 0)
	end
	weld.Parent = weld.Part0

	local sonicAnimator = sonicChar:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
	local sonicTrack = nil
	local amyAnimator = amyHum:FindFirstChildOfClass("Animator")
	local amyTrack = nil

	if amyAnimator then
		local aAnim = Instance.new("Animation")
		aAnim.AnimationId = "rbxassetid://129980338891822"
		amyTrack = amyAnimator:LoadAnimation(aAnim)
		amyTrack:Play(0.1)
	end

	activeCarries[player] = {
		target = targetModel,
		sonicTrack = sonicTrack,
		amyTrack = amyTrack,
		weld = weld
	}

	if jumpConnections[targetModel] then jumpConnections[targetModel]:Disconnect() end
	jumpConnections[targetModel] = amyHum.Jumping:Connect(function(isActive)
		if isActive then
			sonic.peelOutDrop(player)
		end
	end)
end

function sonic.peelOutDrop(player: Player)
	local carryData = activeCarries[player]
	if not carryData then return end
	local targetModel = carryData.target
	local sonicTrack = carryData.sonicTrack
	local amyTrack = carryData.amyTrack
	local weld = carryData.weld

	local wasCarryingAmy = true

	if sonicTrack then sonicTrack:Stop(0) end
	if amyTrack then amyTrack:Stop(0.2) end
	if weld then weld:Destroy() end

	local displayers = game:GetService("ReplicatedStorage"):WaitForChild("displayPlayers")
	local sonicChar = player.Character
	if sonicChar then
		sonicChar:RemoveTag("CarryingAmy")
		local oldWeld = sonicChar:FindFirstChild("PeelOutCarryWeld", true)
		if oldWeld then oldWeld:Destroy() end
		local sAnimator = sonicChar:FindFirstChildOfClass("Humanoid") and sonicChar.Humanoid:FindFirstChildOfClass("Animator")
		if sAnimator then
			for _, track in ipairs(sAnimator:GetPlayingAnimationTracks()) do
				if track.Animation.AnimationId == "rbxassetid://104020614200355" then
					track:Stop(0)
				end
			end
		end
	end

	local sonicDisplayer = displayers:FindFirstChild(player.Name)
	if sonicDisplayer and sonicDisplayer:FindFirstChild("peelOutCarrying") then
		sonicDisplayer.peelOutCarrying:Destroy()
	end

	if targetModel then
		targetModel:RemoveTag("CarriedBySonic")
		targetModel:RemoveTag("Pickup")
		targetModel:RemoveTag("iframes")
		targetModel:RemoveTag("invincibility")

		for _, part in ipairs(targetModel:GetChildren()) do
			if part:IsA("BasePart") then
				part.Massless = false
				local lName = string.lower(part.Name)
				if lName == "humanoidrootpart" or lName == "torso" or lName == "collision" or lName == "head" then
					part.CanCollide = true
					part.CanQuery = true
				end
			end
		end

		local amyPlayer = Players:GetPlayerFromCharacter(targetModel)
		if amyPlayer then
			local amyDisplayer = displayers:FindFirstChild(amyPlayer.Name)
			if amyDisplayer and amyDisplayer:FindFirstChild("Pickup") then
				amyDisplayer.Pickup:Destroy()
			end
			guiModule.changePlayerStats(amyPlayer, { canMove = true, canJump = true })
		end

		local amyHum = targetModel:FindFirstChildOfClass("Humanoid")
		if amyHum then
			amyHum.PlatformStand = false
			amyHum.AutoRotate = true
			amyHum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end

		local amyRoot = targetModel:FindFirstChild("HumanoidRootPart")
		if amyRoot and sonicChar and sonicChar:FindFirstChild("HumanoidRootPart") then
			amyRoot.AssemblyLinearVelocity = sonicChar.HumanoidRootPart.AssemblyLinearVelocity + Vector3.new(0, 60, 0)
		end

		if jumpConnections[targetModel] then
			jumpConnections[targetModel]:Disconnect()
			jumpConnections[targetModel] = nil
		end
	end

	activeCarries[player] = nil

	local finalCooldown = PEEL_OUT_COOLDOWN
	local isLMS = game:GetService("ReplicatedStorage"):GetAttribute("LMSActive") == true
	if isLMS then
		finalCooldown = math.max(0, finalCooldown - 10)
	end

	if wasCarryingAmy then
		if isLMS then
			finalCooldown = 1
		else
			finalCooldown = finalCooldown * 0.35
		end
	end
	cooldowns.createCooldown(player, "sonicPeelOutCooldown", finalCooldown)
end

function sonic.peelOutDashEnded(player: Player)
	local character = player.Character
	if character and character:HasTag("peelingOut") then
		character:RemoveTag("peelingOut")
	end

	local carryData = activeCarries[player]
	if carryData then
		local isPrimeCarry = false
		local targetModel = carryData.target
		if character and targetModel and targetModel:GetAttribute("IsAmyPrime") then
			if ANY_SONIC_CAN_CARRY_AMY or character:GetAttribute("IsSonicPrime") then
				isPrimeCarry = true
			end
		end

		if not isPrimeCarry then
			sonic.peelOutDrop(player)
		else
			if carryData.sonicTrack then
				carryData.sonicTrack:Stop(0)
				carryData.sonicTrack = nil
			end
			if character then
				local sAnimator = character:FindFirstChildOfClass("Humanoid") and character.Humanoid:FindFirstChildOfClass("Animator")
				if sAnimator then
					for _, track in ipairs(sAnimator:GetPlayingAnimationTracks()) do
						if track.Animation.AnimationId == "rbxassetid://104020614200355" then
							track:Stop(0)
						end
					end
				end
			end
			local finalCooldown = PEEL_OUT_COOLDOWN
			local isLMS = game:GetService("ReplicatedStorage"):GetAttribute("LMSActive") == true
			if isLMS then
				finalCooldown = 18
			else
				finalCooldown = finalCooldown * 0.35
			end
			cooldowns.createCooldown(player, "sonicPeelOutCooldown", finalCooldown)
		end
	else
		local finalCooldown = PEEL_OUT_COOLDOWN
		local isLMS = game:GetService("ReplicatedStorage"):GetAttribute("LMSActive") == true
		if isLMS then
			finalCooldown = math.max(0, finalCooldown - 10)
		end
		cooldowns.createCooldown(player, "sonicPeelOutCooldown", finalCooldown)
	end
end

function sonic.peelOutStart(player: Player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		local chargeSfx = root:FindFirstChild("PeelOutChargeSfx")
		if chargeSfx then chargeSfx:Destroy() end

		local dashSound = Instance.new("Sound")
		dashSound.Name = "PeelOutSfx"
		dashSound.SoundId = "rbxassetid://87950730503128"
		dashSound.Volume = 3
		dashSound.RollOffMinDistance = 15
		dashSound.RollOffMaxDistance = 200
		dashSound.Parent = root
		dashSound:Play()
		game:GetService("Debris"):AddItem(dashSound, 3)
	end
end

function sonic.peelOutEffect(player: Player, state: string)
	local character = player.Character
	if character then
		if state == "charge" or state == "dash" then
			character:AddTag("peelingOut")
		elseif state == "off" then
			character:RemoveTag("peelingOut")
		end
		local replication = require(game.ServerScriptService.game.replication)
		replication.handleReplication(nil, "setPeelOutEffects", character, state)

		local root = character:FindFirstChild("HumanoidRootPart")
		if root then
			if state == "charge" then
				local chargeSounds = {"rbxassetid://70691231180226", "rbxassetid://108193774913084"}
				local chargeSoundId = chargeSounds[math.random(1, #chargeSounds)]

				local chargeSfx = Instance.new("Sound")
				chargeSfx.Name = "PeelOutChargeSfx"
				chargeSfx.SoundId = chargeSoundId
				chargeSfx.Volume = 2.5
				chargeSfx.RollOffMinDistance = 15
				chargeSfx.RollOffMaxDistance = 150
				chargeSfx.Parent = root
				chargeSfx:Play()
				game:GetService("Debris"):AddItem(chargeSfx, 4)
			elseif state == "off" then
				local chargeSfx = root:FindFirstChild("PeelOutChargeSfx")
				if chargeSfx then chargeSfx:Destroy() end
			end
		end
	end
end

return sonic