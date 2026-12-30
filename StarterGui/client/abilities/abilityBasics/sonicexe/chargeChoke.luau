--[[
    SONIC.EXE · CHARGE CHOKE  (client side)

    The EXE's flying charge. Pressing the key marks the slot active and asks the server
    with FireServer("chargeChoke"); 2.5 s later (if the slot is still active) the EXE
    rises into PlatformStand and flies towards the camera at 115 studs/s, leaving a dark
    red "ghost" copy of its body every second. Being tagged "stunned" / "dead", or the
    server removing the character's "ChargeChokeActive" tag, ends the flight locally.

    setChargeChoke(...) arguments (verified at runtime, not from the old dictionary):
      character          Model         local player's character
      collectionService  CollectionService
      cooldowns          Folder        displayPlayers.<player>.cooldowns (local cooldown values)
      abilitiesRemote    RemoteEvent   remotes.abilities (FireServer "chargeChoke")
      slots              table         { chargeChoke = { regularSlot, mobileSlot }, ... }
      animations         table         { chargeChoke = AnimationTrack, ... }
      shortcuts          module        abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
      cameraModule       module        never passed by sonicexe/init (always nil): the shift lock calls are kept 1:1
]]
local chargeChokeAbility = {}
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

function chargeChokeAbility.setChargeChoke(character, collectionService, cooldowns, abilitiesRemote, slots, animations, shortcuts, cameraModule)
	local isFlyingLocal = false
	local flightConn = nil
	local flyVel = nil
	local lastGhostTime = 0
	-- no AlignOrientation is used any more (the body is aligned directly in the flight loop)

	-- leaves a dark red, non-colliding copy of every visible body part that fades out in 1.5 s
	local function spawnGhost()
		if not character or not character.Parent then return end
		local ghostFolder = Instance.new("Folder")
		ghostFolder.Name = "ChargeGhost"
		ghostFolder.Parent = workspace.CurrentCamera

		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 1 then
				local wasArchivable = part.Archivable
				part.Archivable = true
				local clone = part:Clone()
				part.Archivable = wasArchivable

				if clone then
					clone:ClearAllChildren()
					clone.Anchored = true
					clone.CanCollide = false
					clone.CanQuery = false
					clone.Massless = true
					clone.Color = Color3.fromRGB(139, 0, 0) -- dark ghost red
					clone.Material = Enum.Material.Neon
					clone.Transparency = 0.4
					if clone:IsA("MeshPart") then clone.TextureID = "" end
					clone.CFrame = part.CFrame
					clone.Parent = ghostFolder

					TweenService:Create(clone, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Transparency = 1}):Play()
				end
			end
		end
		Debris:AddItem(ghostFolder, 1.5)
	end

	function chargeChokeAbility.chargeChoke(inputState)
		if inputState == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "sonicExeChargeChokeCooldown") == false then
			if isFlyingLocal then return end
			chargeChokeAbility.callChargeChoke()
			shortcuts.secureLocalCooldowns(cooldowns, "sonicExeChargeChokeCooldown")
			abilitiesRemote:FireServer("chargeChoke")
		end
	end

	-- the slot stays "active" during the wind-up; cancelChargeChoke clears it
	function chargeChokeAbility.callChargeChoke()
		slots.chargeChoke[1]:SetAttribute("active", true)
		task.delay(2.5, function()
			if slots.chargeChoke[1]:GetAttribute("active") then
				isFlyingLocal = true
				animations.chargeChoke:Play(0.1, nil, 1.5)
				lastGhostTime = tick()
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local hrp = character:FindFirstChild("HumanoidRootPart")
				local cam = workspace.CurrentCamera
				if hrp and humanoid then
					humanoid.PlatformStand = true
					humanoid.AutoRotate = false

					flyVel = Instance.new("LinearVelocity")
					flyVel.Name = "ChargeFlyVel"
					flyVel.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
					flyVel.ForceLimitMode = Enum.ForceLimitMode.PerAxis
					flyVel.MaxAxesForce = Vector3.new(100000, 100000, 100000)
					flyVel.Parent = hrp

					if cameraModule then cameraModule.activateShiftLock() end

					if flightConn then flightConn:Disconnect() end
					-- every rendered frame: stop on stun / death, fly towards the camera and
					-- align the body with it (same approach as the spindash / drop dash)
					flightConn = RunService.RenderStepped:Connect(function()
						if collectionService:HasTag(character, "stunned") or collectionService:HasTag(character, "dead") then
							chargeChokeAbility.cancelChargeChoke()
							return
						end

						local lookDir = cam.CFrame.LookVector
						flyVel.VectorVelocity = lookDir * 115

						hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + lookDir)

						if tick() - lastGhostTime >= 1 then
							lastGhostTime = tick()
							spawnGhost()
						end
					end)
				end
			end
		end)
	end

	function chargeChokeAbility.cancelChargeChoke()
		slots.chargeChoke[1]:SetAttribute("active", false)
		animations.chargeChoke:Stop(0.2)
		isFlyingLocal = false
		if flightConn then flightConn:Disconnect(); flightConn = nil end
		if flyVel then flyVel:Destroy(); flyVel = nil end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.PlatformStand = false
			humanoid.AutoRotate = true
		end
		if cameraModule then
			cameraModule.deactivateShiftLock()
		end
	end

	-- the server tags the character while the choke lasts; losing the tag ends the flight
	local function onChargeChokeActive(addedCharacter)
		if addedCharacter == character then
			local removedConn
			removedConn = collectionService:GetInstanceRemovedSignal("ChargeChokeActive"):Connect(function(removedCharacter)
				if removedCharacter == character then
					chargeChokeAbility.cancelChargeChoke()
					if removedConn then removedConn:Disconnect() end
				end
			end)
		end
	end
	collectionService:GetInstanceAddedSignal("ChargeChokeActive"):Connect(onChargeChokeActive)
end

return chargeChokeAbility
