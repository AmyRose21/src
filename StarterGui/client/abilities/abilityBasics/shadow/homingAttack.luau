--[[
    SHADOW · HOMING ATTACK  (client side)

    Wires Shadow's homing attack. "homingAttack" locks movement and hovers the player
    with a LinearVelocity named "liftBoost" (a start on the ground lifts the player
    4 studs first; a start in the air waits for the next ground contact). Space / R2,
    the left mouse button or the mobile jump button then trigger "attackTarget",
    which launches the player with a second LinearVelocity ("liftBoostAttack") and
    fires "homingAttackState" "attacking". While the homing animation plays, every
    "collision" part inside character.torso.homingAttackHitbox is checked: touching an
    "exe" character of another (or unknown) team bounces the player back
    ("revertHitBoost") and fires "homingAttackTarget". Q / B or the mobile CANCEL
    button cancel the attack. With the "IsShady" attribute on the character the
    attack is 50% faster and steers towards the nearest living exe.
    Set up once by shadow/init.luau (setHomingAttack).

    setHomingAttack(...) arguments (from the real call site in shadow/init.luau):
      mouse                Mouse          the local player's mouse (Button1Down starts the attack on computer)
      _                    Camera         workspace.CurrentCamera (not used here)
      character            Model          the local player's character (torso.homingAttackHitbox, team tags)
      humanoidRootPart     Part           character.HumanoidRootPart (parent of the lift velocities)
      humanoid             Humanoid       character.Humanoid (FloorMaterial, Died)
      stats                Folder         PlayerGui.stats (canMove, currentActiveDevice)
      slots                table          { boost, homingAttack } = { regularSlot, mobileSlot }
      animations           table          the kit's animation tracks (homingAttack, homingAttackStartUp)
      dataStorage          module         client dataStorage (requestAsset "bindIcons")
      mobileButtons        module         client mobileButtons (createMobileButton / getJumpButton)
      camera               module         secondary/camera (look-at-mouse and shift lock helpers)
      shortcuts            module         abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
      debris               Debris         (AddItem for the attack velocities)
      _                    UserInputService (not used here)
      _                    TweenService   (not used here)
      runService           RunService     (RenderStepped hitbox check / Shady tracking loop)
      collectionService    CollectionService (team / "exe" tags)
      contextActionService ContextActionService (BindActionAtPriority / UnbindAction)
      cooldowns            Folder         displayPlayers.<player>.cooldowns (local cooldown values)
      displayFolder        Folder         displayPlayers.<player> (its "homingAttackTimer" child drives the slot text)
      health               Value object   displayPlayers.<player>.health (any change cancels an active attack)
      abilitiesRemote      RemoteEvent    remotes.abilities (FireServer "homingAttack" / "cancelHomingAttack" / "homingAttackState" / "homingAttackTarget")
      _                    Folder         PlayerGui.localStorage (not used here)
      _                    Folder         sound effects (not used here)
      secondaryHud         Folder         hud.secondaryHud (bind, actionText)
]]
local homingAttack = {}

function homingAttack.setHomingAttack(mouse, _, character, humanoidRootPart, humanoid, stats, slots, animations, dataStorage, mobileButtons, camera, shortcuts, debris, _, _, runService, collectionService, contextActionService, cooldowns, displayFolder, health, abilitiesRemote, _, _, secondaryHud)
	local bind = secondaryHud:WaitForChild("bind")
	-- created by the original but never read (kept so the local declarations stay 1:1)
	local _ = TweenInfo.new(0.125, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local cancelButton = mobileButtons.createMobileButton("cancelHomingAttack", "shadowHomingAttack", "button3", false, nil, true)
	local actionText = secondaryHud:WaitForChild("actionText")
	local actionBind = actionText.bind
	local healthChangedConnection = nil
	local homingTrackChangedConnection = nil
	local hitboxConnection = nil
	-- holds the Shady tracking loop while such an attack runs; see the note at the Died connection below
	local shadyTrackingLoopConnection = nil
	local mouseAttackConnection = nil
	local jumpButtonAttackConnection = nil
	local cancelButtonConnection = nil
	local timerAddedConnection = nil
	local CollectionService = game:GetService("CollectionService")
	cancelButton.button.message.Text = "CANCEL"

	-- [SHADY MODE] Improved helper to find valid targets (translated from the Spanish original)
	local function getNearestExeTarget(rootPart)
		local nearest = nil
		local minDst = 150 -- maximum detection range for Shady

		for _, target in pairs(CollectionService:GetTagged("exe")) do
			-- the target must be a Model, have a HumanoidRootPart and not be the player itself
			if target and target:IsA("Model") and target ~= rootPart.Parent then
				local targetHrp = target:FindFirstChild("HumanoidRootPart")
				local targetHum = target:FindFirstChild("Humanoid")

				-- only target it when it is alive and has a HumanoidRootPart
				if targetHrp and targetHum and targetHum.Health > 0 then
					local dist = (targetHrp.Position - rootPart.Position).Magnitude
					if dist < minDst then
						minDst = dist
						nearest = targetHrp
					end
				end
			end
		end
		return nearest
	end

	function homingAttack.homingAttack(inputState)
		-- Begin only: outside the cooldown and while the boost is not active
		if inputState == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "shadowHomingAttackCooldown") == false and slots.boost[1]:GetAttribute("active") == false then
			if humanoid.FloorMaterial ~= Enum.Material.Air then
				homingAttack.callHomingAttack()
			else
				homingAttack.callHomingAttack(true)
			end
			shortcuts.secureLocalCooldowns(cooldowns, "shadowHomingAttackCooldown")
			abilitiesRemote:FireServer("homingAttack")
		end
	end

	function homingAttack.cancelHomingAttack()
		local jumpButton = mobileButtons.getJumpButton()
		if jumpButton ~= nil then
			jumpButton.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
		end
		bind.Visible = false
		stats:SetAttribute("canMove", true)
		actionText.Visible = false
		bind.bind.Visible = true
		bind.dualBind.Visible = false
		cancelButton.Visible = false
		abilitiesRemote:FireServer("cancelHomingAttack")
		slots.homingAttack[1].abilityText.Text = ""
		slots.homingAttack[1]:SetAttribute("active", false)
		animations.homingAttack:Stop(0.2)
		contextActionService:UnbindAction("attackTarget")
		contextActionService:UnbindAction("cancelHomingAttack")
		if humanoidRootPart:FindFirstChild("attackBoost") then
			humanoidRootPart.attackBoost:Destroy()
		end
		if mouseAttackConnection ~= nil then
			mouseAttackConnection:Disconnect()
			mouseAttackConnection = nil
		end
		if jumpButtonAttackConnection ~= nil then
			jumpButtonAttackConnection:Disconnect()
			jumpButtonAttackConnection = nil
		end
		if cancelButtonConnection ~= nil then
			cancelButtonConnection:Disconnect()
			cancelButtonConnection = nil
		end
		camera.deactivateShiftLock()
		camera.deactivateLookAtMouse()
		if humanoidRootPart:FindFirstChild("liftBoost") then
			humanoidRootPart.liftBoost:Destroy()
		end
		if humanoidRootPart:FindFirstChild("liftBoostAttack") then
			humanoidRootPart.liftBoostAttack:Destroy()
		end

		-- [SHADY MODE] Clear the tracking loop if it exists (translated from the Spanish original)
		if shadyTrackingLoopConnection then
			shadyTrackingLoopConnection:Disconnect()
			shadyTrackingLoopConnection = nil
		end
	end

	-- "attackTarget" action handler: launches the player at the target.
	-- fromJumpButton is true only for the mobile jump button (the player keeps their current facing).
	local function attackTarget(actionName, inputState, fromJumpButton)
		if actionName == "attackTarget" and inputState == Enum.UserInputState.Begin then
			if mouseAttackConnection ~= nil then
				mouseAttackConnection:Disconnect()
				mouseAttackConnection = nil
			end
			if jumpButtonAttackConnection ~= nil then
				jumpButtonAttackConnection:Disconnect()
				jumpButtonAttackConnection = nil
			end
			if cancelButtonConnection ~= nil then
				cancelButtonConnection:Disconnect()
				cancelButtonConnection = nil
			end
			bind.Visible = false
			cancelButton.Visible = false
			local jumpButton = mobileButtons.getJumpButton()
			local aimCFrame = camera.activateLookAtMouseOnce(true)
			local _ = humanoidRootPart.Position
			local attackVelocity = humanoidRootPart:FindFirstChild("liftBoost")
			if jumpButton ~= nil then
				jumpButton.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
			end
			slots.homingAttack[1]:SetAttribute("active", false)
			contextActionService:UnbindAction("attackTarget")
			contextActionService:UnbindAction("cancelHomingAttack")
			abilitiesRemote:FireServer("homingAttackState", "attacking")
			animations.homingAttack:Play(0.1, nil, 1.5)
			animations.homingAttackStartUp:Stop(0.1)
			camera.deactivateShiftLock()
			camera.deactivateLookAtMouse()

			if not attackVelocity then
				attackVelocity = Instance.new("LinearVelocity")
				attackVelocity.Parent = humanoidRootPart
			end

			attackVelocity.Name = "liftBoostAttack"
			attackVelocity.Enabled = true

			-- [SHADY MODE BUFF] Increased movement speed (translated from the Spanish original)
			local homingSpeed = 130
			local isShady = humanoidRootPart.Parent:GetAttribute("IsShady")

			if isShady then
				homingSpeed = 195 -- 130 * 1.5 (50% faster)
			end

			attackVelocity.VectorVelocity = aimCFrame.LookVector * homingSpeed
			attackVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
			attackVelocity.ForceLimitMode = Enum.ForceLimitMode.Magnitude
			attackVelocity.MaxForce = 20000

			if isShady then
				-- homing loop for Shady (with the increased speed) (translated from the Spanish original)
				shadyTrackingLoopConnection = game:GetService("RunService").RenderStepped:Connect(function()
					local targetPart = getNearestExeTarget(humanoidRootPart)
					if targetPart then
						local direction = (targetPart.Position - humanoidRootPart.Position).Unit
						attackVelocity.VectorVelocity = direction * homingSpeed
						humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, targetPart.Position)
					end
				end)
			end

			if fromJumpButton == true then
				attackVelocity.VectorVelocity = humanoidRootPart.CFrame.LookVector * homingSpeed
			else
				camera.activateLookAtMouseOnce(false)
			end
			debris:AddItem(attackVelocity, 0.5)
		end
	end

	-- "cancelHomingAttack" action handler
	local function cancelHomingAttackBind(actionName, inputState)
		if actionName == "cancelHomingAttack" and inputState == Enum.UserInputState.Begin then
			homingAttack.cancelHomingAttack()
		end
	end

	-- startedInAir = true: the lift velocity only starts once the player next touches the ground
	function homingAttack.callHomingAttack(startedInAir)
		local jumpButton = mobileButtons.getJumpButton()
		local liftVelocity = Instance.new("LinearVelocity")
		local destroyingConnection = nil
		stats:SetAttribute("canMove", false)
		if stats:GetAttribute("currentActiveDevice") ~= "mobile" then
			actionText.Visible = true
			if stats:GetAttribute("currentActiveDevice") == "computer" then
				actionBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "Q")
			elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
				actionBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonB")
			elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
				actionBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCircle")
			end
		end

		-- [MOBILE FIX] (translated from the Spanish "SOLUCIÓN MÓVIL")
		if jumpButton ~= nil then
			jumpButton.Visible = true
			jumpButton.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)

			if jumpButtonAttackConnection then
				jumpButtonAttackConnection:Disconnect()
				jumpButtonAttackConnection = nil
			end

			jumpButtonAttackConnection = jumpButton.MouseButton1Click:Connect(function()
				attackTarget("attackTarget", Enum.UserInputState.Begin, true)
			end)
		end

		cancelButtonConnection = cancelButton.button.MouseButton1Click:Connect(function()
			-- the comparison is constant in the original (always true)
			if Enum.UserInputState.Begin == Enum.UserInputState.Begin then
				homingAttack.cancelHomingAttack()
			end
		end)
		cancelButton.Visible = true
		contextActionService:BindActionAtPriority("cancelHomingAttack", cancelHomingAttackBind, false, 2002, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
		slots.homingAttack[1]:SetAttribute("active", true)

		-- [MOBILE FIX] Activate ShiftLock to aim (translated from the Spanish "SOLUCIÓN MÓVIL")
		if stats:GetAttribute("currentActiveDevice") ~= "mobile" then
			bind.Visible = true
			camera.activateLookAtMouse()
			if stats:GetAttribute("currentActiveDevice") == "computer" then
				bind.bind.Visible = false
				bind.dualBind.Visible = true
				bind.dualBind.firstBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "space")
				bind.dualBind.firstBind.Position = UDim2.new(0, 0, 0, 0)
				mouseAttackConnection = mouse.Button1Down:Connect(function()
					attackTarget("attackTarget", Enum.UserInputState.Begin)
				end)
			elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
				bind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonRT")
			elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
				bind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonR2")
			end
		else
			camera.activateShiftLock()
		end

		liftVelocity.Name = "liftBoost"
		liftVelocity.VectorVelocity = Vector3.new(0, 0, 0, 0)
		liftVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
		liftVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		liftVelocity.MaxAxesForce = Vector3.new(0, 10000, 0, 0)
		liftVelocity.Parent = humanoidRootPart
		if startedInAir == true then
			liftVelocity.Enabled = false
			local floorChangedConnectionRegister = nil
			local nameChangedConnectionRegister = nil
			local liftDestroyingConnectionRegister = nil
			do
				-- the decompiler split every connection variable the callbacks below close over into
				-- an outer register and an inner copy; both halves are kept
				local floorChangedConnection, nameChangedConnection, liftDestroyingConnection = floorChangedConnectionRegister, nameChangedConnectionRegister, liftDestroyingConnectionRegister
				floorChangedConnection = humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
					if humanoid.FloorMaterial ~= Enum.Material.Air then
						floorChangedConnection:Disconnect()
						floorChangedConnection = nil
						humanoidRootPart.Velocity = Vector3.new(0, 0, 0, 0)
						animations.homingAttackStartUp:Play(0.2)
						local rootPart = humanoidRootPart
						rootPart.CFrame = rootPart.CFrame + Vector3.new(0, 4, 0, 0)
						liftVelocity.Enabled = true
					end
				end)
				nameChangedConnection = liftVelocity:GetPropertyChangedSignal("Name"):Connect(function()
					nameChangedConnection:Disconnect()
					nameChangedConnection = nil
					liftDestroyingConnection:Disconnect()
					liftDestroyingConnection = nil
					if floorChangedConnection ~= nil then
						floorChangedConnection:Disconnect()
						floorChangedConnection = nil
					end
				end)
				liftDestroyingConnection = liftVelocity.Destroying:Connect(function()
					liftDestroyingConnection:Disconnect()
					liftDestroyingConnection = nil
					nameChangedConnection:Disconnect()
					nameChangedConnection = nil
					if floorChangedConnection ~= nil then
						floorChangedConnection:Disconnect()
						floorChangedConnection = nil
					end
				end)
			end
		else
			animations.homingAttackStartUp:Play(0.2)
			local rootPart = humanoidRootPart
			rootPart.CFrame = rootPart.CFrame + Vector3.new(0, 4, 0, 0)
		end
		contextActionService:BindActionAtPriority("attackTarget", attackTarget, false, 2002, Enum.KeyCode.Space, Enum.KeyCode.ButtonR2)
		destroyingConnection = liftVelocity.Destroying:Connect(function()
			destroyingConnection:Disconnect()
			destroyingConnection = nil
			homingAttack.cancelHomingAttack()
		end)
	end
	healthChangedConnection = health:GetPropertyChangedSignal("Value"):Connect(function()
		if slots.homingAttack[1]:GetAttribute("active") == true then
			homingAttack.cancelHomingAttack()
		end
	end)
	timerAddedConnection = displayFolder.ChildAdded:Connect(function(homingAttackTimer)
		if homingAttackTimer.Name == "homingAttackTimer" then
			local valueConnectionRegister = nil
			local destroyingConnectionRegister = nil
			valueConnectionRegister = homingAttackTimer:GetPropertyChangedSignal("Value"):Connect(function()
				if slots.homingAttack[1]:GetAttribute("active") == true then
					slots.homingAttack[1].abilityText.Text = homingAttackTimer.Value
				end
			end)
			slots.homingAttack[1].abilityText.Text = homingAttackTimer.Value
			do
				-- same split as above: outer register + the copy the Destroying callback closes over
				local valueConnection, destroyingConnection = valueConnectionRegister, destroyingConnectionRegister
				destroyingConnection = homingAttackTimer.Destroying:Connect(function()
					homingAttack.cancelHomingAttack()
					destroyingConnection:Disconnect()
					destroyingConnection = nil
					valueConnection:Disconnect()
					valueConnection = nil
				end)
			end
		end
	end)
	homingTrackChangedConnection = animations.homingAttack.Changed:Connect(function()
		if animations.homingAttack.IsPlaying then
			local attackerTeam = collectionService:HasTag(character, "team1") and "team1" or collectionService:HasTag(character, "team2") and "team2" or nil
			hitboxConnection = runService.RenderStepped:Connect(function()
				local partsInHitbox = workspace:GetPartsInPart(character.torso.homingAttackHitbox)
				for _, part in pairs(partsInHitbox) do
					if character:IsAncestorOf(part) == false and part.Parent.Parent then
						local hitCharacter = part.Parent.Parent
						local targetTeam = collectionService:HasTag(hitCharacter, "team1") and "team1" or collectionService:HasTag(hitCharacter, "team2") and "team2" or nil
						-- an exe of another team, or on either side without a team, counts as a hit
						if part.Name == "collision" and collectionService:HasTag(hitCharacter, "exe") and (attackerTeam ~= targetTeam or attackerTeam == nil or targetTeam == nil) then
							hitboxConnection:Disconnect()
							hitboxConnection = nil
							if humanoidRootPart:FindFirstChild("liftBoostAttack") then
								humanoidRootPart.liftBoostAttack:Destroy()
							end
							local revertVelocity = Instance.new("LinearVelocity")
							revertVelocity.Name = "revertHitBoost"
							revertVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
							revertVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
							revertVelocity.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
							revertVelocity.Parent = humanoidRootPart
							revertVelocity.VectorVelocity = -(humanoidRootPart.CFrame.LookVector * 75)
							debris:AddItem(revertVelocity, 0.3)
							abilitiesRemote:FireServer("homingAttackTarget", hitCharacter)
						end
					end
				end
			end)
			return
		else
			task.delay(0.5, function()
				if hitboxConnection ~= nil then
					hitboxConnection:Disconnect()
					hitboxConnection = nil
					-- Extra cleanup for safety (translated from the Spanish original)
					if shadyTrackingLoopConnection then
						shadyTrackingLoopConnection:Disconnect()
						shadyTrackingLoopConnection = nil
					end
				end
			end)
			return
		end
	end)
	-- NOTE: the original stores the Died connection in the same variable as the Shady tracking
	-- loop, so the first disconnect of that variable (cancelHomingAttack or the cleanup in the
	-- animation's Changed handler) drops this Died handler instead.
	shadyTrackingLoopConnection = humanoid.Died:Connect(function()
		contextActionService:UnbindAction("attackTarget")
		contextActionService:UnbindAction("cancelHomingAttack")
	end)
end
return homingAttack
