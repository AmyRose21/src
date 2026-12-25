-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

local TweenService = game:GetService("TweenService")

poisonblur = script.PoisonBlur
poisoncolor = script.PoisonColor
player = game.Players.LocalPlayer
script.RemoteEvent.OnClientEvent:Connect(function(p1) -- line: 6
    -- upvalues: TweenService (copy)
    if p1 == true then
        poisonblur.Size = 0
        poisoncolor.Contrast = 0
        poisoncolor.Brightness = 0
        poisoncolor.Saturation = 0
        poisoncolor.TintColor = Color3.new(1, 1, 1)
        poisonblur.Parent = game.Lighting
        poisoncolor.Parent = game.Lighting

        local tween = TweenService:Create(poisonblur, TweenInfo.new(0.5), {
            Size = 100
        })
        local tween2 = TweenService:Create(poisoncolor, TweenInfo.new(0.5), {
            Contrast = 1,
            Saturation = -1,
            Brightness = -0.5,
            TintColor = Color3.fromRGB(87, 0, 130)
        })

        tween:Play()
        tween2:Play()
    elseif p1 == false then
        local tween = TweenService:Create(poisonblur, TweenInfo.new(1), {
            Size = 0
        })
        local tween2 = TweenService:Create(poisoncolor, TweenInfo.new(1), {
            Contrast = 0,
            Saturation = 0,
            Brightness = 0,
            TintColor = Color3.fromRGB(255, 255, 255)
        })

        tween:Play()
        tween2:Play()
    end
end)
