-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)

function Swing() -- line: 8
    local v1 = remotes.MakeHitbox:InvokeServer(Vector3.new(3, 6, 6), CFrame.new((Vector3.new(0, 0, -1))), 10)

    if v1 then
        game.ReplicatedStorage.Remotes.DealDamage:FireServer(v1, 20)
    end
end

swing = 1

return {
    Stats = {
        Mouse1 = true,
        Cooldown = 1.3,
        Icon = "rbxassetid://8175147837",
        LayoutOrder = 1,
        Debounce = 0.7,
        Name = script.Name,
        Keybind = Enum.KeyCode.F
    },
    Function = function(p1) -- Function | line: 31
        local Character = p1.Character
        local v2, v3

        if Character:FindFirstChild("DemonForm") then
            v2 = true
            v3 = true
        else
            v2 = false
            v3 = false
        end

        if Character.Stats.Variables.InSpectator.Value == false then
            if swing == 1 then
                swing = 2
            elseif swing == 2 then
                swing = 1
            end

            if runservice:IsServer() == true then
                if Character.Stats.Variables.Grabbing.Value == false and v3 == false then
                    Character.Humanoid.WalkSpeed += 10
                end

                if Character.Stats.Variables.Grabbing.Value == false then
                    local BodyVelocity
                    local n1 = 15
                    local v4 = 0.3

                    if v3 == true then
                        n1 = 20

                        local BodyVelocity2 = Instance.new("BodyVelocity", Character.HumanoidRootPart)

                        BodyVelocity = BodyVelocity2
                        BodyVelocity2.MaxForce = Vector3.new(0, 0, 0)
                        Character.Humanoid.WalkSpeed -= 15
                        v4 = 0.1
                    end

                    task.delay(v4, function() -- line: 62
                        -- upvalues: p1 (copy), Character (copy), v2 (ref), BodyVelocity (ref), n1 (ref)
                        if v2 == false then
                            Character.HumanoidRootPart:FindFirstChild("Swing1"):Play()
                            Character.Humanoid.WalkSpeed -= 15
                            task.delay(0.3, function() -- line: 66
                                -- upvalues: Character (copy)
                                Character.Humanoid.WalkSpeed += 5
                            end)
                        elseif v2 == true then
                            Character.Humanoid.WalkSpeed += 15
                        end

                        local v5, v6, v7

                        if v2 == true then
                            Character.DemonForm.HumanoidRootPart:FindFirstChild("Swing1").PlaybackSpeed = math.random(85, 110) / 100
                            Character.DemonForm.HumanoidRootPart:FindFirstChild("Swing1"):Play()

                            if swing == 1 then
                                game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("TrailHandler", {
                                    duration = 0.5,
                                    trail = Character.DemonForm:FindFirstChild("SwingTrailR", true),
                                    player = p1
                                })
                            else
                                game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("TrailHandler", {
                                    duration = 0.5,
                                    trail = Character.DemonForm:FindFirstChild("SwingTrailL", true),
                                    player = p1
                                })
                            end

                            local BodyVelocity2 = BodyVelocity

                            BodyVelocity2.Velocity = Character.HumanoidRootPart.CFrame.LookVector * Character.Humanoid:GetAttribute("RunSpeed") * 3
                            BodyVelocity2.MaxForce = Vector3.new(10000, 0, 10000)
                            Character.Humanoid.AutoRotate = false
                            tweenservice:Create(BodyVelocity, TweenInfo.new(0.5), {
                                Velocity = Character.HumanoidRootPart.CFrame.LookVector * Character.Humanoid.WalkSpeed / 2
                            }):Play()
                            game:GetService("Debris"):AddItem(BodyVelocity2, 0.75)
                            task.delay(0.5, function() -- line: 99
                                -- upvalues: Character (copy)
                                Character.Humanoid.AutoRotate = true
                            end)
                            v5 = Vector3.new(5, 8, 6.5)
                            v6 = Vector3.new(0, -1.5, -2)
                            v7 = 35
                        else
                            v5 = Vector3.new(5.5, 6, 6.5)
                            v6 = Vector3.new(0, 0, -1.5)
                            v7 = 30
                        end

                        local v8 = hitboxmodule.createHitbox(p1, v5, CFrame.new(v6), n1)

                        if v8 then
                            damagemodule.Damage(v8.Parent, v7, p1)

                            if Character.BrianRageMode.Angery.Value == false then
                                Character.BrianRageMode.EXP.Value += 2.5
                            end
                        end
                    end)
                else
                    task.delay(0.25, function() -- line: 113
                        -- upvalues: p1 (copy), Character (copy)
                        if Character.Stats.Variables.GrabVictim.Value ~= nil then
                            damagemodule.Damage(Character.Stats.Variables.GrabVictim.Value, 5, p1)

                            if Character.BrianRageMode.Angery.Value == false then
                                Character.BrianRageMode.EXP.Value += 2.5
                            end
                        end
                    end)
                end

                if Character.Stats.Variables.Grabbing.Value == false then
                    if v2 == false then
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1.4

                        if Character.Stats.Cooldowns:FindFirstChild("Siphon").Value <= 1.4 then
                            Character.Stats.Cooldowns:FindFirstChild("Siphon").Value = 1.4
                        end
                    else
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1.6

                        if Character.Stats.Cooldowns:FindFirstChild("Siphon").Value <= 1.6 then
                            Character.Stats.Cooldowns:FindFirstChild("Siphon").Value = 1.6
                        end
                    end
                else
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 0.8
                end
            else
                local v9

                if v3 == true then
                    v9 = animmodule.LoadAnimation(Character.DemonForm.AnimationController, script:FindFirstChild("RageSwing" .. swing))

                    if swing == 1 then
                        local v10 = Character.DemonForm:FindFirstChild("SwingTrailR", true)

                        v10.Enabled = false
                        v10:Clear()
                        v10.Enabled = true
                        task.delay(0.5, function() -- line: 148
                            -- upvalues: v10 (copy)
                            v10.Enabled = false
                        end)
                    else
                        local v11 = Character.DemonForm:FindFirstChild("SwingTrailL", true)

                        v11.Enabled = false
                        v11:Clear()
                        v11.Enabled = true
                        task.delay(0.5, function() -- line: 158
                            -- upvalues: v11 (copy)
                            v11.Enabled = false
                        end)
                    end
                else
                    v9 = if Character.Stats.Variables.Grabbing.Value == false then animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Swing" .. swing)) else animmodule.LoadAnimation(Character.Humanoid, script.GrabAttack)
                end

                v9:Play()
            end
        end
    end
}
