-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
indicatormodule = require(game.ReplicatedStorage.GameModules.IndicatorModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
game:GetService("UserInputService")
game:GetService("ContextActionService")

function jumpscare(p1, p2) -- line: 9
    local clone = p1.Jumpscare:Clone()

    print(p2)
    print(game.Players:GetPlayerFromCharacter(p2))
    clone.Parent = game.Players:GetPlayerFromCharacter(p2).PlayerGui
    task.spawn(function() -- line: 14
        -- upvalues: clone (copy)
        tweenservice:Create(clone.ImageLabel, TweenInfo.new(0.05), {
            ImageTransparency = 0
        }):Play()

        if clone:FindFirstChild("Frame") then
            tweenservice:Create(clone.Frame, TweenInfo.new(0.05), {
                BackgroundTransparency = 0
            }):Play()
        end

        task.wait(0.1)
        tweenservice:Create(clone.ImageLabel, TweenInfo.new(0.6), {
            ImageTransparency = 1
        }):Play()

        if clone:FindFirstChild("Frame") then
            tweenservice:Create(clone.Frame, TweenInfo.new(0.6), {
                BackgroundTransparency = 1
            }):Play()
        end

        game:GetService("Debris"):AddItem(clone, 2)
    end)
end

function changeTransparency(p3, p4, p5) -- line: 28
    for _, descendant in pairs(p3:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" and descendant.Name ~= "HeadAttach" and descendant.Name ~= "HRPAttach" and descendant.Name ~= "Hurtbox" and descendant.Name ~= "nose" and descendant.Name ~= "mouth" and descendant.Name ~= "eyes" and descendant.Name ~= "Spindash" then
            tweenservice:Create(descendant, TweenInfo.new(p5), {
                Transparency = p4
            }):Play()

            if descendant.Name == "Head" and descendant:FindFirstChild("Face") then
                descendant:FindFirstChild("Face").Transparency = p4
            end
        end

        if descendant:IsA("Decal") then
            if not descendant:GetAttribute("OrigTransparency") then
                descendant:SetAttribute("OrigTransparency", descendant.Transparency)
            end

            if p4 == 0.99 then
                descendant.Transparency = 1
            else
                descendant.Transparency = descendant:GetAttribute("OrigTransparency")
            end
        end
    end
end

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
        Cooldown = 2,
        Icon = "rbxassetid://104398578436506",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.R,
        Variables = { { "InSpectator", "Bool", false } }
    },
    Function = function(p6) -- Function | line: 71
        local Character = p6.Character

        if Character.Stats.Variables.Spindashing.Value == false then
            if runservice:IsServer() == true then
                if Character.Stats.Variables.InSpectator.Value == false then
                    changeTransparency(Character, 0.99, 0.25)
                    Character.HumanoidRootPart.Teleport2:Play()
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 2
                    task.wait()
                    Character.Stats.Variables.InSpectator.Value = true
                    Character.HumanoidRootPart.PointLight.Enabled = false

                    local v1 = true

                    task.delay(1, function() -- line: 92
                        -- upvalues: v1 (ref)
                        v1 = false
                    end)
                else
                    Character.Stats.Variables.InSpectator.Value = false

                    local v2 = workspace:Raycast(Character.HumanoidRootPart.Position, Vector3.new(0, -10000, 0), rayparams)

                    if v2 then
                        Character:SetPrimaryPartCFrame(CFrame.new(v2.Position + Vector3.new(0, Character.Humanoid.HipHeight, 0)))
                    end

                    Character.HumanoidRootPart.Teleport:Play()

                    for _, child in pairs(workspace.Players.Users:GetChildren()) do
                        if (child.HumanoidRootPart.Position - Character.HumanoidRootPart.Position).Magnitude < 25 then
                            print(child)
                            print(game.Players:GetPlayerFromCharacter(child))
                            jumpscare(Character, child)
                        end
                    end

                    changeTransparency(Character, 0, 0)
                    Character.HumanoidRootPart.PointLight.Enabled = true

                    if Character.Stats.Cooldowns:FindFirstChild(script.Name).Value <= 0 then
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 15
                    end

                    for _, child in pairs(Character.Stats.Cooldowns:GetChildren()) do
                        if child.Value < 3 then
                            child.Value = 3
                        end
                    end

                    script.Disabler:FireClient(p6, "EndLocal")
                end
            elseif Character.Stats.Variables.InSpectator.Value == false then
                for _, child in pairs(workspace.Players.Users:GetChildren()) do
                    local v3 = indicatormodule.Indicate(child, Color3.fromRGB(255, 255, 255))

                    coroutine.resume(coroutine.create(function() -- line: 129
                        -- upvalues: child (copy), v3 (copy)
                        for _ = 1, 50 do
                            task.wait(0.1)

                            if child:FindFirstChild("Stats") and child.Stats.Variables:FindFirstChild("Smokescreen") ~= nil and child.Stats.Variables.Smokescreen.Value == true then
                                indicatormodule.Destroy(v3)
                            end
                        end

                        indicatormodule.Destroy(v3)
                    end))
                end

                local Highlight = Instance.new("Highlight", Character)

                Highlight.FillTransparency = 0.6
                Highlight.OutlineTransparency = 0
                Highlight.OutlineColor = Color3.new(1, 1, 1)
                Highlight.FillColor = Color3.new(1, 1, 1)
                Highlight.Name = "SpectatorHighlight"

                local v4 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("FlyIdle"))
                local v5 = v4
                local v6 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Fly"))

                v4:Play()

                local v7 = false
                local PlayerModule = game.Players.LocalPlayer.PlayerScripts.PlayerModule
                local _ = workspace.CurrentCamera
                local v8 = Vector3.new(0, 0, 0)
                local LinearVelocity = Instance.new("LinearVelocity")

                LinearVelocity.Attachment0 = Character.HumanoidRootPart.LVAttach
                LinearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
                LinearVelocity.MaxForce = 1e999
                LinearVelocity.Parent = Character.HumanoidRootPart

                local AlignOrientation = Instance.new("AlignOrientation")

                AlignOrientation.Attachment0 = Character.HumanoidRootPart.LVAttach
                AlignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
                AlignOrientation.MaxTorque = 1e999
                AlignOrientation.Responsiveness = 50
                AlignOrientation.Parent = Character.HumanoidRootPart

                local CurrentCamera = workspace.CurrentCamera
                local connection = runservice.Heartbeat:Connect(function(_) -- line: 211
                    -- upvalues: v6 (ref), Character (copy), v7 (ref), PlayerModule (copy), v8 (ref), LinearVelocity (copy), AlignOrientation (copy), CurrentCamera (copy)
                    local AssemblyLinearVelocity = Character.HumanoidRootPart.AssemblyLinearVelocity

                    v8 = require(PlayerModule.ControlModule):GetMoveVector()
                    tweenservice:Create(LinearVelocity, TweenInfo.new(0.3), {
                        VectorVelocity = CurrentCamera.CFrame.LookVector * -v8.Z * 55 + CurrentCamera.CFrame.RightVector * v8.X * 55
                    }):Play()

                    if AssemblyLinearVelocity.Magnitude > 3 then
                        local Unit = AssemblyLinearVelocity.Unit

                        AlignOrientation.CFrame = CFrame.lookAt(Vector3.new(0, 0, 0), Unit.Unit, (Vector3.new(0, 1, 0)))
                    end

                    if v8.Magnitude > 0.1 then
                        if v7 == false then
                            v6:Play()
                            v7 = true
                        end
                    else
                        v6:Stop()
                        v7 = false
                    end
                end)

                task.delay(1, function() -- line: 232
                    -- upvalues: Character (copy), Highlight (copy)
                    local v9 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Scare"))

                    repeat
                        task.wait()
                    until Character.Stats.Variables.InSpectator.Value == false

                    v9:Play()
                    Highlight:Destroy()
                end)
                Character.Stats.Variables.InSpectator.Value = true

                local connection2

                connection2 = script.Disabler.OnClientEvent:Connect(function(p8) -- line: 242
                    -- upvalues: v5 (ref), v6 (ref), Character (copy), LinearVelocity (copy), AlignOrientation (copy), connection (copy), connection2 (ref)
                    if p8 ~= "EndLocal" then
                        return
                    end

                    v6:Stop()
                    v5:Stop()
                    v6 = nil
                    v5 = nil

                    local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

                    BodyVelocity.MaxForce = Vector3.new(150000, 0, 150000)
                    BodyVelocity.Name = "FlightEndlag"
                    game:GetService("Debris"):AddItem(BodyVelocity, 1.5)
                    connection:Disconnect()
                    LinearVelocity:Destroy()
                    AlignOrientation:Destroy()
                    connection2:Disconnect()
                end)
            end
        end
    end
}
