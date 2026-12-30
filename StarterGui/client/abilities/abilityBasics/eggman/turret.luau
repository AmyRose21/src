--[[
    EGGMAN · TURRET  (client side)

    Wires Eggman's turret ability. "turret" places a turret in front of the player
    (ground check, minimum distance to the other turrets, "turretPlaced" animation
    whose "placed" marker fires the remote). Every model tagged "turret" gets a red
    highlight and a repair tag that follow its health, and the slot text shows how
    many turrets can still be placed. The turret closest to the player (within 8 studs)
    becomes the repair target: its bind tag is shown and "repairTurret" is bound; while
    a repair runs the player repairs with the left mouse button / by tapping and removes
    the turret with Q, B or the mobile REMOVE button. Set up once by eggman/init.luau
    (setTurret).

    setTurret(...) arguments (from the real call site in eggman/init.luau):
      mouse                Mouse          the local player's mouse (Button1Down / Button1Up while repairing)
      character            Model          the local player's character ("alive" / "dead" / "exe" tags)
      abilitiesRemote      RemoteEvent    remotes.abilities (FireServer "turret" / "removeTurret" / "repairTurret")
      abilitiesScript      ModuleScript   the abilities module (createAbility builds the repair slots)
      cooldowns            Folder         displayPlayers.<player>.cooldowns (local cooldown values)
      health               Value object   displayPlayers.<player>.health, the local player's health (5+ damage ends a repair)
      stats                Folder         PlayerGui.stats (canMove / canJump, currentActiveDevice, isDead, isDowned)
      animations           table          the kit's animation tracks (turretPlaced, repair, repairing)
      humanoid             Humanoid       character.Humanoid (FloorMaterial, MoveDirection, Jumping, Running, Died)
      humanoidRootPart     Part           character.HumanoidRootPart (placement ray origin, distance checks)
      runService           RunService     (RenderStepped loops)
      userInputService     UserInputService (TouchTapInWorld)
      tweenService         TweenService   (bind pop tween)
      contextActionService ContextActionService (BindActionAtPriority / UnbindAction)
      collectionService    CollectionService ("turret", "morphed", "water" tags)
      shortcuts            module         abilities/shortcuts (checkForCooldowns, verifyTap)
      slots                table          { turret, jetpack, zapper } = { regularSlot, mobileSlot }
      secondaryHud         Folder         hud.secondaryHud (actionText, bind, hintText)
      dataStorage          module         client dataStorage (requestAsset "bindIcons")
      mobileButtons        module         client mobileButtons (createMobileButton)
      localStorage         Folder         PlayerGui.localStorage (turretRadius, repairTag, bindTag templates)
]]
local turret = {}

function turret.setTurret(mouse, character, abilitiesRemote, abilitiesScript, cooldowns, health, stats, animations, humanoid, humanoidRootPart, runService, userInputService, tweenService, contextActionService, collectionService, shortcuts, slots, secondaryHud, dataStorage, mobileButtons, localStorage)
	local repairSlots = require(abilitiesScript).createAbility("repairTurret", "C", "ButtonL1", "eggmanTurret", false, "empty", true)
	local removeButton = mobileButtons.createMobileButton("removeTurret", "eggmanTurret", "button3", false, nil, true)
	local nearestTurretLoopStarted = false
	-- 8 minus the turrets that exist at setup; the turret added / removed handlers below
	-- subtract the live count from this value again (kept as in the original)
	local freeTurretSlots = 8 - #collectionService:GetTagged("turret")
	-- [1] = the turret to repair (nil while none is selected), [2] = its distance (8 = none in range)
	local repairTarget = {
		nil,
		8
	}
	local repairActive = false
	local repairBusy = false
	local nearestScanBusy = false
	local targetCheckBusy = false
	local lastCheckedHealth = health.Value
	local removeButtonConnection = nil
	local turretAddedConnection = nil
	local repairInputConnection = nil
	local targetWatchConnection = nil
	local targetParentConnection = nil
	local diedAttributeConnection = nil
	local diedConnection = nil
	local actionText = secondaryHud:WaitForChild("actionText")
	local bind = secondaryHud:WaitForChild("bind")
	local hintText = secondaryHud:WaitForChild("hintText")
	local originalBindLayout = {
		bind.bind.Size,
		bind.bind.Position
	}
	local bindTweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local bindTween = nil
	slots.turret[1].abilityText.Text = freeTurretSlots
	removeButton.button.message.Text = "REMOVE"
	function turret.turret(inputState)
		-- Begin only: on the ground, jetpack idle, outside the cooldown, under the cap of 8
		-- turrets and while no turret is being placed
		if inputState == Enum.UserInputState.Begin and humanoid.FloorMaterial ~= Enum.Material.Air and slots.jetpack[1]:GetAttribute("active") == false and shortcuts.checkForCooldowns(cooldowns, "eggmanTurretCooldown") == false and #collectionService:GetTagged("turret") < 8 and not animations.turretPlaced.IsPlaying then
			turret.callTurret()
		end
	end
	function turret.callTurret()
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		local excludeInstances = {}
		for _, instance in ipairs(collectionService:GetTagged("morphed")) do
			table.insert(excludeInstances, instance)
		end
		for _, instance in ipairs(collectionService:GetTagged("water")) do
			table.insert(excludeInstances, instance)
		end
		for _, instance in ipairs(collectionService:GetTagged("turret")) do
			table.insert(excludeInstances, instance)
		end
		raycastParams.FilterDescendantsInstances = excludeInstances
		-- nothing may block the 5 studs in front of the player
		if workspace:Raycast(humanoidRootPart.Position, humanoidRootPart.CFrame.LookVector * 5, raycastParams) == nil then
			local groundRaycast = workspace:Raycast(humanoidRootPart.Position + humanoidRootPart.CFrame.LookVector * 1.025, Vector3.new(0, -10, 0), raycastParams)
			if groundRaycast ~= nil then
				local canPlace = true
				local placementPosition = groundRaycast.Position
				local minDistance = 8
				for _, existingTurret in ipairs(collectionService:GetTagged("turret")) do
					if (existingTurret:GetPivot().Position - placementPosition).Magnitude < minDistance then
						canPlace = false
						break
					end
				end
				if canPlace then
					stats:SetAttribute("canMove", false)
					stats:SetAttribute("canJump", false)
					local placedConnection = nil
					local stoppedConnection = nil
					placedConnection = animations.turretPlaced:GetMarkerReachedSignal("placed"):Connect(function()
						abilitiesRemote:FireServer("turret", groundRaycast.Position)
					end)
					stoppedConnection = animations.turretPlaced.Stopped:Connect(function()
						stoppedConnection:Disconnect()
						stoppedConnection = nil
						placedConnection:Disconnect()
						placedConnection = nil
						stats:SetAttribute("canMove", true)
						stats:SetAttribute("canJump", true)
					end)
					-- [REWORK 4] In LMS the turret is planted much faster (translated from the Spanish original)
					local isLMS = game:GetService("ReplicatedStorage"):GetAttribute("LMSActive") == true
					animations.turretPlaced:Play(0.2, nil, isLMS and 1.8 or 1.2)
					return
				end
			end
		end
	end
	local function removeTurretHandler(actionName, inputState)
		if actionName == "removeTurret" and inputState == Enum.UserInputState.Begin then
			abilitiesRemote:FireServer("removeTurret", repairTarget[1])
		end
	end
	function turret.cancelTurret()
	end
	-- removes the highlight, repair tag and click detector of every turret and unbinds the remove action
	local function clearTurretRepairMarkers()
		contextActionService:UnbindAction("removeTurret")
		for _, taggedTurret in pairs(collectionService:GetTagged("turret")) do
			if taggedTurret:FindFirstChildOfClass("Highlight") then
				taggedTurret:FindFirstChildOfClass("Highlight"):Destroy()
			end
			if taggedTurret:FindFirstChild("repairTag") then
				taggedTurret.repairTag:Destroy()
			end
			if taggedTurret.base:FindFirstChild("ClickDetector") then
				taggedTurret.base.ClickDetector:Destroy()
			end
		end
	end
	repairSlots[1].Visible = false
	-- "repairTurret" action handler: starts the repair of the selected turret
	local function repairTurretHandler(actionName, inputState)
		if actionName == "repairTurret" and inputState == Enum.UserInputState.Begin and repairTarget[1] ~= nil and repairActive == false and collectionService:HasTag(character, "alive") and slots.jetpack[1]:GetAttribute("active") == false and slots.zapper[1]:GetAttribute("active") == false and humanoid.MoveDirection == Vector3.new(0, 0, 0, 0) then
			contextActionService:BindActionAtPriority("removeTurret", removeTurretHandler, false, 2002, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
			repairActive = true
			slots.turret[1]:SetAttribute("active", true)
			repairSlots[1].Visible = false
			local repairedTurret = repairTarget[1]
			local repairedTurretHealth = repairedTurret:WaitForChild("settings"):WaitForChild("health")
			local function repairThisTurretHandlerRegister(actionName, inputState)
				if actionName == "repairThisTurret" and inputState == Enum.UserInputState.Begin then
					bindTween = tweenService:Create(bind.bind, bindTweenInfo, {
						Size = UDim2.new(0.456, 0, 1.476, 0),
						Position = UDim2.new(0.269, 0, -0.283, 0)
					})
					bindTween:Play()
					-- one repair request per 0.1 s
					if repairBusy == false then
						repairBusy = true
						if repairedTurretHealth.Value < 100 then
							animations.repairing:Play(0.1, nil, 1.3)
						end
						abilitiesRemote:FireServer("repairTurret", repairedTurret)
						task.wait(0.1)
						repairBusy = false
						return
					end
				elseif actionName == "repairThisTurret" and inputState == Enum.UserInputState.End then
					bindTween = tweenService:Create(bind.bind, bindTweenInfo, {
						Size = originalBindLayout[1],
						Position = originalBindLayout[2]
					})
					bindTween:Play()
				end
			end
			local radiusClone = localStorage.turretRadius:Clone()
			radiusClone.CFrame = repairedTurret:GetPivot() * CFrame.Angles(-1.5707963267948966, 0, 0)
			radiusClone.Parent = repairedTurret
			local rootPosition = humanoidRootPart.Position
			local turretPosition = repairedTurret.PrimaryPart.Position
			humanoidRootPart.CFrame = CFrame.new(rootPosition, (Vector3.new(turretPosition.X, rootPosition.Y, turretPosition.Z)))
			local repairButtonConnectionRegister = nil
			local buttonUpConnectionRegister = nil
			local healthChangedConnectionRegister = nil
			local turretRemovedConnectionRegister = nil
			local playerHealthChangedConnectionRegister = nil
			local jumpingConnectionRegister = nil
			local runningConnectionRegister = nil
			animations.repair:Play(0.2, nil, 0.7)
			do
				-- the decompiler split every variable the callbacks below close over into an outer
				-- register and an inner copy; both halves are kept
				local repairThisTurretHandler, repairButtonConnection, buttonUpConnection, healthChangedConnection, turretRemovedConnection, playerHealthChangedConnection, jumpingConnection, runningConnection = repairThisTurretHandlerRegister, repairButtonConnectionRegister, buttonUpConnectionRegister, healthChangedConnectionRegister, turretRemovedConnectionRegister, playerHealthChangedConnectionRegister, jumpingConnectionRegister, runningConnectionRegister
				local function stopRepairing()
					repairThisTurretHandler = nil
					repairButtonConnection:Disconnect()
					repairButtonConnection = nil
					buttonUpConnection:Disconnect()
					buttonUpConnection = nil
					healthChangedConnection:Disconnect()
					healthChangedConnection = nil
					turretRemovedConnection:Disconnect()
					turretRemovedConnection = nil
					playerHealthChangedConnection:Disconnect()
					playerHealthChangedConnection = nil
					jumpingConnection:Disconnect()
					jumpingConnection = nil
					runningConnection:Disconnect()
					runningConnection = nil
					if removeButtonConnection ~= nil then
						removeButtonConnection:Disconnect()
						removeButtonConnection = nil
					end
					radiusClone:Destroy()
					removeButton.Visible = false
					animations.repair:Stop(0.2)
					bind.Visible = false
					actionText.Visible = false
					hintText.Visible = false
					bind.bind.Size = originalBindLayout[1]
					bind.bind.Position = originalBindLayout[2]
					if stats:GetAttribute("currentActiveDevice") == "mobile" and repairTarget[1] ~= nil and repairTarget[1].Parent ~= nil then
						repairSlots[1].Visible = true
					end
					repairActive = false
					repairTarget[1] = nil
					slots.turret[1]:SetAttribute("active", false)
					contextActionService:UnbindAction("repairThisTurret")
					contextActionService:UnbindAction("removeTurret")
				end
				if stats:GetAttribute("currentActiveDevice") ~= "mobile" then
					bind.Visible = true
					actionText.Visible = true
					actionText.Text = "REMOVE TURRET"
					if stats:GetAttribute("currentActiveDevice") == "computer" then
						bind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "click")
						actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "Q")
					elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
						bind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonY")
						actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonB")
					elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
						bind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonTriangle")
						actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCircle")
					end
					repairButtonConnection = mouse.Button1Down:Connect(function()
						repairThisTurretHandler("repairThisTurret", Enum.UserInputState.Begin)
					end)
					contextActionService:BindActionAtPriority("repairThisTurret", repairThisTurretHandler, false, 2004, Enum.KeyCode.ButtonY)
				else
					hintText.Visible = true
					hintText.Text = "TAP THE SCREEN TO REPAIR"
					removeButton.Visible = true
					removeButtonConnection = removeButton.button.MouseButton1Click:Connect(function()
						-- the comparison is constant in the original (always true)
						if Enum.UserInputState.Begin == Enum.UserInputState.Begin then
							abilitiesRemote:FireServer("removeTurret", repairTarget[1])
						end
					end)
					repairButtonConnection = userInputService.TouchTapInWorld:Connect(function(tapPosition, gameProcessed)
						if shortcuts.verifyTap(tapPosition, gameProcessed) ~= nil then
							repairThisTurretHandler("repairThisTurret", Enum.UserInputState.Begin)
						end
					end)
				end
				buttonUpConnection = mouse.Button1Up:Connect(function()
					repairThisTurretHandler("repairThisTurret", Enum.UserInputState.End)
				end)
				healthChangedConnection = repairedTurretHealth:GetPropertyChangedSignal("Value"):Connect(function()
					if repairedTurretHealth.Value >= 100 then
						stopRepairing()
						stopRepairing = nil
					end
				end)
				turretRemovedConnection = collectionService:GetInstanceRemovedSignal("turret"):Connect(function(removedTurret)
					if removedTurret == repairTarget[1] then
						stopRepairing()
						stopRepairing = nil
					end
				end)
				-- taking 5 or more damage (or dying) also ends the repair
				playerHealthChangedConnection = health:GetPropertyChangedSignal("Value"):Connect(function()
					if lastCheckedHealth - health.Value >= 5 or health.Value <= 0 then
						stopRepairing()
						stopRepairing = nil
					end
					lastCheckedHealth = health.Value
				end)
				jumpingConnection = humanoid.Jumping:Connect(function()
					stopRepairing()
					stopRepairing = nil
				end)
				runningConnection = humanoid.Running:Connect(function()
					stopRepairing()
					stopRepairing = nil
				end)
			end
		end
	end
	turretAddedConnection = collectionService:GetInstanceAddedSignal("turret"):Connect(function(placedTurret)
		local placedTurretHealth = placedTurret:WaitForChild("settings"):WaitForChild("health")
		-- the turret's health above the 10-point minimum (0..90): 0 tints highlight and tag red,
		-- 90 (full health) green
		local healthAboveMinimum = placedTurretHealth.Value - 10
		local repairTag = localStorage:WaitForChild("repairTag"):Clone()
		local bindTag = localStorage:WaitForChild("bindTag"):Clone()
		local highlight = Instance.new("Highlight")
		local placedHealthChangedConnection = nil
		local placedRemovedConnection = nil
		repairTag.Parent = placedTurret
		bindTag.Parent = placedTurret
		highlight.Name = "highlight"
		highlight.Enabled = true
		highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
		highlight.FillTransparency = 1
		highlight.Parent = placedTurret
		slots.turret[1].abilityText.Text = freeTurretSlots - #collectionService:GetTagged("turret")
		placedHealthChangedConnection = placedTurretHealth:GetPropertyChangedSignal("Value"):Connect(function()
			healthAboveMinimum = placedTurretHealth.Value - 10
			if healthAboveMinimum < 0 then
				healthAboveMinimum = 0
			end
			highlight.OutlineColor = Color3.fromRGB(255 - healthAboveMinimum * 2.55, healthAboveMinimum * 2.55, 0)
			repairTag.text.TextColor3 = highlight.OutlineColor
			if placedTurretHealth.Value < 100 then
				repairTag.Enabled = true
				repairTag.text.Text = placedTurretHealth.Value .. "%"
				return
			else
				repairTag.Enabled = false
				return
			end
		end)
		placedRemovedConnection = collectionService:GetInstanceRemovedSignal("turret"):Connect(function(removedTurret)
			if removedTurret == placedTurret then
				placedRemovedConnection:Disconnect()
				placedRemovedConnection = nil
				placedHealthChangedConnection:Disconnect()
				placedHealthChangedConnection = nil
				bindTag:Destroy()
				repairTag:Destroy()
				slots.turret[1].abilityText.Text = freeTurretSlots - #collectionService:GetTagged("turret")
			end
		end)
		if #collectionService:GetTagged("turret") > 0 and nearestTurretLoopStarted == false then
			nearestTurretLoopStarted = true
			local nearestTurretLoopRegister = nil
			do
				-- same split as above: outer register + the copy the RenderStepped callback closes over
				local nearestTurretLoop = nearestTurretLoopRegister
				nearestTurretLoop = runService.RenderStepped:Connect(function()
					if nearestScanBusy == false and repairActive == false and repairTarget[1] == nil then
						if collectionService:HasTag(character, "alive") then
							nearestScanBusy = true
							repairTarget[2] = 8
							for _, candidate in pairs(collectionService:GetTagged("turret")) do
								local candidateBase = candidate:WaitForChild("base")
								local candidateDistance = (humanoidRootPart.Position - candidateBase.Position).Magnitude
								if candidateDistance < repairTarget[2] then
									repairTarget[1] = candidate
									repairTarget[2] = candidateDistance
								end
							end
							if repairTarget[1] ~= nil and targetWatchConnection == nil then
								if stats:GetAttribute("currentActiveDevice") == "computer" then
									repairTarget[1].bindTag.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "click")
									repairTarget[1].bindTag.bind.Rotation = 0
								elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
									repairTarget[1].bindTag.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonY")
									repairTarget[1].bindTag.bind.Rotation = 0
								elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
									repairTarget[1].bindTag.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonTriangle")
									repairTarget[1].bindTag.bind.Rotation = 0
								elseif stats:GetAttribute("currentActiveDevice") == "mobile" then
									repairTarget[1].bindTag.bind.Image = "rbxassetid://" .. 4987471241
									repairTarget[1].bindTag.bind.Rotation = 180
								end
								repairTarget[1].bindTag.Enabled = true
								if stats:GetAttribute("currentActiveDevice") == "mobile" then
									repairSlots[1].Visible = true
								end
								contextActionService:BindActionAtPriority("repairTurret", repairTurretHandler, false, 2003, Enum.KeyCode.ButtonY)
								if stats:GetAttribute("currentActiveDevice") == "computer" then
									repairInputConnection = mouse.Button1Down:Connect(function()
										repairTurretHandler("repairTurret", Enum.UserInputState.Begin)
									end)
								elseif stats:GetAttribute("currentActiveDevice") == "mobile" then
									repairInputConnection = repairSlots[2].button.MouseButton1Click:Connect(function()
										repairTurretHandler("repairTurret", Enum.UserInputState.Begin)
									end)
								end
								local targetInvalidatedRegister = false
								do
									local targetInvalidated = targetInvalidatedRegister
									targetParentConnection = repairTarget[1]:GetPropertyChangedSignal("Parent"):Connect(function()
										targetInvalidated = true
									end)
									-- drops the repair target when the turret is reparented, too far away,
									-- the player is downed / dead / an "exe", or another turret is closer
									targetWatchConnection = runService.RenderStepped:Connect(function()
										if targetCheckBusy == false then
											targetCheckBusy = true
											if repairTarget[1] ~= nil then
												local targetBase = repairTarget[1]:FindFirstChild("base")
												if targetBase ~= nil then
													local targetDistance = (humanoidRootPart.Position - targetBase.Position).Magnitude
													if targetDistance > 8 then
														targetInvalidated = true
													elseif stats:GetAttribute("isDowned") == true then
														targetInvalidated = true
													elseif stats:GetAttribute("isDead") == true then
														targetInvalidated = true
													elseif collectionService:HasTag(character, "exe") then
														targetInvalidated = true
													end
													if targetInvalidated == false then
														for _, otherTurret in pairs(collectionService:GetTagged("turret")) do
															if otherTurret ~= repairTarget[1] then
																local otherBase = otherTurret:WaitForChild("base")
																if (humanoidRootPart.Position - otherBase.Position).Magnitude < targetDistance then
																	targetInvalidated = true
																end
															end
														end
													end
												else
													targetInvalidated = true
												end
											else
												targetInvalidated = true
											end
											if targetInvalidated == true then
												targetWatchConnection:Disconnect()
												targetWatchConnection = nil
												targetParentConnection:Disconnect()
												targetParentConnection = nil
												if repairInputConnection ~= nil then
													repairInputConnection:Disconnect()
													repairInputConnection = nil
												end
												repairSlots[1].Visible = false
												if repairTarget[1] ~= nil then
													local targetBindTag = repairTarget[1]:FindFirstChild("bindTag")
													if targetBindTag ~= nil then
														targetBindTag.Enabled = false
													end
												end
												repairTarget[1] = nil
											end
											task.wait(0.05)
											targetCheckBusy = false
										end
									end)
								end
							end
							task.wait(0.05)
							nearestScanBusy = false
							return
						elseif collectionService:HasTag(character, "dead") then
							nearestTurretLoop:Disconnect()
							nearestTurretLoop = nil
						end
					end
				end)
			end
		end
	end)
	diedAttributeConnection = stats:GetAttributeChangedSignal("isDead"):Connect(function()
		if stats:GetAttribute("isDead") == true then
			diedAttributeConnection:Disconnect()
			diedAttributeConnection = nil
			turretAddedConnection:Disconnect()
			turretAddedConnection = nil
			clearTurretRepairMarkers()
			contextActionService:UnbindAction("repairTurret")
			contextActionService:UnbindAction("repairThisTurret")
			contextActionService:UnbindAction("removeTurret")
		end
	end)
	diedConnection = humanoid.Died:Connect(function()
		clearTurretRepairMarkers()
		contextActionService:UnbindAction("repairTurret")
		contextActionService:UnbindAction("repairThisTurret")
		contextActionService:UnbindAction("removeTurret")
	end)
end
return turret
