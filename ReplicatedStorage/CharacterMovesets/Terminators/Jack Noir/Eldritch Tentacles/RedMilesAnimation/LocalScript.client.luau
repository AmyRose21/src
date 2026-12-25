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
plr = game.Players.LocalPlayer
game:GetService("RunService").RenderStepped:Connect(function() -- line: 20
    local n1 = 50000

    for _, child in pairs(workspace.Hitboxes:GetChildren()) do
        if child.Name == "Tendril" then
            local HumanoidRootPart = plr.Character.HumanoidRootPart

            if child.Target.Value == HumanoidRootPart and (child.Position - HumanoidRootPart.Position).Magnitude <= n1 then
                n1 = (child.Position - HumanoidRootPart.Position).Magnitude
            end
        end
    end

    if n1 <= 200 then
        script.Parent.Vignette.ImageTransparency = n1 / 200
    else
        script.Parent.Vignette.ImageTransparency = 1
    end
end)
