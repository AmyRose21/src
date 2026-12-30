--[[
    PANIC MECHANIC  (client side)

    Every RunService.Stepped frame, while the local player is alive or downed, this module
    looks at every "morphed" character that is neither alive, downed nor an EXE (a body).
    If such a body is within 15 studs of the local HumanoidRootPart and on screen, it gets a
    "panicTimer" NumberValue (10 s, created here when missing) and, while the timer is above 0,
    the panic effect runs: muffled sound groups enabled, regularSoundEffects.panic played at
    volume 5, a "panicBorder" image and a +10 field of view. When the body leaves, the timer
    runs out or the body is removed, everything tweens back to normal over 1.5 s.

    setPanicMechanic(...) arguments (from the call in StarterGui/client/init.client.luau):
      character            Model               the local player's character ("alive" / "downed" tags)
      humanoidRootPart     Part                character.HumanoidRootPart (distance to the bodies)
      gui                  Instance            PlayerGui.gui (not used)
      colorCorrection      ColorCorrection     Lighting.colorCorrection (only its Contrast is read)
      currentCamera        Camera              workspace.CurrentCamera (FieldOfView tweens)
      mainSoundsCurrent    Instance            SoundService.mainSounds.current (its "muffled" group)
      collectionService    CollectionService   (tag checks, GetTagged "morphed")
      runService           RunService          (Stepped loops)
      tweenService         TweenService
      debris               Debris              (not used)
      soundService         SoundService        (soundService.soundEffects.muffled group)
      regularSoundEffects  Instance            soundEffects.regularSoundEffects (its "panic" Sound)
      screenEffects        module              clientReplication.screenEffects (panicBorder image)
]]
return {
	setPanicMechanic = function(character, humanoidRootPart, _, colorCorrection, currentCamera, mainSoundsCurrent, collectionService, runService, tweenService, _, soundService, regularSoundEffects, screenEffects)
		local startTweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false)
		local stopTweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false)
		local fovTween = nil
		local volumeTween = nil
		local panicActive = false
		local baseFieldOfView = currentCamera.FieldOfView
		local _ = {}
		local steppedConnection = nil
		steppedConnection = runService.Stepped:Connect(function()
			if collectionService:HasTag(character, "alive") or collectionService:HasTag(character, "downed") then
				for _, body in pairs(collectionService:GetTagged("morphed")) do
					if not collectionService:HasTag(body, "alive")
						and not collectionService:HasTag(body, "exe")
						and not collectionService:HasTag(body, "downed") then
						local bodyRootPart = body:WaitForChild("HumanoidRootPart")
						local _, onScreen = currentCamera:WorldToScreenPoint(bodyRootPart.Position)
						if (humanoidRootPart.Position - bodyRootPart.Position).Magnitude <= 15 and onScreen and panicActive == false then
							if body:FindFirstChild("panicTimer") == nil then
								local panicTimerValue = Instance.new("NumberValue")
								panicTimerValue.Name = "panicTimer"
								panicTimerValue.Value = 10
								panicTimerValue.Parent = body
							end
							local panicTimer = body:WaitForChild("panicTimer")
							if panicTimer.Value > 0 then
								mainSoundsCurrent.muffled.Enabled = true
								soundService.soundEffects.muffled.Enabled = true
								local initialTickConnection = nil
								local initialEndCheckConnection = nil
								local initialTickBusy = false
								-- the decompiled file keeps the two panic connections in their own
								-- closure scope (kept 1:1)
								do
									local tickConnection, endCheckConnection, tickBusy =
										initialTickConnection, initialEndCheckConnection, initialTickBusy
									-- once per second: count the timer down while it is above 0
									tickConnection = runService.Stepped:Connect(function()
										if tickBusy == false then
											tickBusy = true
											if panicTimer.Value > 0 then
												local panicTimerAlias = panicTimer
												panicTimerAlias.Value = panicTimerAlias.Value - 1
											end
											task.wait(1)
											tickBusy = false
										end
									end)
									panicActive = true
									regularSoundEffects.panic:Play()
									screenEffects.createImage("panicBorder", "rbxassetid://" .. 15902674337, Color3.fromRGB(0, 0, 0), 0, true)
									local _ = colorCorrection.Contrast
									fovTween = tweenService:Create(currentCamera, startTweenInfo, {
										FieldOfView = baseFieldOfView + 10
									})
									volumeTween = tweenService:Create(regularSoundEffects.panic, startTweenInfo, {
										Volume = 5
									})
									volumeTween:Play()
									fovTween:Play()
									-- every frame: stop the panic once the body is gone / out of range
									endCheckConnection = runService.Stepped:Connect(function()
										local _, stillOnScreen = currentCamera:WorldToScreenPoint(body.HumanoidRootPart.Position)
										if not stillOnScreen
											or (humanoidRootPart.Position - body.HumanoidRootPart.Position).Magnitude >= 15
											or panicTimer.Value <= 0
											or body.Parent == nil then
											-- a panic cut short leaves at least 4 s on the timer
											if panicTimer.Value > 0 and panicTimer.Value < 4 then
												panicTimer.Value = 4
											end
											screenEffects.removeImage("panicBorder", true, true)
											mainSoundsCurrent.muffled.Enabled = false
											soundService.soundEffects.muffled.Enabled = false
											task.delay(2, function()
												panicActive = false
											end)
											fovTween = tweenService:Create(currentCamera, stopTweenInfo, {
												FieldOfView = baseFieldOfView
											})
											fovTween:Play()
											volumeTween = tweenService:Create(regularSoundEffects.panic, stopTweenInfo, {
												Volume = 0
											})
											volumeTween:Play()
											tickConnection:Disconnect()
											tickConnection = nil
											endCheckConnection:Disconnect()
											endCheckConnection = nil
										end
									end)
								end
							end
						end
					end
				end
			end
		end)
	end
}
