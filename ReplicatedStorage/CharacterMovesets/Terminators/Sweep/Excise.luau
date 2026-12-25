-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)

function Swing() -- line: 8
    local v1 = remotes.MakeHitbox:InvokeServer(Vector3.new(3, 6, 6), CFrame.new((Vector3.new(0, 0, -1))), 10)

    if v1 then
        game.ReplicatedStorage.Remotes.DealDamage:FireServer(v1, 20)
    end
end

swing = 1

return {
    Stats = {
        Mouse1 = true,
        Cooldown = 1.3,
        Icon = "rbxassetid://512469587",
        LayoutOrder = 1,
        Debounce = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.F
    },
    Function = function(p1) -- Function | line: 31
        local Character = p1.Character

        if swing == 1 then
            swing = 2
        elseif swing == 2 then
            swing = 1
        end

        if Character.Stats.Variables.ImplantMode.Value == false then
            if runservice:IsServer() == true then
                if Character.Stats.Variables.DetonateMode.Value == false then
                    Character.Humanoid.WalkSpeed += 15
                    task.delay(0.166, function() -- line: 45
                        -- upvalues: p1 (copy), Character (copy)
                        Character.Humanoid.WalkSpeed -= 15

                        local v2 = hitboxmodule.createHitbox(p1, Vector3.new(5, 8, 6.5), CFrame.new((Vector3.new(0, -1.5, -2))), 17)

                        if v2 then
                            print("hit")
                            damagemodule.Damage(v2.Parent, 35, p1)
                        end
                    end)
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1.6
                    Character.HumanoidRootPart:FindFirstChild("Swing" .. swing):Play()
                end
            elseif Character.Stats.Variables.DetonateMode.Value == false then
                animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Swing" .. swing)):Play()
            end
        end
    end
}
