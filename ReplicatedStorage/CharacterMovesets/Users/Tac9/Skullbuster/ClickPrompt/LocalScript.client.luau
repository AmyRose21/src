-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

player = game.Players.LocalPlayer
tweenservice = game:GetService("TweenService")

if player.PlayerGui.LobbyGUI.Device.Value == "Mobile" then
    script.Parent.Frame.Visible = false
    script.Parent.MobileFrame.Visible = true
end
