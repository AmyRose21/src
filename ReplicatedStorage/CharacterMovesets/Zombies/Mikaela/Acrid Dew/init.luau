-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
fastcast = require(game.ReplicatedStorage.GameModules.FastCastRedux)
swing = 1
rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes,
    workspace.LocalObjects,
    workspace.GameObjects
}

function LocalShot(p1, p2) -- line: 17
    if not (p1.Stats.Cooldowns:FindFirstChild(script.Name).Value <= 0) then
        return
    end

    local HumanoidRootPartPosition = p1.HumanoidRootPart.Position
    local v1 = (p2 - HumanoidRootPartPosition).Unit * 500
    local v2 = workspace:Raycast(HumanoidRootPartPosition, v1, rayparams)

    if v2 then
        script.thro:FireServer(v2.Position, v2.Distance)
    else
        script.thro:FireServer(p2, v1.Magnitude)
    end
end

if runservice:IsServer() == true then
    script.thro.OnServerEvent:Connect(function(p3, p4, _) -- line: 38
        local v3 = fastcast.new()
        local v4 = fastcast.newBehavior()
        local Soda = script.Soda
        local v5 = RaycastParams.new()

        v5.FilterType = Enum.RaycastFilterType.Exclude
        v5.FilterDescendantsInstances = {
            game.Workspace.Players.Zombies,
            game.Workspace.Players.Terminators
        }
        v4.RaycastParams = v5
        v4.Acceleration = Vector3.new(0, -50, 0)
        v4.AutoIgnoreContainer = true
        v4.CosmeticBulletTemplate = Soda
        v4.CosmeticBulletContainer = workspace.Hitboxes
        v3.LengthChanged:Connect(function(_, p7, p8, p9, _, p11) -- line: 56
            p11.Position = p7 + p8 * p9
            p11.Orientation += Vector3.new(0, 15, 0)
        end)
        v3.RayHit:Connect(function(_, p13, _, p15) -- line: 64
            -- upvalues: p3 (copy), v5 (copy)
            p15.Explode:Play()
            p15.Transparency = 1
            p15.Attachment.ParticleEmitter.Enabled = false
            p15.Splash:Emit(50)
            game:GetService("Debris"):AddItem(p15, 3)

            local v6 = workspace:Raycast(p13.Position + Vector3.new(0, 1, 0), Vector3.new(0, -100, 0), v5)

            if not v6 then
                return
            end

            local clone = script.DewPuddle:Clone()

            clone.Parent = workspace.GameObjects
            clone.Position = v6.Position
            clone.Script.Owner.Value = p3
        end)

        local Unit = (p4 - p3.Character.HumanoidRootPart.Position).Unit

        v3:Fire(p3.Character.HumanoidRootPart.Position, Unit, 100, v4)
    end)
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 2,
        Icon = "rbxassetid://93128054651045",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q
    },
    Function = function(p16) -- Function | line: 106
        local Character = p16.Character
        local v7 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Swing"))

        if runservice:IsServer() == true then
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 17
        else
            local Mouse = p16:GetMouse()

            v7:Play()
            LocalShot(Character, Mouse.Hit.Position)
        end
    end
}
