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
        Icon = "rbxassetid://55582919",
        LayoutOrder = 1,
        Debounce = 0.6,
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

        local v2 = runservice:IsServer() == true
        local v3

        if v2 then
            Character.Humanoid.WalkSpeed += 15
            Character.HumanoidRootPart:FindFirstChild("Swing" .. swing):Play()
            task.delay(0.166, function() -- line: 44
                -- upvalues: p1 (copy), Character (copy)
                Character.Humanoid.WalkSpeed -= 20
                task.delay(0.332, function() -- line: 47
                    -- upvalues: Character (copy)
                    Character.Humanoid.WalkSpeed += 5
                end)

                local v4 = hitboxmodule.createHitbox(p1, Vector3.new(5, 6, 6.5), CFrame.new((Vector3.new(0, 0, -1.5))), 17)

                if v4 then
                    damagemodule.Damage(v4.Parent, 35, p1)
                end
            end)
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1.6
            v3 = Character.Stats.Cooldowns:FindFirstChild("KICK").Value <= 1.6
        else
            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Swing" .. swing)):Play()
        end

        if (not v2 or v3) and v2 then
            Character.Stats.Cooldowns:FindFirstChild("KICK").Value = 1.6
        end
    end
}
