--[[
    SETTINGS MENU  (client side)

    Settings menu of the HUD (hud.settings): while the buttons HUD is visible the "settings"
    action (F / ButtonB and the settings button) opens or closes the menu. Every Frame of
    settings.list is one setting backed by a Value in displayStats.<player>.settings: toggles
    send "setSettingState" with true / false and are drawn ON / OFF, the musicVolume /
    sfxVolume sliders are dragged with the mouse or a touch, and the "mobileButtons" entry
    opens the mobile button layout editor (hud.mobileButtonPositions) where every button Frame
    can be dragged (position or size) and "reset" restores the default layout saved on load.
    The "runningBobble" entry is re-labelled "OM CAMERA" and backed by the omCamera BoolValue.
    The module is required and called by buttons/init.luau; nothing else uses it.

    setSettingsStuff(...) arguments (from the call site in buttons/init.luau):
       1  stats                  Folder        PlayerGui.stats (currentActiveDevice attribute)
       2  humanoid               Humanoid      the local player's Humanoid (Died: unbind / disconnect)
       3  buttonsModule          module        require(script) of buttons/init.luau (activateButton / enableButton)
       4  settingsButton         ImageButton   hud.buttons.settingsButton (bind icon, click, icon colour)
       5  settingsHud            GuiObject     hud.settings (.list with one Frame per setting, Visible)
       6  buttonsHud             GuiObject     hud.buttons (its Visible property gates the "settings" bind)
       7  soundService           SoundService  mainSounds / soundEffects groups (volume sliders)
       8  contextActionService   ContextActionService (bind / unbind "settings")
       9  userInputService       UserInputService (slider and mobile button dragging)
      10  dataStorage            module        client dataStorage (updateMobileButtonsData / requestAsset)
      11  settings               Instance      displayStats.<player>.settings (one Value per setting)
      12  regularSoundEffects    Folder        soundEffects.regularSoundEffects (buttonClick / locked)
      13  actionsRemote          RemoteEvent   remotes.actions (FireServer "setSettingState")
      14  mobileButtonPositions  GuiObject     hud.mobileButtonPositions (reset / changeType buttons,
                                             one Frame per mobile button)

    Comments that were written in Spanish in the decompiled file were translated.
]]
return {
	setSettingsStuff = function(stats, humanoid, buttonsModule, settingsButton, settingsHud, buttonsHud, soundService, contextActionService, userInputService, dataStorage, settings, regularSoundEffects, actionsRemote, mobileButtonPositions)
		-- [FIX] immediate preventive clean-up
		contextActionService:UnbindAction("settings")

		local settingsList = settingsHud.list
		local resetButton = mobileButtonPositions.reset
		local changeTypeButton = mobileButtonPositions.changeType
		local sliderStartMousePosition = nil
		local sliderHandle = nil
		local sliderHandleStartPosition = nil
		local defaultMobileButtonLayout = {}
		local settingsButtonConnection = nil
		local resetButtonConnection = nil
		local settingsHudVisibleConnection = nil
		local deviceChangedConnection = nil
		local function setToggleButton(button, enabled)
			if button.ClassName == "TextButton" then
				if enabled == true then
					button.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
					button.BorderColor3 = Color3.fromRGB(0, 85, 0)
					button.TextColor3 = Color3.fromRGB(0, 255, 0)
					button.Text = "ON"
					return
				end
				button.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
				button.BorderColor3 = Color3.fromRGB(85, 0, 0)
				button.TextColor3 = Color3.fromRGB(255, 0, 0)
				button.Text = "OFF"
			end
		end
		local function onSettingsAction(actionName, inputState)
			if actionName == "settings" and inputState == Enum.UserInputState.Begin then
				buttonsModule.activateButton(settingsButton)
				buttonsModule.enableButton(settingsButton)
				if settingsHud.Visible == true then
					settingsHud.Visible = false
					settingsButton.ImageColor3 = Color3.fromRGB(255, 255, 255)
					mobileButtonPositions.Visible = false
					return
				end
				settingsButton.ImageColor3 = Color3.fromRGB(255, 255, 0)
				settingsHud.Visible = true
			end
		end
		-- moves the handle to `value` (0..1; the mouse position when nil) and returns the percent
		local function updateSlider(handle, bar, progress, label, soundGroup, value)
			local mouseOffset = userInputService:GetMouseLocation() - bar.AbsolutePosition
			if value == nil then
				value = math.clamp(mouseOffset.X / bar.AbsoluteSize.X, 0, 1)
			end
			local rawFraction = value - 0.08
			local percent = math.round(rawFraction * 100 + 8)
			handle.Position = UDim2.new(rawFraction, 0, handle.Position.Y.Scale, 0)
			progress.Size = UDim2.new(- -(percent / 100), 0, 1, 0)
			label.Text = percent .. "%"
			if soundGroup ~= nil then
				soundGroup.Volume = percent / 100
			end
			return percent
		end
		local function setupSliderDrag(settingValue, handle, bar, progress, label, soundGroup)
			local dragging = false
			local value = 50
			local handleInputBeganConnection = nil
			local inputChangedConnection = nil
			local handleChangedConnection = nil
			handleInputBeganConnection = handle.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and dragging == false and input.UserInputState == Enum.UserInputState.Begin then
					dragging = true
					handle.ImageColor3 = Color3.fromRGB(255, 100, 0)
					sliderStartMousePosition = input.Position
					sliderHandleStartPosition = handle.Position
					sliderHandle = handle
					handleChangedConnection = input.Changed:Connect(function()
						if input.UserInputState == Enum.UserInputState.End then
							handleChangedConnection:Disconnect()
							handleChangedConnection = nil
							dragging = false
							handle.ImageColor3 = Color3.fromRGB(255, 255, 0)
							actionsRemote:FireServer("setSettingState", settingValue.Name, {
								value
							})
						end
					end)
				end
			end)
			inputChangedConnection = userInputService.InputChanged:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Gamepad1 or input.UserInputType == Enum.UserInputType.Touch) and dragging == true then
					value = updateSlider(handle, bar, progress, label, soundGroup)
				end
			end)
		end
		local function setupMobileButtonDrag(button, mobileButtonsSetting)
			local buttonInputBeganConnection = nil
			local inputChangedConnection = nil
			local buttonChangedConnection = nil
			local buttonFrame = button.Parent
			local dragStartPosition = nil
			local startPosition = nil
			local startSize = nil
			local draggedFrame = nil
			local dragging = false
			local function updateButtonPosition(input, _)
				local offset = input.Position - dragStartPosition
				draggedFrame.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + offset.X, startPosition.Y.Scale, startPosition.Y.Offset + offset.Y)
			end
			local function updateButtonSize(input)
				local offset = input.Position - dragStartPosition
				draggedFrame.Size = UDim2.new(startSize.X.Scale, startSize.X.Offset + offset.X, startSize.Y.Scale, startSize.Y.Offset + offset.Y)
			end
			if mobileButtonsSetting:FindFirstChild(buttonFrame.Name) then
				local initialPosition = buttonFrame.Position
				local initialSize = buttonFrame.Size
				local savedLayout = mobileButtonsSetting[buttonFrame.Name]
				local layoutParts = string.split(savedLayout.Value, ",")
				table.insert(defaultMobileButtonLayout, {
					buttonFrame.Name,
					initialPosition,
					initialSize
				})
				if savedLayout ~= "" and #layoutParts == 8 then
					buttonFrame.Position = UDim2.new(layoutParts[1], layoutParts[2], layoutParts[3], layoutParts[4])
					buttonFrame.Size = UDim2.new(layoutParts[5], layoutParts[6], layoutParts[7], layoutParts[8])
					dataStorage.updateMobileButtonsData(mobileButtonPositions)
				end
			end
			buttonInputBeganConnection = button.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and dragging == false and input.UserInputState == Enum.UserInputState.Begin then
					dragging = true
					button.ImageColor3 = Color3.fromRGB(0, 255, 0)
					dragStartPosition = input.Position
					startPosition = button.Parent.Position
					startSize = button.Parent.Size
					draggedFrame = button.Parent
					buttonChangedConnection = input.Changed:Connect(function()
						if input.UserInputState == Enum.UserInputState.End then
							buttonChangedConnection:Disconnect()
							buttonChangedConnection = nil
							dragging = false
							button.ImageColor3 = Color3.fromRGB(255, 255, 255)
							dataStorage.updateMobileButtonsData(mobileButtonPositions)
							local newPosition = button.Parent.Position
							local newSize = button.Parent.Size
							actionsRemote:FireServer("setSettingState", button.Parent.Name, {
								newPosition.X.Scale,
								newPosition.X.Offset,
								newPosition.Y.Scale,
								newPosition.Y.Offset,
								newSize.X.Scale,
								newSize.X.Offset,
								newSize.Y.Scale,
								newSize.Y.Offset
							})
						end
					end)
				end
			end)
			inputChangedConnection = userInputService.InputChanged:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and dragging == true then
					if changeTypeButton.Text == "CHANGE POSITION" then
						updateButtonPosition(input)
						return
					end
					if changeTypeButton.Text == "CHANGE SIZE" then
						updateButtonSize(input)
					end
				end
			end)
		end
		local function updateSettingsBinds()
			if buttonsHud.Visible == true then
				if stats:GetAttribute("currentActiveDevice") == "computer" then
					settingsButton.bind.Visible = true
					settingsButton.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "F")
				elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
					settingsButton.bind.Visible = true
					settingsButton.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonB")
				elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
					settingsButton.bind.Visible = true
					settingsButton.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCircle")
				elseif stats:GetAttribute("currentActiveDevice") == "mobile" then
					settingsButton.bind.Visible = false
				end
				settingsButtonConnection = settingsButton.MouseButton1Click:Connect(function()
					onSettingsAction("settings", Enum.UserInputState.Begin)
				end)
				contextActionService:BindAction("settings", onSettingsAction, false, Enum.KeyCode.F, Enum.KeyCode.ButtonB)
				return
			end
			if settingsButtonConnection ~= nil then
				settingsButtonConnection:Disconnect()
				settingsButtonConnection = nil
			end
			settingsHud.Visible = false
			mobileButtonPositions.Visible = false
			contextActionService:UnbindAction("settings")
		end
		for _, settingFrame in pairs(settingsList:GetChildren()) do
			if settingFrame.ClassName == "Frame" then
				for _, control in pairs(settingFrame:GetDescendants()) do
					if control.ClassName == "TextButton" or control.ClassName == "ImageButton" then
						local settingValue = settings:WaitForChild(settingFrame.Name)
						-- ============================================================
						-- [OM CAMERA] replace the "RUNNING BOBBLE" toggle with "OM CAMERA"
						-- ============================================================
						if settingFrame.Name == "runningBobble" then
							-- [FIX] use WaitForChild instead of FindFirstChild: the server creates the
							-- omCamera BoolValue asynchronously in joined.server.luau.
							local omCamVal = settings:WaitForChild("omCamera", 10)
							if omCamVal and omCamVal:IsA("BoolValue") then
								settingValue = omCamVal
							end
							-- change the label visually
							for _, label in ipairs(settingFrame:GetDescendants()) do
								if label:IsA("TextLabel") then
									local uppercaseText = string.upper(label.Text or "")
									if string.find(uppercaseText, "RUNNING") and string.find(uppercaseText, "BOBBLE") then
										label.Text = "OM CAMERA"
										break
									end
								end
							end
						end
						-- ============================================================
						local controlClickConnection = nil
						local valueChangedConnection = nil
						local childAddedConnection = nil
						local changeTypeConnection = nil
						if settingFrame.Name == "musicVolume" or settingFrame.Name == "sfxVolume" then
							local bar = settingFrame.slider.bar
							local progress = bar.progress
							local volumeLabel = settingFrame.volume
							local soundGroup = nil
							if settingFrame.Name == "musicVolume" then
								soundGroup = soundService.mainSounds
							elseif settingFrame.Name == "sfxVolume" then
								soundGroup = soundService.soundEffects
							end
							volumeLabel.Text = settingValue.Value .. "%"
							updateSlider(control, bar, progress, volumeLabel, soundGroup, settingValue.Value / 100)
							setupSliderDrag(settingValue, control, bar, progress, volumeLabel, soundGroup)
						elseif settingFrame.Name == "mobileButtons" then
							local customButtonCount = 0
							for _, buttonFrame in pairs(mobileButtonPositions:GetChildren()) do
								if buttonFrame.ClassName == "Frame" and buttonFrame.Name ~= "templateButton" then
									customButtonCount = customButtonCount + 1
									setupMobileButtonDrag(buttonFrame.button, settingValue)
								end
							end
							if customButtonCount <= 0 then
								control.Text = "DISABLED"
								control.TextColor3 = Color3.fromRGB(200, 200, 200)
								control.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
								control.BorderColor3 = Color3.fromRGB(90, 90, 90)
							end
							childAddedConnection = mobileButtonPositions.ChildAdded:Connect(function(addedChild)
								-- (as in the original: the settings frame is tested here, not the added child)
								if settingFrame.ClassName == "Frame" and settingFrame.Name ~= "templateButton" then
									customButtonCount = customButtonCount + 1
									setupMobileButtonDrag(addedChild.button)
									control.Text = "CUSTOMIZE"
									control.TextColor3 = Color3.fromRGB(255, 255, 0)
									control.BackgroundColor3 = Color3.fromRGB(255, 170, 0)
									control.BorderColor3 = Color3.fromRGB(170, 85, 0)
								end
							end)
							controlClickConnection = control.MouseButton1Click:Connect(function()
								if customButtonCount > 0 then
									regularSoundEffects.buttonClick:Play()
									if mobileButtonPositions.Visible == false then
										mobileButtonPositions.Visible = true
										return
									end
									mobileButtonPositions.Visible = false
									return
								end
								regularSoundEffects.locked:Play()
								return
							end)
							changeTypeConnection = changeTypeButton.MouseButton1Click:Connect(function()
								if changeTypeButton.Text == "CHANGE POSITION" then
									changeTypeButton.Text = "CHANGE SIZE"
									return
								end
								if changeTypeButton.Text == "CHANGE SIZE" then
									changeTypeButton.Text = "CHANGE POSITION"
								end
							end)
						else
							controlClickConnection = control.MouseButton1Click:Connect(function()
								regularSoundEffects.buttonClick:Play()
								if settingValue.Value == false then
									actionsRemote:FireServer("setSettingState", settingValue.Name, {
										true
									})
									return
								end
								actionsRemote:FireServer("setSettingState", settingValue.Name, {
									false
								})
							end)
							setToggleButton(control, settingValue.Value)
							valueChangedConnection = settingValue:GetPropertyChangedSignal("Value"):Connect(function()
								setToggleButton(control, settingValue.Value)
							end)
						end
					end
				end
			end
		end
		resetButtonConnection = resetButton.MouseButton1Click:Connect(function()
			regularSoundEffects.buttonClick:Play()
			for _, buttonFrame in pairs(mobileButtonPositions:GetChildren()) do
				if buttonFrame.ClassName == "Frame" then
					for _, defaultLayout in pairs(defaultMobileButtonLayout) do
						if buttonFrame.Name == defaultLayout[1] then
							buttonFrame.Position = defaultLayout[2]
							buttonFrame.Size = defaultLayout[3]
							local newPosition = buttonFrame.Position
							local newSize = buttonFrame.Size
							actionsRemote:FireServer("setSettingState", buttonFrame.Name, {
								newPosition.X.Scale,
								newPosition.X.Offset,
								newPosition.Y.Scale,
								newPosition.Y.Offset,
								newSize.X.Scale,
								newSize.X.Offset,
								newSize.Y.Scale,
								newSize.Y.Offset
							})
							dataStorage.updateMobileButtonsData(mobileButtonPositions)
						end
					end
				end
			end
		end)

		-- [FIX] clean-up of the connections on death
		if humanoid then
			humanoid.Died:Connect(function()
				contextActionService:UnbindAction("settings")
				if settingsButtonConnection then
					settingsButtonConnection:Disconnect()
					settingsButtonConnection = nil
				end
				if resetButtonConnection then
					resetButtonConnection:Disconnect()
					resetButtonConnection = nil
				end
				if settingsHudVisibleConnection then
					settingsHudVisibleConnection:Disconnect()
					settingsHudVisibleConnection = nil
				end
				if deviceChangedConnection then
					deviceChangedConnection:Disconnect()
					deviceChangedConnection = nil
				end
			end)
		end

		settingsHudVisibleConnection = buttonsHud:GetPropertyChangedSignal("Visible"):Connect(updateSettingsBinds)
		deviceChangedConnection = stats:GetAttributeChangedSignal("currentActiveDevice"):Connect(updateSettingsBinds)
		updateSettingsBinds()
	end
}
