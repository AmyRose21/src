-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
indicatormodule = require(game.ReplicatedStorage.GameModules.IndicatorModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)

function Sonar(p1, p2) -- line: 8
    local Sonar = workspace:FindFirstChild("Sonar")

    if Sonar == nil then
        Sonar = Instance.new("Model", workspace)
        Sonar.Name = "Sonar"
    end

    local Part = Instance.new("Part", Sonar)

    Part.Shape = Enum.PartType.Ball
    Part.Anchored = true
    Part.CanCollide = false
    Part.CanQuery = false
    Part.Material = Enum.Material.ForceField
    Part.CastShadow = false
    Part.Color = Color3.new(0, 1, 0)
    Part.Size = Vector3.new(0.1, 0.1, 0.1)
    Part.Position = p1

    local v1 = Vector3.new(p2, p2, p2)

    tweenservice:Create(Part, TweenInfo.new(2, Enum.EasingStyle.Linear), {
        Transparency = 1,
        Size = v1
    }):Play()
    game:GetService("Debris"):AddItem(Part, 2.1)
    game:GetService("Debris"):AddItem(Sonar, 2.2)
    coroutine.resume(coroutine.create(function() -- line: 32
        -- upvalues: p1 (copy), p2 (copy)
        for i = 1, 10 do
            for _, v2 in (hitboxmodule.createRadius(p1, p2 / 10 * i, workspace.Players.Users, "Players")) do
                if v2:FindFirstChild("Sonarflag") == nil then
                    local v3 = indicatormodule.Indicate(v2, Color3.new(0, 1, 0))
                    local BoolValue = Instance.new("BoolValue", v2)

                    BoolValue.Name = "Sonarflag"

                    local clone = script.Beep:Clone()

                    clone.Parent = v2.HumanoidRootPart
                    clone:Play()
                    game:GetService("Debris"):AddItem(clone, clone.TimeLength)
                    task.delay(10, function() -- line: 44
                        -- upvalues: v3 (copy), BoolValue (copy)
                        BoolValue:Destroy()
                        indicatormodule.Destroy(v3)
                    end)
                end
            end

            task.wait(0.2)
        end
    end))
end

swing = 1

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1.3,
        Icon = "rbxassetid://85659507962365",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.R,
        Variables = { { "Sonar", "Bool", false } }
    },
    Function = function(p3) -- Function | line: 74
        local Character = p3.Character

        if runservice:IsServer() == true then
            Character.HumanoidRootPart.Sonar:Play()
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 15

            if Character.Stats.Variables.DetonateMode.Value == false then
                Character.Stats.Sprinting.Value = false
                Character.Stats.Variables.Sonar.Value = true
                task.wait()
                Character.Stats.Sprinting.CanSprintToggle.Value = false
                task.wait(2)
                Character.Stats.Variables.Sonar.Value = false
                Character.Stats.Sprinting.Value = true
                Character.Stats.Sprinting.CanSprintToggle.Value = true
            end
        else
            Sonar(Character.HumanoidRootPart.Position, 160)

            for _, child in pairs(workspace.GameObjects:GetChildren()) do
                if child.Name == "Mine" then
                    Sonar(child.Position, 120)
                end
            end
        end
    end
}
