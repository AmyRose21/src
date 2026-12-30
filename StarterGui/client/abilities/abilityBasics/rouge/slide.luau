--[[
    ROUGE THE BAT · SLIDE  (client side)

    Wired by rouge/init.luau. Pressing the slot while grounded starts a forward slide: a
    LinearVelocity ("slideBoost") and an AlignOrientation ("slideOrientation") on the root
    part steer the bat towards her move direction (or her look direction when idle) for
    SLIDE_DURATION seconds, with i-frame tags and muted footsteps while it lasts. When the
    boost is destroyed the slide-up animation plays (if she could slide again), a short
    "upBoost" is applied at its "up" marker and the server receives "cancelSlide".

    setSlide(...) arguments (from the call in rouge/init.luau):
      humanoid              Humanoid           character.Humanoid (FloorMaterial / MoveDirection)
      humanoidRootPart      Part               character.HumanoidRootPart (boost / orientation live here)
      torso                 Part               bodyParts.torso.torso (holds the "slide" sound)
      debris                Debris             not used: the module reads game:GetService("Debris") itself
      displayFolder         Folder             displayPlayers.<player> (its "grabbed" child blocks the slide)
      stats                 Folder             PlayerGui.stats (isDowned / isDead / isStunned / muteFootstepSounds)
      cooldowns             Folder             displayPlayers.<player>.cooldowns (local cooldown values)
      abilitiesRemote       RemoteEvent        remotes.abilities (FireServer "slide" / "stopSlideSound" / "cancelSlide")
      slots                 table              { slide = { regularSlot, mobileSlot } }
      animations            table              { slide = AnimationTrack, slideUp = AnimationTrack, sensor = AnimationTrack }
      shortcuts             module             abilities/shortcuts (checkForCooldowns / secureLocalCooldowns / disconnectStuff)

    Spanish comments of the decompiled file were translated to English.
]]
local slide = {}

-- [ROUGE CONFIGURATION]
local SLIDE_SPEED = 85 -- Sonic speed
local SLIDE_DURATION = 0.8 -- Duration

-- Global services
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris") -- we use the service directly to avoid argument errors

function slide.setSlide(humanoid, humanoidRootPart, torso, _, displayFolder, stats, cooldowns, abilitiesRemote, slots, animations, shortcuts)
	local function checkCanSlide()
		local canSlide = true
		if stats:GetAttribute("isDowned") == true or stats:GetAttribute("isDead") == true then
			return false
		elseif slots.slide[1]:GetAttribute("enabled") == false then
			return false
		elseif stats:GetAttribute("isStunned") == true then
			return false
		elseif displayFolder:FindFirstChild("grabbed") then
			return false
		else
			if humanoid.FloorMaterial == Enum.Material.Air then
				canSlide = false
			end
			return canSlide
		end
	end

	function slide.slide(inputState)
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "rougeSlideCooldown") == false
			and humanoid.FloorMaterial ~= Enum.Material.Air then
			slide.callSlide()
			shortcuts.secureLocalCooldowns(cooldowns, "rougeSlideCooldown")
			abilitiesRemote:FireServer("slide")
		end
	end

	function slide.callSlide()
		if humanoid.FloorMaterial ~= Enum.Material.Air then
			-- 1. Effects
			animations.slide:Play(0.1)
			animations.sensor:Stop(0.1)
			if torso and torso:FindFirstChild("slide") then
				torso.slide:Play()
			end
			slots.slide[1]:SetAttribute("active", true)
			stats:SetAttribute("muteFootstepSounds", true)

			-- 2. I-Frames
			local char = humanoidRootPart.Parent
			if char then
				char:AddTag("invincibility")
				char:AddTag("iframes")
			end

			-- 3. Linear velocity
			local slideVelocity = Instance.new("LinearVelocity")
			slideVelocity.Name = "slideBoost"
			slideVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
			slideVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			slideVelocity.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)

			-- Initial forward impulse
			slideVelocity.VectorVelocity = humanoidRootPart.CFrame.LookVector * SLIDE_SPEED
			slideVelocity.Parent = humanoidRootPart

			-- 4. Orientation (DIRECTION FIX)
			local rootAttachment = humanoidRootPart:FindFirstChildOfClass("Attachment")
			local slideOrientation = Instance.new("AlignOrientation")

			-- [FIX] We do not invert the orientation. We use 0,0,0 for absolute control.
			rootAttachment.Orientation = Vector3.new(0, 0, 0)

			slideOrientation.Name = "slideOrientation"
			slideOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
			slideOrientation.Attachment0 = rootAttachment
			slideOrientation.RigidityEnabled = true

			-- Set the initial orientation (where the character is looking now)
			slideOrientation.CFrame = humanoidRootPart.CFrame
			slideOrientation.Parent = humanoidRootPart

			local connectionSteering = nil
			local connectionEnabled = nil
			local connectionDestroy = nil

			-- [FIX] Correct direction loop
			connectionSteering = RunService.RenderStepped:Connect(function()
				if not slideVelocity or not slideVelocity.Parent then
					return
				end

				-- If there is movement input (WASD / stick)
				if humanoid.MoveDirection.Magnitude > 0.1 then
					-- Update the velocity towards where the input points
					slideVelocity.VectorVelocity = humanoid.MoveDirection * SLIDE_SPEED

					-- Update the rotation towards where the input points
					-- We use CFrame.lookAt to make sure the character's "face" looks at the destination
					local targetRotation = CFrame.lookAt(Vector3.zero, humanoid.MoveDirection)
					slideOrientation.CFrame = targetRotation
				else
					-- Without input, keep sliding towards where the model is currently looking
					slideVelocity.VectorVelocity = humanoidRootPart.CFrame.LookVector * SLIDE_SPEED
					slideOrientation.CFrame = humanoidRootPart.CFrame
				end
			end)

			connectionEnabled = slots.slide[1]:GetAttributeChangedSignal("enabled"):Connect(function()
				if slots.slide[1]:GetAttribute("enabled") == false then
					slideVelocity:Destroy()
					slideOrientation:Destroy()
				end
			end)

			connectionDestroy = slideVelocity.Destroying:Connect(function()
				if connectionSteering then
					connectionSteering:Disconnect()
					connectionSteering = nil
				end
				shortcuts.disconnectStuff({ connectionEnabled, connectionDestroy })

				if slideOrientation ~= nil then
					slideOrientation:Destroy()
				end

				abilitiesRemote:FireServer("stopSlideSound")
				if torso and torso:FindFirstChild("slide") then
					torso.slide:Stop()
				end
				animations.slide:Stop(0.1)

				if char then
					if char:HasTag("invincibility") then
						char:RemoveTag("invincibility")
					end
					if char:HasTag("iframes") then
						char:RemoveTag("iframes")
					end
				end

				if checkCanSlide() == true then
					animations.slideUp:Play(0.1)
					local connTouched, connFloor, connMarker, connStopped = nil, nil, nil, nil

					connTouched = animations.slideUp:GetMarkerReachedSignal("touchedGround"):Connect(function()
						if connTouched then
							connTouched:Disconnect()
						end
						local landSound = humanoidRootPart.land
						if landSound then
							local originalVolume = landSound.Volume
							local connEnded
							connEnded = landSound.Ended:Connect(function()
								landSound.Volume = originalVolume
								if connEnded then
									connEnded:Disconnect()
								end
							end)
							landSound:Play()
							landSound.Volume = landSound.Volume * 0.4
						end
					end)

					connFloor = humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
						if humanoid.FloorMaterial == Enum.Material.Air then
							animations.slideUp:Stop(0.1)
						end
					end)

					connMarker = animations.slideUp:GetMarkerReachedSignal("up"):Connect(function()
						local upBoostVelocity = Instance.new("LinearVelocity")
						upBoostVelocity.Name = "upBoost"
						upBoostVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
						upBoostVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
						upBoostVelocity.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
						upBoostVelocity.VectorVelocity = humanoidRootPart.CFrame.LookVector * 25
						upBoostVelocity.Parent = humanoidRootPart
						Debris:AddItem(upBoostVelocity, 0.1)
					end)

					connStopped = animations.slideUp.Stopped:Connect(function()
						stats:SetAttribute("muteFootstepSounds", false)
						shortcuts.disconnectStuff({ connTouched, connFloor, connMarker, connStopped })
						slots.slide[1]:SetAttribute("active", false)
						abilitiesRemote:FireServer("cancelSlide")
						if humanoidRootPart:FindFirstChild("upBoost") then
							humanoidRootPart.upBoost:Destroy()
						end
					end)
					return
				else
					slide.cancelSlide()
					slots.slide[1]:SetAttribute("active", false)
					return
				end
			end)

			task.delay(SLIDE_DURATION, function()
				if slideOrientation then
					slideOrientation:Destroy()
				end
				if slideVelocity then
					slideVelocity:Destroy()
				end
			end)
			return
		else
			slide.cancelSlide()
			return
		end
	end

	function slide.cancelSlide()
		stats:SetAttribute("muteFootstepSounds", false)
		abilitiesRemote:FireServer("cancelSlide")

		local char = humanoidRootPart.Parent
		if char then
			if char:HasTag("invincibility") then
				char:RemoveTag("invincibility")
			end
			if char:HasTag("iframes") then
				char:RemoveTag("iframes")
			end
		end

		if humanoidRootPart:FindFirstChild("slideBoost") then
			humanoidRootPart.slideBoost:Destroy()
		end
		if humanoidRootPart:FindFirstChild("slideOrientation") then
			humanoidRootPart.slideOrientation:Destroy()
		end
	end
end

return slide
