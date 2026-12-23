-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}

-- Services
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

-- Reference
local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer.PlayerGui
local client = playerGui:FindFirstChild("client")
local gui = playerGui:FindFirstChild("gui")
local guiHud = gui:FindFirstChild("hud")
local abiltiesHud = guiHud:FindFirstChild("abilities")
local l_abilitiesScreen_0 = abiltiesHud:WaitForChild("abilitiesScreen")
local l_mobile_0 = l_abilitiesScreen_0:WaitForChild("mobile")
local l_templateButton_0 = l_abilitiesScreen_0:WaitForChild("templateButton")

-- Modules
local dataStorage = require(client:WaitForChild("dataStorage"))

-- Internal
function v0.getJumpButton()
    local l_TouchGui_0 = playerGui:FindFirstChild("TouchGui")
    if l_TouchGui_0 ~= nil then
        return (l_TouchGui_0:WaitForChild("TouchControlFrame"):WaitForChild("JumpButton"))
    end

    return
end

function v0.createMobileButton(v9, v10, v11, v12, v13, v14, v15)
    local v16 = l_templateButton_0:Clone()
    local l_button_0 = v16:WaitForChild("button")
    v16.Name = v9

    l_button_0.Image = "rbxassetid://" .. dataStorage.requestAsset("abilityIcons", v10)
    l_button_0.HoverImage = "rbxassetid://" .. dataStorage.requestAsset("abilityIcons", v10)
    l_button_0.PressedImage = "rbxassetid://" .. dataStorage.requestAsset("abilityIcons", v10)

    if v11 ~= "jumpButton" then
        v16.Size = dataStorage.requestAsset("mobileButtons", v11, 1)
        v16.Position = dataStorage.requestAsset("mobileButtons", v11, 2)
    else
        local v18 = v0.getJumpButton()
        local l_Size_0 = v18.Size
        local l_Position_0 = v18.Position
        v16.Size = l_Size_0
        v16.Position = l_Position_0
    end

    v16.Visible = v12

    if v13 == nil then
        v16.Parent = l_mobile_0
    else
        v16.Parent = v13
    end

    if v15 ~= false then
        local l_Size_1 = l_button_0.Size
        local l_Position_1 = l_button_0.Position
        local v23 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
        local v24 = TweenService:Create(l_button_0, v23, {
            Size = UDim2.new(1.2, 0, 1.2, 0)
        })
        local v25 = TweenService:Create(l_button_0, v23, {
            Size = l_Size_1
        })
        local v26 = TweenService:Create(l_button_0, v23, {
            Position = UDim2.new(-0.1, 0, -0.1, 0)
        })
        local v27 = TweenService:Create(l_button_0, v23, {
            Position = l_Position_1
        })
        local v28 = nil
        local v29 = nil
        v28 = l_button_0.MouseButton1Down:Connect(function()
            v25:Cancel()
            v27:Cancel()
            l_button_0.Size = l_Size_1
            l_button_0.Position = l_Position_1
            v24:Play()
            v26:Play()
        end)
        v29 = l_button_0.MouseButton1Up:Connect(function()
            v24:Cancel()
            v26:Cancel()
            v25:Play()
            v27:Play()
        end)
    end
    if v14 == true then
        return v16
    else
        return
    end
end

function v0.changeMobileButton(v30, v31)
    v30.Size = dataStorage.requestAsset("mobileButtons", v31, 1)
    v30.Position = dataStorage.requestAsset("mobileButtons", v31, 2)
end

function v0.setMobileButton(v32, v33)
    if l_mobile_0:FindFirstChild(v32) then
        if v33 == "remove" then
            l_mobile_0[v32]:Destroy()
            return
        elseif v33 == "hide" then
            l_mobile_0[v32].Visible = false
            return
        elseif v33 == "show" then
            l_mobile_0[v32].Visible = true
        end
    end
end

function v0.setAllMobileButtons(v34, v35)
    for _, v37 in pairs(v34:GetChildren()) do
        if v35 == "remove" then
            v37:Destroy()
        elseif v35 == "hide" then
            v37.Visible = false
        elseif v35 == "show" then
            v37.Visible = true
        end
    end
end

return v0