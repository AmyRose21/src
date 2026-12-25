-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
indicatormodule = require(game.ReplicatedStorage.GameModules.IndicatorModule)

function Swing() -- line: 6
    local v1 = remotes.MakeHitbox:InvokeServer(Vector3.new(3, 6, 6), CFrame.new((Vector3.new(0, 0, -1))), 10)

    if v1 then
        game.ReplicatedStorage.Remotes.DealDamage:FireServer(v1, 20)
    end
end

swing = 1

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1.3,
        Icon = "rbxassetid://157542205",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.R
    },
    Function = function(p1) -- Function | line: 28
        local Character = p1.Character

        Character.Humanoid.Animator:LoadAnimation(script:FindFirstChild("Swing1"))

        if runservice:IsServer() == true then
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 15
        else
            local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting)

            game:GetService("Debris"):AddItem(ColorCorrectionEffect, 6)
            tweenservice:Create(ColorCorrectionEffect, TweenInfo.new(1), {
                Brightness = -0.25,
                Contrast = -0.25
            }):Play()

            for _, child in pairs(workspace.Players.Users:GetChildren()) do
                local v2 = indicatormodule.Indicate(child, Color3.fromRGB(255, 0, 255))

                coroutine.resume(coroutine.create(function() -- line: 42
                    -- upvalues: child (copy), v2 (copy)
                    for _ = 1, 50 do
                        task.wait(0.1)

                        if child:FindFirstChild("Stats") and child.Stats.Variables:FindFirstChild("Smokescreen") ~= nil and child.Stats.Variables.Smokescreen.Value == true then
                            indicatormodule.Destroy(v2)
                        end
                    end

                    indicatormodule.Destroy(v2)
                end))
            end

            task.delay(5, function() -- line: 52
                -- upvalues: ColorCorrectionEffect (copy)
                tweenservice:Create(ColorCorrectionEffect, TweenInfo.new(1), {
                    Brightness = 0,
                    Contrast = 0
                }):Play()
                task.wait(1.1)
                ColorCorrectionEffect:Destroy()
            end)
        end
    end
}
