--[[
    PLAYER LIST  (client side)

    Builds the Tab / mobile "ping" button list of every player from the displayStats
    folder (name, ping, character icon, admin fake name), switches from the lobby list
    to the in-game list once the local player is morphed and hides the other players'
    identities during a blackout. StarterGui/client/init.client.luau calls
    setPlayerList once during the client set-up.

    setPlayerList(...) arguments (from StarterGui/client/init.client.luau):
      localPlayer           Player              the local player (its entry gets a red background)
      character             Model               the local player's character (morphed checks)
      players               Players             the Players service (UserId of every listed player)
      userInputService      UserInputService    TouchEnabled shows the mobile ping button
      collectionService     CollectionService   character / exe / blackout / morphed tags
      contextActionService  ContextActionService binds the "menu" action to Tab / DPadUp
      displayStats          Folder              ReplicatedStorage.displayStats (one child per listed player)
      playerListHud         Instance            hud.playerList (list, ingameList)
      dataStorage           module              client dataStorage (requestAsset)
      mobileButtons         module              client mobileButtons (createMobileButton)
      hud                   Instance            hud (parent of the mobile ping button)
      spectateHud           Instance            hud.spectate
      selectionHud          Instance            hud.selection
]]
return {
	setPlayerList = function(localPlayer, character, players, userInputService, collectionService, contextActionService, displayStats, playerListHud, dataStorage, mobileButtons, hud, spectateHud, selectionHud)
		local listTemplate = playerListHud.list:WaitForChild("template")
		local characterNames = dataStorage.requestAsset("characters", "names")
		local mobilePingButton = mobileButtons.createMobileButton("pingButton", "ping", "pingButton", false, hud, true)
		local pingButtonGui = mobilePingButton.button
		local displayStatsChildAddedConnection = nil
		local pingButtonConnection = nil
		local morphedAddedConnection = nil
		local spectateVisibilityConnection = nil
		local selectionVisibilityConnection = nil
		-- ping colour per ping range: { { x, y }, colour, upper bound (ms) }
		local pingColors = {
			good = { { 204, 364 }, Color3.fromRGB(0, 255, 0), 100 },
			fine = { { 124, 164 }, Color3.fromRGB(170, 255, 0), 200 },
			mid = { { 244, 164 }, Color3.fromRGB(255, 255, 0), 250 },
			bad = { { 364, 4 }, Color3.fromRGB(255, 135, 49), 300 },
			horrible = { { 764, 204 }, Color3.fromRGB(255, 0, 0), nil }
		}
		local function setPingColor(listEntry, ping)
			if not listEntry or not listEntry:FindFirstChild("ping") then
				return
			end
			local pingLabel = listEntry.ping
			if ping <= pingColors.good[3] then
				pingLabel.TextColor3 = pingColors.good[2]
				return
			elseif pingColors.good[3] < ping and ping <= pingColors.fine[3] then
				pingLabel.TextColor3 = pingColors.fine[2]
				return
			elseif pingColors.fine[3] < ping and ping <= pingColors.mid[3] then
				pingLabel.TextColor3 = pingColors.mid[2]
				return
			elseif pingColors.mid[3] < ping and ping <= pingColors.bad[3] then
				pingLabel.TextColor3 = pingColors.bad[2]
				return
			else
				if pingColors.bad[3] < ping then
					pingLabel.TextColor3 = pingColors.horrible[2]
				end
				return
			end
		end
		local function createListEntry(playerStats)
			if not playerStats or not playerStats.Name then
				return
			end
			local workspaceCharacter = workspace:WaitForChild(playerStats.Name, 5)
			if workspaceCharacter ~= nil then
				local player = players:WaitForChild(playerStats.Name)
				if not player then
					return
				end
				local listEntry = listTemplate:Clone()
				local pingValue = playerStats:WaitForChild("ping")
				-- the "device" and "character" values are only waited for
				local _ = playerStats:WaitForChild("device")
				local _ = playerStats:WaitForChild("character")
				local adminSettings = playerStats:FindFirstChild("adminSettings")
				local matchedCharacterName = nil
				local pingChangedConnection = nil
				local blackoutAddedConnection = nil
				local characterParentConnection = nil
				local fakeUsernameConnection = nil
				local playerStatsDestroyingConnection = nil
				listEntry.Name = playerStats.Name
				if listEntry:FindFirstChild("username") then
					listEntry.username.Text = playerStats.Name
				end
				if listEntry:FindFirstChild("ping") and pingValue then
					listEntry.ping.Text = pingValue.Value .. " ms"
				end
				listEntry.Visible = true
				if listEntry:FindFirstChild("character") and player and player.UserId then
					listEntry.character.Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. player.UserId .. "&width=420&height=420&format=png"
				end
				if adminSettings ~= nil then
					local fakeUsername = adminSettings:WaitForChild("fakeUsername")
					if fakeUsername.Value ~= "" and listEntry:FindFirstChild("username") then
						listEntry.username.Text = fakeUsername.Value
					end
					fakeUsernameConnection = fakeUsername:GetPropertyChangedSignal("Value"):Connect(function()
						if #collectionService:GetTagged("blackout") <= 0 and listEntry:FindFirstChild("username") then
							if fakeUsername.Value ~= "" then
								listEntry.username.Text = fakeUsername.Value
								return
							else
								listEntry.username.Text = playerStats.Name
							end
						end
					end)
				end
				if playerStats.Name == localPlayer.Name and listEntry:FindFirstChild("background") then
					listEntry.background.ImageColor3 = Color3.fromRGB(150, 0, 0)
				end
				listEntry.Parent = playerListHud.list
				if playerStats.Name == localPlayer.Name and listEntry:FindFirstChild("background") then
					listEntry.background.ImageColor3 = Color3.fromRGB(170, 0, 0)
				end
				if characterNames then
					for _, characterName in pairs(characterNames) do
						if collectionService:HasTag(workspaceCharacter, characterName) then
							matchedCharacterName = characterName
							local characterIcon = dataStorage.requestAsset("characterIcons", characterName, 1)
							local iconSize = dataStorage.requestAsset("playerListIconStats", characterName, 1)
							local iconPosition = dataStorage.requestAsset("playerListIconStats", characterName, 2)
							if characterIcon and listEntry:FindFirstChild("character") then
								listEntry.character.Image = "rbxassetid://" .. characterIcon
							end
							if iconSize and listEntry:FindFirstChild("character") then
								listEntry.character.Size = iconSize
							end
							if iconPosition and listEntry:FindFirstChild("character") then
								listEntry.character.Position = iconPosition
							end
							listEntry.Parent = playerListHud.ingameList
						else
							-- The decompiled file declares the two tag connections twice: the unused
							-- holders below and the copies inside the following block, which the
							-- callbacks close over. Both are kept.
							local _characterTagAddedConnection = nil
							local _exeTagAddedConnection = nil
							do
								local characterTagAddedConnection, exeTagAddedConnection = _characterTagAddedConnection, _exeTagAddedConnection
								characterTagAddedConnection = collectionService:GetInstanceAddedSignal(characterName):Connect(function(taggedInstance)
									if taggedInstance == workspaceCharacter then
										characterTagAddedConnection:Disconnect()
										characterTagAddedConnection = nil
										matchedCharacterName = characterName

										local _, characterIcon = pcall(function()
											return dataStorage.requestAsset("characterIcons", matchedCharacterName, 1)
										end)

										local _, iconSize = pcall(function()
											return dataStorage.requestAsset("playerListIconStats", characterName, 1)
										end)

										local _, iconPosition = pcall(function()
											return dataStorage.requestAsset("playerListIconStats", characterName, 2)
										end)

										if characterIcon and listEntry:FindFirstChild("character") then
											listEntry.character.Image = "rbxassetid://" .. characterIcon
										end

										if iconSize and listEntry:FindFirstChild("character") then
											listEntry.character.Size = iconSize
										end

										if iconPosition and listEntry:FindFirstChild("character") then
											listEntry.character.Position = iconPosition
										end

										listEntry.Parent = playerListHud.ingameList
									end
								end)
								exeTagAddedConnection = collectionService:GetInstanceAddedSignal("exe"):Connect(function(taggedInstance)
									if taggedInstance == workspaceCharacter then
										exeTagAddedConnection:Disconnect()
										exeTagAddedConnection = nil
										if matchedCharacterName ~= nil then
											local exeIcon = dataStorage.requestAsset("characterIcons", matchedCharacterName, 2)
											if exeIcon and listEntry:FindFirstChild("character") then
												listEntry.character.Image = "rbxassetid://" .. exeIcon
											end
										end
									end
								end)
							end
						end
					end
				end
				setPingColor(listEntry, pingValue.Value)
				pingChangedConnection = pingValue:GetPropertyChangedSignal("Value"):Connect(function()
					setPingColor(listEntry, pingValue.Value)
					if listEntry:FindFirstChild("ping") then
						listEntry.ping.Text = pingValue.Value .. " ms"
					end
				end)
				-- stored but never disconnected (kept from the decompiled file)
				blackoutAddedConnection = collectionService:GetInstanceAddedSignal("blackout"):Connect(function(_)
					if playerStats.Name ~= localPlayer.Name then
						if listEntry and listEntry:FindFirstChild("character") then
							listEntry.character.ImageColor3 = Color3.fromRGB(0, 0, 0)
						end

						if listEntry and listEntry:FindFirstChild("username") then
							listEntry.username.Text = "???"
						end
					end
					local blackoutRemovedConnection = nil
					blackoutRemovedConnection = collectionService:GetInstanceRemovedSignal("blackout"):Connect(function(_)
						blackoutRemovedConnection:Disconnect()
						blackoutRemovedConnection = nil
						if listEntry and listEntry:FindFirstChild("character") then
							listEntry.character.ImageColor3 = Color3.fromRGB(255, 255, 255)
						end
						if listEntry and listEntry:FindFirstChild("username") then
							listEntry.username.Text = playerStats.Name
						end
					end)
				end)
				characterParentConnection = workspaceCharacter:GetPropertyChangedSignal("Parent"):Connect(function()
					if workspaceCharacter.Parent == nil then
						if characterParentConnection then
							characterParentConnection:Disconnect()
							characterParentConnection = nil
						end
						if playerStatsDestroyingConnection then
							playerStatsDestroyingConnection:Disconnect()
							playerStatsDestroyingConnection = nil
						end
						if pingChangedConnection then
							pingChangedConnection:Disconnect()
							pingChangedConnection = nil
						end
						if fakeUsernameConnection ~= nil then
							fakeUsernameConnection:Disconnect()
							fakeUsernameConnection = nil
						end
						if listEntry then
							listEntry:Destroy()
						end
						createListEntry(playerStats)
					end
				end)
				playerStatsDestroyingConnection = playerStats.Destroying:Connect(function()
					if characterParentConnection then
						characterParentConnection:Disconnect()
						characterParentConnection = nil
					end
					if playerStatsDestroyingConnection then
						playerStatsDestroyingConnection:Disconnect()
						playerStatsDestroyingConnection = nil
					end
					if pingChangedConnection then
						pingChangedConnection:Disconnect()
						pingChangedConnection = nil
					end
					if fakeUsernameConnection ~= nil then
						fakeUsernameConnection:Disconnect()
						fakeUsernameConnection = nil
					end
					if listEntry then
						listEntry:Destroy()
					end
				end)
				return
			else
				return
			end
		end
		local function togglePlayerList(actionName, inputState)
			if actionName == "menu" and inputState == Enum.UserInputState.Begin and selectionHud.Visible == false then
				if playerListHud.Visible == false then
					playerListHud.Visible = true
					return
				else
					playerListHud.Visible = false
				end
			end
		end
		for _, playerStats in pairs(displayStats:GetChildren()) do
			createListEntry(playerStats)
		end
		if userInputService.TouchEnabled then
			mobilePingButton.Visible = true
		end
		contextActionService:BindActionAtPriority("menu", togglePlayerList, false, 2002, Enum.KeyCode.Tab, Enum.KeyCode.DPadUp)
		displayStatsChildAddedConnection = displayStats.ChildAdded:Connect(function(playerStats)
			createListEntry(playerStats)
		end)
		pingButtonConnection = pingButtonGui.MouseButton1Click:Connect(function()
			if Enum.UserInputState.Begin == Enum.UserInputState.Begin and selectionHud.Visible == false then
				if playerListHud.Visible == false then
					playerListHud.Visible = true
					return
				else
					playerListHud.Visible = false
				end
			end
		end)
		morphedAddedConnection = collectionService:GetInstanceAddedSignal("morphed"):Connect(function(morphedCharacter)
			if morphedCharacter == character then
				playerListHud.list.Visible = false
				playerListHud.ingameList.Visible = true
				-- The decompiled file declares this connection twice: an unused holder and the
				-- copy inside the following block, which the callback closes over. Both are kept.
				local _morphedRemovedConnection = nil
				do
					local morphedRemovedConnection = _morphedRemovedConnection
					morphedRemovedConnection = collectionService:GetInstanceRemovedSignal("morphed"):Connect(function(removedInstance)
						if removedInstance == character then
							playerListHud.list.Visible = true
							playerListHud.ingameList.Visible = false
							morphedRemovedConnection:Disconnect()
							morphedRemovedConnection = nil
						end
					end)
				end
			end
		end)
		spectateVisibilityConnection = spectateHud:GetPropertyChangedSignal("Visible"):Connect(function()
			if spectateHud.Visible == true then
				playerListHud.list.Visible = false
				playerListHud.ingameList.Visible = true
				return
			else
				if not collectionService:HasTag(character, "morphed") then
					playerListHud.list.Visible = true
					playerListHud.ingameList.Visible = false
				end
				return
			end
		end)
		selectionVisibilityConnection = selectionHud:GetPropertyChangedSignal("Visible"):Connect(function()
			if selectionHud.Visible == true then
				playerListHud.Visible = false
			end
		end)
	end
}
