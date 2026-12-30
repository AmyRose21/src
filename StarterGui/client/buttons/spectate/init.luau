--[[
    SPECTATOR MODE  (client side)

    Spectator HUD (hud.spectate): the "spectate" bind / main button opens the spectator panel,
    "next" / "previous" cycle through the characters tagged "in-game" that are still alive,
    "spectateReset" snaps back to the first one, and the freeCam button toggles the free camera
    (freeCam/init.luau). Every spectated character gets a "tag" clone (localStorage.tag) with its
    name, coloured red while it is tagged "exe" and hidden while it is tagged "dead". The
    module also mirrors the health bars (healthbars.setDefaultHealthbars / clearHealthbars) and
    the camera subject. buttons/init.luau calls setSpectateStuff once; the other functions are
    bound to ContextActionService or to the HUD buttons from inside it.

    setSpectateStuff(...) arguments (from the call site in buttons/init.luau):
       1  stats                 Folder        PlayerGui.stats (currentActiveDevice attribute)
       2  buttonsModule         module        require(script) of buttons/init.luau (activateButton / enableButton)
       3  currentCamera         Camera        workspace.CurrentCamera (CameraSubject)
       4  spectateHud           GuiObject     hud.spectate (previous / next / username / freeCam)
       5  buttonsHud            GuiObject     hud.buttons (its Visible property gates the spectate bind)
       6  spectateButton        ImageButton   hud.buttons.spectateButton (bind icon, MouseButton1Click)
       7  tweenService          TweenService  next / previous hover tweens
       8  contextActionService  ContextActionService (spectate, next, previous, spectateReset)
       9  collectionService     CollectionService (tags in-game / dead / exe)
      10  _                     UserInputService (unused)
      11  _                     Model         the local player's character (unused)
      12  humanoid              Humanoid      the local player's Humanoid (Died, CameraSubject fallback)
      13  tagTemplate           BillboardGui  localStorage.tag (cloned per spectated character)
      14  healthbarsHud         GuiObject     hud.healthbars (shown / hidden with the panel)
      15  healthbars            module        require(script.healthbars) (clearHealthbars / setDefaultHealthbars)
      16  gameOverSetting       BoolValue     settingsDisplay.gameOver (true = game over; passed to setFreecam)
      17  dataStorage           module        client dataStorage (requestAsset for the bind icons)
      18  regularSoundEffects    Folder        soundEffects.regularSoundEffects (hover / buttonClick sounds)

    Comments that were written in Spanish in the decompiled file were translated.
]]
local spectate = {}
function spectate.setSpectateStuff(stats, buttonsModule, currentCamera, spectateHud, buttonsHud, spectateButton, tweenService, contextActionService, collectionService, _, _, humanoid, tagTemplate, healthbarsHud, healthbars, gameOverSetting, dataStorage, regularSoundEffects)
	-- preventive clean-up of earlier binds
	contextActionService:UnbindAction("spectate")
	contextActionService:UnbindAction("next")
	contextActionService:UnbindAction("previous")
	contextActionService:UnbindAction("spectateReset")

	local previousButton = spectateHud:WaitForChild("previous")
	local nextButton = spectateHud:WaitForChild("next")
	local usernameLabel = spectateHud:WaitForChild("username")
	local freeCamButton = spectateHud:WaitForChild("freeCam")
	local hoverTweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true, 0)
	local nextButtonTween = tweenService:Create(nextButton, hoverTweenInfo, { Position = UDim2.new(0.622, 0, 0.76, 0) })
	local previousButtonTween = tweenService:Create(previousButton, hoverTweenInfo, { Position = UDim2.new(0.318, 0, 0.76, 0) })

	local freeCamModule = require(script.freeCam)
	freeCamModule.setFreecam(gameOverSetting)

	local spectateIndex = 1
	local previousButtonClickConnection = nil
	local nextButtonClickConnection = nil
	local freeCamActive = false
	local spectatablePlayers = {}
	local spectateButtonBindConnection = nil
	local spectateHudVisibleConnection = nil
	local freeCamButtonClickConnection = nil
	local humanoidDiedConnection = nil
	local playerListEmptyCheckConnection = nil
	local gameOverChangedConnection = nil
	local buttonsHudVisibleConnection = nil
	local deviceChangedConnection = nil

	local currentSpectateTargetConnections = {}

	local function cleanupSpectateTargetConnections()
		for name, connection in pairs(currentSpectateTargetConnections) do
			if connection then
				connection:Disconnect()
			end
			currentSpectateTargetConnections[name] = nil
		end
	end

	local function validateSpectateTarget(targetCharacter)
		if not targetCharacter then
			return false
		end
		if not targetCharacter:IsA("Model") then
			return false
		end
		if not targetCharacter.Parent then
			return false
		end
		if not targetCharacter:FindFirstChild("Humanoid") then
			return false
		end
		if not collectionService:HasTag(targetCharacter, "in-game") then
			return false
		end
		if collectionService:HasTag(targetCharacter, "dead") then
			return false
		end
		return true
	end

	local function updateAndSortPlayerList()
		table.clear(spectatablePlayers)

		local inGamePlayers = collectionService:GetTagged("in-game")

		for _, playerModel in pairs(inGamePlayers) do
			if validateSpectateTarget(playerModel) then
				table.insert(spectatablePlayers, playerModel)
			end
		end

		table.sort(spectatablePlayers, function(a, b)
			return a.Name < b.Name
		end)
	end

	local function emergencySpectateReset()
		spectateIndex = 1
		table.clear(spectatablePlayers)
		cleanupSpectateTargetConnections()

		if currentCamera and humanoid and humanoid.Parent and not gameOverSetting.Value then
			currentCamera.CameraSubject = humanoid
		end

		usernameLabel.Text = "N/A"
		usernameLabel.shadow.Text = "N/A"
		healthbars.clearHealthbars()

		updateAndSortPlayerList()

		if #spectatablePlayers > 0 then
			spectate.setSpectatorStuff(spectatablePlayers[1])
		else
			spectateHud.Visible = false
		end
	end

	function spectate.setSpectatorStuff(targetCharacter)
		cleanupSpectateTargetConnections()

		if not validateSpectateTarget(targetCharacter) then
			healthbars.clearHealthbars()

			if currentCamera and humanoid and humanoid.Parent then
				if not gameOverSetting.Value then
					currentCamera.CameraSubject = humanoid
				end
			end

			usernameLabel.Text = "N/A"
			usernameLabel.shadow.Text = "N/A"

			updateAndSortPlayerList()
			if #spectatablePlayers > 0 then
				spectateIndex = 1
				spectate.setSpectatorStuff(spectatablePlayers[spectateIndex])
			end
			return
		end

		healthbars.clearHealthbars()

		local isLocalPlayer = false
		if humanoid and humanoid.Parent then
			isLocalPlayer = (targetCharacter == humanoid.Parent)
		end

		pcall(function()
			if isLocalPlayer then
				healthbars.setDefaultHealthbars()
			else
				if targetCharacter and targetCharacter.Name then
					healthbars.setDefaultHealthbars(targetCharacter.Name)
				else
					healthbars.setDefaultHealthbars()
				end
			end
		end)

		if currentCamera and targetCharacter:FindFirstChild("Humanoid") then
			currentCamera.CameraSubject = targetCharacter:WaitForChild("Humanoid")
		end
		usernameLabel.Text = targetCharacter.Name
		usernameLabel.shadow.Text = targetCharacter.Name

		-- ("v4Visible" is the original table key, named after the spectator HUD parameter)
		currentSpectateTargetConnections.v4Visible = spectateHud:GetPropertyChangedSignal("Visible"):Connect(function()
			if spectateHud.Visible == false then
				cleanupSpectateTargetConnections()
			end
		end)

		currentSpectateTargetConnections.instanceDead = collectionService:GetInstanceAddedSignal("dead"):Connect(function(diedCharacter)
			if diedCharacter == targetCharacter then
				spectate.spectateNext("next", Enum.UserInputState.Begin)
			end
		end)

		currentSpectateTargetConnections.instanceNotInGame = collectionService:GetInstanceRemovedSignal("in-game"):Connect(function(leftCharacter)
			if leftCharacter == targetCharacter then
				spectate.spectateNext("next", Enum.UserInputState.Begin)
			end
		end)

		currentSpectateTargetConnections.usernameChanged = usernameLabel:GetPropertyChangedSignal("Text"):Connect(function()
			if targetCharacter and usernameLabel.Text ~= targetCharacter.Name then
				cleanupSpectateTargetConnections()
			end
		end)
	end

	local function setSpectatorTag(targetCharacter)
		if not (targetCharacter and targetCharacter:IsA("Model") and targetCharacter.Parent) then
			return
		end

		local existingTag = targetCharacter:FindFirstChild("tag")
		if existingTag then
			existingTag:Destroy()
		end

		local tagInstance = tagTemplate:Clone()
		local tagText = tagInstance.username

		local tagConnections = {}

		tagConnections.inGameRemoved = collectionService:GetInstanceRemovedSignal("in-game"):Connect(function(leftCharacter)
			if leftCharacter == targetCharacter then
				tagInstance:Destroy()
			end
		end)

		tagConnections.deadAdded = collectionService:GetInstanceAddedSignal("dead"):Connect(function(diedCharacter)
			if diedCharacter == targetCharacter then
				tagInstance.Enabled = false
			end
		end)

		tagConnections.deadRemoved = collectionService:GetInstanceRemovedSignal("dead"):Connect(function(revivedCharacter)
			if revivedCharacter == targetCharacter and collectionService:HasTag(targetCharacter, "in-game") then
				tagInstance.Enabled = true
				if collectionService:HasTag(targetCharacter, "exe") then
					tagText.TextColor3 = Color3.fromRGB(255, 0, 0)
				else
					tagText.TextColor3 = Color3.fromRGB(255, 255, 255)
				end
			end
		end)

		tagConnections.exeAdded = collectionService:GetInstanceAddedSignal("exe"):Connect(function(exeCharacter)
			if exeCharacter == targetCharacter then
				tagInstance.Enabled = true
				tagText.TextColor3 = Color3.fromRGB(255, 0, 0)
			end
		end)

		tagConnections.exeRemoved = collectionService:GetInstanceRemovedSignal("exe"):Connect(function(nonExeCharacter)
			if nonExeCharacter == targetCharacter then
				if not collectionService:HasTag(targetCharacter, "dead") then
					tagText.TextColor3 = Color3.fromRGB(255, 255, 255)
				end
			end
		end)

		tagConnections.destroying = tagInstance.Destroying:Connect(function()
			for name, connection in pairs(tagConnections) do
				if connection then
					connection:Disconnect()
					tagConnections[name] = nil
				end
			end
		end)

		tagText.Text = targetCharacter.Name
		if collectionService:HasTag(targetCharacter, "exe") then
			tagText.TextColor3 = Color3.fromRGB(255, 0, 0)
		elseif collectionService:HasTag(targetCharacter, "dead") then
			tagInstance.Enabled = false
		else
			tagText.TextColor3 = Color3.fromRGB(255, 255, 255)
		end
		tagInstance.Name = "tag"
		tagInstance.Parent = targetCharacter
	end

	function spectate.spectateNext(actionName, inputState)
		if actionName == "next" and inputState == Enum.UserInputState.Begin then
			if regularSoundEffects and regularSoundEffects.hover then
				regularSoundEffects.hover:Play()
			end
			if nextButtonTween then
				nextButtonTween:Play()
			end

			updateAndSortPlayerList()

			if #spectatablePlayers == 0 then
				spectate.setSpectatorStuff(nil)
				return
			end

			if spectateIndex < 1 or spectateIndex > #spectatablePlayers then
				spectateIndex = 1
			end

			spectateIndex = spectateIndex + 1
			if spectateIndex > #spectatablePlayers then
				spectateIndex = 1
			end

			local targetCharacter = spectatablePlayers[spectateIndex]
			if validateSpectateTarget(targetCharacter) then
				spectate.setSpectatorStuff(targetCharacter)
			else
				updateAndSortPlayerList()
				if #spectatablePlayers > 0 then
					spectateIndex = 1
					spectate.setSpectatorStuff(spectatablePlayers[spectateIndex])
				else
					spectate.setSpectatorStuff(nil)
				end
			end
		end
	end

	function spectate.spectatePrevious(actionName, inputState)
		if actionName == "previous" and inputState == Enum.UserInputState.Begin then
			if regularSoundEffects and regularSoundEffects.hover then
				regularSoundEffects.hover:Play()
			end
			if previousButtonTween then
				previousButtonTween:Play()
			end

			updateAndSortPlayerList()

			if #spectatablePlayers == 0 then
				spectate.setSpectatorStuff(nil)
				return
			end

			if spectateIndex < 1 or spectateIndex > #spectatablePlayers then
				spectateIndex = 1
			end

			spectateIndex = spectateIndex - 1
			if spectateIndex < 1 then
				spectateIndex = #spectatablePlayers
			end

			local targetCharacter = spectatablePlayers[spectateIndex]
			if validateSpectateTarget(targetCharacter) then
				spectate.setSpectatorStuff(targetCharacter)
			else
				updateAndSortPlayerList()
				if #spectatablePlayers > 0 then
					spectateIndex = #spectatablePlayers
					spectate.setSpectatorStuff(spectatablePlayers[spectateIndex])
				else
					spectate.setSpectatorStuff(nil)
				end
			end
		end
	end

	function spectate.spectateBind(actionName, inputState)
		if actionName == "spectate" and inputState == Enum.UserInputState.Begin then
			if buttonsModule then
				buttonsModule.activateButton(spectateButton)
				buttonsModule.enableButton(spectateButton)
			end

			if spectateHud.Visible == true then
				spectateHud.Visible = false
			else
				local livePlayerCount = 0
				for _, characterModel in pairs(collectionService:GetTagged("in-game")) do
					if not collectionService:HasTag(characterModel, "dead") then
						livePlayerCount = livePlayerCount + 1
					end
				end

				if livePlayerCount > 0 and (gameOverSetting and not gameOverSetting.Value) then
					spectateHud.Visible = true
				end
			end
		end
	end

	function spectate.spectateReset(actionName, inputState)
		if actionName == "spectateReset" and inputState == Enum.UserInputState.Begin then
			emergencySpectateReset()
		end
	end

	local function setButtonFeedback(button)
		if not button or not button:FindFirstChild("shadow") then
			return
		end
		local isHovering = false
		local originalTextColor = button.shadow.TextColor3
		local mouseEnterConnection, mouseLeaveConnection, ancestryChangedConnection

		mouseEnterConnection = button.MouseEnter:Connect(function()
			if not isHovering then
				isHovering = true
				button.shadow.TextColor3 = Color3.fromRGB(255, 255, 0)
			end
		end)
		mouseLeaveConnection = button.MouseLeave:Connect(function()
			if isHovering then
				isHovering = false
				if button == freeCamButton then
					if freeCamActive then
						button.shadow.TextColor3 = Color3.fromRGB(0, 255, 0)
					else
						button.shadow.TextColor3 = originalTextColor
					end
				else
					button.shadow.TextColor3 = originalTextColor
				end
			end
		end)

		if button:IsA("GuiObject") then
			ancestryChangedConnection = button.AncestryChanged:Connect(function(_, parent)
				if not parent then
					if mouseEnterConnection then
						mouseEnterConnection:Disconnect()
						mouseEnterConnection = nil
					end
					if mouseLeaveConnection then
						mouseLeaveConnection:Disconnect()
						mouseLeaveConnection = nil
					end
					if ancestryChangedConnection then
						ancestryChangedConnection:Disconnect()
						ancestryChangedConnection = nil
					end
				end
			end)
		end
	end

	local function updateSpectateButtonAndBinds()
		if buttonsHud and buttonsHud.Visible == true then
			local device = stats:GetAttribute("currentActiveDevice")
			local bindIconVisible = true
			local bindIconId = ""

			if device == "computer" then
				if dataStorage and dataStorage.requestAsset then
					local success, result = pcall(function()
						return dataStorage.requestAsset("bindIcons", "E")
					end)
					if success and result then
						bindIconId = result
					else
						bindIconVisible = false
					end
				else
					bindIconVisible = false
				end
			elseif device == "xbox" then
				if dataStorage and dataStorage.requestAsset then
					local success, result = pcall(function()
						return dataStorage.requestAsset("bindIcons", "ButtonX")
					end)
					if success and result then
						bindIconId = result
					else
						bindIconVisible = false
					end
				else
					bindIconVisible = false
				end
			elseif device == "playstation" then
				if dataStorage and dataStorage.requestAsset then
					local success, result = pcall(function()
						return dataStorage.requestAsset("bindIcons", "ButtonSquare")
					end)
					if success and result then
						bindIconId = result
					else
						bindIconVisible = false
					end
				else
					bindIconVisible = false
				end
			else
				bindIconVisible = false
			end

			if spectateButton and spectateButton.bind then
				spectateButton.bind.Visible = bindIconVisible
				if bindIconVisible and bindIconId and bindIconId ~= "" then
					spectateButton.bind.Image = "rbxassetid://" .. bindIconId
				end
			end

			if spectateButtonBindConnection then
				spectateButtonBindConnection:Disconnect()
				spectateButtonBindConnection = nil
			end
			if spectateButton then
				spectateButtonBindConnection = spectateButton.MouseButton1Click:Connect(function()
					spectate.spectateBind("spectate", Enum.UserInputState.Begin)
				end)
			end

			contextActionService:UnbindAction("spectate")
			contextActionService:BindAction("spectate", spectate.spectateBind, false, Enum.KeyCode.E, Enum.KeyCode.ButtonX)
		else
			if spectateButtonBindConnection then
				spectateButtonBindConnection:Disconnect()
				spectateButtonBindConnection = nil
			end
			contextActionService:UnbindAction("spectate")
			if spectateButton and spectateButton.bind then
				spectateButton.bind.Visible = false
			end
		end
	end

	setButtonFeedback(nextButton)
	setButtonFeedback(previousButton)
	setButtonFeedback(freeCamButton)

	if spectateHudVisibleConnection then
		spectateHudVisibleConnection:Disconnect()
		spectateHudVisibleConnection = nil
	end
	spectateHudVisibleConnection = spectateHud:GetPropertyChangedSignal("Visible"):Connect(function()
		local playerListUpdateConnections = {}
		local spectateHudCleanupConnection = nil

		if spectateHud.Visible == true then
			if healthbarsHud then
				healthbarsHud.Visible = true
			end
			if spectateButton then
				spectateButton.ImageColor3 = Color3.fromRGB(255, 255, 0)
			end

			if nextButtonClickConnection then
				nextButtonClickConnection:Disconnect()
				nextButtonClickConnection = nil
			end
			if nextButton then
				nextButtonClickConnection = nextButton.MouseButton1Click:Connect(function()
					spectate.spectateNext("next", Enum.UserInputState.Begin)
				end)
			end
			contextActionService:UnbindAction("next")
			contextActionService:BindActionAtPriority("next", spectate.spectateNext, false, 2002, Enum.KeyCode.D, Enum.KeyCode.ButtonR2, Enum.KeyCode.Right)

			if previousButtonClickConnection then
				previousButtonClickConnection:Disconnect()
				previousButtonClickConnection = nil
			end
			if previousButton then
				previousButtonClickConnection = previousButton.MouseButton1Click:Connect(function()
					spectate.spectatePrevious("previous", Enum.UserInputState.Begin)
				end)
			end
			contextActionService:UnbindAction("previous")
			contextActionService:BindActionAtPriority("previous", spectate.spectatePrevious, false, 2002, Enum.KeyCode.A, Enum.KeyCode.ButtonL2, Enum.KeyCode.Left)

			contextActionService:UnbindAction("spectateReset")
			contextActionService:BindAction("spectateReset", spectate.spectateReset, false, Enum.KeyCode.R)

			-- (both arguments are ignored: the player list is rebuilt from the tags)
			local function refreshSpectateAfterListChange(_, _)
				local previouslySpectatedCharacter = nil
				if spectatablePlayers[spectateIndex] then
					previouslySpectatedCharacter = spectatablePlayers[spectateIndex]
				end

				updateAndSortPlayerList()

				if #spectatablePlayers == 0 then
					spectate.setSpectatorStuff(nil)
					spectateHud.Visible = false
					return
				end

				local newTargetIndex = spectateIndex
				if previouslySpectatedCharacter then
					local foundOldTarget = false
					for index, playerCharacter in ipairs(spectatablePlayers) do
						if playerCharacter == previouslySpectatedCharacter then
							newTargetIndex = index
							foundOldTarget = true
							break
						end
					end
					if not foundOldTarget then
						newTargetIndex = 1
					end
				else
					newTargetIndex = 1
				end

				spectateIndex = math.max(1, math.min(newTargetIndex, #spectatablePlayers))
				pcall(function()
					if #spectatablePlayers > 0 and validateSpectateTarget(spectatablePlayers[spectateIndex]) then
						spectate.setSpectatorStuff(spectatablePlayers[spectateIndex])
					else
						emergencySpectateReset()
					end
				end)
			end

			updateAndSortPlayerList()
			if #spectatablePlayers > 0 then
				spectateIndex = 1
				spectate.setSpectatorStuff(spectatablePlayers[spectateIndex])
			else
				spectate.setSpectatorStuff(nil)
				spectateHud.Visible = false
				return
			end

			playerListUpdateConnections.inGameAdded = collectionService:GetInstanceAddedSignal("in-game"):Connect(function(joinedCharacter)
				setSpectatorTag(joinedCharacter)
				refreshSpectateAfterListChange(joinedCharacter, "joined")
			end)

			playerListUpdateConnections.deadAdded = collectionService:GetInstanceAddedSignal("dead"):Connect(function(diedCharacter)
				refreshSpectateAfterListChange(diedCharacter, "died")
			end)

			playerListUpdateConnections.deadRemoved = collectionService:GetInstanceRemovedSignal("dead"):Connect(function(revivedCharacter)
				if collectionService:HasTag(revivedCharacter, "in-game") then
					refreshSpectateAfterListChange(revivedCharacter, "revived")
				end
			end)

			playerListUpdateConnections.inGameRemoved = collectionService:GetInstanceRemovedSignal("in-game"):Connect(function(leftCharacter)
				if leftCharacter and leftCharacter:FindFirstChild("tag") then
					leftCharacter.tag:Destroy()
				end

				pcall(function()
					refreshSpectateAfterListChange(leftCharacter, "left")
				end)
			end)

			pcall(function()
				for _, playerModel in pairs(spectatablePlayers) do
					setSpectatorTag(playerModel)
				end
			end)

			if spectateHudCleanupConnection then
				spectateHudCleanupConnection:Disconnect()
				spectateHudCleanupConnection = nil
			end
			spectateHudCleanupConnection = spectateHud:GetPropertyChangedSignal("Visible"):Connect(function()
				if spectateHud.Visible == false then
					if spectateHudCleanupConnection then
						spectateHudCleanupConnection:Disconnect()
						spectateHudCleanupConnection = nil
					end
					for name, connection in pairs(playerListUpdateConnections) do
						if connection then
							connection:Disconnect()
							playerListUpdateConnections[name] = nil
						end
					end
					table.clear(spectatablePlayers)
				end
			end)
		else
			if healthbarsHud then
				healthbarsHud.Visible = false
			end
			if freeCamModule then
				freeCamModule.stopFreecam()
			end
			freeCamActive = false
			if spectateButton then
				spectateButton.ImageColor3 = Color3.fromRGB(255, 255, 255)
			end
			contextActionService:UnbindAction("next")
			contextActionService:UnbindAction("previous")
			contextActionService:UnbindAction("spectateReset")

			if gameOverSetting and not gameOverSetting.Value then
				if currentCamera and humanoid and humanoid.Parent then
					currentCamera.CameraSubject = humanoid
				end
			end

			spectateIndex = 1

			if nextButtonClickConnection then
				nextButtonClickConnection:Disconnect()
				nextButtonClickConnection = nil
			end
			if previousButtonClickConnection then
				previousButtonClickConnection:Disconnect()
				previousButtonClickConnection = nil
			end

			cleanupSpectateTargetConnections()

			for _, playerModel in pairs(collectionService:GetTagged("in-game")) do
				if playerModel and playerModel:FindFirstChild("tag") then
					playerModel.tag:Destroy()
				end
			end
		end
	end)

	if freeCamButtonClickConnection then
		freeCamButtonClickConnection:Disconnect()
		freeCamButtonClickConnection = nil
	end
	if freeCamButton then
		freeCamButtonClickConnection = freeCamButton.MouseButton1Click:Connect(function()
			freeCamActive = not freeCamActive
			if regularSoundEffects and regularSoundEffects.buttonClick then
				regularSoundEffects.buttonClick:Play()
			end

			if freeCamActive then
				if freeCamButton.shadow then
					freeCamButton.shadow.TextColor3 = Color3.fromRGB(0, 255, 0)
				end
				if freeCamModule then
					freeCamModule.startFreecam()
				end
			else
				if freeCamButton.shadow then
					freeCamButton.shadow.TextColor3 = Color3.fromRGB(255, 255, 127)
				end
				if freeCamModule then
					freeCamModule.stopFreecam()
				end
			end
		end)
	end

	-- full clean-up of every connection when the local player dies
	if humanoidDiedConnection then
		humanoidDiedConnection:Disconnect()
		humanoidDiedConnection = nil
	end
	if humanoid then
		humanoidDiedConnection = humanoid.Died:Connect(function()
			if humanoidDiedConnection then
				humanoidDiedConnection:Disconnect()
				humanoidDiedConnection = nil
			end

			-- stop the free camera if it is active
			if freeCamModule then
				freeCamModule.stopFreecam()
			end
			freeCamActive = false

			if gameOverSetting then
				gameOverSetting.Value = false
			end
			spectateHud.Visible = false

			-- unbind every ContextActionService action
			contextActionService:UnbindAction("spectate")
			contextActionService:UnbindAction("next")
			contextActionService:UnbindAction("previous")
			contextActionService:UnbindAction("spectateReset")

			-- clear the button click events
			if nextButtonClickConnection then
				nextButtonClickConnection:Disconnect()
				nextButtonClickConnection = nil
			end
			if previousButtonClickConnection then
				previousButtonClickConnection:Disconnect()
				previousButtonClickConnection = nil
			end
			if spectateButtonBindConnection then
				spectateButtonBindConnection:Disconnect()
				spectateButtonBindConnection = nil
			end

			-- hide the main button's HUD
			if buttonsHud then
				buttonsHud.Visible = false
			end
		end)
	end

	if playerListEmptyCheckConnection then
		playerListEmptyCheckConnection:Disconnect()
		playerListEmptyCheckConnection = nil
	end
	playerListEmptyCheckConnection = collectionService:GetInstanceRemovedSignal("in-game"):Connect(function()
		local livePlayerCount = 0
		for _, characterModel in pairs(collectionService:GetTagged("in-game")) do
			if not collectionService:HasTag(characterModel, "dead") then
				livePlayerCount = livePlayerCount + 1
			end
		end
		if livePlayerCount <= 0 and spectateHud.Visible == true then
			spectateHud.Visible = false
		end
	end)

	if gameOverSetting then
		if gameOverChangedConnection then
			gameOverChangedConnection:Disconnect()
			gameOverChangedConnection = nil
		end
		gameOverChangedConnection = gameOverSetting:GetPropertyChangedSignal("Value"):Connect(function()
			if gameOverSetting.Value == true then
				freeCamActive = true
				if freeCamButton and freeCamButton.shadow then
					freeCamButton.shadow.TextColor3 = Color3.fromRGB(0, 255, 0)
				end
				if spectateHud and spectateHud.Visible then
					spectateHud.Visible = false
				end
			else
				freeCamActive = false
				if freeCamButton and freeCamButton.shadow then
					freeCamButton.shadow.TextColor3 = Color3.fromRGB(255, 255, 127)
				end
			end
		end)
	end

	if buttonsHudVisibleConnection then
		buttonsHudVisibleConnection:Disconnect()
		buttonsHudVisibleConnection = nil
	end
	if buttonsHud then
		buttonsHudVisibleConnection = buttonsHud:GetPropertyChangedSignal("Visible"):Connect(updateSpectateButtonAndBinds)
	end

	if deviceChangedConnection then
		deviceChangedConnection:Disconnect()
		deviceChangedConnection = nil
	end
	if stats then
		deviceChangedConnection = stats:GetAttributeChangedSignal("currentActiveDevice"):Connect(updateSpectateButtonAndBinds)
	end

	updateSpectateButtonAndBinds()
end
return spectate
