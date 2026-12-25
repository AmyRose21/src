-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

function Swing() -- line: 12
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
        Icon = "rbxassetid://122539442",
        LayoutOrder = 4,
        Debounce = 0.7,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q
    },
    Function = function(p1) -- Function | line: 35
        local Character = p1.Character

        if runservice:IsServer() ~= true then
            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Kick")):Play()

            return
        end

        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 12
        Character.Stats.Cooldowns:FindFirstChild("CAKESLICE").Value = 1.6
        task.wait(0.166)
        Character.Humanoid.AutoRotate = false

        local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

        BodyVelocity.MaxForce = Vector3.new(10000, 0, 10000)
        BodyVelocity.Velocity = Character.HumanoidRootPart.CFrame.LookVector * 50
        Character.HumanoidRootPart:FindFirstChild("Kick"):Play()

        local v2 = hitboxmodule.createHitbox(p1, Vector3.new(4, 5, 5), CFrame.new((Vector3.new(0, 0, -2))), 20)

        if v2 then
            Character.Stats.Cooldowns:FindFirstChild("CAKESLICE").Value = 0
            datamanager.AwardPointsAndXP(p1, "Partypwny", 5, 15, "Knocked down a User")
            damagemodule.Damage(v2.Parent, 10, p1)
            damagemodule.Stun(v2.Parent, 1, 75, Character.HumanoidRootPart.Position)
        end

        task.wait(0.23)
        BodyVelocity:Destroy()
        Character.Humanoid.AutoRotate = true
    end
}
