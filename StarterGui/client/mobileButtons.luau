--[[
    MOBILE BUTTONS  (client side)

    Factory for the touch buttons of the mobile HUD. Every button is a clone of
    hud.abilities.abilitiesScreen.templateButton carrying the given ability icon; its
    Size / Position come from dataStorage ("mobileButtons", positionName, 1 / 2), except
    "jumpButton" which copies the default TouchGui jump button. Unless disabled, a press
    enlarges the icon and a release restores it with two 0.05 s tweens.
    Required by init.client.luau and by every module that creates a mobile button (downed,
    revive, playerList, animator/movement, abilities/init and the ability modules).

    createMobileButton(...) arguments (from the callers above):
      name             string     name given to the cloned frame (e.g. "revive", "grabPunch")
      iconName         string     ability icon asset name (dataStorage "abilityIcons")
      positionName     string     layout name ("button3", "reviveButton", ... or "jumpButton")
      visible          boolean    initial Visible state of the clone
      parent           Instance   parent of the clone (nil = abilitiesScreen.mobile)
      returnButton     boolean    true = return the cloned frame, otherwise nothing is returned
      pressAnimation   boolean    nil / true = connect the press / release tweens, false = skip them
    getJumpButton() returns PlayerGui.TouchGui.TouchControlFrame.JumpButton (nil without TouchGui).

    changeMobileButton(button, positionName), setMobileButton(name, action) and
    setAllMobileButtons(folder, action) ("remove" / "hide" / "show") are exported but no
    client module calls them.
]]
local mobileButtons = {}

-- Services
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

-- Reference
local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer.PlayerGui
local client = playerGui:FindFirstChild("client")
local gui = playerGui:FindFirstChild("gui")
local guiHud = gui:FindFirstChild("hud")
local abilitiesHud = guiHud:FindFirstChild("abilities")
local abilitiesScreen = abilitiesHud:WaitForChild("abilitiesScreen")
local mobile = abilitiesScreen:WaitForChild("mobile")
local templateButton = abilitiesScreen:WaitForChild("templateButton")

-- Modules
local dataStorage = require(client:WaitForChild("dataStorage"))

-- Internal
function mobileButtons.getJumpButton()
	local touchGui = playerGui:FindFirstChild("TouchGui")
	if touchGui ~= nil then
		return (touchGui:WaitForChild("TouchControlFrame"):WaitForChild("JumpButton"))
	end

	return
end

function mobileButtons.createMobileButton(name, iconName, positionName, visible, parent, returnButton, pressAnimation)
	local mobileButton = templateButton:Clone()
	local buttonImage = mobileButton:WaitForChild("button")
	mobileButton.Name = name

	buttonImage.Image = "rbxassetid://" .. dataStorage.requestAsset("abilityIcons", iconName)
	buttonImage.HoverImage = "rbxassetid://" .. dataStorage.requestAsset("abilityIcons", iconName)
	buttonImage.PressedImage = "rbxassetid://" .. dataStorage.requestAsset("abilityIcons", iconName)

	if positionName ~= "jumpButton" then
		mobileButton.Size = dataStorage.requestAsset("mobileButtons", positionName, 1)
		mobileButton.Position = dataStorage.requestAsset("mobileButtons", positionName, 2)
	else
		local jumpButton = mobileButtons.getJumpButton()
		local jumpButtonSize = jumpButton.Size
		local jumpButtonPosition = jumpButton.Position
		mobileButton.Size = jumpButtonSize
		mobileButton.Position = jumpButtonPosition
	end

	mobileButton.Visible = visible

	if parent == nil then
		mobileButton.Parent = mobile
	else
		mobileButton.Parent = parent
	end

	if pressAnimation ~= false then
		local imageSize = buttonImage.Size
		local imagePosition = buttonImage.Position
		local tweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
		local enlargeTween = TweenService:Create(buttonImage, tweenInfo, {
			Size = UDim2.new(1.2, 0, 1.2, 0)
		})
		local restoreSizeTween = TweenService:Create(buttonImage, tweenInfo, {
			Size = imageSize
		})
		local shiftTween = TweenService:Create(buttonImage, tweenInfo, {
			Position = UDim2.new(-0.1, 0, -0.1, 0)
		})
		local restorePositionTween = TweenService:Create(buttonImage, tweenInfo, {
			Position = imagePosition
		})
		local mouseDownConnection = nil
		local mouseUpConnection = nil
		mouseDownConnection = buttonImage.MouseButton1Down:Connect(function()
			restoreSizeTween:Cancel()
			restorePositionTween:Cancel()
			buttonImage.Size = imageSize
			buttonImage.Position = imagePosition
			enlargeTween:Play()
			shiftTween:Play()
		end)
		mouseUpConnection = buttonImage.MouseButton1Up:Connect(function()
			enlargeTween:Cancel()
			shiftTween:Cancel()
			restoreSizeTween:Play()
			restorePositionTween:Play()
		end)
	end
	if returnButton == true then
		return mobileButton
	else
		return
	end
end

function mobileButtons.changeMobileButton(button, positionName)
	button.Size = dataStorage.requestAsset("mobileButtons", positionName, 1)
	button.Position = dataStorage.requestAsset("mobileButtons", positionName, 2)
end

function mobileButtons.setMobileButton(name, action)
	if mobile:FindFirstChild(name) then
		if action == "remove" then
			mobile[name]:Destroy()
			return
		elseif action == "hide" then
			mobile[name].Visible = false
			return
		elseif action == "show" then
			mobile[name].Visible = true
		end
	end
end

function mobileButtons.setAllMobileButtons(folder, action)
	for _, button in pairs(folder:GetChildren()) do
		if action == "remove" then
			button:Destroy()
		elseif action == "hide" then
			button.Visible = false
		elseif action == "show" then
			button.Visible = true
		end
	end
end

return mobileButtons
