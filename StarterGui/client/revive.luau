--[[
    REVIVE MECHANIC  (client side)

    Lets a living survivor revive a downed teammate. Once the local character is tagged
    "alive", a RunService.Stepped loop looks for the nearest downed character of the same
    team within 10 studs. While a target is in range hud.revive is shown ("Revive <name>")
    and R / ButtonY (or the mobile button) fires remotes.actions "revive" with the target.
    Walking away, being grabbed, the target dying or the HUD hiding hides the frame again.
    init.client.luau calls setReviveMechanic once at startup.

    setReviveMechanic(...) arguments (from init.client.luau):
      stats                Folder        PlayerGui.stats (attributes: isDowned / isDead / currentActiveDevice)
      displayPlayers       Folder        ReplicatedStorage.displayPlayers (the local player's "grabbed" child)
      character            Model         the local player's character (tagged "alive" by the server)
      humanoidRootPart     Part          character.HumanoidRootPart (distance checks)
      tweenService         TweenService
      _                    UserInputService (not used here)
      collectionService    CollectionService ("alive" / "downed" / "team1" / "team2" tags)
      runService           RunService    Stepped
      contextActionService ContextActionService (BindActionAtPriority / UnbindAction "revive")
      reviveHud            Instance      hud.revive (message.bind, message.target, message.stains)
      actionsRemote        RemoteEvent   remotes.actions (FireServer "revive", target)
      mobileButtons        module        client mobileButtons (createMobileButton)
      dataStorage          module        client dataStorage (requestAsset for the bind icons)
]]
return {
	setReviveMechanic = function(stats, displayPlayers, character, humanoidRootPart, tweenService, _, collectionService, runService, contextActionService, reviveHud, actionsRemote, mobileButtons, dataStorage)
		local reviveTarget = nil
		local visibilityChangedConnection = nil
		local buttonClickConnection = nil
		local morphedAddedConnection = nil
		local fadeTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
		local pressTweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
		local bindSizeTween = nil
		local bindPositionTween = nil
		local stainATween = nil
		local stainBTween = nil
		local bindFadeTween = nil
		local targetTextTween = nil
		local targetStrokeTween = nil
		local mobileReviveButton = mobileButtons.createMobileButton("revive", "revive", "reviveButton", false, reviveHud, true)
		local message = reviveHud:WaitForChild("message")
		local bind = message:WaitForChild("bind")
		local target = message:WaitForChild("target")

		local function hideFrame()
			stainATween = tweenService:Create(message.stains.stainA, fadeTweenInfo, {
				ImageTransparency = 1
			})
			stainBTween = tweenService:Create(message.stains.stainB, fadeTweenInfo, {
				ImageTransparency = 1
			})
			bindFadeTween = tweenService:Create(bind, fadeTweenInfo, {
				ImageTransparency = 1
			})
			targetTextTween = tweenService:Create(target, fadeTweenInfo, {
				TextTransparency = 1
			})
			targetStrokeTween = tweenService:Create(target.stroke, fadeTweenInfo, {
				Transparency = 1
			})
			stainATween:Play()
			stainBTween:Play()
			bindFadeTween:Play()
			targetTextTween:Play()
			targetStrokeTween:Play()
			task.delay(0.2, function()
				reviveHud.Visible = false
			end)
		end

		local function reviveBindFunction(actionName, inputState)
			if inputState == Enum.UserInputState.Begin
				and actionName == "revive"
				and reviveTarget ~= nil
				and stats:GetAttribute("isDowned") == false
				and stats:GetAttribute("isDead") == false then
				bind.Size = UDim2.new(0.077, 0, 0.116, 0)
				bind.Position = UDim2.new(0.454, 0, 0.803, 0)
				bindSizeTween = tweenService:Create(bind, pressTweenInfo, {
					Size = UDim2.new(0.037, 0, 0.063, 0)
				})
				bindPositionTween = tweenService:Create(bind, pressTweenInfo, {
					Position = UDim2.new(0.474, 0, 0.829, 0)
				})
				bindSizeTween:Play()
				bindPositionTween:Play()
				actionsRemote:FireServer("revive", reviveTarget)
				reviveTarget = nil
				hideFrame()
			end
		end

		-- never called: the original source inlined it twice below (for "isDowned" and "isDead")
		local function _(attributeName)
			local attributeChangedConnection = nil
			attributeChangedConnection = stats:GetAttributeChangedSignal(attributeName):Connect(function()
				if stats:GetAttribute(attributeName) == true and reviveTarget ~= nil then
					hideFrame()
				end
			end)
		end

		local attributeChangedConnection = nil
		local attributeChangedSignal = stats:GetAttributeChangedSignal("isDowned")
		local attributeName = "isDowned"
		local downedAttributeName = attributeName
		attributeChangedConnection = attributeChangedSignal:Connect(function()
			if stats:GetAttribute(downedAttributeName) == true and reviveTarget ~= nil then
				hideFrame()
			end
		end)
		attributeChangedConnection = nil
		attributeChangedSignal = stats:GetAttributeChangedSignal("isDead")
		attributeName = "isDead"
		attributeChangedConnection = attributeChangedSignal:Connect(function()
			if stats:GetAttribute(attributeName) == true and reviveTarget ~= nil then
				hideFrame()
			end
		end)

		visibilityChangedConnection = reviveHud:GetPropertyChangedSignal("Visible"):Connect(function()
			if reviveHud.Visible == true then
				if stats:GetAttribute("currentActiveDevice") == "mobile" then
					mobileReviveButton.Visible = true
				else
					message.Visible = true
					stainATween = tweenService:Create(message.stains.stainA, fadeTweenInfo, {
						ImageTransparency = 0
					})
					stainBTween = tweenService:Create(message.stains.stainB, fadeTweenInfo, {
						ImageTransparency = 0
					})
					bindFadeTween = tweenService:Create(bind, fadeTweenInfo, {
						ImageTransparency = 0
					})
					targetTextTween = tweenService:Create(target, fadeTweenInfo, {
						TextTransparency = 0
					})
					targetStrokeTween = tweenService:Create(target.stroke, fadeTweenInfo, {
						Transparency = 0
					})
					stainATween:Play()
					stainBTween:Play()
					bindFadeTween:Play()
					targetTextTween:Play()
					targetStrokeTween:Play()
					if stats:GetAttribute("currentActiveDevice") == "computer" then
						bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "R")
					elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
						bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonY")
					elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
						bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonTriangle")
					end
				end
				buttonClickConnection = mobileReviveButton.button.MouseButton1Click:Connect(function()
					reviveBindFunction("revive", Enum.UserInputState.Begin)
				end)
				contextActionService:BindActionAtPriority("revive", reviveBindFunction, false, 2010, Enum.KeyCode.R, Enum.KeyCode.ButtonY)
				return
			else
				if buttonClickConnection ~= nil then
					buttonClickConnection:Disconnect()
					buttonClickConnection = nil
				end
				mobileReviveButton.Visible = false
				message.Visible = false
				contextActionService:UnbindAction("revive")
				return
			end
		end)

		morphedAddedConnection = collectionService:GetInstanceAddedSignal("alive"):Connect(function(instance)
			if instance == character then
				morphedAddedConnection:Disconnect()
				morphedAddedConnection = nil
				local targetSearchConnectionSlot = nil
				local targetSearchBusySlot = false
				do
					-- the do block copies both slots into its own locals; the Stepped callback below captures the busy flag
					local targetSearchConnection, targetSearchBusy = targetSearchConnectionSlot, targetSearchBusySlot
					-- never called (dead in the original; its body is the live code that follows)
					local _ = function()
						local playerDisplayFolder = displayPlayers:FindFirstChild(character.Name)
						targetSearchConnection = runService.Stepped:Connect(function()
							if targetSearchBusy == false and #collectionService:GetTagged("downed") > 0 then
								if playerDisplayFolder ~= nil and playerDisplayFolder:FindFirstChild("grabbed") then
									return
								elseif stats:GetAttribute("isDowned") == false
									and stats:GetAttribute("isDead") == false
									and reviveTarget == nil
									and collectionService:HasTag(character, "alive") then
									targetSearchBusy = true
									local nearestDistance = 10
									local localTeam = collectionService:HasTag(character, "team1") and "team1"
										or collectionService:HasTag(character, "team2") and "team2" or nil
									for _, downedPlayer in pairs(collectionService:GetTagged("downed")) do
										if downedPlayer:FindFirstChild("HumanoidRootPart") and downedPlayer ~= character then
											local downedRootPart = downedPlayer.HumanoidRootPart
											local downedTeam = collectionService:HasTag(downedPlayer, "team1") and "team1"
												or collectionService:HasTag(downedPlayer, "team2") and "team2" or nil
											if (humanoidRootPart.Position - downedRootPart.Position).Magnitude < nearestDistance and (localTeam == downedTeam or downedTeam == nil) then
												nearestDistance = (humanoidRootPart.Position - downedRootPart.Position).Magnitude
												if reviveTarget ~= downedPlayer then
													reviveTarget = downedPlayer
												end
											end
										end
									end
									if reviveTarget ~= nil then
										reviveHud.Visible = true
										message.target.Text = "Revive " .. reviveTarget.Name
										mobileReviveButton.button.message.Text = message.target.Text
										local targetRootPart = reviveTarget:WaitForChild("HumanoidRootPart")
										local distanceSlot = 0
										local distanceCheckBusySlot = false
										local aliveRemovedConnectionSlot = nil
										local downedRemovedConnectionSlot = nil
										local distanceCheckConnectionSlot = nil
										local hideConnectionSlot = nil
										aliveRemovedConnectionSlot = collectionService:GetInstanceRemovedSignal("alive"):Connect(function(removedInstance)
											if removedInstance == character then
												hideFrame()
											end
										end)
										downedRemovedConnectionSlot = collectionService:GetInstanceRemovedSignal("downed"):Connect(function(removedInstance)
											if removedInstance == reviveTarget then
												hideFrame()
											end
										end)
										do
											-- the do block copies the slots into its own locals, which the callbacks below capture
											local distance, distanceCheckBusy, aliveRemovedConnection, downedRemovedConnection, distanceCheckConnection, hideConnection =
												distanceSlot, distanceCheckBusySlot, aliveRemovedConnectionSlot, downedRemovedConnectionSlot, distanceCheckConnectionSlot, hideConnectionSlot
											distanceCheckConnection = runService.Stepped:Connect(function()
												if distanceCheckBusy == false then
													distanceCheckBusy = true
													distance = math.floor((humanoidRootPart.Position - targetRootPart.Position).Magnitude)
													if distance > 10 or playerDisplayFolder ~= nil and playerDisplayFolder:FindFirstChild("grabbed") then
														hideFrame()
													else
														for _, otherDowned in pairs(collectionService:GetTagged("downed")) do
															if otherDowned ~= reviveTarget and otherDowned ~= character and otherDowned:FindFirstChild("HumanoidRootPart") then
																local otherDownedRootPart = otherDowned.HumanoidRootPart
																local otherDownedTeam = collectionService:HasTag(otherDowned, "team1") and "team1"
																	or collectionService:HasTag(otherDowned, "team2") and "team2" or nil
																if (humanoidRootPart.Position - otherDownedRootPart.Position).Magnitude < distance and (localTeam == otherDownedTeam or otherDownedTeam == nil) then
																	hideFrame()
																end
															end
														end
													end
													task.wait(0.2)
													distanceCheckBusy = false
												end
											end)
											hideConnection = reviveHud:GetPropertyChangedSignal("Visible"):Connect(function()
												if reviveHud.Visible == false then
													hideConnection:Disconnect()
													hideConnection = nil
													aliveRemovedConnection:Disconnect()
													aliveRemovedConnection = nil
													downedRemovedConnection:Disconnect()
													downedRemovedConnection = nil
													distanceCheckConnection:Disconnect()
													distanceCheckConnection = nil
													reviveTarget = nil
												end
											end)
										end
									end
									task.wait(0.2)
									targetSearchBusy = false
								end
							end
						end)
					end
					local playerDisplayFolder = displayPlayers:FindFirstChild(character.Name)
					targetSearchConnection = runService.Stepped:Connect(function()
						if targetSearchBusy == false and #collectionService:GetTagged("downed") > 0 then
							if playerDisplayFolder ~= nil and playerDisplayFolder:FindFirstChild("grabbed") then
								return
							elseif stats:GetAttribute("isDowned") == false
								and stats:GetAttribute("isDead") == false
								and reviveTarget == nil
								and collectionService:HasTag(character, "alive") then
								targetSearchBusy = true
								local nearestDistance = 10
								local localTeam = collectionService:HasTag(character, "team1") and "team1"
									or collectionService:HasTag(character, "team2") and "team2" or nil
								for _, downedPlayer in pairs(collectionService:GetTagged("downed")) do
									if downedPlayer:FindFirstChild("HumanoidRootPart") and downedPlayer ~= character then
										local downedRootPart = downedPlayer.HumanoidRootPart
										local downedTeam = collectionService:HasTag(downedPlayer, "team1") and "team1"
											or collectionService:HasTag(downedPlayer, "team2") and "team2" or nil
										if (humanoidRootPart.Position - downedRootPart.Position).Magnitude < nearestDistance and (localTeam == downedTeam or downedTeam == nil) then
											nearestDistance = (humanoidRootPart.Position - downedRootPart.Position).Magnitude
											if reviveTarget ~= downedPlayer then
												reviveTarget = downedPlayer
											end
										end
									end
								end
								if reviveTarget ~= nil then
									reviveHud.Visible = true
									message.target.Text = "Revive " .. reviveTarget.Name
									mobileReviveButton.button.message.Text = message.target.Text
									local targetRootPart = reviveTarget:WaitForChild("HumanoidRootPart")
									local distanceSlot = 0
									local distanceCheckBusySlot = false
									local aliveRemovedConnectionSlot = nil
									local downedRemovedConnectionSlot = nil
									local distanceCheckConnectionSlot = nil
									local hideConnectionSlot = nil
									aliveRemovedConnectionSlot = collectionService:GetInstanceRemovedSignal("alive"):Connect(function(removedInstance)
										if removedInstance == character then
											hideFrame()
										end
									end)
									downedRemovedConnectionSlot = collectionService:GetInstanceRemovedSignal("downed"):Connect(function(removedInstance)
										if removedInstance == reviveTarget then
											hideFrame()
										end
									end)
									do
										-- the do block copies the slots into its own locals, which the callbacks below capture
										local distance, distanceCheckBusy, aliveRemovedConnection, downedRemovedConnection, distanceCheckConnection, hideConnection =
											distanceSlot, distanceCheckBusySlot, aliveRemovedConnectionSlot, downedRemovedConnectionSlot, distanceCheckConnectionSlot, hideConnectionSlot
										distanceCheckConnection = runService.Stepped:Connect(function()
											if distanceCheckBusy == false then
												distanceCheckBusy = true
												distance = math.floor((humanoidRootPart.Position - targetRootPart.Position).Magnitude)
												if distance > 10 or playerDisplayFolder ~= nil and playerDisplayFolder:FindFirstChild("grabbed") then
													hideFrame()
												else
													for _, otherDowned in pairs(collectionService:GetTagged("downed")) do
														if otherDowned ~= reviveTarget and otherDowned ~= character and otherDowned:FindFirstChild("HumanoidRootPart") then
															local otherDownedRootPart = otherDowned.HumanoidRootPart
															local otherDownedTeam = collectionService:HasTag(otherDowned, "team1") and "team1"
																or collectionService:HasTag(otherDowned, "team2") and "team2" or nil
															if (humanoidRootPart.Position - otherDownedRootPart.Position).Magnitude < distance and (localTeam == otherDownedTeam or otherDownedTeam == nil) then
																hideFrame()
															end
														end
													end
												end
												task.wait(0.2)
												distanceCheckBusy = false
											end
										end)
										hideConnection = reviveHud:GetPropertyChangedSignal("Visible"):Connect(function()
											if reviveHud.Visible == false then
												hideConnection:Disconnect()
												hideConnection = nil
												aliveRemovedConnection:Disconnect()
												aliveRemovedConnection = nil
												downedRemovedConnection:Disconnect()
												downedRemovedConnection = nil
												distanceCheckConnection:Disconnect()
												distanceCheckConnection = nil
												reviveTarget = nil
											end
										end)
									end
								end
								task.wait(0.2)
								targetSearchBusy = false
							end
						end
					end)
				end
			end
		end)
	end
}
