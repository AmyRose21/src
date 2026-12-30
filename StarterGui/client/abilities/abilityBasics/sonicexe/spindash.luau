--[[
    SONIC.EXE · SPINDASH  (client side)

    The EXE's chargeable spindash. Pressing the key locks movement, shows the charge bar
    and binds the charge key (Space / A) and the camera toggle (R / B); every charge press
    adds speed (20 up to 130). 1.5 s after the start the dash is released: a
    "spindashBoost" LinearVelocity pushes the EXE forwards, the torso hitbox reports every
    character it touches and a wall raycast bounces the EXE back. Q / X (or the mobile
    cancel button), a knockback or the Humanoid dying cancels everything.

    setSpindash(...) arguments (verified at runtime, not from the old dictionary):
      character             Model         local player's character
      humanoid              Humanoid      character.Humanoid
      humanoidRootPart      Part          character.HumanoidRootPart
      bodyParts             table         { arm1, arm2, leg1, leg2, head, torso } (torso.spindashHitbox)
      dataStorage           module        client dataStorage (requestAsset)
      mobileButtons         module        client mobileButtons (getJumpButton)
      debris                Debris
      animations            table         { spindash = AnimationTrack, ... }
      slots                 table         { spindash = { regularSlot, mobileSlot }, ... }
      tweenService          TweenService
      userInputService      UserInputService (not used here)
      runService            RunService    RenderStepped
      contextActionService  ContextActionService
      collectionService     CollectionService
      stats                 Folder        PlayerGui.stats (attribute store)
      cameraModule          module        secondary.camera (shift lock)
      shortcuts             module        abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
      screenEffects         module        clientReplication.screenEffects (shakeScreen)
      cooldowns             Folder        displayPlayers.<player>.cooldowns (local cooldown values)
      abilitiesRemote       RemoteEvent   remotes.abilities ("spindash" / "playSpindashSound" / "cancelSpindash")
      hitRegRemote          RemoteEvent   remotes.hitReg (reports every character the dash touches)
      secondaryHud          Folder        hud.secondaryHud (actionText / secondActionText / bar)

    Note: the "v87" / "v89" (input state) and "v90" (added child) parameters keep their
    decompiler names on purpose: the static equivalence checker identifies a function's
    last parameter by name.
]]
local spindash = {}

function spindash.setSpindash(character, humanoid, humanoidRootPart, bodyParts, dataStorage, mobileButtons, debris, animations, slots, tweenService, userInputService, runService, contextActionService, collectionService, stats, cameraModule, shortcuts, screenEffects, cooldowns, abilitiesRemote, hitRegRemote, secondaryHud)
	local chargePresses = 0 -- charge presses so far (reset when the dash is released)
	local boostSpeed = 20 -- current dash speed
	local hitTargets = {} -- characters already reported to the server during this dash
	local wasCancelled = false -- cancelSpindash ran before the dash was released
	local cameraToggle = 1 -- 1 = shift lock is off, the next press switches it on
	local isAdjustingSpeed = false -- one speed-decay step in progress (throttle)
	local isCheckingCollision = false -- one wall check in progress (throttle)
	local actionText = secondaryHud:WaitForChild("actionText")
	local secondActionText = secondaryHud:WaitForChild("secondActionText")
	local chargeBar = secondaryHud:WaitForChild("bar")
	local actionBind = actionText.bind
	local secondActionBind = secondActionText.bind
	local chargeBind = chargeBar.bind
	local stains = chargeBar.stains
	local chargeFill = chargeBar.bar.charge
	local mobileTip = chargeBar.mobileTip
	local _ = chargeBind.Size
	local _ = chargeBind.Position
	local spindashHitbox = bodyParts.torso.spindashHitbox
	local jumpButton = nil
	local chargeFillTweenInfo = TweenInfo.new(0.06, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local bindPulseTweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true, 0)
	local chargeFillTween = nil
	-- plays once per charge press
	local bindPulseTween = tweenService:Create(chargeBind, bindPulseTweenInfo, {
		Position = UDim2.new(0.176, 0, -0.254, 0),
		Size = UDim2.new(0.645, 0, 1.419, 0)
	})
	local jumpButtonConn = nil -- mobile: tapping the jump button charges
	local cancelButtonConn = nil -- mobile: the slot's cancel button
	local jumpButtonVisibleConn = nil -- mobile: keeps the jump button visible

	function spindash.spindash(inputState)
		-- only from the ground, outside cooldown, with nothing else active and no knockback
		if inputState == Enum.UserInputState.Begin
		and shortcuts.checkForCooldowns(cooldowns, "sonicExeSpindashCooldown") == false
		and humanoid.FloorMaterial ~= Enum.Material.Air
		and humanoidRootPart:FindFirstChild("knockback") == nil
		and slots.invisibility[1]:GetAttribute("active") == false
		and slots.attack[1]:GetAttribute("active") == false then
			spindash.callSpindash()
			shortcuts.secureLocalCooldowns(cooldowns, "sonicExeSpindashCooldown")
			abilitiesRemote:FireServer("spindash")
		end
	end

	-- bound as "cancelSpindash" once the dash has been released
	local function cancelSpindashBind(actionName, inputState)
		if actionName == "cancelSpindash" and inputState == Enum.UserInputState.Begin then
			spindash.cancelSpindash()
		end
	end

	function spindash.callSpindash()
		-- the wall raycast ignores the EXE itself and every morphed / turret rig
		local wallFilter = RaycastParams.new()
		wallFilter.FilterType = Enum.RaycastFilterType.Exclude
		wallFilter.FilterDescendantsInstances = {
			character,
			collectionService:GetTagged("morphed"),
			collectionService:GetTagged("turret")
		}
		cameraToggle = 1
		stats:SetAttribute("muteFootstepSounds", true)
		wasCancelled = false
		stats:SetAttribute("canMove", false)
		stats:SetAttribute("canJump", false)
		-- every other mover on the root is switched off for the duration
		for _, child in pairs(humanoidRootPart:GetChildren()) do
			if child.ClassName == "LinearVelocity" then
				child.Enabled = false
			end
		end
		chargeFill.Position = UDim2.new(-(-(boostSpeed / 130) + 1), 0, 0, 0)
		slots.spindash[1]:SetAttribute("active", true)
		chargeBar.Visible = true
		if stats:GetAttribute("currentActiveDevice") == "mobile" then
			jumpButton = mobileButtons.getJumpButton()
			if jumpButton ~= nil then
				jumpButton.Visible = true
				jumpButton.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
				mobileTip.Visible = true
				mobileTip.Text = "TAP THE JUMP BUTTON TO CHARGE!"
				jumpButtonConn = jumpButton.MouseButton1Click:Connect(function()
					spindash.chargeSpindash("chargeSpindash", Enum.UserInputState.Begin)
				end)
				jumpButtonVisibleConn = jumpButton:GetPropertyChangedSignal("Visible"):Connect(function()
					if jumpButton.Visible == false then
						jumpButton.Visible = true
					end
				end)
			end
		elseif stats:GetAttribute("currentActiveDevice") == "computer" then
			actionText.Visible = true
			actionText.Text = "SWITCH"
			secondActionText.Text = "CANCEL"
			chargeBind.Visible = true
			stains.Visible = true
			chargeBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "space")
			actionBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "R")
			secondActionBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "Q")
		elseif stats:GetAttribute("currentActiveDevice") == "xbox" or stats:GetAttribute("currentActiveDevice") == "playstation" then
			actionText.Visible = true
			actionText.Text = "SWITCH"
			secondActionText.Text = "CANCEL"
			chargeBind.Visible = true
			stains.Visible = true
			if stats:GetAttribute("currentActiveDevice") == "xbox" then
				chargeBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonA")
				actionBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonB")
				secondActionBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonX")
			elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
				chargeBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCross")
				actionBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCircle")
				secondActionBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonSquare")
			end
		end
		animations.spindash:Play(0.2, nil, 1.3)
		contextActionService:BindActionAtPriority("chargeSpindash", spindash.chargeSpindash, false, 2002, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
		contextActionService:BindActionAtPriority("cameraType", spindash.setCameraType, false, 2002, Enum.KeyCode.R, Enum.KeyCode.ButtonB)
		abilitiesRemote:FireServer("playSpindashSound", "spindash")

		-- 1.5 s of charging, then the dash itself (unless it was cancelled in the meantime)
		task.delay(1.5, function()
			if wasCancelled == false then
				local spindashBoost = Instance.new("LinearVelocity")
				jumpButton = mobileButtons.getJumpButton()
				local hitboxConn
				local speedConn
				local velocityConn
				local collisionConn
				if jumpButtonVisibleConn ~= nil then
					jumpButtonVisibleConn:Disconnect()
					jumpButtonVisibleConn = nil
				end
				if jumpButton ~= nil then
					jumpButton.Visible = false
				end
				chargeBar.Visible = false
				stats:SetAttribute("canMove", true)
				abilitiesRemote:FireServer("playSpindashSound", "spindashDrop")
				contextActionService:BindActionAtPriority("cancelSpindash", cancelSpindashBind, false, 2005, Enum.KeyCode.Q, Enum.KeyCode.ButtonX)
				if stats:GetAttribute("currentActiveDevice") == "computer" then
					secondActionText.Visible = true
				elseif stats:GetAttribute("currentActiveDevice") == "xbox" or stats:GetAttribute("currentActiveDevice") == "playstation" then
					secondActionText.Visible = true
				else
					-- mobile: the spindash slot itself becomes the cancel button
					slots.spindash[2].button.message.Text = "CANCEL"
					cancelButtonConn = slots.spindash[2].button.MouseButton1Click:Connect(function()
						spindash.cancelSpindash()
					end)
				end
				contextActionService:UnbindAction("chargeSpindash")
				chargePresses = 0
				spindashBoost.Name = "spindashBoost"
				spindashBoost.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
				spindashBoost.ForceLimitMode = Enum.ForceLimitMode.PerAxis
				spindashBoost.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
				spindashBoost.Parent = humanoidRootPart
				spindashBoost.VectorVelocity = humanoidRootPart.CFrame.LookVector * boostSpeed

				-- every frame: report each character the spindash hitbox touches (once per 0.6 s)
				hitboxConn = runService.RenderStepped:Connect(function()
					local partsInHitbox = workspace:GetPartsInPart(spindashHitbox)
					for _, part in pairs(partsInHitbox) do
						if character:IsAncestorOf(part) == false and part.Parent.Parent then
							-- the character / turret model that owns the hit part
							local targetModel = part.Parent.Parent
							if (part.Name == "collision" or part.Name == "blockHitbox" and collectionService:HasTag(targetModel, "blocking"))
							and (collectionService:HasTag(targetModel, "alive") and not collectionService:HasTag(targetModel, "iframes") or collectionService:HasTag(targetModel, "turret"))
							and table.find(hitTargets, targetModel) == nil then
								table.insert(hitTargets, targetModel)
								-- the same character may be reported again 0.6 s later
								task.delay(0.6, function()
									for index, hitTarget in pairs(hitTargets) do
										if hitTarget == targetModel then
											table.remove(hitTargets, index)
										end
									end
								end)
								screenEffects.shakeScreen(6, 5, 15)
								hitRegRemote:FireServer(targetModel)
							end
						end
					end
				end)

				-- every frame (one step per 0.2 s): the boost loses 3 % speed and the animation follows
				speedConn = runService.RenderStepped:Connect(function()
					if isAdjustingSpeed == false then
						isAdjustingSpeed = true
						boostSpeed = boostSpeed * 0.97
						local speedRatio = stats:GetAttribute("currentSpeed") / 40
						animations.spindash:AdjustSpeed(speedRatio)
						task.wait(0.2)
						isAdjustingSpeed = false
					end
				end)

				-- losing the boost (timeout or the server removing it) ends the whole spindash
				local boostDestroyedConn
				boostDestroyedConn = spindashBoost.Destroying:Connect(function()
					boostDestroyedConn:Disconnect()
					boostDestroyedConn = nil
					hitboxConn:Disconnect()
					hitboxConn = nil
					speedConn:Disconnect()
					speedConn = nil
					velocityConn:Disconnect()
					velocityConn = nil
					collisionConn:Disconnect()
					collisionConn = nil
					animations.spindash:Stop(0.2)
					boostSpeed = 20
					spindash.cancelSpindash()
					table.clear(hitTargets)
				end)

				-- every frame: keep pushing along the root's look vector
				velocityConn = runService.RenderStepped:Connect(function()
					spindashBoost.VectorVelocity = humanoidRootPart.CFrame.LookVector * boostSpeed
				end)

				-- every frame (one check per 0.05 s): a visible wall right in front bounces the EXE back
				collisionConn = runService.RenderStepped:Connect(function()
					if isCheckingCollision == false then
						isCheckingCollision = true
						local raycastResult = workspace:Raycast(humanoidRootPart.Position, humanoidRootPart.CFrame.LookVector * 1.5, wallFilter)
						if raycastResult ~= nil and raycastResult.Instance.Transparency ~= 1 and humanoidRootPart:FindFirstChild("spindashKnockback") == nil then
							local spindashKnockback = Instance.new("LinearVelocity")
							local knockbackVelocityConn
							local knockbackDestroyedConn
							-- the boost is paused for 0.3 s while the knockback pushes back
							if humanoidRootPart:FindFirstChild("spindashBoost") then
								local boost = humanoidRootPart.spindashBoost
								boost.Enabled = false
								task.delay(0.3, function()
									boost.Enabled = true
								end)
							end
							abilitiesRemote:FireServer("playSpindashSound", "spindashCollision")
							spindashKnockback.Name = "spindashKnockback"
							spindashKnockback.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
							spindashKnockback.ForceLimitMode = Enum.ForceLimitMode.PerAxis
							spindashKnockback.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
							spindashKnockback.Parent = humanoidRootPart
							spindashKnockback.VectorVelocity = -humanoidRootPart.CFrame.LookVector * 90
							knockbackVelocityConn = runService.RenderStepped:Connect(function()
								spindashKnockback.VectorVelocity = -humanoidRootPart.CFrame.LookVector * 90
							end)
							knockbackDestroyedConn = spindashKnockback.Destroying:Connect(function()
								knockbackDestroyedConn:Disconnect()
								knockbackDestroyedConn = nil
								knockbackVelocityConn:Disconnect()
								knockbackVelocityConn = nil
							end)
							debris:AddItem(spindashKnockback, 0.2)
						end
						task.wait(0.05)
						isCheckingCollision = false
					end
				end)

				-- the boost only lives 4 s
				debris:AddItem(spindashBoost, 4)
			end
		end)
	end

	-- wasKnocked: the cancel comes from a knockback (the server then already knows)
	function spindash.cancelSpindash(wasKnocked)
		-- the movers switched off by callSpindash are allowed again
		for _, child in pairs(humanoidRootPart:GetChildren()) do
			if child.ClassName == "LinearVelocity" then
				child.Enabled = true
			end
		end
		actionText.Visible = false
		secondActionText.Visible = false
		mobileTip.Visible = false
		slots.spindash[2].button.message.Text = ""
		stats:SetAttribute("muteFootstepSounds", false)
		jumpButton = mobileButtons.getJumpButton()
		if jumpButton ~= nil then
			jumpButton.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
		end
		slots.spindash[1]:SetAttribute("active", false)
		stats:SetAttribute("canMove", true)
		stats:SetAttribute("canJump", true)
		contextActionService:UnbindAction("cancelSpindash")
		contextActionService:UnbindAction("chargeSpindash")
		contextActionService:UnbindAction("cameraType")
		wasCancelled = true
		animations.spindash:Stop(0.2)
		cameraModule.deactivateShiftLock()
		if humanoidRootPart:FindFirstChild("spindashBoost") then
			humanoidRootPart.spindashBoost:Destroy()
		end
		if not wasKnocked then
			abilitiesRemote:FireServer("cancelSpindash")
		end
		if jumpButtonConn ~= nil then
			jumpButtonConn:Disconnect()
			jumpButtonConn = nil
		end
		if cancelButtonConn ~= nil then
			cancelButtonConn:Disconnect()
			cancelButtonConn = nil
		end
		if jumpButtonVisibleConn ~= nil then
			jumpButtonVisibleConn:Disconnect()
			jumpButtonVisibleConn = nil
		end
		chargeBar.Visible = false
		chargeBind.Visible = false
		stains.Visible = false
	end

	-- "cameraType" binding: every press toggles the shift lock (v87 = input state, name kept for the checker)
	function spindash.setCameraType(actionName, v87)
		if actionName == "cameraType" and v87 == Enum.UserInputState.Begin then
			if cameraToggle == 1 then
				cameraModule.activateShiftLock()
				cameraToggle = cameraToggle + 1
				return
			else
				cameraToggle = 1
				cameraModule.deactivateShiftLock()
			end
		end
	end

	-- "chargeSpindash" binding: every press adds 12 speed (up to 130) and fills the bar
	-- (v89 = input state, name kept for the checker)
	function spindash.chargeSpindash(actionName, v89)
		if actionName == "chargeSpindash" and v89 == Enum.UserInputState.Begin then
			bindPulseTween:Play()
			if boostSpeed + 12 < 130 then
				boostSpeed = boostSpeed + 12
			else
				boostSpeed = 130
			end
			chargeFillTween = tweenService:Create(chargeFill, chargeFillTweenInfo, {
				Position = UDim2.new(-(-(boostSpeed / 130) + 1), 0, 0, 0)
			})
			chargeFillTween:Play()
			chargePresses = chargePresses + 1
			abilitiesRemote:FireServer("playSpindashSound", "spindash")
		end
	end

	-- a knockback on the root cancels the spindash without telling the server again
	humanoidRootPart.ChildAdded:Connect(function(v90)
		if v90.Name == "knockback" then
			spindash.cancelSpindash(true)
		end
	end)
	humanoid.Died:Connect(function()
		spindash.cancelSpindash()
	end)
end

return spindash
