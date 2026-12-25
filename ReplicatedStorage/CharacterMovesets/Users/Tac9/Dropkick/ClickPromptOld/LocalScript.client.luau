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
player.Character.Stats.Variables.Velocity.Changed:Connect(function(p1) -- line: 16
    chargelevel = math.clamp(math.round(p1 / player.Character.Stats.Variables.MaxVelocity.Value * 100), 0, 100)
    chargebar.Charge.Size = UDim2.new(chargelevel / 100, 0, 1, 0)
end)
