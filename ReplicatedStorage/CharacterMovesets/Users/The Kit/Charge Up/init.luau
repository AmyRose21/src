-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
statusmodule = require(game.ReplicatedStorage.GameModules.StatusEffectIndicators)
fastcast = require(game.ReplicatedStorage.GameModules.FastCastRedux)
uis = game:GetService("UserInputService")

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

swing = 1

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.1,
        Icon = "rbxassetid://140710221632095",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "Charged", "Bool", false },
            { "Charging", "Bool", false }
        }
    },
    Function = function(p1) -- Function | line: 36
        local Character = p1.Character
        local _ = game.ReplicatedStorage.GameData.UserStacks
        local Stats = Character.Stats
        local _ = Stats.Variables.Aiming

        if runservice:IsServer() ~= true then
            Stats.Cooldowns:FindFirstChild(script.Name).Value = 1.1

            return
        end

        if Character.Stats.Variables.Charged.Value ~= false then
            Character.Stats.Variables.Charged.Value = false
            Character.Stats.Cooldowns:FindFirstChild("Charge Up").Value = 3

            return
        end

        if Stats.Cooldowns:FindFirstChild(script.Name).Value <= 0 then
            Stats.Cooldowns:FindFirstChild(script.Name).Value = 1.1
        end

        Stats.Cooldowns:FindFirstChild("Pistol").Value = 1.1
        Character.Stats.Variables.Charging.Value = true

        local v1 = animmodule.LoadAnimation(Character.Humanoid, script.Shoot)

        v1:Play()
        v1:AdjustSpeed(0)
        tweenservice:Create(Character.Weapon.ChargeShot.Mesh, TweenInfo.new(1, Enum.EasingStyle.Linear), {
            Scale = Vector3.new(1, 1, 1)
        }):Play()
        Character.HumanoidRootPart.Charge:Play()
        task.wait(0.9)
        Character.HumanoidRootPart.ChargeLoop:Play()
        task.wait(0.1)
        Character.Stats.Variables.Charged.Value = true
        Character.Stats.Variables.Charging.Value = false

        repeat
            task.wait()

            if Character.Humanoid.Health <= 0 then
                Character.Stats.Variables.Charged.Value = false
            end
        until Character.Stats.Variables.Charged.Value == false

        v1:AdjustSpeed(1)
        Character.HumanoidRootPart.ChargeLoop:Stop()
        Character.Weapon.ChargeShot.Mesh.Scale = Vector3.new(0, 0, 0)
    end
}
