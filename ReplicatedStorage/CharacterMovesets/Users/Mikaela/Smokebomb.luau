-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
indicatormodule = require(game.ReplicatedStorage.GameModules.IndicatorModule)
fuelmodule = require(game.ReplicatedStorage.GameModules.FuelModule)
AvoidTransparency = { "Face", "HumanoidRootPart", "FuelAttach", "Weapon", "Hurtbox", "Soda" }

function changeTransparency(p1, p2, p3) -- line: 16
    for _, descendant in pairs(p1:GetDescendants()) do
        if not descendant:IsA("BasePart") or descendant.Name == "Fuel" then
            if descendant:IsA("RopeConstraint") then
                if p2 > 0 then
                    descendant.Visible = false
                elseif p2 <= 0 then
                    descendant.Visible = true
                end
            end
        elseif p3 == nil or not table.find(p3, descendant.Name) then
            descendant.Transparency = p2
        end
    end
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 2,
        Icon = "rbxassetid://84767479144305",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.R,
        Variables = { { "Smokescreen", "Bool", false } }
    },
    Function = function(p4) -- Function | line: 51
        local Character = p4.Character

        if runservice:IsServer() == true then
            if Character.Stats.Variables.Smokescreen.Value == false and Character.Stats.Variables.Sniping.Value == false then
                remotes.LocalVisualClear:FireAllClients("Bleed", Character)
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 34
                game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("Afterimage", {
                    Count = 1,
                    Interval = 0.2,
                    FadeTime = 0.5,
                    Transparency = 0,
                    Model = Character,
                    ColorData = { Color3.fromRGB(255, 255, 255) }
                })
                changeTransparency(Character, 0.99, AvoidTransparency)
                Character.Face.Face.Transparency = 1
                Character.Humanoid.WalkSpeed -= 9
                Character.Head.UsernameLabel.TextLabel.TextTransparency = 1

                local Part = Instance.new("Part", workspace.LocalObjects)

                Part.Anchored = true
                Part.CanCollide = false
                Part.Size = Vector3.new(0.1, 0.1, 0.1)
                Part.Position = Character.HumanoidRootPart.Position + Character.HumanoidRootPart.Velocity / 6
                Part.Transparency = 1

                local clone = script.SmokeParticle:Clone()

                clone.Parent = Part
                clone.Enabled = true

                local clone2 = script.Sound:Clone()

                clone2.Parent = Part
                clone2:Play()
                game:GetService("Debris"):AddItem(Part, 15)
                task.delay(3, function() -- line: 80
                    -- upvalues: clone (copy)
                    clone.Enabled = false
                end)

                if Character.Stats.Carry.Value ~= nil then
                    fuelmodule.Drop(p4)
                end

                Character.Stats.Variables.Smokescreen.Value = true
                task.wait(3)
                Character.Head.UsernameLabel.TextLabel.TextTransparency = 0
                changeTransparency(Character, 0, AvoidTransparency)
                Character.Face.Face.Transparency = 0
                Character.Stats.Variables.Smokescreen.Value = false
                Character.Humanoid.WalkSpeed += 9
            end
        elseif Character.Stats.Variables.Smokescreen.Value == false and Character.Stats.Variables.Sniping.Value == false then
            coroutine.resume(coroutine.create(function() -- line: 99
                -- upvalues: Character (copy)
                local Highlight = Instance.new("Highlight", Character)

                Highlight.FillTransparency = 0.6
                Highlight.OutlineTransparency = 0
                Highlight.OutlineColor = Color3.new(1, 1, 1)
                Highlight.FillColor = Color3.new(1, 1, 1)
                Highlight.Name = "SpectatorHighlight"
                task.wait(3)
                Character:FindFirstChild("SpectatorHighlight"):Destroy()
            end))
        end
    end
}
