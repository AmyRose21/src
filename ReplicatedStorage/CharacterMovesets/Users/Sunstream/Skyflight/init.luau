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
    script.MightAswellJump.OnServerEvent:Connect(function(p1, p2, p3) -- line: 10
        if p1 == game.Players:GetPlayerFromCharacter(p2) and p3 == "Jump" then
            p2.Stats.Variables.Flying.Value = true
        end
    end)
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

function createPos(p4, p5) -- line: 26
    local AlignPosition = Instance.new("AlignPosition", p4)
    local Attachment = Instance.new("Attachment", p5)

    AlignPosition.Attachment0 = Attachment
    AlignPosition.Attachment1 = p4:FindFirstChild("SaveAttach2", true)
    AlignPosition.ApplyAtCenterOfMass = false
    AlignPosition.MaxForce = 5E+05
    AlignPosition.RigidityEnabled = true

    return AlignPosition, Attachment
end

local v1 = false
local v2 = false

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.1,
        Icon = "rbxassetid://13456497554",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.E,
        Variables = {
            { "Flying", "Bool", false },
            { "SkyflightReady", "Bool", false }
        }
    },
    Function = function(p6) -- Function | line: 67
        -- upvalues: v1 (ref), v2 (ref)
        local Character = p6.Character
        local Stats = Character.Stats
        local _ = game.ReplicatedStorage.GameData.UserStacks

        if runservice:IsServer() ~= true then
            coroutine.resume(coroutine.create(function() -- line: 171
                -- upvalues: p6 (copy), Character (copy), v1 (ref), v2 (ref)
                v2 = false
                v1 = true
                task.delay(0.5, function() -- line: 174
                    -- upvalues: v1 (ref)
                    v1 = false
                end)

                local clone = script.ClickPrompt:Clone()

                clone.Parent = p6.PlayerGui
                uis.InputBegan:Connect(function(p7) -- line: 180
                    -- upvalues: v1 (ref), v2 (ref)
                    if (p7.UserInputType == Enum.UserInputType.MouseButton1 or p7.KeyCode == Enum.KeyCode.ButtonR2) and v1 == false then
                        v2 = true
                    end
                end)
                clone.MobileFrame.AttackButton.TouchTap:Connect(function() -- line: 189
                    -- upvalues: v1 (ref), v2 (ref)
                    if v1 == false then
                        v2 = true
                    end
                end)
                clone.MobileFrame.AttackButton.MouseButton1Click:Connect(function() -- line: 195
                    -- upvalues: v1 (ref), v2 (ref)
                    if v1 == false then
                        v2 = true
                    end
                end)

                local HumanoidRootPart = Character.HumanoidRootPart
                local Health = Character.Humanoid.Health

                Character.Humanoid.JumpPower = 0
                Character.HumanoidRootPart.BeamGuide.Enabled = true

                local n1 = 0
                local Direction

                repeat
                    task.wait(0.004166666666666667)
                    n1 += 1

                    local v3 = camera.ViewportSize / 2
                    local v4 = camera:ViewportPointToRay(v3.X, v3.Y, 0)

                    Direction = v4.Direction

                    if v4.Direction.Y < 0 then
                        Direction = Vector3.new(Direction.X, 0.2, Direction.Z)
                    end

                    HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))
                until v2 == true or n1 >= 666 or Character.Humanoid.Health < Health or Character.Stats.StunTime.Value > 0

                Character.HumanoidRootPart.BeamGuide.Enabled = false
                Character.Humanoid.JumpPower = 60
                clone:Destroy()

                if v2 ~= true then
                    script.MightAswellJump:FireServer(Character, "Cancel")

                    return
                end

                task.wait()

                local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

                BodyVelocity.Velocity = Character.HumanoidRootPart.CFrame.LookVector * 120 + Vector3.new(0, 10, 0)
                BodyVelocity.MaxForce = Vector3.new(50000, 50000, 50000)
                Character.Humanoid.AutoRotate = true
                HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))
                game:GetService("Debris"):AddItem(BodyVelocity, 0.25)
                script.MightAswellJump:FireServer(Character, "Jump")

                repeat
                    task.wait()
                until Character.Stats.Variables.Flying.Value == true

                local clone2 = script.StaminaUI:Clone()

                clone2.Parent = p6.PlayerGui

                local Bar = clone2.Meter.Bar

                repeat
                    Bar.Size = UDim2.new(Character.Stats.Variables.Stamina.Value / 100, 0, 1, 0)
                    task.wait()
                until Character.Stats.Variables.Flying.Value == false

                game:GetService("Debris"):AddItem(clone2, 0.5)
            end))

            return
        end

        local v5 = animmodule.LoadAnimation(Character.Humanoid, script.Hold)

        Stats.Variables.SkyflightReady.Value = true
        Character.HumanoidRootPart.Indicator:Play()

        local Highlight = Instance.new("Highlight", Character)

        Highlight.OutlineTransparency = 0
        Highlight.FillTransparency = 0.35
        Highlight.FillColor = Color3.fromRGB(255, 100, 100)
        game:GetService("Debris"):AddItem(Highlight, 0.5)
        task.delay(0.1, function() -- line: 81
            -- upvalues: Highlight (copy)
            tweenservice:Create(Highlight, TweenInfo.new(0.25), {
                FillTransparency = 1,
                OutlineTransparency = 1
            }):Play()
        end)
        Character.Stats.Sprinting.Value = true
        task.wait()
        Character.Stats.Sprinting.CanSprintToggle.Value = false
        task.delay(0.5, function() -- line: 91
            -- upvalues: Character (copy)
            Character.Stats.Sprinting.CanSprintToggle.Value = true
        end)

        repeat
            task.wait()
        until Stats.Variables.Flying.Value == true

        local t1 = {}
        local t2 = {}

        v5:Play()

        local n2 = 100
        local n3 = 0
        local n4 = 5
        local v6, v7

        repeat
            if v6 ~= nil then
                if n4 <= 0 then
                    if Character.Humanoid.Jump == true then
                        v7.VectorVelocity = Vector3.new(0, 10, 0)
                        n2 -= 1
                    else
                        v7.VectorVelocity = Vector3.new(0, -1, 0)
                    end

                    n2 -= 1
                else
                    n4 -= 1
                end
            else
                local v8 = hitboxmodule.createRadius(Character.HumanoidRootPart.Position, 15, workspace.Players.Users, "Players", { Character })

                if #v8 >= 1 then
                    for _, v11 in pairs(v8) do
                        if v6 == nil then
                            v6 = v11

                            local Attachment = Instance.new("Attachment", Character.HumanoidRootPart)

                            Attachment.Name = "FlightAttach"
                            v7 = Instance.new("LinearVelocity", Character.HumanoidRootPart)
                            v7.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                            v7.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                            v7.MaxAxesForce = Vector3.new(0, 1E+05, 0)
                            v7.Attachment0 = Attachment
                            v7.VectorVelocity = Vector3.new(0, 25, 0)
                            v11:SetPrimaryPartCFrame(Character.HumanoidRootPart.CFrame)

                            local v12, v13 = createPos(Character, v11.HumanoidRootPart)

                            table.insert(t1, v12)
                            table.insert(t1, v13)
                            table.insert(t2, v11)
                        end
                    end
                end

                n3 += 1

                if n3 >= 3 then
                    n2 = 0
                end
            end

            Character.Stats.Variables.Stamina.Value = n2
            task.wait(0.1)
        until n2 <= 0 or Character.Humanoid.Health <= 0

        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 36
        v5:Stop()
        Character.Stats.Variables.Flying.Value = false

        if v7 ~= nil then
            v7:Destroy()
        end

        for _, v14 in pairs(t1) do
            v14:Destroy()
        end
    end
}
