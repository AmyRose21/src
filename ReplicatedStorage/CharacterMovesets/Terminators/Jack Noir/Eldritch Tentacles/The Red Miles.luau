-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
homingcast = require(game.ReplicatedStorage.GameModules.HomingCast)

local v1 = RaycastParams.new()

v1.FilterType = Enum.RaycastFilterType.Exclude
v1.FilterDescendantsInstances = { workspace }

local v2 = homingcast.NewProperties()

v2.MaxDistance = 1500
v2.MaxFlyTime = -1
v2.Prediction = false
v2.MaxAngleToLoseTheTarget = 180
v2.HighPrecision = 0
v2.RaysPerMove = 1
v2.RotationSpeed = 150
v2.RayCastParams = v1
v2.CosmeticBulletFolder = workspace.Hitboxes
v2.CosmeticBulletTemplate = script.Tendril

function GetRandomTarget() -- line: 25
    local t1 = {}

    for _, child in pairs(workspace.Players.Users:GetChildren()) do
        if child.Humanoid.Health > 0 then
            table.insert(t1, child)
        end
    end

    return t1[math.random(1, #t1)].HumanoidRootPart
end

if runservice:IsServer() == true then
end

swing = 1

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1.3,
        Icon = "rbxassetid://90205862",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.E
    },
    Function = function(p1) -- Function | line: 56
        local Character = p1.Character

        if runservice:IsServer() == true then
            FireMiles(Character)
        else
            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Behead")):Play()
        end
    end
}
