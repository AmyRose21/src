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
        Cooldown = 0.3,
        Icon = "rbxassetid://13465353841",
        LayoutOrder = 1,
        Debounce = 0.2,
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

        if runservice:IsServer() == true then
            if Character.Stats.Variables.HookVictim.Value ~= nil then
                if Character.Stats.Variables.HookVictim.Value ~= nil then
                end
            elseif Character.Stats.Variables:FindFirstChild("Aiming").Value == false and Character.Stats.Variables:FindFirstChild("HookAiming").Value == false and Character.Stats.Variables:FindFirstChild("WingbeatJump").Value == false then
                Character.Humanoid.WalkSpeed += 10
                task.delay(0.166, function() -- line: 48
                    -- upvalues: p1 (copy), Character (copy)
                    Character.Humanoid.WalkSpeed -= 10

                    local v2 = hitboxmodule.createHitbox(p1, Vector3.new(7, 10, 8.5), CFrame.new((Vector3.new(0, -1.5, -3))), 10)

                    if v2 then
                        damagemodule.Damage(v2.Parent, 30, p1)
                    end
                end)
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1.6
                Character.HumanoidRootPart:FindFirstChild("Swing" .. swing):Play()
            end
        elseif Character.Stats.Variables:FindFirstChild("Aiming").Value == false and Character.Stats.Variables:FindFirstChild("HookAiming").Value == false and Character.Stats.Variables:FindFirstChild("WingbeatJump").Value == false and Character.Stats.Variables.HookVictim.Value == nil then
            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Swing" .. swing)):Play()
        end
    end
}
