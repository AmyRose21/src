-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
debris = game:GetService("Debris")

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

function changeTransparency(p1, p2) -- line: 13
    for _, descendant in pairs(p1:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" and descendant.Name ~= "HeadAttach" and descendant.Name ~= "HRPAttach" and descendant.Name ~= "Hurtbox" and descendant.Name ~= "nose" and descendant.Name ~= "mouth" and descendant.Name ~= "eyes" and descendant.Name ~= "LeftEar" and descendant.Name ~= "RightEar" then
            descendant.Transparency = p2

            if descendant.Name == "Head" and descendant:FindFirstChild("Face") then
                descendant:FindFirstChild("Face").Transparency = p2
            end
        end
    end
end

rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.CollisionGroup = "Player"
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes
}

local function sounddropoff(p3, p4) -- line: 33
    runservice.Heartbeat:Connect(function() -- line: 34
        -- upvalues: p3 (copy), p4 (copy)
        p3.PlaybackSpeed = 0.5 + p4.Value / 100
    end)
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1.3,
        Icon = "rbxassetid://126217099502458",
        LayoutOrder = 4,
        Debounce = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "Spindashing", "Bool", false },
            { "Dashforce", "Number", 0 }
        }
    },
    Function = function(p5) -- Function | line: 57
        local Character = p5.Character

        if Character.Stats.Variables.InSpectator.Value ~= false then
            return
        end

        if runservice:IsServer() ~= true then
            coroutine.resume(coroutine.create(function() -- line: 284
                -- upvalues: Character (copy)
                local t1 = {}

                repeat
                    task.wait()
                until Character.Stats.Variables.Spindashing.Value == true

                local v1 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Spindash"))

                v1:Play()

                repeat
                    task.wait()
                until Character.Humanoid.FloorMaterial ~= Enum.Material.Air

                local LinearVelocity = Instance.new("LinearVelocity", Character.HumanoidRootPart)

                LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                LinearVelocity.MaxAxesForce = Vector3.new(1E+05, 0, 1E+05)
                LinearVelocity.Attachment0 = Character.HumanoidRootPart.LVAttach

                local connection = script.MarkPlayer.OnClientEvent:Connect(function(p6) -- line: 299
                    -- upvalues: t1 (copy)
                    local clone = script.Mark:Clone()

                    clone.Parent = p6.HumanoidRootPart
                    table.insert(t1, clone)
                end)
                local v2 = true

                repeat
                    if v2 == true then
                        LinearVelocity.VectorVelocity = Character.HumanoidRootPart.CFrame.LookVector * Character.Stats.Variables.Dashforce.Value
                    end

                    if Character.Stats.Variables.Dashforce.Value <= 50 then
                        v1:AdjustSpeed(Character.Stats.Variables.Dashforce.Value / 100)
                    else
                        v1:AdjustSpeed(1)
                    end

                    local LookVector = Character.HumanoidRootPart.CFrame.LookVector

                    if workspace:Raycast(Character.HumanoidRootPart.Position, LookVector * 3, rayparams) and v2 == true then
                        LinearVelocity.MaxAxesForce = Vector3.new(1E+05, 1E+05, 1E+05)
                        v2 = false
                        LinearVelocity.VectorVelocity = Character.HumanoidRootPart.CFrame.LookVector * (-Character.Stats.Variables.Dashforce.Value / 3) + Vector3.new(0, 25, 0)
                        Character:SetPrimaryPartCFrame(Character.HumanoidRootPart.CFrame * CFrame.Angles(0, 3.141592653589793, 0))
                        Character.Humanoid.AutoRotate = true
                        script.Bounce:FireServer()
                        task.delay(0.15, function() -- line: 325
                            -- upvalues: LinearVelocity (copy), v2 (ref)
                            LinearVelocity.MaxAxesForce = Vector3.new(10000, 0, 10000)
                            task.delay(0.3, function() -- line: 328
                                -- upvalues: LinearVelocity (copy), v2 (ref)
                                v2 = true
                                LinearVelocity.MaxAxesForce = Vector3.new(1E+05, 0, 1E+05)
                            end)
                        end)
                    end

                    task.wait(0.1)
                until Character.Stats.StunTime.Value > 0 or Character.Stats.Variables.Spindashing.Value == false

                connection:Disconnect()

                for _, v3 in pairs(t1) do
                    v3:Destroy()
                end

                table.clear(t1)
                LinearVelocity:Destroy()
                v1:Stop()
            end))

            return
        end

        if Character.Stats.Variables.Spindashing.Value ~= false then
            Character.Stats.Variables.Spindashing.Value = false

            return
        end

        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 3

        local Highlight = Instance.new("Highlight", Character)

        Highlight.OutlineTransparency = 0
        Highlight.FillTransparency = 0.35
        Highlight.FillColor = Color3.fromRGB(105, 0, 255)
        game:GetService("Debris"):AddItem(Highlight, 0.5)
        task.delay(0.1, function() -- line: 69
            -- upvalues: Highlight (copy)
            tweenservice:Create(Highlight, TweenInfo.new(0.5), {
                FillTransparency = 1,
                OutlineTransparency = 1
            }):Play()
        end)

        if Character.Humanoid.FloorMaterial ~= Enum.Material.Air then
            Character.Humanoid.Jump = true
            task.wait(0.25)
        end

        Character.Stats.Variables.Spindashing.Value = true
        changeTransparency(Character, 1)
        task.wait()
        Character.Spindash.Transparency = 0
        Character.HumanoidRootPart.SpindashSound:Play()

        repeat
            task.wait()
        until Character.Humanoid.FloorMaterial ~= Enum.Material.Air

        local t2 = {}
        local n1 = 0.2
        local n2 = 0
        local v4 = false

        Character.Stats.Variables.Dashforce.Value = 100
        Character.HumanoidRootPart.SpindashSoundRelease:Play()
        Character.HumanoidRootPart.SpindashLoop:Play()

        local v5 = task.spawn(function() -- line: 93
            -- upvalues: Character (copy)
            local SpindashLoop = Character.HumanoidRootPart.SpindashLoop
            local Dashforce = Character.Stats.Variables.Dashforce

            runservice.Heartbeat:Connect(function() -- line: 34
                -- upvalues: SpindashLoop (copy), Dashforce (copy)
                SpindashLoop.PlaybackSpeed = 0.5 + Dashforce.Value / 100
            end)
        end)
        local connection = script.Bounce.OnServerEvent:Connect(function(p7) -- line: 96
            -- upvalues: p5 (copy), Character (copy), n1 (ref)
            if p7 ~= p5 then
                return
            end

            n1 = 0.45
            Character.Stats.Variables.Dashforce.Value -= 5
            Character.HumanoidRootPart.Bounce:Play()
        end)
        local n3 = 0

        repeat
            for _, child in pairs(Character.Stats.Cooldowns:GetChildren()) do
                if child.Value < 2.5 and child.Name ~= script.Name then
                    child.Value = 2.5
                end
            end

            if n1 <= 0 then
                Character.Spindash.Trail.Enabled = true
                Character.Humanoid.AutoRotate = true

                local v6

                coroutine.resume(coroutine.create(function() -- line: 113
                    -- upvalues: p5 (copy), Character (copy), t2 (copy), n1 (ref), n2 (ref), v4 (ref), v6 (ref)
                    if v4 ~= false then
                        return
                    end

                    v6 = hitboxmodule.createHitbox(p5, Vector3.new(5, 5, 5), CFrame.new((Vector3.new(0, -1.5, 0))), 3)

                    if v6 and v4 == false then
                        if v6:FindFirstChild("SpindashHitFlag") ~= nil then
                            v4 = true

                            if v6:FindFirstChild("HitEvent") then
                                v4 = true
                                Character.Stats.Variables.Spindashing.Value = false
                            else
                                v6.Parent.Stats.IFrames.Value = 0.5
                                Character.Stats.IFrames.Value = 1.5

                                local Attachment = Instance.new("Attachment", v6.Parent.HumanoidRootPart)

                                Attachment.CFrame = CFrame.Angles(0, -3.141592653589793, 0)
                                Attachment.Position = Vector3.new(0, 3, 0)

                                local LinearVelocity = Instance.new("LinearVelocity", Character.HumanoidRootPart)

                                LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                                LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                                LinearVelocity.MaxAxesForce = Vector3.new(1E+05, 1E+05, 1E+05)
                                LinearVelocity.Attachment0 = Attachment
                                LinearVelocity.VectorVelocity = Vector3.new(0, 0, 0)

                                local RigidConstraint = Instance.new("RigidConstraint", Character.HumanoidRootPart.LVAttach)

                                RigidConstraint.Attachment0 = Character.HumanoidRootPart.LVAttach
                                RigidConstraint.Attachment1 = Attachment

                                local v7 = if n2 == 1 then "Ended dropdash after hitting " .. n2 .. " user" else "Ended dropdash after hitting " .. n2 .. " users"

                                datamanager.AwardPointsAndXP(p5, "DotX", n2 * 5, n2 * 8, v7)

                                for _ = 1, (n2 + 2) * 2 do
                                    task.wait(0.1)
                                    v6.Parent.Stats.IFrames.Value = 0.5
                                    damagemodule.Damage(v6.Parent, 2, p5)
                                end

                                Character.Stats.Variables.Spindashing.Value = false
                                RigidConstraint:Destroy()
                                LinearVelocity:Destroy()
                                Attachment:Destroy()
                                task.wait()
                                damagemodule.Stun(v6.Parent, 1, 150, Character.HumanoidRootPart.Position + Character.HumanoidRootPart.CFrame.LookVector * -5)
                            end
                        elseif v6:FindFirstChild("HitEvent") then
                            v4 = true
                            Character.Stats.Variables.Spindashing.Value = false
                        else
                            local BoolValue = Instance.new("BoolValue", v6)

                            BoolValue.Name = "SpindashHitFlag"
                            script.MarkPlayer:FireClient(p5, v6.Parent)
                            table.insert(t2, BoolValue)
                            damagemodule.Damage(v6.Parent, 15, p5)
                            datamanager.AwardPointsAndXP(p5, "DotX", 5, 8, "Hit a user with dropdash")
                            v6.Parent.Stats.IFrames.Value = 0.5
                            Character.Stats.Variables.Dashforce.Value = 100
                            n1 = 0.1
                            Character.Stats.IFrames.Value = 0.2
                            Character.Humanoid.AutoRotate = false
                            v4 = true
                            task.delay(0.25, function() -- line: 168
                                -- upvalues: Character (copy), v4 (ref)
                                v4 = false
                                Character.Humanoid.AutoRotate = true
                            end)

                            if n2 < 3 then
                                n2 += 1
                            end
                        end
                    end
                end))
            else
                Character.Spindash.Trail.Enabled = false
                n1 -= 0.01
            end

            if n1 <= 0 then
                if Character.Stats.Variables.Dashforce.Value > 40 then
                    Character.Stats.Variables.Dashforce.Value -= 0.2
                else
                    n3 += 0.2

                    if n3 >= 5 then
                        Character.Stats.Variables.Spindashing.Value = false
                    end
                end
            end

            task.wait(0.01)
        until Character.Stats.StunTime.Value > 0 or Character.Stats.Variables.Spindashing.Value == false

        connection:Disconnect()
        animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Skid")):Play()
        Character.HumanoidRootPart.SpindashLoop:Stop()
        task.cancel(v5)
        Character.HumanoidRootPart.Skid:Play()

        local LinearVelocity = Instance.new("LinearVelocity", Character.HumanoidRootPart)

        LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
        LinearVelocity.MaxAxesForce = Vector3.new(1E+05, 0, 1E+05)
        LinearVelocity.Attachment0 = Character.HumanoidRootPart.LVAttach
        LinearVelocity.VectorVelocity = Character.HumanoidRootPart.CFrame.LookVector * Character.Stats.Variables.Dashforce.Value
        game:GetService("Debris"):AddItem(LinearVelocity, 2)
        tweenservice:Create(LinearVelocity, TweenInfo.new(1.5), {
            VectorVelocity = Vector3.new(0, 0, 0)
        }):Play()
        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 22
        Character.Stats.Variables.Spindashing.Value = false
        changeTransparency(Character, 0)
        Character.Spindash.Trail.Enabled = false
        task.wait()
        Character.Spindash.Transparency = 1

        for _, v8 in pairs(t2) do
            v8:Destroy()
        end

        table.clear(t2)
    end
}
