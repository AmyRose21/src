-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
indicatormodule = require(game.ReplicatedStorage.GameModules.IndicatorModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
swing = 1

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1.3,
        Icon = "rbxassetid://93920223124449",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.E,
        Variables = { { "DetonateMode", "Bool", false } }
    },
    Function = function(p1) -- Function | line: 26
        local Character = p1.Character
        local v1 = runservice:IsServer() == true
        local v2

        if v1 then
            if Character.Stats.Variables.DetonateMode.Value ~= false or Character.Stats.Variables.ImplantMode.Value ~= false then
                Character.Stats.Variables.DetonateMode.Value = false
                task.wait(0.02)
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 6

                return
            end

            v2 = Character.Stats.Variables.Sonar.Value == false
        else
            coroutine.resume(coroutine.create(function() -- line: 98
                -- upvalues: p1 (copy), Character (copy)
                local Mouse = p1:GetMouse()
                local v3 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("DetonateMode"))

                repeat
                    task.wait()
                until Character.Stats.Variables.DetonateMode.Value == true

                Character.Humanoid.AutoRotate = false
                v3:Play()

                repeat
                    task.wait()

                    local HitPosition = Mouse.Hit.Position

                    tweenservice:Create(Character.HumanoidRootPart, TweenInfo.new(0.1), {
                        CFrame = CFrame.lookAt(Character.HumanoidRootPart.Position, (Vector3.new(HitPosition.X, Character.HumanoidRootPart.Position.Y, HitPosition.Z)))
                    }):Play()
                until Character.Stats.Variables.DetonateMode.Value == false

                Character.Humanoid.AutoRotate = true
                v3:Stop()
            end))
        end

        if v1 and not v2 or not v1 then
            return
        end

        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1
        Character.Humanoid.WalkSpeed -= 5
        task.wait()
        Character.Stats.Variables.DetonateMode.Value = true

        local n1 = 0
        local v5 = false

        task.delay(0.5, function() -- line: 40
            -- upvalues: v5 (ref)
            v5 = true
        end)

        for _, child in pairs(workspace.GameObjects:GetChildren()) do
            if child.Name == "Mine" then
                child.notif:Play()
                child.Particle.ParticleEmitter.Enabled = true

                local clone = script.SweepDetonate:Clone()

                clone.Parent = p1.PlayerGui
                clone.Adornee = child.Display
                task.delay(0.5, function() -- line: 52
                    -- upvalues: clone (copy)
                    clone.ImageButton.ImageColor3 = Color3.fromRGB(255, 0, 0)
                    clone.ImageButton.BackgroundColor3 = Color3.fromRGB(130, 130, 130)
                end)
                clone.ImageButton.MouseButton1Click:Connect(function() -- line: 57
                    -- upvalues: Character (copy), n1 (ref), v5 (ref), child (copy), clone (copy)
                    if not (n1 < 3) or child.Transparency == 1 or v5 ~= true then
                        return
                    end

                    child.Script.ManualDetonate:Fire()
                    child.hangup:Play()
                    child.Particle.ParticleEmitter.Enabled = false
                    clone.Enabled = false
                    n1 += 1

                    if n1 >= 3 then
                        Character.Stats.Variables.DetonateMode.Value = false
                    end
                end)
            end
        end

        repeat
            task.wait()
        until Character.Stats.Variables.DetonateMode.Value == false

        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 12

        for _, child in pairs(workspace.GameObjects:GetChildren()) do
            if child.Name == "Mine" then
                child.hangup:Play()
                child.Particle.ParticleEmitter.Enabled = false
            end
        end

        for _, child in pairs(p1.PlayerGui:GetChildren()) do
            if child.Name == "SweepDetonate" then
                child:Destroy()
            end
        end

        Character.Humanoid.WalkSpeed += 5
    end
}
