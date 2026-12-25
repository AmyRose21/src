-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
statusmodule = require(game.ReplicatedStorage.GameModules.StatusEffectIndicators)
fastcast = require(game.ReplicatedStorage.GameModules.FastCastRedux)
uis = game:GetService("UserInputService")

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
    script.FireFunc.OnServerEvent:Connect(function(p1, p2, p3) -- line: 14
        if p1.Character == p2 then
            Fire(p2, p3)
        end
    end)
end

swing = 1
bullets = {}

function Fire(p4, p5) -- line: 23
    if not (p4.Humanoid.Health > 0) then
        return
    end

    local Stats = p4.Stats
    local v1 = fastcast.new()
    local v2 = fastcast.newBehavior()
    local v3 = RaycastParams.new()

    v3.FilterType = Enum.RaycastFilterType.Exclude
    v3.FilterDescendantsInstances = {
        game.Workspace.Players.Zombies,
        game.Workspace.Players.Users
    }
    v3.CollisionGroup = "Projectile"
    v2.RaycastParams = v3
    v2.Acceleration = Vector3.new(0, 0, 0)
    v2.AutoIgnoreContainer = true
    v2.CosmeticBulletTemplate = script.Pellet

    local Fire = p4.HumanoidRootPart.Fire
    local v4

    if p4.Stats.Variables.Charged.Value == true then
        v2.CosmeticBulletTemplate = script.BigPellet
        p4.Stats.Variables.Charged.Value = false
        Fire = p4.HumanoidRootPart.BigFire
        v4 = 150
        p4.Stats.Cooldowns:FindFirstChild("Charge Up").Value = 20
    else
        v4 = 300
    end

    local v5 = p5

    if p4:FindFirstChild("AbilityCancelFlag") ~= nil then
        local v6 = p5

        for _, child in pairs(workspace.Players.Terminators:GetChildren()) do
            local Magnitude = (child.HumanoidRootPart.Position - p4.HumanoidRootPart.Position).Magnitude

            if Magnitude < 250 then
                local v7 = Magnitude / v4

                v6 = (child.HumanoidRootPart.Position + child.HumanoidRootPart.Velocity * v7 + Vector3.new(math.random(-2, 2), 0, math.random(-2, 2)) - p4.HumanoidRootPart.Position).Unit
            end

            v5 = v6
        end
    end

    v2.CosmeticBulletContainer = workspace.Hitboxes
    Stats.Variables.BulletCount.Value += 1

    local clone = Fire:Clone()

    clone.Parent = p4.HumanoidRootPart
    clone:Play()
    game:GetService("Debris"):AddItem(clone, clone.TimeLength)

    local v10 = false

    v1.LengthChanged:Connect(function(_, p7, p8, p9, _, p11) -- line: 74
        -- upvalues: p4 (copy), Stats (copy), v10 (ref)
        p11.Position = p7 + p8 * p9

        local v11 = hitboxmodule.createRadius(p11.Position, 5, workspace.Players.Terminators, "Players", { p4 })

        if #v11 >= 1 and v10 == false then
            v10 = true

            local PlayerFromCharacter = game.Players:GetPlayerFromCharacter(p4)

            for _, v12 in v11 do
                if p11.Name == "BigPellet" then
                    if v12.Stats.IFrames.Value <= 0 then
                        if v12.Humanoid:FindFirstChild("HitEvent") then
                            v12.Humanoid.HitEvent:Fire(p4)
                        else
                            damagemodule.Stun(v12, 2, 25, p11.Position, PlayerFromCharacter)
                            datamanager.AwardPointsAndXP(PlayerFromCharacter, "The Kit", 5, 15, "Stunned the Terminator with a charged shot")
                        end
                    end
                else
                    for _, child in pairs(v12.Stats.Cooldowns:GetChildren()) do
                        if child.Value <= 0.5 then
                            child.Value = 0.5
                        end
                    end

                    local Highlight = Instance.new("Highlight", v12)

                    Highlight.FillTransparency = 0.65
                    Highlight.FillColor = Color3.new(1, 1, 1)
                    Highlight.OutlineTransparency = 1
                    tweenservice:Create(Highlight, TweenInfo.new(0.175), {
                        FillTransparency = 1
                    }):Play()
                    game:GetService("Debris"):AddItem(Highlight, 0.18)

                    local v13 = v12:FindFirstChild("Kit_" .. PlayerFromCharacter.Name)

                    if v13 == nil then
                        v13 = Instance.new("NumberValue", v12)
                        v13.Name = "Kit_" .. PlayerFromCharacter.Name
                    end

                    v13.Value += 1

                    if v13.Value % 5 == 0 then
                        datamanager.AwardPointsAndXP(PlayerFromCharacter, "The Kit", 2, 6, "Shot the Terminator 5 times")
                    end
                end
            end

            p11.Position = Vector3.new(0, 0, 0)
        end

        if table.find(bullets, p11) or p11.Name == "BigPellet" then
            if Stats.Variables.BulletCount.Value >= 5 and bullets[1] == p11 then
                p11.Position = Vector3.new(0, 0, 0)
            end
        else
            table.insert(bullets, p11)
        end
    end)
    v1.CastTerminating:Connect(function(p12) -- line: 139
        -- upvalues: Stats (copy)
        local CosmeticBulletObject = p12.RayInfo.CosmeticBulletObject

        CosmeticBulletObject:Destroy()
        Stats.Variables.BulletCount.Value -= 1
        table.remove(bullets, table.find(bullets, CosmeticBulletObject))
    end)
    v1:Fire(p4.HumanoidRootPart.Position, v5, v4, v2)
end

return {
    Stats = {
        Mouse1 = true,
        Cooldown = 0,
        Debounce = 0,
        Icon = "rbxassetid://103358458453990",
        LayoutOrder = 1,
        Held = true,
        Name = script.Name,
        Keybind = Enum.KeyCode.F,
        Variables = {
            { "Aiming", "Bool", false },
            { "Firing", "Bool", false },
            { "BulletCount", "Number", 0 }
        }
    },
    Function = function(p13) -- Function | line: 182
        local Character = p13.Character
        local _ = game.ReplicatedStorage.GameData.UserStacks
        local _ = Character.Stats.Variables.Aiming

        if runservice:IsServer() == true then
            Character.Stats.Variables.Firing.Value = true
        else
            coroutine.resume(coroutine.create(function() -- line: 191
                -- upvalues: Character (copy)
                if Character.Stats.Variables.Firing.Value ~= false then
                    return
                end

                repeat
                    task.wait()
                until Character.Stats.Variables.Firing.Value == true

                repeat
                    if Character.Stats.Variables.Charging.Value == false then
                        local v14 = animmodule.LoadAnimation(Character.Humanoid, script.Shoot)
                        local v15 = Character.HumanoidRootPart.CFrame.LookVector.Unit * 50

                        script.FireFunc:FireServer(Character, v15)
                        v14:Play(1E-08)
                        task.delay(0.08, function() -- line: 200
                            -- upvalues: v14 (copy)
                            v14:Stop(1E-08)
                        end)
                    end

                    task.wait(0.2)
                until Character.Stats.Variables.Firing.Value == false
            end))
        end
    end,
    FunctionEnd = function(p14) -- FunctionEnd | line: 216
        local Character = p14.Character
        local Stats = Character.Stats

        if runservice:IsServer() == true then
            Character.Stats.Variables.Firing.Value = false
            Stats.Cooldowns:FindFirstChild(script.Name).Value = 0.2
        end
    end
}
