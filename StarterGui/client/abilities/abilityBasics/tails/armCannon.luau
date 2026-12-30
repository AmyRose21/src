--[[
    TAILS · ARM CANNON  (client side)

    Tails' arm cannon (the "armCannon" slot): after a short charge the player aims and fires a
    4 second plasma beam. abilityBasics/tails/init.luau calls setArmCannon once the character
    morphs. A press outside the cooldown (and while no repair animation plays) asks the server
    for the cannon ("armCannon"). When a "canShoot" child appears in the player's display
    folder the shot input is armed for the active device (mouse button 1 / ButtonR2 / tap) and
    the matching camera mode is switched on; a "cannonTimer" child shows the remaining aim
    time on the slot and ends the aiming when it is destroyed. Firing sends a first
    "cannonShoot", renders a local beam from cannonMain towards the mouse / crosshair ray,
    streams its end position to the server ("syncTailsBeam", at most one call per 0.06 s) and
    every EXE character it hits ("cannonShoot", once per 0.25 s per character). When the
    4 seconds are over (or the character is gone / dead) the beam is removed, a character
    that is still alive gets the shoot animation and the knockback, and the cannon is
    cancelled. cancelArmCannon unbinds the inputs, restores the mouse
    icon and the camera and tells the server ("cancelArmCannon").
    Comments were translated from the original Spanish.

    setArmCannon(...) arguments (from the call in abilityBasics/tails/init.luau):
       1  currentCamera        Camera        CameraSubject check, ViewportPointToRay, beam origin offset
       2  mobileButtons        module        client mobileButtons ("cancelCannon" / "switchCannon" buttons)
       3  mouse                Mouse         Icon (crosshair icon, restored on cancel), Button1Down shoot
       4  character            Model         particles target; liveness check while the beam runs
       5  humanoid             Humanoid      CameraSubject, Health, Died
       6  humanoidRootPart     Part          beam origin offset, knockback LinearVelocity
       7  userInputService     UserInputService (TouchTapInWorld shoot on mobile)
       8  contextActionService ContextActionService (bind / unbind "shoot" and "cancelArmCannon")
       9  collectionService    CollectionService (HasTag "exe" on beam hits)
      10  debris               Debris        AddItem (knockback)
      11  stats                Folder        PlayerGui.stats (currentActiveDevice, canJump / canRun)
      12  displayFolder        Instance      displayPlayers.<character> (ChildAdded "canShoot" / "cannonTimer")
      13  cooldowns            Folder        displayFolder.cooldowns ("tailsArmCannonCooldown")
      14  abilitiesRemote      RemoteEvent   remotes.abilities ("armCannon", "cancelArmCannon",
                                                "armCannonAboutToShoot", "cannonShoot", "syncTailsBeam")
      15  slots                table         { armCannon = { regularSlot, mobileSlot }, glide = {...} }
      16  animations           table         animation tracks (cannonCharge, cannonAim, cannonIdle, cannonShoot, repair)
      17  arm1                 Folder        bodyParts.arm1 (armCannon.cannonMain)
      18  torso                Part          (not used)
      19  secondaryHud         Folder        hud.secondaryHud (actionText, hintText; its Parent is searched for "crosshair")
      20  cameraModule         module        secondary.camera (shift lock / look at mouse on and off)
      21  shortcuts            module        abilities/shortcuts
      22  clientReplication    ModuleScript  secondary/clientReplication (require(...).shortcuts: shakeScreen, particles)
      23  regularSoundEffects  Folder        (not used)
      24  currentMap           Folder        hud.currentMap (requestRaycastParams)
      25  crosshair            module        secondary/crosshair (createCrosshair / destroyAllCrosshairs)
      26  dataStorage          module        client dataStorage (requestAsset "bindIcons")
      27  hitRegRemote         RemoteEvent   (not used)
]]
local armCannon = {}

function armCannon.setArmCannon(currentCamera, mobileButtons, mouse, character, humanoid, humanoidRootPart, userInputService, contextActionService, collectionService, debris, stats, displayFolder, cooldowns, abilitiesRemote, slots, animations, arm1, _, secondaryHud, cameraModule, shortcuts, clientReplication, _, currentMap, crosshair, dataStorage, _)
	local hasFired = false
	local cannonMain = arm1:WaitForChild("armCannon"):WaitForChild("cannonMain")
	local originalMouseIcon = mouse.Icon
	local cancelButton = mobileButtons.createMobileButton("cancelCannon", "tailsArmCannon", "button3", false, nil, true)
	local switchButton = mobileButtons.createMobileButton("switchCannon", "tailsCannonSwitch", "button4", false, nil, true)
	-- the active device, kept up to date through the attribute changed signal
	local currentActiveDevice = stats:GetAttribute("currentActiveDevice")
	local actionText = secondaryHud:WaitForChild("actionText")
	local hintText = secondaryHud:WaitForChild("hintText")
	local deviceChangedConnection = nil
	local shootConnection = nil
	local cancelButtonConnection = nil
	local switchButtonConnection = nil
	local canShootAddedConnection = nil
	local cannonTimerAddedConnection = nil
	cancelButton.button.message.Text = "CANCEL"
	switchButton.button.message.Text = "SWITCH"
	deviceChangedConnection = stats:GetAttributeChangedSignal("currentActiveDevice"):Connect(function()
		currentActiveDevice = stats:GetAttribute("currentActiveDevice")
	end)

	function armCannon.armCannon(inputState)
		if inputState == Enum.UserInputState.Begin then
			-- [ANTI-SPAM FIX] If the ability is already active (charging or shooting), do nothing.
			if slots.armCannon[1]:GetAttribute("active") == true then return end

			if shortcuts.checkForCooldowns(cooldowns, "tailsArmCannonCooldown") == false and not animations.repair.IsPlaying then
				armCannon.callArmCannon()
				shortcuts.secureLocalCooldowns(cooldowns, "tailsArmCannonCooldown")
			end
		end
	end

	function armCannon.callArmCannon()
		hasFired = false
		if currentActiveDevice == "computer" then
			actionText.Visible = true
			actionText.Text = "CANCEL"
			actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "Q")
		elseif currentActiveDevice == "xbox" or currentActiveDevice == "playstation" then
			if currentActiveDevice == "xbox" then
				actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonB")
			elseif currentActiveDevice == "playstation" then
				actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCircle")
			end
		end
		abilitiesRemote:FireServer("armCannon")
		slots.armCannon[1]:SetAttribute("active", true)
		stats:SetAttribute("canJump", true)
		contextActionService:BindActionAtPriority("cancelArmCannon", armCannon.cancelArmCannonBind, false, 2002, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
		cancelButtonConnection = cancelButton.button.MouseButton1Click:Connect(function()
			armCannon.cancelArmCannonBind("cancelArmCannon", Enum.UserInputState.Begin)
		end)
		switchButtonConnection = switchButton.button.MouseButton1Click:Connect(function()
			-- mobile: toggle the crosshair the beam will be aimed at
			if secondaryHud.Parent:FindFirstChild("crosshair") == nil then
				crosshair.createCrosshair("cannonCrosshair")
				hintText.Text = "TAP TO SHOOT (AT CROSSHAIR)"
				return
			else
				crosshair.destroyAllCrosshairs()
				hintText.Text = "TAP TO SHOOT"
				return
			end
		end)
		if currentActiveDevice == "mobile" then
			cancelButton.Visible = true
			switchButton.Visible = true
		end
		animations.cannonCharge:Play(0.1, nil, 1.4)
	end

	function armCannon.cancelArmCannonBind(actionName, inputState)
		if actionName == "cancelArmCannon" and inputState == Enum.UserInputState.Begin then
			contextActionService:UnbindAction("cancelArmCannon")
			armCannon.cancelArmCannon()
		end
	end

	function armCannon.cancelArmCannon()
		hasFired = false -- [FIX] Reset the state to allow the next aiming phases

		if currentActiveDevice == "computer" then
			slots.armCannon[1].bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "F")
		elseif currentActiveDevice == "xbox" then
			slots.armCannon[1].bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonRT")
		elseif currentActiveDevice == "playstation" then
			slots.armCannon[1].bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonR2")
		end

		contextActionService:UnbindAction("shoot")
		contextActionService:UnbindAction("cancelArmCannon")
		abilitiesRemote:FireServer("cancelArmCannon")
		stats:SetAttribute("canRun", true)
		stats:SetAttribute("canJump", true)
		animations.cannonIdle:Stop(0.1)
		animations.cannonCharge:Stop(0.1)
		animations.cannonAim:Stop(0.2)
		actionText.Visible = false
		hintText.Visible = false
		crosshair.destroyAllCrosshairs()
		slots.armCannon[1]:SetAttribute("active", false)
		cameraModule.deactivateLookAtMouse()
		cameraModule.deactivateShiftLock()
		shortcuts.disconnectStuff({
			cancelButtonConnection,
			switchButtonConnection,
			shootConnection
		})
		cancelButton.Visible = false
		switchButton.Visible = false
		slots.armCannon[1].abilityText.Text = ""
		mouse.Icon = originalMouseIcon
	end

	-- the shot: only once per aiming phase, only while the camera still follows the character
	local function shootCannon(actionName, inputState, _)
		if actionName == "shoot" and inputState == Enum.UserInputState.Begin and currentCamera.CameraSubject == humanoid then
			if hasFired then return end
			hasFired = true

			if shootConnection ~= nil then
				shootConnection:Disconnect()
				shootConnection = nil
			end

			-- Block the cancel and re-fire inputs
			contextActionService:UnbindAction("shoot")
			contextActionService:UnbindAction("cancelArmCannon")

			-- Stop only the CHARGE animation, but FORCE the AIM one
			animations.cannonCharge:Stop(0.1)
			animations.cannonAim:Play(0.1)
			animations.cannonIdle:Play(0.1)

			require(clientReplication.shortcuts).setArmCannonAboutToShootParticles(character)
			abilitiesRemote:FireServer("armCannonAboutToShoot")

			task.delay(0.2, function()
				require(clientReplication.shortcuts).shakeScreen(4, 3, 6)

				-- [OM TAILS] Continuous plasma laser for 4 seconds
				local activeDuration = 4
				local startTime = tick()
				local lastHitTimes = {}

				local beamPart = Instance.new("Part")
				beamPart.Name = "ContinuousBeam"
				beamPart.Color = Color3.fromRGB(255, 255, 150)
				beamPart.Material = Enum.Material.Neon
				beamPart.Anchored = true
				beamPart.CanCollide = false
				beamPart.CanTouch = false
				beamPart.CanQuery = false
				beamPart.Parent = workspace

				local light = Instance.new("PointLight")
				light.Color = Color3.fromRGB(255, 255, 150)
				light.Range = 25
				light.Brightness = 4
				light.Parent = cannonMain

				-- [NEW LOCAL] Impact light on the ground
				local impactLightPart = Instance.new("Part")
				impactLightPart.Name = "ImpactLight_Local"
				impactLightPart.Transparency = 1
				impactLightPart.Anchored = true
				impactLightPart.CanCollide = false
				impactLightPart.CanQuery = false
				impactLightPart.Size = Vector3.new(1, 1, 1)
				impactLightPart.Parent = workspace

				local impactLight = Instance.new("PointLight")
				impactLight.Color = Color3.fromRGB(255, 255, 150)
				impactLight.Range = 15
				impactLight.Brightness = 3
				impactLight.Parent = impactLightPart

				local fireSound = Instance.new("Sound")
				fireSound.SoundId = "rbxassetid://8421058187"
				fireSound.Volume = 2
				fireSound.Looped = false
				fireSound.Parent = cannonMain
				fireSound:Play()

				actionText.Visible = false
				cancelButton.Visible = false
				switchButton.Visible = false

				abilitiesRemote:FireServer("cannonShoot", cannonMain.Position, nil)

				local lastServerSync = 0
				local renderConn

				-- every frame: aim the beam at the mouse / crosshair ray, sync its end to the server
				renderConn = game:GetService("RunService").RenderStepped:Connect(function()
					-- beam over: clean up, play the shoot animation with the knockback and cancel
					if tick() - startTime >= activeDuration or not character or not character.Parent or humanoid.Health <= 0 then
						if renderConn then renderConn:Disconnect() end
						if beamPart then beamPart:Destroy() end
						if light then light:Destroy() end
						if fireSound then fireSound:Destroy() end
						if impactLightPart then impactLightPart:Destroy() end

						animations.cannonAim:Stop(0.1)
						animations.cannonIdle:Stop(0.1)

						if humanoid.Health > 0 then
							animations.cannonShoot:Play(0.1)

							local knockback = Instance.new("LinearVelocity")
							knockback.Name = "cannonKnockback"
							local attachment = humanoidRootPart:FindFirstChildOfClass("Attachment")
							if not attachment then
								attachment = Instance.new("Attachment")
								attachment.Parent = humanoidRootPart
							end
							knockback.Attachment0 = attachment
							knockback.ForceLimitMode = Enum.ForceLimitMode.PerAxis
							knockback.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
							knockback.VectorVelocity = -(humanoidRootPart.CFrame.LookVector * 15)
							knockback.Parent = humanoidRootPart
							debris:AddItem(knockback, 0.2)
						end

						armCannon.cancelArmCannon()
						return
					end

					-- the aim ray: the crosshair (mobile) or the mouse
					local mouseRay
					local secondaryHudParent = secondaryHud.Parent
					if secondaryHudParent:FindFirstChild("crosshair") then
						local crosshairFrame = secondaryHudParent.crosshair
						local crosshairPosition = crosshairFrame.AbsolutePosition
						local halfWidth = crosshairFrame.AbsoluteSize.X / 2
						local halfHeight = crosshairFrame.AbsoluteSize.Y / 2
						mouseRay = currentCamera:ViewportPointToRay(crosshairPosition.X + halfWidth, crosshairPosition.Y + halfHeight)
					else
						local playerMouse = game.Players.LocalPlayer:GetMouse()
						mouseRay = playerMouse.UnitRay
					end

					local raycastParams = shortcuts.requestRaycastParams(currentMap)
					local rayVector = mouseRay.Direction * 1000

					-- the ray starts one camera-to-character distance away from the camera
					local distToChar = (currentCamera.CFrame.Position - humanoidRootPart.Position).Magnitude
					local adjustedOrigin = mouseRay.Origin + (mouseRay.Direction * distToChar)

					local raycastResult = workspace:Raycast(adjustedOrigin, rayVector, raycastParams)
					local targetPos = raycastResult and raycastResult.Position or (adjustedOrigin + rayVector)
					local beamLength = (targetPos - cannonMain.Position).Magnitude

					local hitChar = nil
					if raycastResult ~= nil then
						local hitPart = raycastResult.Instance
						if hitPart.Name == "collision" and hitPart.Parent.Parent then
							local hitModel = hitPart.Parent.Parent
							hitChar = if collectionService:HasTag(hitModel, "exe") then hitModel else hitModel
						end
					end

					beamPart.Size = Vector3.new(0.6, 0.6, beamLength)
					beamPart.CFrame = CFrame.lookAt(cannonMain.Position, targetPos) * CFrame.new(0, 0, -beamLength / 2)

					-- [NEW] Update the position of the impact light in your camera
					if impactLightPart then
						impactLightPart.Position = targetPos
					end

					-- [NETWORK FIX] We use the "abilities" remote (abilitiesRemote), limited to 15 calls
					-- per second so it does not lag
					if tick() - lastServerSync > 0.06 then
						lastServerSync = tick()
						abilitiesRemote:FireServer("syncTailsBeam", targetPos)
					end

					if hitChar and collectionService:HasTag(hitChar, "exe") then
						-- Send the hit confirmation to the server, throttled (once every 0.25 s), for the knockback
						if not lastHitTimes[hitChar] or tick() - lastHitTimes[hitChar] > 0.25 then
							lastHitTimes[hitChar] = tick()
							abilitiesRemote:FireServer("cannonShoot", targetPos, hitChar)

							local sparks = Instance.new("ParticleEmitter")
							sparks.Texture = "rbxassetid://243098098"
							sparks.Color = ColorSequence.new(Color3.fromRGB(255, 255, 150))
							sparks.Size = NumberSequence.new(0.5, 0)
							sparks.Speed = NumberRange.new(20, 40)
							sparks.Lifetime = NumberRange.new(0.1, 0.2)
							sparks.Parent = hitChar.PrimaryPart or hitChar:FindFirstChildWhichIsA("BasePart")
							sparks:Emit(5)
							game:GetService("Debris"):AddItem(sparks, 0.2)
						end
					end

					require(clientReplication.shortcuts).shakeScreen(1, 1, 2)
				end)
			end)
		end
	end

	-- "canShoot" appearing in the display folder arms the shot input for the active device
	canShootAddedConnection = displayFolder.ChildAdded:Connect(function(child)
		if child.Name == "canShoot" then
			if currentActiveDevice == "computer" then
				slots.armCannon[1].bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "click")
			end
			stats:SetAttribute("canRun", false)
			animations.cannonCharge:Stop(0.1)
			animations.cannonAim:Play(0.2)
			animations.cannonIdle:Play(0.1)
			if currentActiveDevice == "mobile" then
				hintText.Visible = true
				if secondaryHud.Parent:FindFirstChild("crosshair") == nil then
					hintText.Text = "TAP TO SHOOT"
				else
					hintText.Text = "TAP TO SHOOT (AT CROSSHAIR)"
				end
			end
			slots.armCannon[1]:SetAttribute("active", true)
			if currentActiveDevice == "mobile" then
				cameraModule.activateShiftLock()
			elseif currentActiveDevice == "xbox" or currentActiveDevice == "playstation" then
				cameraModule.activateShiftLock()
			elseif currentActiveDevice == "computer" then
				cameraModule.activateLookAtMouse()
			end
			mouse.Icon = "rbxassetid://" .. 11684121219
			if currentActiveDevice == "computer" then
				shootConnection = mouse.Button1Down:Connect(function()
					shootCannon("shoot", Enum.UserInputState.Begin)
				end)
				return
			elseif currentActiveDevice == "xbox" or currentActiveDevice == "playstation" then
				contextActionService:BindActionAtPriority("shoot", shootCannon, false, 2002, Enum.KeyCode.ButtonR2)
				return
			elseif currentActiveDevice == "mobile" then
				shootConnection = userInputService.TouchTapInWorld:Connect(function(tapPosition, processedByUI)
					if shortcuts.verifyTap(tapPosition, processedByUI) ~= nil then
						shootCannon("shoot", Enum.UserInputState.Begin, tapPosition)
					end
				end)
			end
		end
	end)

	-- "cannonTimer" appearing in the display folder: its Value is shown on the slot (aim time left)
	cannonTimerAddedConnection = displayFolder.ChildAdded:Connect(function(child)
		if child.Name == "cannonTimer" then
			local valueChangedSlot = nil
			local destroyingSlot = nil
			valueChangedSlot = child:GetPropertyChangedSignal("Value"):Connect(function()
				slots.armCannon[1].abilityText.Text = child.Value
			end)
			do
				-- the do block copies both slots into its own locals; the Destroying callback
				-- below captures the copies
				local valueChangedConnection, destroyingConnection = valueChangedSlot, destroyingSlot
				destroyingConnection = child.Destroying:Connect(function()
					-- [FIX] If we are firing the beam, do NOT cancel the aiming, only clean the text.
					-- When the 4 seconds of the beam end, the ability will cancel itself.
					if not hasFired then
						armCannon.cancelArmCannon()
					else
						slots.armCannon[1].abilityText.Text = ""
					end

					shortcuts.disconnectStuff({
						destroyingConnection,
						valueChangedConnection,
						cancelButtonConnection,
						switchButtonConnection,
						shootConnection
					})
				end)
			end
		end
	end)
	humanoid.Died:Connect(function()
		contextActionService:UnbindAction("shoot")
		contextActionService:UnbindAction("cancelArmCannon")
	end)
end

return armCannon
