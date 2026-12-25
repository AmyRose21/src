-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
require(game.ReplicatedStorage.GameModules.CraterModule)

if runservice:IsServer() == false then
    script.RemoteEvent.OnClientEvent:Connect(function(p1) -- line: 12
        p1.Enabled = true
    end)
end

function tweenModel(p2, p3, p4) -- line: 17
    local CFrameValue = Instance.new("CFrameValue")

    CFrameValue.Value = p2:GetPrimaryPartCFrame()
    CFrameValue:GetPropertyChangedSignal("Value"):Connect(function() -- line: 21
        -- upvalues: p2 (copy), CFrameValue (copy)
        p2:SetPrimaryPartCFrame(CFrameValue.Value)
    end)

    local v1 = tweenservice:Create(CFrameValue, TweenInfo.new(p4), {
        Value = p3
    })

    v1:Play()
    v1.Completed:Connect(function() -- line: 28
        -- upvalues: CFrameValue (copy)
        CFrameValue:Destroy()
    end)
end

local v2 = RaycastParams.new()

v2.FilterType = Enum.RaycastFilterType.Exclude
v2.FilterDescendantsInstances = { workspace.Players }

function GetTotems() -- line: 36
    local t1 = {}

    for _, child in pairs(workspace.GameObjects:GetChildren()) do
        if child.Name == "Totem" then
            table.insert(t1, child)
        end
    end

    return t1
end

function GetNearestTotem(p5) -- line: 47
    local v3 = GetTotems()
    local n1 = 75
    local v4

    for _, v5 in pairs(v3) do
        local Magnitude = (p5.HumanoidRootPart.Position - v5.CorePart.Position).Magnitude

        if Magnitude <= n1 then
            n1 = Magnitude
            v4 = v5
        end
    end

    return v4
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 2,
        Icon = "rbxassetid://159608148",
        LayoutOrder = 3,
        Debounce = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.E,
        Variables = { { "TotemCount", "Number", 0 } }
    },
    Function = function(p6) -- Function | line: 78
        -- upvalues: v2 (copy)
        local Character = p6.Character
        local v6 = not not Character:FindFirstChild("DemonForm")

        if v6 == false then
            if Character.Stats.Variables.InSpectator.Value == false and Character.Stats.Variables.Grabbing.Value == false then
                if Character.BrianRageMode.EXP.Value >= Character.BrianRageMode.EXPReq.Value then
                    Character.BrianRageMode.Angery.Value = true
                elseif Character.Stats.Variables.TotemCount.Value < 3 then
                    if GetNearestTotem(Character) ~= nil then
                        if runservice:IsServer() == false then
                            local clone = script.fail:Clone()

                            clone.Parent = p6.PlayerGui
                            clone:Play()
                            game:GetService("Debris"):AddItem(clone, 1.1)

                            for _, child in pairs(workspace.GameObjects:GetChildren()) do
                                if child.Name == "Totem" and child.Health.Owner.Value == Character then
                                    local Part = Instance.new("Part", workspace)

                                    Part.Size = Vector3.new(150, 150, 150)
                                    Part.Position = child.CorePart.Position
                                    Part.Shape = Enum.PartType.Ball
                                    Part.Color = Color3.new(1, 0, 0)
                                    Part.Material = Enum.Material.ForceField
                                    Part.CanCollide = false
                                    Part.CanQuery = false
                                    Part.CastShadow = false
                                    Part.Anchored = true
                                    game:GetService("Debris"):AddItem(Part, 3.1)
                                    task.delay(1, function() -- line: 195
                                        -- upvalues: Part (copy)
                                        tweenservice:Create(Part, TweenInfo.new(2), {
                                            Transparency = 1
                                        }):Play()
                                    end)
                                end
                            end
                        end
                    else
                        local v7 = workspace:Raycast(Character.HumanoidRootPart.Position, Vector3.new(0, -100, 0), v2)

                        if v7 and v7.Instance.Name ~= "KILL" then
                            if runservice:IsServer() == true then
                                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 20

                                local BodyPosition = Instance.new("BodyPosition", Character.HumanoidRootPart)

                                BodyPosition.Position = Character.HumanoidRootPart.Position - Character.HumanoidRootPart.CFrame.LookVector * 7.5
                                BodyPosition.MaxForce = Vector3.new(5E+05, 0, 5E+05)

                                local v8 = CFrame.new(v7.Position)

                                Character.Humanoid.AutoRotate = false
                                task.wait(0.23)
                                Character.HumanoidRootPart.Clap:Play()
                                Character.HumanoidRootPart.Magic:Play()
                                task.wait(0.58)

                                local Blankstare = game.ServerStorage.CharacterFolders.Terminators.Blankstare
                                local clone = if not Character:FindFirstChild("Animations") then Blankstare.Totem:Clone() elseif Character.Animations:FindFirstChild("CustomTotem") == nil then Blankstare.Totem:Clone() else Character.Animations.CustomTotem.Value:Clone()

                                clone.Parent = workspace.GameObjects
                                clone.Health.Owner.Value = Character
                                clone.Health.Hits.Value = #game.Teams.Users:GetPlayers() * 6 + 25
                                clone.CorePart.ProximityPrompt.ActionText = "Mine (" .. clone.Health.Hits.Value .. ")"
                                clone:SetPrimaryPartCFrame(v8 * CFrame.new((Vector3.new(0, -12, 0))))

                                local clone2 = script.TotemScript:Clone()

                                clone2.Parent = clone
                                tweenModel(clone, clone.PrimaryPart.CFrame * CFrame.new((Vector3.new(0, 15.5, 0))), 1.5)
                                clone.CorePart.Unearth:Play()

                                local clone3 = script.Display:Clone()

                                clone3.Parent = clone.CorePart
                                task.wait(1.5)
                                Character.Stats.Variables.TotemCount.Value += 1
                                clone.Fire.fire:Play()
                                clone.Fire.loop:Play()
                                clone2.Enabled = true

                                for _, child in pairs(clone.Fire:GetChildren()) do
                                    if child:IsA("ParticleEmitter") then
                                        child.Enabled = true
                                    end
                                end

                                local v9 = Color3.fromRGB(170, 170, 170)

                                if Character:FindFirstChild("Animations") and Character.Animations:FindFirstChild("CustomLightning") then
                                    v9 = Character.Animations.CustomLightning.Value
                                end

                                local t3 = {
                                    segments = 2,
                                    startPos = clone.Fire.Position + Vector3.new(0, 1000, 0),
                                    endPos = clone.Fire.Position,
                                    color = v9
                                }

                                task.wait(0.35)

                                for _, child in pairs(clone.Fire:GetChildren()) do
                                    if child:IsA("PointLight") then
                                        child.Enabled = true
                                    end
                                end

                                game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("MinecraftLightning", t3)
                                script.RemoteEvent:FireClient(p6, clone3.BillboardGui)
                                Character.Humanoid.AutoRotate = true
                                BodyPosition:Destroy()
                            else
                                animmodule.LoadAnimation(Character.Humanoid, script.Transmute):Play()
                            end
                        end
                    end
                end
            end
        elseif v6 == true then
            if runservice:IsServer() == true then
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 14
                Character.Stats.Variables.DemonAttack.Value = true

                local Blankstare = game.ServerStorage.CharacterFolders.Terminators.Blankstare
                local v10 = workspace:Raycast(Character.HumanoidRootPart.Position, Vector3.new(0, -100, 0), v2)
                local v11 = v10

                if v10 then
                    local BodyPosition = Instance.new("BodyPosition", Character.HumanoidRootPart)

                    BodyPosition.Position = Character.HumanoidRootPart.Position
                    BodyPosition.MaxForce = Vector3.new(5E+05, 0, 5E+05)
                    Character.DemonForm.HumanoidRootPart.Magic:Play()

                    local BodyGyro = Instance.new("BodyGyro", Character.HumanoidRootPart)

                    BodyGyro.MaxTorque = Vector3.new(5E+05, 5E+05, 5E+05)
                    BodyGyro.CFrame = Character.HumanoidRootPart.CFrame
                    BodyGyro.D = 0
                    script.Turn.OnServerEvent:Connect(function(_, p8) -- line: 224
                        -- upvalues: BodyGyro (copy)
                        if BodyGyro ~= nil then
                            BodyGyro.CFrame = p8
                        end
                    end)
                    task.wait(0.5)
                    BodyGyro:Destroy()
                    Character.DemonForm.HumanoidRootPart.Stomp:Play()
                    Character.Humanoid.AutoRotate = false

                    local LookVector = Character.HumanoidRootPart.CFrame.LookVector
                    local v12 = if Character.DemonForm:FindFirstChild("CustomSpikes") then Character.DemonForm.CustomSpikes.Value:GetChildren() else Blankstare.Spikes:GetChildren()

                    coroutine.resume(coroutine.create(function() -- line: 256
                        -- upvalues: p6 (copy), Character (copy), v11 (ref), LookVector (copy), v12 (copy), v2 (copy)
                        for i = 1, 10 do
                            if v11 then
                                local clone = v12[math.random(1, #v12)]:Clone()

                                CFrame.new(v11.Position + Vector3.new(0, 0, i * 13))
                                clone.SpikePart.Emerge:Play()
                                clone:SetPrimaryPartCFrame(CFrame.new(v11.Position - Vector3.new(0, 8.5, 0) + LookVector * 15) * CFrame.Angles(0, math.random(0, 360), 0))
                                clone.Parent = workspace.GameObjects
                                clone.SpikePart.Emerge.Pitch = math.random(80, 120) / 100
                                clone.SpikePart.dirtbreak.Enabled = true
                                clone.SpikePart.stonebreak.Enabled = true
                                game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("DebrisThrower", {
                                    count = 3,
                                    force = 50,
                                    size = Vector3.new(1.5, 1.5, 1.5),
                                    position = clone.SpikePart.CFrame + Vector3.new(0, 12, 0),
                                    color = Color3.new(120, 120, 120),
                                    material = Enum.Material.Concrete
                                })
                                tweenModel(clone, clone.PrimaryPart.CFrame * CFrame.new((Vector3.new(0, 16, 0))), 0.1)
                                coroutine.resume(coroutine.create(function() -- line: 272
                                    -- upvalues: clone (copy), p6 (copy), Character (copy)
                                    local v13 = hitboxmodule.createHitbox(p6, Vector3.new(9, 12, 9), clone.PrimaryPart.CFrame * CFrame.new((Vector3.new(0, 16, 0))), 1, true)

                                    if not v13 then
                                        return
                                    end

                                    v13.Parent.Stats.IFrames.Value = 1
                                    v13.Parent.Stats.StunTime.Value = 2
                                    damagemodule.Damage(v13.Parent, 30, p6)

                                    for _, child in pairs(v13.Parent.HumanoidRootPart:GetChildren()) do
                                        if child:IsA("BodyVelocity") then
                                            local StunVelocity = v13.Parent.HumanoidRootPart:FindFirstChild("StunVelocity")

                                            if StunVelocity then
                                                StunVelocity.MaxForce = Vector3.new(0, 0, 0)
                                            end
                                        end
                                    end

                                    local BodyVelocity = Instance.new("BodyVelocity", v13.Parent.HumanoidRootPart)

                                    BodyVelocity.MaxForce = Vector3.new(5E+05, 5E+05, 5E+05)
                                    BodyVelocity.Velocity = Character.HumanoidRootPart.CFrame.LookVector * 50 + Vector3.new(0, 100, 0)
                                    game:GetService("Debris"):AddItem(BodyVelocity, 0.1)
                                end))
                                task.wait(0.025)
                                v11 = workspace:Raycast(clone.SpikePart.Position + Vector3.new(0, 10, 0), Vector3.new(0, -100, 0), v2)

                                for _, child in pairs(clone.SpikePart.main:GetChildren()) do
                                    if child:IsA("ParticleEmitter") then
                                        child:Emit(1)
                                    end
                                end

                                game:GetService("Debris"):AddItem(clone, 5)
                                task.delay(2 - i * 0.05, function() -- line: 300
                                    -- upvalues: clone (copy)
                                    game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("MinecraftBreak", {
                                        object = clone.SpikePart.Model
                                    })
                                end)
                                task.wait(0.03)
                                clone.SpikePart.dirtbreak.Enabled = false
                                clone.SpikePart.stonebreak.Enabled = false
                            end
                        end
                    end))
                    task.wait(1)
                    Character.Humanoid.AutoRotate = true
                    Character.Stats.Variables.DemonAttack.Value = false
                    BodyPosition:Destroy()
                end
            else
                coroutine.resume(coroutine.create(function() -- line: 320
                    -- upvalues: Character (copy)
                    animmodule.LoadAnimation(Character.DemonForm.AnimationController, script.RageTransmute):Play()

                    for _ = 1, 50 do
                        local CurrentCamera = workspace.CurrentCamera
                        local v14 = CurrentCamera.ViewportSize / 2
                        local Direction = CurrentCamera:ViewportPointToRay(v14.X, v14.Y, 100).Direction
                        local HumanoidRootPart = Character.HumanoidRootPart
                        local v15 = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))

                        script.Turn:FireServer(v15)
                        task.wait(0.01)
                    end
                end))
            end
        end
    end
}
