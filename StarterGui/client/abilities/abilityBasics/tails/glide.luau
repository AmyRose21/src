--[[
    TAILS · GLIDE  (client side)

    Tails' glide (the "glide" slot): a slow fall that becomes a climb while the jump input
    is held. abilityBasics/tails/init.luau calls setGlide once the character morphs. A press
    in mid-air (outside the cooldown and while no repair animation plays) asks the server for
    the glide ("glide") and attaches a "glideBoost" LinearVelocity to the HumanoidRootPart;
    while it exists the jump input ("fly") is bound. A Stepped loop drains the energy bar
    (100 -> 0, faster while climbing) and sends "tiredGlide" when it runs out. Landing,
    losing 15 health, a "grabbed" child in the display folder, a "springBoost" child in the
    HumanoidRootPart or pressing glide again destroys the boost part, which cleans up and
    sends "cancelGlide" with the remaining energy (refund request).
    Comments were translated from the original Spanish.

    setGlide(...) arguments (from the call in abilityBasics/tails/init.luau):
       1  stats                Folder        PlayerGui.stats (currentActiveDevice attribute)
       2  mobileButtons        module        client mobileButtons (getJumpButton)
       3  character            Model         (not used)
       4  humanoid             Humanoid      FloorMaterial, Died
       5  humanoidRootPart     Part          hosts the "glideBoost" LinearVelocity
       6  dataStorage          module        client dataStorage (requestAsset "bindIcons")
       7  userInputService     UserInputService (not used)
       8  tweenService         TweenService  bind icon / charge bar tweens
       9  contextActionService ContextActionService (bind / unbind "fly")
      10  runService            RunService    Stepped energy drain
      11  displayFolder         Instance      displayPlayers.<character> (ChildAdded "grabbed")
      12  health                Instance      displayFolder.health (its Value is watched)
      13  cooldowns             Folder        displayFolder.cooldowns ("tailsGlideCooldown")
      14  abilitiesRemote       RemoteEvent   remotes.abilities ("glide" / "tiredGlide" / "cancelGlide")
      15  slots                 table         { armCannon = {...}, glide = { regularSlot, mobileSlot } }
      16  animations            table         animation tracks (glide, glideUpwards, repair)
      17  secondaryHud          Folder        hud.secondaryHud (child "bar" holds the glide bar)
      18  torso                 Part          (not used)
      19  shortcuts             module        abilities/shortcuts
]]
local glide = {}

function glide.setGlide(stats, mobileButtons, _, humanoid, humanoidRootPart, dataStorage, _, tweenService, contextActionService, runService, displayFolder, health, cooldowns, abilitiesRemote, slots, animations, secondaryHud, _, shortcuts)
	local glideBar = secondaryHud:WaitForChild("bar")
	local chargeBar = glideBar.bar
	local mobileTip = glideBar.mobileTip
	local charge = chargeBar.charge
	local bind = glideBar.bind
	local stains = glideBar.stains
	local bindSize = bind.Size
	local bindPosition = bind.Position
	local jumpButton = nil
	local glideEnergy = 100
	local stepBusy = false
	local chargeTweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local bindTweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local chargeTween = nil
	local bindResetTween = tweenService:Create(bind, bindTweenInfo, {
		Position = bindPosition,
		Size = bindSize
	})
	local steppedConnection = nil
	local diedConnection = nil

	-- [FIX] State tracker to prevent race conditions
	local isGliding = false

	-- jump input while gliding: hold to climb (VectorVelocity 3, or 6 in super form), release to sink again
	local function flyBind(actionName, inputState)
		if actionName == "fly" and glideEnergy > 0 and humanoidRootPart:FindFirstChild("glideBoost") then
			local glideBoost = humanoidRootPart.glideBoost
			if inputState == Enum.UserInputState.Begin then
				bindResetTween:Cancel()
				bind.Position = UDim2.new(0.208, 0, -0.5, 0)
				bind.Size = UDim2.new(0.574, 0, 1.914, 0)
				-- [SUPER MODIFICATION] Climb buff
				local character = humanoidRootPart and humanoidRootPart.Parent -- read the character directly
				local isSuper = character and (character:GetAttribute("IsSuperForm") == true)
				local ascendSpeed = isSuper and 6 or 3

				glideBoost.VectorVelocity = Vector3.new(0, ascendSpeed, 0)

				animations.glide:Stop(0.4)
				animations.glideUpwards:Play(0.4, nil, 1.2)
				return
			elseif inputState == Enum.UserInputState.End then
				bindResetTween:Play()
				humanoidRootPart.glideBoost.VectorVelocity = Vector3.new(0, -5, 0)

				animations.glide:Play(0.5, nil, 1.2)
				animations.glideUpwards:Stop(0.5)
			end
		end
	end

	function glide.glide(inputState)
		if inputState == Enum.UserInputState.Begin and humanoid.FloorMaterial == Enum.Material.Air then
			-- pressing glide again while already gliding cancels it
			if humanoidRootPart:FindFirstChild("glideBoost") then
				glide.cancelGlide()
				return
			end

			if shortcuts.checkForCooldowns(cooldowns, "tailsGlideCooldown") == false then
				if not animations.repair.IsPlaying then
					glide.callGlide()
					shortcuts.secureLocalCooldowns(cooldowns, "tailsGlideCooldown")
					abilitiesRemote:FireServer("glide")
				end
			end
		end
	end

	function glide.callGlide()
		if humanoid.FloorMaterial == Enum.Material.Air and humanoidRootPart:FindFirstChild("glideBoost") == nil then
			isGliding = true -- [FIX] Set active state

			local boostVelocity = Instance.new("LinearVelocity")
			local healthAtStart = health.Value
			local keepVisibleSlot = nil
			local touchBeganSlot = nil
			local touchEndedSlot = nil
			local childAddedSlot = nil
			local healthChangedSlot = nil
			local floorMaterialSlot = nil
			local destroyingSlot = nil
			local grabbedConnection = nil
			jumpButton = mobileButtons.getJumpButton()
			animations.glide:Play(0.7, nil, 1.2)
			contextActionService:BindActionAtPriority("fly", flyBind, false, 2002, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
			if jumpButton ~= nil then
				jumpButton.Visible = true
				jumpButton.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
				keepVisibleSlot = jumpButton:GetPropertyChangedSignal("Visible"):Connect(function()
					if jumpButton.Visible == false then
						jumpButton.Visible = true
					end
				end)
				-- [MOBILE / IPAD FIX] Input lock to avoid the "double fire" (Touch + MouseButton1 at the same time)
				local activeTouch = nil
				touchBeganSlot = jumpButton.InputBegan:Connect(function(input)
					if activeTouch then return end -- a touch is already registered: ignore the ghost clone
					if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
						activeTouch = input
						flyBind("fly", Enum.UserInputState.Begin)
					end
				end)
				touchEndedSlot = jumpButton.InputEnded:Connect(function(input)
					if input == activeTouch then -- only descend when the SAME finger / click that started the flight is released
						activeTouch = nil
						flyBind("fly", Enum.UserInputState.End)
					end
				end)
			end
			boostVelocity.Name = "glideBoost"
			boostVelocity.VectorVelocity = Vector3.new(0, -5, 0)
			boostVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
			boostVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			boostVelocity.MaxAxesForce = Vector3.new(0, 50000, 0) -- force increased to guarantee flight
			boostVelocity.Parent = humanoidRootPart
			glideBar.Visible = true
			charge.Position = UDim2.new(0, 0, 0, 0)
			if stats:GetAttribute("currentActiveDevice") == "computer" then
				bind.Visible = true
				stains.Visible = true
				bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "space")
			elseif stats:GetAttribute("currentActiveDevice") == "xbox" or stats:GetAttribute("currentActiveDevice") == "playstation" then
				bind.Visible = true
				stains.Visible = true
				if stats:GetAttribute("currentActiveDevice") == "xbox" then
					bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonA")
				elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
					bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCross")
				end
			else
				bind.Visible = false
				stains.Visible = false
				mobileTip.Visible = true
				mobileTip.Text = "TAP THE JUMP BUTTON TO FLY"
			end
			bind.Position = bindPosition
			bind.Size = bindSize
			slots.glide[1]:SetAttribute("active", true)
			-- the energy bar: drains 1.5 per step while climbing, 0.45 otherwise, until it is empty
			steppedConnection = runService.Stepped:Connect(function()
				if stepBusy == false then
					stepBusy = true
					if glideEnergy > 0 then
						if animations.glideUpwards.IsPlaying then
							glideEnergy = glideEnergy - 1.5
						else
							glideEnergy = glideEnergy - 0.45
						end
						chargeTween = tweenService:Create(charge, chargeTweenInfo, {
							Position = UDim2.new(-(-(glideEnergy / 100) + 1), 0, 0, 0)
						})
						chargeTween:Play()
					else
						-- out of energy: the glide turns into a faster fall until the boost part is gone
						steppedConnection:Disconnect()
						steppedConnection = nil
						jumpButton = mobileButtons.getJumpButton()
						if jumpButton ~= nil then
							jumpButton.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
						end
						glideEnergy = 0
						glideBar.Visible = false
						animations.glideUpwards:Stop(0.1)
						animations.glide:Play(0.1, nil, 0.7)
						abilitiesRemote:FireServer("tiredGlide")
						boostVelocity.VectorVelocity = Vector3.new(0, -15, 0)
					end
					task.wait(0.09)
					stepBusy = false
				end
			end)
			childAddedSlot = humanoidRootPart.ChildAdded:Connect(function(child)
				if child.Name == "springBoost" then
					boostVelocity:Destroy()
				end
			end)
			do
				-- the do block copies the connection slots into its own locals; the callbacks
				-- below capture the copies (the outer slots themselves are never read again)
				local lastHealth, keepVisibleConnection, touchBeganConnection, touchEndedConnection, childAddedConnection, healthChangedConnection, floorMaterialConnection, destroyingConnection =
					healthAtStart, keepVisibleSlot, touchBeganSlot, touchEndedSlot, childAddedSlot, healthChangedSlot, floorMaterialSlot, destroyingSlot
				healthChangedConnection = health:GetPropertyChangedSignal("Value"):Connect(function()
					if lastHealth - health.Value >= 15 then
						boostVelocity:Destroy()
					end
					lastHealth = health.Value
				end)
				floorMaterialConnection = humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
					if humanoid.FloorMaterial ~= Enum.Material.Air then
						-- [FIX] Ensure cancellation is called explicitly on landing
						glide.cancelGlide()
					end
				end)
				destroyingConnection = boostVelocity.Destroying:Connect(function()
					glide.cancelGlide()
					slots.glide[1]:SetAttribute("active", false)
					glideBar.Visible = false
					glideEnergy = 100
					shortcuts.disconnectStuff({
						destroyingConnection,
						childAddedConnection,
						floorMaterialConnection,
						steppedConnection,
						touchBeganConnection,
						touchEndedConnection,
						keepVisibleConnection,
						healthChangedConnection
					})
					animations.glide:Stop(0.5)
					animations.glideUpwards:Stop(0.5)
					contextActionService:UnbindAction("fly")
				end)
				grabbedConnection = displayFolder.ChildAdded:Connect(function(child)
					if child.Name == "grabbed" then
						boostVelocity:Destroy()
					end
				end)
			end
		end
	end

	function glide.cancelGlide()
		-- [FIX] Check state to prevent double firing
		if not isGliding then return end
		isGliding = false

		jumpButton = mobileButtons.getJumpButton()
		if jumpButton ~= nil then
			jumpButton.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
		end
		mobileTip.Visible = false

		-- Send refund request to server with current energy
		abilitiesRemote:FireServer("cancelGlide", glideEnergy)

		if humanoidRootPart:FindFirstChild("glideBoost") then
			humanoidRootPart.glideBoost:Destroy()
		end
		bind.Position = bindPosition
		bind.Size = bindSize
	end

	diedConnection = humanoid.Died:Connect(function()
		contextActionService:UnbindAction("fly")
		isGliding = false
	end)
end

return glide
