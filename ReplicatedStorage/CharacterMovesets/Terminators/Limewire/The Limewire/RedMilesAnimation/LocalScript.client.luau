-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

tweenservice = game:GetService("TweenService")
tweeninfo1 = TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
tweeninfo2 = TweenInfo.new(2, Enum.EasingStyle.Linear)
script.Parent.PlayAnim.OnClientEvent:Connect(function() -- line: 5
    tweenservice:Create(script.Parent.Frame, tweeninfo1, {
        Position = UDim2.new(0, 0, 0, 0)
    }):Play()
    task.wait(0.25)
    tweenservice:Create(script.Parent.Frame.Frame.TextLabel, tweeninfo2, {
        TextTransparency = 0
    }):Play()
    task.wait(2)
    tweenservice:Create(script.Parent.Frame.Frame, tweeninfo2, {
        BackgroundTransparency = 1
    }):Play()
    tweenservice:Create(script.Parent.Frame.Frame.TextLabel, tweeninfo2, {
        TextTransparency = 1
    }):Play()
end)
