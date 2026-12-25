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

local CollectionService = game:GetService("CollectionService")

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1,
        Icon = "rbxassetid://93128054651045",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q
    },
    Function = function(p1) -- Function | line: 30
        -- upvalues: CollectionService (copy)
        local Character = p1.Character
        local _ = game.ReplicatedStorage.GameData.UserStacks

        if swing == 1 then
            swing = 2
        elseif swing == 2 then
            swing = 1
        end

        if runservice:IsServer() ~= true then
            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Stab")):Play()

            return
        end

        Character.Stats.IFrames.Value = 0.8
        Character.Weapon.Transparency = 0
        statusmodule.AddStatusEffectIndicator(p1, "Invulnerable", "rbxassetid://11322093465", 1.2)
        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 22
        Character.Weapon.KnifeEquip:Play()

        for _, descendant in pairs(Character:GetDescendants()) do
            if descendant:IsA("BasePart") then
                if CollectionService:HasTag(descendant, "FrogTransparent") then
                    descendant.Transparency = 0
                elseif descendant.Name ~= "HumanoidRootPart" then
                    descendant:Destroy()
                end
            end
        end

        Character.Stats.Variables.Disguised.Value = false
        task.delay(0.3, function() -- line: 59
            -- upvalues: p1 (copy), Character (copy)
            Character.Weapon.KnifeSwing:Play()

            local v1 = hitboxmodule.createHitbox(p1, Vector3.new(4, 5, 6), CFrame.new((Vector3.new(0, 0, -2))), 15)

            if v1 then
                Character.Weapon.KnifeStab:Play()

                if v1.Parent.Parent == workspace.Players.Zombies then
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value /= 2
                end

                damagemodule.Stun(v1.Parent, 2, 25, p1.Character.HumanoidRootPart.Position, p1)
                datamanager.AwardPointsAndXP(p1, "Trullian", 5, 15, "Stunned the terminator")
            end

            task.wait(0.7)
            Character.Weapon.Transparency = 1
        end)
    end
}
