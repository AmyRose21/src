-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

player = game.Players.LocalPlayer
tweenservice = game:GetService("TweenService")

if player.PlayerGui.LobbyGUI.Device.Value == "Mobile" then
    script.Parent.Frame.Visible = false
    script.Parent.MobileFrame.Visible = true
end

chargebar = script.Parent.ChargeFrame.ChargeBar
chargelevel = 0
player.Character.Stats.Variables.Charge.Changed:Connect(function(p1) -- line: 16
    if p1 < 2 then
        chargebar.Charge.Size = UDim2.new(p1 / 2, 0, 1, 0)
    elseif p1 >= 2 and p1 < 6 then
        if chargelevel < 1 then
            chargelevel = 1
            chargebar.Flash.BackgroundTransparency = 0
            chargebar.Airhorn.Volume = 1
            chargebar.Airhorn:Play()
            chargebar.Charged:Play()
            tweenservice:Create(chargebar.Airhorn, TweenInfo.new(0.5), {
                Volume = 0
            }):Play()
            tweenservice:Create(chargebar.Flash, TweenInfo.new(0.25), {
                BackgroundTransparency = 1
            }):Play()
        end

        chargebar.Charge.Size = UDim2.new(1, 0, 1, 0)
        chargebar.Overcharge.Size = UDim2.new((p1 - 2) / 4, 0, 1, 0)
    elseif p1 >= 6 then
        if chargelevel < 2 then
            chargelevel = 2
            chargebar.Flash.BackgroundTransparency = 0
            chargebar.Airhorn.Volume = 1
            chargebar.Airhorn:Play()
            chargebar.Charged:Play()
            chargebar.Airhorn.PlaybackSpeed = 1.2
            chargebar.Charged.PlaybackSpeed = 1.2
            tweenservice:Create(chargebar.Airhorn, TweenInfo.new(0.5), {
                Volume = 0
            }):Play()
            tweenservice:Create(chargebar.Flash, TweenInfo.new(0.25), {
                BackgroundTransparency = 1
            }):Play()
        end

        chargebar.Charge.Size = UDim2.new(1, 0, 1, 0)
        chargebar.Overcharge.Size = UDim2.new(1, 0, 1, 0)
    end
end)
