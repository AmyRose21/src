--[[
    AMY ROSE · HAMMER ATTACK  (client side)

    Amy's basic hammer swing (the hammerAttack slot). A regular Amy plays the swing animation with
    a hitbox synced to the hammer in her arm1. Prime / Super / Spectr Amy gets two variants
    instead: on the ground a counter stance (frozen pose, the first EXE within 9 studs triggers
    "counterHit", 2 s limit) and in the air a bounce (fall animation until an EXE, the ground or
    a landing is detected, then an upward bounce with one "bounceHit" per EXE). Every variant
    reports to the server through remotes.abilities and keeps the slot active until
    cancelHammerAttack.

    setHammerAttack(...) arguments (verified at runtime):
      torsoPart         Part         character.torso.torso (not used)
      cooldowns         Folder       displayPlayers.<player>.cooldowns ("amyHammerAttackCooldown")
      arm1              Folder       character.arm1 (not used: the hammer is looked up from the character)
      slots             table        { hammerAttack = { regularSlot, mobileSlot }, ... } (refreshed through updateAbilityTable)
      animations        table        animation tracks (hammerAttack)
      abilitiesRemote   RemoteEvent  remotes.abilities (FireServer "hammerAttack", variant, ...)
      hitboxConnections table       { mainHitbox, secondaryHitbox } (shared hitbox connection table for shortcuts.syncHitboxes)
      shortcuts         table        abilities/shortcuts (cooldowns, syncHitboxes)
]]
local hammerAttack = {}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local localPlayer = Players.LocalPlayer

local detectionConnection = nil

-- cached tracks for the dynamic bounce animations (loaded on first use per variant)
local bounceFallAnimTrack = nil
local bounceUpAnimTrack = nil
local currentBounceAnimUser = nil

function hammerAttack.setHammerAttack(_, cooldowns, _, slots, animations, abilitiesRemote, hitboxConnections, shortcuts)
	-- hammerThrow calls this with the rebuilt slot table
	function hammerAttack.updateAbilityTable(newSlots)
		slots = newSlots
	end

	function hammerAttack.hammerAttack(inputState)
		if inputState == Enum.UserInputState.Begin then
			-- cooldown and state checks
			if shortcuts.checkForCooldowns(cooldowns, "amyHammerAttackCooldown") then return end
			if slots.hammerThrow[1]:GetAttribute("active") or slots.hammerSpin[1]:GetAttribute("active") then return end

			local character = localPlayer.Character
			local humanoid = character and character:FindFirstChild("Humanoid")

			if humanoid then
				shortcuts.secureLocalCooldowns(cooldowns, "amyHammerAttackCooldown")

				-- Prime / Spectr variants
				local isPrime = character:GetAttribute("IsAmyPrime") or character:GetAttribute("IsSuperForm") or character:HasTag("amyspectr")

				if isPrime then
					if humanoid.FloorMaterial == Enum.Material.Air then
						hammerAttack.callHammerBounce(character, humanoid)
					else
						hammerAttack.callHammerCounter(character, humanoid)
					end
				else
					-- classic attack for a regular Amy
					hammerAttack.callHammerAttackNormal(character, humanoid)
				end
			end
		end
	end

	-- classic attack (regular Amy)
	function hammerAttack.callHammerAttackNormal(character, humanoid)
		slots.hammerAttack[1]:SetAttribute("active", true)
		abilitiesRemote:FireServer("hammerAttack", "normal")

		if animations.hammerAttack then
			animations.hammerAttack:Play(0.1)
		end

		-- the swing ends with the animation
		local stopConnection = nil
		stopConnection = animations.hammerAttack.Stopped:Connect(function()
			if stopConnection then stopConnection:Disconnect() end
			hammerAttack.cancelHammerAttack()
		end)

		-- the hammer sits in arm1; without it the swing has no hitbox
		local hammerHitbox = character:FindFirstChild("arm1") and character.arm1:FindFirstChild("hammer") and character.arm1.hammer:FindFirstChild("hammerHitbox")
		local hitboxes = hammerHitbox and {hammerHitbox} or {}
		local hitTargets = {}

		shortcuts.syncHitboxes(animations.hammerAttack, hitboxes, hitTargets, hitboxConnections, false, 1)
	end

	-- counter stance (Prime / Spectr Amy on the ground)
	function hammerAttack.callHammerCounter(character, humanoid)
		slots.hammerAttack[1]:SetAttribute("active", true)
		abilitiesRemote:FireServer("hammerAttack", "counterStart")

		if animations.hammerAttack then
			animations.hammerAttack:Play(0.1)
			animations.hammerAttack:AdjustSpeed(0) -- freeze the animation in the defensive pose
		end

		local root = character:FindFirstChild("HumanoidRootPart")
		if not root then return end

		-- local screen flash
		local flash = Instance.new("ColorCorrectionEffect")
		flash.Brightness = 1
		flash.Parent = game.Lighting
		TweenService:Create(flash, TweenInfo.new(0.5), {Brightness = 0}):Play()
		Debris:AddItem(flash, 0.5)

		-- local chime sound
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

			-- stance limit (2 seconds by default)
			if tick() - startTime >= 2 then
				if detectionConnection then
					detectionConnection:Disconnect()
				end
				hammerAttack.cancelHammerAttack()
				abilitiesRemote:FireServer("hammerAttack", "counterEnd")
				return
			end

			local overlapParams = OverlapParams.new()
			overlapParams.FilterType = Enum.RaycastFilterType.Exclude
			overlapParams.FilterDescendantsInstances = {character}

			-- look for EXEs inside the counter range
			local parts = workspace:GetPartBoundsInRadius(root.Position, 9, overlapParams)
			for _, part in ipairs(parts) do
				local model = part.Parent
				if model and model:IsA("Model") and model:HasTag("exe") and not model:HasTag("stunned") and not model:HasTag("dead") then
					hitDone = true
					if detectionConnection then detectionConnection:Disconnect() end

					-- release the hit
					if animations.hammerAttack then
						animations.hammerAttack:AdjustSpeed(1.5)
					end

					abilitiesRemote:FireServer("hammerAttack", "counterHit", model)

					task.delay(0.5, function()
						if slots.hammerAttack[1] then slots.hammerAttack[1]:SetAttribute("active", false) end
					end)
					return
				end
			end
		end)
	end

	-- air bounce (Prime / Spectr Amy in the air)
	function hammerAttack.callHammerBounce(character, humanoid)
		slots.hammerAttack[1]:SetAttribute("active", true)
		abilitiesRemote:FireServer("hammerAttack", "bounceStart")

		local root = character:FindFirstChild("HumanoidRootPart")
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if not root or not animator then return end

		local isSpectr = character:HasTag("amyspectr")

		-- Spectr loads its own animations, everyone else uses the spin drop dash that breaks no heads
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

		if animations.hammerAttack then animations.hammerAttack:Stop(0.1) end
		bounceFallAnimTrack:Play(0.1)

		local bounced = false
		local hitEnemies = {}

		local function triggerBounce()
			if bounced then return end
			bounced = true
			if detectionConnection then
			detectionConnection:Disconnect()
			detectionConnection = nil
		end

			bounceFallAnimTrack:Stop(0.1)
			bounceUpAnimTrack:Play(0.1)

			-- drop every velocity that still acts on the root
			for _, vel in pairs(root:GetChildren()) do
				if vel:IsA("BodyVelocity") or vel:IsA("LinearVelocity") then vel:Destroy() end
			end

			local bounceVel = Instance.new("BodyVelocity")
			bounceVel.MaxForce = Vector3.new(0, 100000, 0)
			bounceVel.Velocity = Vector3.new(0, 95, 0)
			bounceVel.Parent = root
			Debris:AddItem(bounceVel, 0.25)

			abilitiesRemote:FireServer("hammerAttack", "bounceLand")
			hammerAttack.cancelHammerAttack()

			task.delay(0.5, function()
				if bounceUpAnimTrack then bounceUpAnimTrack:Stop(0.2) end
			end)
		end

		detectionConnection = RunService.Heartbeat:Connect(function()
			if bounced then return end
			local overlapParams = OverlapParams.new()
			overlapParams.FilterType = Enum.RaycastFilterType.Exclude
			overlapParams.FilterDescendantsInstances = {character}

			local hitExe = false
			local parts = workspace:GetPartBoundsInRadius(root.Position, 8, overlapParams)

			for _, part in ipairs(parts) do
				local model = part.Parent
				if model and model:IsA("Model") and model:HasTag("exe") and not model:HasTag("stunned") and not hitEnemies[model] then
					hitEnemies[model] = true
					hitExe = true
					abilitiesRemote:FireServer("hammerAttack", "bounceHit", model)
				end
			end

			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Exclude
			rayParams.FilterDescendantsInstances = {character, workspace:FindFirstChild("dummies")}

			-- the ground counts when it is less than 6.5 studs below the root
			local hitGround = workspace:Raycast(root.Position, Vector3.new(0, -6.5, 0), rayParams)

			if hitExe or hitGround or humanoid.FloorMaterial ~= Enum.Material.Air then
				triggerBounce()
			end
		end)
	end

	-- cancels every variant
	function hammerAttack.cancelHammerAttack()
		if detectionConnection then
			detectionConnection:Disconnect()
			detectionConnection = nil
		end

		if animations.hammerAttack then animations.hammerAttack:Stop(0.1) end
		if bounceFallAnimTrack then bounceFallAnimTrack:Stop(0.1) end

		if slots and slots.hammerAttack and slots.hammerAttack[1] then
			slots.hammerAttack[1]:SetAttribute("active", false)
		end
	end
end

return hammerAttack
