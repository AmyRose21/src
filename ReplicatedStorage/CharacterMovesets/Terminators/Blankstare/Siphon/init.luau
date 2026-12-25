-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
debris = game:GetService("Debris")

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

function Swing() -- line: 13
    local v1 = remotes.MakeHitbox:InvokeServer(Vector3.new(3, 6, 6), CFrame.new((Vector3.new(0, 0, -1))), 10)

    if v1 then
        game.ReplicatedStorage.Remotes.DealDamage:FireServer(v1, 20)
    end
end

function toggleMassless(p1, p2) -- line: 20
    for _, descendant in pairs(p1:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant.Massless = p2
        end
    end
end

function setEntireNetworkOwner(p3, p4) -- line: 28
    for _, descendant in pairs(p3:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant:SetNetworkOwner(p4)
        end
    end
end

params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { workspace.Players }

function createPosAndOrientation(p5, p6) -- line: 40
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
        Cooldown = 2,
        Icon = "rbxassetid://12524148518",
        LayoutOrder = 4,
        Debounce = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "Grabbing", "Bool", false },
            { "GrabVictim", "Object", nil },
            { "DemonAttack", "Bool", false }
        }
    },
    Function = function(p7) -- Function | line: 76
        local Character = p7.Character
        local v2 = not not Character:FindFirstChild("DemonForm")

        if v2 == false then
            if Character.Stats.Variables.Grabbing.Value == true then
                Character.Stats.Variables.Grabbing.Value = false
            elseif Character.Stats.Variables.InSpectator.Value == false then
                if runservice:IsServer() == true then
                    if Character.Stats.Variables.Grabbing.Value == false then
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 14
                        Character.Stats.IFrames.Value = 1
                        require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).AddStatusEffectIndicator(game.Players:GetPlayerFromCharacter(Character), "Invulnerable", "rbxassetid://11322093465", 1)
                        Character.HumanoidRootPart.GrabSwing:Play()
                        Character.Humanoid.WalkSpeed += 20
                        task.delay(0.2, function() -- line: 100
                            -- upvalues: Character (copy)
                            Character.Humanoid.WalkSpeed -= 20
                        end)
                        task.wait(0.05)

                        local v3 = hitboxmodule.createHitbox(p7, Vector3.new(5, 5, 6), CFrame.new((Vector3.new(0, 0, -1))), 15)

                        if v3 then
                            if v3:FindFirstChild("HitEvent") then
                                damagemodule.Stun(Character, 1.25, 50, v3.Parent.HumanoidRootPart.Position)
                                Character.Stats.Variables.Grabbing.Value = false
                            else
                                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 2

                                local v4 = animmodule.LoadAnimation(Character.Humanoid, script.GrabIdle)

                                v4:Play()
                                Character.Stats.Variables.GrabVictim.Value = v3.Parent

                                local clone = script.ClickPrompt:Clone()

                                clone.Parent = p7.PlayerGui

                                local PointLight = Instance.new("PointLight", Character.HumanoidRootPart)

                                PointLight.Brightness = 3
                                PointLight.Color = Color3.fromRGB(255, 120, 0)
                                Character.Stats.Variables.Grabbing.Value = true

                                local v5, v6, v7 = createPosAndOrientation(Character.HeadAttach, v3.Parent.Head)
                                local v8, v9, v10 = createPosAndOrientation(Character.HeadAttach.HRPAttach, v3.Parent.HumanoidRootPart)

                                v3.Parent.Stats.StunTime.Value = 1
                                task.wait()

                                for _, child in pairs(v3.Parent.HumanoidRootPart:GetChildren()) do
                                    if child:IsA("BodyVelocity") then
                                        local StunVelocity = v3.Parent.HumanoidRootPart:FindFirstChild("StunVelocity")

                                        if StunVelocity then
                                            StunVelocity.MaxForce = Vector3.new(0, 0, 0)
                                        end
                                    end
                                end

                                setEntireNetworkOwner(v3.Parent, p7)
                                datamanager.AwardPointsAndXP(p7, "Blankstare", 7, 20, "Began siphoning a User's lifeforce")

                                local BoolValue = Instance.new("BoolValue", v3.Parent)

                                BoolValue.Name = "Deathpitflag"

                                local Health = v3.Health
                                local clone2 = script.SiphonQTE:Clone()

                                if Character:FindFirstChild("Animations") and Character.Animations:FindFirstChild("CustomGrab") then
                                    clone2.grab.SoundId = Character.Animations.CustomGrab.SoundId
                                end

                                clone2.Parent = game.Players:GetPlayerFromCharacter(v3.Parent).PlayerGui
                                clone2.Escape.Event:Connect(function() -- line: 165
                                    -- upvalues: Character (copy), v3 (copy)
                                    damagemodule.Stun(Character, 1.5, 10, v3.Parent.HumanoidRootPart.Position)
                                end)
                                Character.Humanoid.JumpPower = 0
                                setEntireNetworkOwner(v3.Parent, p7)

                                local n1 = 0
                                local n2 = 0
                                local n3 = 0
                                local v11, v12, v13

                                while true do
                                    local v14 = Health

                                    if v3.Parent:IsDescendantOf(workspace) then
                                        v3.Parent.Stats.StunTime.Value = 1
                                        v3.Parent.Stats.IFrames.Value = 3
                                        v3:TakeDamage((game.ReplicatedStorage.GameData.RoundType.Value == "IWBTU" and 0.9 or 0) + 0.1)

                                        if Character.BrianRageMode.Angery.Value == false then
                                            Character.BrianRageMode.EXP.Value += 0.05
                                        end

                                        v11 = math.round(v3.Health)

                                        if Health <= 0 then
                                            v14 = 1
                                        end

                                        v12 = math.round(13 - 12 * (v11 / v14))
                                        v13 = math.round(34 - 35 * (v11 / v14))
                                    else
                                        v13 = n3
                                        v11 = n1
                                        v12 = n2
                                    end

                                    Character.Stats.Sprinting.Value = false
                                    task.wait(0.1)

                                    if not (Character.Stats.StunTime.Value > 0) and v3.Parent:IsDescendantOf(workspace) then
                                        if v3.Health <= 0 or Character.Stats.Variables.Grabbing.Value == false or (Character.HumanoidRootPart.Position - v3.Parent.HumanoidRootPart.Position).Magnitude >= 20 then
                                            break
                                        end

                                        Health = v14
                                        n1 = v11
                                        n2 = v12
                                        n3 = v13
                                        continue
                                    end

                                    break
                                end

                                game:GetService("Debris"):AddItem(BoolValue, 3)
                                task.delay(1.5, function() -- line: 206
                                    -- upvalues: Character (copy)
                                    Character.Stats.Sprinting.Value = true
                                end)

                                if v3.Parent:IsDescendantOf(workspace) then
                                    Character.Stats.Cooldowns:FindFirstChild("Gazing Swipe").Value = 3
                                    Character.Humanoid.JumpPower = 60
                                    clone2.EscapeClient:FireClient(game.Players:GetPlayerFromCharacter(v3.Parent))
                                    setEntireNetworkOwner(v3.Parent, game.Players:GetPlayerFromCharacter(v3.Parent))
                                    v3.Parent:SetPrimaryPartCFrame(Character.HumanoidRootPart.CFrame)
                                    task.wait()
                                    game:GetService("Debris"):AddItem(clone, 0.1)
                                    clone:Destroy()
                                    clone2.Enabled = false
                                    game:GetService("Debris"):AddItem(clone2, 1)
                                    PointLight:Destroy()
                                    Character.Stats.Variables.Grabbing.Value = false
                                    v5:Destroy()
                                    v6:Destroy()
                                    v7:Destroy()
                                    datamanager.AwardPointsAndXP(p7, "Blankstare", v12, v13, "Siphoned " .. v11 .. " health points")
                                    v8:Destroy()
                                    v9:Destroy()
                                    v10:Destroy()
                                    Character.Stats.Variables.GrabVictim.Value = nil
                                    v4:Stop()
                                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 21
                                    v3.Parent.HumanoidRootPart:SetNetworkOwner(game.Players:GetPlayerFromCharacter(v3.Parent))
                                else
                                    Character.Stats.Cooldowns:FindFirstChild("Gazing Swipe").Value = 3
                                    Character.Humanoid.JumpPower = 60
                                    task.wait()
                                    game:GetService("Debris"):AddItem(clone, 0.1)
                                    clone:Destroy()
                                    PointLight:Destroy()
                                    Character.Stats.Variables.Grabbing.Value = false
                                    v5:Destroy()
                                    v6:Destroy()
                                    v7:Destroy()
                                    datamanager.AwardPointsAndXP(p7, "Blankstare", v12, v13, "Siphoned " .. v11 .. " health points")
                                    v8:Destroy()
                                    v9:Destroy()
                                    v10:Destroy()
                                    Character.Stats.Variables.GrabVictim.Value = nil
                                    v4:Stop()
                                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 21
                                end
                            end
                        end
                    end
                else
                    animmodule.LoadAnimation(Character.Humanoid, script.GrabSwing):Play()

                    local FieldOfView = workspace.CurrentCamera.FieldOfView

                    task.wait(0.2)

                    if Character.Stats.Variables.Grabbing.Value == true then
                        tweenservice:Create(workspace.CurrentCamera, TweenInfo.new(0.5), {
                            FieldOfView = FieldOfView - 20
                        }):Play()

                        repeat
                            task.wait()
                        until Character.Stats.Variables.Grabbing.Value == false

                        tweenservice:Create(workspace.CurrentCamera, TweenInfo.new(0.25), {
                            FieldOfView = FieldOfView
                        }):Play()
                    end
                end
            end
        elseif v2 == true then
            local DemonForm = Character.DemonForm

            if Character.Stats.Variables.InSpectator.Value == false then
                if runservice:IsServer() == true then
                    local v18 = false

                    Character.Stats.Variables.DemonAttack.Value = true

                    local Blankstare = game.ServerStorage.CharacterFolders.Terminators.Blankstare
                    local v19, v20

                    if Character.Stats.Variables.Grabbing.Value == false then
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 20
                        Character.Stats.IFrames.Value = 1
                        require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).AddStatusEffectIndicator(game.Players:GetPlayerFromCharacter(Character), "Invulnerable", "rbxassetid://11322093465", 1)
                        Character.HumanoidRootPart.GrabSwing:Play()
                        Character.Humanoid.WalkSpeed += 15
                        v19 = animmodule.LoadAnimation(Character.DemonForm.AnimationController, script.RageGrabHit)
                        task.delay(1, function() -- line: 293
                            -- upvalues: Character (copy), v18 (ref)
                            Character.Humanoid.WalkSpeed -= 35
                            task.delay(1, function() -- line: 297
                                -- upvalues: Character (copy), v18 (ref)
                                Character.Humanoid.WalkSpeed += 20

                                if v18 == false then
                                    Character.Stats.Variables.DemonAttack.Value = false
                                end
                            end)
                        end)
                        task.wait(0.05)
                        v20 = hitboxmodule.createHitbox(p7, Vector3.new(5, 8, 6.5), CFrame.new((Vector3.new(0, -1.5, -2))), 80)

                        if v20 then
                            v18 = true

                            if Character.Stats.Cooldowns:FindFirstChild("Gazing Swipe").Value <= 4 then
                                Character.Stats.Cooldowns:FindFirstChild("Gazing Swipe").Value = 4
                            end

                            if Character.Stats.Cooldowns:FindFirstChild("Transmute").Value <= 4 then
                                Character.Stats.Cooldowns:FindFirstChild("Transmute").Value = 4
                            end

                            local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

                            BodyVelocity.Velocity = Vector3.new(0, 0, 0)
                            BodyVelocity.MaxForce = Vector3.new(5E+05, 0, 5E+05)
                            Character.Humanoid.AutoRotate = false
                            v19:Play()

                            local v21, v22, v23 = createPosAndOrientation(DemonForm.HRPAttach, v20.Parent.HumanoidRootPart)

                            v20.Parent.Stats.StunTime.Value = 5
                            task.wait()

                            for _, child in pairs(v20.Parent.HumanoidRootPart:GetChildren()) do
                                if child:IsA("BodyVelocity") then
                                    local StunVelocity = v20.Parent.HumanoidRootPart:FindFirstChild("StunVelocity")

                                    if StunVelocity then
                                        StunVelocity.MaxForce = Vector3.new(0, 0, 0)
                                    end
                                end
                            end

                            setEntireNetworkOwner(v20.Parent, p7)
                            task.wait(0.5)
                            damagemodule.Damage(v20.Parent, 30, p7)
                            task.wait(0.75)

                            local clone = Blankstare.UserTrail:Clone()

                            clone.Parent = v20.Parent.HumanoidRootPart
                            clone.SmokeTrail.Enabled = true

                            local BodyVelocity2 = Instance.new("BodyVelocity", v20.Parent.HumanoidRootPart)

                            BodyVelocity2.MaxForce = Vector3.new(5E+05, 5E+05, 5E+05)
                            BodyVelocity2.Velocity = Character.HumanoidRootPart.CFrame.LookVector * 100 + Vector3.new(0, 50, 0)
                            game:GetService("Debris"):AddItem(BodyVelocity2, 0.1)

                            local delay = task.delay
                            local v24 = v20

                            delay(0.1, function() -- line: 347
                                -- upvalues: p7 (copy), clone (copy), v24 (copy)
                                local v25 = false

                                repeat
                                    if workspace:Raycast(v24.Parent.HumanoidRootPart.Position, Vector3.new(0, -7, 0), params) then
                                        v25 = true
                                    end

                                    task.wait()
                                until v25 == true

                                damagemodule.Damage(v24.Parent, 10, p7)
                                clone.SmokeTrail.Enabled = false
                                debris:AddItem(clone, 5)
                                v24.Parent.Stats.StunTime.Value = 1
                            end)
                            v21:Destroy()
                            v22:Destroy()
                            v23:Destroy()
                            task.wait(1.25)
                            BodyVelocity:Destroy()
                            Character.Humanoid.AutoRotate = true
                            task.delay(1, function() -- line: 368
                                -- upvalues: Character (copy)
                                Character.Stats.Variables.DemonAttack.Value = false
                            end)
                        end
                    end
                else
                    animmodule.LoadAnimation(Character.DemonForm.AnimationController, script.RageGrabSwing):Play()
                end
            end
        end
    end
}
