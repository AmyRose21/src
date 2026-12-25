-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
indicatormodule = require(game.ReplicatedStorage.GameModules.IndicatorModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)

function changeTransparency(p1, p2) -- line: 8
    for _, descendant in pairs(p1:GetDescendants()) do
        if descendant:IsA("BasePart") then
            if descendant.Name ~= "HumanoidRootPart" and descendant.Name ~= "HeadAttach" and descendant.Name ~= "HRPAttach" and descendant.Name ~= "Hurtbox" and not descendant:HasTag("IgnoreTransparency") then
                if not descendant:GetAttribute("OrigTransparency") then
                    descendant:SetAttribute("OrigTransparency", descendant.Transparency)
                end

                if p2 == 0 then
                    descendant.Transparency = descendant:GetAttribute("OrigTransparency")
                else
                    descendant.Transparency = p2
                end

                if descendant.Name == "Head" and descendant:FindFirstChild("Face") then
                    descendant:FindFirstChild("Face").Transparency = p2
                end
            end
        elseif (descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail")) and descendant.Name ~= "smoke" and descendant.Name ~= "smoke2" and not descendant:HasTag("IgnoreParticle") then
            if p2 > 0 then
                descendant.Enabled = false
            elseif p2 <= 0 then
                descendant.Enabled = true
            end
        end
    end
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 2,
        Icon = "rbxassetid://7035631382",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.R,
        Variables = { { "InSpectator", "Bool", false } }
    },
    Function = function(p3) -- Function | line: 50
        local Character = p3.Character

        if not not Character:FindFirstChild("DemonForm") == false then
            if Character.Stats.Variables.Grabbing.Value == false then
                if runservice:IsServer() == true then
                    game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("Afterimage", {
                        Count = 1,
                        Interval = 0.2,
                        FadeTime = 0.5,
                        Transparency = 0,
                        Model = Character,
                        ColorData = { Color3.fromRGB(255, 255, 255) }
                    })

                    if Character.Stats.Variables.InSpectator.Value == false then
                        Character.HumanoidRootPart.Spectate:Play()
                        Character.Humanoid.WalkSpeed += 30
                        Character.HumanoidRootPart.PointLight.Enabled = false
                        changeTransparency(Character, 0.99)
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 2
                        task.wait()
                        Character.Stats.Variables.InSpectator.Value = true

                        local t1 = {}

                        for _, child in pairs(workspace.GameObjects:GetChildren()) do
                            if child.Name == "Totem" then
                                table.insert(t1, child)
                            end
                        end

                        local v1 = false
                        local v2 = true

                        task.delay(1, function() -- line: 84
                            -- upvalues: v2 (ref)
                            v2 = false
                        end)

                        local n1 = 0

                        for _, v3 in pairs(t1) do
                            local clone = script.TotemTele:Clone()

                            clone.Parent = p3.PlayerGui
                            clone.Adornee = v3.CorePart
                            task.delay(1, function() -- line: 96
                                -- upvalues: clone (copy)
                                clone.ImageButton.BackgroundColor3 = Color3.fromRGB(130, 130, 130)
                                clone.ImageButton.ImageColor3 = Color3.fromRGB(255, 255, 255)
                            end)
                            clone.ImageButton.MouseButton1Click:Connect(function() -- line: 102
                                -- upvalues: Character (copy), v1 (ref), v2 (ref), v3 (copy)
                                if v1 ~= false or v2 ~= false then
                                    return
                                end

                                v1 = true
                                v2 = true

                                local v4 = animmodule.LoadAnimation(Character.Humanoid, script.Teleport)

                                Character:MoveTo(v3.CorePart.Position)
                                Character.Stats.Variables.InSpectator.Value = false
                                v4:Play()

                                local BodyPosition = Instance.new("BodyPosition", Character.HumanoidRootPart)

                                BodyPosition.MaxForce = Vector3.new(5E+05, 0, 5E+05)
                                BodyPosition.Position = v3.CorePart.Position
                                game:GetService("Debris"):AddItem(BodyPosition, 1)
                                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 15

                                local t2 = {
                                    startPos = Character.HumanoidRootPart.Position + Vector3.new(0, 1000, 0),
                                    endPos = Character.HumanoidRootPart.Position
                                }

                                if Character:FindFirstChild("AlarmBind", true) then
                                    Character:FindFirstChild("AlarmBind", true):Fire()
                                end

                                game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("MinecraftLightning", t2)
                            end)
                        end

                        repeat
                            task.wait(0.1)
                            n1 += 0.1

                            if n1 >= 10 then
                                Character.Stats.Variables.InSpectator.Value = false
                            end
                        until Character.Stats.Variables.InSpectator.Value == false

                        for _, child in pairs(p3.PlayerGui:GetChildren()) do
                            if child.Name == "TotemTele" then
                                child:Destroy()
                            end
                        end

                        Character.HumanoidRootPart.Spectate:Play()
                        Character.Humanoid.WalkSpeed -= 30
                        changeTransparency(Character, 0)
                        Character.HumanoidRootPart.PointLight.Enabled = true

                        if Character.Stats.Cooldowns:FindFirstChild(script.Name).Value <= 0 then
                            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 15
                        end

                        for _, child in pairs(Character.Stats.Cooldowns:GetChildren()) do
                            if child.Value < 2 then
                                child.Value = 2
                            end
                        end
                    else
                        Character.Stats.Variables.InSpectator.Value = false
                    end
                elseif Character.Stats.Variables.InSpectator.Value == false then
                    local clone = script.SpectateAtmosphere:Clone()

                    clone.Density = 0
                    clone.Parent = game.Lighting

                    local BodyPosition = Instance.new("BodyPosition", Character.HumanoidRootPart)

                    BodyPosition.Position = Character.HumanoidRootPart.Position
                    BodyPosition.MaxForce = Vector3.new(5E+05, 0, 5E+05)
                    game:GetService("Debris"):AddItem(BodyPosition, 1)
                    tweenservice:Create(clone, TweenInfo.new(1), {
                        Density = 0.8,
                        Haze = 5
                    }):Play()

                    for _, child in pairs(workspace.Players.Users:GetChildren()) do
                        local v5 = indicatormodule.Indicate(child, Color3.fromRGB(255, 255, 255))

                        coroutine.resume(coroutine.create(function() -- line: 171
                            -- upvalues: child (copy), v5 (copy)
                            for _ = 1, 20 do
                                task.wait(0.1)

                                if child:FindFirstChild("Stats") and child.Stats.Variables:FindFirstChild("Smokescreen") ~= nil and child.Stats.Variables.Smokescreen.Value == true then
                                    indicatormodule.Destroy(v5)
                                end
                            end

                            indicatormodule.Destroy(v5)
                        end))
                    end

                    local Highlight = Instance.new("Highlight", Character)

                    Highlight.FillTransparency = 0.6
                    Highlight.OutlineTransparency = 0
                    Highlight.OutlineColor = Color3.new(1, 1, 1)
                    Highlight.FillColor = Color3.new(1, 1, 1)
                    Highlight.Name = "SpectatorHighlight"

                    local t3 = {}

                    for _, child in pairs(workspace.GameObjects:GetChildren()) do
                        if child.Name == "Totem" then
                            table.insert(t3, child)
                        end
                    end

                    for _, v6 in pairs(t3) do
                        local Highlight = Instance.new("Highlight", v6)

                        Highlight.FillTransparency = 1
                        Highlight.OutlineTransparency = 0
                        Highlight.OutlineColor = Color3.new(1, 1, 1)
                        Highlight.FillColor = Color3.new(1, 1, 1)
                        Highlight.Name = "TotemHighlight"
                    end

                    task.delay(1, function() -- line: 205
                        -- upvalues: Character (copy), clone (copy), Highlight (copy), t3 (copy)
                        repeat
                            task.wait()
                        until Character.Stats.Variables.InSpectator.Value == false

                        for _, v7 in pairs(t3) do
                            v7:FindFirstChild("TotemHighlight"):Destroy()
                        end

                        Highlight:Destroy()
                        tweenservice:Create(clone, TweenInfo.new(1), {
                            Density = 0,
                            Haze = 0
                        }):Play()
                        game:GetService("Debris"):AddItem(clone, 2)
                    end)
                end
            end
        elseif runservice:IsServer() == true then
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 15
        else
            for _, child in pairs(workspace.Players.Users:GetChildren()) do
                local v8 = indicatormodule.Indicate(child, Color3.fromRGB(255, 255, 255))

                coroutine.resume(coroutine.create(function() -- line: 224
                    -- upvalues: child (copy), v8 (copy)
                    for _ = 1, 50 do
                        task.wait(0.1)

                        if child:FindFirstChild("Stats") and child.Stats.Variables:FindFirstChild("Smokescreen") ~= nil and child.Stats.Variables.Smokescreen.Value == true then
                            indicatormodule.Destroy(v8)
                        end
                    end

                    indicatormodule.Destroy(v8)
                end))
            end
        end
    end
}
