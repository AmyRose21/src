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
    Function = function(p1) -- Function | line: 27
        local Character = p1.Character
        local v1 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Swing"))

        if runservice:IsServer() == true then
            task.delay(0.1, function() -- line: 32
                -- upvalues: p1 (copy), Character (copy)
                Character.HumanoidRootPart.Swing:Play()

                local v2 = hitboxmodule.createHitbox(p1, Vector3.new(4, 3, 5), CFrame.new((Vector3.new(0, 0, -2))), 15)

                if v2 then
                    print(v2)

                    if v2.Parent.Stats.StunTime.Value <= 0 and v2.Parent.Humanoid.Health > 0 then
                        damagemodule.Damage(v2.Parent, 10, nil, true)
                        Character.Humanoid.WalkSpeed -= 15
                        datamanager.AwardPointsAndXP(p1, "Dante", 2, 0, "Attacked user as zombie")
                        task.delay(1, function() -- line: 42
                            -- upvalues: Character (copy)
                            Character.Humanoid.WalkSpeed += 15
                        end)
                    end
                end
            end)
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 2
        else
            v1:Play()
        end
    end
}
