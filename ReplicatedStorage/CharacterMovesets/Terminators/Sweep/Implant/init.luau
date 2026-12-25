-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
indicatormodule = require(game.ReplicatedStorage.GameModules.IndicatorModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
fastcast = require(game.ReplicatedStorage.GameModules.FastCastRedux)
debris = game:GetService("Debris")
uis = game:GetService("UserInputService")
rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes,
    workspace.LocalObjects,
    workspace.GameObjects
}

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

swing = 1
maxmines = 12

if runservice:IsServer() == false then
    script.RemoteEvent.OnClientEvent:Connect(function(p1) -- line: 26
        p1.Enabled = true
    end)
end

function GetMines() -- line: 31
    local t1 = {}

    for _, child in pairs(workspace.GameObjects:GetChildren()) do
        if child.Name == "Mine" then
            table.insert(t1, child)
        end
    end

    return t1
end

function GetNearestMine(p2) -- line: 42
    local v1 = GetMines()
    local n1 = 15
    local v2

    for _, v3 in pairs(v1) do
        local Magnitude = (p2 - v3.Position).Magnitude

        if Magnitude <= n1 then
            n1 = Magnitude
            v2 = v3
        end
    end

    return v2
end

function AddRadius(p3) -- line: 58
    local Part = Instance.new("Part", workspace)

    Part.Size = Vector3.new(30, 30, 30)
    Part.Position = p3.Position
    Part.Shape = Enum.PartType.Ball
    Part.Color = Color3.new(1, 0, 0)
    Part.Material = Enum.Material.ForceField
    Part.CanCollide = false
    Part.CanQuery = false
    Part.Transparency = 0.5
    Part.CastShadow = false
    Part.Anchored = false

    local Weld = Instance.new("Weld", Part)

    Weld.Part0 = p3
    Weld.Part1 = Part

    return Part
end

function LocalShot(p4, p5) -- line: 78
    local Stats = p4.Stats

    if not (Stats.Cooldowns:FindFirstChild(script.Name).Value <= 0) or Stats.Variables.ImplantMode.Value ~= true then
        return
    end

    local WorldPosition = p4:FindFirstChild("FirePoint", true).WorldPosition
    local v4 = (p5 - WorldPosition).Unit * 500
    local v5 = workspace:Raycast(WorldPosition, v4, rayparams)

    if v5 then
        script.StickybombLauncher:FireServer(v5.Position, v5.Distance)
    else
        script.StickybombLauncher:FireServer(p5, v4.Magnitude)
    end
end

if runservice:IsServer() == true then
    script.StickybombLauncher.OnServerEvent:Connect(function(p6, p7, _) -- line: 100
        if p6.Character.Stats.Variables.ImplantDeb.Value ~= false then
            return
        end

        p6.Character.Stats.Variables.ImplantDeb.Value = true
        p6.Character.Stats.Variables.ShotsLeft.Value -= 1
        task.delay(0.5, function() -- line: 104
            -- upvalues: p6 (copy)
            p6.Character.Stats.Variables.ImplantDeb.Value = false
        end)

        local v6 = p6.Character:FindFirstChild("FirePoint", true)

        v6.Fire:Play()

        local Mine = script.Mine

        if p6.Character:FindFirstChild("CustomMine") then
            Mine = p6.Character.CustomMine.Value
        end

        local v7 = fastcast.new()
        local v8 = fastcast.newBehavior()
        local v9 = RaycastParams.new()

        v9.FilterType = Enum.RaycastFilterType.Exclude
        v9.FilterDescendantsInstances = {
            game.Workspace.Players.Zombies,
            game.Workspace.Players.Terminators
        }
        v8.RaycastParams = v9
        v8.Acceleration = Vector3.new(0, -50, 0)
        v8.AutoIgnoreContainer = true
        v8.CosmeticBulletTemplate = Mine
        v8.CosmeticBulletContainer = workspace.Hitboxes
        v7.LengthChanged:Connect(function(_, p10, p11, p12, _, p14) -- line: 135
            p14.Position = p10 + p11 * p12
        end)
        v7.RayHit:Connect(function(_, p16, _, p18) -- line: 142
            -- upvalues: p6 (copy), Mine (ref)
            if p16.Instance:FindFirstAncestorOfClass("Model") and p16.Instance:FindFirstAncestorOfClass("Model"):FindFirstChild("Humanoid") then
                if p16.Instance:FindFirstAncestorOfClass("Model"):FindFirstChild("HumanoidRootPart") and p16.Instance:FindFirstAncestorOfClass("Model").Humanoid.Health > 0 and p16.Instance:FindFirstAncestorOfClass("Model").Stats.IFrames.Value <= 0 then
                    damagemodule.Damage(p16.Instance:FindFirstAncestorOfClass("Model"), 30, p6)
                end

                datamanager.AwardPointsAndXP(p6, "Sweep", 7, 20, "Direct hit with implant.")
                p18.Attachment.Explode:Play()
                p18.Attachment.Glow.Enabled = false
                p18.Disarm.ProximityPrompt.Enabled = false
                p18.Transparency = 1
                debris:AddItem(p18, 5)

                if p18:FindFirstChild("CustomExplosion") then
                    p18.CustomExplosion.Enabled = true
                else
                    for _, child in pairs(p18.Attachment:GetChildren()) do
                        if child:IsA("ParticleEmitter") then
                            child:Emit(50)
                        end
                    end
                end
            elseif GetNearestMine(p16.Position) then
                p18:Destroy()
            else
                local clone = Mine:Clone()

                p18:Destroy()
                clone.Anchored = true
                clone.Position = p16.Position
                clone.Parent = workspace.GameObjects
                clone.Script.Enabled = true

                local NumberValue = Instance.new("NumberValue", clone)

                NumberValue.Name = "Count"
                NumberValue.Value = 1
                script.RemoteEvent:FireClient(p6, clone.Display.BillboardGui)

                for _, v10 in pairs(GetMines()) do
                    if v10 ~= clone and v10:FindFirstChild("Count") then
                        v10.Count.Value += 1

                        if v10.Count.Value > maxmines then
                            v10:Destroy()
                        end
                    end
                end
            end
        end)

        local Unit = (p7 - p6.Character.HumanoidRootPart.Position).Unit

        v7:Fire(v6.WorldPosition, Unit, 200, v8)
    end)
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1.3,
        Icon = "rbxassetid://12579320892",
        LayoutOrder = 4,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "ImplantMode", "Bool", false },
            { "ImplantDeb", "Bool", false },
            { "ShotsLeft", "Number", 0 }
        }
    },
    Function = function(p19) -- Function | line: 225
        local Character = p19.Character
        local v11 = false
        local connection
        local ImplantMode = Character.Stats.Variables.ImplantMode

        connection = Character.Stats.StunTime:GetPropertyChangedSignal("Value"):Connect(function() -- line: 234
            -- upvalues: Character (copy), connection (ref), ImplantMode (copy)
            if not (Character.Stats.StunTime.Value > 0) or ImplantMode.Value ~= true then
                return
            end

            ImplantMode.Value = false
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 12
            connection:disconnect()
        end)

        if runservice:IsServer() ~= true then
            coroutine.resume(coroutine.create(function() -- line: 281
                -- upvalues: p19 (copy), Character (copy), v11 (ref)
                local Mouse = p19:GetMouse()
                local v12 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("ImplantMode"))
                local CurrentCamera = workspace.CurrentCamera

                repeat
                    task.wait()
                until Character.Stats.Variables.ImplantMode.Value == true

                local connection = uis.InputBegan:Connect(function(p20) -- line: 288
                    -- upvalues: Mouse (copy), p19 (copy), Character (copy), v11 (ref)
                    if p20.UserInputType ~= Enum.UserInputType.MouseButton1 and (p20.KeyCode ~= Enum.KeyCode.ButtonR2 or v11 ~= false or p19.PlayerGui.LobbyGUI.Device.Value == "Mobile") then
                        return
                    end

                    v11 = true
                    LocalShot(Character, Mouse.Hit.Position)
                    task.wait(0.5)
                    v11 = false
                end)

                Character.Humanoid.AutoRotate = false
                v12:Play()

                local clone = script.ClickPrompt:Clone()

                clone.Parent = p19.PlayerGui

                local Crosshair = clone.MobileFrame.Crosshair
                local connection2 = clone.MobileFrame.AttackButton.MouseButton1Click:Connect(function() -- line: 308
                    -- upvalues: CurrentCamera (copy), Crosshair (copy), Character (copy), v11 (ref)
                    local AbsolutePosition, AbsoluteSize = Crosshair.AbsolutePosition, Crosshair.AbsoluteSize
                    local v13 = Vector2.new(AbsolutePosition.X + AbsoluteSize.X / 2, AbsolutePosition.Y + AbsoluteSize.Y / 4)
                    local v14 = CurrentCamera:ScreenPointToRay(v13.X, v13.Y, 0)

                    if v11 ~= false then
                        return
                    end

                    v11 = true
                    LocalShot(Character, v14.Origin + v14.Direction * 500)
                    task.wait(0.5)
                    v11 = false
                end)
                local t2 = {}

                for _, child in pairs(workspace.GameObjects:GetChildren()) do
                    if child.Name == "Mine" then
                        table.insert(t2, AddRadius(child))
                    end
                end

                local connection3 = workspace.GameObjects.ChildAdded:Connect(function(p21) -- line: 338
                    -- upvalues: t2 (copy)
                    if p21.Name == "Mine" then
                        table.insert(t2, AddRadius(p21))
                    end
                end)
                local HumanoidRootPart = Character.HumanoidRootPart

                repeat
                    task.wait()

                    if p19.PlayerGui.LobbyGUI.Device.Value == "Mobile" then
                        local AbsolutePosition, AbsoluteSize = Crosshair.AbsolutePosition, Crosshair.AbsoluteSize
                        local v15 = Vector2.new(AbsolutePosition.X + AbsoluteSize.X / 2, AbsolutePosition.Y + AbsoluteSize.Y / 4)
                        local Direction = CurrentCamera:ScreenPointToRay(v15.X, v15.Y, 0).Direction

                        HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))
                    else
                        local HitPosition = Mouse.Hit.Position

                        tweenservice:Create(Character.HumanoidRootPart, TweenInfo.new(0.1), {
                            CFrame = CFrame.lookAt(Character.HumanoidRootPart.Position, (Vector3.new(HitPosition.X, Character.HumanoidRootPart.Position.Y, HitPosition.Z)))
                        }):Play()
                    end
                until Character.Stats.Variables.ImplantMode.Value == false

                connection3:Disconnect()

                for _, v17 in pairs(t2) do
                    v17:Destroy()
                end

                table.clear(t2)
                connection:Disconnect()
                connection2:Disconnect()
                clone:Destroy()
                Character.Humanoid.AutoRotate = true
                v12:Stop()
            end))

            return
        end

        if Character.Stats.Variables.ImplantMode.Value ~= false then
            Character.Stats.Variables.ImplantMode.Value = false
            connection:disconnect()

            return
        end

        if Character.Stats.Variables.Sonar.Value == false then
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 0.3
            Character.Humanoid.WalkSpeed -= 5
            task.wait()
            Character.Stats.Variables.ImplantMode.Value = true
            Character.Stats.Variables.ShotsLeft.Value = 3

            for _, descendant in pairs(Character:GetDescendants()) do
                if descendant:HasTag("ExternalLauncher") then
                    descendant.Transparency = 0
                end
            end

            repeat
                task.wait()

                if Character.Stats.Variables.ShotsLeft.Value <= 0 then
                    Character.Stats.Variables.ImplantMode.Value = false
                    connection:disconnect()
                end
            until Character.Stats.Variables.ImplantMode.Value == false

            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1 + 5.5 * (3 - Character.Stats.Variables.ShotsLeft.Value)

            for _, descendant in pairs(Character:GetDescendants()) do
                if descendant:HasTag("ExternalLauncher") then
                    descendant.Transparency = 1
                end
            end

            Character.Humanoid.WalkSpeed += 5
        end
    end
}
