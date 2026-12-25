-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

uis = game:GetService("UserInputService")
runservice = game:GetService("RunService")
canrespawn = false

function Respawn() -- line: 6
    if canrespawn ~= true then
        return
    end

    script.Parent.Spawn.PlayOnRemove = true
    task.wait()
    script.Respawn:FireServer()
end

uis.InputBegan:Connect(function(p1, p2) -- line: 14
    if not (p2 or p1.UserInputType ~= Enum.UserInputType.MouseButton1 and p1.KeyCode ~= Enum.KeyCode.ButtonR2) then
        Respawn()
    end
end)

local v1 = RaycastParams.new()

v1.FilterType = Enum.RaycastFilterType.Exclude
v1.FilterDescendantsInstances = {
    game.Players.LocalPlayer.Character,
    workspace.Players.Terminators,
    workspace.Players.Zombies,
    workspace.GameObjects,
    workspace.LocalObjects,
    workspace.Hitboxes
}

local Value = game.Players.LocalPlayer.PlayerGui.LobbyGUI.Device.Value

function CheckRespawn(p3) -- line: 29
    -- upvalues: v1 (copy), Value (copy)
    local v2 = if Value == "Computer" then "Ready to Spawn (M1)"
        elseif Value == "Mobile" then "Tap to Spawn"
        elseif Value == "Console" then "Ready to Spawn (R2)"
        else nil
    local v3 = true

    for _, player in pairs(game.Teams.Users:GetPlayers()) do
        local v4 = player.Character.HumanoidRootPart.Position - p3
        local v5 = workspace:Raycast(p3, v4, v1)

        if v5 and v5.Instance.Parent == player.Character then
            v2 = "You can be seen by the Users"
            v3 = false
        end

        if v4.Magnitude < 75 then
            v2 = "You are too close to the Users"
            v3 = false
        end
    end

    return v3, v2
end

local v6 = false
local v7 = "Ready to Spawn"

script.Parent.Frame.Frame.MobileRespawn.TouchTap:Connect(function() -- line: 61
    Respawn()
end)
runservice.RenderStepped:Connect(function() -- line: 65
    -- upvalues: Value (copy), v6 (ref), v7 (ref)
    local v8, v9 = CheckRespawn(game.Players.LocalPlayer.Character.HumanoidRootPart.Position)

    canrespawn = v8
    v7 = v9
    script.Parent.Frame.Frame.Subtext.Text = v7

    if canrespawn == true and v6 == false and script.Parent.CanSpawn.IsPlaying == false then
        v6 = true
        script.Parent.CanSpawn:Play()

        if Value == "Mobile" then
            script.Parent.Frame.Frame.MobileRespawn.Visible = true
        end
    elseif canrespawn == false and v6 == true then
        v6 = false

        if Value == "Mobile" then
            script.Parent.Frame.Frame.MobileRespawn.Visible = false
        end
    end
end)
