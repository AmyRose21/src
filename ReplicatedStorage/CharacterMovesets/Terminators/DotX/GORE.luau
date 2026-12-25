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
        Icon = "rbxassetid://13050670424",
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

        if Character.Stats.Variables.InSpectator.Value == false and Character.Stats.Variables.Spindashing.Value == false then
            if runservice:IsServer() == true then
                Character.HumanoidRootPart:FindFirstChild("Swing" .. swing):Play()
                task.delay(0.166, function() -- line: 45
                    -- upvalues: p1 (copy)
                    local v2 = hitboxmodule.createHitbox(p1, Vector3.new(4, 5, 5), CFrame.new((Vector3.new(0, -0.75, -1.5))), 15)

                    if v2 then
                        damagemodule.Damage(v2.Parent, 30, p1)
                    end
                end)
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1.2
            else
                animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Swing" .. swing)):Play()
            end
        end
    end
}
