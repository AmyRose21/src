-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
swing = 1

return {
    Stats = {
        Mouse1 = true,
        Cooldown = 2,
        Icon = "rbxassetid://93128054651045",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.F
    },
    Function = function(p1) -- Function | line: 23
        local Character = p1.Character
        local track = Character.Humanoid.Animator:LoadAnimation(script:FindFirstChild("Animation" .. swing))

        if swing == 1 then
            swing = 2
        elseif swing == 2 then
            swing = 1
        end

        if runservice:IsServer() == true then
            task.delay(0.1, function() -- line: 35
                -- upvalues: p1 (copy), Character (copy)
                for _, child in pairs(Character.Weapon:GetChildren()) do
                    if child:IsA("Sound") and child.Name == "Swing" .. swing then
                        child:Play()
                    end
                end

                coroutine.resume(coroutine.create(function() -- line: 44
                    -- upvalues: Character (copy)
                    Character.Weapon:FindFirstChild("UpperFire", true).Enabled = true
                    Character.Weapon:FindFirstChild("UpperTrail", true).Enabled = true
                    task.wait(0.2)
                    Character.Weapon:FindFirstChild("UpperFire", true).Enabled = false
                    Character.Weapon:FindFirstChild("UpperTrail", true).Enabled = false
                end))

                local v1 = hitboxmodule.createHitbox(p1, Vector3.new(4, 3, 5), CFrame.new((Vector3.new(0, 0, -2))), 15)

                if v1 and v1.Parent.Stats.StunTime.Value <= 0 then
                    damagemodule.Damage(v1.Parent, 15)
                end
            end)
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 2
        else
            track:Play()
        end
    end
}
