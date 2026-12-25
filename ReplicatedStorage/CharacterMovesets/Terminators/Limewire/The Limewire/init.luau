-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
homingcast = require(game.ReplicatedStorage.GameModules.HomingCast)
debrisservice = game:GetService("Debris")
uis = game:GetService("UserInputService")

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes,
    workspace.LocalObjects
}

local CraterModule = require(game.ReplicatedStorage.GameModules.CraterModule)
local v1 = homingcast.NewProperties()

v1.MaxDistance = 500
v1.MaxFlyTime = -1
v1.Prediction = false
v1.MaxAngleToLoseTheTarget = 180
v1.HighPrecision = 0
v1.RaysPerMove = 1
v1.RotationSpeed = 50
v1.RayCastParams = rayparams
v1.CosmeticBulletFolder = workspace.Hitboxes
v1.CosmeticBulletTemplate = script.HookProjectile

local v2 = RaycastParams.new()

v2.FilterType = Enum.RaycastFilterType.Exclude
v2.CollisionGroup = "Terminator"

function createPosAndOrientation(p1, p2) -- line: 37
    local AlignPosition = Instance.new("AlignPosition", p1)
    local Attachment = Instance.new("Attachment", p2)

    AlignPosition.Attachment0 = Attachment
    AlignPosition.Attachment1 = p1.Attachment
    AlignPosition.ApplyAtCenterOfMass = false
    AlignPosition.MaxForce = 5E+05
    AlignPosition.RigidityEnabled = true

    local AlignOrientation = Instance.new("AlignOrientation", p1)

    AlignOrientation.Attachment0 = Attachment
    AlignOrientation.Attachment1 = p1.Attachment
    AlignOrientation.RigidityEnabled = true

    return AlignPosition, AlignOrientation, Attachment
end

function tweenToMovingPart(p3, p4, p5, p6) -- line: 54
    local _CFrame = p3.CFrame
    local _CFrame2 = p4.CFrame
    local elapsed = os.clock()
    local connection

    if p6 ~= nil then
        p5 = (p4.Position - p3.Position).Magnitude / 100
    end

    local v4 = false

    math.deg((math.atan2(_CFrame.Position.X - p4.Position.X, _CFrame.Position.Z - p4.Position.Z)))

    local _ = (p4.Position - p3.Position).Magnitude

    connection = game:GetService("RunService").Heartbeat:Connect(function() -- line: 66
        -- upvalues: p3 (copy), p4 (copy), p5 (ref), p6 (copy), _CFrame (copy), _CFrame2 (copy), elapsed (copy), connection (ref), v4 (ref)
        local v9 = math.clamp((os.clock() - elapsed) / p5, 0, 1)

        if p3 and p3.Parent and p4 and p4.Parent then
            if p6 ~= nil then
                local v10 = (p4.Position - p6.HumanoidRootPart.Position).Unit * 10
                local v11 = workspace:Raycast(p6.HumanoidRootPart.Position, v10, rayparams)

                for _, child in pairs(p6.Stats.Cooldowns:GetChildren()) do
                    if child.Value < 3 then
                        child.Value = 3
                    end
                end

                if v11 and v4 == false then
                    v4 = true
                    damagemodule.Damage(p6, 10, game.Players:GetPlayerFromCharacter(p4.Parent))
                    damagemodule.Stun(p6, 1, 5, v11.Position)
                    v9 = 1
                    task.delay(1, function() -- line: 100
                        -- upvalues: v11 (copy), p6 (copy)
                        p6:SetPrimaryPartCFrame(CFrame.new(v11.Position))
                    end)
                end
            end

            p3.CFrame = _CFrame:Lerp(_CFrame2, v9)
        end

        if v9 ~= 1 then
            return
        end

        connection:Disconnect()
        connection = nil
        p4.Parent.Stats.Variables.HookVictim.Value = nil
        script.GomuGomuNoMi:FireClient(game.Players:GetPlayerFromCharacter(p4.Parent), "End")
    end)
end

if runservice:IsServer() == true then
    function setEntireNetworkOwner(p7, p8) -- line: 122
        for _, descendant in pairs(p7:GetDescendants()) do
            if descendant:IsA("BasePart") then
                descendant:SetNetworkOwner(p8)
            end
        end
    end

    function CheckNearby(p9) -- line: 130
        local n1 = 100
        local HumanoidRootPart

        for _, child in pairs(workspace.Players.Users:GetChildren()) do
            if (child.HumanoidRootPart.Position - p9).Magnitude <= n1 and child:FindFirstChild("Magnetized") then
                HumanoidRootPart = child.HumanoidRootPart
                n1 = (child.HumanoidRootPart.Position - p9).Magnitude
            end
        end

        return HumanoidRootPart
    end

    function startGrabEvent(p10, p11) -- line: 143
        local PlayerFromCharacter = game.Players:GetPlayerFromCharacter(p10)

        script.GomuGomuNoMi:FireClient(PlayerFromCharacter, "StartGrab", p11)
    end

    function Pull(p12, p13, p14) -- line: 149
        p12.Anchored = true
        p12.Hook.MagnetBeam.Enabled = false
        tweenToMovingPart(p12, p13.UpperTorso, 0.5, p14)
        script.GomuGomuNoMi:FireClient(game.Players:GetPlayerFromCharacter(p13), "Pull")

        if p14 ~= nil then
            if p14 ~= nil then
                local BodyGyro = Instance.new("BodyGyro", p13.HumanoidRootPart)

                BodyGyro.MaxTorque = Vector3.new(1E+05, 1E+05, 1E+05)
                p13.Humanoid.AutoRotate = false
                task.spawn(function() -- line: 181
                    -- upvalues: p13 (copy), p14 (copy)
                    startGrabEvent(p13, p14)
                end)

                repeat
                    task.wait()
                    BodyGyro.CFrame = CFrame.lookAt(p13.HumanoidRootPart.Position, (Vector3.new(p12.Position.X, p13.HumanoidRootPart.Position.Y, p12.Position.Z)))

                    for _, child in pairs(p13.Stats.Cooldowns:GetChildren()) do
                        if child.Value < 3 then
                            child.Value = 3
                        end
                    end
                until (p13.HumanoidRootPart.Position - p14.HumanoidRootPart.Position).Magnitude <= 3 or p13.Stats.Variables.HookVictim.Value == nil

                p13.Humanoid.AutoRotate = true
                BodyGyro:Destroy()
                task.wait()
                script.GomuGomuNoMi:FireClient(game.Players:GetPlayerFromCharacter(p13), "EndGrab", p14)
                p13.Stats.Cooldowns:FindFirstChild("Hook").Value = 1.5
                p13.Stats.Variables.HookVictim.Value = nil
                game:GetService("Debris"):AddItem(p12, 0)
                p13.Hook.Weapon.Transparency = 0
                p13.Stats.Sprinting.CanSprintToggle.Value = true
                task.wait()
                p13.Stats.Sprinting.Value = true
            end
        else
            p12.Hook.collide:Play()
            task.delay(0.5, function() -- line: 158
                -- upvalues: p12 (copy), p13 (copy)
                if p13.Stats.Variables.HookVictim.Value ~= nil then
                    return
                end

                game:GetService("Debris"):AddItem(p12, 0.1)

                if p12:FindFirstChildOfClass("Weld") ~= nil then
                    local Part1Parent = p12:FindFirstChildOfClass("Weld").Part1.Parent

                    game.Players:GetPlayerFromCharacter(Part1Parent)
                    task.wait()
                    p12:FindFirstChildOfClass("Weld"):Destroy()
                end

                p13.Hook.Weapon.Transparency = 0
                p13.Humanoid.AutoRotate = true
                p13.Stats.Sprinting.CanSprintToggle.Value = true
                task.wait()
                p13.Stats.Sprinting.Value = true
            end)
        end
    end

    function ThrowHook(p15, p16, p17) -- line: 210
        -- upvalues: v1 (copy)
        p15.HumanoidRootPart.HookeThrow:Play()
        p15.HumanoidRootPart.HookeThrow2:Play()

        local v12 = homingcast.new()

        p15.Hook.Weapon.Transparency = 1
        task.delay(0.15, function() -- line: 215
            -- upvalues: p15 (copy)
            p15.Stats.Variables.HookAiming.Value = false
        end)
        p15.Stats.Sprinting.Value = false
        task.wait()
        p15.Stats.Sprinting.CanSprintToggle.Value = false

        local _ = p15.Stats
        local v13 = false

        v12.PositionChanged:Connect(function(p18, p19, p20, _, p22, p23) -- line: 226
            -- upvalues: p15 (copy), v13 (ref)
            if not p23 then
                return
            end

            if v13 == false then
                p23.CFrame = CFrame.lookAt(p19, p19 + p20)
            end

            p23.Hook.Beam.Attachment0 = p15.RightHand.StringAttach

            local v14 = CheckNearby(p19)

            if v14 and typeof(p22) ~= "Instance" then
                if v14:FindFirstChild("MagnetAttach") == nil then
                    Instance.new("Attachment", v14).Name = "MagnetAttach"
                end

                p23.Hook.MagnetBeam.Attachment1 = v14:FindFirstChild("MagnetAttach")
                p18.SetTarget(p18, v14)
            end

            local _ = ((if typeof(p22) == "Instance" and p22:IsA("BasePart") then p22.Position else p22) - p19).Magnitude
            local PlayerFromCharacter = game.Players:GetPlayerFromCharacter(p15)
            local v15 = hitboxmodule.createRadius(p23.Position, 5, workspace.Players.Users, "Players", { p15 })

            if #v15 >= 1 then
                for _, v16 in v15 do
                    if v16.Stats.IFrames.Value <= 0 and v13 == false then
                        v13 = true
                        datamanager.AwardPointsAndXP(PlayerFromCharacter, "Limewire", 5, 15, "Landed hook on User")

                        local Weld = Instance.new("Weld", p23)

                        Weld.Part0 = p23
                        Weld.Part1 = v16.HumanoidRootPart
                        p23.Anchored = false

                        local BodyPosition = Instance.new("BodyPosition", p23)

                        BodyPosition.MaxForce = Vector3.new(5E+05, 5E+05, 5E+05)
                        BodyPosition.Position = p23.Position + Vector3.new(0, 5, 0)
                        p15.Stats.Variables.HookVictim.Value = v16
                        task.wait(0.25)
                        BodyPosition:Destroy()
                        Pull(p23, p15, v16)
                    end
                end
            end
        end)

        local v17 = false

        v12.RayHit:Connect(function(_, _, _, p27) -- line: 279
            -- upvalues: p15 (copy), v13 (ref), v17 (ref)
            if v13 == false and v17 == false then
                v17 = true
                Pull(p27, p15)
            end
        end)
        v12.Terminated:Connect(function(_, _, p30) -- line: 288
            -- upvalues: p15 (copy)
            if p30 then
                Pull(p30, p15, nil)
            end
        end)
        v12:Fire(p15.HumanoidRootPart.Position, p17, 300, p16, v1)
        task.wait(0.25)
    end

    script.GomuGomuNoMi.OnServerEvent:Connect(function(p31, p32, p33) -- line: 309
        p31.Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 15
        ThrowHook(p31.Character, p32, p33)
    end)
    script.Leap.OnServerEvent:Connect(function(p34, p35, p36) -- line: 315
        -- upvalues: CraterModule (copy)
        print("Connect1")
        print(p34, p35, game.Players:GetPlayerFromCharacter(p35))

        if p34 ~= game.Players:GetPlayerFromCharacter(p35) then
            return
        end

        print("pass2")

        if p36 ~= nil then
            local v18 = animmodule.LoadAnimation(p35.Humanoid, script:FindFirstChild("Grab"))
            local v19 = animmodule.LoadAnimation(p35.Humanoid, script:FindFirstChild("Grabloop"))
            local v20 = animmodule.LoadAnimation(p35.Humanoid, script:FindFirstChild("Fall"))
            local v21 = animmodule.LoadAnimation(p35.Humanoid, script:FindFirstChild("Fallloop"))
            local v22 = animmodule.LoadAnimation(p35.Humanoid, script:FindFirstChild("Land"))
            local Attachment = Instance.new("Attachment", p35.HumanoidRootPart)
            local LinearVelocity = Instance.new("LinearVelocity", p35.HumanoidRootPart)

            LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
            LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
            LinearVelocity.MaxAxesForce = Vector3.new(1E+06, 1E+06, 1E+06)
            LinearVelocity.Attachment0 = Attachment
            LinearVelocity.VectorVelocity = p35.HumanoidRootPart.CFrame.LookVector * 50
            game:GetService("Debris"):AddItem(LinearVelocity, 0.25)
            game:GetService("Debris"):AddItem(Attachment, 1)

            local clone = script.TPImmune:Clone()
            local clone2 = script.TPImmune:Clone()

            clone.Parent = p35

            if p36:IsDescendantOf(workspace) then
                clone2.Parent = p36
            end

            v18:Play()
            p36.Stats.StunTime.Value = 1

            local v23, v24, v25 = createPosAndOrientation(p35.HRPAttach, p36.HumanoidRootPart)

            p35.HumanoidRootPart.Grab:Play()
            task.delay(0.8, function() -- line: 350
                -- upvalues: v19 (copy), v20 (copy), v21 (copy)
                v19:Play()
                task.wait(1)
                v19:stop()
                v20:Play()
                task.wait(0.4)
                v21:Play()
            end)
            task.wait(0.8)
            p35.HumanoidRootPart.SmokeTrail.Enabled = true
            p35.HumanoidRootPart.Smoke.Enabled = true
            p35.HumanoidRootPart.ExplosionAttach.blast1:Emit(1)
            p35.HumanoidRootPart.ExplosionAttach.leapboom1:Emit(1)
            p35.HumanoidRootPart.ExplosionAttach.fireblast55:Emit(55)
            p35.HumanoidRootPart.ExplosionAttach.fire55:Emit(55)
            p35.HumanoidRootPart.Explosion:Play()
            p35.HumanoidRootPart.FallStart:Play()

            local BodyVelocity = Instance.new("BodyVelocity", p35.HumanoidRootPart)

            BodyVelocity.MaxForce = Vector3.new(1E+05, 1E+05, 1E+05)
            BodyVelocity.Velocity = Vector3.new(0, 200, 0)

            local v26 = false
            local v27

            script.LandCheck:FireClient(p34)
            task.wait(0.1)

            if p36:IsDescendantOf(workspace) then
                setEntireNetworkOwner(p36, p34)
            end

            p35.Head.CanCollide = false

            local connection = script.LandCheck.OnServerEvent:Connect(function(_, p38) -- line: 386
                -- upvalues: v19 (copy), v21 (copy), v22 (copy), v26 (ref), v27 (ref)
                v26 = true
                v21:stop()
                v22:Play()
                task.delay(1, function() -- line: 390
                    -- upvalues: v19 (copy), v21 (copy)
                    v21:stop()
                    v19:stop()
                end)
                v27 = p38
            end)

            game:GetService("Debris"):AddItem(BodyVelocity, 5)

            repeat
                BodyVelocity.Velocity -= Vector3.new(0, 6, 0)

                if p36:IsDescendantOf(workspace) then
                    setEntireNetworkOwner(p36, p34)
                    p36.Stats.StunTime.Value = 1
                end

                for _, child in pairs(p35.Stats.Cooldowns:GetChildren()) do
                    if child.Value <= 3 then
                        child.Value = 3
                    end
                end

                wait()
            until v26 == true or p36 == nil or p35 == nil

            connection:Disconnect()
            BodyVelocity:Destroy()
            debrisservice:AddItem(clone, 0)
            debrisservice:AddItem(clone2, 0)
            debrisservice:AddItem(v23, 0)
            debrisservice:AddItem(v24, 0)
            debrisservice:AddItem(v25, 0)

            local v28 = RaycastParams.new()

            v28.FilterDescendantsInstances = { p35 }
            v28.FilterType = Enum.RaycastFilterType.Exclude

            if v27 then
                CraterModule.Ground(v27.Position, v27.Normal, 10, Vector3.new(3, 3, 3), nil, 10)
                p35.HumanoidRootPart.ExplosionAttach.boom1:Emit(1)
                p35.HumanoidRootPart.ExplosionAttach.crater1:Emit(1)
                p35.HumanoidRootPart.ExplosionAttach.dust50:Emit(50)
            end

            p35.HumanoidRootPart.SmokeTrail.Enabled = false
            p35.HumanoidRootPart.Smoke.Enabled = false
            p35.HumanoidRootPart.FallLand:Play()
            datamanager.AwardPointsAndXP(p34, "Limewire", 9, 30, "LIMEWIRE BUSTER!!!!!")

            if p36:IsDescendantOf(workspace) then
                damagemodule.Damage(p36, 40, p34)
                damagemodule.Stun(p36, 1, 50, p36.HumanoidRootPart.Position - p36.HumanoidRootPart.CFrame.LookVector * 50)
                setEntireNetworkOwner(p36, game.Players:GetPlayerFromCharacter(p36))
            end

            p35.Stats.Cooldowns:FindFirstChild("Hook").Value = 4
        else
            print("nill victim")
        end
    end)
elseif runservice:IsServer() == false then
    script.LandCheck.OnClientEvent:Connect(function() -- line: 451
        local Character = game.Players.LocalPlayer.Character
        local n2 = 0.4
        local v29

        repeat
            task.wait(0.1)

            if n2 <= 0 then
                v29 = workspace:Raycast(Character.HumanoidRootPart.Position, Vector3.new(0, -(Character.Humanoid.HipHeight + 1), 0), rayparams)
            else
                n2 -= 0.1
            end
        until (Character.Humanoid.FloorMaterial ~= Enum.Material.Air or v29 ~= nil) and n2 <= 0

        local v31 = workspace:Raycast(Character.HumanoidRootPart.Position, Vector3.new(0, -10, 0), rayparams)

        script.LandCheck:FireServer(v31)
    end)
    script.GomuGomuNoMi.OnClientEvent:Connect(function(p39, p40) -- line: 471
        local Character = game.Players.LocalPlayer.Character
        local LocalPlayer = game.Players.LocalPlayer

        if p39 ~= "StartGrab" then
            return
        end

        local clone = script.ClickPrompt:Clone()

        clone.Frame.TextLabel.Text = "[GET READY...]"
        clone.Parent = LocalPlayer.PlayerGui

        local v32 = false
        local v33 = false
        local v34 = false
        local connection

        connection = Character.Stats.Variables.HookVictim:GetPropertyChangedSignal("Value"):Connect(function() -- line: 483
            -- upvalues: Character (copy), clone (copy), connection (ref)
            if Character.Stats.Variables.HookVictim.Value ~= nil then
                return
            end

            task.delay(3, function() -- line: 485
                -- upvalues: clone (copy)
                if clone then
                    clone:Destroy()
                end
            end)
            connection:Disconnect()
        end)

        local connection2, connection3

        connection2 = uis.InputBegan:Connect(function(p41) -- line: 497
            -- upvalues: p40 (copy), Character (copy), clone (copy), v32 (ref), v33 (ref), v34 (ref), connection2 (ref), connection3 (ref)
            if p41.UserInputType ~= Enum.UserInputType.MouseButton1 and p41.KeyCode ~= Enum.KeyCode.ButtonR2 then
                return
            end

            if v32 == true then
                script.Leap:FireServer(Character, p40)
                clone.Frame.TextLabel.Text = "[HELL YEAH!]"
                v34 = true
                clone.Frame.Button.Image = "rbxassetid://132212368399679"
            else
                clone.Frame.TextLabel.Text = "[TOO EARLY...]"
                clone.Frame.TextLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
                clone.Frame.Button.Image = "rbxassetid://4463096168"
                v33 = true
                clone.Fail:Play()
            end

            connection2:Disconnect()
            connection3:Disconnect()
        end)
        connection3 = clone.MobileFrame.AttackButton.TouchTap:Connect(function() -- line: 524
            -- upvalues: p40 (copy), Character (copy), clone (copy), v32 (ref), v33 (ref), v34 (ref), connection2 (ref), connection3 (ref)
            if v32 == true then
                script.Leap:FireServer(Character, p40)
                clone.Frame.TextLabel.Text = "[HELL YEAH!]"
                v34 = true
                clone.Frame.Button.Image = "rbxassetid://132212368399679"
            else
                clone.Frame.TextLabel.Text = "[TOO EARLY...]"
                clone.Frame.TextLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
                clone.Frame.Button.Image = "rbxassetid://4463096168"
                v33 = true
                clone.Fail:Play()
            end

            connection2:Disconnect()
            connection3:Disconnect()
        end)

        repeat
            if (Character.HumanoidRootPart.Position - p40.HumanoidRootPart.Position).Magnitude <= 15 and p40 == Character.Stats.Variables.HookVictim.Value then
                v32 = true

                if v33 == false then
                    clone.Alert:Play()
                    clone.Frame.TextLabel.Text = "[NOW!]"
                    clone.Frame.TextLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
                    clone.Frame.Button.ImageColor3 = Color3.fromRGB(0, 255, 0)
                end
            end

            task.wait()
        until v32 == true or Character.Stats.Variables.HookVictim.Value == nil

        if Character.Stats.Variables.HookVictim.Value ~= nil then
            repeat
                wait()
            until Character.Stats.Variables.HookVictim.Value == nil

            if v34 == false then
                if connection2 then
                    connection2:Disconnect()
                    connection3:Disconnect()
                end

                if clone then
                    clone.Frame.TextLabel.Text = "[TOO LATE...]"
                    clone.Frame.TextLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
                    clone.Frame.Button.Image = "rbxassetid://4463096168"
                    v33 = true
                    clone.Fail:Play()
                end
            end
        end
    end)
end

swing = 1

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.3,
        Icon = "rbxassetid://466584773",
        LayoutOrder = 3,
        Name = script.Name,
        Keybind = Enum.KeyCode.R,
        Variables = {
            { "HookAiming", "Bool", false },
            { "HookVictim", "Object", nil },
            { "HookActive", "Bool", false }
        }
    },
    Function = function(p42) -- Function | line: 605
        local Character = p42.Character
        local v35 = false
        local HumanoidRootPart = Character.HumanoidRootPart
        local HookAiming = p42.Character.Stats.Variables.HookAiming
        local connection = Character.Stats.StunTime:GetPropertyChangedSignal("Value"):Connect(function() -- line: 613
            -- upvalues: Character (copy), HookAiming (copy)
            if Character.Stats.StunTime.Value > 0 and HookAiming.Value == true then
                HookAiming.Value = false
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 15
            end
        end)

        if runservice:IsServer() == true then
            if HookAiming.Value == false and Character.Stats.Variables.WingbeatJump.Value == false and Character.Stats.Variables.HookAiming.Value == false then
                HookAiming.Value = true
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 0.5
                Character.Humanoid.AutoRotate = false

                local Highlight = Instance.new("Highlight", Character)

                Highlight.OutlineTransparency = 0
                Highlight.FillTransparency = 0.35
                Highlight.FillColor = Color3.fromRGB(0, 255, 0)
                game:GetService("Debris"):AddItem(Highlight, 0.5)
                task.delay(0.1, function() -- line: 634
                    -- upvalues: Highlight (copy)
                    tweenservice:Create(Highlight, TweenInfo.new(0.25), {
                        FillTransparency = 1,
                        OutlineTransparency = 1
                    }):Play()
                end)
                Character.HumanoidRootPart.Indicator:Play()

                repeat
                    task.wait()
                until HookAiming.Value == false

                if connection then
                    connection:Disconnect()
                end

                Character.Humanoid.AutoRotate = true
            else
                if connection then
                    connection:Disconnect()
                end

                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 3
                HookAiming.Value = false
            end
        elseif runservice:IsServer() == false and HookAiming.Value == false and Character.Stats.Variables.WingbeatJump.Value == false and Character.Stats.Variables.HookAiming.Value == false then
            local track = Character.Humanoid.Animator:LoadAnimation(script.Startup)
            local track2 = Character.Humanoid.Animator:LoadAnimation(script.Idle)
            local track3 = Character.Humanoid.Animator:LoadAnimation(script.Throw)
            local track4 = Character.Humanoid.Animator:LoadAnimation(script.ThrowIdle)
            local track5 = Character.Humanoid.Animator:LoadAnimation(script.Reel)
            local track6 = Character.Humanoid.Animator:LoadAnimation(script.ReelIdle)
            local track7 = Character.Humanoid.Animator:LoadAnimation(script.Catch)

            track:Play()
            task.delay(0.1, function() -- line: 666
                -- upvalues: track2 (copy)
                track2:Play()
            end)

            local connection

            connection = script.GomuGomuNoMi.OnClientEvent:Connect(function(p43) -- line: 672
                -- upvalues: track (copy), track4 (copy), track5 (copy), track6 (copy), track7 (copy), connection (ref)
                if p43 == "Pull" then
                    track4:Stop()
                    track5:Play()
                    task.delay(0.1, function() -- line: 676
                        -- upvalues: track6 (copy)
                        track6:Play()
                    end)
                elseif p43 == "End" then
                    track6:Stop()
                    track4:Stop()
                    track:Stop()
                    track7:Play()
                    connection:Disconnect()
                    connection = nil
                    task.delay(1, function() -- line: 686
                        -- upvalues: track (copy), track4 (copy), track6 (copy)
                        track6:Stop()
                        track4:Stop()
                        track:Stop()
                    end)
                end
            end)

            local function LocalShot(p44) -- line: 694
                -- upvalues: p42 (copy), Character (copy), v35 (ref), HookAiming (copy), track2 (copy), track3 (copy), track4 (copy)
                if not (Character.Stats.Cooldowns:FindFirstChild(script.Name).Value <= 0) or HookAiming.Value ~= true or v35 ~= false then
                    return
                end

                track2:Stop()
                track3:Play()
                task.delay(0.1, function() -- line: 701
                    -- upvalues: track4 (copy)
                    track4:Play()
                end)
                v35 = true

                local HumanoidRootPartPosition = p42.Character.HumanoidRootPart.Position
                local Unit = (p44 - HumanoidRootPartPosition).Unit
                local v36 = workspace:Raycast(HumanoidRootPartPosition, Unit, rayparams)

                if v36 then
                    script.GomuGomuNoMi:FireServer(v36.Position, Unit)
                else
                    script.GomuGomuNoMi:FireServer(p44, Unit)
                end
            end

            local Mouse = game.Players.LocalPlayer:GetMouse()
            local CurrentCamera = workspace.CurrentCamera
            local Direction

            task.delay(0.1, function() -- line: 726
                -- upvalues: p42 (copy), Character (copy), v35 (ref), HumanoidRootPart (copy), HookAiming (copy), track2 (copy), LocalShot (copy), Mouse (copy), CurrentCamera (copy), Direction (ref)
                repeat
                    task.wait()
                until HookAiming.Value == true

                if HookAiming.Value ~= true then
                    return
                end

                v35 = true
                task.delay(0.1, function() -- line: 730
                    -- upvalues: v35 (ref)
                    v35 = false
                end)

                local clone = script.ClickPrompt:Clone()

                clone.Parent = p42.PlayerGui

                local Crosshair = clone.MobileFrame.Crosshair

                coroutine.resume(coroutine.create(function() -- line: 738
                    -- upvalues: clone (copy), Crosshair (copy), p42 (copy), v35 (ref), LocalShot (copy), CurrentCamera (copy), Direction (ref)
                    local _ = p42.Character.Limelock.Muzzle.WorldPosition

                    clone.MobileFrame.AttackButton.TouchTap:Connect(function() -- line: 741
                        -- upvalues: Crosshair (copy), v35 (ref), LocalShot (copy), CurrentCamera (copy), Direction (ref)
                        local AbsolutePosition, AbsoluteSize = Crosshair.AbsolutePosition, Crosshair.AbsoluteSize
                        local v37 = Vector2.new(AbsolutePosition.X + AbsoluteSize.X / 2, AbsolutePosition.Y + AbsoluteSize.Y / 4)
                        local v38 = CurrentCamera:ScreenPointToRay(v37.X, v37.Y, 0)

                        Direction = v38.Direction

                        if v35 == false then
                            LocalShot(v38.Origin + v38.Direction * 500)
                        end
                    end)
                end))
                uis.InputBegan:Connect(function(p45) -- line: 765
                    -- upvalues: Character (copy), v35 (ref), LocalShot (copy), Mouse (copy)
                    if Character.Stats.Variables.HookActive.Value ~= false or p45.UserInputType ~= Enum.UserInputType.MouseButton1 and (p45.KeyCode ~= Enum.KeyCode.ButtonR2 or v35 ~= false) then
                        return
                    end

                    Character.Stats.Variables.HookActive.Value = true
                    LocalShot(Mouse.Hit.Position)
                    task.delay(1, function() -- line: 771
                        -- upvalues: Character (copy)
                        Character.Stats.Variables.HookActive.Value = false
                    end)
                end)

                repeat
                    local _ = p42.Character.Limelock.Muzzle.WorldPosition

                    task.wait()

                    if p42.PlayerGui.LobbyGUI.Device.Value == "Mobile" then
                        local AbsolutePosition, AbsoluteSize = Crosshair.AbsolutePosition, Crosshair.AbsoluteSize
                        local v39 = Vector2.new(AbsolutePosition.X + AbsoluteSize.X / 2, AbsolutePosition.Y + AbsoluteSize.Y / 4)

                        Direction = CurrentCamera:ScreenPointToRay(v39.X, v39.Y, 0).Direction
                        HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))
                    else
                        local HitPosition = Mouse.Hit.Position

                        tweenservice:Create(HumanoidRootPart, TweenInfo.new(0.1), {
                            CFrame = CFrame.lookAt(HumanoidRootPart.Position, (Vector3.new(HitPosition.X, HumanoidRootPart.Position.Y, HitPosition.Z)))
                        }):Play()
                    end
                until HookAiming.Value == false

                track2:Stop()
                clone:Destroy()
            end)
        end
    end
}
