-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
indicatormodule = require(game.ReplicatedStorage.GameModules.IndicatorModule)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

function CheckFurthestUser(p1) -- line: 11
    local n1 = 0
    local child

    for _, child2 in pairs(workspace.Players.Users:GetChildren()) do
        if child2:IsA("Model") then
            local Magnitude = (child2.HumanoidRootPart.Position - p1).Magnitude

            if n1 <= Magnitude and child2.Humanoid.Health > 0 and child2.Humanoid:GetAttribute("Escaped") == false then
                child = child2
                n1 = Magnitude
            end
        end
    end

    return child
end

function ClearUsers(p2) -- line: 27
    for _, child in pairs(workspace.Players.Users:GetChildren()) do
        if child:IsA("Model") and child:FindFirstChild("BeheadTag") ~= nil and child.BeheadTag.Value == p2 then
            child:FindFirstChild("BeheadTag"):Destroy()
        end
    end
end

function TagCheck(p3, p4) -- line: 37
    return p3:FindFirstChild("BeheadTag") ~= nil and p3.BeheadTag.Value == p4
end

swing = 1

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1,
        Debounce = 1,
        Icon = "rbxassetid://18742236174",
        LayoutOrder = 3,
        Name = script.Name,
        Keybind = Enum.KeyCode.R
    },
    Function = function(p5) -- Function | line: 62
        local Character = p5.Character

        if runservice:IsServer() == true then
            if Character:FindFirstChild("OmnipotenceFlag") == nil then
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 22

                for _, child in pairs(Character.Stats.Cooldowns:GetChildren()) do
                    if child.Value <= 4 then
                        child.Value = 4
                    end
                end

                Character.Stats.Sprinting.Value = false
                task.wait()
                Character.Stats.Sprinting.CanSprintToggle.Value = false

                local Highlight = Instance.new("Highlight", Character)

                Highlight.OutlineTransparency = 1
                Highlight.FillTransparency = 1
                Highlight.FillColor = Color3.new(0, 1, 0)
                tweenservice:Create(Highlight, TweenInfo.new(2), {
                    FillTransparency = -1
                }):Play()
                Character.HumanoidRootPart.TeleportStart:Play()

                local v1 = CheckFurthestUser(Character.HumanoidRootPart.Position)
                local Position, clone

                if v1 then
                    Position = v1.HumanoidRootPart.Position
                    clone = script.TeleIndicator:Clone()
                    clone.Parent = workspace.GameObjects
                    clone.Position = Position
                end

                local v2

                if Character.Stats.Variables.BeheadComboActive.Value == true then
                    v2 = 0.75
                    Character.Stats.IFrames.Value = 2
                else
                    v2 = 2
                end

                task.wait(v2)

                if Position then
                    Character:SetPrimaryPartCFrame(CFrame.new(Position))
                end

                if clone then
                    game:GetService("Debris"):AddItem(clone, 0.25)
                end

                task.wait()
                Highlight.FillColor = Color3.new(1, 1, 1)
                Character.HumanoidRootPart.Teleport:Play()
                task.delay(0.05, function() -- line: 114
                    -- upvalues: Highlight (copy)
                    tweenservice:Create(Highlight, TweenInfo.new(0.5), {
                        FillTransparency = 1,
                        FillColor = Color3.new(0, 1, 0)
                    }):Play()
                end)

                for _, child in pairs(Character.HumanoidRootPart.OmnipotenceParticles:GetChildren()) do
                    child.Enabled = true
                    task.delay(0.15, function() -- line: 120
                        -- upvalues: child (copy)
                        child.Enabled = false
                    end)
                end

                if Character.Stats.Variables.BeheadComboActive.Value == true then
                    Character.HumanoidRootPart.TeleportStart:Stop()
                    task.wait(1)
                    Character.HumanoidRootPart.BeheadStart:Play()
                    script.Parent.Behead.BeheadRemote:FireClient(p5, "Dash", Character)

                    local v3 = false
                    local n2 = 0.25
                    local n3 = 0

                    repeat
                        Character.Stats.IFrames.Value = 1
                        coroutine.resume(coroutine.create(function() -- line: 136
                            -- upvalues: p5 (copy), Character (copy), v3 (ref), n2 (ref), n3 (ref)
                            if n3 < 5 then
                                n3 += 1
                                print("aga")

                                local v4 = hitboxmodule.createHitbox(p5, Vector3.new(5, 5, 6), CFrame.new((Vector3.new(0, 0, -3))), 5)

                                if v4 and v3 == false then
                                    v3 = true

                                    if v4:FindFirstChild("HitEvent") ~= nil then
                                        n2 = 0
                                        script.Parent.Behead.BeheadRemote:FireClient(p5, "Remove", Character)
                                        task.wait()
                                        damagemodule.Stun(Character, 1.25, 50, v4.Parent.HumanoidRootPart.Position)
                                    elseif TagCheck(v4.Parent, Character) == false then
                                        datamanager.AwardPointsAndXP(p5, "Jack Noir", 4, 15, "Landed Behead on a user")

                                        local ObjectValue = Instance.new("ObjectValue", v4.Parent)

                                        ObjectValue.Name = "BeheadTag"
                                        ObjectValue.Value = Character
                                        script.MarkPlayer:FireClient(p5, v4.Parent)
                                        Character.Stats.Cooldowns:FindFirstChild("Behead").Value = 0.5
                                        Character.Stats.Variables.RageMeter.Value += 25
                                        damagemodule.Damage(v4.Parent, 25, p5)
                                        script.Parent.Behead.BeheadRemote:FireClient(p5, "Slowdown", Character)
                                        animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("BeheadHit")):Play()
                                        Character.Stats.IFrames.Value = 2
                                        task.delay(0.05, function() -- line: 159
                                            -- upvalues: v4 (copy)
                                            local v5 = v4.Parent.HumanoidRootPart:WaitForChild("DeadPos", 3)

                                            if v5 then
                                                local function v6() -- line: 162
                                                    -- upvalues: v5 (copy), v4 (copy)
                                                    v5.MaxForce = Vector3.new(0, 0, 0)
                                                    v4.Parent:FindFirstChild("Neck", true):Destroy()
                                                    v4.Parent.Head.AssemblyLinearVelocity = Vector3.new(math.random(-25, 25), 50, math.random(-25, 25))
                                                    damagemodule.ToggleRagdoll(v4.Parent, true)
                                                end

                                                pcall(v6)
                                            end
                                        end)

                                        local v8 = math.random(1, 3)

                                        Character.HumanoidRootPart:FindFirstChild("BeheadSlash" .. v8):Play()
                                    elseif TagCheck(v4.Parent, Character) == true then
                                        script.Parent.Behead.BeheadRemote:FireClient(p5, "Remove", Character)
                                        ClearUsers(Character)
                                        Character.Stats.Cooldowns:FindFirstChild("Behead").Value = 14
                                        Character.Stats.Variables.RageMeter.Value += 5
                                        damagemodule.Damage(v4.Parent, 5, p5)
                                        damagemodule.Stun(v4.Parent, 1, 100, Character.HumanoidRootPart.Position)
                                        Character.Stats.Variables.BeheadComboActive.Value = false
                                        animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("BeheadKick")):Play()
                                    end
                                end

                                n3 -= 1
                            end

                            n2 -= 0.01
                        end))
                        task.wait(0.01)
                    until v3 == true or n2 <= 0 or Character.Stats.StunTime.Value > 0

                    if v3 == false then
                        script.Parent.Behead.BeheadRemote:FireClient(p5, "Slowdown", Character)
                        ClearUsers(Character)
                        Character.Stats.Variables.BeheadComboActive.Value = false
                    else
                        Character.Stats.Cooldowns:FindFirstChild("Slash").Value = 2
                        Character.Stats.Variables.BeheadComboActive.Value = true
                    end
                else
                    task.wait(1)
                    Character.Stats.Sprinting.CanSprintToggle.Value = true
                    task.wait()
                    Character.Stats.Sprinting.Value = true
                end
            end
        elseif Character:FindFirstChild("OmnipotenceFlag") == nil then
            if Character.Stats.Variables.BeheadComboActive.Value == true then
                animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Behead")):Play()

                local CurrentCamera = workspace.CurrentCamera
                local BodyGyro = Instance.new("BodyGyro", Character.HumanoidRootPart)

                BodyGyro.MaxTorque = Vector3.new(0, 1E+05, 0)
                BodyGyro.D = 0.1
                BodyGyro.Name = "BeheadGyro"
                game:GetService("Debris"):AddItem(BodyGyro, 5)

                local v9 = CurrentCamera.CFrame.LookVector
                local LinearVelocity = Instance.new("LinearVelocity", Character.HumanoidRootPart)

                LinearVelocity.MaxAxesForce = Vector3.new(5E+05, 0, 5E+05)
                LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                LinearVelocity.Name = "BeheadVelocity"

                local Attachment = Instance.new("Attachment", Character.HumanoidRootPart)

                Attachment.Name = "BeheadAttach"
                LinearVelocity.Attachment0 = Attachment
                game:GetService("Debris"):AddItem(LinearVelocity, 5)

                local t1 = {}

                script.MarkPlayer.OnClientEvent:Connect(function(p6) -- line: 248
                    -- upvalues: t1 (copy)
                    local clone = script.Mark:Clone()

                    clone.Parent = p6.HumanoidRootPart
                    table.insert(t1, clone)
                    game:GetService("Debris"):AddItem(clone, 5)
                end)
                Character.Humanoid.AutoRotate = false
                task.wait(0.1)
                coroutine.resume(coroutine.create(function() -- line: 258
                    -- upvalues: Character (copy), CurrentCamera (copy), BodyGyro (copy), v9 (ref)
                    while true do
                        v9 = CurrentCamera.CFrame.LookVector

                        if v9.Y < 0 then
                            v9 = (CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
                        end

                        BodyGyro.CFrame = CFrame.lookAt(Character.HumanoidRootPart.Position, Character.HumanoidRootPart.Position + v9 * 50)
                        task.wait()
                    end
                end))
            end

            for _, child in pairs(workspace.Players.Users:GetChildren()) do
                local v10 = indicatormodule.Indicate(child, Color3.fromRGB(0, 255, 0))

                coroutine.resume(coroutine.create(function() -- line: 291
                    -- upvalues: child (copy), v10 (copy)
                    for _ = 1, 50 do
                        task.wait(0.1)

                        if child:FindFirstChild("Stats") and child.Stats.Variables:FindFirstChild("Smokescreen") ~= nil and child.Stats.Variables.Smokescreen.Value == true then
                            indicatormodule.Destroy(v10)
                        end
                    end

                    indicatormodule.Destroy(v10)
                end))
            end
        end
    end
}
