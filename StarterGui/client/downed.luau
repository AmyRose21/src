--[[
    DOWNED SYSTEM  (client side)

    Watches the local player's health and blood values and drives the "downed" state:
    reaching 0 health with blood left shows hud.downed (the PC bind image or the mobile
    button) and binds the Space / ButtonA "downed" action. Pressing it enlarges the bind
    image and raises a boost flag that the animator reads to speed up the crawl.
    init.client.luau calls setDownedSystem once at startup; animator/shortcuts.luau uses
    requestBoosted / setBoostedStatus while the player is downed.

    setDownedSystem(...) arguments (from init.client.luau):
      localPlayer          Player        the local player (its Name identifies the display folder)
      _                    Model         the local player's character (not used here)
      humanoid             Humanoid      character.Humanoid (Died unbinds the action)
      displayPlayers       Folder        ReplicatedStorage.displayPlayers (ChildAdded starts the watch)
      stats                Folder        PlayerGui.stats (attributes: isDowned / isDead / playerOffset / currentActiveDevice)
      downedHud            Instance      hud.downed (regular.bind is the PC bind image)
      tweenService         TweenService
      _                    UserInputService (not used here)
      contextActionService ContextActionService (BindActionAtPriority / UnbindAction "downed")
      animatorScript       ModuleScript  script.animator (its shortcuts module: setDefaultOffset)
      mobileButtons        module        client mobileButtons (createMobileButton)
      dataStorage          module        client dataStorage (requestAsset for the bind icons)
]]
local downed = {}

function downed.setDownedSystem(localPlayer, _, humanoid, displayPlayers, stats, downedHud, tweenService, _, contextActionService, animatorScript, mobileButtons, dataStorage)
	local animatorShortcuts = require(animatorScript.shortcuts)
	local regular = downedHud:WaitForChild("regular")
	local bind = regular:WaitForChild("bind")
	local restingBindLayout = {
		bind.Size,
		bind.Position
	}
	local pressedBindLayout = {
		UDim2.new(0.11, 0, 0.106, 0),
		UDim2.new(0.445, 0, 0.801, 0)
	}
	local bindTween = nil
	local tweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local boosted = false
	local visibilityChangedConnection = nil
	local childAddedConnection = nil
	local diedConnection = nil
	local buttonClickConnection = nil
	local mobileDownedButton = mobileButtons.createMobileButton("move", "downed", "reviveButton", false, downedHud, true)

	function downed.requestBoosted()
		return boosted
	end

	function downed.setBoostedStatus(boostedStatus)
		boosted = boostedStatus
	end

	local function downedMovement(actionName, inputState)
		if actionName == "downed" then
			if inputState == Enum.UserInputState.Begin then
				bindTween = tweenService:Create(bind, tweenInfo, {
					Size = pressedBindLayout[1],
					Position = pressedBindLayout[2]
				})
				if boosted == false then
					boosted = true
				end
			elseif inputState == Enum.UserInputState.End then
				bindTween = tweenService:Create(bind, tweenInfo, {
					Size = restingBindLayout[1],
					Position = restingBindLayout[2]
				})
			end
			if bindTween ~= nil then
				bindTween:Play()
			end
		end
	end

	visibilityChangedConnection = downedHud:GetPropertyChangedSignal("Visible"):Connect(function()
		if downedHud.Visible == true then
			if stats:GetAttribute("currentActiveDevice") == "mobile" then
				mobileDownedButton.Visible = true
			else
				regular.Visible = true
				if stats:GetAttribute("currentActiveDevice") == "computer" then
					bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "space")
				elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
					bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonA")
				elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
					bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCross")
				end
			end
			buttonClickConnection = mobileDownedButton.button.MouseButton1Click:Connect(function()
				downedMovement("downed", Enum.UserInputState.Begin)
			end)
			contextActionService:BindActionAtPriority("downed", downedMovement, false, 2002, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
			return
		else
			if downedHud.Visible == false then
				regular.Visible = false
				mobileDownedButton.Visible = false
				if buttonClickConnection ~= nil then
					buttonClickConnection:Disconnect()
					buttonClickConnection = nil
				end
				contextActionService:UnbindAction("downed")
			end
			return
		end
	end)

	childAddedConnection = displayPlayers.ChildAdded:Connect(function(child)
		if child.Name == localPlayer.Name then
			childAddedConnection:Disconnect()
			childAddedConnection = nil
			local health = child:WaitForChild("health")
			local blood = child:WaitForChild("blood")
			local healthChangedConnection = nil
			local bloodChangedConnection = nil
			local function checkStats()
				-- [S62 · KC "false note"] If this runner is inside ILLUSION (Amy's King Crimson), bringing her
				-- health to 0 does NOT down her: the clone is the one that falls. The server (StandPowers) sets
				-- the mark on this player's runner folder (the parent of the health value). (translated from Spanish)
				if health.Parent ~= nil and health.Parent:GetAttribute("KCPhantom") == true then
					return
				end
				if health.Value <= 0 and blood.Value > 0 and stats:GetAttribute("isDowned") == false then
					stats:SetAttribute("isDowned", true)
					stats:SetAttribute("isDead", false)
					downedHud.Visible = true
					stats:SetAttribute("playerOffset", -4)
					return
				elseif health.Value > 0 and stats:GetAttribute("isDowned") == true then
					stats:SetAttribute("isDowned", false)
					stats:SetAttribute("isDead", false)
					downedHud.Visible = false
					animatorShortcuts.setDefaultOffset()
					return
				else
					if health.Value <= 0 and blood.Value <= 0 then
						stats:SetAttribute("isDowned", false)
						stats:SetAttribute("isDead", true)
						downedHud.Visible = false
						stats:SetAttribute("playerOffset", -4)
					end
					return
				end
			end
			healthChangedConnection = health:GetPropertyChangedSignal("Value"):Connect(checkStats)
			bloodChangedConnection = blood:GetPropertyChangedSignal("Value"):Connect(function()
				checkStats()
				if blood.Value <= 80 and downedHud.Visible == true then
					downedHud.Visible = false
					contextActionService:UnbindAction("downed")
				end
			end)
		end
	end)

	diedConnection = humanoid.Died:Connect(function()
		diedConnection:Disconnect()
		diedConnection = nil
		contextActionService:UnbindAction("downed")
	end)
end

return downed
