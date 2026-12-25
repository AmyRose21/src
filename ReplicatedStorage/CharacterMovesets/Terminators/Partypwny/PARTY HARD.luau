-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
debris = game:GetService("Debris")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.CollisionGroup = "Player"
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes
}

function toggleMassless(p1, p2) -- line: 17
    for _, child in pairs(p1:GetChildren()) do
        if child:IsA("BasePart") then
            if child.Massless == true and p2 == true then
                child:SetAttribute("AlreadyMassless", true)
            end

            if not child:GetAttribute("AlreadyMassless") then
                child.Massless = p2
            end
        end
    end
end

function setEntireNetworkOwner(p3, p4) -- line: 31
    for _, descendant in pairs(p3:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant:SetNetworkOwner(p4)
        end
    end
end

function createPosAndOrientation(p5, p6) -- line: 39
    local AlignPosition = Instance.new("AlignPosition", p5)
    local Attachment = Instance.new("Attachment", p6)

    AlignPosition.Attachment0 = Attachment
    AlignPosition.Attachment1 = p5.Attachment
    AlignPosition.ApplyAtCenterOfMass = false
    AlignPosition.MaxForce = 5E+05
    AlignPosition.RigidityEnabled = true

    local AlignOrientation = Instance.new("AlignOrientation", p5)

    AlignOrientation.Attachment0 = Attachment
    AlignOrientation.Attachment1 = p5.Attachment
    AlignOrientation.RigidityEnabled = true

    return AlignPosition, AlignOrientation, Attachment
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1.3,
        Icon = "rbxassetid://82832876103285",
        LayoutOrder = 2,
        Debounce = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.E,
        Variables = { { "ChargeVictim", "Object", nil } }
    },
    Function = function(p7) -- Function | line: 99
        local Character = p7.Character
        local v1 = not not Character:FindFirstChild("Jumpscare")

        if runservice:IsServer() ~= true then
            coroutine.resume(coroutine.create(function() -- line: 404
                -- upvalues: Character (copy)
                local FieldOfView = workspace.CurrentCamera.FieldOfView

                repeat
                    local CurrentCamera = workspace.CurrentCamera
                    local v2 = CurrentCamera.ViewportSize / 2
                    local Direction = CurrentCamera:ViewportPointToRay(v2.X, v2.Y, 100).Direction
                    local HumanoidRootPart = Character.HumanoidRootPart
                    local v3 = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))

                    script.Turn:FireServer(v3)
                    task.wait()
                until Character.HumanoidRootPart:FindFirstChild("ChargeVelocity") ~= nil

                task.wait()

                if not Character.HumanoidRootPart:WaitForChild("ChargeVelocity", 1e999) then
                    return
                end

                tweenservice:Create(workspace.CurrentCamera, TweenInfo.new(1), {
                    FieldOfView = FieldOfView + 40
                }):Play()

                local n1 = 3

                repeat
                    task.wait()

                    local LookVector = Character.HumanoidRootPart.CFrame.LookVector
                    local v4 = Character.HumanoidRootPart.Velocity.Unit.Y * 5

                    if v4 <= 0 then
                        v4 = 0
                    end

                    if workspace:Raycast(Character.HumanoidRootPart.Position, LookVector * n1 + Vector3.new(0, v4, 0), rayparams) then
                        script.Hitwall:FireServer()
                    end

                    local CurrentCamera = workspace.CurrentCamera
                    local v5 = CurrentCamera.ViewportSize / 2
                    local Direction = CurrentCamera:ViewportPointToRay(v5.X, v5.Y, 100).Direction
                    local HumanoidRootPart = Character.HumanoidRootPart
                    local v6 = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))

                    script.Turn:FireServer(v6)

                    if Character.Stats.Variables.ChargeVictim.Value ~= nil then
                        n1 = 5
                    end
                until Character.HumanoidRootPart:FindFirstChild("ChargeVelocity") == nil

                tweenservice:Create(workspace.CurrentCamera, TweenInfo.new(0.25), {
                    FieldOfView = FieldOfView
                }):Play()
            end))

            return
        end

        local v7 = animmodule.LoadAnimation(Character.Humanoid, script.ChargeStart)

        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 18
        v7:Play()
        Character.Stats.Sprinting.Value = false

        local Highlight = Instance.new("Highlight", Character)

        Highlight.OutlineTransparency = 0
        Highlight.FillTransparency = 0.35
        Highlight.FillColor = Color3.fromRGB(255, 0, 155)
        game:GetService("Debris"):AddItem(Highlight, 0.5)
        task.delay(0.1, function() -- line: 118
            -- upvalues: Highlight (copy)
            tweenservice:Create(Highlight, TweenInfo.new(0.25), {
                FillTransparency = 1,
                OutlineTransparency = 1
            }):Play()
        end)
        Character.HumanoidRootPart.Indicator:Play()

        local BodyGyro = Instance.new("BodyGyro", Character.HumanoidRootPart)

        BodyGyro.MaxTorque = Vector3.new(5E+05, 5E+05, 5E+05)
        BodyGyro.CFrame = Character.HumanoidRootPart.CFrame
        BodyGyro.D = 0

        local ChargeVictim = Character.Stats.Variables.ChargeVictim

        script.Turn.OnServerEvent:Connect(function(_, p9) -- line: 128
            -- upvalues: BodyGyro (copy), ChargeVictim (copy)
            if ChargeVictim.Value == nil then
                BodyGyro.CFrame = p9
            end
        end)
        task.wait(0.55)
        Character.Stats.Sprinting.Value = true
        v7:Stop()

        local v8 = animmodule.LoadAnimation(Character.Humanoid, script.Charge)
        local v9 = animmodule.LoadAnimation(Character.Humanoid, script.ChargeEnd)
        local v10 = animmodule.LoadAnimation(Character.Humanoid, script.ChargeSlam)
        local n2 = 0
        local n3 = 50

        Character.Humanoid.AutoRotate = false

        local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

        BodyVelocity.MaxForce = Vector3.new(6E+05, 0, 6E+05)
        BodyVelocity.Name = "ChargeVelocity"

        local NumberValue = Instance.new("NumberValue", Character)

        NumberValue.Value = 200

        local v11 = tweenservice:Create(BodyGyro, TweenInfo.new(2, Enum.EasingStyle.Linear), {
            D = 2000
        })

        v11:Play()
        tweenservice:Create(NumberValue, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {
            Value = 100
        }):Play()

        local v12 = false

        Character.HumanoidRootPart.Charge:Play()
        v8:Play()

        local v13
        local v14 = false
        local v15, v16
        local v17 = false

        task.delay(5, function() -- line: 175
            -- upvalues: v17 (ref)
            v17 = true
        end)

        local v18 = false
        local n4 = 0

        require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).AddStatusEffectIndicator(game.Players:GetPlayerFromCharacter(Character), "Invulnerable", "rbxassetid://11322093465", 2)

        local n5 = 50
        local n6 = 0.5
        local v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30

        while true do
            task.wait(0.004166666666666667)

            for _, child in pairs(Character.Stats.Cooldowns:GetChildren()) do
                if child.Value < 2 then
                    child.Value = 2
                end
            end

            Character.Stats.IFrames.Value = 0.5

            local LookVector = Character.HumanoidRootPart.CFrame.LookVector

            if BodyVelocity then
                BodyVelocity.Velocity = LookVector * NumberValue.Value
            end

            n2 += n6
            game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("Afterimage", {
                Count = 1,
                Interval = 0.2,
                FadeTime = 0.025,
                Transparency = 0.75,
                Model = Character,
                ColorData = { Color3.fromRGB(70, 50, 65) }
            })
            v25 = v19
            v26 = v20
            v27 = v21
            v28 = v22
            v29 = v23
            v30 = v24

            local v31 = n5
            local v32 = n6

            if ChargeVictim.Value ~= nil then
                if ChargeVictim.Value ~= nil then
                    ChargeVictim.Value.Stats.StunTime.Value = 1
                    ChargeVictim.Value.Stats.IFrames.Value = 1

                    local function v35() -- line: 279
                        -- upvalues: p7 (copy), ChargeVictim (copy)
                        ChargeVictim.Value.HumanoidRootPart:SetNetworkOwner(p7)
                    end

                    pcall(v35)
                    BodyGyro.D = 200
                    v11:Cancel()
                    BodyGyro.MaxTorque = Vector3.new(1e999, 1e999, 1e999)
                    coroutine.resume(coroutine.create(function() -- line: 287
                        -- upvalues: p7 (copy), Character (copy), v16 (ref), n4 (ref)
                        if not (n4 < 6) then
                            return
                        end

                        n4 += 1
                        v16 = hitboxmodule.createHitbox(p7, Vector3.new(5, 5, 6), CFrame.new((Vector3.new(0, 0, -3))), 3, false, nil, true, false)

                        if v16 then
                            for _, v36 in pairs(v16) do
                                if v36.Parent:FindFirstChild("PartyHardFlag") == nil then
                                    local BoolValue = Instance.new("BoolValue", v36.Parent)

                                    BoolValue.Name = "PartyHardFlag"
                                    game:GetService("Debris"):AddItem(BoolValue, 1)
                                    v36.Parent.Stats.IFrames.Value = 1
                                    damagemodule.Damage(v36.Parent, 15, p7)
                                    damagemodule.Stun(v36.Parent, 1, 0, Character.HumanoidRootPart.Position, nil, 65)
                                end
                            end
                        end

                        n4 -= 1
                    end))
                end
            elseif v15 ~= nil then
                n4 = 0
                v14 = true
                n3 = 100
                task.wait()

                if v1 == true then
                    local clone = Character.Jumpscare:Clone()
                    local clone2 = Character.Jumpscare:Clone()

                    clone.Parent = game.Players:GetPlayerFromCharacter(v15.Parent).PlayerGui
                    clone2.Parent = p7.PlayerGui
                    task.spawn(function() -- line: 233
                        -- upvalues: clone (copy), clone2 (copy)
                        tweenservice:Create(clone.ImageLabel, TweenInfo.new(0.05), {
                            ImageTransparency = 0
                        }):Play()
                        tweenservice:Create(clone2.ImageLabel, TweenInfo.new(0.05), {
                            ImageTransparency = 0
                        }):Play()
                        task.wait(0.1)
                        tweenservice:Create(clone.ImageLabel, TweenInfo.new(0.4), {
                            ImageTransparency = 1
                        }):Play()
                        tweenservice:Create(clone2.ImageLabel, TweenInfo.new(0.4), {
                            ImageTransparency = 1
                        }):Play()
                        debris:AddItem(clone, 2)
                        debris:AddItem(clone2, 2)
                    end)
                end

                v15.Parent.HumanoidRootPart:SetNetworkOwner(p7)
                ChargeVictim.Value = v15.Parent
                damagemodule.Damage(v15.Parent, 10, p7)
                damagemodule.Stun(v15.Parent, 1.5, 75, Character.HumanoidRootPart.Position)
                v15.Parent:SetPrimaryPartCFrame(CFrame.new(Character.ChargeWeld.Position))
                datamanager.AwardPointsAndXP(p7, "Partypwny", 7, 20, "Successfully charged into a User")
                toggleMassless(ChargeVictim.Value, true)
                setEntireNetworkOwner(ChargeVictim.Value, p7)

                local v33 = if v15.RigType == Enum.HumanoidRigType.R6 then v15.Parent:FindFirstChild("Torso") elseif v15.RigType == Enum.HumanoidRigType.R15 then v15.Parent:FindFirstChild("UpperTorso") else nil
                local v34 = v33 or v15.Parent.HumanoidRootPart

                v25, v26, v27 = createPosAndOrientation(Character.ChargeWeld, v15.Parent.HumanoidRootPart)
                v28, v29, v30 = createPosAndOrientation(Character.ChargeWeld, v34)
                v31 = 100
                v32 = 0.75
            else
                coroutine.resume(coroutine.create(function() -- line: 200
                    -- upvalues: p7 (copy), Character (copy), v13 (ref), v14 (ref), v15 (ref), v18 (ref), n4 (ref)
                    if v14 ~= false or not (n4 < 6) then
                        return
                    end

                    n4 += 1
                    v13 = hitboxmodule.createHitbox(p7, Vector3.new(6, 6, 7), CFrame.new((Vector3.new(0, 0, -3))), 3, false, nil, false, true)

                    if v13 and v18 == false then
                        if v13:FindFirstChild("HitEvent") ~= nil then
                            if v13:FindFirstChild("HitEvent") ~= nil and v18 == false then
                                v18 = true
                                v14 = true
                                damagemodule.Stun(Character, 1.25, 50, v13.Parent.HumanoidRootPart.Position)
                            end
                        else
                            v15 = v13
                        end
                    end

                    n4 -= 1
                end))
            end

            script.Hitwall.OnServerEvent:Connect(function(_) -- line: 310
                -- upvalues: Character (copy), n2 (ref), n3 (ref), v12 (ref)
                if v12 ~= false then
                    return
                end

                v12 = true
                n2 = n3
                Character.HumanoidRootPart.Charge:Stop()
                Character.HumanoidRootPart.ChargeHit:Play()
            end)

            if n3 <= n2 or v17 == true or Character.Stats.StunTime.Value > 0 or v18 == true then
                break
            end

            v24 = v30
            n5 = v31
            n6 = v32
            v19 = v25
            v20 = v26
            v21 = v27
            v22 = v28
            v23 = v29
        end

        v8:Stop()

        if Character.Stats.StunTime.Value > 0 then
            Character.HumanoidRootPart.Charge:Stop()
            Character.HumanoidRootPart.Parry:Play()
        end

        if v12 == false then
            v9:Play()
            Character.Humanoid.AutoRotate = true
        else
            v10:Play()

            if Character.Stats.StunTime.Value <= 0 then
                local BodyPosition = Instance.new("BodyPosition", Character.HumanoidRootPart)

                BodyPosition.MaxForce = Vector3.new(5E+05, 0, 5E+05)
                BodyPosition.Position = Character.HumanoidRootPart.Position
                game:GetService("Debris"):AddItem(BodyPosition, 1.2)
                task.delay(1.2, function() -- line: 340
                    -- upvalues: Character (copy)
                    Character.Humanoid.AutoRotate = true
                end)
            end
        end

        if ChargeVictim.Value ~= nil then
            toggleMassless(ChargeVictim.Value, false)
            setEntireNetworkOwner(ChargeVictim.Value, game.Players:GetPlayerFromCharacter(ChargeVictim.Value))
            game:GetService("Debris"):AddItem(v25, 0)
            game:GetService("Debris"):AddItem(v26, 0)
            game:GetService("Debris"):AddItem(v27, 0)
            game:GetService("Debris"):AddItem(v28, 0)
            game:GetService("Debris"):AddItem(v29, 0)
            game:GetService("Debris"):AddItem(v30, 0)

            local BodyVelocity = Instance.new("BodyVelocity", ChargeVictim.Value.HumanoidRootPart)

            BodyVelocity.MaxForce = Vector3.new(6E+05, 0, 6E+05)
            BodyVelocity.Velocity = Character.HumanoidRootPart.CFrame.LookVector * 100
            game:GetService("Debris"):AddItem(BodyVelocity, 0.15)
            ChargeVictim.Value.HumanoidRootPart.Massless = false

            local function v37() -- line: 374
                -- upvalues: ChargeVictim (copy)
                ChargeVictim.Value.HumanoidRootPart:SetNetworkOwner(game.Players:GetPlayerFromCharacter(ChargeVictim.Value))
            end

            pcall(v37)
            ChargeVictim.Value:SetPrimaryPartCFrame(Character.HumanoidRootPart.CFrame)

            if v12 == true then
                datamanager.AwardPointsAndXP(p7, "Partypwny", 7, 20, "Charged User into a wall")
                damagemodule.Damage(ChargeVictim.Value, 30, p7)
                Character.Stats.IFrames.Value = 3
            end

            task.wait()
            ChargeVictim.Value = nil
        end

        if BodyVelocity then
            BodyVelocity:Destroy()
        end

        if BodyGyro then
            BodyGyro:Destroy()
        end

        if NumberValue then
            NumberValue:Destroy()
        end
    end
}
