-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
CS = game:GetService("CollectionService")

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

UnusedEffects = {}
Effects = { "Statue", "Lucky cat", "Bunny", "Frog", "Bike", "Knife" }
EffectsPool = {}
AvoidTransparency = {
    "Bunny",
    "Frog",
    "Cat",
    "Knife",
    "Bike",
    "CatFace",
    "Face",
    "Flute",
    "Coin",
    "BackWheel",
    "FrontWheel",
    "FluteHoles",
    "HumanoidRootPart",
    "FuelAttach",
    "Hurtbox"
}
CatAffected = {}

function ChangeTransparency(p1, p2, p3) -- line: 47
    for _, descendant in pairs(p1:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Name ~= "Fuel" and (p3 == nil or not table.find(p3, descendant.Name) and not CS:HasTag(descendant, "NoTransparency")) then
            descendant.Transparency = p2
        end
    end
end

function tableTrans(p4, p5) -- line: 62
    if p5 == "Invis" then
        for _, v1 in pairs(p4) do
            v1.Transparency = 1
        end
    elseif p5 == "Vis" then
        for _, v2 in pairs(p4) do
            v2.Transparency = 0
        end
    end
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 5,
        Icon = "rbxassetid://107431654590315",
        Name = script.Name,
        Keybind = Enum.KeyCode.E,
        Variables = {
            { "NextEffect", "String", "" },
            { "PreviousEffect", "String", "" },
            { "IsStatue", "Bool", false }
        }
    },
    Function = function(p6) -- Function | line: 91
        local Character = p6.Character

        if runservice:IsServer() == true then
            if Character.Stats.Variables.NextEffect.Value == "" then
                table.clear(EffectsPool)

                for _, v3 in pairs(Effects) do
                    if v3 ~= Character.Stats.Variables.PreviousEffect.Value then
                        table.insert(EffectsPool, v3)
                    end
                end

                print(EffectsPool)

                local v4 = EffectsPool[math.random(1, #EffectsPool)]

                Character.Stats.Variables.NextEffect.Value = v4
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 2
                game.ReplicatedStorage.Remotes.DreamerEffectDisplay:FireClient(p6, v4)
            else
                Character.Stats.Variables.PreviousEffect.Value = Character.Stats.Variables.NextEffect.Value

                local Value = Character.Stats.Variables.NextEffect.Value

                game.ReplicatedStorage.Remotes.DreamerEffectDisplay:FireClient(p6, "")

                local track = if script:FindFirstChild(Value) and script:FindFirstChild(Value):FindFirstChild("Animation") then Character.Humanoid.Animator:LoadAnimation(script:FindFirstChild(Value).Animation) else nil

                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 14
                Character.Stats.Variables.NextEffect.Value = ""

                if Character:FindFirstChild("Statue") ~= nil then
                    Character.Stats.Variables.IsStatue.Value = false
                else
                    Character.HumanoidRootPart.EffectAttach.EffectSound:Play()
                    Character.HumanoidRootPart.EffectAttach.ParticleEmitter:Emit(1)

                    local Highlight = Instance.new("Highlight", Character)

                    Highlight.DepthMode = Enum.HighlightDepthMode.Occluded
                    Highlight.OutlineTransparency = 1
                    Highlight.FillColor = Color3.new(1, 1, 1)
                    task.delay(0.05, function() -- line: 132
                        -- upvalues: Highlight (copy)
                        tweenservice:Create(Highlight, TweenInfo.new(0.25), {
                            FillTransparency = 1
                        }):Play()
                        game:GetService("Debris"):AddItem(Highlight, 0.3)
                    end)

                    if Value == "Knife" then
                        local t1 = {}
                        local t2 = {}

                        for _, descendant in pairs(Character:GetDescendants()) do
                            if descendant:HasTag("KnifeVisible") then
                                table.insert(t1, descendant)
                            elseif descendant:HasTag("KnifeTransparent") then
                                table.insert(t2, descendant)
                            end
                        end

                        tableTrans(t2, "Invis")
                        tableTrans(t1, "Vis")
                        track:Play()
                        Character.Humanoid.WalkSpeed += 10
                        task.delay(0.3, function() -- line: 156
                            -- upvalues: p6 (copy), Character (copy)
                            Character.Humanoid.WalkSpeed -= 10

                            local v5 = hitboxmodule.createHitbox(p6, Vector3.new(5, 4, 5.5), CFrame.new((Vector3.new(0, 0, -2))), 15)

                            if not v5 then
                                return
                            end

                            datamanager.AwardPointsAndXP(p6, "Fukatsuki", 5, 15, "Stunned terminator with Knife")
                            damagemodule.Stun(v5.Parent, 1.5, 25, p6.Character.HumanoidRootPart.Position, p6)

                            if v5.Parent.Parent == workspace.Players.Zombies then
                                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value /= 2
                            end
                        end)
                        task.wait(3)
                        tableTrans(t2, "Vis")
                        tableTrans(t1, "Invis")
                    elseif Value == "Bike" then
                        local t3 = {}
                        local t4 = {}

                        for _, descendant in pairs(Character:GetDescendants()) do
                            if descendant:HasTag("BikeVisible") then
                                table.insert(t3, descendant)
                            elseif descendant:HasTag("BikeTransparent") then
                                table.insert(t4, descendant)
                            end
                        end

                        tableTrans(t4, "Invis")
                        tableTrans(t3, "Vis")
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value += 8
                        track:Play()
                        Character.Bike.Poof:Emit(20)
                        Character.Humanoid.WalkSpeed += 9
                        task.wait(8)
                        Character.Humanoid.WalkSpeed -= 9
                        tableTrans(t4, "Vis")
                        tableTrans(t3, "Invis")
                    elseif Value == "Statue" then
                        Character.Stats.Variables.NextEffect.Value = "Statue"
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 2
                        Character.Humanoid.AutoRotate = false
                        task.wait()
                        Character.Face.Face.Transparency = 1
                        ChangeTransparency(Character, 1)

                        local clone = if Character:FindFirstChild("StatueModel") == nil then game.ServerStorage.CharacterFolders.Users.Fukatsuki.Statue:Clone() else Character.StatueModel.Value:Clone()

                        clone.Parent = Character
                        clone:SetPrimaryPartCFrame(Character.HumanoidRootPart.CFrame)

                        local Attachment = Instance.new("Attachment", Character.HumanoidRootPart)
                        local LinearVelocity = Instance.new("LinearVelocity", Character.HumanoidRootPart)

                        LinearVelocity.Attachment0 = Attachment
                        LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                        LinearVelocity.MaxAxesForce = Vector3.new(5E+05, 0, 5E+05)
                        LinearVelocity.VectorVelocity = Vector3.new(0, 0, 0)

                        local Weld = Instance.new("Weld", Character.HumanoidRootPart)

                        Weld.Part0 = Character.HumanoidRootPart
                        Weld.Part1 = clone.Base

                        for _, descendant in pairs(clone:GetDescendants()) do
                            if descendant:IsA("BasePart") then
                                descendant.CanCollide = false
                                descendant.CanQuery = false
                                descendant.Massless = true
                            end
                        end

                        Character.Stats.Variables.IsStatue.Value = true

                        local Health = Character.Humanoid.Health

                        if #game.Teams.Users:GetPlayers() == 1 then
                            Character.Humanoid:SetAttribute("DamageMult", 0)

                            local BindableEvent = Instance.new("BindableEvent", Character.Humanoid)

                            BindableEvent.Name = "HitEvent"

                            local connection

                            connection = BindableEvent.Event:Connect(function() -- line: 278
                                -- upvalues: Character (copy), connection (ref)
                                Character.Stats.Variables.IsStatue.Value = false
                                connection:Disconnect()
                            end)

                            repeat
                                task.wait()
                            until Character.Stats.Variables.IsStatue.Value == false or Character.Humanoid.Health < Health or Character.Stats.StunTime.Value > 0

                            BindableEvent:Destroy()
                            Character.Humanoid:SetAttribute("DamageMult", 1)
                        else
                            local n1 = 0
                            local v6 = false

                            while true do
                                for _, v7 in (hitboxmodule.createRadius(Character.HumanoidRootPart.Position, 10, workspace.Players.Users, "Players", { Character })) do
                                    if v7:FindFirstChild("StatueBoost") ~= nil then
                                        v7.StatueBoost.Timer.Value = 1

                                        if v7.Humanoid.Health < 75 and v6 == false then
                                            n1 += 0.1
                                            v6 = true
                                        end

                                        if n1 >= 5 then
                                            n1 = 0
                                            datamanager.AwardPointsAndXP(p6, "Fukatsuki", 6, 10, "Maintained Statue regeneration for 5s")
                                        end
                                    elseif v7.Stats.Variables:FindFirstChild("NextEffect") == nil then
                                        local clone = script.StatueBoost:Clone()

                                        clone.Parent = v7
                                        clone.Enabled = true
                                        clone.Timer.Value = 1
                                    end
                                end

                                task.wait(0.1)

                                if Character.Stats.Variables.IsStatue.Value == false or Character.Humanoid.Health < Health or Character.Stats.StunTime.Value > 0 then
                                    break
                                end

                                v6 = false
                            end
                        end

                        Character.Stats.Variables.NextEffect.Value = ""
                        ChangeTransparency(Character, 0, AvoidTransparency)
                        Character.Face.Face.Transparency = 0
                        clone:Destroy()
                        Character.Humanoid.AutoRotate = true
                        LinearVelocity:Destroy()
                        Attachment:Destroy()
                    elseif Value == "Frog" then
                        local t5 = {}
                        local t6 = {}

                        for _, descendant in pairs(Character:GetDescendants()) do
                            if descendant:HasTag("FrogVisible") then
                                table.insert(t5, descendant)
                            elseif descendant:HasTag("FrogTransparent") then
                                table.insert(t6, descendant)
                            end
                        end

                        tableTrans(t6, "Invis")
                        tableTrans(t5, "Vis")
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value += 10
                        Character.HumanoidRootPart.ParticleAttach.FrogParticle.Enabled = true
                        Character.HumanoidRootPart.ParticleAttach.FrogParticle2.Enabled = true
                        Character.HumanoidRootPart.ParticleAttach.Pulse.Color = Character.HumanoidRootPart.ParticleAttach.FrogParticle.Color
                        Character.HumanoidRootPart.ParticleAttach.Pulse.Enabled = true
                        Character.Humanoid.WalkSpeed += 3

                        if #game.Teams.Users:GetPlayers() == 1 then
                            local clone = script.FrogBoost:Clone()

                            clone.Parent = Character
                            clone.Enabled = true
                            clone.Timer.Value = 10

                            local n2 = 10

                            repeat
                                task.wait(0.1)
                                n2 -= 0.1
                            until n2 <= 0
                        else
                            local n3 = 10

                            repeat
                                for _, v8 in (hitboxmodule.createRadius(Character.HumanoidRootPart.Position, 10, workspace.Players.Users, "Players", { Character })) do
                                    if v8:FindFirstChild("FrogBoost") == nil then
                                        datamanager.AwardPointsAndXP(p6, "Fukatsuki", 6, 15, "Boosted User with Frog")
                                        Character.HumanoidRootPart.Boost:Play()

                                        local clone = script.FrogBoost:Clone()

                                        clone.Parent = v8
                                        clone.Enabled = true

                                        local v9 = if n3 >= 5 then 10 else 5 + n3

                                        if Character:FindFirstChild("FrogBoost") == nil then
                                            local clone = script.FrogBoost:Clone()

                                            clone.Parent = Character
                                            clone.Enabled = true
                                            clone.Timer.Value = n3
                                        end

                                        clone.Timer.Value = v9
                                    end
                                end

                                task.wait(0.1)
                                n3 -= 0.1
                            until n3 <= 0
                        end

                        Character.Humanoid.WalkSpeed -= 3
                        Character.HumanoidRootPart.ParticleAttach.FrogParticle.Enabled = false
                        Character.HumanoidRootPart.ParticleAttach.FrogParticle2.Enabled = false
                        Character.HumanoidRootPart.ParticleAttach.Pulse.Enabled = false
                        tableTrans(t6, "Vis")
                        tableTrans(t5, "Invis")
                    elseif Value == "Bunny" then
                        local t7 = {}
                        local t8 = {}

                        for _, descendant in pairs(Character:GetDescendants()) do
                            if descendant:HasTag("BunnyVisible") then
                                table.insert(t7, descendant)
                            elseif descendant:HasTag("BunnyTransparent") then
                                table.insert(t8, descendant)
                            end
                        end

                        tableTrans(t8, "Invis")
                        tableTrans(t7, "Vis")
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value += 10
                        Character.HumanoidRootPart.ParticleAttach.BunnyParticle.Enabled = true
                        Character.HumanoidRootPart.ParticleAttach.Pulse.Color = Character.HumanoidRootPart.ParticleAttach.BunnyParticle.Color
                        Character.HumanoidRootPart.ParticleAttach.Pulse.Enabled = true
                        Character.Humanoid.WalkSpeed += 2

                        if #game.Teams.Users:GetPlayers() == 1 then
                            local clone = script.BunnyBoost:Clone()

                            clone.Parent = Character
                            clone.Enabled = true
                            clone.Timer.Value = 10

                            local n4 = 10

                            repeat
                                task.wait(0.1)
                                n4 -= 0.1
                            until n4 <= 0
                        else
                            local n5 = 10

                            repeat
                                for _, v10 in (hitboxmodule.createRadius(Character.HumanoidRootPart.Position, 10, workspace.Players.Users, "Players", { Character })) do
                                    if v10:FindFirstChild("BunnyBoost") == nil then
                                        datamanager.AwardPointsAndXP(p6, "Fukatsuki", 6, 15, "Boosted User with Bunny")
                                        Character.HumanoidRootPart.Boost:Play()

                                        local clone = script.BunnyBoost:Clone()

                                        clone.Parent = v10
                                        clone.Enabled = true

                                        local v11 = if n5 >= 5 then 10 else 5 + n5

                                        if Character:FindFirstChild("BunnyBoost") == nil then
                                            local clone = script.BunnyBoost:Clone()

                                            clone.Parent = Character
                                            clone.Enabled = true
                                            clone.Timer.Value = n5
                                        end

                                        clone.Timer.Value = v11
                                    end
                                end

                                task.wait(0.1)
                                n5 -= 0.1
                            until n5 <= 0
                        end

                        Character.Humanoid.WalkSpeed -= 2
                        Character.HumanoidRootPart.ParticleAttach.BunnyParticle.Enabled = false
                        Character.HumanoidRootPart.ParticleAttach.Pulse.Enabled = false
                        tableTrans(t8, "Vis")
                        tableTrans(t7, "Invis")
                    elseif Value == "Lucky cat" then
                        local t9 = {}
                        local t10 = {}

                        for _, descendant in pairs(Character:GetDescendants()) do
                            if descendant:HasTag("CatVisible") then
                                table.insert(t9, descendant)
                            elseif descendant:HasTag("CatTransparent") then
                                table.insert(t10, descendant)
                            end
                        end

                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value += 10
                        tableTrans(t9, "Vis")
                        tableTrans(t10, "Invis")
                        Character.HumanoidRootPart.ParticleAttach.CatParticle.Enabled = true
                        Character.HumanoidRootPart.ParticleAttach.Pulse.Color = Character.HumanoidRootPart.ParticleAttach.CatParticle.Color
                        Character.HumanoidRootPart.ParticleAttach.Pulse.Enabled = true
                        table.clear(CatAffected)
                        Character.Humanoid.WalkSpeed += 3

                        if #game.Teams.Users:GetPlayers() == 1 then
                            local n6 = 10

                            repeat
                                Character.Stats.Cooldowns:FindFirstChild("Flute").Value -= 0.1
                                task.wait(0.1)
                                n6 -= 0.1
                            until n6 <= 0
                        else
                            local n7 = 10

                            repeat
                                for _, v12 in (hitboxmodule.createRadius(Character.HumanoidRootPart.Position, 10, workspace.Players.Users, "Players", { Character })) do
                                    if v12.Stats.Variables:FindFirstChild("SwordCD") then
                                        local SwordCD, UtilityCD = v12.Stats.Variables.SwordCD, v12.Stats.Variables.UtilityCD

                                        SwordCD.Value -= 5
                                        UtilityCD.Value -= 5

                                        if SwordCD.Value <= 0 then
                                            SwordCD.Value = 0
                                        end

                                        if UtilityCD.Value <= 0 then
                                            UtilityCD.Value = 0
                                        end
                                    end

                                    if not table.find(CatAffected, v12) then
                                        for _, child in pairs(v12.Stats.Cooldowns:GetChildren()) do
                                            if child:IsA("NumberValue") and child.Name ~= "Flute" and child.Value > 0 then
                                                datamanager.AwardPointsAndXP(p6, "Fukatsuki", 7, 20, "Boosted User with Lucky Cat")
                                                Character.HumanoidRootPart.Boost:Play()
                                                table.insert(CatAffected, v12)
                                                child.Value -= 5

                                                if child.Value <= 0 then
                                                    child.Value = 0
                                                end
                                            end
                                        end
                                    end
                                end

                                task.wait(0.1)
                                n7 -= 0.1
                            until n7 <= 0
                        end

                        Character.Humanoid.WalkSpeed -= 3
                        Character.HumanoidRootPart.ParticleAttach.CatParticle.Enabled = false
                        Character.HumanoidRootPart.ParticleAttach.Pulse.Enabled = false
                        tableTrans(t9, "Invis")
                        tableTrans(t10, "Vis")
                    end

                    local Highlight2 = Instance.new("Highlight", Character)

                    Highlight2.DepthMode = Enum.HighlightDepthMode.Occluded
                    Highlight2.OutlineTransparency = 1
                    Highlight2.FillColor = Color3.new(1, 1, 1)
                    task.delay(0.05, function() -- line: 549
                        -- upvalues: Highlight2 (copy)
                        tweenservice:Create(Highlight2, TweenInfo.new(0.25), {
                            FillTransparency = 1
                        }):Play()
                        game:GetService("Debris"):AddItem(Highlight2, 0.3)
                    end)
                    Character.HumanoidRootPart.EffectAttach.EffectLoss:Play()
                end
            end
        end
    end
}
