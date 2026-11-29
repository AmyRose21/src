--!strict
--@localonex
--[[
	This handles the character info you can see on the wall in the lobby,
	pretty simple gui handling here.
]]

-- Services 
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local Players = game:GetService("Players")

-- Reference
local player = Players.LocalPlayer
local client = StarterGui:FindFirstChild("client")
local soundEffects = SoundService:WaitForChild("soundEffects")
local regularSoundEffects = soundEffects:WaitForChild("regularSoundEffects")
local gameFolder = workspace:WaitForChild("game")
local characterInfo = gameFolder:WaitForChild("characterInfo")

-- Dependancies
local dataStorage = require(client:FindFirstChild("dataStorage"))

local module = {}

-- Internal
task.spawn(function()
	local playerGui = player:WaitForChild("PlayerGui") 
	local mainGui = playerGui:WaitForChild("gui")
	local hudFrame = mainGui:WaitForChild("hud")
	local infoHud = hudFrame:WaitForChild("info")
	local selectionHud = hudFrame:WaitForChild("selection") 
	local mainFrame = infoHud:WaitForChild("frame")
	local bgFrame = mainFrame:WaitForChild("background")
	local bgParallax = bgFrame:WaitForChild("parallax")
	local characterFrame = mainFrame:WaitForChild("character")
	local characterIcon = characterFrame:WaitForChild("icon")
	local close = infoHud:WaitForChild("close")
	local abilitiesFrame = mainFrame:WaitForChild("abilities")
	local guiFrame = characterInfo:WaitForChild("gui")
	local charactersFrame = guiFrame:WaitForChild("characters")
	
	local tweenInfo = TweenInfo.new(25, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local parallaxTween = TweenService:Create(bgParallax, tweenInfo, { Position = UDim2.new(-1, 0, 0, 0) }) 

	for _, charFrame in pairs(charactersFrame:GetChildren()) do
		if charFrame.ClassName == "Frame" then
			local charButton = charFrame:WaitForChild("button") do
				local mouseEntered = false
				charButton.MouseEnter:Connect(function() 
					if mouseEntered == false then
						mouseEntered = true
						charButton.ImageColor3 = Color3.fromRGB(255, 255, 0)
					end
				end)

				charButton.MouseLeave:Connect(function()
					if mouseEntered == true then
						mouseEntered = false
						charButton.ImageColor3 = Color3.fromRGB(255, 255, 255)
					end
				end)

				charButton.MouseButton1Click:Connect(function()
					regularSoundEffects.buttonClick:Play()

					local charAbilitiesFrame = abilitiesFrame:WaitForChild(charFrame.Name)
					if charAbilitiesFrame.Visible == true then
						charAbilitiesFrame.Visible = false
						infoHud.Visible = false
						return
					end 

					charAbilitiesFrame.Visible = true
					infoHud.Visible = true
					characterFrame.Text = string.upper(charFrame.Name)
					characterIcon.Image = `rbxassetid://{dataStorage.requestAsset("characterIcons", charFrame.Name, 1)}`

					for _, ability in pairs(abilitiesFrame:GetChildren()) do
						if charFrame.Name ~= ability.Name then
							ability.Visible = false
						end
					end 
				end)
			end
		end
	end

	close.MouseButton1Click:Connect(function() 
		if infoHud.Visible == true then
			infoHud.Visible = false
		end

		regularSoundEffects.buttonClick:Play()
	end)

	selectionHud:GetPropertyChangedSignal("Visible"):Connect(function()  
		if selectionHud.Visible == true then
			infoHud.Visible = false
		end
	end)

	parallaxTween.Changed:Connect(function()  
		if parallaxTween.PlaybackState == Enum.PlaybackState.Completed then
			bgParallax.Position = UDim2.new(0, 0, 0, 0)
			parallaxTween:Play()
		end
	end)

	parallaxTween:Play()
end)

return module