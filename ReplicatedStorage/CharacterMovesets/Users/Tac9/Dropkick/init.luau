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

uis = game:GetService("UserInputService")
camera = workspace.CurrentCamera
rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes,
    workspace.LocalObjects
}

local v1 = false
local v2, v3, v4
local v5 = false
local v6 = false
local v7 = false

function CheckNearestTerminator(p1) -- line: 26
    local n1 = 20
    local child

    for _, child2 in pairs(workspace.Players.Terminators:GetChildren()) do
        if (child2.HumanoidRootPart.Position - p1.HumanoidRootPart.Position).Magnitude <= n1 then
            child = child2
            n1 = (child2.HumanoidRootPart.Position - p1.HumanoidRootPart.Position).Magnitude
        end
    end

    return child
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.1,
        Icon = "rbxassetid://18753934611",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "WingbeatJump", "Bool", false },
            { "Velocity", "Number", 0 },
            { "MaxVelocity", "Number", 0 },
            { "HasHit", "Bool", false },
            { "DropkickReady", "Bool", false }
        }
    },
    Function = function(p2) -- Function | line: 60
        -- upvalues: v1 (ref), v2 (ref), v3 (ref), v4 (ref), v5 (ref), v6 (ref), v7 (ref)
        local Character = p2.Character
        local Stats = Character.Stats
        local UserStacks = game.ReplicatedStorage.GameData.UserStacks

        if runservice:IsServer() == true then
            if Stats.Variables.AltDropkickReady.Value == false and Stats.Variables.ClientCheck.Value == false then
                Character.Stats.Variables.HasHit.Value = false
                Character.Stats.Variables.DropkickReady.Value = true
                Character.HumanoidRootPart.Indicator:Play()

                local WalkSpeed = Character.Humanoid.WalkSpeed

                if WalkSpeed <= 30 then
                    WalkSpeed = 30
                end

                Stats.Variables.MaxVelocity.Value = WalkSpeed
                Stats.Variables.Velocity.Value = 0

                local v8 = tweenservice:Create(Stats.Variables.Velocity, TweenInfo.new(1.25), {
                    Value = WalkSpeed
                })

                v8:Play()

                local Highlight = Instance.new("Highlight", Character)

                Highlight.OutlineTransparency = 0
                Highlight.FillTransparency = 0.35
                Highlight.FillColor = Color3.fromRGB(255, 0, 0)
                game:GetService("Debris"):AddItem(Highlight, 0.5)
                task.delay(0.1, function() -- line: 84
                    -- upvalues: Highlight (copy)
                    tweenservice:Create(Highlight, TweenInfo.new(0.25), {
                        FillTransparency = 1,
                        OutlineTransparency = 1
                    }):Play()
                end)
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 30
                Character.Stats.Sprinting.Value = false
                task.wait()
                Character.Stats.Sprinting.CanSprintToggle.Value = false
                script.MightAswellJump.OnServerEvent:Connect(function(p3, p4, p5) -- line: 94
                    -- upvalues: p2 (copy), Character (copy), Stats (copy)
                    Character.Stats.Sprinting.CanSprintToggle.Value = true

                    if p2 ~= p3 then
                        return
                    end

                    Stats.Variables.WingbeatJump.Value = p4

                    if p5 == "Cancel" then
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 10
                    end

                    task.wait()
                    Character.Stats.Sprinting.Value = true
                    Stats.Variables.DropkickReady.Value = false
                end)
                Stats.Variables.WingbeatJump.Changed:Connect(function() -- line: 109
                    -- upvalues: p2 (copy), Character (copy), Stats (copy), UserStacks (copy), v8 (copy), v1 (ref)
                    if Stats.Variables.WingbeatJump.Value ~= true or v1 ~= false then
                        return
                    end

                    v1 = true
                    v8:Pause()
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 27
                    Character.HumanoidRootPart.Leap:Play()
                    require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).AddStatusEffectIndicator(game.Players:GetPlayerFromCharacter(Character), "Invulnerable", "rbxassetid://11322093465", nil)
                    Character.Stats.IFrames.Value = 0.5

                    local v9 = hitboxmodule.createHitbox(p2, Vector3.new(6, 6, 7.5), CFrame.new((Vector3.new(0, 0, -1))), 25)

                    if v9 then
                        script.MightAswellJump:FireClient(p2, v9.Parent)
                        Character.Stats.Variables.HasHit.Value = true

                        if v9.Parent:FindFirstChild("Tac9Debuff") then
                        end

                        local v10 = 1.5 - 0.125 * (UserStacks:FindFirstChild("Tac9").Value - 1)

                        damagemodule.Stun(v9.Parent, v10, Stats.Variables.Velocity.Value * 3, Character.HumanoidRootPart.Position, p2)
                        datamanager.AwardPointsAndXP(p2, "Tac9", 6, 20, "Stunned terminator with Dropkick")

                        if v9.Parent.Parent == workspace.Players.Zombies then
                            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value /= 2
                        end

                        Stats.Variables.WingbeatJump.Value = false
                    end

                    task.wait()
                    require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).RemoveStatusEffect(game.Players:GetPlayerFromCharacter(Character), "Invulnerable")
                    Character.Stats.Sprinting.Value = true
                    Character.Stats.Sprinting.CanSprintToggle.Value = true
                    Character.Stats.Variables.DropkickReady.Value = false
                    v1 = false
                end)
            end
        elseif Stats.Variables.AltDropkickReady.Value == false then
            coroutine.resume(coroutine.create(function() -- line: 170
                -- upvalues: p2 (copy), Character (copy), Stats (copy), v2 (ref), v3 (ref), v4 (ref), v5 (ref), v6 (ref), v7 (ref)
                v7 = false
                v5 = true

                local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

                BodyVelocity.Velocity = Character.HumanoidRootPart.Velocity
                BodyVelocity.MaxForce = Vector3.new(25000, 0, 25000)
                tweenservice:Create(BodyVelocity, TweenInfo.new(2), {
                    Velocity = Vector3.new(0, 0, 0)
                }):Play()
                task.delay(0.5, function() -- line: 178
                    -- upvalues: v5 (ref)
                    v5 = false
                end)

                local clone = script.ClickPrompt:Clone()

                clone.Parent = p2.PlayerGui
                v3 = animmodule.LoadAnimation(Character.Humanoid, script.WingbeatPrepare)
                uis.InputBegan:Connect(function(p6) -- line: 185
                    -- upvalues: v5 (ref), v7 (ref)
                    if (p6.UserInputType == Enum.UserInputType.MouseButton1 or p6.KeyCode == Enum.KeyCode.ButtonR2) and v5 == false then
                        v7 = true
                    end
                end)
                clone.MobileFrame.AttackButton.TouchTap:Connect(function() -- line: 194
                    -- upvalues: v5 (ref), v7 (ref)
                    if v5 == false then
                        v7 = true
                    end
                end)
                clone.MobileFrame.AttackButton.MouseButton1Click:Connect(function() -- line: 200
                    -- upvalues: v5 (ref), v7 (ref)
                    if v5 == false then
                        v7 = true
                    end
                end)

                local HumanoidRootPart = Character.HumanoidRootPart

                v3:Play()

                local Health = Character.Humanoid.Health

                Character.Humanoid.JumpPower = 0

                local v11 = tick()
                local n2 = 0
                local Direction

                repeat
                    task.wait(0.004166666666666667)
                    n2 += 1

                    local v12 = camera.ViewportSize / 2
                    local v13 = camera:ViewportPointToRay(v12.X, v12.Y, 0)

                    Direction = v13.Direction

                    if v13.Direction.Y < 0.2 then
                        Direction = Vector3.new(Direction.X, 0.2, Direction.Z)
                    end

                    HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))
                until v7 == true or tick() - v11 >= 666 or Character.Humanoid.Health < Health or Character.Stats.StunTime.Value > 0

                Character.Humanoid.JumpPower = 60
                BodyVelocity:Destroy()
                clone:Destroy()

                if v7 ~= true then
                    script.MightAswellJump:FireServer(false, "Cancel")
                    v3:Stop()

                    return
                end

                task.wait()
                v3:Stop()
                v2 = animmodule.LoadAnimation(Character.Humanoid, script.DropkickReady)
                v4 = animmodule.LoadAnimation(Character.Humanoid, script.DropkickHit)
                v2:Play()
                task.delay(5, function() -- line: 234
                    -- upvalues: v2 (ref)
                    v2:Stop()
                end)

                local HumanoidRootPartPosition = HumanoidRootPart.Position
                local BodyVelocity2 = Instance.new("BodyVelocity", Character.HumanoidRootPart)

                BodyVelocity2.Velocity = Direction * Stats.Variables.Velocity.Value * 5 * Vector3.new(1, 0, 1) + Vector3.new(0, 15, 0)
                BodyVelocity2.MaxForce = Vector3.new(50000, 50000, 50000)
                task.delay(0.1, function() -- line: 242
                    -- upvalues: BodyVelocity2 (copy)
                    BodyVelocity2.MaxForce = Vector3.new(50000, 0, 50000)
                end)
                Character.Humanoid.AutoRotate = false
                HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))
                script.MightAswellJump:FireServer(true)

                local n3 = 0
                local v14 = false

                task.wait(0.1)
                script.MightAswellJump.OnClientEvent:Connect(function(p7) -- line: 262
                    -- upvalues: HumanoidRootPart (copy), BodyVelocity2 (copy), n3 (ref), v14 (ref), Character (copy), v2 (ref), v4 (ref), v6 (ref)
                    v6 = true
                    BodyVelocity2.MaxForce = Vector3.new(50000, 50000, 50000)
                    task.delay(0.2, function() -- line: 265
                        -- upvalues: v6 (ref)
                        v6 = false
                    end)
                    v2:Stop()
                    v4:Play()
                    n3 = 0
                    v14 = true
                    BodyVelocity2.Velocity = -BodyVelocity2.Velocity * Vector3.new(0.45, 0, 0.45) + Vector3.new(0, 35, 0)
                    task.delay(0.1, function() -- line: 275
                        -- upvalues: HumanoidRootPart (copy), BodyVelocity2 (copy), Character (copy)
                        BodyVelocity2.MaxForce = Vector3.new(50000, 0, 50000)
                        coroutine.resume(coroutine.create(function() -- line: 277
                            -- upvalues: HumanoidRootPart (copy), BodyVelocity2 (copy), Character (copy)
                            local n4 = 0

                            repeat
                                if workspace:Raycast(HumanoidRootPart.Position, Character.HumanoidRootPart.Velocity.Unit, rayparams) then
                                    BodyVelocity2.Velocity = Vector3.new(0, 0, 0)
                                end

                                n4 += 0.016666666666666666
                                task.wait(0.016666666666666666)
                            until BodyVelocity2 == nil or n4 >= 1

                            if n4 >= 1 then
                                BodyVelocity2.Velocity = Vector3.new(0, 0, 0)
                            end
                        end))
                    end)

                    local _ = p7.HumanoidRootPart.Position

                    task.wait()
                end)
                tick()

                local _ = (0 + wait(0.1 - 0)) % 0.1
                local v15 = false

                repeat
                    if v14 == false then
                        n3 += 1

                        if n3 >= 10 then
                            v15 = true
                        end
                    elseif workspace:Raycast(Character.HumanoidRootPart.Position, Vector3.new(0, -(1 + Character.Humanoid.HipHeight), 0), rayparams) then
                        v15 = true
                    end

                    task.wait(0.016666666666666666)
                until v15 == true and v6 == false

                v2:Stop()

                if v14 == true then
                    BodyVelocity2:Destroy()
                    Character.Humanoid.AutoRotate = true
                    Character.Humanoid.WalkSpeed += 10
                    task.delay(0.5, function() -- line: 328
                        -- upvalues: Character (copy)
                        Character.Humanoid.WalkSpeed -= 10
                    end)
                elseif CheckNearestTerminator(Character) ~= nil then
                    game:GetService("Debris"):AddItem(BodyVelocity2, 0)
                    Character.Humanoid.AutoRotate = true

                    if Character.Stats.Variables.HasHit.Value == true then
                        Character.Humanoid.WalkSpeed += 10
                        task.delay(0.5, function() -- line: 365
                            -- upvalues: Character (copy)
                            Character.Humanoid.WalkSpeed -= 10
                        end)
                    end
                else
                    BodyVelocity2.Velocity /= 2

                    local v17 = animmodule.LoadAnimation(Character.Humanoid, script.Slide)

                    v17:Play()
                    BodyVelocity2.MaxForce = Vector3.new(50000, 0, 50000)

                    local v18 = (HumanoidRootPartPosition - Character.HumanoidRootPart.Position).Magnitude / Stats.Variables.Velocity.Value / 2

                    game:GetService("TweenService"):Create(BodyVelocity2, TweenInfo.new(v18, Enum.EasingStyle.Linear), {
                        Velocity = BodyVelocity2.Velocity / 20
                    }):Play()
                    coroutine.resume(coroutine.create(function() -- line: 341
                        -- upvalues: BodyVelocity2 (copy), v17 (copy), v18 (copy), Character (copy)
                        local n5 = 0

                        repeat
                            task.wait(0.1)
                            n5 += 0.1
                        until v18 <= n5 or Character.Stats.Variables.HasHit.Value == true or CheckNearestTerminator(Character) ~= nil

                        game:GetService("Debris"):AddItem(BodyVelocity2, 0)
                        v17:Stop()
                        Character.Humanoid.AutoRotate = true

                        if Character.Stats.Variables.HasHit.Value ~= true then
                            return
                        end

                        Character.Humanoid.WalkSpeed += 10
                        task.delay(0.5, function() -- line: 353
                            -- upvalues: Character (copy)
                            Character.Humanoid.WalkSpeed -= 10
                        end)
                    end))
                end

                require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).RemoveStatusEffect(game.Players:GetPlayerFromCharacter(Character), "Invulnerable")
                script.MightAswellJump:FireServer(false)
                task.wait()
                v4:Stop()
                task.delay(0.25, function() -- line: 376
                    -- upvalues: v4 (ref)
                    v4:Stop()
                end)
            end))
        end
    end
}
