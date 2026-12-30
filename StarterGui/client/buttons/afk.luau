--[[
    AFK BUTTON  (client side)

    AFK toggle of the HUD buttons (hud.buttons.afkButton). While the buttons HUD is visible the
    "afk" action is bound (Q / ButtonY and the button's click): a player who can play is put in
    AFK ("addAfk"), a player already in AFK (no "canPlay" tag on the character) is taken out
    ("removeAfk"); the button icon turns yellow and the "afkMessage" label appears while AFK.
    A short task after wiring mirrors the server state once (the tag may still be replicating).
    The module is required and called by buttons/init.luau; nothing else uses it.

    setAfkStuff(...) arguments (from the call site in buttons/init.luau):
       1  stats                  Folder        PlayerGui.stats (currentActiveDevice attribute)
       2  buttonsModule          module        require(script) of buttons/init.luau (activateButton / enableButton)
       3  afkButton              ImageButton   hud.buttons.afkButton (icon colour, bind icon, MouseButton1Click)
       4  actionsRemote          RemoteEvent   remotes.actions (FireServer "addAfk" / "removeAfk")
       5  character              Model         the local player's character ("canPlay" tag)
       6  contextActionService   ContextActionService (bind / unbind "afk")
       7  collectionService      CollectionService ("canPlay" tag)
       8  _                      UserInputService (unused)
       9  buttonsHud             GuiObject     hud.buttons (afkMessage child, Visible, Destroying)
      10  dataStorage            module        client dataStorage (requestAsset for the bind icons)

    Comments that were written in Spanish in the decompiled file were translated.
]]
return {
	setAfkStuff = function(stats, buttonsModule, afkButton, actionsRemote, character, contextActionService, collectionService, _, buttonsHud, dataStorage)
		-- [FIX MEMORY LEAK] preventive clean-up
		contextActionService:UnbindAction("afk")

		local afkMessage = buttonsHud:WaitForChild("afkMessage")
		local buttonClickConnection = nil
		local buttonsHudVisibleConnection = nil
		local deviceChangedConnection = nil

		-- [FIX] clean-up when the GUI is destroyed (death / restart)
		local destroyConnection = nil
		destroyConnection = buttonsHud.Destroying:Connect(function()
			if destroyConnection then
				destroyConnection:Disconnect()
				destroyConnection = nil
			end
			contextActionService:UnbindAction("afk")
		end)

		-- [NEW: INITIAL VISUAL UPDATE]
		-- Check whether the server removed the "canPlay" tag from us (meaning we are AFK)
		task.spawn(function()
			-- wait a little so the tag replicates from the server to the client
			task.wait(0.5)

			-- if the character exists and does NOT have "canPlay", the player is AFK
			if character and character.Parent and not collectionService:HasTag(character, "canPlay") then
				afkButton.ImageColor3 = Color3.fromRGB(255, 255, 0) -- yellow (active)
				afkMessage.Visible = true
			else
				afkButton.ImageColor3 = Color3.fromRGB(255, 255, 255) -- white (inactive)
				afkMessage.Visible = false
			end
		end)

		-- never called
		local function setAfkVisual(imageColor3, visible)
			afkButton.ImageColor3 = imageColor3
			afkMessage.Visible = visible
		end

		local function onAfkAction(actionName, inputState)
			if actionName == "afk" and inputState == Enum.UserInputState.Begin then
				-- [FIX] make sure the GUI still exists before acting
				if not afkButton or not afkButton.Parent or not afkMessage.Parent then
					return
				end

				buttonsModule.activateButton(afkButton)
				buttonsModule.enableButton(afkButton)

				-- if the player can play, put them in AFK
				if collectionService:HasTag(character, "canPlay") then
					afkButton.ImageColor3 = Color3.fromRGB(255, 255, 0)
					afkMessage.Visible = true
					actionsRemote:FireServer("addAfk")
					return
				end

				-- if the player can NOT play (already AFK), take them out of AFK
				if not collectionService:HasTag(character, "canPlay") then
					afkButton.ImageColor3 = Color3.fromRGB(255, 255, 255)
					afkMessage.Visible = false
					actionsRemote:FireServer("removeAfk")
				end
			end
		end

		local function updateAfkBinds()
			if buttonsHud.Visible == true then
				if stats:GetAttribute("currentActiveDevice") == "computer" then
					afkButton.bind.Visible = true
					afkButton.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "Q")
				elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
					afkButton.bind.Visible = true
					afkButton.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonY")
				elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
					afkButton.bind.Visible = true
					afkButton.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonTriangle")
				elseif stats:GetAttribute("currentActiveDevice") == "mobile" then
					afkButton.bind.Visible = false
				end
				buttonClickConnection = afkButton.MouseButton1Click:Connect(function()
					onAfkAction("afk", Enum.UserInputState.Begin)
				end)
				contextActionService:BindAction("afk", onAfkAction, false, Enum.KeyCode.Q, Enum.KeyCode.ButtonY)
				return
			end
			if buttonClickConnection ~= nil then
				buttonClickConnection:Disconnect()
				buttonClickConnection = nil
			end
			contextActionService:UnbindAction("afk")
		end
		buttonsHudVisibleConnection = buttonsHud:GetPropertyChangedSignal("Visible"):Connect(updateAfkBinds)
		deviceChangedConnection = stats:GetAttributeChangedSignal("currentActiveDevice"):Connect(updateAfkBinds)
		updateAfkBinds()
	end
}
