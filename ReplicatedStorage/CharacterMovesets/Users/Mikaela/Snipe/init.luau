-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
uis = game:GetService("UserInputService")
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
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
    workspace.Players.Users,
    workspace.Hitboxes,
    workspace.LocalObjects
}
chargemin = 2
chargemax = 6

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1,
        Icon = "rbxassetid://10887579658",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "Charge", "Number", 0 },
            { "Sniping", "Bool", false },
            { "HeadshotDeb", "Bool", false }
        }
    },
    Function = function(p1) -- Function | line: 48
        local UserStacks = game.ReplicatedStorage.GameData.UserStacks
        local Character = p1.Character
        local v1 = Character:WaitForChild("Stats", 1e999)
        local Sniping = v1.Variables.Sniping
        local HumanoidRootPart = Character.HumanoidRootPart
        local v2
        local v3 = false

        if v1.Variables.Smokescreen.Value == false then
            if runservice:IsServer() == true then
                local v4 = animmodule.LoadAnimation(Character.Humanoid, script.Fire)

                if Sniping.Value == false then
                    Sniping.Value = true
                    Character.Weapon.Zoom:Play()
                    v1.Cooldowns:FindFirstChild(script.Name).Value = 0.5
                elseif Sniping.Value == true then
                    Sniping.Value = false
                    v1.Cooldowns:FindFirstChild(script.Name).Value = 5
                end

                script.MomGetTheCameraOut.OnServerEvent:Connect(function(p2, p3, p4) -- line: 76
                    -- upvalues: p1 (copy), UserStacks (copy), Character (copy), v1 (copy), Sniping (copy), v4 (copy)
                    if p1 ~= p2 or v1.Variables.HeadshotDeb.Value ~= false then
                        return
                    end

                    v1.Variables.HeadshotDeb.Value = true
                    v1.Cooldowns:FindFirstChild(script.Name).Value = 23

                    local Value = v1.Variables.Charge.Value
                    local n1 = 1
                    local Value2 = Character.Stats.Variables.Dewcharged.Value
                    local v5, v6, v7, v8

                    if chargemin <= Value and Value < chargemax then
                        v6 = 1.5
                        v8 = 50
                        v5 = 1
                        v7 = 0.8
                    elseif chargemax <= Value then
                        n1 = 1.5
                        v6 = 2.5
                        v8 = 100
                        v5 = 2
                        v7 = 1
                    else
                        v6 = 0.5
                        v8 = 25
                        v5 = 0
                        v7 = 0.3
                    end

                    task.delay(5, function() -- line: 103
                        -- upvalues: v1 (copy)
                        v1.Variables.HeadshotDeb.Value = false
                    end)
                    v4:Play()

                    if v5 == 2 then
                        p2.Character.Weapon.Muzzle.FireLoud:Play()
                        p2.Character.Weapon.Muzzle.ChargedShot:Play()
                    else
                        p2.Character.Weapon.Muzzle.Fire:Play()
                    end

                    Sniping.Value = false
                    coroutine.resume(coroutine.create(function() -- line: 116
                        -- upvalues: p2 (copy), p3 (copy), n1 (ref)
                        local Part = Instance.new("Part", workspace.LocalObjects)

                        Part.Anchored = true
                        Part.Size = Vector3.new(0.01, 0.01, 0.01)
                        Part.Position = p3

                        local clone = if not (p2.Character:FindFirstChild("Animations") and p2.Character.Animations:FindFirstChild("Beam")) then script.Beam:Clone() else p2.Character.Animations.Beam:Clone()

                        clone.Parent = Part

                        local Attachment = Instance.new("Attachment", Part)
                        local Attachment2 = Instance.new("Attachment", Part)

                        clone.Width0 *= n1
                        clone.Width1 *= n1
                        Attachment2.WorldPosition = p2.Character.Weapon.Muzzle.WorldPosition
                        clone.Attachment0 = Attachment
                        clone.Attachment1 = Attachment2
                        clone.Enabled = true
                        tweenservice:Create(clone, TweenInfo.new(0.45), {
                            Width0 = 0,
                            Width1 = 0
                        }):Play()
                        p2.Character.Weapon.Muzzle.ParticleEmitter:Emit(1)
                        game:GetService("Debris"):AddItem(Part, 0.5)
                    end))

                    local v9 = CFrame.lookAt(p2.Character.Weapon.Muzzle.WorldPosition, p3) * CFrame.new(0, 0, -p4 / 2)
                    local v10 = hitboxmodule.createHitbox(p2, Vector3.new(n1, n1, p4), v9, 2, true, nil, true)

                    if v10 then
                        for _, v11 in pairs(v10) do
                            local v12 = v6 - v7 * ((UserStacks:FindFirstChild("Mikaela").Value - 1) / 6)

                            if v6 < 2.5 then
                                datamanager.AwardPointsAndXP(p1, "Mikaela", 7, 20, "Sniped the terminator")
                            else
                                datamanager.AwardPointsAndXP(p1, "Mikaela", 12, 30, "Sniped the terminator")
                            end

                            damagemodule.Stun(v11.Parent, v12, v8, p2.Character.HumanoidRootPart.Position, p1)

                            if v11.Parent.Parent == workspace.Players.Zombies then
                                task.wait()
                                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value /= 2
                            end

                            if Value2 == true then
                                task.delay(1, function() -- line: 162
                                    -- upvalues: v1 (copy)
                                    v1.Cooldowns:FindFirstChild("Do the Dew").Value = 22
                                end)
                            end
                        end
                    end

                    if v1.Cooldowns:FindFirstChild("Do the Dew").Value < 10 then
                        v1.Cooldowns:FindFirstChild("Do the Dew").Value = 10
                    end

                    task.wait()
                    Character.Stats.Variables.Dewcharged.Value = false
                    v1.Variables.HeadshotDeb.Value = false
                end)

                local clone = script.Laser:Clone()

                clone.Parent = workspace.EscapeTP
                script.UpdateLaser.OnServerEvent:Connect(function(_, p6) -- line: 186
                    -- upvalues: clone (copy)
                    clone.WorldPosition = p6
                end)
                v1.Variables.Charge.Value = 0

                local n2 = 0

                repeat
                    v1.Sprinting.Value = false

                    if Character.Humanoid.Health <= 0 then
                        Sniping.Value = false
                    end

                    if Character.Stats.StunTime.Value > 0 then
                        Sniping.Value = false
                    end

                    if Character.Stats.Variables.Dewcharged.Value == false then
                        if v1.Variables.Charge.Value < chargemax then
                            v1.Variables.Charge.Value += 0.01

                            if v1.Variables.Charge.Value >= chargemin and n2 == 0 then
                                Character.Weapon.Glint.Glint.Enabled = true
                                n2 = 1
                                Character.Weapon.Glint.shine:Play()
                            end
                        elseif n2 == 1 then
                            Character.Weapon.Glint.Glint.Enabled = false
                            Character.Weapon.Glint.Glint2.Enabled = true
                            n2 = 2
                            Character.Weapon.Glint.shine2:Play()
                        end
                    elseif Character.Stats.Variables.Dewcharged.Value == true then
                        if v1.Variables.Charge.Value < chargemin then
                            v1.Variables.Charge.Value += 0.25
                        else
                            v1.Variables.Charge.Value = chargemin
                        end
                    end

                    task.wait(0.01)
                until Sniping.Value == false

                Character.Weapon.Glint.Glint.Enabled = false
                Character.Weapon.Glint.Glint2.Enabled = false
                Sniping.Value = false
                clone:Destroy()
                task.delay(0.5, function() -- line: 232
                    -- upvalues: v1 (copy)
                    v1.Sprinting.Value = true
                end)
            elseif runservice:IsServer() == false then
                v1.Cooldowns:FindFirstChild(script.Name).Value = 0.5

                local function LocalShot(p7) -- line: 238
                    -- upvalues: p1 (copy), v1 (copy), Sniping (copy), v3 (ref)
                    if not (v1.Cooldowns:FindFirstChild(script.Name).Value <= 0) or Sniping.Value ~= true or v3 ~= false then
                        return
                    end

                    v3 = true

                    local WorldPosition = p1.Character.Weapon.Muzzle.WorldPosition
                    local v13 = (p7 - WorldPosition).Unit * 500
                    local v14 = workspace:Raycast(WorldPosition, v13, rayparams)

                    if v14 then
                        script.MomGetTheCameraOut:FireServer(v14.Position, v14.Distance)
                    else
                        script.MomGetTheCameraOut:FireServer(p7, v13.Magnitude)
                    end
                end

                local v15 = animmodule.LoadAnimation(Character.Humanoid, script.Animation1)

                v2 = game.Players.LocalPlayer:GetMouse()

                local CurrentCamera = workspace.CurrentCamera
                local Direction

                task.delay(0.1, function() -- line: 261
                    -- upvalues: p1 (copy), Character (copy), v1 (copy), Sniping (copy), HumanoidRootPart (copy), v2 (ref), v3 (ref), LocalShot (copy), v15 (copy), CurrentCamera (copy), Direction (ref)
                    repeat
                        task.wait()
                    until Sniping.Value == true

                    if Sniping.Value ~= true then
                        return
                    end

                    v3 = true
                    task.delay(0.1, function() -- line: 266
                        -- upvalues: v3 (ref)
                        v3 = false
                    end)
                    uis.InputBegan:Connect(function(p8) -- line: 270
                        -- upvalues: v2 (ref), v3 (ref), LocalShot (copy)
                        if p8.UserInputType == Enum.UserInputType.MouseButton1 or p8.KeyCode == Enum.KeyCode.ButtonR2 and v3 == false then
                            LocalShot(v2.Hit.Position)
                        end
                    end)
                    Character.Humanoid.AutoRotate = false
                    v15:Play()

                    local clone = script.ClickPrompt:Clone()

                    clone.Parent = p1.PlayerGui

                    local Crosshair = clone.MobileFrame.Crosshair

                    coroutine.resume(coroutine.create(function() -- line: 283
                        -- upvalues: clone (copy), Crosshair (copy), p1 (copy), v3 (ref), LocalShot (copy), CurrentCamera (copy), Direction (ref)
                        local _ = p1.Character.Weapon.Muzzle.WorldPosition

                        clone.MobileFrame.AttackButton.TouchTap:Connect(function() -- line: 286
                            -- upvalues: Crosshair (copy), v3 (ref), LocalShot (copy), CurrentCamera (copy), Direction (ref)
                            local AbsolutePosition, AbsoluteSize = Crosshair.AbsolutePosition, Crosshair.AbsoluteSize
                            local v16 = Vector2.new(AbsolutePosition.X + AbsoluteSize.X / 2, AbsolutePosition.Y + AbsoluteSize.Y / 4)
                            local v17 = CurrentCamera:ScreenPointToRay(v16.X, v16.Y, 0)

                            Direction = v17.Direction

                            if v3 == false then
                                LocalShot(v17.Origin + v17.Direction * 500)
                            end
                        end)
                    end))

                    repeat
                        local WorldPosition = p1.Character.Weapon.Muzzle.WorldPosition

                        task.wait()

                        if p1.PlayerGui.LobbyGUI.Device.Value == "Mobile" then
                            local AbsolutePosition, AbsoluteSize = Crosshair.AbsolutePosition, Crosshair.AbsoluteSize
                            local v18 = Vector2.new(AbsolutePosition.X + AbsoluteSize.X / 2, AbsolutePosition.Y + AbsoluteSize.Y / 4)

                            Direction = CurrentCamera:ScreenPointToRay(v18.X, v18.Y, 0).Direction
                            HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))

                            local v20 = workspace:Raycast(WorldPosition, Direction * 500, laserparams)

                            if v20 then
                                script.UpdateLaser:FireServer(v20.Position)
                            end
                        else
                            local HitPosition = v2.Hit.Position

                            tweenservice:Create(HumanoidRootPart, TweenInfo.new(0.1), {
                                CFrame = CFrame.lookAt(HumanoidRootPart.Position, (Vector3.new(HitPosition.X, HumanoidRootPart.Position.Y, HitPosition.Z)))
                            }):Play()

                            local v22 = workspace:Raycast(WorldPosition, (HitPosition - WorldPosition).Unit * 500, laserparams)

                            if v22 then
                                script.UpdateLaser:FireServer(v22.Position)
                            end
                        end
                    until Sniping.Value == false

                    v1.Cooldowns:FindFirstChild(script.Name).Value = 1
                    Character.Humanoid.AutoRotate = true
                    clone:Destroy()
                    v15:Stop()
                end)
            end
        end
    end
}
