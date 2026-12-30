--[[
    CONTINUE SCREEN  (client side)

    The "continue?" screen shown when the local survivor dies: the hands / static / parallax
    simulation of the EXE approaching, a 25 second countdown and the Space / ButtonA (or
    mobile tap) "continued" action, which fires remotes.infect "Restore". When the timer
    runs out the screen shatters (remotes.infect "Shatter") and the player moves to the
    spectate HUD; players that may not continue skip straight to spectating.
    init.client.luau calls setContinueScreenStuff once at startup.

    setContinueScreenStuff(...) arguments (from init.client.luau):
      character            Model         the local player's character (its tag picks the survivor rig)
      humanoid             Humanoid      character.Humanoid (Died unbinds "continued")
      continueHud          Instance      hud.continue (screen.static / introStatic / parallax / button / timer ...)
      mainSoundsCurrent    Sound         SoundService.mainSounds.current (its TimePosition drives the light pulses)
      contextActionService ContextActionService (BindActionAtPriority / UnbindAction "continued")
      collectionService    CollectionService ("kolossos" / "tailsdoll" / "exe" tags)
      runService           RunService    RenderStepped / Stepped
      tweenService         TweenService
      stats                Folder        PlayerGui.stats (attributes: isDead / currentActiveDevice)
      infectRemote         RemoteEvent   remotes.infect (FireServer "Restore" / "Shatter")
      animatorScript       ModuleScript  script.animator (its shortcuts module: setDefaultOffset)
      spectateHud          Instance      hud.spectate (shown instead of the continue screen)
      gameOverSetting      BoolValue     settingsDisplay.gameOver (the screen only runs while the game is not over)
      regularSoundEffects  Folder        soundEffects.regularSoundEffects (death / countdown sounds)
      continueDummy        Folder        ReplicatedStorage.dummies.continue (rigs cloned into the simulation)
      dataStorage          module        client dataStorage (requestAsset / createAnimation)
      enviromentModule     module        client enviroment (findCurrentMap / requestEnviroment / forceSoundtrack)
      _                    module        clientReplication.screenEffects (not used here)
      gamemodeSetting      Value         settingsDisplay.gamemode ("doubleTrouble" skips the continue screen)
]]
local continueScreen = {}

function continueScreen.setContinueScreenStuff(character, humanoid, continueHud, mainSoundsCurrent, contextActionService, collectionService, runService, tweenService, stats, infectRemote, animatorScript, spectateHud, gameOverSetting, regularSoundEffects, continueDummy, dataStorage, enviromentModule, _, gamemodeSetting)
	local animatorShortcuts = require(animatorScript.shortcuts)
	local screen = continueHud:WaitForChild("screen")
	local staticImage = screen.static
	local introStatic = screen.introStatic
	local parallax = screen.parallax
	local button = screen.button
	local continueText = button.text
	local timerLabel = screen.timer
	local title = screen.title
	local hands = screen.hands
	local timerPosition = timerLabel.Position
	local deathVolumeTweenInfo = TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false)
	local parallaxTweenInfo = TweenInfo.new(15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local handsTweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local lightColorTweenInfo = TweenInfo.new(0.7, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local introFadeTweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	local transitionTweenInfo = TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	local introFadeOutTween = tweenService:Create(introStatic, introFadeTweenInfo, {
		BackgroundTransparency = 1,
		ImageTransparency = 1
	})
	local rightHandRotationTween = nil
	local leftHandRotationTween = nil
	local rightHandMoveTween = tweenService:Create(hands.rightPos, parallaxTweenInfo, {
		Position = UDim2.new(0.6, 0, 0.226, 0)
	})
	local leftHandMoveTween = tweenService:Create(hands.leftPos, parallaxTweenInfo, {
		Position = UDim2.new(0.15, 0, 0.192, 0)
	})
	local deathVolumeTween = tweenService:Create(regularSoundEffects.death, deathVolumeTweenInfo, {
		Volume = 4
	})
	local parallaxLoopTween = tweenService:Create(parallax, parallaxTweenInfo, {
		Position = UDim2.new(-1, 0, 0, 0)
	})
	local countdownBusy = false
	local shakeStepBusy = false
	local shakeIntensity = 10
	local lastFlashTime = 0
	local timeLeft = 25
	local staticFrameIndex = 1
	local introStaticIndex = 1
	local handsAnimationBusy = false
	local buttonTextBlinkBusy = false
	local lightPulseBusy = false
	local gameOverChangedConnection = nil
	local isDeadChangedConnection = nil
	local diedConnection = nil
	local staticFrameIds = {
		4388380516,
		4388381112,
		4388381606,
		4388382104,
		4388382493,
		4388382958,
		4388383410,
		4388383891
	}
	local introStaticFrames = {
		{
			236543215,
			0
		},
		{
			236543215,
			180
		},
		{
			236777652,
			0
		},
		{
			236777652,
			180
		}
	}
	local lightPulseTimes = {
		1.1,
		1.2,
		2.5,
		2.6,
		3.6,
		3.7,
		4.8,
		4.9,
		6,
		6.1,
		6.6,
		6.7,
		7.2,
		7.3,
		7.8,
		7.9,
		8.4,
		8.5,
		9,
		9.1,
		9.6,
		9.7
	}

	function continueScreen.skipToSpectate()
		if gameOverSetting.Value == false and gamemodeSetting.Value ~= "doubleTrouble" then
			regularSoundEffects.death.Volume = 0.5
			deathVolumeTween:Play()
			regularSoundEffects.death:Play()
			task.delay(4, function()
				if gameOverSetting.Value == false then
					regularSoundEffects.death:Stop()
					local currentMapName = enviromentModule.findCurrentMap()
					enviromentModule.requestEnviroment(currentMapName, "bypass")
					task.delay(2, function()
						spectateHud.Visible = true
						continueHud.Visible = false
					end)
				end
			end)
		else
			if gamemodeSetting.Value == "doubleTrouble" then
				task.delay(3, function()
					spectateHud.Visible = true
				end)
			end
		end
	end

	function continueScreen.callContinueScreen()
		timeLeft = 25
		countdownBusy = false
		shakeStepBusy = false
		shakeIntensity = 10
		lastFlashTime = 0

		if gameOverSetting.Value == false and gamemodeSetting.Value ~= "doubleTrouble" then
			regularSoundEffects.death.Volume = 0.5
			deathVolumeTween:Play()
			regularSoundEffects.death:Play()
			task.delay(4, function()
				if gameOverSetting.Value == false then
					continueHud.Visible = true
					regularSoundEffects.death:Stop()
					task.delay(5, function()
						if gameOverSetting.Value == false then
							screen.Visible = true
							task.delay(1.3, function()
								introFadeOutTween:Play()
							end)
							if stats:GetAttribute("currentActiveDevice") == "mobile" then
								continueText.Text = "TAP TO CONTINUE"
							elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
								continueText.Text = "PRESS BUTTON A TO CONTINUE"
							elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
								continueText.Text = "PRESS CROSS BUTTON TO CONTINUE"
							elseif stats:GetAttribute("currentActiveDevice") == "computer" then
								continueText.Text = "PRESS SPACE TO CONTINUE"
							end
							enviromentModule.forceSoundtrack("continue")
							local survivorName = nil
							local exeName = "sonicexe"
							local characterNames = dataStorage.requestAsset("characters", "names")
							for _, name in pairs(characterNames) do
								if collectionService:HasTag(character, name) then
									survivorName = name
								end
							end
							if #collectionService:GetTagged("kolossos") > 0 then
								exeName = "kolossos"
							elseif #collectionService:GetTagged("tailsdoll") > 0 then
								exeName = "tailsdoll"
							end
							local survivorRig = continueDummy[survivorName .. "exe"]:Clone()
							local exeRig = continueDummy[exeName]:Clone()
							local survivorController = survivorRig:WaitForChild("controller")
							local exeController = exeRig:WaitForChild("controller")
							survivorRig.Parent = screen.player.simulation
							exeRig.Parent = screen.exe.simulation
							local survivorIdleAnimation = dataStorage.createAnimation(dataStorage.requestAsset("animations", survivorName, "idle", 1), survivorController)
							local exeIdleAnimation = dataStorage.createAnimation(dataStorage.requestAsset("animations", exeName, "idle", 1), exeController)
							survivorIdleAnimation:Play()
							exeIdleAnimation:Play()
							local lightPulseConnectionSlot = nil
							local textBlinkConnectionSlot = nil
							local parallaxLoopConnectionSlot = nil
							local timerShakeConnectionSlot = nil
							local handsAnimationConnectionSlot = nil
							local gameOverValueChangedConnectionSlot = nil
							local continueButtonConnectionSlot = nil
							local countdownConnectionSlot = nil
							local visibilityChangedConnectionSlot = nil
							do
								-- the do block copies the slots into its own locals, which the callbacks below capture
								local lightPulseConnection, textBlinkConnection, parallaxLoopConnection, timerShakeConnection, handsAnimationConnection, gameOverValueChangedConnection, continueButtonConnection, countdownConnection, visibilityChangedConnection =
									lightPulseConnectionSlot, textBlinkConnectionSlot, parallaxLoopConnectionSlot, timerShakeConnectionSlot, handsAnimationConnectionSlot,
									gameOverValueChangedConnectionSlot, continueButtonConnectionSlot, countdownConnectionSlot, visibilityChangedConnectionSlot
								-- stays an assignment: the callback sets itself to nil once the player continued
								continueScreen.continued = function(actionName, inputState)
									if actionName == "continued" and inputState == Enum.UserInputState.Begin then
										contextActionService:UnbindAction("continued")
										continueScreen.continued = nil
										continueButtonConnection:Disconnect()
										continueButtonConnection = nil
										countdownConnection:Disconnect()
										countdownConnection = nil
										textBlinkConnection:Disconnect()
										textBlinkConnection = nil
										infectRemote:FireServer("Restore") -- we send "Restore" to the server (translated from Spanish)
										continueHud.Visible = false

										-- [AMY SYNC AND EXPRESSION FIX] The instant isDead reset is not done here. Nothing is
										-- done locally: we wait for the server to finish the heart animation and send "WakeUp".
										-- (translated from Spanish)
										if not character:GetAttribute("IsAmyPrime") then
											local exeAddedConnectionSlot = nil
											do
												local exeAddedConnection = exeAddedConnectionSlot
												exeAddedConnection = collectionService:GetInstanceAddedSignal("exe"):Connect(function(instance)
													if instance == character then
														exeAddedConnection:Disconnect()
														exeAddedConnection = nil
														stats:SetAttribute("isDead", false)
														animatorShortcuts.setDefaultOffset()
													end
												end)
											end
										end
									end
								end
								contextActionService:BindActionAtPriority("continued", continueScreen.continued, false, 2002, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
								lightPulseConnection = runService.RenderStepped:Connect(function()
									if lightPulseBusy == false then
										lightPulseBusy = true
										local songTime = math.round(mainSoundsCurrent.TimePosition * 10) / 10
										for _, pulseTime in pairs(lightPulseTimes) do
											if songTime == pulseTime and songTime - lastFlashTime > 0.2 then
												lastFlashTime = songTime
												screen.player.LightColor = Color3.fromRGB(150, 90, 90)
												screen.exe.LightColor = Color3.fromRGB(150, 90, 90)
												parallax.ImageColor3 = Color3.fromRGB(45, 45, 45)
												parallax.parallax_B.ImageColor3 = Color3.fromRGB(45, 45, 45)
												local survivorLightTween = tweenService:Create(screen.player, lightColorTweenInfo, {
													LightColor = Color3.fromRGB(33, 33, 33)
												})
												local exeLightTween = tweenService:Create(screen.exe, lightColorTweenInfo, {
													LightColor = Color3.fromRGB(33, 33, 33)
												})
												local parallaxColorTween = tweenService:Create(parallax, lightColorTweenInfo, {
													ImageColor3 = Color3.fromRGB(0, 0, 0)
												})
												local parallaxBColorTween = tweenService:Create(parallax.parallax_B, lightColorTweenInfo, {
													ImageColor3 = Color3.fromRGB(0, 0, 0)
												})
												survivorLightTween:Play()
												exeLightTween:Play()
												parallaxColorTween:Play()
												parallaxBColorTween:Play()
											end
										end
										if songTime == 9.7 or songTime == 9.8 then
											screen.player.LightColor = Color3.fromRGB(150, 90, 90)
											tweenService:Create(screen.transition, transitionTweenInfo, {
												BackgroundTransparency = 0
											}):Play()
										end
										task.wait(0.1)
										lightPulseBusy = false
									end
								end)
								textBlinkConnection = runService.RenderStepped:Connect(function()
									if buttonTextBlinkBusy == false then
										buttonTextBlinkBusy = true
										if button.text.Visible == true then
											button.text.Visible = false
										else
											button.text.Visible = true
										end
										task.wait(0.5)
										buttonTextBlinkBusy = false
									end
								end)
								parallaxLoopConnection = parallaxLoopTween.Changed:Connect(function()
									if parallaxLoopTween.PlaybackState == Enum.PlaybackState.Completed then
										parallax.Position = UDim2.new(0, 0, 0, 0)
										parallaxLoopTween:Play()
									end
								end)
								handsAnimationConnection = runService.RenderStepped:Connect(function()
									if handsAnimationBusy == false then
										handsAnimationBusy = true
										if staticFrameIndex + 1 <= #staticFrameIds then
											staticFrameIndex = staticFrameIndex + 1
										else
											staticFrameIndex = 1
										end
										if introStaticIndex + 1 <= #introStaticFrames then
											introStaticIndex = introStaticIndex + 1
										else
											introStaticIndex = 1
										end
										local rightPos = hands.rightPos.Position
										local leftPos = hands.leftPos.Position
										rightHandRotationTween = tweenService:Create(hands.right, handsTweenInfo, {
											Rotation = -math.random(0, 25)
										})
										leftHandRotationTween = tweenService:Create(hands.left, handsTweenInfo, {
											Rotation = math.random(0, 25)
										})
										local rightXOffset = math.random(-17, 17) / 1000
										local leftXOffset = math.random(-17, 17) / 1000
										local rightYOffset = math.random(-15, 15) / 1000
										local leftYOffset = math.random(-15, 15) / 1000
										hands.right.Position = rightPos + UDim2.new(rightXOffset, 0, rightYOffset, 0)
										hands.left.Position = leftPos + UDim2.new(leftXOffset, 0, leftYOffset, 0)
										rightHandRotationTween:Play()
										leftHandRotationTween:Play()
										introStatic.Image = "rbxassetid://" .. introStaticFrames[introStaticIndex][1]
										introStatic.Rotation = introStaticFrames[introStaticIndex][2]
										staticImage.Image = "rbxassetid://" .. staticFrameIds[staticFrameIndex]
										task.wait(0.05)
										handsAnimationBusy = false
									end
								end)
								gameOverValueChangedConnection = gameOverSetting:GetPropertyChangedSignal("Value"):Connect(function()
									if gameOverSetting.Value == true then
										continueHud.Visible = false
									end
								end)
								continueButtonConnection = screen.button.MouseButton1Click:Connect(function()
									continueScreen.continued("continued", Enum.UserInputState.Begin)
								end)
								countdownConnection = runService.Stepped:Connect(function()
									if countdownBusy == false then
										countdownBusy = true
										timeLeft = timeLeft - 1
										if timeLeft <= 3 then
											timerLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
											title.ImageColor3 = Color3.fromRGB(255, 0, 0)
											regularSoundEffects.countdown:Play()
										else
											timerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
										end
										if timerShakeConnection == nil and timeLeft <= 6 and timeLeft > 0 then
											timerShakeConnection = runService.RenderStepped:Connect(function()
												if timeLeft <= 6 then
													local shakeX = math.random(-shakeIntensity, shakeIntensity) / 1000
													local shakeY = math.random(-shakeIntensity, shakeIntensity) / 1000
													tweenService:Create(timerLabel, handsTweenInfo, {
														Position = UDim2.new(timerPosition.X.Scale + shakeX, 0, timerPosition.Y.Scale + shakeY, 0)
													}):Play()
												end
												if shakeStepBusy == false then
													shakeStepBusy = true
													if timeLeft > 2 then
														shakeIntensity = shakeIntensity + 1
													elseif shakeIntensity > 0 then
														shakeIntensity = shakeIntensity - 1
													end
													task.wait(0.1)
													shakeStepBusy = false
												end
											end)
										end
										if timeLeft <= 0 then
											if continueButtonConnection ~= nil then
												continueButtonConnection:Disconnect()
												continueButtonConnection = nil
											end
											if textBlinkConnection ~= nil then
												textBlinkConnection:Disconnect()
												textBlinkConnection = nil
											end
											countdownConnection:Disconnect()
											countdownConnection = nil
											screen.Visible = false
											infectRemote:FireServer("Shatter") -- we send "Shatter" to the server (translated from Spanish)
											local currentMapName = enviromentModule.findCurrentMap()
											enviromentModule.requestEnviroment(currentMapName, "bypass")
											task.delay(5, function()
												spectateHud.Visible = true
												continueHud.Visible = false
											end)
										end
										screen.timer.Text = timeLeft
										task.wait(1)
										countdownBusy = false
									end
								end)
								visibilityChangedConnection = continueHud:GetPropertyChangedSignal("Visible"):Connect(function()
									if continueHud.Visible == false then
										visibilityChangedConnection:Disconnect()
										visibilityChangedConnection = nil
										gameOverValueChangedConnection:Disconnect()
										gameOverValueChangedConnection = nil
										if continueButtonConnection ~= nil then
											continueButtonConnection:Disconnect()
											continueButtonConnection = nil
										end
										if countdownConnection ~= nil then
											countdownConnection:Disconnect()
											countdownConnection = nil
										end
										if handsAnimationConnection ~= nil then
											handsAnimationConnection:Disconnect()
											handsAnimationConnection = nil
										end
										if timerShakeConnection ~= nil then
											timerShakeConnection:Disconnect()
											timerShakeConnection = nil
										end
										if lightPulseConnection ~= nil then
											lightPulseConnection:Disconnect()
											lightPulseConnection = nil
										end
										if parallaxLoopConnection ~= nil then
											parallaxLoopConnection:Disconnect()
											parallaxLoopConnection = nil
										end
										if textBlinkConnection ~= nil then
											textBlinkConnection:Disconnect()
											textBlinkConnection = nil
										end
									end
								end)
								parallax.Position = UDim2.new(0, 0, 0, 0)
								parallaxLoopTween:Play()
								rightHandMoveTween:Play()
								leftHandMoveTween:Play()
							end
						end
					end)
				end
		end)
		return
	else
		if gamemodeSetting.Value == "doubleTrouble" then
			task.delay(3, function()
				spectateHud.Visible = true
			end)
		end
		return
	end
end

	gameOverChangedConnection = gameOverSetting:GetPropertyChangedSignal("Value"):Connect(function()
		if gameOverSetting.Value == true then
			continueHud.Visible = false
			regularSoundEffects.death:Stop()
		end
	end)
	isDeadChangedConnection = stats:GetAttributeChangedSignal("isDead"):Connect(function()
		if stats:GetAttribute("isDead") == true then
			local localPlayer = game:GetService("Players").LocalPlayer
			local localCharacter = localPlayer.Character

			-- [FIX] Detect Amy Prime or Amy Spectr (translated from Spanish)
			local isPrime = localCharacter and (localCharacter:GetAttribute("IsAmyPrime") == true or localCharacter:HasTag("amyspectr"))
			local determination = localCharacter and (localCharacter:GetAttribute("DeterminationMeter") or 0)
			local isTest = localPlayer:GetAttribute("TestSoulContinue") == true

			-- [FIX] If she is Prime or Spectr, we ALWAYS call the continue screen (translated from Spanish)
			if isPrime or determination >= 100 or isTest then
				continueScreen.callContinueScreen()
			else
				continueScreen.skipToSpectate()
			end
		end
	end)
	diedConnection = humanoid.Died:Connect(function()
		contextActionService:UnbindAction("continued")
	end)

	-- [AMY SYNC AND EXPRESSION FIX]: we listen for the server saying "wake up" (soul joined to the chest).
	-- (translated from Spanish)
	local soulTestRemote = game:GetService("ReplicatedStorage"):WaitForChild("remotes"):WaitForChild("SoulContinueTest", 5)
	if soulTestRemote then
		soulTestRemote.OnClientEvent:Connect(function(action)
			if action == "WakeUp" then
				stats:SetAttribute("isDead", false)
				animatorShortcuts.setDefaultOffset()

				-- [NEW]: we cleanly request the "tired" expression on revive (translated from Spanish)
				local expressionsRemote = game:GetService("ReplicatedStorage"):WaitForChild("remotes"):FindFirstChild("expressions")
				if expressionsRemote then
					expressionsRemote:FireServer("tired")
				end
			end
		end)
	end
end

return continueScreen
