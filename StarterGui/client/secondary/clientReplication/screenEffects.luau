--[[
    SCREEN EFFECTS  (client side)

    Full-screen image effects (borders, static, blood stains, transitions), camera
    shake and gamepad vibration. The creating effects are skipped while the game-over
    BoolValue is set (the removal functions, setTransition and the animators ignore
    it). secondary/clientReplication/init.luau calls setScreenEffects
    once with the framework objects and then setStaticAnimator; the other exports
    are called from the clientReplication shortcuts, secondary/mechanics,
    secondary/chase, selection and the abilities while the game runs.

    setScreenEffects(...) arguments (from secondary/clientReplication/init.luau):
      currentCamera       Camera        workspace.CurrentCamera (shakeScreen)
      hud                 Instance      hud (parent of every effect image)
      gameOver            BoolValue     settingsDisplay.gameOver (the creating effects only run while Value == false)
      debris              Debris
      collectionService   CollectionService (only read for the "metalsonic" tag in setScreenBloodStain)
      tweenService        TweenService
      runService          RunService
      userInputService    UserInputService (GamepadEnabled / TouchEnabled)
      hapticService       HapticService  (gamepad vibration)
      settings            Instance      displayStats.<player>.settings (controllerVibration / screenShake values)

    Other exports, argument roles read from the call sites in the client:
      createHurtEffect(color, duration)                          "hurt" image that fades out over duration seconds
      shakeController(duration, intensity)                       gamepad vibration
      shakeScreen(shakeCount, minAmplitude, maxAmplitude)        random camera rotation, shakeCount steps 0.05 s apart
      createImage(imageName, imageId, imageColor, finalTransparency, tweenIn)
      animateImageViaSound(sound, imageName, baseTransparency)   (no caller in the client)
      removeImage(imageName, fadeOut, slowFade)
      setFovTween(fieldOfView)                                   (no caller in the client)
      createChaseStatic()                                        chase static unless the device uses touch
      playGodsTrickery()                                         flickering black frame + shake + sound
      removeStatic(imageName)
      createStatic(imageName, color, transparency, imageId, zIndex, parent)
      setTransition(delay, color)                                colored frame that fades out after delay seconds
      setScreenBloodStain(character)                             random blood stain (black if character has the "metalsonic" tag)
      setStaticAnimator()                                        animates the static / hallucination images added to the HUD
      requestTable(tableName)                                    the frame / stain tables below (by name)

    Comments were translated from Spanish.
]]
local screenEffects = {}

function screenEffects.setScreenEffects(currentCamera, hud, gameOver, debris, collectionService, tweenService, runService, userInputService, hapticService, settings)
	local bloodStainFadeInfo = TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0)
	local imageFadeInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0)
	local slowImageFadeInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local transitionFadeInfo = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)

	function screenEffects.createHurtEffect(color, duration)
		if gameOver.Value == false then
			local hurtLabel = Instance.new("ImageLabel")
			hurtLabel.Image = "rbxassetid://22606915"
			hurtLabel.Name = "hurt"
			hurtLabel.ImageColor3 = color
			hurtLabel.Size = UDim2.new(1, 0, 1, 0)
			hurtLabel.BackgroundTransparency = 1
			hurtLabel.ImageTransparency = 0.5
			hurtLabel.Parent = hud
			hurtLabel.ZIndex = -1
			local fadeInfo = TweenInfo.new(duration or 0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
			tweenService:Create(hurtLabel, fadeInfo, {
				ImageTransparency = 1
			}):Play()
			debris:AddItem(hurtLabel, duration * 2)
		end
	end

	function screenEffects.shakeController(duration, intensity)
		if settings.controllerVibration.Value == true and userInputService.GamepadEnabled and gameOver.Value == false then
			hapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, intensity or 0.8)
			task.delay(duration or 0.3, function()
				hapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, 0)
			end)
		end
	end

	function screenEffects.shakeScreen(shakeCount, minAmplitude, maxAmplitude)
		local screenShake = settings.screenShake
		if screenShake ~= nil and screenShake.Value == true and gameOver.Value == false then
			-- no-op kept from the decompiled file: the value is read and never used
			local _ = currentCamera.FieldOfView
			local _shakeConnection = nil
			local _isBusy = false
			local _shakesDone = 0
			-- The decompiled file declares the state of the shake loop twice: the holders above
			-- (never used again) and the copies inside this block, which the loop closes over.
			do
				local shakeConnection, isBusy, shakesDone = _shakeConnection, _isBusy, _shakesDone
				shakeConnection = runService.RenderStepped:Connect(function()
					if isBusy == false then
						isBusy = true
						if shakesDone < shakeCount then
							currentCamera.CFrame = currentCamera.CFrame * CFrame.Angles(math.random(-minAmplitude, maxAmplitude) / 360,
								math.random(-minAmplitude, maxAmplitude) / 360, math.random(-3, 3) / 360)
							shakesDone = shakesDone + 1
						else
							shakeConnection:Disconnect()
							shakeConnection = nil
						end
						task.wait(0.05)
						isBusy = false
					end
				end)
			end
		end
	end

	function screenEffects.createImage(imageName, imageId, imageColor, finalTransparency, tweenIn)
		if hud:FindFirstChild(imageName) == nil and gameOver.Value == false then
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Size = UDim2.new(1, 0, 1, 0)
			imageLabel.Name = imageName
			imageLabel.BackgroundTransparency = 1
			imageLabel.ImageTransparency = 1
			imageLabel.Image = imageId
			imageLabel.ImageColor3 = imageColor
			imageLabel.ZIndex = -1
			imageLabel.Parent = hud
			if tweenIn == true then
				tweenService:Create(imageLabel, imageFadeInfo, {
					ImageTransparency = finalTransparency
				}):Play()
				return
			else
				imageLabel.ImageTransparency = 0
			end
		end
	end

	function screenEffects.animateImageViaSound(sound, imageName, baseTransparency)
		if hud:FindFirstChild(imageName) then
			local imageLabel = hud[imageName]
			local steppedConnection = nil
			local _destroyingConnection = nil
			steppedConnection = runService.Stepped:Connect(function()
				imageLabel.ImageTransparency = baseTransparency - sound.PlaybackLoudness / 1700
			end)
			-- The cleanup callback below closes over copies of the two locals above (block kept
			-- from the decompiled file)
			do
				local steppedConnectionCopy, destroyingConnection = steppedConnection, _destroyingConnection
				destroyingConnection = imageLabel.Destroying:Connect(function()
					destroyingConnection:Disconnect()
					destroyingConnection = nil
					if steppedConnectionCopy ~= nil then
						steppedConnectionCopy:Disconnect()
						steppedConnectionCopy = nil
					end
				end)
			end
		end
	end

	function screenEffects.removeImage(imageName, fadeOut, slowFade)
		if hud:FindFirstChild(imageName) then
			if fadeOut == true then
				local fadeTween = tweenService:Create(hud[imageName], imageFadeInfo, {
					ImageTransparency = 1
				})
				if slowFade == true then
					fadeTween = tweenService:Create(hud[imageName], slowImageFadeInfo, {
						ImageTransparency = 1
					})
				end
				fadeTween:Play()
				task.delay(3, function()
					if hud:FindFirstChild(imageName) then
						hud[imageName]:Destroy()
					end
				end)
				return
			else
				hud[imageName]:Destroy()
			end
		end
	end

	function screenEffects.setFovTween(fieldOfView)
		if gameOver.Value == false then
			local fovTweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true, 0)
			tweenService:Create(currentCamera, fovTweenInfo, {
				FieldOfView = fieldOfView
			}):Play()
		end
	end

	function screenEffects.createChaseStatic()
		if gameOver.Value == false and not userInputService.TouchEnabled then
			screenEffects.createStatic("chaseStatic", Color3.fromRGB(255, 255, 255), 0.2, "rbxassetid://783048619")
		end
	end

	function screenEffects.playGodsTrickery()
		-- Make sure the player is not dead / watching the Game Over screen
		if gameOver.Value == false then
			local blackFrame = Instance.new("Frame")
			blackFrame.Size = UDim2.new(1, 0, 1, 0)
			blackFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			blackFrame.BackgroundTransparency = 1
			blackFrame.ZIndex = 100 -- Above everything
			blackFrame.Parent = hud -- The HUD

			-- Sound of the Global Trick of God
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://88631266198268" -- [UPDATED SOUND]
			sfx.Volume = 3
			sfx.Parent = workspace
			sfx:Play()
			debris:AddItem(sfx, 3)

			-- Massive camera shake
			screenEffects.shakeScreen(8, 15, 25)

			-- Fast random flicker
			local flickerConn = runService.RenderStepped:Connect(function()
				blackFrame.BackgroundTransparency = math.random() > 0.5 and 0.1 or 1
			end)

			-- Remove the effect when the EXE teleports (1.8s)
			task.delay(1.8, function()
				if flickerConn then flickerConn:Disconnect() end
				blackFrame:Destroy()
			end)
		end
	end

	function screenEffects.removeStatic(imageName)
		if hud:FindFirstChild(imageName) then
			local fadeInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
			tweenService:Create(hud[imageName], fadeInfo, {
				ImageTransparency = 1
			}):Play()
			debris:AddItem(hud[imageName], 1)
		end
	end

	function screenEffects.createStatic(imageName, color, transparency, imageId, zIndex, parent)
		if gameOver.Value == false then
			if hud:FindFirstChild(imageName) then
				hud[imageName]:Destroy()
			end
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Name = imageName or "static"
			imageLabel.Size = UDim2.new(1, 0, 1, 0)
			imageLabel.BackgroundTransparency = 1
			imageLabel.ZIndex = zIndex or -2
			imageLabel.Image = imageId or "rbxassetid://236543215"
			imageLabel.ImageTransparency = transparency
			imageLabel.ImageColor3 = color
			imageLabel.Parent = parent or hud
		end
	end

	function screenEffects.setTransition(delay, color)
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 0
		frame.Size = UDim2.new(1, 0, 1, 0)
		frame.BackgroundColor3 = color
		frame.Parent = hud
		local fadeTween = tweenService:Create(frame, transitionFadeInfo, {
			BackgroundTransparency = 1
		})
		task.delay(delay, function()
			fadeTween:Play()
		end)
		debris:AddItem(frame, 5)
	end

	function screenEffects.setScreenBloodStain(character)
		if gameOver.Value == false then
			local rotations = screenEffects.requestTable("bloodStainRotations")
			local positions = screenEffects.requestTable("bloodStainPositions")
			local stain = screenEffects.requestTable("bloodStains")[math.random(1, 2)]
			local stainLabel = Instance.new("ImageLabel")
			stainLabel.Name = "bloodStain"
			stainLabel.BackgroundTransparency = 1
			stainLabel.ImageColor3 = stain[2]
			stainLabel.Image = stain[1]
			stainLabel.ScaleType = "Fit"
			stainLabel.Size = UDim2.new(0.34, 0, 0.6, 0)
			stainLabel.ZIndex = -1
			if character ~= nil and collectionService:HasTag(character, "metalsonic") then
				stainLabel.ImageColor3 = Color3.fromRGB(0, 0, 0)
			end
			stainLabel.Rotation = rotations[math.random(1, #rotations)]
			local positionIndex = math.random(1, #positions)
			local offsetX = math.random(-25, 25) / 100
			local offsetY = math.random(-3, 3) / 100
			stainLabel.Position = positions[positionIndex] + UDim2.new(offsetX, 0, offsetY, 0)
			stainLabel.Parent = hud
			local growInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0)
			tweenService:Create(stainLabel, growInfo, {
				Size = UDim2.new(0.37400000000000005, 0, 0.66, 0)
			}):Play()
			local fadeTween = tweenService:Create(stainLabel, bloodStainFadeInfo, {
				ImageTransparency = 1
			})
			task.delay(2, function()
				fadeTween:Play()
				debris:AddItem(stainLabel, 1)
			end)
		end
	end

	function screenEffects.setStaticAnimator()
		local childAddedConnection = nil
		-- the connection is stored but never disconnected (kept from the decompiled file)
		childAddedConnection = hud.ChildAdded:Connect(function(child)
			if child.ClassName == "ImageLabel" then
				local _stepConnection = nil
				local _frameIndex = 0
				local _isBusy = false
				local frames = nil
				if child.Image == "rbxassetid://236543215" then
					frames = screenEffects.requestTable("hallucinationFrames")
				elseif child.Image == "rbxassetid://783048619" then
					frames = screenEffects.requestTable("chaseStaticFrames")
				end
				-- The animation loop below closes over copies of the four locals above (block kept
				-- from the decompiled file; the holders are not used again)
				do
					local stepConnection, frameIndex, isBusy, loopFrames = _stepConnection, _frameIndex, _isBusy, frames
					stepConnection = runService.Stepped:Connect(function()
						if isBusy == false and loopFrames ~= nil then
							isBusy = true
							if child.Parent == nil then
								stepConnection:Disconnect()
							end
							if frameIndex + 1 < #loopFrames then
								frameIndex = frameIndex + 1
							else
								frameIndex = 1
							end
							child.Image = loopFrames[frameIndex][1]
							child.Rotation = loopFrames[frameIndex][2]
							task.wait(0.03)
							isBusy = false
						end
					end)
				end
			end
		end)
	end

	function screenEffects.requestTable(tableName)
		local tables = {
			hallucinationFrames = {
				{ "rbxassetid://236543215", 0 },
				{ "rbxassetid://236543215", 180 },
				{ "rbxassetid://236777652", 0 },
				{ "rbxassetid://236777652", 180 }
			},
			chaseStaticFrames = {
				{ "rbxassetid://783048619", 0 },
				{ "rbxassetid://783049597", 0 },
				{ "rbxassetid://783050550", 0 },
				{ "rbxassetid://783051596", 0 },
				{ "rbxassetid://783052683", 0 }
			},
			bloodStains = {
				{ "rbxassetid://1930719778", Color3.fromRGB(170, 0, 0) },
				{ "rbxassetid://1930718603", Color3.fromRGB(170, 0, 0) },
				{ "rbxassetid://9685348010", Color3.fromRGB(255, 0, 0) }
			},
			bloodStainPositions = {
				UDim2.new(0.463, 0, 0.65, 0),
				UDim2.new(0.463, 0, -0.2, 0)
			},
			bloodStainRotations = {
				90,
				180,
				270,
				45,
				120,
				220
			}
		}
		if tables[tableName] ~= nil then
			return tables[tableName]
		else
			return
		end
	end
end

return screenEffects
