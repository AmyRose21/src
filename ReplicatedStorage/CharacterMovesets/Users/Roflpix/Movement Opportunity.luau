-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.CollisionGroup = "Player"
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes
}
powerdrain = 1.5

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.1,
        Debounce = 0.5,
        Icon = "rbxassetid://112689516354378",
        LayoutOrder = 2,
        Held = true,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "Speed", "Number", 65 },
            { "MoveOppo", "Bool", false },
            { "Power", "Number", 100 }
        }
    },
    Function = function(p1) -- Function | line: 36
        local Character = p1.Character
        local v1 = animmodule.LoadAnimation(Character.Humanoid, script.Run)

        if Character.Stats.Variables.Camcheck.Value ~= false then
            return
        end

        if runservice:IsServer() ~= true then
            coroutine.resume(coroutine.create(function() -- line: 87
                -- upvalues: Character (copy), v1 (copy)
                if not (Character.Stats.Variables.Power.Value > 0) then
                    return
                end

                repeat
                    task.wait()
                until Character.Stats.Variables.MoveOppo.Value == true

                local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

                BodyVelocity.Name = "MovementOppoVelo"
                BodyVelocity.MaxForce = Vector3.new(3E+05, 0, 3E+05)
                BodyVelocity.Velocity = Character.HumanoidRootPart.CFrame.LookVector * Character.Stats.Variables.Speed.Value
                v1:Play()

                local v2 = Character.Stats.Variables.Power.Value

                repeat
                    BodyVelocity.Velocity = Character.HumanoidRootPart.CFrame.LookVector * Character.Stats.Variables.Speed.Value
                    task.wait(0.1)
                    v2 -= powerdrain

                    local LookVector = Character.HumanoidRootPart.CFrame.LookVector
                    local v3 = Character.HumanoidRootPart.Velocity.Unit.Y * 2

                    if workspace:Raycast(Character.HumanoidRootPart.Position, LookVector * 2 + Vector3.new(0, v3, 0), rayparams) then
                        script.Cancel:FireServer()
                    end
                until Character.Stats.Variables.MoveOppo.Value == false or Character.Stats.Variables.Power.Value <= 0 or v2 <= 0

                BodyVelocity:Destroy()
                v1:Stop()
            end))

            return
        end

        local v4 = false

        if Character.Stats.Variables.Power.Value > 0 then
            local Highlight = Instance.new("Highlight", Character)

            Highlight.OutlineTransparency = 0
            Highlight.FillTransparency = 0.35
            Highlight.FillColor = Color3.fromRGB(255, 100, 0)
            game:GetService("Debris"):AddItem(Highlight, 0.5)
            task.delay(0.1, function() -- line: 49
                -- upvalues: Highlight (copy)
                tweenservice:Create(Highlight, TweenInfo.new(0.25), {
                    FillTransparency = 1,
                    OutlineTransparency = 1
                }):Play()
            end)
            Character.Stats.Variables.Speed.Value = 125
            Character.Stats.Variables.MoveOppo.Value = true
            tweenservice:Create(Character.Stats.Variables.Speed, TweenInfo.new(0.25), {
                Value = 65
            }):Play()
            Character.Stats.Variables.Power.Value -= 25
            Character.PowerServer.Regen.Value = 0
            Character.HumanoidRootPart.Dash:Play()
            Character.HumanoidRootPart.Mach:Play()
            Character.HumanoidRootPart.FeetParticle.Particle.Enabled = true

            local connection

            connection = script.Cancel.OnServerEvent:Connect(function(p2) -- line: 63
                -- upvalues: p1 (copy), Character (copy), v4 (ref), connection (ref)
                if p2 ~= p1 or v4 ~= false then
                    return
                end

                v4 = true
                Character.Stats.Variables.MoveOppo.Value = false
                Character.HumanoidRootPart.boing:Play()
                damagemodule.Stun(p1.Character, 0.5, 10, p1.Character.HumanoidRootPart.Position + p1.Character.HumanoidRootPart.CFrame.LookVector * 10, nil)
                connection:Disconnect()
            end)

            repeat
                task.wait(0.1)
                Character.Stats.Variables.Power.Value -= powerdrain
            until Character.Stats.Variables.MoveOppo.Value == false or Character.Stats.Variables.Power.Value <= 0

            connection:Disconnect()
            Character.PowerServer.Regen.Value = 1
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 7
            Character.HumanoidRootPart.FeetParticle.Particle.Enabled = false
            Character.HumanoidRootPart.Mach:Stop()
        end
    end,
    FunctionEnd = function(p3) -- FunctionEnd | line: 117
        local Character = p3.Character

        if runservice:IsServer() == true then
            Character.Stats.Variables.MoveOppo.Value = false
        end
    end
}
