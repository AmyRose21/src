local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local remotes = ReplicatedStorage:WaitForChild("remotes")
local darkFlashRemote = remotes:FindFirstChild("DarkFlashTest")
if not darkFlashRemote then
	darkFlashRemote = Instance.new("RemoteEvent")
	darkFlashRemote.Name = "DarkFlashTest"
	darkFlashRemote.Parent = remotes
end

local gameFolder = ServerScriptService:WaitForChild("game")
local stunning = require(gameFolder:WaitForChild("stunning"))
local soundEffects = require(gameFolder:WaitForChild("soundEffects"))
local replication = require(gameFolder:WaitForChild("replication"))

local efectosNuevos = ReplicatedStorage:FindFirstChild("Efectos nuevos de TD")

-- Función para acoplar y encender/apagar partículas y VFX sin importar la clase (Attachment, Part, Model, etc)
local function attachVFX(vfxTemplate: Instance?, targetPart: BasePart?, emitOnly: boolean, duration: number)
	if not vfxTemplate or not targetPart then return end
	local clone = vfxTemplate:Clone()

	if clone:IsA("Attachment") or clone:IsA("ParticleEmitter") then
		clone.Parent = targetPart
	elseif clone:IsA("BasePart") then
		clone.Parent = targetPart
		clone.CFrame = targetPart.CFrame
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = targetPart
		weld.Part1 = clone
		weld.Parent = clone
	elseif clone:IsA("Model") then
		clone.Parent = targetPart
		clone:PivotTo(targetPart.CFrame)
		local primary = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart")
		if primary then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = targetPart
			weld.Part1 = primary
			weld.Parent = primary
		end
	else
		clone.Parent = targetPart
	end

	if emitOnly then
		-- Modo "Emit": Solo suelta una ráfaga y desaparece (como FlashAbsolute Charge)
		if clone:IsA("ParticleEmitter") then clone:Emit(25) end
		for _, p in ipairs(clone:GetDescendants()) do
			if p:IsA("ParticleEmitter") then p:Emit(25) end
		end
		Debris:AddItem(clone, 2)
	else
		-- Modo Continuo: Se queda encendido durante la duración de la técnica o del stun
		if clone:IsA("ParticleEmitter") then clone.Enabled = true end
		for _, p in ipairs(clone:GetDescendants()) do
			if p:IsA("ParticleEmitter") then p.Enabled = true end
		end

		task.delay(duration, function()
			if clone then
				if clone:IsA("ParticleEmitter") then clone.Enabled = false end
				for _, p in ipairs(clone:GetDescendants()) do
					if p:IsA("ParticleEmitter") then p.Enabled = false end
				end
				Debris:AddItem(clone, 1) -- Se destruye una vez se terminen de desvanecer las partículas
			end
		end)
	end
end

darkFlashRemote.OnServerEvent:Connect(function(player)
	if player.Name ~= "SonicTheHedgehog_Dm0" and not game:GetService("RunService"):IsStudio() then
		warn("[SECURITY] Intento de usar DarkFlash bloqueado: " .. player.Name)
		return
	end

	local character = player.Character
	if not character then return end
	if character:HasTag("dead") or character:HasTag("downed") or character:HasTag("stunned") then return end

	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	-- Búsqueda estructurada del brazo como indica la jerarquía del R6 Morph en TDR
	local arm1 = character:FindFirstChild("arm1")
	local hand = arm1 and arm1:FindFirstChild("hand") and arm1.hand:FindFirstChild("hand")
	local lowerArm = arm1 and arm1:FindFirstChild("arm") and arm1.arm:FindFirstChild("lowerArm")
	local armTarget = lowerArm or hand or hrp

	-- === ⚡ VFX: INICIO DE TECNICA ⚡ ===
	if efectosNuevos then
		local chargeFx = efectosNuevos:FindFirstChild("FlashAbsolute Charge")
		attachVFX(chargeFx, hand or hrp, true, 2) -- "Solo aparece una vez" (emit)

		local armFx = efectosNuevos:FindFirstChild("FlashAbsolute Brazo derecho")
		attachVFX(armFx, armTarget, false, 1.4) -- "Durante la duración de la tecnica"
	end

	local RANGE = 25
	local KNOCKBACK_FORCE = 80 -- Se exige que ruede para atrás
	local STUN_SECONDS = 4

	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = { character } -- Lo excluye a sí mismo

	local partsInArea = workspace:GetPartBoundsInRadius(hrp.Position, RANGE, overlapParams)
	local alreadyProcessed = {}
	local somebodyHit = false

	for _, part in ipairs(partsInArea) do
		local victimModel = part.Parent
		if victimModel and victimModel:IsA("Model") and not alreadyProcessed[victimModel] then
			if victimModel:HasTag("exe") or victimModel:HasTag("minion") or victimModel:HasTag("decoy") then
				if not victimModel:HasTag("dead") and not victimModel:HasTag("invincibility") then
					alreadyProcessed[victimModel] = true
					somebodyHit = true

					local tHrp = victimModel:FindFirstChild("HumanoidRootPart")
					local targetPlayer = Players:GetPlayerFromCharacter(victimModel)
					local stunEntity = targetPlayer or (victimModel:HasTag("decoy") and victimModel) or nil

					if stunEntity and tHrp and not stunning.ExeIframeBlocks(stunEntity, character, "DarkFlash") then -- [EXE-IFRAME V2] anti-toque
						local directionOut = (tHrp.Position - hrp.Position).Unit
						if directionOut.Magnitude < 0.01 then directionOut = hrp.CFrame.LookVector end

						local pushSpecs = {
							vector = (directionOut * KNOCKBACK_FORCE) + Vector3.new(0, 15, 0), -- Despido horizontal, algo alzado para no clipear por el piso
							duration = 0.45,
							power = Vector3.new(45000, 15000, 45000)
						}

						-- Stun global de Sonic
						stunning.ApplyStun(stunEntity, STUN_SECONDS, character, pushSpecs, "DarkFlash")

						if targetPlayer then
							soundEffects.playSound(targetPlayer, "stun")
							replication.handleReplication(targetPlayer, "setHurtFrame")
							replication.handleReplication(nil, "bloodyHitParticles", victimModel)
						end

						-- === 💥 VFX: IMPACTO EN ENEMIGO 💥 ===
						if efectosNuevos then
							local impactFx = efectosNuevos:FindFirstChild("FlashAbsolute Impact enemy")
							-- Se mantiene vivo durante los 4 segundos del Stun en el RootPart del EXE.
							attachVFX(impactFx, tHrp, false, STUN_SECONDS) 
						end
					end
				end
			end
		end
	end

	if somebodyHit then
		soundEffects.playSound(player, "hit")
	else
		soundEffects.playSound(player, "swing")
	end
end)