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

function findClosestProp(p1) -- line: 14
    local n1 = 10
    local child

    for _, child2 in pairs(workspace.CurrentMap:FindFirstChild("Props", true):GetChildren()) do
        if child2:IsA("BasePart") and (child2.Position - p1.HumanoidRootPart.Position).Magnitude <= n1 then
            child = child2
            n1 = (child2.Position - p1.HumanoidRootPart.Position).Magnitude
        end
    end

    return child
end

return {
    Stats = {
        Mouse1 = true,
        Cooldown = 1,
        Icon = "rbxassetid://93128054651045",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.F,
        Variables = { { "Disguised", "Bool", false } }
    },
    Function = function(p2) -- Function | line: 44
        -- upvalues: CollectionService (copy)
        local Character = p2.Character
        local _ = game.ReplicatedStorage.GameData.UserStacks
        local v1 = runservice:IsServer() == true
        local v2 = if v1 then findClosestProp(Character) else nil

        if not v1 or not v2 then
            return
        end

        Character.HumanoidRootPart.DisguiseSound:Play()

        for _, descendant in pairs(Character:GetDescendants()) do
            if descendant:IsA("BasePart") then
                if CollectionService:HasTag(descendant, "FrogTransparent") then
                    descendant.Transparency = 1
                elseif descendant.Name ~= "HumanoidRootPart" and descendant.Name ~= "Hurtbox" then
                    descendant:Destroy()
                end
            end
        end

        Character.Stats.Variables.Disguised.Value = true

        local clone = v2:Clone()

        clone.Parent = Character
        clone:PivotTo(Character.HumanoidRootPart.CFrame)
        clone:ClearAllChildren()

        local Weld = Instance.new("Weld", clone)

        Weld.Part0 = Character.HumanoidRootPart
        Weld.Part1 = clone

        local WeldC0 = v2:FindFirstChild("WeldC0")

        if WeldC0 then
            Weld.C0 = WeldC0.Value
        end

        local WeldC1 = v2:FindFirstChild("WeldC1")

        if WeldC1 then
            Weld.C1 = WeldC1.Value
        end

        Weld.C0 *= CFrame.new(0, -0.4, 0)
        clone.Massless = true
        clone.CanCollide = false
    end
}
