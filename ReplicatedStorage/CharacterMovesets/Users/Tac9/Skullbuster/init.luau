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
end

swing = 1

function ApplyDebuff(p1, p2, p3) -- line: 17
    if p1:FindFirstChild("Tac9Debuff") ~= nil then
        p1.Tac9Debuff.Timer.Value = 6

        local clone = p1.Tac9Debuff.Assist:Clone()

        clone.Value = p3
        clone.Parent = p1.Tac9Debuff
    else
        local clone = script.Tac9Debuff:Clone()

        clone.Parent = p1
        clone.Timer.Value = 6
        clone.Enabled = true
        clone.Assist.Value = p3

        local Attachment = Instance.new("Attachment", p1.HumanoidRootPart)

        Attachment.Name = "skulltemp"

        local LinearVelocity = Instance.new("LinearVelocity", p1.HumanoidRootPart)

        LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
        LinearVelocity.MaxAxesForce = Vector3.new(1E+05, 1E+05, 1E+05)
        LinearVelocity.Attachment0 = Attachment
        LinearVelocity.VectorVelocity = p2.CFrame.LookVector * 50 + Vector3.new(0, 25, 0)
        game:GetService("Debris"):AddItem(LinearVelocity, 0.1)
        game:GetService("Debris"):AddItem(Attachment, 0.2)
    end
end

if runservice:IsServer() == true then
    script.SkullFire.OnServerEvent:Connect(function(p4, p5) -- line: 44
        p4.Character.HumanoidRootPart.SkullCast:Play()
        p4.Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 30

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
        v2.CosmeticBulletTemplate = script.Tac9Skull
        v2.CosmeticBulletContainer = workspace.Hitboxes

        local Character = p4.Character
        local _ = Character.Stats

        Character.Stats.Variables.Aiming.Value = false

        local v4 = false

        v1.LengthChanged:Connect(function(p6, p7, p8, p9, _, p11) -- line: 69
            -- upvalues: p4 (copy), Character (copy), v4 (ref)
            p11.Position = p7 + p8 * p9

            local v5 = hitboxmodule.createRadius(p11.Position, 5, workspace.Players.Terminators, "Players", { Character })

            if #v5 >= 1 and v4 == false then
                v4 = true

                for _, v6 in v5 do
                    datamanager.AwardPointsAndXP(p4, "Tac9", 3, 10, "Hit terminator with skull")
                    ApplyDebuff(v6, p11, p4)
                end

                p6:Terminate()
            end
        end)
        v1.CastTerminating:Connect(function(p12) -- line: 85
            local CosmeticBulletObject = p12.RayInfo.CosmeticBulletObject

            CosmeticBulletObject.Break:Play()
            CosmeticBulletObject.Debris:Emit(50)
            CosmeticBulletObject.Transparency = 1
            CosmeticBulletObject.Smoke.Enabled = false
            task.delay(1, function() -- line: 91
                -- upvalues: CosmeticBulletObject (copy)
                CosmeticBulletObject:Destroy()
            end)
        end)

        local v7 = if Character.Stats.Variables.AltDropkickReady.Value == true then 1 else 0
        local v8 = ((p5 - Character.HumanoidRootPart.Position) * Vector3.new(1, v7, 1)).Unit * 50

        v1:Fire(Character.HumanoidRootPart.Position, v8, 150, v2)
    end)
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1,
        Icon = "rbxassetid://128499986191630",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.E,
        Variables = { { "Aiming", "Bool", false } }
    },
    Function = function(p13) -- Function | line: 132
        local Character = p13.Character
        local _ = game.ReplicatedStorage.GameData.UserStacks
        local Stats = Character.Stats
        local Aiming = Stats.Variables.Aiming

        if runservice:IsServer() == true then
            if Character.Stats.Variables.DropkickReady.Value == false then
                if Stats.Variables.AltDropkickReady.Value ~= false then
                    Character.Stats.Variables.AltDropkickReady.Value = false
                elseif Aiming.Value == false then
                    Aiming.Value = true
                    Character.Humanoid.WalkSpeed -= 6
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1
                    task.wait()

                    for _, descendant in pairs(Character:GetDescendants()) do
                        if descendant:IsA("ParticleEmitter") and descendant.Name == "Smoke" then
                            descendant.Enabled = true
                        end
                    end

                    Character.HumanoidRootPart.SkullCharge:Play()
                    Character.HumanoidRootPart.SkullChannel:Play()

                    repeat
                        task.wait()
                    until Aiming.Value == false

                    Character.HumanoidRootPart.SkullChannel:Stop()
                    task.wait()

                    for _, descendant in pairs(Character:GetDescendants()) do
                        if descendant:IsA("ParticleEmitter") and descendant.Name == "Smoke" then
                            descendant.Enabled = false
                        end
                    end

                    Character.Humanoid.WalkSpeed += 6
                elseif Aiming.Value == true then
                    Aiming.Value = false
                    p13.Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 5
                end
            end
        elseif Character.Stats.Variables.DropkickReady.Value == false then
            if Stats.Variables.AltDropkickReady.Value == false then
                if Aiming.Value == false then
                    coroutine.resume(coroutine.create(function() -- line: 217
                        -- upvalues: p13 (copy), Character (copy), Aiming (copy)
                        repeat
                            task.wait()
                        until Aiming.Value == true

                        local v9 = animmodule.LoadAnimation(Character.Humanoid, script.Ready)

                        v9:Play()

                        local v10 = false
                        local v11 = false
                        local Mouse = p13:GetMouse()
                        local connection = uis.InputBegan:Connect(function(p14) -- line: 227
                            -- upvalues: v10 (ref), v11 (ref), Mouse (copy)
                            if v10 ~= false or p14.UserInputType ~= Enum.UserInputType.MouseButton1 and (p14.KeyCode ~= Enum.KeyCode.ButtonR2 or v11 ~= false) then
                                return
                            end

                            v10 = true
                            v11 = true
                            script.SkullFire:FireServer(Mouse.Hit.Position)
                        end)

                        Character.Humanoid.AutoRotate = false

                        local Mouse2 = p13:GetMouse()
                        local CurrentCamera = workspace.CurrentCamera
                        local Direction
                        local clone = script.ClickPrompt:Clone()

                        clone.Parent = p13.PlayerGui

                        local Crosshair = clone.MobileFrame.Crosshair
                        local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

                        clone.MobileFrame.AttackButton.TouchTap:Connect(function() -- line: 248
                            -- upvalues: v10 (ref), v11 (ref), CurrentCamera (copy), Direction (ref), Crosshair (copy)
                            local AbsolutePosition, AbsoluteSize = Crosshair.AbsolutePosition, Crosshair.AbsoluteSize
                            local v12 = Vector2.new(AbsolutePosition.X + AbsoluteSize.X / 2, AbsolutePosition.Y + AbsoluteSize.Y / 4)
                            local v13 = CurrentCamera:ScreenPointToRay(v12.X, v12.Y, 0)

                            Direction = v13.Direction

                            if v11 ~= false then
                                return
                            end

                            v11 = true
                            script.SkullFire:FireServer(v13.Origin + v13.Direction * 500)
                            v10 = true
                        end)

                        repeat
                            task.wait()

                            if p13.PlayerGui.LobbyGUI.Device.Value == "Mobile" then
                                local AbsolutePosition, AbsoluteSize = Crosshair.AbsolutePosition, Crosshair.AbsoluteSize
                                local v14 = Vector2.new(AbsolutePosition.X + AbsoluteSize.X / 2, AbsolutePosition.Y + AbsoluteSize.Y / 4)

                                Direction = CurrentCamera:ScreenPointToRay(v14.X, v14.Y, 0).Direction
                                HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))
                            else
                                local HitPosition = Mouse2.Hit.Position

                                tweenservice:Create(HumanoidRootPart, TweenInfo.new(0.1), {
                                    CFrame = CFrame.lookAt(HumanoidRootPart.Position, (Vector3.new(HitPosition.X, HumanoidRootPart.Position.Y, HitPosition.Z)))
                                }):Play()
                            end
                        until Aiming.Value == false

                        clone:Destroy()
                        connection:Disconnect()
                        v9:Stop()
                        Character.Humanoid.AutoRotate = true
                    end))
                end
            else
                local v16 = Character.HumanoidRootPart.Position + Character.HumanoidRootPart.CFrame.LookVector * 10
                local LookVector = Character.HumanoidRootPart.CFrame.LookVector
                local n1 = 75

                for _, child in pairs(workspace.Players.Terminators:GetChildren()) do
                    local Magnitude = (child.HumanoidRootPart.Position - Character.HumanoidRootPart.Position).Magnitude

                    if Magnitude < n1 then
                        local v17 = Magnitude / 150

                        n1 = Magnitude
                        v16 = child.HumanoidRootPart.Position + child.HumanoidRootPart.Velocity * v17
                        LookVector = (child.HumanoidRootPart.Position - Character.HumanoidRootPart.Position).Unit
                    end
                end

                script.SkullFire:FireServer(v16)

                local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

                BodyVelocity.MaxForce = Vector3.new(50000, 50000, 50000)
                BodyVelocity.Velocity = -LookVector * 50
                game:GetService("Debris"):AddItem(BodyVelocity, 0.1)
            end
        end
    end
}
