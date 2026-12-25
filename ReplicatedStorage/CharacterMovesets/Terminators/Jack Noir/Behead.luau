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

function CheckFurthestUser(p1) -- line: 11
    local n1 = 0
    local child

    for _, child2 in pairs(workspace.Players.Users:GetChildren()) do
        if child2:IsA("Model") then
            local Magnitude = (child2.HumanoidRootPart.Position - p1).Magnitude

            if n1 <= Magnitude and child2.Humanoid.Health > 0 then
                child = child2
                n1 = Magnitude
            end
        end
    end

    return child
end

function ClearUsers(p2) -- line: 26
    for _, child in pairs(workspace.Players.Users:GetChildren()) do
        if child:IsA("Model") and child:FindFirstChild("BeheadTag") ~= nil and child.BeheadTag.Value == p2 then
            child:FindFirstChild("BeheadTag"):Destroy()
        end
    end
end

function TagCheck(p3, p4) -- line: 36
    return p3:FindFirstChild("BeheadTag") ~= nil and p3.BeheadTag.Value == p4
end

floorcheck = RaycastParams.new()
floorcheck.FilterDescendantsInstances = { workspace.Players }
floorcheck.FilterType = Enum.RaycastFilterType.Exclude
swing = 1

if runservice:IsClient() then
    local _ = game.Players.LocalPlayer

    script.BeheadRemote.OnClientEvent:Connect(function(p5, p6) -- line: 56
        local DashDeb = p6.Stats.Variables.DashDeb
        local LookVector = workspace.CurrentCamera.CFrame.LookVector
        local v1 = p6.HumanoidRootPart:WaitForChild("BeheadVelocity", 3)
        local LocalDashing = p6.Stats.Variables.LocalDashing
        local v2 = p6.HumanoidRootPart:WaitForChild("BeheadAttach", 3)

        if v1 and v2 then
            if p5 == "Dash" then
                if DashDeb.Value == false then
                    print("dashing")
                    DashDeb.Value = true
                    LocalDashing.Value = true
                    v1.MaxAxesForce = Vector3.new(50000, 50000, 50000)
                    v1.VectorVelocity = LookVector * 325
                    tweenservice:Create(v1, TweenInfo.new(0.5), {
                        VectorVelocity = LookVector * 100
                    }):Play()
                end
            elseif p5 == "Remove" then
                local LinearVelocity = Instance.new("LinearVelocity", p6.HumanoidRootPart)

                LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                LinearVelocity.MaxAxesForce = Vector3.new(1E+06, 1E+06, 1E+06)
                LinearVelocity.Name = "Stop"
                LinearVelocity.Attachment0 = v2
                LinearVelocity.VectorVelocity = Vector3.new(0, 0, 0)
                game:GetService("Debris"):AddItem(v1, 0)
                game:GetService("Debris"):AddItem(LinearVelocity, 1)
                game:GetService("Debris"):AddItem(v2, 1)
                DashDeb.Value = false
                task.delay(1, function() -- line: 94
                    -- upvalues: p6 (copy)
                    p6.Humanoid.AutoRotate = true
                end)
                print("removed")
            elseif p5 == "Slowdown" and DashDeb.Value == true then
                print("slowing down")
                tweenservice:Create(v1, TweenInfo.new(0.4), {
                    VectorVelocity = Vector3.new(0, 0, 0)
                }):Play()
                game:GetService("Debris"):AddItem(v1, 0.4)
                game:GetService("Debris"):AddItem(v2, 0.4)
                p6.Humanoid.AutoRotate = true
                animmodule.LoadAnimation(p6.Humanoid, script:FindFirstChild("BeheadMiss")):Play()
                DashDeb.Value = false
            end
        end
    end)
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1.3,
        Icon = "rbxassetid://124928966",
        LayoutOrder = 4,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "Dashing", "Bool", false },
            { "BeheadComboActive", "Bool", false },
            { "LocalDashing", "Bool", false },
            { "DashDeb", "Bool", false }
        }
    },
    Function = function(p7) -- Function | line: 137
        local Character = p7.Character

        if runservice:IsServer() == true then
            Character.Stats.Variables.Dashing.Value = false
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 14

            for _, child in pairs(Character.Stats.Cooldowns:GetChildren()) do
                if child.Name ~= "Behead" and child.Value <= 2 then
                    child.Value = 2
                end
            end

            local Highlight = Instance.new("Highlight", Character)

            Highlight.OutlineTransparency = 0
            Highlight.FillTransparency = 0.35
            Highlight.FillColor = Color3.fromRGB(255, 255, 255)
            game:GetService("Debris"):AddItem(Highlight, 0.3)
            Character.Stats.Sprinting.Value = false
            task.wait()
            Character.Stats.Sprinting.CanSprintToggle.Value = false
            task.delay(0.1, function() -- line: 160
                -- upvalues: Highlight (copy)
                tweenservice:Create(Highlight, TweenInfo.new(0.15), {
                    FillTransparency = 1,
                    OutlineTransparency = 1
                }):Play()
            end)
            Character.HumanoidRootPart.Indicator:Play()

            if Character.Stats.Variables.BeheadComboActive.Value == false then
                task.wait(0.6)
            else
                task.wait(0.4)
            end

            script.BeheadRemote:FireClient(p7, "Dash", Character)
            Character.HumanoidRootPart.BeheadStart:Play()

            local v3 = false
            local n2 = 0.25

            repeat
                Character.Stats.IFrames.Value = 1
                n2 -= 0.01
                coroutine.resume(coroutine.create(function() -- line: 180
                    -- upvalues: p7 (copy), Character (copy), v3 (ref), n2 (ref)
                    print("aga")

                    local v4 = hitboxmodule.createHitbox(p7, Vector3.new(5, 5, 6), CFrame.new((Vector3.new(0, 0, -3))), 5)

                    if v4 and v3 == false then
                        v3 = true

                        if v4:FindFirstChild("HitEvent") ~= nil then
                            n2 = 0
                            script.BeheadRemote:FireClient(p7, "Remove", Character)
                            task.wait()
                            damagemodule.Stun(Character, 1.25, 50, v4.Parent.HumanoidRootPart.Position)
                        elseif TagCheck(v4.Parent, Character) == false then
                            datamanager.AwardPointsAndXP(p7, "Jack Noir", 4, 15, "Landed Behead on a user")

                            local ObjectValue = Instance.new("ObjectValue", v4.Parent)

                            ObjectValue.Name = "BeheadTag"
                            ObjectValue.Value = Character
                            script.MarkPlayer:FireClient(p7, v4.Parent)
                            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 0.5
                            Character.Stats.Variables.RageMeter.Value += 25
                            damagemodule.Damage(v4.Parent, 25, p7)
                            script.BeheadRemote:FireClient(p7, "Slowdown", Character)
                            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("BeheadHit")):Play()
                            Character.Stats.IFrames.Value = 2
                            task.delay(0.05, function() -- line: 203
                                -- upvalues: v4 (copy)
                                local v5 = v4.Parent.HumanoidRootPart:WaitForChild("DeadPos", 3)

                                if v5 then
                                    local function v6() -- line: 206
                                        -- upvalues: v5 (copy), v4 (copy)
                                        if v4.Parent:FindFirstChild("Neck", true) then
                                            v4.Parent:FindFirstChild("Neck", true):Destroy()
                                        else
                                            for _, descendant in pairs(v4.Parent:GetDescendants()) do
                                                if descendant:IsA("Motor6D") and descendant.Name == "Head" then
                                                    descendant:Destroy()
                                                end
                                            end
                                        end

                                        v5.MaxForce = Vector3.new(0, 0, 0)
                                        damagemodule.ToggleRagdoll(v4.Parent, true)
                                        v4.Parent.Head.AssemblyLinearVelocity = Vector3.new(math.random(-25, 25), 50, math.random(-25, 25))
                                    end

                                    pcall(v6)
                                end
                            end)

                            local v8 = math.random(1, 3)

                            Character.HumanoidRootPart:FindFirstChild("BeheadSlash" .. v8):Play()
                        elseif TagCheck(v4.Parent, Character) == true then
                            script.BeheadRemote:FireClient(p7, "Remove", Character)
                            ClearUsers(Character)
                            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 14
                            Character.Stats.Variables.RageMeter.Value += 5
                            damagemodule.Damage(v4.Parent, 5, p7)
                            damagemodule.Stun(v4.Parent, 1, 100, Character.HumanoidRootPart.Position)
                            Character.Stats.Variables.BeheadComboActive.Value = false
                            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("BeheadKick")):Play()
                            n2 = 0
                        end
                    end
                end))
                task.wait(0.01)
            until v3 == true or n2 <= 0 or Character.Stats.StunTime.Value > 0

            if v3 == false then
                print("agga")
                script.BeheadRemote:FireClient(p7, "Slowdown", Character)
                print("aggga")
                Character.Stats.IFrames.Value = 0
                ClearUsers(Character)
                Character.Stats.Variables.BeheadComboActive.Value = false
                Character.Stats.Sprinting.CanSprintToggle.Value = true

                for _, child in pairs(Character.Stats.Cooldowns:GetChildren()) do
                    if child.Value <= 2 then
                        child.Value = 2
                    end
                end

                task.wait()
                Character.Stats.Sprinting.Value = true
            else
                if Character.Stats.Cooldowns:FindFirstChild("Omnipotence").Value <= 2 then
                    Character.Stats.Cooldowns:FindFirstChild("Omnipotence").Value = 0
                end

                Character.Stats.Cooldowns:FindFirstChild("Slash").Value = 2
                Character.Stats.Variables.BeheadComboActive.Value = true
            end
        else
            local v9 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Behead"))

            v9:Play()

            local CurrentCamera = workspace.CurrentCamera
            local BodyGyro = Instance.new("BodyGyro", Character.HumanoidRootPart)

            BodyGyro.MaxTorque = Vector3.new(0, 1E+05, 0)
            BodyGyro.D = 0.1
            BodyGyro.Name = "BeheadGyro"
            game:GetService("Debris"):AddItem(BodyGyro, 5)

            local v10 = CurrentCamera.CFrame.LookVector
            local LinearVelocity = Instance.new("LinearVelocity", Character.HumanoidRootPart)

            LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
            LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
            LinearVelocity.MaxAxesForce = Vector3.new(0, 10000, 0)
            LinearVelocity.Name = "BeheadVelocity"
            game:GetService("Debris"):AddItem(LinearVelocity, 5)

            local Attachment = Instance.new("Attachment", Character.HumanoidRootPart)

            Attachment.Name = "BeheadAttach"
            LinearVelocity.Attachment0 = Attachment

            local LocalDashing = Character.Stats.Variables.LocalDashing

            LocalDashing.Value = false

            local t1 = {}
            local connection = script.MarkPlayer.OnClientEvent:Connect(function(p8) -- line: 304
                -- upvalues: t1 (copy)
                local clone = script.Mark:Clone()

                clone.Parent = p8.HumanoidRootPart
                table.insert(t1, clone)
                game:GetService("Debris"):AddItem(clone, 5)
            end)

            Character.Humanoid.AutoRotate = false
            task.wait(0.1)
            coroutine.resume(coroutine.create(function() -- line: 313
                -- upvalues: Character (copy), v9 (copy), CurrentCamera (copy), BodyGyro (copy), v10 (ref), LocalDashing (copy), t1 (copy), connection (copy)
                repeat
                    v10 = CurrentCamera.CFrame.LookVector

                    local v12 = workspace:Raycast(Character.HumanoidRootPart.Position, Vector3.new(0, -(Character.Humanoid.HipHeight + 0.5), 0), floorcheck)

                    if v10.Y < 0 and v12 ~= nil then
                        v10 = (CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
                    end

                    BodyGyro.CFrame = CFrame.lookAt(Character.HumanoidRootPart.Position, Character.HumanoidRootPart.Position + v10 * 50)
                    task.wait()
                until LocalDashing.Value == true

                game:GetService("Debris"):AddItem(BodyGyro, 0.05)

                local n3 = 0

                coroutine.resume(coroutine.create(function() -- line: 326
                    -- upvalues: v9 (copy), LocalDashing (copy)
                    repeat
                        task.wait()
                    until LocalDashing == false

                    v9:Stop()
                end))
                coroutine.resume(coroutine.create(function() -- line: 330
                    -- upvalues: n3 (ref), Character (copy), t1 (copy), connection (copy)
                    if Character.Stats.Variables.BeheadComboActive.Value ~= false then
                        return
                    end

                    repeat
                        task.wait(0.1)
                        n3 += 1
                    until Character.Stats.Variables.BeheadComboActive.Value == true or n3 >= 30

                    if Character.Stats.Variables.BeheadComboActive.Value == true then
                        repeat
                            task.wait()
                        until Character.Stats.Variables.BeheadComboActive.Value == false

                        connection:Disconnect()

                        for _, v13 in pairs(t1) do
                            v13:Destroy()
                        end
                    end
                end))
            end))
        end
    end
}
