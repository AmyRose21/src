--!nonstrict
--@gameripper665
--[[
    Crosshairs.Lua
    This module creates and handles the crosshairs. 
    It creates a crosshair for abilities that require it and then destroys it when it needs to.
]]

-- Top
local module = {}

-- Services
local Players = game:GetService("Players")

-- Reference
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local client = playerGui:FindFirstChild("client")
local gui = playerGui:FindFirstChild("gui")
local hud = gui:FindFirstChild("hud")

-- Modules
local dataStorage = require(client:WaitForChild("dataStorage")) 

-- Internal
function module.createCrosshair(crosshairName: string)
	local crosshair = Instance.new("ImageLabel")
	crosshair.Name = "crosshair"
	crosshair.ScaleType = Enum.ScaleType.Fit
	crosshair.BackgroundTransparency = 1
    crosshair.Image = "rbxassetid://" .. dataStorage.requestAsset("crosshairs", crosshairName, 1)
    crosshair.Position = dataStorage.requestAsset("crosshairs", crosshairName, 2)
    crosshair.Size = dataStorage.requestAsset("crosshairs", crosshairName, 3)
	crosshair.Parent = hud
end

function module.destroyAllCrosshairs()
	for _, child in pairs(hud:GetChildren()) do
		if child.Name == "crosshair" then
			child:Destroy()
		end
	end
end 

return module