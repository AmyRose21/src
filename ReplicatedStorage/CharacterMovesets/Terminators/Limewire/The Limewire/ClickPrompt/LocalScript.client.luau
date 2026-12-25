-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

player = game.Players.LocalPlayer

if player.PlayerGui.LobbyGUI.Device.Value == "Mobile" then
    script.Parent.Frame.Button.Visible = false
    script.Parent.Frame.ImageLabel.Visible = false
    script.Parent.MobileFrame.Visible = true
end

if player.PlayerGui.LobbyGUI.Device.Value == "Console" then
    script.Parent.Frame.Button.Image = "rbxassetid://137554487643826"
end
