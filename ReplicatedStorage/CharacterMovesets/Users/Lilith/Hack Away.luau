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
game:GetService("CollectionService")

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1,
        Icon = "rbxassetid://93128054651045",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.R
    },
    Function = function(p1) -- Function | line: 30
        local Character = p1.Character
        local _ = game.ReplicatedStorage.GameData.UserStacks

        if swing == 1 then
            swing = 2
        elseif swing == 2 then
            swing = 1
        end

        if runservice:IsServer() ~= true then
            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Slash")):Play()

            return
        end

        Character.Stats.IFrames.Value = 0.8
        statusmodule.AddStatusEffectIndicator(p1, "Invulnerable", "rbxassetid://11322093465", 1.2)
        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 16
        Character.Weapon.Ready:Play()
        task.delay(0.3, function() -- line: 48
            -- upvalues: p1 (copy), Character (copy)
            Character.Weapon.Swing:Play()

            local v1 = hitboxmodule.createHitbox(p1, Vector3.new(4, 5, 6), CFrame.new((Vector3.new(0, 0, -2))), 15)

            if v1 then
                Character.Weapon.Hit:Play()

                if v1.Parent.Parent == workspace.Players.Zombies then
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value /= 2
                end

                damagemodule.Stun(v1.Parent, 2, 25, p1.Character.HumanoidRootPart.Position, p1)
                datamanager.AwardPointsAndXP(p1, "Trullian", 5, 15, "Stunned the terminator")
            end

            task.wait(0.7)
        end)
    end
}
