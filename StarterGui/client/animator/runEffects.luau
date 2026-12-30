--[[
    ANIMATOR · RUN EFFECTS  (client side)

    Camera effects tied to the running animations of the local character. The module returns a
    table with two functions; animator/init.luau calls both once, right after the character morphs.

    setRunningBobble(...) arguments (from the real call site in animator/init.luau):
      _                  Model        the local player's character (not used)
      humanoid           Humanoid     its CameraOffset is what the body below would bob
      _                  Part         character.HumanoidRootPart (not used)
      stats              Instance     PlayerGui.stats (attribute "playerOffset")
      displaySettings    Instance     displayStats.<player>.settings (value object "runningBobble")
      runService         RunService   RenderStepped (only used by the unreachable body)
      runAnimations      table        { mainAnimations.run, mainAnimations.injuredRun, mainAnimations.exeRun }
      _                  ModuleScript script.animator (not used)
      gameOver           BoolValue    settingsDisplay.gameOver
      The function returns immediately, so everything after the first statement is unreachable.
      That body is kept 1:1 from the original (it was disabled to give priority to the OM camera
      engine) and still references "updateRunningBobble", an identifier the decompiler left
      unresolved (a nil global there).

    setRunningFov(...) arguments (from the real call site in animator/init.luau):
      humanoid           Humanoid     FloorMaterial changes reset the field of view
      camera             Camera       Workspace.CurrentCamera (FieldOfView tweens between 70 and 85)
      runAnimations      table        { mainAnimations.sprint, mainAnimations.run,
                                       mainAnimations.injuredRun, mainAnimations.exeRun }
      tweenService       TweenService
      gameOver           BoolValue    settingsDisplay.gameOver (no FOV change while .Value is true)
      selection          Instance     hud.selection (no FOV change while .Visible is true)

    The Spanish comments of the original were translated to English.
]]
return {
	-- see the header for the meaning of every positional argument
	setRunningBobble = function(_, humanoid, _, stats, displaySettings, runService, runAnimations, _, gameOver)
		-- Disabled to give priority to the OM camera engine
		if true then return end -- change made here to avoid the syntax error

		-- unreachable from here to the end of the function (kept 1:1 from the original)
		local renderSteppedConnection = nil
		local changedConnection = nil
		-- never called (the decompiler labelled it "checkRunningAnimation"): the loop below inlines
		-- its body for every run animation
		local function _(animationTrack)
			local runningBobbleSetting = displaySettings:WaitForChild("runningBobble")
			changedConnection = animationTrack.Changed:Connect(function()
				if animationTrack.IsPlaying and gameOver.Value == false then
					if renderSteppedConnection ~= nil then
						renderSteppedConnection:Disconnect()
						renderSteppedConnection = nil
					end
					if runningBobbleSetting.Value == true then
						-- updateRunningBobble: unresolved identifier of the decompiled source (nil global)
						renderSteppedConnection = runService.RenderStepped:Connect(updateRunningBobble)
						return
					end
				elseif not animationTrack.IsPlaying or gameOver.Value == false then
					if renderSteppedConnection ~= nil then
						renderSteppedConnection:Disconnect()
						renderSteppedConnection = nil
					end
					humanoid.CameraOffset = Vector3.new(0, stats:GetAttribute("playerOffset"), 0)
				end
			end)
		end
		for _, animationTrack in pairs(runAnimations) do
			local runningBobbleSetting = displaySettings:WaitForChild("runningBobble")
			changedConnection = animationTrack.Changed:Connect(function()
				if animationTrack.IsPlaying and gameOver.Value == false then
					if renderSteppedConnection ~= nil then
						renderSteppedConnection:Disconnect()
						renderSteppedConnection = nil
					end
					if runningBobbleSetting.Value == true then
						-- updateRunningBobble: unresolved identifier of the decompiled source (nil global)
						renderSteppedConnection = runService.RenderStepped:Connect(updateRunningBobble)
						return
					end
				elseif not animationTrack.IsPlaying or gameOver.Value == false then
					if renderSteppedConnection ~= nil then
						renderSteppedConnection:Disconnect()
						renderSteppedConnection = nil
					end
					humanoid.CameraOffset = Vector3.new(0, stats:GetAttribute("playerOffset"), 0)
				end
			end)
		end
	end, -- correct closing of the function
	setRunningFov = function(humanoid, camera, runAnimations, tweenService, gameOver, selection)
		local fovTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
		local fovTween = nil
		local function setRunningAnimation(animationTrack)
			local gameOverChangedConnection = nil
			local trackChangedConnection = nil
			local floorMaterialChangedConnection = nil
			local anyAnimationPlaying = false
			gameOverChangedConnection = gameOver:GetPropertyChangedSignal("Value"):Connect(function()
				if gameOver.Value == true then
					fovTween = tweenService:Create(camera, fovTweenInfo, {
						FieldOfView = 70
					})
					fovTween:Play()
				end
			end)
			trackChangedConnection = animationTrack.Changed:Connect(function()
				if animationTrack.IsPlaying and gameOver.Value == false and selection.Visible == false then
					fovTween = tweenService:Create(camera, fovTweenInfo, {
						FieldOfView = 85
					})
					fovTween:Play()
					return
				else
					if not animationTrack.IsPlaying and humanoid.FloorMaterial ~= Enum.Material.Air or gameOver.Value == true or selection.Visible == true then
						anyAnimationPlaying = false
						for _, otherTrack in pairs(runAnimations) do
							if anyAnimationPlaying == false and otherTrack.IsPlaying then
								anyAnimationPlaying = true
							end
						end
						if anyAnimationPlaying == false then
							fovTween = tweenService:Create(camera, fovTweenInfo, {
								FieldOfView = 70
							})
							fovTween:Play()
						end
					end
					return
				end
			end)
			floorMaterialChangedConnection = humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
				if humanoid.FloorMaterial ~= Enum.Material.Air then
					anyAnimationPlaying = false
					for _, otherTrack in pairs(runAnimations) do
						if anyAnimationPlaying == false and otherTrack.IsPlaying then
							anyAnimationPlaying = true
						end
					end
					if anyAnimationPlaying == false then
						fovTween = tweenService:Create(camera, fovTweenInfo, {
							FieldOfView = 70
						})
						fovTween:Play()
					end
				end
			end)
		end
		for _, animationTrack in pairs(runAnimations) do
			setRunningAnimation(animationTrack)
		end
	end
}
