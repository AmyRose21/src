-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
indicatormodule = require(game.ReplicatedStorage.GameModules.IndicatorModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
uis = game:GetService("UserInputService")

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes,
    workspace.LocalObjects
}
laserparams = RaycastParams.new()
laserparams.FilterType = Enum.RaycastFilterType.Exclude
laserparams.FilterDescendantsInstances = {
    workspace.Players.Terminators,
    workspace.Hitboxes,
    workspace.LocalObjects
}

if runservice:IsServer() == true then
    script.MomGetTheCameraOut.OnServerEvent:Connect(function(p1, p2, p3, p4) -- line: 21
        if p1 ~= p2 then
            return
        end

        local Character = p1.Character

        if Character.Stats.Cooldowns.Limelock.Value <= 0 then
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 12
            Character.Stats.Variables.Aiming.Value = false
            p1.Character.Limelock.Fire:Play()
            animmodule.LoadAnimation(Character.Humanoid, script.Fire):Play()
            coroutine.resume(coroutine.create(function() -- line: 32
                -- upvalues: p1 (copy), p3 (copy)
                local Part = Instance.new("Part", workspace.LocalObjects)

                Part.Anchored = true
                Part.Size = Vector3.new(0.01, 0.01, 0.01)
                Part.Position = p3

                local clone = if not (p1.Character:FindFirstChild("Animations") and p1.Character.Animations:FindFirstChild("Beam")) then script.Beam:Clone() else p1.Character.Animations.Beam:Clone()

                clone.Parent = Part

                local Attachment = Instance.new("Attachment", Part)
                local Attachment2 = Instance.new("Attachment", Part)

                clone.Width0 *= 2.5
                clone.Width1 *= 2.5
                Attachment2.WorldPosition = p1.Character.Limelock.Muzzle.WorldPosition
                clone.Attachment0 = Attachment
                clone.Attachment1 = Attachment2
                clone.Enabled = true
                tweenservice:Create(clone, TweenInfo.new(0.45), {
                    Width0 = 0,
                    Width1 = 0
                }):Play()
                p1.Character.Limelock.Muzzle.ParticleEmitter:Emit(1)
                game:GetService("Debris"):AddItem(Part, 0.5)
            end))

            local v1 = CFrame.lookAt(p1.Character.Limelock.Muzzle.WorldPosition, p3) * CFrame.new(0, 0, -p4 / 2)
            local v2 = hitboxmodule.createHitbox(p1, Vector3.new(2.5, 2.5, p4), v1, 2, true, nil, true)

            if v2 then
                for _, v3 in pairs(v2) do
                    datamanager.AwardPointsAndXP(p2, "Limewire", 5, 15, "Inflicted magnetized on User")
                    damagemodule.Damage(v3.Parent, 10, p1)
                    indicatormodule.Indicate(v3.Parent, Color3.fromRGB(0, 150, 0), nil, 10)

                    local clone = script.Magnetized:Clone()

                    clone.Parent = v3.Parent
                    clone.Timer.Value = 10
                    clone.Enabled = true
                end
            end
        end
    end)
else
    player = game.Players.LocalPlayer

    function LocalShot(p5, p6, p7, p8) -- line: 79
        if not (p6.Cooldowns:FindFirstChild(script.Name).Value <= 0) or p7.Value ~= true or p8 ~= false then
            return
        end

        local WorldPosition = player.Character.Limelock.Muzzle.WorldPosition
        local v4 = (p5 - WorldPosition).Unit * 500
        local v5 = workspace:Raycast(WorldPosition, v4, rayparams)

        if v5 then
            script.MomGetTheCameraOut:FireServer(player, v5.Position, v5.Distance)
        else
            script.MomGetTheCameraOut:FireServer(player, p5, v4.Magnitude)
        end
    end
end

return {
    Stats = {
        Cooldown = 1.3,
        Icon = "rbxassetid://80265512320277",
        LayoutOrder = 2,
        Debounce = 0.5,
        Name = script.Name,
        Keybind = Enum.KeyCode.E,
        Variables = { { "Aiming", "Bool", false } }
    },
    Function = function(p9) -- Function | line: 115
        local Character = p9.Character
        local v6 = Character:WaitForChild("Stats", 1e999)
        local Aiming = v6.Variables.Aiming
        local HumanoidRootPart = Character.HumanoidRootPart
        local v7
        local v8 = false
        local connection = Character.Stats.StunTime:GetPropertyChangedSignal("Value"):Connect(function() -- line: 129
            -- upvalues: Character (copy), Aiming (copy)
            if Character.Stats.StunTime.Value > 0 and Aiming.Value == true then
                Aiming.Value = false
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 12
            end
        end)

        if runservice:IsServer() == true then
            if Aiming.Value == false and Character.Stats.Variables.WingbeatJump.Value == false and Character.Stats.Variables.HookAiming.Value == false then
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 0.5

                local Highlight = Instance.new("Highlight", Character)

                Highlight.OutlineTransparency = 0
                Highlight.FillTransparency = 0.35
                Highlight.FillColor = Color3.fromRGB(0, 255, 0)
                game:GetService("Debris"):AddItem(Highlight, 0.5)
                task.delay(0.1, function() -- line: 146
                    -- upvalues: Highlight (copy)
                    tweenservice:Create(Highlight, TweenInfo.new(0.25), {
                        FillTransparency = 1,
                        OutlineTransparency = 1
                    }):Play()
                end)
                Character.HumanoidRootPart.GunReady:Play()
                Character.HumanoidRootPart.Indicator2:Play()
                Aiming.Value = true

                local clone = script.Laser:Clone()

                clone.Parent = workspace.EscapeTP
                clone.Beam.Attachment0 = Character.Limelock.Muzzle
                clone.Beam.Attachment1 = clone

                local connection2 = script.UpdateLaser.OnServerEvent:Connect(function(_, p11) -- line: 159
                    -- upvalues: clone (copy)
                    clone.WorldPosition = p11
                end)

                Character.Humanoid.WalkSpeed -= 10

                repeat
                    task.wait()
                until Aiming.Value == false

                if connection then
                    connection:Disconnect()
                end

                Character.Humanoid.WalkSpeed += 10
                connection2:Disconnect()
                clone:Destroy()
            else
                if connection then
                    connection:Disconnect()
                end

                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 3
                Aiming.Value = false
            end
        elseif runservice:IsServer() == false and Aiming.Value == false and Character.Stats.Variables.WingbeatJump.Value == false and Character.Stats.Variables.HookAiming.Value == false then
            local connection, connection2
            local v9 = animmodule.LoadAnimation(Character.Humanoid, script.GunIdle)

            v7 = game.Players.LocalPlayer:GetMouse()

            local CurrentCamera = workspace.CurrentCamera
            local Direction

            task.delay(0.1, function() -- line: 191
                -- upvalues: p9 (copy), Character (copy), v6 (copy), Aiming (copy), HumanoidRootPart (copy), v7 (ref), v8 (ref), connection (ref), connection2 (ref), v9 (copy), CurrentCamera (copy), Direction (ref)
                repeat
                    task.wait()
                until Aiming.Value == true

                if Aiming.Value ~= true then
                    return
                end

                v8 = true
                task.delay(0.1, function() -- line: 195
                    -- upvalues: v8 (ref)
                    v8 = false
                end)
                task.delay(0.5, function() -- line: 199
                    -- upvalues: v6 (copy), Aiming (copy), v7 (ref), v8 (ref), connection (ref)
                    connection = uis.InputBegan:Connect(function(p12) -- line: 200
                        -- upvalues: v6 (copy), Aiming (copy), v7 (ref), v8 (ref)
                        if p12.UserInputType == Enum.UserInputType.MouseButton1 or p12.KeyCode == Enum.KeyCode.ButtonR2 and v8 == false then
                            LocalShot(v7.Hit.Position, v6, Aiming, v8)
                        end
                    end)
                end)
                Character.Humanoid.AutoRotate = false
                v9:Play()

                local clone = script.ClickPrompt:Clone()

                clone.Parent = p9.PlayerGui

                local Crosshair = clone.MobileFrame.Crosshair

                coroutine.resume(coroutine.create(function() -- line: 214
                    -- upvalues: clone (copy), Crosshair (copy), p9 (copy), v6 (copy), Aiming (copy), v8 (ref), connection2 (ref), CurrentCamera (copy), Direction (ref)
                    local _ = p9.Character.Limelock.Muzzle.WorldPosition

                    connection2 = clone.MobileFrame.AttackButton.TouchTap:Connect(function() -- line: 217
                        -- upvalues: Crosshair (copy), v6 (copy), Aiming (copy), v8 (ref), CurrentCamera (copy), Direction (ref)
                        local AbsolutePosition, AbsoluteSize = Crosshair.AbsolutePosition, Crosshair.AbsoluteSize
                        local v10 = Vector2.new(AbsolutePosition.X + AbsoluteSize.X / 2, AbsolutePosition.Y + AbsoluteSize.Y / 4)
                        local v11 = CurrentCamera:ScreenPointToRay(v10.X, v10.Y, 0)

                        Direction = v11.Direction

                        if v8 == false then
                            LocalShot(v11.Origin + v11.Direction * 500, v6, Aiming, v8)
                        end
                    end)
                end))

                repeat
                    local WorldPosition = p9.Character.Limelock.Muzzle.WorldPosition

                    task.wait()

                    if p9.PlayerGui.LobbyGUI.Device.Value == "Mobile" then
                        local AbsolutePosition, AbsoluteSize = Crosshair.AbsolutePosition, Crosshair.AbsoluteSize
                        local v12 = Vector2.new(AbsolutePosition.X + AbsoluteSize.X / 2, AbsolutePosition.Y + AbsoluteSize.Y / 4)

                        Direction = CurrentCamera:ScreenPointToRay(v12.X, v12.Y, 0).Direction
                        HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))

                        local v14 = workspace:Raycast(WorldPosition, Direction * 500, laserparams)

                        if v14 then
                            script.UpdateLaser:FireServer(v14.Position)
                        end
                    else
                        local HitPosition = v7.Hit.Position

                        tweenservice:Create(HumanoidRootPart, TweenInfo.new(0.1), {
                            CFrame = CFrame.lookAt(HumanoidRootPart.Position, (Vector3.new(HitPosition.X, HumanoidRootPart.Position.Y, HitPosition.Z)))
                        }):Play()

                        local v16 = workspace:Raycast(WorldPosition, (HitPosition - WorldPosition).Unit * 500, laserparams)

                        if v16 then
                            script.UpdateLaser:FireServer(v16.Position)
                        end
                    end
                until Aiming.Value == false

                Character.Humanoid.AutoRotate = true
                clone:Destroy()
                connection:Disconnect()
                connection2:Disconnect()
                v9:Stop()
            end)
        end
    end
}
