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

function ActivateCombo(p1) -- line: 15
    if p1.Stats.Variables.ComboActive.Value ~= false then
        return
    end

    p1.Stats.Variables.ComboActive.Value = true

    local v2 = 100
    local Value = p1.Stats.Variables.HitCount.Value

    repeat
        task.wait(0.01)
        v2 -= 1

        if Value < p1.Stats.Variables.HitCount.Value then
            v2 = 100
            Value = p1.Stats.Variables.HitCount.Value
        end
    until v2 <= 0 or p1.Stats.Variables.HitCount.Value >= 3

    p1.Stats.Variables.ComboActive.Value = false
    p1.Stats.Variables.HitCount.Value = 0
end

swing = 1

return {
    Stats = {
        Mouse1 = true,
        Cooldown = 1.3,
        Icon = "rbxassetid://116795584897689",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.F,
        Variables = {
            { "HitCount", "Number", 0 },
            { "ComboActive", "Bool", false }
        }
    },
    Function = function(p2) -- Function | line: 53
        local Character = p2.Character

        if swing == 1 then
            swing = 2
        elseif swing == 2 then
            swing = 1
        end

        if runservice:IsServer() ~= true then
            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Swing" .. swing)):Play()

            return
        end

        local n1 = 25
        local n2 = 25

        if Character.Stats.Variables.ComboActive.Value == true then
            n1 = 120
            n2 = 120
        end

        Character.Humanoid.WalkSpeed += n2
        task.delay(0.1, function() -- line: 70
            -- upvalues: p2 (copy), Character (copy), n1 (ref)
            local n3 = 5
            local n4 = 5

            if Character.Stats.Variables.ComboActive.Value == true then
                n3 = 0
                n4 = 0
            end

            Character.Humanoid.WalkSpeed -= n1 + n4

            local v3 = hitboxmodule.createHitbox(p2, Vector3.new(5, 6, 7), CFrame.new((Vector3.new(0, 0, -2))), 15)

            if v3 then
                local v4

                if v3.Parent:FindFirstChild("HomestuckFlag") ~= nil then
                    local HomestuckFlag = v3.Parent:FindFirstChild("HomestuckFlag")

                    HomestuckFlag.Value += 1

                    if HomestuckFlag.Value == 1 then
                        v4 = 10
                    elseif HomestuckFlag.Value >= 2 then
                        v4 = 5
                        HomestuckFlag:Destroy()
                    else
                        v4 = 20
                    end
                else
                    local NumberValue = Instance.new("NumberValue", v3.Parent)

                    NumberValue.Name = "HomestuckFlag"
                    NumberValue.Value = 0
                    v4 = 20
                    game:GetService("Debris"):AddItem(NumberValue, 2.5)
                end

                damagemodule.Damage(v3.Parent, v4, p2)
                Character.Stats.Variables.RageMeter.Value += v4
                Character.Stats.Variables.HitCount.Value += 1
                coroutine.resume(coroutine.create(function() -- line: 102
                    -- upvalues: Character (copy)
                    ActivateCombo(Character)
                end))
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 0.45

                if Character.Stats.Variables.HitCount.Value >= 3 then
                    Character.Stats.Variables.HitCount.Value = 0
                    Character.Stats.Variables.ComboActive.Value = false
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 2
                end
            end

            local n5 = 0

            coroutine.resume(coroutine.create(function() -- line: 114
                -- upvalues: n3 (ref), v3 (copy), n5 (ref), Character (copy)
                repeat
                    n5 += 0.01
                    task.wait(0.01)
                until n5 >= 0.15 or v3 ~= nil

                Character.Humanoid.WalkSpeed += n3
            end))
        end)
        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1.4
        Character.HumanoidRootPart:FindFirstChild("Swing" .. swing):Play()
    end
}
