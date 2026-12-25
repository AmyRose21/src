-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
debris = game:GetService("Debris")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.CollisionGroup = "Player"
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes
}

function toggleMassless(p1, p2) -- line: 17
    for _, child in pairs(p1:GetChildren()) do
        if child:IsA("BasePart") then
            child.Massless = p2
        end
    end
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1.3,
        Icon = "rbxassetid://281276089",
        LayoutOrder = 2,
        Debounce = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.E,
        Variables = { { "ChargeVictim", "Object", nil } }
    },
    Function = function(p3) -- Function | line: 44
        local Character = p3.Character

        if runservice:IsServer() ~= true then
            coroutine.resume(coroutine.create(function() -- line: 191
                -- upvalues: Character (copy)
                local FieldOfView = workspace.CurrentCamera.FieldOfView

                repeat
                    local CurrentCamera = workspace.CurrentCamera
                    local v1 = CurrentCamera.ViewportSize / 2
                    local Direction = CurrentCamera:ViewportPointToRay(v1.X, v1.Y, 100).Direction
                    local HumanoidRootPart = Character.HumanoidRootPart
                    local v2 = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))

                    script.Turn:FireServer(v2)
                    task.wait()
                until Character.HumanoidRootPart:FindFirstChild("ChargeVelocity") ~= nil

                task.wait()

                if not Character.HumanoidRootPart:WaitForChild("ChargeVelocity", 1e999) then
                    return
                end

                tweenservice:Create(workspace.CurrentCamera, TweenInfo.new(1), {
                    FieldOfView = FieldOfView + 40
                }):Play()

                local n1 = 3

                repeat
                    task.wait()

                    local LookVector = Character.HumanoidRootPart.CFrame.LookVector
                    local v3 = Character.HumanoidRootPart.Velocity.Unit.Y * 5

                    if v3 <= 0 then
                        v3 = 0
                    end

                    if workspace:Raycast(Character.HumanoidRootPart.Position, LookVector * n1 + Vector3.new(0, v3, 0), rayparams) then
                        script.Hitwall:FireServer()
                    end

                    if Character.Stats.Variables.ChargeVictim.Value ~= nil then
                        n1 = 5
                    else
                        local CurrentCamera = workspace.CurrentCamera
                        local v4 = CurrentCamera.ViewportSize / 2
                        local Direction = CurrentCamera:ViewportPointToRay(v4.X, v4.Y, 100).Direction
                        local HumanoidRootPart = Character.HumanoidRootPart
                        local v5 = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))

                        script.Turn:FireServer(v5)
                    end
                until Character.HumanoidRootPart:FindFirstChild("ChargeVelocity") == nil

                tweenservice:Create(workspace.CurrentCamera, TweenInfo.new(0.25), {
                    FieldOfView = FieldOfView
                }):Play()
            end))

            return
        end

        local t1 = {}
        local v6 = animmodule.LoadAnimation(Character.Humanoid, script.Windup)

        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 18
        v6:Play()
        Character.Stats.Sprinting.Value = false
        task.delay(0.1, function() -- line: 60
        end)

        local BodyGyro = Instance.new("BodyGyro", Character.HumanoidRootPart)

        BodyGyro.MaxTorque = Vector3.new(5E+05, 5E+05, 5E+05)
        BodyGyro.CFrame = Character.HumanoidRootPart.CFrame
        BodyGyro.D = 0
        Character.HumanoidRootPart.Indicator:Play()
        task.wait(0.55)
        Character.Stats.Sprinting.Value = true
        v6:Stop()

        local v7 = animmodule.LoadAnimation(Character.Humanoid, script.Charge)
        local n2 = 0

        Character.Humanoid.AutoRotate = false

        local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

        BodyVelocity.MaxForce = Vector3.new(6E+05, 0, 6E+05)
        BodyVelocity.Name = "ChargeVelocity"

        local NumberValue = Instance.new("NumberValue", Character)

        NumberValue.Value = 75
        tweenservice:Create(BodyGyro, TweenInfo.new(2, Enum.EasingStyle.Linear), {
            D = 2000
        }):Play()
        tweenservice:Create(NumberValue, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {
            Value = 100
        }):Play()

        local v8 = false

        Character.HumanoidRootPart.Charge:Play()
        v7:Play()

        local v9
        local v10 = false

        task.delay(5, function() -- line: 118
            -- upvalues: v10 (ref)
            v10 = true
        end)

        repeat
            task.wait()

            for _, child in pairs(Character.Stats.Cooldowns:GetChildren()) do
                if child.Value < 2 then
                    child.Value = 2
                end
            end

            BodyVelocity.Velocity = Character.HumanoidRootPart.CFrame.LookVector * NumberValue.Value
            n2 += 0.5
            coroutine.resume(coroutine.create(function() -- line: 134
                -- upvalues: p3 (copy), Character (copy), t1 (copy), v9 (ref)
                v9 = hitboxmodule.createHitbox(p3, Vector3.new(5, 5, 6), CFrame.new((Vector3.new(0, 0, -3))), 3)

                if v9 then
                    if v9:FindFirstChild("HitEvent") == nil and not table.find(t1, v9) then
                        damagemodule.Damage(v9.Parent, 15, p3, true)
                        table.insert(t1, v9)
                    elseif v9:FindFirstChild("HitEvent") ~= nil then
                        damagemodule.Stun(Character, 1.25, 50, v9.Parent.HumanoidRootPart.Position)
                    end
                end
            end))
            script.Hitwall.OnServerEvent:Connect(function(_) -- line: 147
                -- upvalues: Character (copy), n2 (ref), v8 (ref)
                if v8 ~= false then
                    return
                end

                v8 = true
                n2 = 50
                Character.HumanoidRootPart.Charge:Stop()
                Character.HumanoidRootPart.ChargeHit:Play()
            end)
        until n2 >= 50 or v10 == true or Character.Stats.StunTime.Value > 0

        v7:Stop()

        if Character.Stats.StunTime.Value > 0 then
            Character.HumanoidRootPart.Charge:Stop()
            Character.HumanoidRootPart.Parry:Play()
        end

        if v8 == false then
            Character.Humanoid.AutoRotate = true
        elseif Character.Stats.StunTime.Value <= 0 then
            local BodyPosition = Instance.new("BodyPosition", Character.HumanoidRootPart)

            BodyPosition.MaxForce = Vector3.new(5E+05, 0, 5E+05)
            BodyPosition.Position = Character.HumanoidRootPart.Position
            game:GetService("Debris"):AddItem(BodyPosition, 1.2)
            task.delay(1.2, function() -- line: 176
                -- upvalues: Character (copy)
                Character.Humanoid.AutoRotate = true
            end)
        end

        BodyVelocity:Destroy()
        BodyGyro:Destroy()
        NumberValue:Destroy()
    end
}
