-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)

return {
    Stats = {
        Mouse1 = true,
        Cooldown = 1.3,
        Icon = "rbxassetid://53797048",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.F
    },
    Function = function(p1) -- Function | line: 20
        local Character = p1.Character

        if runservice:IsServer() == true then
            for _, child in pairs(Character.HumanoidRootPart.FeetAttach:GetChildren()) do
                if child.Name == "footstep" then
                    child.Volume = 0
                end
            end

            Character.Humanoid.AutoRotate = false
            task.delay(0.15, function() -- line: 34
                -- upvalues: p1 (copy), Character (copy)
                Character.HumanoidRootPart:FindFirstChild("Slam"):Play()

                local v1 = hitboxmodule.createHitbox(p1, Vector3.new(6, 5, 10), CFrame.new((Vector3.new(0, -5, -4))), 5)

                if v1 then
                    damagemodule.Damage(v1.Parent, 125, p1)
                end

                task.wait(0.5)
                Character.Humanoid.AutoRotate = true

                for _, child in pairs(Character.HumanoidRootPart.FeetAttach:GetChildren()) do
                    if child.Name == "footstep" then
                        child.Volume = 0.5
                    end
                end
            end)
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 2
        else
            Character.Humanoid.Animator:LoadAnimation(script.Swing1):Play()

            local BodyPosition = Instance.new("BodyPosition", Character.HumanoidRootPart)

            BodyPosition.MaxForce = Vector3.new(5E+06, 0, 5E+06)
            BodyPosition.Position = Character.HumanoidRootPart.Position
            game:GetService("Debris"):AddItem(BodyPosition, 1)
        end
    end
}
