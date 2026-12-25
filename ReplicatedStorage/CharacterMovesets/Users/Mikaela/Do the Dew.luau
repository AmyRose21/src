-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
statusmodule = require(game.ReplicatedStorage.GameModules.StatusEffectIndicators)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

swing = 1

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1,
        Icon = "rbxassetid://178587598",
        LayoutOrder = 3,
        Name = script.Name,
        Keybind = Enum.KeyCode.E,
        Variables = { { "Dewcharged", "Bool", false } }
    },
    Function = function(p1) -- Function | line: 32
        local Character = p1.Character
        local _ = game.ReplicatedStorage.GameData.UserStacks

        if Character.Stats.Variables.Smokescreen.Value == false and Character.Stats.Variables.Sniping.Value == false then
            if runservice:IsServer() == true then
                if Character.Stats.Variables.Dewcharged.Value == false then
                    Character.Soda.Transparency = 0
                    Character.Soda.OpenSound:Play()

                    if Character.Stats.Cooldowns:FindFirstChild("Snipe").Value < 2 then
                        Character.Stats.Cooldowns:FindFirstChild("Snipe").Value = 1.5
                    end

                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 15.8
                    task.wait(0.3)
                    Character.Soda.DrinkSound:Play()
                    task.wait(0.5)
                    Character.Soda.DrinkSound:Stop()
                    Character.Soda.OpenSound:Stop()
                    Character.Soda.Throw:Play()
                    Character.Soda.Transparency = 1
                    Character.Stats.Variables.Dewcharged.Value = true
                    Character.Weapon.Empowered:Play()
                    Character.Weapon:FindFirstChild("Glow", true).Enabled = true
                    Character.Weapon:FindFirstChild("CritCharge", true).Enabled = true

                    repeat
                        task.wait()
                    until Character.Stats.Cooldowns:FindFirstChild(script.Name).Value <= 0 or Character.Stats.Variables.Dewcharged.Value == false

                    if Character.Stats.Cooldowns:FindFirstChild(script.Name).Value <= 0 then
                        Character.Stats.Variables.Dewcharged.Value = false
                        Character.Stats.Variables.Charge.Value = 0
                    end

                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 30
                    Character.Weapon.Empowered:Stop()
                    Character.Weapon:FindFirstChild("Glow", true).Enabled = false
                    Character.Weapon:FindFirstChild("CritCharge", true).Enabled = false
                end
            else
                animmodule.LoadAnimation(Character.Humanoid, script.Drink):Play()
                task.delay(0.85, function() -- line: 73
                    -- upvalues: Character (copy)
                    local clone = Character.Soda:Clone()

                    clone.Parent = workspace.GameObjects
                    clone.CanCollide = true
                    clone.Transparency = 0
                    game:GetService("Debris"):AddItem(clone, 5)
                end)
            end
        end
    end
}
