--[[
    TAILS · TURRET REPAIR  (client side)

    Lets Tails repair a nearby turret. abilityBasics/tails/init.luau calls turretRepair once
    the character morphs. While the character is alive a RenderStepped loop looks for the
    nearest turret within 8 studs and enables its "bindTag"; the "repairTurret" input is then
    bound (mouse button 1 / ButtonY / the temporary mobile button created through
    abilities.createAbility). Pressing it while standing still and with the arm cannon and the
    glide inactive starts the repair: the character is turned towards the turret, the bind
    prompt is shown and the repair animation plays; every press of the repair input sends
    "repairTurret" with the turret (at most once per 0.1 s), releasing it only restores the
    bind icon. The repair ends when the turret reaches 100 health, loses its "turret" tag, the
    player loses 5 health (or reaches 0), jumps or runs. Every instance tagged "turret" also
    gets a repairTag / bindTag clone whose text and colour follow its health.

    turretRepair(...) arguments (from the call in abilityBasics/tails/init.luau):
       1  mouse                 Mouse         Button1Down / Button1Up (computer)
       2  stats                 Folder        PlayerGui.stats (currentActiveDevice, isDowned, isDead)
       3  health                Instance      displayPlayers.<character>.health (its Value is watched)
       4  character             Model         the local player's character ("alive" / "exe" tags)
       5  humanoidRootPart      Part          distance to the turrets, turned towards the target
       6  humanoid              Humanoid      MoveDirection, Jumping, Running, Died
       7  contextActionService  ContextActionService (bind / unbind the repair actions)
       8  runService            RunService    RenderStepped scans
       9  tweenService          TweenService  bind icon tweens
      10  collectionService     CollectionService ("turret" tag)
      11  userInputService      UserInputService (TouchTapInWorld on mobile)
      12  localStorage          Folder        PlayerGui.localStorage (turretRadius, repairTag, bindTag)
      13  animations            table         animation tracks (repair, repairing)
      14  slots                 table         { armCannon = {...}, glide = {...} } (active attributes)
      15  abilitiesRemote       RemoteEvent   remotes.abilities (FireServer "repairTurret")
      16  secondaryHud          Folder        hud.secondaryHud (children "bind" and "hintText")
      17  dataStorage           module        client dataStorage (requestAsset "bindIcons")
      18  shortcuts             module        abilities/shortcuts (verifyTap)
      19  abilitiesScript       ModuleScript  abilities/init (createAbility)
]]
return {
	turretRepair = function(mouse, stats, health, character, humanoidRootPart, humanoid, contextActionService, runService, tweenService, collectionService, userInputService, localStorage, animations, slots, abilitiesRemote, secondaryHud, dataStorage, shortcuts, abilitiesScript)
		-- [1] = PC slot, [2] = mobile slot of the temporary ability button
		local repairSlots = require(abilitiesScript).createAbility("repairTurret", "C", "ButtonL1", "eggmanTurret", false, "empty", true)
		local bindFrame = secondaryHud:WaitForChild("bind")
		local hintText = secondaryHud:WaitForChild("hintText")
		-- [1] = Size, [2] = Position of the bind icon at rest
		local bindSizeAndPosition = {
			bindFrame.bind.Size,
			bindFrame.bind.Position
		}
		local bindTweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
		local pressTween = nil
		local turretAddedConnection = nil
		local repairPressConnection = nil
		local distanceCheckConnection = nil
		local parentChangedConnection = nil
		local deadChangedConnection = nil
		local diedConnection = nil
		local scanStarted = false
		-- [1] = the turret in range, [2] = its distance (8 = search radius)
		local nearestTurret = {
			nil,
			8
		}
		local repairing = false
		local repairBusy = false
		local scanBusy = false
		local distanceCheckBusy = false
		local lastHealthValue = health.Value
		repairSlots[1].Visible = false

		-- "repairTurret" action (mouse / ButtonY / mobile button): starts repairing the turret in range
		local function repairBind(actionName, inputState)
			if actionName == "repairTurret"
				and inputState == Enum.UserInputState.Begin
				and nearestTurret[1] ~= nil
				and repairing == false
				and collectionService:HasTag(character, "alive")
				and slots.armCannon[1]:GetAttribute("active") == false
				and slots.glide[1]:GetAttribute("active") == false
				and humanoid.MoveDirection == Vector3.new(0, 0, 0, 0) then
				repairing = true
				repairSlots[2].button.ImageColor3 = Color3.fromRGB(0, 255, 0)
				local turret = nearestTurret[1]
				local repairTag = turret:WaitForChild("repairTag")
				local turretHealth = turret:WaitForChild("settings"):WaitForChild("health")

				-- "repairThisTurret" action: every press sends one repair tick, releasing restores the bind icon
				local function repairInput(actionName, inputState)
					if actionName == "repairThisTurret" and inputState == Enum.UserInputState.Begin then
						pressTween = tweenService:Create(bindFrame.bind, bindTweenInfo, {
							Size = UDim2.new(0.456, 0, 1.476, 0),
							Position = UDim2.new(0.269, 0, -0.283, 0)
						})
						pressTween:Play()
						if repairBusy == false then
							repairBusy = true
							if turretHealth.Value < 100 then
								animations.repairing:Play(0.1, nil, 1.3)
							end
							abilitiesRemote:FireServer("repairTurret", turret)
							task.wait(0.1)
							repairBusy = false
							return
						end
					elseif actionName == "repairThisTurret" and inputState == Enum.UserInputState.End then
						pressTween = tweenService:Create(bindFrame.bind, bindTweenInfo, {
							Size = bindSizeAndPosition[1],
							Position = bindSizeAndPosition[2]
						})
						pressTween:Play()
					end
				end
				repairTag.Enabled = true
				local radiusPart = localStorage.turretRadius:Clone()
				radiusPart.CFrame = turret:GetPivot() * CFrame.Angles(-1.5707963267948966, 0, 0)
				radiusPart.Parent = turret
				-- face the turret, keeping the character's height
				local rootPartPosition = humanoidRootPart.Position
				local turretPosition = turret.PrimaryPart.Position
				humanoidRootPart.CFrame = CFrame.new(rootPartPosition, (Vector3.new(turretPosition.X, rootPartPosition.Y, turretPosition.Z)))
				local beginSlot = nil
				local endSlot = nil
				local healthChangedSlot = nil
				local turretRemovedSlot = nil
				local energyChangedSlot = nil
				local jumpingSlot = nil
				local runningSlot = nil
				animations.repair:Play(0.2, nil, 0.7)
				do
					-- the do block copies the handler and the connection slots into its own locals;
					-- the callbacks below capture the copies (the outer slots themselves are never read again)
					local repairInputHandler, beginConnection, endConnection, healthChangedConnection, turretRemovedConnection, energyChangedConnection, jumpingConnection, runningConnection = repairInput, beginSlot, endSlot, healthChangedSlot, turretRemovedSlot, energyChangedSlot, jumpingSlot, runningSlot
					-- ends the repair: disconnects everything, restores the HUD and releases the turret
					local function stopRepair()
						repairInputHandler = nil
						beginConnection:Disconnect()
						beginConnection = nil
						endConnection:Disconnect()
						endConnection = nil
						healthChangedConnection:Disconnect()
						healthChangedConnection = nil
						turretRemovedConnection:Disconnect()
						turretRemovedConnection = nil
						energyChangedConnection:Disconnect()
						energyChangedConnection = nil
						jumpingConnection:Disconnect()
						jumpingConnection = nil
						runningConnection:Disconnect()
						runningConnection = nil
						radiusPart:Destroy()
						animations.repair:Stop(0.2)
						bindFrame.Visible = false
						hintText.Visible = false
						bindFrame.bind.Size = bindSizeAndPosition[1]
						bindFrame.bind.Position = bindSizeAndPosition[2]
						repairTag.Enabled = false
						repairing = false
						nearestTurret[1] = nil
						repairSlots[2].button.ImageColor3 = Color3.fromRGB(255, 255, 255)
						contextActionService:UnbindAction("repairThisTurret")
						contextActionService:UnbindAction("removeTurret")
					end
					if stats:GetAttribute("currentActiveDevice") ~= "mobile" then
						bindFrame.Visible = true
						if stats:GetAttribute("currentActiveDevice") == "computer" then
							bindFrame.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "click")
						elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
							bindFrame.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonY")
						elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
							bindFrame.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonTriangle")
						end
						beginConnection = mouse.Button1Down:Connect(function()
							repairInputHandler("repairThisTurret", Enum.UserInputState.Begin)
						end)
						contextActionService:BindActionAtPriority("repairThisTurret", repairInputHandler, false, 2004, Enum.KeyCode.ButtonY)
					else
						hintText.Visible = true
						hintText.Text = "TAP THE SCREEN TO REPAIR"
						beginConnection = userInputService.TouchTapInWorld:Connect(function(position, processedByUI)
							if shortcuts.verifyTap(position, processedByUI) ~= nil then
								repairInputHandler("repairThisTurret", Enum.UserInputState.Begin)
							end
						end)
					end
					endConnection = mouse.Button1Up:Connect(function()
						repairInputHandler("repairThisTurret", Enum.UserInputState.End)
					end)
					healthChangedConnection = turretHealth:GetPropertyChangedSignal("Value"):Connect(function()
						if turretHealth.Value >= 100 then
							stopRepair()
							stopRepair = nil
						end
					end)
					turretRemovedConnection = collectionService:GetInstanceRemovedSignal("turret"):Connect(function(instance)
						if instance == nearestTurret[1] then
							stopRepair()
							stopRepair = nil
						end
					end)
					energyChangedConnection = health:GetPropertyChangedSignal("Value"):Connect(function()
						if lastHealthValue - health.Value >= 5 or health.Value <= 0 then
							stopRepair()
							stopRepair = nil
						end
						lastHealthValue = health.Value
					end)
					jumpingConnection = humanoid.Jumping:Connect(function()
						stopRepair()
						stopRepair = nil
					end)
					runningConnection = humanoid.Running:Connect(function()
						stopRepair()
						stopRepair = nil
					end)
				end
			end
		end

		-- every turret gets a repair tag and a bind tag that follow its health
		turretAddedConnection = collectionService:GetInstanceAddedSignal("turret"):Connect(function(turret)
			local turretHealth = turret:WaitForChild("settings"):WaitForChild("health")
			-- health minus 10 (never below 0): 0 colours the tag red, 100 green
			local clampedHealth = turretHealth.Value - 10
			local repairTag = localStorage:WaitForChild("repairTag"):Clone()
			local bindTag = localStorage:WaitForChild("bindTag"):Clone()
			local healthChangedConnection = nil
			local removedConnection = nil
			repairTag.Parent = turret
			bindTag.Parent = turret
			healthChangedConnection = turretHealth:GetPropertyChangedSignal("Value"):Connect(function()
				clampedHealth = turretHealth.Value - 10
				if clampedHealth < 0 then
					clampedHealth = 0
				end
				repairTag.text.TextColor3 = Color3.fromRGB(255 - clampedHealth * 2.55, clampedHealth * 2.55, 0)
				repairTag.text.Text = turretHealth.Value .. "%"
			end)
			removedConnection = collectionService:GetInstanceRemovedSignal("turret"):Connect(function(removedTurret)
				if removedTurret == turret then
					removedConnection:Disconnect()
					removedConnection = nil
					healthChangedConnection:Disconnect()
					healthChangedConnection = nil
					bindTag:Destroy()
					repairTag:Destroy()
				end
			end)
			-- the nearest-turret scan runs once for the whole ability
			if #collectionService:GetTagged("turret") > 0 and scanStarted == false then
				scanStarted = true
				local scanConnectionSlot = nil
				do
					-- the do block copies the slot into its own local; the callback below captures the copy
					local scanConnection = scanConnectionSlot
					scanConnection = runService.RenderStepped:Connect(function()
						if scanBusy == false and repairing == false and nearestTurret[1] == nil then
							if collectionService:HasTag(character, "alive") then
								scanBusy = true
								nearestTurret[2] = 8
								for _, candidate in pairs(collectionService:GetTagged("turret")) do
									local base = candidate:WaitForChild("base")
									local distance = (humanoidRootPart.Position - base.Position).Magnitude
									if distance < nearestTurret[2] then
										nearestTurret[1] = candidate
										nearestTurret[2] = distance
									end
								end
								if nearestTurret[1] ~= nil and distanceCheckConnection == nil then
									if stats:GetAttribute("currentActiveDevice") == "computer" then
										nearestTurret[1].bindTag.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "click")
										nearestTurret[1].bindTag.bind.Rotation = 0
									elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
										nearestTurret[1].bindTag.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonY")
										nearestTurret[1].bindTag.bind.Rotation = 0
									elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
										nearestTurret[1].bindTag.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonTriangle")
										nearestTurret[1].bindTag.bind.Rotation = 0
									elseif stats:GetAttribute("currentActiveDevice") == "mobile" then
										nearestTurret[1].bindTag.bind.Image = "rbxassetid://" .. 4987471241
										nearestTurret[1].bindTag.bind.Rotation = 180
									end
									nearestTurret[1].bindTag.Enabled = true
									if stats:GetAttribute("currentActiveDevice") == "mobile" then
										repairSlots[1].Visible = true
									end
									contextActionService:BindActionAtPriority("repairTurret", repairBind, false, 2003, Enum.KeyCode.ButtonY)
									if stats:GetAttribute("currentActiveDevice") == "computer" then
										repairPressConnection = mouse.Button1Down:Connect(function()
											repairBind("repairTurret", Enum.UserInputState.Begin)
										end)
									elseif stats:GetAttribute("currentActiveDevice") == "mobile" then
										repairPressConnection = repairSlots[2].button.MouseButton1Click:Connect(function()
											repairBind("repairTurret", Enum.UserInputState.Begin)
										end)
									end
									local targetLostSlot = false
									do
										-- the do block copies the flag into its own local; the callback below captures the copy
										local targetLost = targetLostSlot
										parentChangedConnection = nearestTurret[1]:GetPropertyChangedSignal("Parent"):Connect(function()
											targetLost = true
										end)
										-- drops the prompt when the turret is gone, too far, another one is closer,
										-- the player is downed / dead or turned into an EXE
										distanceCheckConnection = runService.RenderStepped:Connect(function()
											if distanceCheckBusy == false then
												distanceCheckBusy = true
												if nearestTurret[1] ~= nil then
													local base = nearestTurret[1]:FindFirstChild("base")
													if base ~= nil then
														local distance = (humanoidRootPart.Position - base.Position).Magnitude
														if distance > 8 then
															targetLost = true
														elseif stats:GetAttribute("isDowned") == true then
															targetLost = true
														elseif stats:GetAttribute("isDead") == true then
															targetLost = true
														elseif collectionService:HasTag(character, "exe") then
															targetLost = true
														end
														if targetLost == false then
															for _, otherTurret in pairs(collectionService:GetTagged("turret")) do
																if otherTurret ~= nearestTurret[1] then
																	local otherBase = otherTurret:WaitForChild("base")
																	if (humanoidRootPart.Position - otherBase.Position).Magnitude < distance then
																		targetLost = true
																	end
																end
															end
														end
													else
														targetLost = true
													end
												else
													targetLost = true
												end
												if targetLost == true then
													distanceCheckConnection:Disconnect()
													distanceCheckConnection = nil
													parentChangedConnection:Disconnect()
													parentChangedConnection = nil
													if repairPressConnection ~= nil then
														repairPressConnection:Disconnect()
														repairPressConnection = nil
													end
													repairSlots[1].Visible = false
													if nearestTurret[1] ~= nil then
														local targetBindTag = nearestTurret[1]:FindFirstChild("bindTag")
														if targetBindTag ~= nil then
															targetBindTag.Enabled = false
														end
													end
													nearestTurret[1] = nil
												end
												task.wait(0.05)
												distanceCheckBusy = false
											end
										end)
									end
								end
								task.wait(0.05)
								scanBusy = false
								return
							elseif collectionService:HasTag(character, "dead") then
								scanConnection:Disconnect()
								scanConnection = nil
							end
						end
					end)
				end
			end
		end)
		deadChangedConnection = stats:GetAttributeChangedSignal("isDead"):Connect(function()
			if stats:GetAttribute("isDead") == true then
				deadChangedConnection:Disconnect()
				deadChangedConnection = nil
				turretAddedConnection:Disconnect()
				turretAddedConnection = nil
				contextActionService:UnbindAction("repairTurret")
				contextActionService:UnbindAction("repairThisTurret")
				contextActionService:UnbindAction("removeTurret")
			end
		end)
		diedConnection = humanoid.Died:Connect(function()
			contextActionService:UnbindAction("repairTurret")
			contextActionService:UnbindAction("repairThisTurret")
		end)
	end
}
