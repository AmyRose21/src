-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.CollisionGroup = "Player"
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes
}

function createPos(p1, p2) -- line: 13
    local AlignPosition = Instance.new("AlignPosition", p1)
    local Attachment = Instance.new("Attachment", p2)

    AlignPosition.Attachment0 = Attachment
    AlignPosition.Attachment1 = p1.SaveAttach
    AlignPosition.ApplyAtCenterOfMass = false
    AlignPosition.MaxForce = 5E+05
    AlignPosition.RigidityEnabled = true

    return AlignPosition, Attachment
end

function setEntireNetworkOwner(p3, p4) -- line: 25
    for _, descendant in pairs(p3:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant:SetNetworkOwner(p4)
        end
    end
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.1,
        Icon = "rbxassetid://1521267867",
        LayoutOrder = 2,
        Held = false,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "Sunbolting", "Bool", false },
            { "SunboltSpeed", "Number", 80 },
            { "Stamina", "Number", 4 }
        }
    },
    Function = function(p5) -- Function | line: 55
        local Character = p5.Character

        if Character.Stats.Variables.Sunbolting.Value ~= false then
            return
        end

        if runservice:IsServer() == true then
            Character.HumanoidRootPart.SunboltCharge:Play()
            Character:FindFirstChild("channelconstant", true).Enabled = true
            Character:FindFirstChild("channelring", true):Emit(1)
            task.wait(3)
            Character.HumanoidRootPart.SunboltStart:Play()
            Character:FindFirstChild("blastoff", true):Emit(1)
            Character:FindFirstChild("Trail", true).Enabled = true
            Character.HumanoidRootPart.SunboltLoop:Play()
            Character.Stats.Variables.Sunbolting.Value = true

            local t1 = {}
            local t2 = {}

            Character:FindFirstChild("channelconstant", true).Enabled = false
            Character:FindFirstChild("fire ball", true).Enabled = true
            Character:FindFirstChild("fire trail", true).Enabled = true

            local n1 = 0
            local v1 = false
            local n2 = 0

            repeat
                n1 += 0.1

                if n2 < 4 then
                    local v2 = hitboxmodule.createRadius(Character.HumanoidRootPart.Position, 7, workspace.Players.Users, "Players", { Character })

                    if #v2 >= 1 then
                        for _, v6 in pairs(v2) do
                            if v6:FindFirstChild("SunstreamFlag") == nil then
                                if v1 == false then
                                    n1 -= 3
                                    v1 = true
                                end

                                n2 += 1
                                Character.Stats.IFrames.Value = 1
                                v6.Stats.IFrames.Value = 1
                                Character.HumanoidRootPart.SunboltGrab:Play()
                                Instance.new("StringValue", v6).Name = "SunstreamFlag"

                                local v7, v8 = createPos(Character.HumanoidRootPart, v6.HumanoidRootPart)

                                table.insert(t1, v7)
                                table.insert(t1, v8)
                                table.insert(t2, v6)
                                setEntireNetworkOwner(v6, p5)
                            end
                        end
                    end
                end

                Character.Stats.Variables.Stamina.Value = 4 - n1
                task.wait(0.1)
            until n1 >= 4 or Character.Humanoid.Health <= 0 or Character.Stats.StunTime.Value > 0

            Character:FindFirstChild("fire ball", true).Enabled = false
            Character:FindFirstChild("fire trail", true).Enabled = false
            Character.Stats.Variables.Sunbolting.Value = false
            Character.HumanoidRootPart.SunboltLoop:Stop()
            Character:FindFirstChild("Trail", true).Enabled = false

            for _, v9 in pairs(t1) do
                v9:Destroy()
            end

            for _, v10 in pairs(t2) do
                setEntireNetworkOwner(v10, game.Players:GetPlayerFromCharacter(v10))
                v10:FindFirstChild("SunstreamFlag"):Destroy()
                v10:SetPrimaryPartCFrame(Character.HumanoidRootPart.CFrame)
            end

            Character.HumanoidRootPart.SunboltEnd:Play()
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 32
        else
            local v11 = animmodule.LoadAnimation(Character.Humanoid, script.Fly)

            coroutine.resume(coroutine.create(function() -- line: 139
                -- upvalues: p5 (copy), Character (copy), v11 (copy)
                local clone = script.StaminaUI:Clone()

                clone.Parent = p5.PlayerGui

                local Bar = clone.Meter.Bar

                Bar.Size = UDim2.new(0, 0, 1, 0)

                local Attachment = Instance.new("Attachment", Character.HumanoidRootPart)

                Attachment.Name = "LVAttach"

                local LinearVelocity = Instance.new("LinearVelocity", Character.HumanoidRootPart)

                LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                LinearVelocity.MaxAxesForce = Vector3.new(1E+05, 0, 1E+05)
                LinearVelocity.Attachment0 = Attachment
                LinearVelocity.VectorVelocity = Vector3.new(0, 0, 0)
                tweenservice:Create(Bar, TweenInfo.new(2.8, Enum.EasingStyle.Linear), {
                    Size = UDim2.new(1, 0, 1, 0)
                }):Play()

                repeat
                    task.wait()
                until Character.Stats.Variables.Sunbolting.Value == true

                local CurrentCamera = workspace.CurrentCamera
                local BodyGyro = Instance.new("BodyGyro", Character.HumanoidRootPart)

                BodyGyro.MaxTorque = Vector3.new(0, 1e999, 0)
                BodyGyro.D = 200
                Character.Humanoid.AutoRotate = false
                Character.Stats.Variables.SunboltSpeed.Value = 120
                tweenservice:Create(Character.Stats.Variables.SunboltSpeed, TweenInfo.new(0.5), {
                    Value = 80
                }):Play()
                v11:Play()

                repeat
                    local v12 = CurrentCamera.ViewportSize / 2
                    local Direction = CurrentCamera:ViewportPointToRay(v12.X, v12.Y, 0).Direction

                    BodyGyro.CFrame = CFrame.new(Character.HumanoidRootPart.Position, Character.HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z) * 80)
                    LinearVelocity.VectorVelocity = Vector3.new(Direction.X, 0, Direction.Z) * Character.Stats.Variables.SunboltSpeed.Value
                    Bar.Size = UDim2.new(Character.Stats.Variables.Stamina.Value / 4, 0, 1, 0)

                    if Character.Stats.Variables.Stamina.Value >= 4 then
                        Bar.Size = UDim2.new(1, 0, 1, 0)
                    end

                    task.wait(0.016666666666666666)
                until Character.Humanoid.Health <= 0 or Character.Stats.Variables.Sunbolting.Value == false or Character.Stats.StunTime.Value > 0

                Character.Humanoid.AutoRotate = true
                game:GetService("Debris"):AddItem(clone, 0.5)
                BodyGyro:Destroy()
                LinearVelocity:Destroy()
                Attachment:Destroy()
                v11:Stop()
            end))
        end
    end
}
