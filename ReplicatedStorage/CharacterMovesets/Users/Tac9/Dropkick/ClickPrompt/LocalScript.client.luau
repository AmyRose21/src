-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

player = game.Players.LocalPlayer
tweenservice = game:GetService("TweenService")

local t1 = {
    "rbxassetid://128772082212527",
    "rbxassetid://72360395745305",
    "rbxassetid://85883663662459",
    "rbxassetid://83547825859981",
    "rbxassetid://132172853569330",
    "rbxassetid://99146923197932",
    "rbxassetid://133489567269255",
    "rbxassetid://139323309453493",
    "rbxassetid://73660125227691",
    "rbxassetid://109791169944848",
    "rbxassetid://118902034627722",
    "rbxassetid://139393269086126"
}

if player.PlayerGui.LobbyGUI.Device.Value == "Mobile" then
    script.Parent.Frame.Visible = false
    script.Parent.MobileFrame.Visible = true
end

chargebar = script.Parent.ChargeFrame.ChargeBar
chargelevel = 0
task.spawn(function() -- line: 31
    -- upvalues: t1 (copy)
    while true do
        for _, v1 in pairs(t1) do
            chargebar.ChargeCosmetic.Image = v1
            task.wait(0.05)
        end
    end
end)
player.Character.Stats.Variables.Velocity.Changed:Connect(function(p1) -- line: 40
    chargelevel = math.clamp(math.round(p1 / player.Character.Stats.Variables.MaxVelocity.Value * 100), 0, 100)
    chargebar.Charge.Size = UDim2.new((100 - chargelevel) / 100, 0, 1, 0)

    if not (chargelevel >= 100) then
        return
    end

    chargebar.Charged:Play()
    chargebar.Bar.Image = chargebar.Bar:GetAttribute("FullCharge")
    chargebar.FlashBar.Visible = true
    tweenservice:Create(chargebar.FlashBar, TweenInfo.new(0.25, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0, true), {
        ImageTransparency = 1
    }):Play()
    task.wait(0.25)
    chargebar.FlashBar.Visible = false
end)
