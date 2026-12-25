-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
dialogmodule = require(game.ReplicatedStorage.GameModules.ExtraDialogModule)
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
statusmodule = require(game.ReplicatedStorage.GameModules.StatusEffectIndicators)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

function FindNyanAttach(p1) -- line: 16
    local NyanAttach = p1.HumanoidRootPart:FindFirstChild("NyanAttach")

    if NyanAttach ~= nil then
        return NyanAttach
    end

    local Attachment = Instance.new("Attachment", p1.HumanoidRootPart)

    Attachment.Name = "NyanAttach"

    return Attachment
end

function ToggleRadius(p2, p3) -- line: 27
    for _, child in pairs(p3.HumanoidRootPart:GetChildren()) do
        if child:IsA("Beam") and child.Name ~= "HealBeam" then
            child.Enabled = p2
        end
    end
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.1,
        Icon = "rbxassetid://92607354688662",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.E,
        Variables = {
            { "IsNyan", "Bool", true },
            { "TartshareSupport", "Object", nil },
            { "TartshareActive", "Bool", false }
        }
    },
    Function = function(p4) -- Function | line: 58
        local Character = p4.Character
        local v1 = Character:WaitForChild("Stats", 1e999)

        if runservice:IsServer() ~= true then
            coroutine.resume(coroutine.create(function() -- line: 212
                -- upvalues: Character (copy), v1 (copy)
                animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Tartshare")):Play()

                local clone, clone2

                repeat
                    task.wait()
                    clone = nil
                    clone2 = nil
                until v1.Variables.TartshareActive.Value == true

                repeat
                    task.wait()

                    if v1.Variables.TartshareSupport.Value ~= nil then
                        local Value = v1.Variables.TartshareSupport.Value

                        if Value.HumanoidRootPart:FindFirstChild("Transparent1") == nil and Value.HumanoidRootPart:FindFirstChild("Transparent2") == nil then
                            clone = script.Transparent1:Clone()
                            clone.Parent = Value.HumanoidRootPart
                            clone2 = script.Transparent2:Clone()
                            clone2.Parent = Value.HumanoidRootPart
                            clone.Beam.Attachment0 = clone
                            clone.Beam.Attachment1 = clone2
                            clone2.Beam.Attachment0 = clone
                            clone2.Beam.Attachment1 = clone2
                        end
                    else
                        if clone ~= nil then
                            clone:Destroy()
                        end

                        if clone2 ~= nil then
                            clone2:Destroy()
                        end
                    end
                until v1.Variables.TartshareActive.Value == false

                if clone ~= nil then
                    clone:Destroy()
                end

                if clone2 ~= nil then
                    clone2:Destroy()
                end
            end))

            return
        end

        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 28
        Character.Tart.Transparency = 0
        task.delay(0.45, function() -- line: 68
            -- upvalues: p4 (copy), Character (copy), v1 (copy)
            Character.Tart.Transparency = 1
            Character.Head.Chomp:Play()
            Character.HumanoidRootPart.Boost:Play()
            Character.Humanoid.WalkSpeed += 1

            if #game.Teams.Users:GetPlayers() > 1 then
                for _, child in pairs(Character.HumanoidRootPart:GetChildren()) do
                    if child:IsA("Beam") then
                        tweenservice:Create(child, TweenInfo.new(0.3), {
                            Width0 = 1,
                            Width1 = 1
                        }):Play()
                    end
                end
            end

            local t1 = {}
            local clone = script.HealBeam:Clone()

            if #game.Teams.Users:GetPlayers() > 1 then
                clone.Parent = Character.HumanoidRootPart
                v1.Variables.TartshareActive.Value = true
                task.wait()

                local n1 = 0
                local n2 = 0
                local v2 = false
                local v3 = false

                while true do
                    if v1.Variables.TartshareSupport.Value ~= nil then
                        if v1.Variables.TartshareSupport.Value ~= nil then
                            local Value = v1.Variables.TartshareSupport.Value

                            if (Value.HumanoidRootPart.Position - Character.HumanoidRootPart.Position).Magnitude <= 20 then
                                local NyanBoost = Character:FindFirstChild("NyanBoost")
                                local NyanBoost2 = Value:FindFirstChild("NyanBoost")

                                task.wait()

                                if NyanBoost and NyanBoost:FindFirstChild("Timer") then
                                    NyanBoost.Timer.Value = 0.5
                                else
                                    local clone = script.NyanBoost:Clone()

                                    clone.Parent = Character
                                    clone.Enabled = true
                                end

                                if not (NyanBoost2 and NyanBoost2:FindFirstChild("Timer")) then
                                    local clone = script.NyanBoost:Clone()

                                    clone.Parent = Value
                                    clone.Enabled = true
                                else
                                    NyanBoost2.Timer.Value = 0.5
                                end

                                if v2 == false then
                                    n2 += 0.125
                                end

                                if n2 >= 2 then
                                    n2 = 0
                                    datamanager.AwardPointsAndXP(p4, "Nyan", 2, 7.5, "Maintained Tartshare boost")
                                end
                            else
                                clone.Attachment0 = nil
                                v1.Variables.TartshareSupport.Value = nil
                                ToggleRadius(true, Character)
                            end
                        end
                    else
                        local v4 = hitboxmodule.createRadius(Character.HumanoidRootPart.Position, 15, workspace.Players.Users, "Players", { Character })

                        if #v4 >= 1 then
                            for _, v6 in v4 do
                                if v1.Variables.TartshareSupport.Value == nil and v6:FindFirstChild("NyanBoost") == nil then
                                    if v3 == false then
                                        v3 = true
                                        datamanager.AwardPointsAndXP(p4, "Nyan", 8, 15, "Boosted with Tartshare")
                                    end

                                    print("tartshare bp1")
                                    statusmodule.AddStatusEffectIndicator(game.Players:GetPlayerFromCharacter(v6), "Tartshare", "rbxassetid://10575043381", nil)
                                    print("tartshare bp2")
                                    v1.Variables.TartshareSupport.Value = v6
                                    clone.Attachment0 = FindNyanAttach(v6)
                                    clone.Attachment1 = FindNyanAttach(Character)

                                    if Character:FindFirstChild("NyanBoost") == nil then
                                        local clone = script.NyanBoost:Clone()

                                        clone.Parent = Character
                                        clone.Enabled = true
                                    end

                                    if v6:FindFirstChild("NyanBoost") == nil then
                                        local clone = script.NyanBoost:Clone()

                                        clone.Parent = v6
                                        clone.Enabled = true
                                    end

                                    ToggleRadius(false, Character)

                                    if v6:FindFirstChild("TartHeals") == nil then
                                        local NumberValue = Instance.new("NumberValue", v6)

                                        NumberValue.Name = "TartHeals"
                                        table.insert(t1, NumberValue)
                                    end
                                end
                            end
                        end
                    end

                    task.wait(0.125)
                    n1 += 0.125

                    if n1 >= 10 or Character.Humanoid.Health <= 0 then
                        break
                    end

                    v2 = false
                end
            else
                local clone = script.NyanBoost:Clone()

                clone.Parent = Character
                clone.Enabled = true

                if Character:FindFirstChild("NyanBoost") then
                    Character.NyanBoost.Timer.Value = 5
                end

                print(p4)
                statusmodule.AddStatusEffectIndicator(p4, "Tartboost", "rbxassetid://10575043381", 5)
                task.wait(5)
            end

            clone:Destroy()
            v1.Variables.TartshareActive.Value = false

            for _, v7 in pairs(t1) do
                game:GetService("Debris"):AddItem(v7, 5)
            end

            Character.HumanoidRootPart.BoostEnd:Play()
            Character.Humanoid.WalkSpeed -= 1

            for _, child in pairs(Character.HumanoidRootPart:GetChildren()) do
                if child:IsA("Beam") then
                    tweenservice:Create(child, TweenInfo.new(0.25), {
                        Width0 = 0,
                        Width1 = 0
                    }):Play()
                end
            end
        end)
        task.wait()
    end
}
