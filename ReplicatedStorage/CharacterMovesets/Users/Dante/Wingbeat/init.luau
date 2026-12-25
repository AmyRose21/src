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

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.1,
        Icon = "rbxassetid://13456497554",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "WingbeatJump", "Bool", false },
            { "WingbeatReady", "Bool", false }
        }
    },
    Function = function(p1) -- Function | line: 45
        -- upvalues: v1 (ref), v2 (ref), v3 (ref), v4 (ref), v5 (ref), v6 (ref), v7 (ref)
        local Character = p1.Character
        local Stats = Character.Stats
        local UserStacks = game.ReplicatedStorage.GameData.UserStacks

        if runservice:IsServer() ~= true then
            coroutine.resume(coroutine.create(function() -- line: 159
                -- upvalues: p1 (copy), Character (copy), v2 (ref), v3 (ref), v4 (ref), v5 (ref), v6 (ref), v7 (ref)
                v7 = false
                v5 = true
                task.delay(0.5, function() -- line: 162
                    -- upvalues: v5 (ref)
                    v5 = false
                end)

                local clone = script.ClickPrompt:Clone()

                clone.Parent = p1.PlayerGui
                v3 = animmodule.LoadAnimation(Character.Humanoid, script.WingbeatPrepare)
                uis.InputBegan:Connect(function(p2) -- line: 169
                    -- upvalues: v5 (ref), v7 (ref)
                    if (p2.UserInputType == Enum.UserInputType.MouseButton1 or p2.KeyCode == Enum.KeyCode.ButtonR2) and v5 == false then
                        v7 = true
                    end
                end)
                clone.MobileFrame.AttackButton.TouchTap:Connect(function() -- line: 178
                    -- upvalues: v5 (ref), v7 (ref)
                    if v5 == false then
                        v7 = true
                    end
                end)
                clone.MobileFrame.AttackButton.MouseButton1Click:Connect(function() -- line: 184
                    -- upvalues: v5 (ref), v7 (ref)
                    if v5 == false then
                        v7 = true
                    end
                end)

                local HumanoidRootPart = Character.HumanoidRootPart

                v3:Play()

                local Health = Character.Humanoid.Health

                Character.Humanoid.JumpPower = 0

                local n1 = 0
                local Direction

                repeat
                    task.wait(0.004166666666666667)
                    n1 += 1

                    local v8 = camera.ViewportSize / 2
                    local v9 = camera:ViewportPointToRay(v8.X, v8.Y, 0)

                    Direction = v9.Direction

                    if v9.Direction.Y < 0 then
                        Direction = Vector3.new(Direction.X, 0.2, Direction.Z)
                    end

                    HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))
                until v7 == true or n1 >= 666 or Character.Humanoid.Health < Health or Character.Stats.StunTime.Value > 0

                Character.Humanoid.JumpPower = 60
                clone:Destroy()

                if v7 ~= true then
                    script.MightAswellJump:FireServer(false, "Cancel")
                    v3:Stop()

                    return
                end

                task.wait()
                v3:Stop()
                v2 = animmodule.LoadAnimation(Character.Humanoid, script.WingbeatLeap)
                v4 = animmodule.LoadAnimation(Character.Humanoid, script.WingbeatHit)
                v2:Play()
                task.delay(5, function() -- line: 217
                    -- upvalues: v2 (ref)
                    v2:Stop()
                end)

                local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

                BodyVelocity.Velocity = Direction * 80 + Vector3.new(0, 20, 0)
                BodyVelocity.MaxForce = Vector3.new(50000, 50000, 50000)
                Character.Humanoid.AutoRotate = false
                HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))
                script.MightAswellJump:FireServer(true)
                task.wait(0.1)
                script.MightAswellJump.OnClientEvent:Connect(function(p3) -- line: 240
                    -- upvalues: HumanoidRootPart (copy), BodyVelocity (copy), Character (copy), v2 (ref), v4 (ref), v6 (ref)
                    v6 = true
                    task.delay(0.5, function() -- line: 242
                        -- upvalues: v6 (ref)
                        v6 = false
                    end)

                    if Character.Humanoid:GetState() == Enum.HumanoidStateType.Freefall or Character.Humanoid:GetState() == Enum.HumanoidStateType.Jumping then
                        v2:Stop()
                        v4:Play()
                    end

                    BodyVelocity.Velocity = BodyVelocity.Velocity * Vector3.new(0.5, 0, 0.5) + Vector3.new(0, 100, 0)

                    local HumanoidRootPartPosition = p3.HumanoidRootPart.Position

                    task.wait()
                    HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, (Vector3.new(HumanoidRootPartPosition.X, HumanoidRootPart.Position.Y, HumanoidRootPartPosition.Z)))
                end)
                tick()

                local v10 = false
                local v11 = false
                local n2 = 0

                while true do
                    BodyVelocity.Velocity -= Vector3.new(0, 15, 0)

                    local v14
                    local v12 = v10
                    local v13 = n2

                    if v6 == false then
                        if workspace:Raycast(Character.HumanoidRootPart.Position, Vector3.new(0, -(1 + Character.Humanoid.HipHeight), 0), rayparams) then
                            v11 = true
                            v4:Stop()
                        end

                        if Character.Humanoid.FloorMaterial ~= Enum.Material.Air then
                            v12 = true
                        end

                        v14 = v11

                        if v12 == true then
                            v13 = n2 + 1

                            if v13 >= 15 then
                                v14 = true
                            end
                        end
                    else
                        v14 = v11
                    end

                    task.wait(0.05)

                    if v14 ~= true then
                        v10 = v12
                        v11 = v14
                        n2 = v13
                        continue
                    end

                    if v6 == false then
                        break
                    end

                    n2 = v13
                    v10 = v12
                    v11 = v14
                end

                Character.Humanoid.AutoRotate = true
                v2:Stop()
                BodyVelocity:Destroy()
                require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).RemoveStatusEffect(game.Players:GetPlayerFromCharacter(Character), "Invulnerable")
                script.MightAswellJump:FireServer(false)
                task.wait()
                v4:Stop()
                task.delay(0.25, function() -- line: 289
                    -- upvalues: v4 (ref)
                    v4:Stop()
                end)
            end))

            return
        end

        Stats.Variables.WingbeatReady.Value = true
        Character.HumanoidRootPart.Indicator:Play()

        local Highlight = Instance.new("Highlight", Character)

        Highlight.OutlineTransparency = 0
        Highlight.FillTransparency = 0.35
        Highlight.FillColor = Color3.fromRGB(255, 0, 255)
        game:GetService("Debris"):AddItem(Highlight, 0.5)
        task.delay(0.1, function() -- line: 58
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
        script.MightAswellJump.OnServerEvent:Connect(function(p4, p5, p6) -- line: 68
            -- upvalues: p1 (copy), Character (copy), Stats (copy)
            Character.Stats.Sprinting.CanSprintToggle.Value = true

            if p1 ~= p4 then
                return
            end

            Stats.Variables.WingbeatJump.Value = p5

            if p6 == "Cancel" then
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 10
            end

            task.wait()
            Character.Stats.Sprinting.Value = true
            Stats.Variables.WingbeatReady.Value = false
        end)
        Stats.Variables.WingbeatJump.Changed:Connect(function() -- line: 81
            -- upvalues: p1 (copy), Character (copy), Stats (copy), UserStacks (copy), v1 (ref)
            if Stats.Variables.WingbeatJump.Value ~= true or v1 ~= false then
                return
            end

            v1 = true
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 30
            Character.HumanoidRootPart.Leap:Play()
            task.wait(0.2)

            local v16 = false
            local n3 = 0

            require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).AddStatusEffectIndicator(game.Players:GetPlayerFromCharacter(Character), "Invulnerable", "rbxassetid://11322093465", nil)

            repeat
                Character.Stats.IFrames.Value = 0.5

                if Character.Stats.Cooldowns:FindFirstChild("Quick Swing").Value < 4 then
                    Character.Stats.Cooldowns:FindFirstChild("Quick Swing").Value = 4
                end

                coroutine.resume(coroutine.create(function() -- line: 103
                    -- upvalues: v16 (ref), n3 (ref), p1 (copy), Character (copy), Stats (copy), UserStacks (copy)
                    if not (n3 < 6) then
                        return
                    end

                    n3 += 1

                    local v17 = hitboxmodule.createHitbox(p1, Vector3.new(7.5, 7, 7.5), CFrame.new((Vector3.new(0, -0.5, 0))), 3)

                    if v17 and v16 == false then
                        v16 = true
                        script.MightAswellJump:FireClient(p1, v17.Parent)
                        Character.Weapon:FindFirstChild("UpperFire", true).Enabled = true
                        Character.Weapon:FindFirstChild("UpperTrail", true).Enabled = true
                        task.delay(0.1, function() -- line: 112
                            -- upvalues: Character (copy)
                            Character.Weapon:FindFirstChild("UpperFire", true).Enabled = false
                            Character.Weapon:FindFirstChild("UpperTrail", true).Enabled = false
                        end)

                        for _, child in pairs(Character.Weapon:GetChildren()) do
                            if child.Name == "Hit" then
                                child:Play()
                            end
                        end

                        Character.Weapon.shriek:Play()

                        local v18 = 1.5 - 0.1 * (UserStacks:FindFirstChild("Dante").Value - 1)

                        if #game.Teams.Users:GetPlayers() <= 1 then
                            v18 = 3
                        end

                        damagemodule.Stun(v17.Parent, v18, 25, Character.HumanoidRootPart.Position + Character.HumanoidRootPart.Velocity, p1)
                        datamanager.AwardPointsAndXP(p1, "Dante", 6, 20, "Stunned terminator with Wingbeat")
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 20

                        if v17.Parent.Parent == workspace.Players.Zombies then
                            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value /= 2
                        end

                        Stats.Variables.WingbeatJump.Value = false
                    end

                    n3 -= 1
                end))
                task.wait()
            until Stats.Variables.WingbeatJump.Value == false

            if v16 == true and Character.Stats.Cooldowns:FindFirstChild("Quick Swing").Value <= 4 then
                Character.Stats.Cooldowns:FindFirstChild("Quick Swing").Value = 0
            end

            require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).RemoveStatusEffect(game.Players:GetPlayerFromCharacter(Character), "Invulnerable")
            Character.Stats.Sprinting.Value = true
            Character.Stats.Sprinting.CanSprintToggle.Value = true
            Stats.Variables.WingbeatReady.Value = false
            v1 = false
        end)
    end
}
