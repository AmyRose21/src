-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw
-- AMY PRIME / SPECTR: HAMMER ATTACK REFACTORIZADO Y MEJORADO

local v0 = {}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local localPlayer = Players.LocalPlayer

local detectionConnection = nil

-- Variables cacheadas para las animaciones dinámicas del rebote
local bounceFallAnimTrack = nil
local bounceUpAnimTrack = nil
local currentBounceAnimUser = nil


v0.setHammerAttack = function(_, cooldownsFolder, _, abilitiesUI, animationsTable, abilityRemote, hitboxConns, shortcuts)
	v0.updateAbilityTable = function(newUI)
		abilitiesUI = newUI
	end

	v0.hammerAttack = function(inputState)
		if inputState == Enum.UserInputState.Begin then
			-- Comprobaciones de enfriamiento y estado
			if shortcuts.checkForCooldowns(cooldownsFolder, "amyHammerAttackCooldown") then return end
			if abilitiesUI.hammerThrow[1]:GetAttribute("active") or abilitiesUI.hammerSpin[1]:GetAttribute("active") then return end

			local char = localPlayer.Character
			local hum = char and char:FindFirstChild("Humanoid")

			if hum then
				shortcuts.secureLocalCooldowns(cooldownsFolder, "amyHammerAttackCooldown")

				-- Detectar si es una variante Prime / Spectr
				local isPrime = char:GetAttribute("IsAmyPrime") or char:GetAttribute("IsSuperForm") or char:HasTag("amyspectr")

				if isPrime then
					if hum.FloorMaterial == Enum.Material.Air then
						v0.callHammerBounce(char, hum)
					else
						v0.callHammerCounter(char, hum)
					end
				else
					-- Ataque Clásico para Amy normal
					v0.callHammerAttackNormal(char, hum)
				end
			end
		end
	end

	-- ==========================================
	-- LÓGICA DE ATAQUE CLÁSICO (Amy Normal)
	-- ==========================================
	v0.callHammerAttackNormal = function(char, hum)
		abilitiesUI.hammerAttack[1]:SetAttribute("active", true)
		abilityRemote:FireServer("hammerAttack", "normal")

		if animationsTable.hammerAttack then
			animationsTable.hammerAttack:Play(0.1)
		end

		local stopConn = nil
		stopConn = animationsTable.hammerAttack.Stopped:Connect(function()
			if stopConn then stopConn:Disconnect() end
			v0.cancelHammerAttack()
		end)

		local hammerHitbox = char:FindFirstChild("arm1") and char.arm1:FindFirstChild("hammer") and char.arm1.hammer:FindFirstChild("hammerHitbox")
		local hitboxes = hammerHitbox and {hammerHitbox} or {}
		local hitTargets = {}

		shortcuts.syncHitboxes(animationsTable.hammerAttack, hitboxes, hitTargets, hitboxConns, false, 1)
	end

	-- ==========================================
	-- LÓGICA DE CONTRAATAQUE (Amy Prime/Spectr en Tierra)
	-- ==========================================
	v0.callHammerCounter = function(char, hum)
		abilitiesUI.hammerAttack[1]:SetAttribute("active", true)
		abilityRemote:FireServer("hammerAttack", "counterStart")

		if animationsTable.hammerAttack then
			animationsTable.hammerAttack:Play(0.1)
			animationsTable.hammerAttack:AdjustSpeed(0) -- Congela la animación en pose defensiva
		end

		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then return end

		-- Flash de Pantalla Local
		local flash = Instance.new("ColorCorrectionEffect")
		flash.Brightness = 1
		flash.Parent = game.Lighting
		TweenService:Create(flash, TweenInfo.new(0.5), {Brightness = 0}):Play()
		Debris:AddItem(flash, 0.5)

		-- Sonido Chime Local
		local chime = Instance.new("Sound")
		chime.SoundId = "rbxassetid://6007425121"
		chime.Volume = 2
		chime.Parent = root
		chime:Play()
		Debris:AddItem(chime, 2)

		local startTime = tick()
		local hitDone = false

		detectionConnection = RunService.Heartbeat:Connect(function()
			if hitDone then return end

			-- Límite de postura (2 Segundos por defecto)
			if tick() - startTime >= 2 then
				if detectionConnection then detectionConnection:Disconnect() end
				v0.cancelHammerAttack()
				abilityRemote:FireServer("hammerAttack", "counterEnd")
				return
			end

			local overlapParams = OverlapParams.new()
			overlapParams.FilterType = Enum.RaycastFilterType.Exclude
			overlapParams.FilterDescendantsInstances = {char}

			-- Buscar Exes en el rango del Counter
			local parts = workspace:GetPartBoundsInRadius(root.Position, 9, overlapParams)
			for _, part in ipairs(parts) do
				local model = part.Parent
				if model and model:IsA("Model") and model:HasTag("exe") and not model:HasTag("stunned") and not model:HasTag("dead") then
					hitDone = true
					if detectionConnection then detectionConnection:Disconnect() end

					-- Soltar el golpe
					if animationsTable.hammerAttack then
						animationsTable.hammerAttack:AdjustSpeed(1.5)
					end

					abilityRemote:FireServer("hammerAttack", "counterHit", model)

					task.delay(0.5, function()
						if abilitiesUI.hammerAttack[1] then abilitiesUI.hammerAttack[1]:SetAttribute("active", false) end
					end)
					return
				end
			end
		end)
	end

	-- ==========================================
	-- LÓGICA DE REBOTE AÉREO (Amy Prime/Spectr en Aire)
	-- ==========================================
	v0.callHammerBounce = function(char, hum)
		abilitiesUI.hammerAttack[1]:SetAttribute("active", true)
		abilityRemote:FireServer("hammerAttack", "bounceStart")

		local root = char:FindFirstChild("HumanoidRootPart")
		local animator = hum:FindFirstChildOfClass("Animator")
		if not root or not animator then return end

		local isSpectr = char:HasTag("amyspectr")

		-- Si es Spectr carga su animación especial, si no, usa el giro Drop Dash que no rompe cabezas.
		if not bounceFallAnimTrack or currentBounceAnimUser ~= isSpectr then
			currentBounceAnimUser = isSpectr
			local fallAnim = Instance.new("Animation")
			fallAnim.AnimationId = isSpectr and "rbxassetid://70388394480347" or "rbxassetid://79108798189399"
			bounceFallAnimTrack = animator:LoadAnimation(fallAnim)
			bounceFallAnimTrack.Priority = Enum.AnimationPriority.Action4

			local bounceAnim = Instance.new("Animation")
			bounceAnim.AnimationId = isSpectr and "rbxassetid://111471315608443" or "rbxassetid://79108798189399"
			bounceUpAnimTrack = animator:LoadAnimation(bounceAnim)
			bounceUpAnimTrack.Priority = Enum.AnimationPriority.Action4
		end

		if animationsTable.hammerAttack then animationsTable.hammerAttack:Stop(0.1) end
		bounceFallAnimTrack:Play(0.1)

		local bounced = false
		local hitEnemies = {}

		local function triggerBounce()
			if bounced then return end
			bounced = true
			if detectionConnection then detectionConnection:Disconnect() detectionConnection = nil end

			bounceFallAnimTrack:Stop(0.1)
			bounceUpAnimTrack:Play(0.1)

			for _, vel in pairs(root:GetChildren()) do
				if vel:IsA("BodyVelocity") or vel:IsA("LinearVelocity") then vel:Destroy() end
			end

			local bounceVel = Instance.new("BodyVelocity")
			bounceVel.MaxForce = Vector3.new(0, 100000, 0)
			bounceVel.Velocity = Vector3.new(0, 95, 0)
			bounceVel.Parent = root
			Debris:AddItem(bounceVel, 0.25)

			abilityRemote:FireServer("hammerAttack", "bounceLand")
			v0.cancelHammerAttack()

			task.delay(0.5, function()
				if bounceUpAnimTrack then bounceUpAnimTrack:Stop(0.2) end
			end)
		end

		detectionConnection = RunService.Heartbeat:Connect(function()
			if bounced then return end
			local overlapParams = OverlapParams.new()
			overlapParams.FilterType = Enum.RaycastFilterType.Exclude
			overlapParams.FilterDescendantsInstances = {char}

			local hitExe = false
			local parts = workspace:GetPartBoundsInRadius(root.Position, 8, overlapParams)

			for _, part in ipairs(parts) do
				local model = part.Parent
				if model and model:IsA("Model") and model:HasTag("exe") and not model:HasTag("stunned") and not hitEnemies[model] then
					hitEnemies[model] = true
					hitExe = true
					abilityRemote:FireServer("hammerAttack", "bounceHit", model)
				end
			end

			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Exclude
			rayParams.FilterDescendantsInstances = {char, workspace:FindFirstChild("dummies")}

			local hitGround = workspace:Raycast(root.Position, Vector3.new(0, -6.5, 0), rayParams)

			if hitExe or hitGround or hum.FloorMaterial ~= Enum.Material.Air then
				triggerBounce()
			end
		end)
	end

	-- ==========================================
	-- CANCELACIÓN GLOBAL
	-- ==========================================
	v0.cancelHammerAttack = function()
		if detectionConnection then detectionConnection:Disconnect() detectionConnection = nil end

		if animationsTable.hammerAttack then animationsTable.hammerAttack:Stop(0.1) end
		if bounceFallAnimTrack then bounceFallAnimTrack:Stop(0.1) end

		if abilitiesUI and abilitiesUI.hammerAttack and abilitiesUI.hammerAttack[1] then
			abilitiesUI.hammerAttack[1]:SetAttribute("active", false)
		end
	end
end

return v0