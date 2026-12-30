--[[
    TEXTS  (client side)

    Keeps the HUD texts of hud.message and hud.timer in sync with the round: the message
    value, the in-game timer with its rotating tick and its shake during the last seconds,
    the red exit / pink dull ring highlight of the timer (texts/shortcuts), the objective
    text (texts/objectives) and the horror / hallucination texts on the clock.
    init.client.luau calls setTexts once at startup.

    setTexts(...) arguments (from init.client.luau):
      gamemode            Value         settingsDisplay.gamemode (only re-passed to texts/objectives)
      stats               Folder        PlayerGui.stats (attribute "reactorZone")
      currentMap          Model         workspace.game.currentMap (only re-passed to texts/objectives)
      character           Model         the local player's character ("hallucinating" / "in-game" tag checks)
      runService          RunService    RenderStepped
      collectionService   CollectionService ("exit" / "dullRing" / "hallucinating" / "HorrorLMS" tags)
      tweenService        TweenService
      message             GuiObject     hud.message (its Text mirrors settingsDisplay.message.Value)
      timer               Instance      hud.timer (icon, tick, objective, counter, background, ...)
      settingsDisplay     Folder        ReplicatedStorage.settingsDisplay (message / ingameTimer values)
      selectionHud        GuiObject     hud.selection (the message is hidden while it is visible)
      regularSoundEffects Folder        soundEffects.regularSoundEffects (tick / countdown sounds)
]]
return {
	setTexts = function(gamemode, stats, currentMap, character, runService, collectionService, tweenService, message, timer, settingsDisplay, selectionHud, regularSoundEffects)
		local messageValue = settingsDisplay:WaitForChild("message")
		local ingameTimer = settingsDisplay:WaitForChild("ingameTimer")
		local timerIcon = timer.icon
		local tick = timerIcon.tick
		local objective = timer.objective
		local objectiveSecondary = objective.secondary
		local counter = timer.counter
		local counterShadow = counter.shadow
		local shortcuts = require(script.shortcuts)
		local objectives = require(script.objectives)
		local exitAddedConnection = nil
		local dullRingAddedConnection = nil
		local messageChangedConnection = nil
		local ingameTimerChangedConnection = nil
		local selectionVisibilityConnection = nil
		local timerShakeConnection = nil
		local timerShakeTween = nil
		local hallucinatingAddedConnection = nil
		local objectiveTextChangedConnection = nil
		local tickTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out, 0, false, 0)
		local timerSkipTweenInfo = TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
		local exitTimerTweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, math.huge, true, 0)
		local timerShakeTweenInfo = TweenInfo.new(0.03, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)

		local exitTimerActive = false
		local lastIngameTimerValue = ingameTimer.Value
		local shakeBusy = false
		local tickStep = 1
		local tickTween = nil
		local counterPosition = counter.Position

		-- [HORROR TEXT GLITCH INJECTION] (translated from Spanish)
		local isFearObjectiveActive = false
		game:GetService("RunService").RenderStepped:Connect(function()
			-- [SPECTATOR FIX] Detect whether the player spectates or plays (translated from Spanish)
			local cam = workspace.CurrentCamera
			local viewChar = cam and cam.CameraSubject and cam.CameraSubject:IsA("Humanoid") and cam.CameraSubject.Parent or game.Players.LocalPlayer.Character

			-- GLITCH TEXT LOGIC (the FearHUD logic was moved to AmyPrimeVisuals to avoid conflicts) (translated from Spanish)
			if viewChar and collectionService:HasTag(viewChar, "HorrorLMS") then
				isFearObjectiveActive = true
				local glyphs = "∆∇ΩΨ¥$£%*+!?☠☠Ẋ̵̧X̶̼̑@̶̹̊"
				local randomGlitch1 = glyphs:sub(math.random(1,#glyphs), math.random(1,#glyphs))
				local randomGlitch2 = glyphs:sub(math.random(1,#glyphs), math.random(1,#glyphs))

				if math.random() > 0.65 then
					local curseWords = { "RENDICIÓN", "TODOS MURIERON", "CÚLPO A AMY", "ERROR CATASTRÓFICO", "SUICÍDIO APROX", "CORRE CORRE" }
					objective.Text = " " .. randomGlitch1 .. " " .. curseWords[math.random(1, #curseWords)] .. " " .. randomGlitch2
				else
					objective.Text = "SURV" .. randomGlitch1 .. " VE UNT" .. randomGlitch2 .. " THE TRAP CLO S" .. randomGlitch1 .. " S!"
				end

				objective.TextColor3 = Color3.fromRGB(math.random(150, 255), 0, 0)
				if objective:FindFirstChild("secondary") then objective.secondary.TextColor3 = Color3.fromRGB(math.random(100,200), 0, 0) end
			elseif isFearObjectiveActive then
				isFearObjectiveActive = false
				objective.TextColor3 = Color3.fromRGB(255, 255, 255)
				if objective:FindFirstChild("secondary") then objective.secondary.TextColor3 = Color3.fromRGB(0,0,0) end
			end
		end)

		local timerTweens = {
			exitTimerTween = tweenService:Create(counter.shadow, exitTimerTweenInfo, {
				TextColor3 = Color3.fromRGB(255, 0, 0)
			}),
			exitTimerIconTween = tweenService:Create(timerIcon.shadow, exitTimerTweenInfo, {
				ImageColor3 = Color3.fromRGB(255, 0, 0)
			}),
			exitTimericonTweenB = tweenService:Create(timerIcon.tick.shadow, exitTimerTweenInfo, {
				ImageColor3 = Color3.fromRGB(255, 0, 0)
			}),
			dullRingTimerTween = tweenService:Create(counter.shadow, exitTimerTweenInfo, {
				TextColor3 = Color3.fromRGB(255, 0, 191)
			}),
			dullRingTimerIconTween = tweenService:Create(timerIcon.shadow, exitTimerTweenInfo, {
				ImageColor3 = Color3.fromRGB(255, 0, 191)
			}),
			dullTimericonTweenB = tweenService:Create(timerIcon.tick.shadow, exitTimerTweenInfo, {
				ImageColor3 = Color3.fromRGB(255, 0, 191)
			}),
			timerSkipTween = tweenService:Create(counterShadow, timerSkipTweenInfo, {
				TextColor3 = Color3.fromRGB(255, 255, 255)
			})
		}
		shortcuts.setShortcuts(counter, counterPosition, counterShadow, timerIcon, timerTweens)
		objectives.setObjectives(objective, collectionService, character, currentMap, gamemode)
		exitAddedConnection = collectionService:GetInstanceAddedSignal("exit"):Connect(function(addedInstance)
			if exitTimerActive == false then
				exitTimerActive = true
				shortcuts.resetTimer()
				timerTweens.exitTimerTween:Play()
				timerTweens.exitTimerIconTween:Play()
				timerTweens.exitTimericonTweenB:Play()
				local exitRemovedConnectionSlot = nil
				do
					-- the do block copies the slot into its own local, which the callback below captures
					local exitRemovedConnection = exitRemovedConnectionSlot
					exitRemovedConnection = collectionService:GetInstanceRemovedSignal("exit"):Connect(function(removedInstance)
						if addedInstance == removedInstance then
							exitRemovedConnection:Disconnect()
							exitRemovedConnection = nil
							exitTimerActive = false
							shortcuts.resetTimer()
						end
					end)
				end
			end
		end)
		dullRingAddedConnection = collectionService:GetInstanceAddedSignal("dullRing"):Connect(function(addedInstance)
			timerTweens.dullRingTimerTween:Play()
			timerTweens.dullRingTimerIconTween:Play()
			timerTweens.dullTimericonTweenB:Play()
			local reactorZoneChangedConnection = nil
			local dullRingRemovedConnection = nil
			reactorZoneChangedConnection = stats:GetAttributeChangedSignal("reactorZone"):Connect(function()
				if #collectionService:GetTagged("exit") <= 0 then
					if stats:GetAttribute("reactorZone") == "not perfect stage 2" then
						shortcuts.resetTimer()
						return
					else
						timerTweens.dullRingTimerTween:Play()
						timerTweens.dullRingTimerIconTween:Play()
						timerTweens.dullTimericonTweenB:Play()
					end
				end
			end)
			dullRingRemovedConnection = collectionService:GetInstanceRemovedSignal("dullRing"):Connect(function(removedInstance)
				if addedInstance == removedInstance then
					dullRingRemovedConnection:Disconnect()
					dullRingRemovedConnection = nil
					reactorZoneChangedConnection:Disconnect()
					reactorZoneChangedConnection = nil
					exitTimerActive = false
					shortcuts.resetTimer()
				end
			end)
		end)
		messageChangedConnection = messageValue:GetPropertyChangedSignal("Value"):Connect(function()
			message.Text = messageValue.Value
			if tonumber(string.split(messageValue.Value, "in")[2]) ~= nil then
				regularSoundEffects.tick:Play()
			end
		end)
		ingameTimerChangedConnection = ingameTimer:GetPropertyChangedSignal("Value"):Connect(function()
			if exitTimerActive == false and lastIngameTimerValue - ingameTimer.Value >= 15 then
				counterShadow.TextColor3 = Color3.fromRGB(255, 0, 0)
				timerTweens.timerSkipTween:Play()
			end

			if not collectionService:HasTag(character, "hallucinating") then
				-- HIGH CONDITION TO PSYCHIC COMPUTATIONS AND CLOCK GHOST TRAUMAS!!! (translated from Spanish)
				-- [SPECTATOR FIX] Mirror it on the clock (translated from Spanish)
				local cam = workspace.CurrentCamera
				local targetMyCharacterVerify = cam and cam.CameraSubject and cam.CameraSubject:IsA("Humanoid") and cam.CameraSubject.Parent or game.Players.LocalPlayer.Character

				if targetMyCharacterVerify and collectionService:HasTag(targetMyCharacterVerify, "HorrorLMS") then
					local hallucinationClockTexts = {
						"YA ESTAS MUERTA", "SIN ESCAPE", "EL TE DESPEDAZARÁ",
						"TE ATRAPARÁ...", "RINDETE AMY", "NO TIENES ESPERANZA",
						"TODO ES TU CULPA", "LOS DEJASTE MORIR"
					}
					-- Changes statically from time to time, simulated! (translated from Spanish)
					counter.Text = hallucinationClockTexts[math.random(1, #hallucinationClockTexts)]
					counterShadow.TextColor3 = Color3.fromRGB(255, 0, 0)
				else
					counter.Text = ingameTimer.Value
				end

				counterShadow.Text = counter.Text
				if tickStep < 8 then
					tickStep = tickStep + 1
				else
					tickStep = 0
				end
			end
			if tick.Rotation == 360 then
				tick.Rotation = 0
				tickStep = 1
			end
			tickTween = tweenService:Create(tick, tickTweenInfo, {
				Rotation = tickStep * 45
			})
			tickTween:Play()
			if ingameTimer.Value <= 10 then
				regularSoundEffects.countdown:Play()
				if timerShakeConnection == nil then
					timerShakeConnection = runService.RenderStepped:Connect(function()
						if shakeBusy == false then
							shakeBusy = true
							local shakeX = math.random(-30, 30) / 1000
							local shakeY = math.random(-10, 10) / 1000
							local shakeOffsetX = 0 + shakeX * (11 - ingameTimer.Value) / 10
							local shakeOffsetY = 0 + shakeY * (11 - ingameTimer.Value) / 10
							local shakePosition = UDim2.new(counterPosition.X.Scale + shakeOffsetX, 0, counterPosition.Y.Scale + shakeOffsetY, 0)
							timerShakeTween = tweenService:Create(counter, timerShakeTweenInfo, {
								Position = shakePosition
							})
							timerShakeTween:Play()
							task.wait(0.03)
							shakeBusy = false
						end
					end)
				end
			elseif timerShakeConnection ~= nil then
				timerShakeConnection:Disconnect()
				timerShakeConnection = nil
				if timerShakeTween ~= nil then
					timerShakeTween:Cancel()
					timerShakeTween = nil
				end
				counter.Position = counterPosition
			end
			lastIngameTimerValue = ingameTimer.Value
		end)
		selectionVisibilityConnection = selectionHud:GetPropertyChangedSignal("Visible"):Connect(function()
			if selectionHud.Visible == true then
				message.Visible = false
				return
			else
				if selectionHud.Visible == false and not collectionService:HasTag(character, "in-game") then
					message.Visible = true
				end
				return
			end
		end)
		hallucinatingAddedConnection = collectionService:GetInstanceAddedSignal("hallucinating"):Connect(function(addedInstance)
			if addedInstance == character then
				local hallucinationConnectionSlot = nil
				local hallucinatingRemovedConnectionSlot = nil
				local hallucinationBusySlot = false
				do
					-- the do block copies the slots into its own locals, which the callbacks below capture
					local hallucinationConnection, hallucinatingRemovedConnection, hallucinationBusy = hallucinationConnectionSlot, hallucinatingRemovedConnectionSlot, hallucinationBusySlot
					hallucinationConnection = runService.RenderStepped:Connect(function()
						if hallucinationBusy == false then
							hallucinationBusy = true
							counter.Text = math.random(10, 400)
							counterShadow.Text = counter.Text
							tickStep = math.random(1, 4)
							tickTween = tweenService:Create(tick, tickTweenInfo, {
								Rotation = math.random(0, 360)
							})
							tickTween:Play()
							task.wait(0.1)
							hallucinationBusy = false
						end
					end)
					hallucinatingRemovedConnection = collectionService:GetInstanceRemovedSignal("hallucinating"):Connect(function(removedInstance)
						if removedInstance == character then
							hallucinatingRemovedConnection:Disconnect()
							hallucinatingRemovedConnection = nil
							hallucinationConnection:Disconnect()
							hallucinationConnection = nil
							counter.Text = ingameTimer.Value
							counterShadow.Text = counter.Text
						end
					end)
				end
			end
		end)
		objectiveTextChangedConnection = objective:GetPropertyChangedSignal("Text"):Connect(function()
			objectiveSecondary.Text = objective.Text
		end)
		message.Text = messageValue.Value
		counter.Text = ingameTimer.Value
		counterShadow.Text = counter.Text
	end
}
