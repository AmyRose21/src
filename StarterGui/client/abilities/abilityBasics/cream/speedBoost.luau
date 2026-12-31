--!strict
--[[
    CREAM THE RABBIT · SPEED BOOST  (client side)

    Wired by cream/init.luau. Pressing the slot starts a short dash: a LinearVelocity
    ("startBoost") on the root part pushes Cream along her move direction (or her look
    direction when idle) for 0.3 s, re-aimed whenever MoveDirection or FloorMaterial
    change. Two module-level values (isBoosting, lastUsageTime) debounce the input. The
    module also mirrors the server's "activateSpeedBoost" / "deactivateSpeedBoost"
    messages on the slot and renames the slot to "dash" while the overheal slot is active.

    setSpeedBoost(...) arguments (from the call in cream/init.luau):
      character             Model             the local player's character (speedBoostEnabled / boostedSpeedEnabled tags)
      humanoid              Humanoid          character.Humanoid (MoveDirection / FloorMaterial)
      humanoidRootPart      Part              character.HumanoidRootPart (the boost lives here)
      torso                 Part              bodyParts.torso.torso (not used here)
      debris                Debris            destroys the boost after 0.3 s
      collectionService     CollectionService ("alive" tag signals)
      cooldowns             Folder            displayPlayers.<player>.cooldowns (local cooldown values)
      abilitiesRemote       RemoteEvent       remotes.abilities (FireServer "speedBoost" / "cancelSpeedBoost"; OnClientEvent)
      slots                 table             { speedBoost = { regularSlot, mobileSlot }, overheal = {...} }
      animations            table             { boost = AnimationTrack }
      particlesStorage      Folder            holds the fastWoosh emitter that is cloned onto the root part
      shortcuts             module            abilities/shortcuts (checkForCooldowns / secureLocalCooldowns / disconnectStuff)

    Spanish comments of the decompiled file were translated to English.
]]
local speedBoost = {}

-- [FIX] Local control variables
local isBoosting = false
local lastUsageTime = 0 -- avoids double input in the same frame / second

function speedBoost.setSpeedBoost(character, humanoid, humanoidRootPart, _, debris, collectionService, cooldowns, abilitiesRemote, slots, animations, particlesStorage, shortcuts)
	local _slotStateConnection = nil
	local _overhealActiveConnection = nil

	function speedBoost.speedBoost(inputState)
		if inputState == Enum.UserInputState.Begin then
			local currentTime = tick()

			-- [FIX 1] Time lock (hard debounce)
			-- If less than 0.5 s have passed since the last use, ignore completely.
			if (currentTime - lastUsageTime) < 0.5 then
				return
			end

			-- [FIX 2] Physical and logical state checks
			if isBoosting or humanoidRootPart:FindFirstChild("startBoost") then
				return
			end

			-- [FIX 3] Check whether the tag is already present (in case the server already replicated it)
			if collectionService:HasTag(character, "speedBoostEnabled")
				or collectionService:HasTag(character, "boostedSpeedEnabled") then
				return
			end

			if shortcuts.checkForCooldowns(cooldowns, "creamSpeedBoostCooldown") == false then
				-- Immediate lock
				isBoosting = true
				lastUsageTime = currentTime

				speedBoost.callSpeedBoost()
				shortcuts.secureLocalCooldowns(cooldowns, "creamSpeedBoostCooldown")
				abilitiesRemote:FireServer("speedBoost")
			end
		end
	end

	function speedBoost.callSpeedBoost()
		-- [FIX 4] Aggressive preventive cleanup
		-- If by a miracle of lag a previous one was created, we destroy it before creating the new one.
		local oldBoost = humanoidRootPart:FindFirstChild("startBoost")
		if oldBoost then
			oldBoost:Destroy()
		end

		animations.boost:Play(0.1)
		local boostParticles = particlesStorage.fastWoosh:Clone()
		boostParticles.Parent = humanoidRootPart
		boostParticles.Enabled = true

		task.delay(0.3, function()
			if boostParticles then
				boostParticles.Enabled = false
				task.delay(1, function()
					if boostParticles then
						boostParticles:Destroy()
					end
				end)
			end
		end)

		local boostVelocity = Instance.new("LinearVelocity")
		boostVelocity.Name = "startBoost"
		boostVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
		boostVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		boostVelocity.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)

		-- Configure the velocity
		if humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
			if humanoid.FloorMaterial == Enum.Material.Air then
				boostVelocity.VectorVelocity = humanoid.MoveDirection * 90
			else
				boostVelocity.VectorVelocity = humanoid.MoveDirection * 100
			end
		elseif humanoid.FloorMaterial == Enum.Material.Air then
			boostVelocity.VectorVelocity = humanoidRootPart.CFrame.LookVector * 90
		else
			boostVelocity.VectorVelocity = humanoidRootPart.CFrame.LookVector * 100
		end

		boostVelocity.Parent = humanoidRootPart

		local function updateBoostVelocity()
			if not boostVelocity or not boostVelocity.Parent then
				return -- safety check
			end

			if humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
				if humanoid.FloorMaterial == Enum.Material.Air then
					boostVelocity.VectorVelocity = humanoid.MoveDirection * 90
				else
					boostVelocity.VectorVelocity = humanoid.MoveDirection * 100
				end
			elseif humanoid.FloorMaterial == Enum.Material.Air then
				boostVelocity.VectorVelocity = humanoidRootPart.CFrame.LookVector * 90
			else
				boostVelocity.VectorVelocity = humanoidRootPart.CFrame.LookVector * 100
			end
		end

		local destroyingConnection = nil
		local aliveRemovedConnection = nil
		local moveDirectionConnection = nil
		local floorMaterialConnection = nil

		destroyingConnection = boostVelocity.Destroying:Connect(function()
			updateBoostVelocity = nil
			animations.boost:Stop(0.2)
			shortcuts.disconnectStuff({
				destroyingConnection,
				moveDirectionConnection,
				floorMaterialConnection,
				aliveRemovedConnection
			})

			-- [FIX 5] Release the logical lock ONLY when the impulse ends
			-- We add a small extra safety delay
			task.delay(0.1, function()
				isBoosting = false
			end)
		end)

		aliveRemovedConnection = collectionService:GetInstanceRemovedSignal("alive"):Connect(function(removedCharacter)
			if removedCharacter == character then
				if boostParticles then
					boostParticles.Enabled = false
				end
				if boostVelocity then
					boostVelocity:Destroy()
				end
			end
		end)

		moveDirectionConnection = humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(function()
			if updateBoostVelocity then
				updateBoostVelocity()
			end
		end)

		floorMaterialConnection = humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
			if updateBoostVelocity then
				updateBoostVelocity()
			end
		end)

		-- Add to the cleanup system
		debris:AddItem(boostVelocity, 0.3)
	end

	function speedBoost.cancelSpeedBoost()
		if collectionService:HasTag(character, "boostedSpeedEnabled")
			or collectionService:HasTag(character, "speedBoostEnabled") then
			abilitiesRemote:FireServer("cancelSpeedBoost")
		end
	end

	-- [S73 · EFECTO NUEVO "Cream Speed boost"] Plantilla en
	-- ReplicatedStorage > "Efectos nuevos de TD" > "Cream Speed boost". Cada cliente la clona
	-- sobre la raiz de Cream cuando empieza el impulso y la retira en cuanto acaba la fase
	-- FUERTE (el servidor quita el tag "speedBoostEnabled" al pasar a la fase debil, en la que
	-- la velocidad baja): ahi el efecto desaparece. El efecto que ya tenia la habilidad no cambia.
	local boostFx: any = nil
	local boostFxTemplate: Instance? = nil
	local boostFxWarned = false
	local _boostFxTagConnection: RBXScriptConnection? = nil

	local function findBoostFxTemplate(): Instance?
		if boostFxTemplate ~= nil and boostFxTemplate.Parent == nil then
			boostFxTemplate = nil -- the template left the folder: look for it again
		end
		if boostFxTemplate == nil then
			local replicatedStorage = game:GetService("ReplicatedStorage")
			local folder = replicatedStorage:FindFirstChild("Efectos nuevos de TD")
			boostFxTemplate = folder and folder:FindFirstChild("Cream Speed boost") or nil
			if boostFxTemplate == nil and not boostFxWarned then
				boostFxWarned = true
				warn("[CREAM-SPEEDBOOST] Falta el efecto 'Cream Speed boost' en ReplicatedStorage > 'Efectos nuevos de TD': no se mostrara el efecto nuevo del impulso.")
			end
		end
		return boostFxTemplate
	end

	local function setEmitters(object: Instance, enabled: boolean)
		if object:IsA("ParticleEmitter") then
			(object :: any).Enabled = enabled
		end
		for _, descendant in ipairs(object:GetDescendants()) do
			if descendant:IsA("ParticleEmitter") then
				(descendant :: any).Enabled = enabled
			end
		end
	end

	local function removeBoostFx()
		if boostFx then
			setEmitters(boostFx, false)
			debris:AddItem(boostFx, 1) -- se destruye cuando termine de soltar las ultimas particulas
			boostFx = nil
		end
	end

	local function attachBoostFx()
		removeBoostFx()
		local template = findBoostFxTemplate()
		if not template or not humanoidRootPart or not humanoidRootPart.Parent then
			return
		end
		local clone: any = template:Clone()
		if clone:IsA("Attachment") or clone:IsA("ParticleEmitter") then
			clone.Parent = humanoidRootPart
		elseif clone:IsA("BasePart") then
			clone.CanCollide = false
			clone.CanQuery = false
			clone.CanTouch = false
			clone.Massless = true
			clone.CFrame = humanoidRootPart.CFrame
			clone.Parent = humanoidRootPart
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = humanoidRootPart
			weld.Part1 = clone
			weld.Parent = clone
		elseif clone:IsA("Model") then
			clone.Parent = humanoidRootPart
			clone:PivotTo(humanoidRootPart.CFrame)
			local primary = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart")
			for _, part in ipairs(clone:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
					part.CanQuery = false
					part.CanTouch = false
					part.Massless = true
				end
			end
			if primary and primary:IsA("BasePart") then
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = humanoidRootPart
				weld.Part1 = primary
				weld.Parent = primary
			end
		else
			clone.Parent = humanoidRootPart
		end
		setEmitters(clone, true)
		boostFx = clone
	end

	-- la fase fuerte termina cuando el servidor quita el tag: ese es el momento de retirar el efecto
	_boostFxTagConnection = collectionService:GetInstanceRemovedSignal("speedBoostEnabled"):Connect(function(tagged)
		if tagged == character then
			removeBoostFx()
		end
	end)
	humanoidRootPart.AncestryChanged:Connect(function()
		if not humanoidRootPart:IsDescendantOf(game) then
			removeBoostFx()
		end
	end)

	_slotStateConnection = abilitiesRemote.OnClientEvent:Connect(function(_, message)
		if message == "activateSpeedBoost" then
			slots.speedBoost[1]:SetAttribute("active", true)
			attachBoostFx() -- [S73] efecto nuevo mientras dure la fase fuerte
			return
		else
			if message == "deactivateSpeedBoost" then
				slots.speedBoost[1]:SetAttribute("active", false)
				removeBoostFx() -- [S73] por si el impulso se corta antes de la fase 2
			end
			return
		end
	end)

	_overhealActiveConnection = slots.overheal[1]:GetAttributeChangedSignal("active"):Connect(function()
		if slots.overheal[1]:GetAttribute("active") == true then
			slots.speedBoost[1].abilityName.Text = "dash"
			slots.speedBoost[2].abilityName.Text = "dash"
			return
		else
			slots.speedBoost[1].abilityName.Text = "speedboost"
			slots.speedBoost[2].abilityName.Text = "speedboost"
			return
		end
	end)
end

return speedBoost
