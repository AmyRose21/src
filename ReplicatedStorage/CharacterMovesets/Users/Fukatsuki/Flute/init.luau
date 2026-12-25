-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)

local AchievementPopup = require(game.ReplicatedStorage.GameModules.AchievementPopup)

function tableTrans(p1, p2) -- line: 9
    if p2 == "Invis" then
        for _, v1 in pairs(p1) do
            v1.Transparency = 1
        end
    elseif p2 == "Vis" then
        for _, v2 in pairs(p1) do
            v2.Transparency = 0
        end
    end
end

Effects = { "Bike" }

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 5,
        Icon = "rbxassetid://16303058696",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = { { "FluteActive", "Bool", false } }
    },
    Function = function(p3) -- Function | line: 40
        -- upvalues: AchievementPopup (copy)
        local Character = p3.Character
        local UserStacks = game.ReplicatedStorage.GameData.UserStacks
        local _ = Effects[math.random(1, #Effects)]

        if runservice:IsServer() == true then
            if Character.Stats.Variables.FluteActive.Value == false then
                Character.Stats.Variables.FluteActive.Value = true

                local track = Character.Humanoid.Animator:LoadAnimation(script.Hold)
                local track2 = Character.Humanoid.Animator:LoadAnimation(script.Play)

                track:Play()

                local Value = Character.Stats.Variables.NextEffect.Value

                Character.HumanoidRootPart.EffectAttach.EffectSound:Play()
                Character.HumanoidRootPart.EffectAttach.ParticleEmitter:Emit(1)

                local t2 = {}
                local t3 = {}

                for _, descendant in pairs(Character:GetDescendants()) do
                    if descendant:HasTag("FluteVisible") then
                        table.insert(t2, descendant)
                    elseif descendant:HasTag("FluteTransparent") then
                        table.insert(t3, descendant)
                    end
                end

                tableTrans(t3, "Invis")
                tableTrans(t2, "Vis")

                local Highlight = Instance.new("Highlight", Character)

                Highlight.DepthMode = Enum.HighlightDepthMode.Occluded
                Highlight.OutlineTransparency = 1
                Highlight.FillColor = Color3.new(1, 1, 1)
                task.delay(0.05, function() -- line: 81
                    -- upvalues: Highlight (copy)
                    tweenservice:Create(Highlight, TweenInfo.new(0.25), {
                        FillTransparency = 1
                    }):Play()
                    game:GetService("Debris"):AddItem(Highlight, 0.3)
                end)

                local clone = script.EffectGui:Clone()

                clone.Parent = p3.PlayerGui

                local v3 = clone.Frame.Frame:FindFirstChild(Character.Stats.Variables.PreviousEffect.Value)

                if v3 then
                    v3.Visible = false
                end

                repeat
                    task.wait()
                until Character.Stats.Variables.FluteActive.Value == false

                if Character.Stats.Variables.NextEffect.Value == Value then
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 5
                else
                    track2:Play()
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 60 + 2 * (UserStacks:FindFirstChild("Fukatsuki").Value - 1)

                    if #game.Teams.Users:GetPlayers() <= 1 then
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 40
                    end

                    task.wait(1)
                end

                if Character.Stats.Variables.NextEffect.Value == "Lucky cat" and #game.Teams.Users:GetPlayers() == 1 then
                    AchievementPopup.achievement(p3, 119067573433112, "Bronze")
                end

                track2:Stop()
                track:Stop()

                local Highlight2 = Instance.new("Highlight", Character)

                Highlight2.DepthMode = Enum.HighlightDepthMode.Occluded
                Highlight2.OutlineTransparency = 1
                Highlight2.FillColor = Color3.new(1, 1, 1)
                tableTrans(t3, "Vis")
                tableTrans(t2, "Invis")
                task.delay(0.05, function() -- line: 126
                    -- upvalues: Highlight2 (copy)
                    tweenservice:Create(Highlight2, TweenInfo.new(0.25), {
                        FillTransparency = 1
                    }):Play()
                    game:GetService("Debris"):AddItem(Highlight2, 0.3)
                end)
                Character.HumanoidRootPart.EffectAttach.EffectLoss:Play()
            else
                p3.PlayerGui:FindFirstChild("EffectGui"):Destroy()
                Character.Stats.Variables.FluteActive.Value = false
            end
        end
    end
}
