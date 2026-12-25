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
        Icon = "rbxassetid://93128054651045",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.E
    },
    Function = function(p1) -- Function | line: 28
        local Character = p1.Character
        local UserStacks = game.ReplicatedStorage.GameData.UserStacks

        if swing == 1 then
            swing = 2
        elseif swing == 2 then
            swing = 1
        end

        if runservice:IsServer() == true then
            if Character.Stats.Variables:FindFirstChild("WingbeatReady").Value == false then
                Character.Stats.IFrames.Value = 0.8
                statusmodule.AddStatusEffectIndicator(p1, "Invulnerable", "rbxassetid://11322093465", 1.2)
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 22
                task.delay(0.1, function() -- line: 44
                    -- upvalues: p1 (copy), Character (copy), UserStacks (copy)
                    for _, child in pairs(Character.Weapon:GetChildren()) do
                        if child:IsA("Sound") and child.Name == "Swing" .. swing then
                            child:Play()
                        end
                    end

                    coroutine.resume(coroutine.create(function() -- line: 53
                        -- upvalues: Character (copy)
                        Character.Weapon:FindFirstChild("UpperFire", true).Enabled = true
                        Character.Weapon:FindFirstChild("UpperTrail", true).Enabled = true
                        task.wait(0.2)
                        Character.Weapon:FindFirstChild("UpperFire", true).Enabled = false
                        Character.Weapon:FindFirstChild("UpperTrail", true).Enabled = false
                    end))

                    local v1 = hitboxmodule.createHitbox(p1, Vector3.new(4, 5, 6), CFrame.new((Vector3.new(0, 0, -2))), 15)

                    if not v1 then
                        return
                    end

                    for _, child in pairs(Character.Weapon:GetChildren()) do
                        if child:IsA("Sound") and child.Name == "Hit" then
                            child:Play()
                        end
                    end

                    local v2 = 1 - 0.1 * (UserStacks:FindFirstChild("Dante").Value - 1)

                    if #game.Teams.Users:GetPlayers() <= 1 then
                        v2 = 2
                    end

                    if v1.Parent.Parent == workspace.Players.Zombies then
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value /= 2
                    end

                    damagemodule.Stun(v1.Parent, v2, 25, p1.Character.HumanoidRootPart.Position, p1)
                    datamanager.AwardPointsAndXP(p1, "Dante", 5, 15, "Stunned the terminator")
                end)
            end
        elseif Character.Stats.Variables:FindFirstChild("WingbeatReady").Value == false then
            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Swing" .. swing)):Play()
        end
    end
}
