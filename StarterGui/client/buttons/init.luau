--[[
    HUD BUTTONS  (client side)

    Entry point of the HUD buttons (hud.buttons: afkButton, settingsButton, spectateButton).
    setButtons wires the three buttons: a hover feedback (icon grows 1.2x and turns yellow with
    the "recharged" sound), activateButton (press: the icon pulses through the reversing tweens
    and the "buttonClick" sound plays) and enableButton (a red cloned "stain" fades out over
    one second and is removed by Debris). It then hands the shared objects to the three
    button modules (afk, spectate, settings), shows the buttons HUD and hides it for good once
    the local character is tagged "selected". init.client.luau calls setButtons once; the
    sub-modules call activateButton / enableButton through `require(script)`.

    setButtons(...) arguments (from the call site in init.client.luau):
       1  stats                  Folder        PlayerGui.stats (attribute store; passed on to afk / spectate / settings)
       2  character              Model         the local player's character ("selected" tag; passed on)
       3  humanoid               Humanoid      the local player's Humanoid (passed to spectate / settings)
       4  currentCamera          Camera        workspace.CurrentCamera (passed to spectate)
       5  debris                 Debris        removes the stain clones
       6  soundService           SoundService  soundEffects.regularSoundEffects (recharged / buttonClick; passed to settings)
       7  userInputService       UserInputService (passed to afk / spectate / settings)
       8  tweenService           TweenService  hover / pulse / stain tweens (passed to spectate)
       9  collectionService      CollectionService ("selected" tag; passed on)
      10  contextActionService   ContextActionService (passed on)
      11  afkButton              ImageButton   hud.buttons.afkButton (hover feedback, passed to afk)
      12  spectateButton         ImageButton   hud.buttons.spectateButton (hover feedback, passed to spectate)
      13  settingsButton         ImageButton   hud.buttons.settingsButton (hover feedback, passed to settings)
      14  actionsRemote          RemoteEvent   remotes.actions (passed to afk / spectate / settings)
      15  spectateHud            GuiObject     hud.spectate (passed to spectate)
      16  settingsHud            GuiObject     hud.settings (passed to settings)
      17  buttonsHud             GuiObject     hud.buttons (afkButton / settingsButton / spectateButton, Visible)
      18  healthbarsHud          GuiObject     hud.healthbars (passed to spectate)
      19  healthbars             module        require(script.healthbars) (passed to spectate)
      20  tag                    BillboardGui  localStorage.tag (passed to spectate)
      21  gameOverSetting        BoolValue     settingsDisplay.gameOver (passed to spectate)
      22  dataStorage            module        require(script.dataStorage) (passed to afk / spectate / settings)
      23  settings               Instance      displayStats.<player>.settings (passed to settings)
      24  regularSoundEffects    Folder        soundEffects.regularSoundEffects (passed to spectate / settings)
      25  mobileButtonPositions  GuiObject     hud.mobileButtonPositions (passed to settings)
]]
local module = {}
function module.setButtons(stats, character, humanoid, currentCamera, debris, soundService, userInputService, tweenService, collectionService, contextActionService, afkButton, spectateButton, settingsButton, actionsRemote, spectateHud, settingsHud, buttonsHud, healthbarsHud, healthbars, tag, gameOverSetting, dataStorage, settings, regularSoundEffects, mobileButtonPositions)
	local afkModule = require(script.afk)
	local settingsModule = require(script.settings)
	local spectateModule = require(script.spectate)
	local hoverTweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local stainFadeTweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local pulseTweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true, 0)
	-- the tweens activateButton plays for each button (they reverse on their own)
	local activeTweens = {
		afkTweenSize = tweenService:Create(buttonsHud.afkButton.icon, pulseTweenInfo, {
			Size = UDim2.new(1.5, 0, 1.5, 0)
		}),
		afkTweenPosition = tweenService:Create(buttonsHud.afkButton.icon, pulseTweenInfo, {
			Position = UDim2.new(-0.25, 0, -0.25, 0)
		}),
		settingsTweenSize = tweenService:Create(buttonsHud.settingsButton.icon, pulseTweenInfo, {
			Size = UDim2.new(1.5, 0, 1.5, 0)
		}),
		settingsTweenPosition = tweenService:Create(buttonsHud.settingsButton.icon, pulseTweenInfo, {
			Position = UDim2.new(-0.25, 0, -0.25, 0)
		}),
		spectateTweenSize = tweenService:Create(buttonsHud.spectateButton.icon, pulseTweenInfo, {
			Size = UDim2.new(1.5, 0, 1.5, 0)
		}),
		spectateTweenPosition = tweenService:Create(buttonsHud.spectateButton.icon, pulseTweenInfo, {
			Position = UDim2.new(-0.25, 0, -0.25, 0)
		})
	}
	-- hover: the icon grows, turns yellow and plays the "recharged" sound
	function module.setButtonFeedback(button)
		local icon = button.icon
		local hoverSizeTween = tweenService:Create(icon, hoverTweenInfo, {
			Size = UDim2.new(1.2, 0, 1.2, 0)
		})
		local hoverPositionTween = tweenService:Create(icon, hoverTweenInfo, {
			Position = UDim2.new(-0.1, 0, -0.1, 0)
		})
		local hovering = false
		local mouseEnterConnection = nil
		local mouseLeaveConnection = nil
		mouseEnterConnection = button.MouseEnter:Connect(function()
			if hovering == false then
				hovering = true
				hoverSizeTween:Cancel()
				hoverPositionTween:Cancel()
				hoverSizeTween = tweenService:Create(icon, hoverTweenInfo, {
					Size = UDim2.new(1.2, 0, 1.2, 0)
				})
				hoverPositionTween = tweenService:Create(icon, hoverTweenInfo, {
					Position = UDim2.new(-0.1, 0, -0.1, 0)
				})
				hoverSizeTween:Play()
				hoverPositionTween:Play()
				soundService.soundEffects.regularSoundEffects.recharged:Play()
				icon.ImageColor3 = Color3.fromRGB(255, 255, 0)
			end
		end)
		mouseLeaveConnection = button.MouseLeave:Connect(function()
			if hovering == true then
				hovering = false
				hoverSizeTween:Cancel()
				hoverPositionTween:Cancel()
				hoverSizeTween = tweenService:Create(icon, hoverTweenInfo, {
					Size = UDim2.new(1, 0, 1, 0)
				})
				hoverPositionTween = tweenService:Create(icon, hoverTweenInfo, {
					Position = UDim2.new(0, 0, 0, 0)
				})
				hoverSizeTween:Play()
				hoverPositionTween:Play()
				icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
			end
		end)
	end
	-- press feedback of one of the three buttons
	function module.activateButton(button)
		if button == buttonsHud.afkButton then
			activeTweens.afkTweenSize:Play()
			activeTweens.afkTweenPosition:Play()
		elseif button == buttonsHud.settingsButton then
			activeTweens.settingsTweenSize:Play()
			activeTweens.settingsTweenPosition:Play()
		elseif button == buttonsHud.spectateButton then
			activeTweens.spectateTweenSize:Play()
			activeTweens.spectateTweenPosition:Play()
		end
		soundService.soundEffects.regularSoundEffects.buttonClick:Play()
	end
	-- a red stain clone on the button pattern that fades out and is removed after one second
	function module.enableButton(button)
		local pattern = button.pattern
		local stain = pattern.stain:Clone()
		stain.Rotation = math.random(-360, 360)
		stain.ImageColor3 = Color3.fromRGB(255, 0, 0)
		stain.Size = UDim2.new(1.5, 0, 2, 0)
		stain.Position = UDim2.new(math.random(-40, 40) / 100, 0, math.random(-40, 40) / 100, 0)
		stain.Parent = pattern
		tweenService:Create(stain, stainFadeTweenInfo, {
			ImageTransparency = 1
		}):Play()
		debris:AddItem(stain, 1)
	end
	module.setButtonFeedback(afkButton)
	module.setButtonFeedback(spectateButton)
	module.setButtonFeedback(settingsButton)
	-- (require(script) hands this module table to the sub-modules, as in the decompiled source)
	afkModule.setAfkStuff(stats, require(script), afkButton, actionsRemote, character, contextActionService, collectionService, userInputService, buttonsHud, dataStorage)
	spectateModule.setSpectateStuff(stats, require(script), currentCamera, spectateHud, buttonsHud, spectateButton, tweenService, contextActionService, collectionService, userInputService, character, humanoid, tag, healthbarsHud, healthbars, gameOverSetting, dataStorage, regularSoundEffects)
	settingsModule.setSettingsStuff(stats, humanoid, require(script), settingsButton, settingsHud, buttonsHud, soundService, contextActionService, userInputService, dataStorage, settings, regularSoundEffects, actionsRemote, mobileButtonPositions)
	buttonsHud.Visible = true
	local selectedTagConnection = nil
	if collectionService:HasTag(character, "selected") then
		buttonsHud.Visible = false
	end
	-- the buttons stay hidden once the local character is selected
	selectedTagConnection = collectionService:GetInstanceAddedSignal("selected"):Connect(function(taggedInstance)
		if taggedInstance == character then
			buttonsHud.Visible = false
		end
	end)
end
return module
