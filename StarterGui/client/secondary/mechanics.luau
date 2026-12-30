--[[
    MAP MECHANICS  (client side)

    Barriers (collidable only for the EXE), the shield key bind (Space / ButtonA
    while the torso carries a waterShield / fireShield attachment) and the map
    mechanics: drowning, collapsing, pinball, buzzsaws, blackout, fuse boxes,
    camera controls and laser doors. StarterGui/client/init.client.luau calls the
    three setters once during the client set-up.

    Comments were translated from Spanish.

    setBarriersMechanic(...) arguments (from StarterGui/client/init.client.luau):
      character          Model             the local player's character ("exe" tag check)
      collectionService  CollectionService ("barrier" tag)

    setShieldsMechanic(...) arguments (from StarterGui/client/init.client.luau):
      stats                     Folder        PlayerGui.stats ("currentActiveDevice" attribute)
      character                 Model         the local player's character (passed to doShieldAction)
      humanoid                  Humanoid      character.Humanoid (FloorMaterial / Died)
      humanoidRootPart          Part          (not used)
      contextActionService      ContextActionService (binds "doShieldThing")
      collectionService         CollectionService ("morphed" tag)
      abilitiesRemote           RemoteEvent    (not used)
      clientReplicationScript   ModuleScript   secondaryFolder.clientReplication (its .shortcuts module is required)
      secondaryHud              Instance       hud.secondaryHud (shieldBind)
      dataStorage               module         client dataStorage (requestAsset "bindIcons")
      mobileButtons             module         client mobileButtons (getJumpButton)

    setMapMechanics(...) arguments (from StarterGui/client/init.client.luau):
      localPlayer                 Player         (not used)
      currentCamera               Camera         workspace.CurrentCamera (camera controls)
      stats                       Folder         PlayerGui.stats (attributes: inWater, inPartialWater, isDowned, isDead, canMove, reactorZone)
      displayPlayers              Folder         ReplicatedStorage.displayPlayers (health value of the local player)
      character                   Model          the local player's character
      humanoid                    Humanoid       character.Humanoid
      humanoidRootPart            Part           character.HumanoidRootPart
      debris                      Debris
      collectionService           CollectionService
      runService                  RunService
      tweenService                TweenService
      soundEffects                SoundGroup     SoundService.soundEffects (its regularSoundEffects child is waited for)
      drowning                    Instance       hud.drowning (timer / background of the drowning UI)
      actionsRemote               RemoteEvent    remotes.actions ("drown", "buzzsawHit", "leverPulled", "lockDoor", "laserHit")
      localStorage                Folder         ReplicatedStorage.localStorage (fuseBoxTag / tag templates)
      healthbarsHud               Instance       hud.healthbars (its list is hidden during a blackout)
      cameras                     Instance       hud.cameras (door / camera control panel)
      abilitiesHud                Instance       hud.abilities (hidden while the cameras are open)
      screenEffects               module         clientReplication/screenEffects (createImage / createStatic / removeStatic / ...)
      enviromentModule            module         (not used)
      regularSoundEffects         Instance       SoundService.soundEffects.regularSoundEffects (drowning sounds, cameraSwitch / cameraOpen / cameraDown)
      particlesStorage            Folder         (not used)
      unreliableReplicationRemote RemoteEvent    remotes.unreliableReplication ("moveWater", "waterRipple", "waterSplash")
      clientReplicationShortcuts  module         clientReplication/shortcuts (createKnockback)
]]
local module = {}

function module.setBarriersMechanic(character, collectionService)
	local barrierAddedConnection = nil -- stored, never disconnected (kept from the decompiled file)

	local function enforceCollision(barrierInstance)
		-- Check whether I am the EXE
		if collectionService:HasTag(character, "exe") then
			-- [FIX] Support for Models or Parts
			local parts = {}
			if barrierInstance:IsA("BasePart") then
				table.insert(parts, barrierInstance)
			elseif barrierInstance:IsA("Model") then
				for _, child in ipairs(barrierInstance:GetChildren()) do
					if child:IsA("BasePart") then table.insert(parts, child) end
				end
			end

			for _, part in ipairs(parts) do
				part.CanCollide = true

				-- [CRITICAL FIX] Integrity monitor
				-- If the tween or the physics engine turns it off, we turn it back on
				local keepCollidable
				keepCollidable = part:GetPropertyChangedSignal("CanCollide"):Connect(function()
					if part.CanCollide == false then
						part.CanCollide = true
					end
				end)

				-- Memory cleanup
				part.Destroying:Connect(function()
					if keepCollidable then keepCollidable:Disconnect() end
				end)
			end
		end
	end

	-- Connect to new barriers
	barrierAddedConnection = collectionService:GetInstanceAddedSignal("barrier"):Connect(function(barrierInstance)
		enforceCollision(barrierInstance)
	end)

	-- Review existing barriers (in case you joined late or there was lag)
	for _, existingBarrier in ipairs(collectionService:GetTagged("barrier")) do
		enforceCollision(existingBarrier)
	end
end

function module.setShieldsMechanic(stats, character, humanoid, _, contextActionService, collectionService, _, clientReplicationScript, secondaryHud, dataStorage, mobileButtons)
	local clientReplicationShortcuts = require(clientReplicationScript.shortcuts)
	local ReplicatedStorage = game:GetService("ReplicatedStorage") -- Needed to detect LMS on the client

	-- Helper function to initialize the logic on the torso (avoids duplication)
	local function initializeShieldListeners(torsoPart)
		local torsoChildAddedConnection = nil -- stored, never disconnected (kept from the decompiled file)
		torsoChildAddedConnection = torsoPart.ChildAdded:Connect(function(shieldAttachment)
			-- [MODIFICATION] We remove "shield" from this list so that the Space key does nothing with the normal shield
			if shieldAttachment.ClassName == "Attachment" and (shieldAttachment.Name == "waterShield" or shieldAttachment.Name == "fireShield") then

				-- [USE SYSTEM]
				local isLMS = ReplicatedStorage:GetAttribute("LMSActive") == true
				local currentUses = 0
				local maxUses = 1 -- Default 1 use (Normal Mode)

				-- If it is LMS, increase uses according to the type
				if isLMS then
					if shieldAttachment.Name == "fireShield" then
						maxUses = 2
					elseif shieldAttachment.Name == "waterShield" then
						maxUses = 3
					end
				end

				local jumpButton = mobileButtons.getJumpButton()
				-- Initial values of the state shared by the shield handlers below. The decompiled file
				-- declares this state twice: the unused holders here and the copies inside the `do`
				-- block, which the handlers close over. Both are kept.
				local _debounce = false
				local _mobileVisibleConnection = nil
				local _mobileClickConnection = nil
				local _floorMaterialConnection = nil
				local _diedConnection = nil
				local _bubbleDestroyingConnection = nil

				-- Reference to the button's UI
				local shieldBindUI = secondaryHud.shieldBind

				do
					local debounce, mobileVisibleConnection, mobileClickConnection,
						floorMaterialConnection, diedConnection, bubbleDestroyingConnection =
						_debounce, _mobileVisibleConnection, _mobileClickConnection,
						_floorMaterialConnection, _diedConnection, _bubbleDestroyingConnection

					-- Ability activation function
					local function doShieldThing(actionName, inputState)
						if actionName == "doShieldThing" and inputState == Enum.UserInputState.Begin then
							-- Verify local debounce
							if debounce == false then
								-- Verify use limit
								if currentUses < maxUses then
									debounce = true -- Activate debounce
									currentUses = currentUses + 1

									-- Execute action (Jump/Dash/Invul)
									clientReplicationShortcuts.doShieldAction(character, shieldAttachment.Name)

									-- If all uses were spent, clean up listeners and hide the button
									if currentUses >= maxUses then
										if mobileClickConnection ~= nil then
											mobileClickConnection:Disconnect()
											mobileClickConnection = nil
										end
										if mobileVisibleConnection ~= nil then
											mobileVisibleConnection:Disconnect()
											mobileVisibleConnection = nil
										end
										shieldBindUI.Visible = false
										contextActionService:UnbindAction("doShieldThing")
									else
										-- If uses remain, deactivate debounce quickly to allow combos
										task.delay(0.2, function()
											debounce = false
										end)
									end
								end
							end
						end
					end

					-- Icon configuration according to device
					if stats:GetAttribute("currentActiveDevice") == "computer" then
						shieldBindUI.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "space")
					elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
						shieldBindUI.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonA")
					elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
						shieldBindUI.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCross")
					elseif stats:GetAttribute("currentActiveDevice") == "mobile" and jumpButton ~= nil then
						mobileVisibleConnection = jumpButton:GetPropertyChangedSignal("Visible"):Connect(function()
							if jumpButton.Visible == false then
								jumpButton.Visible = true
							end
						end)
					end

					-- [INITIAL LOGIC: AIR]
					-- If we are already in the air and have uses when the shield is received
					if humanoid.FloorMaterial == Enum.Material.Air and currentUses < maxUses then
						if stats:GetAttribute("currentActiveDevice") ~= "mobile" then
							shieldBindUI.Visible = true
						end

						if jumpButton ~= nil then
							jumpButton.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
							task.delay(0.1, function()
								mobileClickConnection = jumpButton.MouseButton1Click:Connect(function()
									if humanoid.FloorMaterial == Enum.Material.Air then
										doShieldThing("doShieldThing", Enum.UserInputState.Begin)
									end
								end)
							end)
						end
						contextActionService:BindActionAtPriority("doShieldThing", doShieldThing, false, 2001, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
					end

					-- [STATE CHANGE LISTENER (GROUND/AIR)]
					floorMaterialConnection = humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
						if humanoid.FloorMaterial == Enum.Material.Air then
							-- We enter the air: Enable if uses remain
							if currentUses < maxUses then
								if debounce == false then -- If there is no active debounce
									if stats:GetAttribute("currentActiveDevice") ~= "mobile" then
										shieldBindUI.Visible = true
									end
									if jumpButton ~= nil then
										jumpButton.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
										task.delay(0.1, function()
											if mobileClickConnection then mobileClickConnection:Disconnect() end
											mobileClickConnection = jumpButton.MouseButton1Click:Connect(function()
												if humanoid.FloorMaterial == Enum.Material.Air then
													doShieldThing("doShieldThing", Enum.UserInputState.Begin)
												end
											end)
										end)
									end
									contextActionService:BindActionAtPriority("doShieldThing", doShieldThing, false, 2001, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
								end
							end
						else
							-- We touch the ground: Hide the button temporarily (does not spend uses)
							shieldBindUI.Visible = false
							if jumpButton ~= nil then
								jumpButton.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
								if mobileClickConnection ~= nil then
									mobileClickConnection:Disconnect()
									mobileClickConnection = nil
								end
							end
							contextActionService:UnbindAction("doShieldThing")
						end
					end)

					-- Cleanup on death
					diedConnection = humanoid.Died:Connect(function()
						contextActionService:UnbindAction("doShieldThing")
					end)

					-- Cleanup when the shield is destroyed
					bubbleDestroyingConnection = shieldAttachment.bubble.Destroying:Connect(function()
						bubbleDestroyingConnection:Disconnect()
						bubbleDestroyingConnection = nil
						if mobileVisibleConnection ~= nil then
							mobileVisibleConnection:Disconnect()
							mobileVisibleConnection = nil
						end
						if mobileClickConnection ~= nil then
							mobileClickConnection:Disconnect()
							mobileClickConnection = nil
						end
						floorMaterialConnection:Disconnect()
						floorMaterialConnection = nil
						diedConnection:Disconnect()
						diedConnection = nil
						doShieldThing = nil
						contextActionService:UnbindAction("doShieldThing")
						shieldBindUI.Visible = false
					end)
				end
			end
		end)
	end

	-- Logic injection (If already morphed or when morphed)
	if collectionService:HasTag(character, "morphed") then
		local torsoPart = character:WaitForChild("torso"):WaitForChild("torso")
		initializeShieldListeners(torsoPart)
	else
		local morphConn = nil
		morphConn = collectionService:GetInstanceAddedSignal("morphed"):Connect(function(morphedCharacter)
			if morphedCharacter == character then
				morphConn:Disconnect()
				morphConn = nil
				local torsoPart = character:WaitForChild("torso"):WaitForChild("torso")
				initializeShieldListeners(torsoPart)
			end
		end)
	end
end

function module.setMapMechanics(_, currentCamera, stats, displayPlayers, character, humanoid, humanoidRootPart, debris, collectionService, runService, tweenService, soundEffects, drowning, actionsRemote, localStorage, healthbarsHud, cameras, abilitiesHud, screenEffects, _, regularSoundEffects, _, unreliableReplicationRemote, clientReplicationShortcuts)
	local torso = nil
	local collision = nil
	local head = nil
	local face = nil
	local nose = nil
	local drowningTimer = drowning.timer
	local healthbarsList = healthbarsHud.list
	local regularSoundEffectsFolder = soundEffects:WaitForChild("regularSoundEffects")
	local drowningTimerPosition = drowningTimer.Position
	local drowningBackgroundInfo = TweenInfo.new(9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	-- never used (kept from the decompiled file)
	local unusedShortFadeInfo = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local drowningBackgroundTween = tweenService:Create(drowning.background, drowningBackgroundInfo, {
		ImageTransparency = 0
	}) -- created but never played (kept from the decompiled file)
	local waterAddedConnection = nil
	local collapsingAddedConnection = nil
	local pinballAddedConnection = nil
	local buzzsawAddedConnection = nil
	local blackoutAddedConnection = nil
	local fuseBoxAddedConnection = nil
	local cameraControlAddedConnection = nil
	local laserDoorPartAddedConnection = nil
	local _unusedFlag1 = false -- the three "_unusedFlag" locals are never read (kept from the decompiled file)
	local oxygen = 100
	local waterHandlersActive = false
	local _unusedFlag2 = false
	local _unusedFlag3 = false
	if collectionService:HasTag(character, "morphed") then
		collision = character:WaitForChild("torso"):WaitForChild("collision")
		local headFolder = character:FindFirstChild("head")
		local nosePart = nil

		if headFolder then
			-- Try the new hierarchy (head > head > nose) or the classic one (head > face > nose)
			local headSubFolder = headFolder:FindFirstChild("head")
			local faceFolder = headFolder:FindFirstChild("face")
			if headSubFolder then
				nosePart = headSubFolder:FindFirstChild("nose")
			elseif faceFolder then
				nosePart = faceFolder:FindFirstChild("nose")
			end

			-- If it is still not found (as plan C), we look for it recursively
			if not nosePart then
				nosePart = headFolder:FindFirstChild("nose", true)
			end
		end

		-- Final fallback: if there is no nose, we use the head (Head) or the sub-head
		nose = nosePart or character:FindFirstChild("Head") or (headFolder and headFolder:FindFirstChild("head"))
		if nose then
			nose.CanQuery = true
		end
	else
		-- The decompiled file declares this connection twice: an unused holder and the copy
		-- inside the block, which the callback closes over. Both are kept.
		local _morphedAddedConnection = nil
		do
			local morphedAddedConnection = _morphedAddedConnection
			morphedAddedConnection = collectionService:GetInstanceAddedSignal("morphed"):Connect(function(morphedCharacter)
				if morphedCharacter == character then
					morphedAddedConnection:Disconnect()
					morphedAddedConnection = nil
					torso = character:WaitForChild("torso")
					collision = torso:WaitForChild("collision")
					head = character:WaitForChild("head")
					face = head:WaitForChild("face")
					nose = face:WaitForChild("nose")
					nose.CanQuery = true
				end
			end)
		end
	end
	waterAddedConnection = collectionService:GetInstanceAddedSignal("water"):Connect(function(waterInstance)
		if waterHandlersActive == false then
			waterHandlersActive = true

			-- Connections
			local gameLoopConnection = nil
			local drowningSoundConnection = nil
			local waterRemoveConnection = nil

			-- State
			local isFullySubmerged = false
			local lastRippleTime = 0
			local isSplashing = false
			local isDead = false

			-- Constants
			local OXYGEN_CAPACITY = 100
			local OXYGEN_DEPLETION_RATE = 25 -- per second
			local DROWN_TIME = 5 -- seconds after oxygen runs out
			local RIPPLE_INTERVAL = 0.3
			local SPLASH_VELOCITY_THRESHOLD = 20

			oxygen = OXYGEN_CAPACITY -- Reset oxygen state

			-- Main Game Loop
			gameLoopConnection = runService.Heartbeat:Connect(function(dt)
				if not character or not humanoid or humanoid:GetState() == Enum.HumanoidStateType.Dead then
					isDead = true
					return
				end
				isDead = false

				-- 1. Update Water Status
				isFullySubmerged = nose and collectionService:HasTag(nose, "water") or false

				local anyPartInWater = false
				if isFullySubmerged then
					anyPartInWater = true
				else
					for _, part in ipairs(character:GetChildren()) do
						if part:IsA("BasePart") and collectionService:HasTag(part, "water") then
							anyPartInWater = true
							break
						end
					end
				end

				if anyPartInWater then
					if stats:GetAttribute("inPartialWater") == false then stats:SetAttribute("inPartialWater", true) end
				elseif stats:GetAttribute("inPartialWater") == true then
					stats:SetAttribute("inPartialWater", false)
				end

				-- 2. Handle Effects
				if anyPartInWater and not isDead then
					if humanoid.MoveDirection.Magnitude > 0 and not isFullySubmerged then
						unreliableReplicationRemote:FireServer("moveWater", character)
					end
					if tick() - lastRippleTime > RIPPLE_INTERVAL then
						lastRippleTime = tick()
						unreliableReplicationRemote:FireServer("waterRipple", character)
					end
					if math.abs(humanoidRootPart.AssemblyLinearVelocity.Y) > SPLASH_VELOCITY_THRESHOLD and not isSplashing then
						isSplashing = true
						unreliableReplicationRemote:FireServer("waterSplash", character, humanoidRootPart.CFrame + Vector3.new(0, 1, 0))
						task.delay(0.5, function() isSplashing = false end)
					end
				end

				-- 3. Handle Oxygen
				if isDead or collectionService:HasTag(character, "exe") then
					oxygen = OXYGEN_CAPACITY
				elseif isFullySubmerged then
					local prevOxygen = oxygen
					oxygen = math.max(0, oxygen - OXYGEN_DEPLETION_RATE * dt)
					if (prevOxygen > 75 and oxygen <= 75) or (prevOxygen > 50 and oxygen <= 50) then
						regularSoundEffectsFolder.drowningWarn:Play()
					end
				else
					oxygen = math.min(OXYGEN_CAPACITY, oxygen + OXYGEN_DEPLETION_RATE * dt * 2)
				end

				if stats:GetAttribute("inWater") ~= isFullySubmerged then
					stats:SetAttribute("inWater", isFullySubmerged)
				end

				-- 4. Update Drowning UI
				if oxygen > 0 or not isFullySubmerged or isDead then
					if drowning.Visible then
						drowning.Visible = false
						regularSoundEffectsFolder.drowning:Stop()
						drowningTimer.Position = drowningTimerPosition
						drowningTimer.TextColor3 = Color3.fromRGB(255, 255, 255)
					end
					return
				end

				drowning.Visible = true
				if not regularSoundEffectsFolder.drowning.IsPlaying then
					regularSoundEffectsFolder.drowning:Play()
				end

				local timeLeft = math.max(0, DROWN_TIME - regularSoundEffectsFolder.drowning.TimePosition)
				drowningTimer.Text = tostring(math.ceil(timeLeft))

				if timeLeft < 3 and drowningTimer.TextColor3 ~= Color3.fromRGB(255, 0, 0) then
					drowningTimer.TextColor3 = Color3.fromRGB(255, 0, 0)
				elseif timeLeft >= 3 and drowningTimer.TextColor3 ~= Color3.fromRGB(255, 255, 255) then
					drowningTimer.TextColor3 = Color3.fromRGB(255, 255, 255)
				end

				local shakeIntensity = (DROWN_TIME - timeLeft) * 0.002
				local shakeX = math.random() * shakeIntensity * 2 - shakeIntensity
				local shakeY = math.random() * shakeIntensity * 2 - shakeIntensity
				drowningTimer.Position = UDim2.new(drowningTimerPosition.X.Scale + shakeX, drowningTimerPosition.X.Offset,
					drowningTimerPosition.Y.Scale + shakeY, drowningTimerPosition.Y.Offset)
			end)

			-- Handle drowning sound end
			drowningSoundConnection = regularSoundEffectsFolder.drowning.Ended:Connect(function()
				if isFullySubmerged and oxygen == 0 and not isDead then
					actionsRemote:FireServer("drown")
					drowning.Visible = false
					regularSoundEffectsFolder.drowned:Play()
				end
			end)

			-- Handle water instance removal for cleanup
			waterRemoveConnection = collectionService:GetInstanceRemovedSignal("water"):Connect(function(removedInstance)
				if removedInstance == waterInstance then
					if waterRemoveConnection then
						waterRemoveConnection:Disconnect()
						waterRemoveConnection = nil
					end
					if gameLoopConnection then
						gameLoopConnection:Disconnect()
						gameLoopConnection = nil
					end
					if drowningSoundConnection then
						drowningSoundConnection:Disconnect()
						drowningSoundConnection = nil
					end
					waterHandlersActive = false
				end
			end)
		end
	end)
	collapsingAddedConnection = collectionService:GetInstanceAddedSignal("collapsing"):Connect(function(collapsingCharacter)
		if collapsingCharacter == character then
			screenEffects.createImage("collapsingBorder", "rbxassetid://15902674337", Color3.fromRGB(100, 0, 0), 0, 0.3, true)
			screenEffects.createStatic("collapseStatic", Color3.fromRGB(100, 0, 0), 0.2)
			screenEffects.removeStatic("collapseStatic")
			-- The decompiled file declares this connection twice: an unused holder and the copy
			-- inside the block, which the callback closes over. Both are kept.
			local _collapsingRemovedConnection = nil
			do
				local collapsingRemovedConnection = _collapsingRemovedConnection
				collapsingRemovedConnection = collectionService:GetInstanceRemovedSignal("collapsing"):Connect(function(removedInstance)
					if removedInstance == character then
						collapsingRemovedConnection:Disconnect()
						collapsingRemovedConnection = nil
						screenEffects.removeImage("collapsingBorder", false, true)
					end
				end)
			end
		end
	end)
	pinballAddedConnection = collectionService:GetInstanceAddedSignal("pinball"):Connect(function(pinball)
		local pinballHitbox = pinball:WaitForChild("hitbox")
		local outter = pinball:WaitForChild("outter")
		local inner = pinball:WaitForChild("inner")
		local pinballTouchConnection = nil -- stored, never disconnected (kept from the decompiled file)
		local localBouncing = false
		local recentlyBouncedCharacters = {}
		pinballTouchConnection = pinballHitbox.Touched:Connect(function(hitPart)
			if hitPart.Name == "collision" then
				if character:IsAncestorOf(hitPart) == true and localBouncing == false then
					localBouncing = true
					humanoidRootPart.Velocity = Vector3.new(0, 0, 0, 0)
					local lookCFrame = CFrame.lookAt(humanoidRootPart.Position, pinballHitbox.Position)
					local linearVelocity = Instance.new("LinearVelocity")
					outter.pinball:Play()
					outter.Material = Enum.Material.Neon
					inner.Material = Enum.Material.Neon
					task.delay(0.1, function()
						outter.Material = Enum.Material.SmoothPlastic
						inner.Material = Enum.Material.SmoothPlastic
					end)
					if humanoidRootPart:FindFirstChild("glideBoost") then
						humanoidRootPart.glideBoost:Destroy()
					elseif humanoidRootPart:FindFirstChild("liftBoost") then
						humanoidRootPart.liftBoost:Destroy()
					end
					linearVelocity.Name = "pinballBoost"
					linearVelocity.VectorVelocity = -lookCFrame.LookVector * 100
					linearVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
					linearVelocity.MaxForce = 20000
					linearVelocity.Parent = humanoidRootPart
					debris:AddItem(linearVelocity, 0.1)
					task.wait(0.1)
					localBouncing = false
					return
				elseif character:IsAncestorOf(hitPart) == false then
					local otherCharacter = hitPart.Parent.Parent
					if table.find(recentlyBouncedCharacters, otherCharacter) == nil then
						table.insert(recentlyBouncedCharacters, otherCharacter)
						outter.pinball:Play()
						outter.Material = Enum.Material.Neon
						inner.Material = Enum.Material.Neon
						task.delay(0.15, function()
							outter.Material = Enum.Material.SmoothPlastic
							inner.Material = Enum.Material.SmoothPlastic
						end)
						task.delay(0.1, function()
							for index, bouncedCharacter in pairs(recentlyBouncedCharacters) do
								if bouncedCharacter == otherCharacter then
									table.remove(recentlyBouncedCharacters, index)
								end
							end
						end)
					end
				end
			end
		end)
	end)
	buzzsawAddedConnection = collectionService:GetInstanceAddedSignal("buzzsaw"):Connect(function(buzzsaw)
		local buzzsawHitbox = buzzsaw:WaitForChild("hitbox")
		local buzzsawController = buzzsaw:WaitForChild("controller")
		local buzzsawRootPart = buzzsaw:WaitForChild("rootPart")
		local buzzsawOnCooldown = false
		local buzzsawAnimation = Instance.new("Animation")
		buzzsawAnimation.AnimationId = "rbxassetid://" .. 138235706935221
		buzzsawController:LoadAnimation(buzzsawAnimation):Play()
		if buzzsawRootPart then
			buzzsawRootPart:WaitForChild("idle"):Play()
		end
		local buzzsawTouchConnection = nil -- stored, never disconnected (kept from the decompiled file)
		buzzsawTouchConnection = buzzsawHitbox.Touched:Connect(function(hitPart)
			if hitPart.Name == "collision" and character:IsAncestorOf(hitPart) == true and buzzsawOnCooldown == false then
				buzzsawOnCooldown = true
				if not collectionService:HasTag(character, "iframes") and not collectionService:HasTag(character, "invincibility") then
					actionsRemote:FireServer("buzzsawHit", buzzsaw)
				end
				task.wait(1)
				buzzsawOnCooldown = false
			end
		end)
	end)
	blackoutAddedConnection = collectionService:GetInstanceAddedSignal("blackout"):Connect(function(_)
		if collectionService:HasTag(character, "in-game") then
			healthbarsList.Visible = false
			-- The decompiled file declares this connection twice: an unused holder and the copy
			-- inside the block, which the callback closes over. Both are kept.
			local _blackoutRemovedConnection = nil
			do
				local blackoutRemovedConnection = _blackoutRemovedConnection
				blackoutRemovedConnection = collectionService:GetInstanceRemovedSignal("blackout"):Connect(function(_)
					blackoutRemovedConnection:Disconnect()
					blackoutRemovedConnection = nil
					healthbarsList.Visible = true
				end)
			end
		end
	end)
	fuseBoxAddedConnection = collectionService:GetInstanceAddedSignal("fuseBox"):Connect(function(fuseBox)
		if collectionService:HasTag(character, "alive") or collectionService:HasTag(character, "downed") then
			local fuseBoxPrompt = Instance.new("ProximityPrompt")
			local fuseBoxTag = localStorage:WaitForChild("fuseBoxTag"):Clone()
			local fuseBoxRootPart = fuseBox:WaitForChild("rootPart")
			fuseBoxPrompt.KeyboardKeyCode = "R"
			fuseBoxPrompt.GamepadKeyCode = "ButtonY"
			fuseBoxPrompt.ActionText = "PULL"
			fuseBoxPrompt.ObjectText = ""
			fuseBoxPrompt.MaxActivationDistance = 7
			fuseBoxPrompt.HoldDuration = 2
			fuseBoxPrompt.Parent = fuseBoxRootPart
			fuseBoxTag.Parent = fuseBoxRootPart
			-- The decompiled file declares these two connections twice: unused holders and the
			-- copies inside the block, which the callbacks close over. Both sets are kept.
			local _promptTriggeredConnection = nil
			local _fuseBoxRemovedConnection = nil
			do
				local promptTriggeredConnection, fuseBoxRemovedConnection = _promptTriggeredConnection, _fuseBoxRemovedConnection
				promptTriggeredConnection = fuseBoxPrompt.TriggerEnded:Connect(function()
					promptTriggeredConnection:Disconnect()
					promptTriggeredConnection = nil
					actionsRemote:FireServer("leverPulled", fuseBox)
					fuseBoxPrompt.Enabled = false
					fuseBoxTag.Enabled = false
				end)
				fuseBoxRemovedConnection = collectionService:GetInstanceRemovedSignal("fuseBox"):Connect(function(removedInstance)
					if removedInstance == fuseBox then
						fuseBoxRemovedConnection:Disconnect()
						fuseBoxRemovedConnection = nil
						if promptTriggeredConnection ~= nil then
							promptTriggeredConnection:Disconnect()
							promptTriggeredConnection = nil
						end
						fuseBoxPrompt:Destroy()
						fuseBoxTag:Destroy()
					end
				end)
			end
		end
	end)
	cameraControlAddedConnection = collectionService:GetInstanceAddedSignal("cameraControl"):Connect(function(cameraControl)
		local controlParent = cameraControl.Parent
		local camerasFolder = controlParent:WaitForChild("cameras")
		local controlGrandparent = controlParent.Parent
		local doorValues = controlGrandparent:WaitForChild("doorValues")
		local laserDoors = controlGrandparent:WaitForChild("laserDoors")
		local doors = cameras.doors
		local leaveButton = cameras:WaitForChild("leave")
		local cameraList = cameras:WaitForChild("list")
		local cameraIcon = cameras:WaitForChild("icon")
		local playerIcon = cameras:WaitForChild("player")
		local cameraOne = camerasFolder:WaitForChild("1")
		local cameraPrompt = Instance.new("ProximityPrompt")
		local promptTriggeredConnection = nil
		local _unusedConnection = nil -- never assigned (kept from the decompiled file)
		local cameraControlRemovedConnection = nil
		local savedReactorZone = stats:GetAttribute("reactorZone")
		local iconBlinking = false
		local selectedCamera = nil
		cameraPrompt.KeyboardKeyCode = "R"
		cameraPrompt.GamepadKeyCode = "ButtonY"
		cameraPrompt.ActionText = "WATCH CAMERAS"
		cameraPrompt.ObjectText = ""
		cameraPrompt.MaxActivationDistance = 10
		cameraPrompt.HoldDuration = 0.5
		cameraPrompt.Parent = cameraControl
		local function addDoorTags(doorNumber)
			for _, descendant in pairs(laserDoors:GetDescendants()) do
				if descendant.Name == "hitbox" and descendant.Parent.Name == "door" .. doorNumber then
					local tag = localStorage.tag:Clone()
					tag.arrow.Visible = true
					tag.username.Text = "DOOR " .. doorNumber
					tag.Parent = descendant
				end
			end
		end
		local function removeDoorTags()
			for _, descendant in pairs(laserDoors:GetDescendants()) do
				if descendant.Name == "hitbox" and descendant:FindFirstChild("tag") then
					descendant.tag:Destroy()
				end
			end
		end
		promptTriggeredConnection = cameraPrompt.TriggerEnded:Connect(function()
			if stats:GetAttribute("isDowned") == false and stats:GetAttribute("isDead") == false then
				local healthValue = displayPlayers:WaitForChild(character.Name):WaitForChild("health")
				local healthBefore = healthValue.Value
				local visibleDoors = nil
				savedReactorZone = stats:GetAttribute("reactorZone")
				if cameraControl.Name == "control3" then
					visibleDoors = {
						1,
						2,
						6
					}
				elseif cameraControl.Name == "control2" then
					visibleDoors = {
						3,
						4,
						5
					}
				elseif cameraControl.Name == "control1" then
					visibleDoors = {
						1,
						2,
						3,
						4,
						5,
						6
					}
				end
				for _, door in pairs(doors:GetChildren()) do
					door.Visible = false
					for _, doorNumber in pairs(visibleDoors) do
						if "door" .. doorNumber == door.Name then
							door.Visible = true
							addDoorTags(doorNumber)
						end
					end
				end
				for _, doorValue in pairs(doorValues:GetChildren()) do
					local cooldownChangedConnection = nil
					local valueChangedConnection = nil
					local _visibilityConnection = nil
					local function updateDoorColor()
						if doorValue.Value == true then
							if doorValue:GetAttribute("cooldown") <= 0 then
								doors[doorValue.Name].BackgroundColor3 = Color3.fromRGB(85, 255, 0)
								doors[doorValue.Name].BorderColor3 = Color3.fromRGB(0, 85, 0)
								doors[doorValue.Name].TextColor3 = Color3.fromRGB(0, 85, 0)
								return
							else
								doors[doorValue.Name].BackgroundColor3 = Color3.fromRGB(148, 148, 148)
								doors[doorValue.Name].BorderColor3 = Color3.fromRGB(0, 0, 0)
								doors[doorValue.Name].TextColor3 = Color3.fromRGB(0, 0, 0)
								return
							end
						else
							doors[doorValue.Name].BackgroundColor3 = Color3.fromRGB(255, 0, 0)
							doors[doorValue.Name].BorderColor3 = Color3.fromRGB(85, 0, 0)
							doors[doorValue.Name].TextColor3 = Color3.fromRGB(85, 0, 0)
							return
						end
					end
					updateDoorColor()
					cooldownChangedConnection = doorValue:GetAttributeChangedSignal("cooldown"):Connect(updateDoorColor)
					valueChangedConnection = doorValue:GetPropertyChangedSignal("Value"):Connect(updateDoorColor)
					-- The Visible handler below closes over copies of three of the locals above (block
					-- kept from the decompiled file)
					do
						local valueChangedConnectionCopy, visibilityConnection, updateDoorColorCopy = valueChangedConnection, _visibilityConnection, updateDoorColor
						visibilityConnection = cameras:GetPropertyChangedSignal("Visible"):Connect(function()
							if cameras.Visible == false then
								updateDoorColorCopy = nil
								visibilityConnection:Disconnect()
								visibilityConnection = nil
								valueChangedConnectionCopy:Disconnect()
								valueChangedConnectionCopy = nil
							end
						end)
					end
				end
				for _, door in pairs(doors:GetChildren()) do
					local lockClickedConnection = nil
					local _visibilityConnection = nil
					lockClickedConnection = door.MouseButton1Click:Connect(function()
						actionsRemote:FireServer("lockDoor", door.Name)
					end)
					do
						local lockClickedConnectionCopy, visibilityConnection = lockClickedConnection, _visibilityConnection
						visibilityConnection = cameras:GetPropertyChangedSignal("Visible"):Connect(function()
							if cameras.Visible == false then
								visibilityConnection:Disconnect()
								visibilityConnection = nil
								lockClickedConnectionCopy:Disconnect()
								lockClickedConnectionCopy = nil
							end
						end)
					end
				end
				for _, listButton in pairs(cameraList:GetChildren()) do
					if listButton.ClassName == "TextButton" then
						local cameraClickedConnection = nil
						local _visibilityConnection = nil
						cameraClickedConnection = listButton.MouseButton1Click:Connect(function()
							local cameraPart = camerasFolder:WaitForChild(listButton.Name)
							currentCamera.CameraSubject = cameraPart
							currentCamera.CFrame = cameraPart.CFrame
							selectedCamera = listButton.Name
							screenEffects.createStatic("switchStatic", Color3.fromRGB(100, 150, 150), 0.65)
							screenEffects.removeStatic("switchStatic")
							for _, otherButton in pairs(cameraList:GetChildren()) do
								if otherButton.Name == selectedCamera then
									otherButton.BackgroundColor3 = Color3.fromRGB(85, 0, 0)
									otherButton.BorderColor3 = Color3.fromRGB(255, 0, 0)
									otherButton.stroke.Color = Color3.fromRGB(85, 0, 0)
									stats:SetAttribute("reactorZone", cameraPart:GetAttribute("cameraAmbience"))
								else
									otherButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
									otherButton.BorderColor3 = Color3.fromRGB(255, 255, 255)
									otherButton.stroke.Color = Color3.fromRGB(0, 0, 0)
								end
							end
							regularSoundEffects.cameraSwitch:Play()
						end)
						do
							local cameraClickedConnectionCopy, visibilityConnection = cameraClickedConnection, _visibilityConnection
							visibilityConnection = cameras:GetPropertyChangedSignal("Visible"):Connect(function()
								if cameras.Visible == false then
									visibilityConnection:Disconnect()
									visibilityConnection = nil
									cameraClickedConnectionCopy:Disconnect()
									cameraClickedConnectionCopy = nil
								end
							end)
						end
					end
				end
				screenEffects.createStatic("cameraTransitionStatic", Color3.fromRGB(100, 100, 100), 0.2)
				screenEffects.removeStatic("cameraTransitionStatic")
				if cameraControl.Name == "control1" then
					playerIcon.Position = UDim2.new(0.92, 0, 0.44, 0)
				elseif cameraControl.Name == "control2" then
					playerIcon.Position = UDim2.new(0.757, 0, 0.409, 0)
				elseif cameraControl.Name == "control3" then
					playerIcon.Position = UDim2.new(0.687, 0, 0.604, 0)
				end
				stats:SetAttribute("canMove", false)
				cameraPrompt.Enabled = false
				regularSoundEffects.cameraOpen:Play()
				screenEffects.createStatic("cameraStatic", Color3.fromRGB(255, 255, 255), 0.93)
				selectedCamera = "1"
				for _, listButton in pairs(cameraList:GetChildren()) do
					if listButton.Name == selectedCamera then
						listButton.BackgroundColor3 = Color3.fromRGB(85, 0, 0)
						listButton.BorderColor3 = Color3.fromRGB(255, 0, 0)
						listButton.stroke.Color = Color3.fromRGB(85, 0, 0)
						local cameraPart = camerasFolder:WaitForChild(listButton.Name)
						stats:SetAttribute("reactorZone", cameraPart:GetAttribute("cameraAmbience"))
					else
						listButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
						listButton.BorderColor3 = Color3.fromRGB(255, 255, 255)
						listButton.stroke.Color = Color3.fromRGB(0, 0, 0)
					end
				end
				currentCamera.CameraSubject = cameraOne
				currentCamera.CFrame = cameraOne.CFrame
				cameras.Visible = true
				abilitiesHud.Visible = false
				local _cameraVisibilityConnection = nil -- never assigned (kept from the decompiled file)
				local healthValueChangedConnection = nil
				local _jumpingConnection = nil
				local _leaveClickedConnection = nil
				local iconBlinkConnection = nil
				iconBlinkConnection = runService.RenderStepped:Connect(function()
					if iconBlinking == false then
						iconBlinking = true
						if cameraIcon.Visible == true then
							cameraIcon.Visible = false
						else
							cameraIcon.Visible = true
						end
						task.wait(1.5)
						iconBlinking = false
					end
				end)
				-- The handlers below close over copies of four of the locals above (block kept from
				-- the decompiled file)
				do
					local cameraVisibilityConnection, jumpingConnection, leaveClickedConnection, iconBlinkConnectionCopy =
						_cameraVisibilityConnection, _jumpingConnection, _leaveClickedConnection, iconBlinkConnection
					cameraVisibilityConnection = cameras:GetPropertyChangedSignal("Visible"):Connect(function()
						if cameras.Visible == false then
							stats:SetAttribute("reactorZone", savedReactorZone)
							regularSoundEffects.cameraDown:Play()
							cameraPrompt.Enabled = true
							abilitiesHud.Visible = true
							stats:SetAttribute("canMove", true)
							cameraVisibilityConnection:Disconnect()
							cameraVisibilityConnection = nil
							jumpingConnection:Disconnect()
							jumpingConnection = nil
							leaveClickedConnection:Disconnect()
							leaveClickedConnection = nil
							iconBlinkConnectionCopy:Disconnect()
							iconBlinkConnectionCopy = nil
							currentCamera.CameraSubject = humanoid
							removeDoorTags()
							screenEffects.removeStatic("cameraStatic")
						end
					end)
					healthValueChangedConnection = healthValue:GetPropertyChangedSignal("Value"):Connect(function()
						if healthValue.Value < healthBefore then
							cameras.Visible = false
						end
					end)
					jumpingConnection = humanoid.Jumping:Connect(function()
						cameras.Visible = false
					end)
					leaveClickedConnection = leaveButton.MouseButton1Click:Connect(function()
						cameras.Visible = false
					end)
				end
			end
		end)
		cameraControlRemovedConnection = collectionService:GetInstanceRemovedSignal("cameraControl"):Connect(function(removedInstance)
			if cameraControl == removedInstance then
				if cameraControlRemovedConnection ~= nil then
					cameraControlRemovedConnection:Disconnect()
					cameraControlRemovedConnection = nil
				end
				promptTriggeredConnection:Disconnect()
				promptTriggeredConnection = nil
				if _unusedConnection ~= nil then
					_unusedConnection:Disconnect()
					_unusedConnection = nil
				end
			end
		end)
	end)
	laserDoorPartAddedConnection = collectionService:GetInstanceAddedSignal("laserDoorPart"):Connect(function(laserDoorPart)
		local isChecking = false
		local waitTime = 0.05
		local renderSteppedConnection = nil
		local laserDoorRemovedConnection = nil
		renderSteppedConnection = runService.RenderStepped:Connect(function()
			if isChecking == false then
				isChecking = true
				waitTime = 0.05
				local partsInLaser = workspace:GetPartsInPart(laserDoorPart)
				for _, part in pairs(partsInLaser) do
					if part.Name == "collision" and character:IsAncestorOf(part) == true then
						local shouldKnockback = false
						local direction = laserDoorPart:FindFirstChild("direction")
						if collectionService:HasTag(character, "exe") and collectionService:HasTag(laserDoorPart, "survivorSide") then
							shouldKnockback = true
						elseif not collectionService:HasTag(character, "exe") and collectionService:HasTag(laserDoorPart, "exeSide") then
							shouldKnockback = true
						end
						if shouldKnockback == true then
							local knockbackVelocity = -humanoidRootPart.CFrame.LookVector * 60
							if direction ~= nil then
								knockbackVelocity = direction.WorldCFrame.LookVector * 60
							end
							clientReplicationShortcuts.createKnockback(knockbackVelocity, 1.1, 0.8)
							actionsRemote:FireServer("laserHit")
							waitTime = 1
						end
					end
				end
				task.wait(waitTime)
				isChecking = false
			end
		end)
		laserDoorRemovedConnection = collectionService:GetInstanceRemovedSignal("laserDoorPart"):Connect(function(removedInstance)
			if removedInstance == laserDoorPart then
				laserDoorRemovedConnection:Disconnect()
				laserDoorRemovedConnection = nil
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end
		end)
	end)
end

return module
