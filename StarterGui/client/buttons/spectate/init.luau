local v0 = {}
v0.setSpectateStuff = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, _, _, v12, v13, v14, v15, v16, v17, v18)
    
    -- [FIX INICIO] Limpieza preventiva de binds anteriores
    v8:UnbindAction("spectate")
    v8:UnbindAction("next")
    v8:UnbindAction("previous")
    v8:UnbindAction("spectateReset")
    -- [FIX FIN]

	local l_previous_0 = v4:WaitForChild("previous")
	local l_next_0 = v4:WaitForChild("next")
	local l_username_0 = v4:WaitForChild("username")
	local l_freeCam_0 = v4:WaitForChild("freeCam")
	local v23_tweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true, 0)
	local v24_nextButtonTween = v7:Create(l_next_0, v23_tweenInfo, { Position = UDim2.new(0.622, 0, 0.76, 0) })
	local v25_prevButtonTween = v7:Create(l_previous_0, v23_tweenInfo, { Position = UDim2.new(0.318, 0, 0.76, 0) })

	local v26_freeCamModule = require(script.freeCam)
	v26_freeCamModule.setFreecam(v16) 

	local v27_spectateIndex = 1
	local v28_prevButtonClickConn = nil
	local v29_nextButtonClickConn = nil
	local v30_isFreeCamActive = false
	local v31_spectatablePlayers = {} 
	local v32_spectateButtonBindConn = nil
	local v33_spectateUIVisibleConn = nil
	local v34_freeCamButtonClickConn = nil
	local v35_localPlayerDiedConn = nil
	local v36_playerListEmptyCheckConn = nil 
	local v37_externalFreeCamChangedConn = nil
	local v38_mainSpectateButtonVisibleConn = nil
	local v39_deviceChangedConn = nil

	local currentSpectateTargetConnections = {}

	local function cleanupSpectateTargetConnections()
		for name, conn in pairs(currentSpectateTargetConnections) do
			if conn then conn:Disconnect() end
			currentSpectateTargetConnections[name] = nil
		end
	end

	local function validateSpectateTarget(targetCharacter)
		if not targetCharacter then return false end
		if not targetCharacter:IsA("Model") then return false end
		if not targetCharacter.Parent then return false end
		if not targetCharacter:FindFirstChild("Humanoid") then return false end
		if not v9:HasTag(targetCharacter, "in-game") then return false end
		if v9:HasTag(targetCharacter, "dead") then return false end
		return true
	end

	local function updateAndSortPlayerList()
		table.clear(v31_spectatablePlayers)

		local inGamePlayers = v9:GetTagged("in-game")

		for _, playerModel in pairs(inGamePlayers) do
			if validateSpectateTarget(playerModel) then
				table.insert(v31_spectatablePlayers, playerModel)
			end
		end

		table.sort(v31_spectatablePlayers, function(a,b) return a.Name < b.Name end)
	end

	local function emergencySpectateReset()
		v27_spectateIndex = 1
		table.clear(v31_spectatablePlayers)
		cleanupSpectateTargetConnections()

		if v3 and v12 and v12.Parent and not v16.Value then
			v3.CameraSubject = v12
		end

		l_username_0.Text = "N/A"
		l_username_0.shadow.Text = "N/A"
		v15.clearHealthbars()

		updateAndSortPlayerList()

		if #v31_spectatablePlayers > 0 then
			v0.setSpectatorStuff(v31_spectatablePlayers[1])
		else
			v4.Visible = false
		end
	end

	v0.setSpectatorStuff = function(v40_targetCharacter)
		cleanupSpectateTargetConnections() 

		if not validateSpectateTarget(v40_targetCharacter) then
			v15.clearHealthbars()

			if v3 and v12 and v12.Parent then 
				if not v16.Value then 
					v3.CameraSubject = v12 
				end
			end

			l_username_0.Text = "N/A"
			l_username_0.shadow.Text = "N/A"

			updateAndSortPlayerList()
			if #v31_spectatablePlayers > 0 then
				v27_spectateIndex = 1
				v0.setSpectatorStuff(v31_spectatablePlayers[v27_spectateIndex])
			end
			return
		end

		v15.clearHealthbars()

		local isLocalPlayer = false
		if v12 and v12.Parent then 
			isLocalPlayer = (v40_targetCharacter == v12.Parent)
		end
		
		pcall(function()
			if isLocalPlayer then
				v15.setDefaultHealthbars() 
			else 
				if v40_targetCharacter and v40_targetCharacter.Name then
					v15.setDefaultHealthbars(v40_targetCharacter.Name) 
				else
					v15.setDefaultHealthbars() 
				end
			end 	
		end)

		if v3 and v40_targetCharacter:FindFirstChild("Humanoid") then
			v3.CameraSubject = v40_targetCharacter:WaitForChild("Humanoid")
		end
		l_username_0.Text = v40_targetCharacter.Name
		l_username_0.shadow.Text = v40_targetCharacter.Name

		currentSpectateTargetConnections.v4Visible = v4:GetPropertyChangedSignal("Visible"):Connect(function()
			if v4.Visible == false then
				cleanupSpectateTargetConnections()
			end
		end)

		currentSpectateTargetConnections.instanceDead = v9:GetInstanceAddedSignal("dead"):Connect(function(v49_charDied)
			if v49_charDied == v40_targetCharacter then
				v0.spectateNext("next", Enum.UserInputState.Begin) 
			end
		end)

		currentSpectateTargetConnections.instanceNotInGame = v9:GetInstanceRemovedSignal("in-game"):Connect(function(v50_charLeft)
			if v50_charLeft == v40_targetCharacter then
				v0.spectateNext("next", Enum.UserInputState.Begin) 
			end
		end)

		currentSpectateTargetConnections.usernameChanged = l_username_0:GetPropertyChangedSignal("Text"):Connect(function()
			if v40_targetCharacter and l_username_0.Text ~= v40_targetCharacter.Name then 
				cleanupSpectateTargetConnections()
			end
		end)
	end

	local function v61_setSpectatorTag(v51_targetCharacter)
		if not (v51_targetCharacter and v51_targetCharacter:IsA("Model") and v51_targetCharacter.Parent) then return end

		local existingTag = v51_targetCharacter:FindFirstChild("tag")
		if existingTag then existingTag:Destroy() end

		local v52_tagInstance = v13:Clone() 
		local l_username_1_tagText = v52_tagInstance.username

		local tagConnections = {}

		tagConnections.inGameRemoved = v9:GetInstanceRemovedSignal("in-game"):Connect(function(v58_charLeft)
			if v58_charLeft == v51_targetCharacter then
				v52_tagInstance:Destroy() 
			end
		end)

		tagConnections.deadAdded = v9:GetInstanceAddedSignal("dead"):Connect(function(v59_charDied)
			if v59_charDied == v51_targetCharacter then
				v52_tagInstance.Enabled = false
			end
		end)

		tagConnections.deadRemoved = v9:GetInstanceRemovedSignal("dead"):Connect(function(v59_charRevived) 
			if v59_charRevived == v51_targetCharacter and v9:HasTag(v51_targetCharacter, "in-game") then
				v52_tagInstance.Enabled = true
				if v9:HasTag(v51_targetCharacter, "exe") then
					l_username_1_tagText.TextColor3 = Color3.fromRGB(255, 0, 0)
				else
					l_username_1_tagText.TextColor3 = Color3.fromRGB(255, 255, 255) 
				end
			end
		end)

		tagConnections.exeAdded = v9:GetInstanceAddedSignal("exe"):Connect(function(v60_charIsExe)
			if v60_charIsExe == v51_targetCharacter then
				v52_tagInstance.Enabled = true 
				l_username_1_tagText.TextColor3 = Color3.fromRGB(255, 0, 0)
			end
		end)

		tagConnections.exeRemoved = v9:GetInstanceRemovedSignal("exe"):Connect(function(v60_charNotExe)
			if v60_charNotExe == v51_targetCharacter then
				if not v9:HasTag(v51_targetCharacter, "dead") then 
					l_username_1_tagText.TextColor3 = Color3.fromRGB(255, 255, 255) 
				end
			end
		end)

		tagConnections.destroying = v52_tagInstance.Destroying:Connect(function()
			for name, conn in pairs(tagConnections) do
				if conn then conn:Disconnect() tagConnections[name] = nil end
			end
		end)

		l_username_1_tagText.Text = v51_targetCharacter.Name
		if v9:HasTag(v51_targetCharacter, "exe") then
			l_username_1_tagText.TextColor3 = Color3.fromRGB(255, 0, 0)
		elseif v9:HasTag(v51_targetCharacter, "dead") then
			v52_tagInstance.Enabled = false
		else
			l_username_1_tagText.TextColor3 = Color3.fromRGB(255, 255, 255) 
		end
		v52_tagInstance.Name = "tag"
		v52_tagInstance.Parent = v51_targetCharacter
	end

	v0.spectateNext = function(v62_actionName, v63_inputState)
		if v62_actionName == "next" and v63_inputState == Enum.UserInputState.Begin then
			if v18 and v18.hover then v18.hover:Play() end
			if v24_nextButtonTween then v24_nextButtonTween:Play() end

			updateAndSortPlayerList()

			if #v31_spectatablePlayers == 0 then
				v0.setSpectatorStuff(nil)
				return
			end

			if v27_spectateIndex < 1 or v27_spectateIndex > #v31_spectatablePlayers then
				v27_spectateIndex = 1
			end

			v27_spectateIndex = v27_spectateIndex + 1
			if v27_spectateIndex > #v31_spectatablePlayers then
				v27_spectateIndex = 1 
			end

			local targetPlayer = v31_spectatablePlayers[v27_spectateIndex]
			if validateSpectateTarget(targetPlayer) then
				v0.setSpectatorStuff(targetPlayer)
			else
				updateAndSortPlayerList()
				if #v31_spectatablePlayers > 0 then
					v27_spectateIndex = 1
					v0.setSpectatorStuff(v31_spectatablePlayers[v27_spectateIndex])
				else
					v0.setSpectatorStuff(nil)
				end
			end
		end
	end

	v0.spectatePrevious = function(v64_actionName, v65_inputState)
		if v64_actionName == "previous" and v65_inputState == Enum.UserInputState.Begin then
			if v18 and v18.hover then v18.hover:Play() end
			if v25_prevButtonTween then v25_prevButtonTween:Play() end

			updateAndSortPlayerList()

			if #v31_spectatablePlayers == 0 then
				v0.setSpectatorStuff(nil)
				return
			end

			if v27_spectateIndex < 1 or v27_spectateIndex > #v31_spectatablePlayers then
				v27_spectateIndex = 1
			end

			v27_spectateIndex = v27_spectateIndex - 1
			if v27_spectateIndex < 1 then
				v27_spectateIndex = #v31_spectatablePlayers 
			end

			local targetPlayer = v31_spectatablePlayers[v27_spectateIndex]
			if validateSpectateTarget(targetPlayer) then
				v0.setSpectatorStuff(targetPlayer)
			else
				updateAndSortPlayerList()
				if #v31_spectatablePlayers > 0 then
					v27_spectateIndex = #v31_spectatablePlayers
					v0.setSpectatorStuff(v31_spectatablePlayers[v27_spectateIndex])
				else
					v0.setSpectatorStuff(nil)
				end
			end
		end
	end

	v0.spectateBind = function(v66_actionName, v67_inputState)
		if v66_actionName == "spectate" and v67_inputState == Enum.UserInputState.Begin then
			if v2 then 
				v2.activateButton(v6)
				v2.enableButton(v6)
			end

			if v4.Visible == true then
				v4.Visible = false
			else
				local livePlayerCount = 0
				for _, char_model in pairs(v9:GetTagged("in-game")) do
					if not v9:HasTag(char_model, "dead") then
						livePlayerCount = livePlayerCount + 1
					end
				end

				if livePlayerCount > 0 and (v16 and not v16.Value) then 
					v4.Visible = true
				end
			end
		end
	end

	v0.spectateReset = function(v_actionName, v_inputState)
		if v_actionName == "spectateReset" and v_inputState == Enum.UserInputState.Begin then
			emergencySpectateReset()
		end
	end

	local function v73_setButtonFeedback(v68_button)
		if not v68_button or not v68_button:FindFirstChild("shadow") then return end 
		local isHovering = false
		local originalTextColor = v68_button.shadow.TextColor3
		local connMouseEnter, connMouseLeave, connAncestryChanged

		connMouseEnter = v68_button.MouseEnter:Connect(function()
			if not isHovering then
				isHovering = true
				v68_button.shadow.TextColor3 = Color3.fromRGB(255, 255, 0) 
			end
		end)
		connMouseLeave = v68_button.MouseLeave:Connect(function()
			if isHovering then
				isHovering = false
				if v68_button == l_freeCam_0 then 
					if v30_isFreeCamActive then
						v68_button.shadow.TextColor3 = Color3.fromRGB(0, 255, 0) 
					else
						v68_button.shadow.TextColor3 = originalTextColor
					end
				else
					v68_button.shadow.TextColor3 = originalTextColor
				end
			end
		end)

		if v68_button:IsA("GuiObject") then
			connAncestryChanged = v68_button.AncestryChanged:Connect(function(_, parent)
				if not parent then 
					if connMouseEnter then connMouseEnter:Disconnect() connMouseEnter = nil end
					if connMouseLeave then connMouseLeave:Disconnect() connMouseLeave = nil end
					if connAncestryChanged then connAncestryChanged:Disconnect() connAncestryChanged = nil end
				end
			end)
		end
	end

	local function v74_updateSpectateButtonAndBinds()
		if v5 and v5.Visible == true then 
			local device = v1:GetAttribute("currentActiveDevice")
			local bindIconVisible = true
			local bindIconId = ""

			if device == "computer" then
				if v17 and v17.requestAsset then
					local success, result = pcall(function()
						return v17.requestAsset("bindIcons", "E")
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
				if v17 and v17.requestAsset then
					local success, result = pcall(function()
						return v17.requestAsset("bindIcons", "ButtonX")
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
				if v17 and v17.requestAsset then
					local success, result = pcall(function()
						return v17.requestAsset("bindIcons", "ButtonSquare")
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

			if v6 and v6.bind then
				v6.bind.Visible = bindIconVisible
				if bindIconVisible and bindIconId and bindIconId ~= "" then 
					v6.bind.Image = "rbxassetid://" .. bindIconId 
				end
			end

			if v32_spectateButtonBindConn then v32_spectateButtonBindConn:Disconnect() v32_spectateButtonBindConn = nil end
			if v6 then
				v32_spectateButtonBindConn = v6.MouseButton1Click:Connect(function()
					v0.spectateBind("spectate", Enum.UserInputState.Begin)
				end)
			end

			v8:UnbindAction("spectate") 
			v8:BindAction("spectate", v0.spectateBind, false, Enum.KeyCode.E, Enum.KeyCode.ButtonX)
		else 
			if v32_spectateButtonBindConn then v32_spectateButtonBindConn:Disconnect() v32_spectateButtonBindConn = nil end
			v8:UnbindAction("spectate")
			if v6 and v6.bind then v6.bind.Visible = false end
		end
	end

	v73_setButtonFeedback(l_next_0)
	v73_setButtonFeedback(l_previous_0)
	v73_setButtonFeedback(l_freeCam_0)

	if v33_spectateUIVisibleConn then v33_spectateUIVisibleConn:Disconnect() v33_spectateUIVisibleConn = nil end 
	v33_spectateUIVisibleConn = v4:GetPropertyChangedSignal("Visible"):Connect(function()
		local playerListUpdateConnections = {} 
		local v4_visibility_cleanup_conn = nil 

		if v4.Visible == true then
			if v14 then v14.Visible = true end
			if v6 then v6.ImageColor3 = Color3.fromRGB(255, 255, 0) end

			if v29_nextButtonClickConn then v29_nextButtonClickConn:Disconnect() v29_nextButtonClickConn = nil end
			if l_next_0 then
				v29_nextButtonClickConn = l_next_0.MouseButton1Click:Connect(function()
					v0.spectateNext("next", Enum.UserInputState.Begin)
				end)
			end
			v8:UnbindAction("next")
			v8:BindActionAtPriority("next", v0.spectateNext, false, 2002, Enum.KeyCode.D, Enum.KeyCode.ButtonR2, Enum.KeyCode.Right)

			if v28_prevButtonClickConn then v28_prevButtonClickConn:Disconnect() v28_prevButtonClickConn = nil end
			if l_previous_0 then
				v28_prevButtonClickConn = l_previous_0.MouseButton1Click:Connect(function()
					v0.spectatePrevious("previous", Enum.UserInputState.Begin)
				end)
			end
			v8:UnbindAction("previous")
			v8:BindActionAtPriority("previous", v0.spectatePrevious, false, 2002, Enum.KeyCode.A, Enum.KeyCode.ButtonL2, Enum.KeyCode.Left)

			v8:UnbindAction("spectateReset")
			v8:BindAction("spectateReset", v0.spectateReset, false, Enum.KeyCode.R)

			local function refreshSpectateAfterListChange(affectedPlayer, actionType) 
				local previouslySpectatedCharacter = nil
				if v31_spectatablePlayers[v27_spectateIndex] then
					previouslySpectatedCharacter = v31_spectatablePlayers[v27_spectateIndex]
				end

				updateAndSortPlayerList()

				if #v31_spectatablePlayers == 0 then
					v0.setSpectatorStuff(nil)
					v4.Visible = false 
					return
				end

				local newTargetIndex = v27_spectateIndex
				if previouslySpectatedCharacter then
					local foundOldTarget = false
					for i, plrChar in ipairs(v31_spectatablePlayers) do
						if plrChar == previouslySpectatedCharacter then
							newTargetIndex = i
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
				
				v27_spectateIndex = math.max(1, math.min(newTargetIndex, #v31_spectatablePlayers))
				pcall(function()
					if #v31_spectatablePlayers > 0 and validateSpectateTarget(v31_spectatablePlayers[v27_spectateIndex]) then
						v0.setSpectatorStuff(v31_spectatablePlayers[v27_spectateIndex])
					else 
						emergencySpectateReset()
					end
				end)
			end

			updateAndSortPlayerList() 
			if #v31_spectatablePlayers > 0 then
				v27_spectateIndex = 1 
				v0.setSpectatorStuff(v31_spectatablePlayers[v27_spectateIndex])
			else
				v0.setSpectatorStuff(nil) 
				v4.Visible = false 
				return 
			end

			playerListUpdateConnections.inGameAdded = v9:GetInstanceAddedSignal("in-game"):Connect(function(v82_charJoined)
				v61_setSpectatorTag(v82_charJoined)
				refreshSpectateAfterListChange(v82_charJoined, "joined")
			end)

			playerListUpdateConnections.deadAdded = v9:GetInstanceAddedSignal("dead"):Connect(function(v83_charDied)
				refreshSpectateAfterListChange(v83_charDied, "died")
			end)

			playerListUpdateConnections.deadRemoved = v9:GetInstanceRemovedSignal("dead"):Connect(function(v86_charRevived) 
				if v9:HasTag(v86_charRevived, "in-game") then 
					refreshSpectateAfterListChange(v86_charRevived, "revived")
				end
			end)
			
			playerListUpdateConnections.inGameRemoved = v9:GetInstanceRemovedSignal("in-game"):Connect(function(v87_charLeft) 
				if v87_charLeft and v87_charLeft:FindFirstChild("tag") then
					v87_charLeft.tag:Destroy()
				end
				
				pcall(function()
					refreshSpectateAfterListChange(v87_charLeft, "left")
				end)
			end)
			
			pcall(function()
				for _, playerModel in pairs(v31_spectatablePlayers) do 
					v61_setSpectatorTag(playerModel)
				end
			end)

			if v4_visibility_cleanup_conn then v4_visibility_cleanup_conn:Disconnect() v4_visibility_cleanup_conn = nil end
			v4_visibility_cleanup_conn = v4:GetPropertyChangedSignal("Visible"):Connect(function()
				if v4.Visible == false then 
					if v4_visibility_cleanup_conn then v4_visibility_cleanup_conn:Disconnect() v4_visibility_cleanup_conn = nil end
					for name, conn in pairs(playerListUpdateConnections) do
						if conn then conn:Disconnect() playerListUpdateConnections[name] = nil end
					end
					table.clear(v31_spectatablePlayers) 
				end
			end)

		else 
			if v14 then v14.Visible = false end
			if v26_freeCamModule then v26_freeCamModule.stopFreecam() end
			v30_isFreeCamActive = false 
			if v6 then v6.ImageColor3 = Color3.fromRGB(255, 255, 255) end
			v8:UnbindAction("next")
			v8:UnbindAction("previous")
			v8:UnbindAction("spectateReset")

			if v16 and not v16.Value then 
				if v3 and v12 and v12.Parent then 
					v3.CameraSubject = v12 
				end
			end

			v27_spectateIndex = 1 

			if v29_nextButtonClickConn then v29_nextButtonClickConn:Disconnect() v29_nextButtonClickConn = nil end
			if v28_prevButtonClickConn then v28_prevButtonClickConn:Disconnect() v28_prevButtonClickConn = nil end

			cleanupSpectateTargetConnections() 

			for _, playerModel in pairs(v9:GetTagged("in-game")) do 
				if playerModel and playerModel:FindFirstChild("tag") then
					playerModel.tag:Destroy()
				end
			end
		end
	end)

	if v34_freeCamButtonClickConn then v34_freeCamButtonClickConn:Disconnect() v34_freeCamButtonClickConn = nil end
	if l_freeCam_0 then
		v34_freeCamButtonClickConn = l_freeCam_0.MouseButton1Click:Connect(function()
			v30_isFreeCamActive = not v30_isFreeCamActive 
			if v18 and v18.buttonClick then v18.buttonClick:Play() end

			if v30_isFreeCamActive then 
				if l_freeCam_0.shadow then l_freeCam_0.shadow.TextColor3 = Color3.fromRGB(0, 255, 0) end
				if v26_freeCamModule then v26_freeCamModule.startFreecam() end
			else 
				if l_freeCam_0.shadow then l_freeCam_0.shadow.TextColor3 = Color3.fromRGB(255, 255, 127) end
				if v26_freeCamModule then v26_freeCamModule.stopFreecam() end
			end
		end)
	end

    -- [FIX INICIO] Limpieza completa de todas las conexiones al morir
	if v35_localPlayerDiedConn then v35_localPlayerDiedConn:Disconnect() v35_localPlayerDiedConn = nil end
	if v12 then  -- v12 is actually the Humanoid in this module scope
		v35_localPlayerDiedConn = v12.Died:Connect(function()
			if v35_localPlayerDiedConn then v35_localPlayerDiedConn:Disconnect() v35_localPlayerDiedConn = nil end 
			
            -- Detener freecam si está activa
			if v26_freeCamModule then v26_freeCamModule.stopFreecam() end
			v30_isFreeCamActive = false 
			
			if v16 then v16.Value = false end
			v4.Visible = false 
            
            -- Desvincular todas las acciones de CAS
			v8:UnbindAction("spectate")
			v8:UnbindAction("next")
			v8:UnbindAction("previous")
			v8:UnbindAction("spectateReset")
			
            -- Limpiar eventos de clic de botones
			if v29_nextButtonClickConn then v29_nextButtonClickConn:Disconnect() v29_nextButtonClickConn = nil end
			if v28_prevButtonClickConn then v28_prevButtonClickConn:Disconnect() v28_prevButtonClickConn = nil end
            if v32_spectateButtonBindConn then v32_spectateButtonBindConn:Disconnect() v32_spectateButtonBindConn = nil end
            
            -- Ocultar botón principal
			if v5 then v5.Visible = false end 
		end)
	end
    -- [FIX FIN]

	if v36_playerListEmptyCheckConn then v36_playerListEmptyCheckConn:Disconnect() v36_playerListEmptyCheckConn = nil end
	v36_playerListEmptyCheckConn = v9:GetInstanceRemovedSignal("in-game"):Connect(function()
		local livePlayerCount = 0
		for _, char_model in pairs(v9:GetTagged("in-game")) do
			if not v9:HasTag(char_model, "dead") then
				livePlayerCount = livePlayerCount + 1
			end
		end
		if livePlayerCount <= 0 and v4.Visible == true then
			v4.Visible = false
		end
	end)

	if v16 then 
		if v37_externalFreeCamChangedConn then v37_externalFreeCamChangedConn:Disconnect() v37_externalFreeCamChangedConn = nil end
		v37_externalFreeCamChangedConn = v16:GetPropertyChangedSignal("Value"):Connect(function()
			if v16.Value == true then 
				v30_isFreeCamActive = true
				if l_freeCam_0 and l_freeCam_0.shadow then l_freeCam_0.shadow.TextColor3 = Color3.fromRGB(0, 255, 0) end
				if v4 and v4.Visible then
					v4.Visible = false 
				end
			else 
				v30_isFreeCamActive = false
				if l_freeCam_0 and l_freeCam_0.shadow then 
					l_freeCam_0.shadow.TextColor3 = Color3.fromRGB(255,255,127) 
				end
			end
		end)
	end

	if v38_mainSpectateButtonVisibleConn then v38_mainSpectateButtonVisibleConn:Disconnect() v38_mainSpectateButtonVisibleConn = nil end
	if v5 then 
		v38_mainSpectateButtonVisibleConn = v5:GetPropertyChangedSignal("Visible"):Connect(v74_updateSpectateButtonAndBinds)
	end

	if v39_deviceChangedConn then v39_deviceChangedConn:Disconnect() v39_deviceChangedConn = nil end
	if v1 then 
		v39_deviceChangedConn = v1:GetAttributeChangedSignal("currentActiveDevice"):Connect(v74_updateSpectateButtonAndBinds)
	end

	v74_updateSpectateButtonAndBinds() 
end
return v0