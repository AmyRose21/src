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

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.1,
        Icon = "rbxassetid://13456497554",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = { { "WingbeatJump", "Bool", false } }
    },
    Function = function(p1) -- Function | line: 44
        -- upvalues: v1 (ref), v2 (ref), v3 (ref), v4 (ref), v5 (ref), v6 (ref)
        local Character = p1.Character
        local Stats = Character.Stats
        local _ = game.ReplicatedStorage.GameData.UserStacks

        if runservice:IsServer() ~= true then
            coroutine.resume(coroutine.create(function() -- line: 127
                -- upvalues: p1 (copy), Character (copy), v2 (ref), v3 (ref), v4 (ref), v5 (ref), v6 (ref)
                v6 = false
                v5 = true
                task.delay(0.5, function() -- line: 130
                    -- upvalues: v5 (ref)
                    v5 = false
                end)

                local clone = script.ClickPrompt:Clone()

                clone.Parent = p1.PlayerGui
                v3 = animmodule.LoadAnimation(Character.Humanoid, script.WingbeatPrepare)
                uis.InputBegan:Connect(function(p2) -- line: 137
                    -- upvalues: v5 (ref), v6 (ref)
                    if (p2.UserInputType == Enum.UserInputType.MouseButton1 or p2.KeyCode == Enum.KeyCode.ButtonR2) and v5 == false then
                        v6 = true
                    end
                end)
                clone.MobileFrame.AttackButton.TouchTap:Connect(function() -- line: 146
                    -- upvalues: v5 (ref), v6 (ref)
                    if v5 == false then
                        v6 = true
                    end
                end)
                clone.MobileFrame.AttackButton.MouseButton1Click:Connect(function() -- line: 152
                    -- upvalues: v5 (ref), v6 (ref)
                    if v5 == false then
                        v6 = true
                    end
                end)

                local HumanoidRootPart = Character.HumanoidRootPart

                v3:Play()

                local Health = Character.Humanoid.Health

                Character.Humanoid.JumpPower = 0

                local n1 = 0
                local Direction

                repeat
                    task.wait()
                    n1 += 1

                    local v7 = camera.ViewportSize / 2
                    local v8 = camera:ViewportPointToRay(v7.X, v7.Y, 0)

                    Direction = v8.Direction

                    if v8.Direction.Y < 0.2 then
                        Direction = Vector3.new(Direction.X, 0.2, Direction.Z)
                    end

                    HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))
                until v6 == true or n1 >= 666 or Character.Humanoid.Health < Health or Character.Stats.StunTime.Value > 0

                Character.Humanoid.JumpPower = 60
                clone:Destroy()

                if v6 ~= true then
                    script.MightAswellJump:FireServer(false, "Cancel")
                    v3:Stop()

                    return
                end

                task.wait()
                v3:Stop()
                v2 = animmodule.LoadAnimation(Character.Humanoid, script.WingbeatLeap)
                v4 = animmodule.LoadAnimation(Character.Humanoid, script.WingbeatHit)
                v2:Play()
                task.delay(5, function() -- line: 184
                    -- upvalues: v2 (ref)
                    v2:Stop()
                end)

                local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

                BodyVelocity.Velocity = Direction * 120 + Vector3.new(0, 20, 0)
                BodyVelocity.MaxForce = Vector3.new(50000, 50000, 50000)
                Character.Humanoid.AutoRotate = false
                HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))
                script.MightAswellJump:FireServer(true)
                task.wait(0.1)
                tick()

                local v9 = false

                repeat
                    BodyVelocity.Velocity -= Vector3.new(0, 8, 0)

                    if workspace:Raycast(Character.HumanoidRootPart.Position, Vector3.new(0, -(1 + Character.Humanoid.HipHeight), 0), rayparams) then
                        print("landed ray")
                        v9 = true
                        v4:Stop()
                    end

                    wait()
                until v9 == true

                Character.Humanoid.AutoRotate = true
                v2:Stop()
                BodyVelocity:Destroy()
                require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).RemoveStatusEffect(game.Players:GetPlayerFromCharacter(Character), "Invulnerable")
                script.MightAswellJump:FireServer(false)
                task.wait()
                v4:Stop()
                task.delay(0.25, function() -- line: 235
                    -- upvalues: v4 (ref)
                    v4:Stop()
                end)
            end))

            return
        end

        Character.HumanoidRootPart.Indicator:Play()

        local Highlight = Instance.new("Highlight", Character)

        Highlight.OutlineTransparency = 0
        Highlight.FillTransparency = 0.35
        Highlight.FillColor = Color3.fromRGB(255, 0, 255)
        game:GetService("Debris"):AddItem(Highlight, 0.5)
        task.delay(0.1, function() -- line: 56
            -- upvalues: Highlight (copy)
            tweenservice:Create(Highlight, TweenInfo.new(0.25), {
                FillTransparency = 1,
                OutlineTransparency = 1
            }):Play()
        end)
        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 20
        Character.Stats.Sprinting.Value = false
        task.wait()
        Character.Stats.Sprinting.CanSprintToggle.Value = false
        script.MightAswellJump.OnServerEvent:Connect(function(p3, p4, _) -- line: 66
            -- upvalues: p1 (copy), Character (copy), Stats (copy)
            Character.Stats.Sprinting.CanSprintToggle.Value = true

            if p1 == p3 then
                Stats.Variables.WingbeatJump.Value = p4
            end

            task.wait()
            Character.Stats.Sprinting.Value = true
        end)
        Stats.Variables.WingbeatJump.Changed:Connect(function() -- line: 75
            -- upvalues: p1 (copy), Character (copy), Stats (copy), v1 (ref)
            if Stats.Variables.WingbeatJump.Value ~= true or v1 ~= false then
                return
            end

            v1 = true
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 20
            Character.HumanoidRootPart.Leap:Play()
            task.wait(0.2)
            require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).AddStatusEffectIndicator(game.Players:GetPlayerFromCharacter(Character), "Invulnerable", "rbxassetid://11322093465", nil)

            repeat
                game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("Afterimage", {
                    Count = 2,
                    Interval = 0.5,
                    FadeTime = 0.025,
                    Transparency = 0.75,
                    Model = Character,
                    ColorData = { Color3.fromRGB(70, 50, 65) }
                })
                Character.Stats.IFrames.Value = 1

                local v11 = hitboxmodule.createHitbox(p1, Vector3.new(6, 7, 6), CFrame.new((Vector3.new(0, -0.5, 0))), 5)

                if v11 then
                    damagemodule.Damage(v11.Parent, 20, p1, true)

                    for _, child in pairs(Character.Weapon:GetChildren()) do
                        if child.Name == "Hit" then
                            child:Play()
                        end
                    end

                    datamanager.AwardPointsAndXP(p1, "Dante", 4, 0, "Landed leap ability")
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 20
                    script.MightAswellJump:FireClient(p1, v11.Parent)
                    Stats.Variables.WingbeatJump.Value = false
                end

                task.wait()
            until Stats.Variables.WingbeatJump.Value == false

            require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).RemoveStatusEffect(game.Players:GetPlayerFromCharacter(Character), "Invulnerable")
            Character.Stats.Sprinting.Value = true
            Character.Stats.Sprinting.CanSprintToggle.Value = true
            v1 = false
        end)
    end
}
