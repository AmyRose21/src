--[[
    SHADOW · BOOST  (client side)

    Wires Shadow's boost. "boost" launches the player along the look vector with a
    LinearVelocity named "boost" parented to the HumanoidRootPart, locks movement and
    lets the player force a landing with Space / A (or the jump button on mobile).
    When the boost velocity is destroyed the boost is cancelled ("cancelBoost"). When
    the player reaches the ground during a forced landing the server receives
    "boostState" "landed" and every "exe" character within 25 studs that has ground
    under it is sent with "boostPush". Set up once by shadow/init.luau (setBoost).

    setBoost(...) arguments (from the real call site in shadow/init.luau):
      character            Model          the local player's character (forced landing particles)
      _                    table          body parts table (not used here)
      humanoid             Humanoid       character.Humanoid (FloorMaterial, Died)
      humanoidRootPart     Part           character.HumanoidRootPart (parent of the boost velocity)
      runService           RunService     (RenderStepped speed decay)
      collectionService    CollectionService ("exe" and "morphed" tags for the landing push)
      _                    UserInputService (not used here)
      contextActionService ContextActionService (BindActionAtPriority / UnbindAction "forceLand")
      mobileButtons        module         client mobileButtons (getJumpButton)
      dataStorage          module         client dataStorage (requestAsset "bindIcons")
      shortcuts            module         abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
      stats                Folder         PlayerGui.stats (canMove / canJump, currentActiveDevice)
      cooldowns            Folder         displayPlayers.<player>.cooldowns (local cooldown values)
      slots                table          { boost, homingAttack } = { regularSlot, mobileSlot }
      animations           table          the kit's animation tracks (boost, boostAttackStartUp, boostLanding, boostLanded)
      abilitiesRemote      RemoteEvent    remotes.abilities (FireServer "boost" / "cancelBoost" / "boostState" / "boostPush")
      secondaryHud         Folder         hud.secondaryHud (bind shown for the force-land key)
      clientReplication    ModuleScript   secondary/clientReplication (require(clientReplication.shortcuts).setForcedLandingParticles)
]]
local boost = {}

function boost.setBoost(character, _, humanoid, humanoidRootPart, runService, collectionService, _, contextActionService, mobileButtons, dataStorage, shortcuts, stats, cooldowns, slots, animations, abilitiesRemote, secondaryHud, clientReplication)
	local forcedLanding = false
	local boostAirborne = false
	local diedConnection = nil
	local jumpButtonConnection = nil
	local jumpButtonVisibilityConnection = nil
	local bind = secondaryHud:WaitForChild("bind")
	function boost.boost(inputState)
		-- Begin only: outside the cooldown and while the homing attack is not active
		if inputState == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "shadowBoostCooldown") == false and slots.homingAttack[1]:GetAttribute("active") == false then
			boost.callBoost()
			shortcuts.secureLocalCooldowns(cooldowns, "shadowBoostCooldown")
			abilitiesRemote:FireServer("boost")
		end
	end
	-- "forceLand" action handler: ends the boost in the air and drops the player straight down
	local function forceLand(actionName, inputState)
		if actionName == "forceLand" and inputState == Enum.UserInputState.Begin and humanoidRootPart:FindFirstChild("boost") and forcedLanding == false then
			contextActionService:UnbindAction("forceLand")
			if jumpButtonConnection ~= nil then
				jumpButtonConnection:Disconnect()
				jumpButtonConnection = nil
			end
			animations.boostLanding:Play(0.1)
			animations.boost:Stop(0.1)
			local jumpButton = mobileButtons.getJumpButton()
			if jumpButton ~= nil then
				jumpButton.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
			end
			bind.Visible = false
			forcedLanding = true
			abilitiesRemote:FireServer("boostState", "landing")
			humanoidRootPart.boost.VectorVelocity = Vector3.new(0, -150, 0, 0)
		end
	end
	function boost.callBoost()
		local jumpButton = mobileButtons.getJumpButton()
		local verticalSpeed = 25
		local boostVelocity = Instance.new("LinearVelocity")
		local lookVector = humanoidRootPart.CFrame.LookVector
		local decayBusy = false
		local decayConnection = nil
		local destroyingConnection = nil
		local floorMaterialConnection = nil
		-- every LinearVelocity already on the root part is switched off
		for _, child in pairs(humanoidRootPart:GetChildren()) do
			if child.ClassName == "LinearVelocity" then
				child.Enabled = false
			end
		end
		slots.boost[1]:SetAttribute("active", true)
		animations.boostAttackStartUp:Play(0.1, nil, 1.3)
		animations.boost:Play(0.3, nil, 1.3)
		local rootPart = humanoidRootPart
		rootPart.CFrame = rootPart.CFrame + Vector3.new(0, 3.5, 0, 0) -- raised from 2 to 3.5 (translated from the Spanish original)
		stats:SetAttribute("canMove", false)
		stats:SetAttribute("canJump", false)
		if jumpButton ~= nil then
			jumpButton.Visible = true
			-- the jump button is kept visible while the boost runs
			jumpButtonVisibilityConnection = jumpButton:GetPropertyChangedSignal("Visible"):Connect(function()
				if jumpButton.Visible == false then
					jumpButton.Visible = true
				end
			end)
		end
		boostVelocity.Name = "boost"
		boostVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
		boostVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		boostVelocity.MaxAxesForce = Vector3.new(20000, 20000, 20000, 0)
		boostVelocity.Parent = humanoidRootPart

		-- We raise the Y component from 25 to 50 to compensate gravity on mobile (translated from
		-- the Spanish original). The value is applied on every device; the RenderStepped loop
		-- below replaces it with verticalSpeed on its first frame.
		local mobileYBoost = 50
		boostVelocity.VectorVelocity = lookVector * 90 + Vector3.new(0, mobileYBoost, 0)

		decayConnection = runService.RenderStepped:Connect(function()
			if decayBusy == false and forcedLanding == false then
				decayBusy = true
				-- gradual fall of the vertical speed (translated from the Spanish original)
				if verticalSpeed > 15 then
					verticalSpeed = verticalSpeed - 0.5 -- reduce the falling speed (it used to be -1) (translated from the Spanish original)
				end
				boostVelocity.VectorVelocity = lookVector * 90 + Vector3.new(0, verticalSpeed, 0)
				task.wait(0.03)
				decayBusy = false
			end
		end)
		task.delay(0.25, function()
			boostAirborne = true
			if humanoid.FloorMaterial ~= Enum.Material.Air then
				boostVelocity:Destroy()
			end
			if boostVelocity ~= nil and floorMaterialConnection ~= nil then
				if stats:GetAttribute("currentActiveDevice") ~= "mobile" then
					bind.Visible = true
					if stats:GetAttribute("currentActiveDevice") == "computer" then
						bind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "space")
					elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
						bind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonA")
					elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
						bind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCross")
					end
				else
					local landingJumpButton = mobileButtons.getJumpButton()
					if landingJumpButton ~= nil then
						landingJumpButton.Visible = true
						landingJumpButton.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
						jumpButtonConnection = landingJumpButton.MouseButton1Click:Connect(function()
							forceLand("forceLand", Enum.UserInputState.Begin)
						end)
					end
				end
				contextActionService:BindActionAtPriority("forceLand", forceLand, false, 2002, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
			end
		end)
		destroyingConnection = boostVelocity.Destroying:Connect(function()
			boostAirborne = false
			animations.boost:Stop(0.2)
			slots.boost[1]:SetAttribute("active", false)
			abilitiesRemote:FireServer("cancelBoost")
			local cancelJumpButton = mobileButtons.getJumpButton()
			if cancelJumpButton ~= nil then
				cancelJumpButton.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
			end
			animations.boostLanding:Stop(0.1)
			if forcedLanding == false then
				stats:SetAttribute("canMove", true)
				stats:SetAttribute("canJump", true)
			else
				-- after a forced landing jumping comes back half a second later, and moving only
				-- while the homing attack is not active
				task.delay(0.5, function()
					if slots.homingAttack[1]:GetAttribute("active") == false then
						stats:SetAttribute("canMove", true)
					end
					stats:SetAttribute("canJump", true)
				end)
			end
			contextActionService:UnbindAction("forceLand")
			bind.Visible = false
			forcedLanding = false
			if decayConnection ~= nil then
				decayConnection:Disconnect()
				decayConnection = nil
			end
			if jumpButtonVisibilityConnection ~= nil then
				jumpButtonVisibilityConnection:Disconnect()
				jumpButtonVisibilityConnection = nil
			end
			if jumpButtonConnection ~= nil then
				jumpButtonConnection:Disconnect()
				jumpButtonConnection = nil
			end
			destroyingConnection:Disconnect()
			destroyingConnection = nil
			floorMaterialConnection:Disconnect()
			floorMaterialConnection = nil
		end)
		floorMaterialConnection = humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
			if humanoid.FloorMaterial ~= Enum.Material.Air and boostAirborne == true then
				boostVelocity:Destroy()
				if forcedLanding == true then
					require(clientReplication.shortcuts).setForcedLandingParticles(character)
					abilitiesRemote:FireServer("boostState", "landed")
					animations.boostLanded:Play(0.1)
					task.delay(0.4, function()
						animations.boostLanded:Stop(0.3)
					end)
					local pushedCharacters = {}
					for _, exeCharacter in pairs(collectionService:GetTagged("exe")) do
						if exeCharacter:FindFirstChild("HumanoidRootPart") then
							local raycastParams = RaycastParams.new()
							raycastParams.FilterType = Enum.RaycastFilterType.Exclude
							-- the second entry is the "morphed" tag list itself (a nested table), as in the original
							raycastParams.FilterDescendantsInstances = {
								exeCharacter,
								collectionService:GetTagged("morphed")
							}
							local exeRootPart = exeCharacter.HumanoidRootPart
							local groundRaycast = workspace:Raycast(exeRootPart.Position, Vector3.new(-0, -5, -0, -0), raycastParams)
							if (humanoidRootPart.Position - exeRootPart.Position).Magnitude <= 25 then
								if groundRaycast ~= nil then
									table.insert(pushedCharacters, exeCharacter)
								end
							end
						end
					end
					abilitiesRemote:FireServer("boostPush", pushedCharacters)
					table.clear(pushedCharacters)
				end
			end
		end)
		-- the boost lasts one second unless the player is force-landing
		task.delay(1, function()
			if forcedLanding == false then
				boostVelocity:Destroy()
				return
			else
				return
			end
		end)
	end
	function boost.cancelBoost()

	end
	diedConnection = humanoid.Died:Connect(function()
		contextActionService:UnbindAction("forceLand")
	end)
end
return boost
