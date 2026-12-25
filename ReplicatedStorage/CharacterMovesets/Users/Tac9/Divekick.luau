-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

uis = game:GetService("UserInputService")
camera = workspace.CurrentCamera
rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes,
    workspace.LocalObjects
}

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.1,
        Icon = "rbxassetid://92548058864603",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "HasHitDive", "Bool", false },
            { "ServerLanded", "Bool", false }
        }
    },
    Function = function(p1) -- Function | line: 45
        local Character = p1.Character
        local Stats = Character.Stats
        local UserStacks = game.ReplicatedStorage.GameData.UserStacks

        if runservice:IsServer() == true then
            if Stats.Variables.AltDropkickReady.Value == true then
                local ServerLanded = Stats.Variables.ServerLanded

                ServerLanded.Value = false

                local n1 = 0
                local v1 = animmodule.LoadAnimation(Character.Humanoid, script.DivekickHit)
                local v2 = false

                task.delay(4, function() -- line: 63
                    -- upvalues: ServerLanded (copy)
                    if ServerLanded.Value == false then
                        ServerLanded.Value = true
                    end
                end)

                if ServerLanded.Value ~= true then
                    Character.Stats.Variables.AltDropkickReady.Value = false
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 22

                    local connection = script.MightAswellJump.OnServerEvent:Connect(function(p2) -- line: 73
                        -- upvalues: p1 (copy), Character (copy), UserStacks (copy), ServerLanded (copy), v1 (copy), v2 (ref)
                        if p2 == p1 and Character.Stats.Variables.HasHitDive.Value == false then
                            local v3 = hitboxmodule.createHitbox(p1, Vector3.new(6.5, 7.5, 6.5), CFrame.new((Vector3.new(0, -2.5, 0))), 3)

                            if v3 and v2 == false then
                                v2 = true
                                datamanager.AwardPointsAndXP(p1, "Tac9", 8, 25, "Stunned terminator with Divekick")
                                Character.Stats.Cooldowns:FindFirstChild("Walljump").Value -= 3
                                Character.Stats.Variables.HasHitDive.Value = true
                                Character.HumanoidRootPart.DivekickHit:Play()
                                game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("Afterimage", {
                                    Count = 10,
                                    Interval = 0.1,
                                    FadeTime = 0.5,
                                    Transparency = 0.5,
                                    Model = Character,
                                    ColorData = { Color3.fromRGB(255, 200, 0) }
                                })
                                script.MightAswellJump:FireClient(p1)

                                local v4 = 1.5 - 0.1 * (UserStacks:FindFirstChild("Tac9").Value - 1)

                                damagemodule.Stun(v3.Parent, v4, 20, Character.HumanoidRootPart.Position, p1)

                                if v3.Parent.Parent == workspace.Players.Zombies then
                                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value /= 2
                                end

                                v1:Play()
                            else
                                ServerLanded.Value = true

                                local v5 = hitboxmodule.createHitbox(p1, Vector3.new(15, 3, 15), CFrame.new((Vector3.new(0, -1.5, 0))), 20)

                                if v5 then
                                    print(v5)

                                    local LinearVelocity = Instance.new("LinearVelocity", v5.Parent.HumanoidRootPart)

                                    LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                                    LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                                    LinearVelocity.MaxAxesForce = Vector3.new(0, 1E+05, 0)
                                    LinearVelocity.Attachment0 = v5.Parent.HumanoidRootPart.FeetAttach
                                    LinearVelocity.VectorVelocity = Vector3.new(0, 40, 0)
                                    game:GetService("Debris"):AddItem(LinearVelocity, 0.25)

                                    for _, child in pairs(v5.Parent.Stats.Cooldowns:GetChildren()) do
                                        if child.Value <= 1.5 then
                                            child.Value = 1.5
                                        end
                                    end
                                end
                            end
                        end
                    end)

                    Character.Stats.Variables.HasHitDive.Value = false
                    Character.Humanoid.WalkSpeed += 40
                    Character.HumanoidRootPart.DivekickStart:Play()
                    task.wait(0.135)

                    local n2 = 1
                    local v6

                    repeat
                        if n2 == 1 then
                            n2 = 2
                            v6 = Color3.fromRGB(160, 160, 160)
                        elseif n2 == 2 then
                            n2 = 1
                            v6 = Color3.fromRGB(255, 255, 255)
                        end

                        game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("Afterimage", {
                            Count = 1,
                            Interval = 0.1,
                            FadeTime = 0.5,
                            Transparency = 0.5,
                            Model = Character,
                            ColorData = { v6 }
                        })
                        coroutine.resume(coroutine.create(function() -- line: 138
                            -- upvalues: p1 (copy), Character (copy), UserStacks (copy), n1 (ref), v1 (copy), v2 (ref)
                            if not (n1 < 10) then
                                return
                            end

                            n1 += 1

                            local v7 = hitboxmodule.createHitbox(p1, Vector3.new(6.5, 7.5, 6.5), CFrame.new((Vector3.new(0, -2.5, 0))), 5)

                            if v7 and v2 == false then
                                v2 = true
                                datamanager.AwardPointsAndXP(p1, "Tac9", 8, 25, "Stunned terminator with Divekick")
                                Character.Stats.Cooldowns:FindFirstChild("Walljump").Value -= 3
                                Character.Stats.Variables.HasHitDive.Value = true
                                Character.HumanoidRootPart.DivekickHit:Play()
                                game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("Afterimage", {
                                    Count = 10,
                                    Interval = 0.1,
                                    FadeTime = 0.5,
                                    Transparency = 0.5,
                                    Model = Character,
                                    ColorData = { Color3.fromRGB(255, 200, 0) }
                                })
                                script.MightAswellJump:FireClient(p1)

                                local v8 = 1.5 - 0.1 * (UserStacks:FindFirstChild("Tac9").Value - 1)

                                damagemodule.Stun(v7.Parent, v8, 20, Character.HumanoidRootPart.Position, p1)
                                v1:Play()
                            end

                            n1 -= 1
                        end))
                        task.wait(0.016666666666666666)
                    until ServerLanded.Value == true or Character.Stats.Variables.HasHitDive.Value == true

                    Character.Humanoid.WalkSpeed -= 40

                    if ServerLanded.Value == true and Character.Stats.Variables.HasHitDive.Value == false then
                        Character.HumanoidRootPart.ParticleAttach.Impact:Emit(25)
                        Character.HumanoidRootPart.DivekickLand:Play()
                    end

                    connection:Disconnect()
                end
            end
        elseif Stats.Variables.AltDropkickReady.Value == true then
            coroutine.resume(coroutine.create(function() -- line: 174
                -- upvalues: Character (copy)
                local v9 = animmodule.LoadAnimation(Character.Humanoid, script.DivekickStart)
                local v10 = false

                v9:Play()

                local v11 = animmodule.LoadAnimation(Character.Humanoid, script.Divekick)

                v11:Play()

                local Attachment = Instance.new("Attachment", Character.HumanoidRootPart)
                local v12 = animmodule.LoadAnimation(Character.Humanoid, script.DivekickLand)
                local LinearVelocity = Instance.new("LinearVelocity", Character.HumanoidRootPart)

                LinearVelocity.Name = "FallVelocity"
                LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                LinearVelocity.Attachment0 = Attachment
                LinearVelocity.VectorVelocity = Vector3.new(0, 20, 0)
                LinearVelocity.MaxAxesForce = Vector3.new(0, 25000, 0)
                script.MightAswellJump.OnClientEvent:Connect(function() -- line: 192
                    -- upvalues: v10 (ref), LinearVelocity (copy), Character (copy)
                    v10 = true
                    LinearVelocity.VectorVelocity = Vector3.new(0, 0, 0)
                    game:GetService("Debris"):AddItem(LinearVelocity, 0.5)

                    local LinearVelocity2 = Instance.new("LinearVelocity", Character.HumanoidRootPart)

                    LinearVelocity2.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                    LinearVelocity2.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                    LinearVelocity2.MaxAxesForce = Vector3.new(0, 1E+05, 0)
                    LinearVelocity2.Attachment0 = Character.HumanoidRootPart.FeetAttach
                    LinearVelocity2.VectorVelocity = Vector3.new(0, 75, 0)
                    LinearVelocity.MaxAxesForce = Vector3.new(0, 0, 0)
                    game:GetService("Debris"):AddItem(LinearVelocity2, 0.1)
                    task.delay(0.2, function() -- line: 206
                        -- upvalues: v10 (ref)
                        v10 = false
                    end)
                end)
                task.wait(0.2)
                LinearVelocity.MaxAxesForce = Vector3.new(150, 25000, 150)
                LinearVelocity.VectorVelocity = Vector3.new(0, -150, 0)

                local v13 = false

                task.delay(4, function() -- line: 223
                    -- upvalues: LinearVelocity (copy), v13 (ref), Character (copy)
                    if v13 ~= false then
                        return
                    end

                    v13 = true
                    LinearVelocity.MaxAxesForce = Vector3.new(0, 0, 0)
                    LinearVelocity.VectorVelocity = Character.HumanoidRootPart.Velocity
                end)

                local n3 = 0
                local v14

                repeat
                    task.wait(0.016666666666666666)

                    if workspace:Raycast(Character.HumanoidRootPart.Position, Vector3.new(0, -(1 + Character.Humanoid.HipHeight), 0), rayparams) then
                        v14 = true
                    end

                    if Character.Humanoid.FloorMaterial ~= Enum.Material.Air then
                        v14 = true
                    end

                    if v14 == true then
                        n3 += 1

                        if n3 >= 5 then
                            v13 = true
                        end
                    end
                until v13 == true and v10 == false or Character.Stats.Variables.HasHitDive.Value == true

                v11:Stop()

                if Character.Stats.Variables.HasHitDive.Value == true then
                    return
                end

                v12:Play()
                LinearVelocity.MaxAxesForce = Vector3.new(25000, 0, 25000)
                LinearVelocity.VectorVelocity = Character.HumanoidRootPart.Velocity
                tweenservice:Create(LinearVelocity, TweenInfo.new(0.35), {
                    VectorVelocity = Vector3.new(0, 0, 0)
                }):Play()

                if LinearVelocity then
                    game:GetService("Debris"):AddItem(LinearVelocity, 0.5)
                end

                game:GetService("Debris"):AddItem(Attachment, 0.5)
                script.MightAswellJump:FireServer()
            end))
        end
    end
}
