-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
homingcast = require(game.ReplicatedStorage.GameModules.HomingCast)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

local v1 = RaycastParams.new()

v1.FilterType = Enum.RaycastFilterType.Exclude
v1.FilterDescendantsInstances = { workspace }

local v2 = RaycastParams.new()

v2.FilterType = Enum.RaycastFilterType.Exclude
v2.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes,
    workspace.LocalObjects
}

local v3 = homingcast.NewProperties()

v3.MaxDistance = 200
v3.MaxFlyTime = -1
v3.Prediction = false
v3.MaxAngleToLoseTheTarget = 90
v3.HighPrecision = 0
v3.RaysPerMove = 1
v3.RotationSpeed = 100
v3.RayCastParams = v2
v3.CosmeticBulletFolder = workspace.Hitboxes
v3.CosmeticBulletTemplate = script.TentacleEnd

local v4 = homingcast.NewProperties()

v4.MaxDistance = 1500
v4.MaxFlyTime = -1
v4.Prediction = false
v4.MaxAngleToLoseTheTarget = 180
v4.HighPrecision = 0
v4.RaysPerMove = 1
v4.RotationSpeed = 150
v4.RayCastParams = v1
v4.CosmeticBulletFolder = workspace.Hitboxes
v4.CosmeticBulletTemplate = script.Tendril

local v5 = RaycastParams.new()

v5.FilterType = Enum.RaycastFilterType.Exclude
v5.CollisionGroup = "Terminator"

function GetRandomTarget(p1) -- line: 48
    if not (#p1 > 0) then
        return
    end

    local t1 = {}

    for _, v6 in pairs(p1) do
        if v6.Humanoid.Health > 0 and v6.Humanoid:GetAttribute("Escaped") == false then
            table.insert(t1, v6)
        end
    end

    return t1[math.random(1, #t1)].HumanoidRootPart
end

function tweenToMovingPart(p2, p3, p4) -- line: 62
    local CFrame = p2.CFrame
    local elapsed = os.clock()
    local connection

    connection = game:GetService("RunService").Heartbeat:Connect(function() -- line: 66
        -- upvalues: p2 (copy), p3 (copy), p4 (copy), CFrame (copy), elapsed (copy), connection (ref)
        local v8 = math.clamp((os.clock() - elapsed) / p4, 0, 1)

        if p2 and p2.Parent and p3 and p3.Parent then
            p2.CFrame = CFrame:Lerp(p3.CFrame, v8)
        end

        if v8 ~= 1 then
            return
        end

        connection:Disconnect()
        connection = nil
    end)
end

if runservice:IsServer() == true then
    function Pull(p5, p6) -- line: 82
        p5.Tentacle_Pull:Play()
        tweenToMovingPart(p5, p6.UpperTorso, 1)
        task.delay(1, function() -- line: 85
            -- upvalues: p5 (copy)
            p5.Attachment:Destroy()

            if p5:FindFirstChildOfClass("Weld") ~= nil then
                p5:FindFirstChildOfClass("Weld"):Destroy()
            end
        end)
        game:GetService("Debris"):AddItem(p5, 1)
    end

    function CheckNearby(p7) -- line: 94
        local n1 = 25
        local HumanoidRootPart

        for _, child in pairs(workspace.Players.Users:GetChildren()) do
            if (child.HumanoidRootPart.Position - p7).Magnitude <= n1 then
                HumanoidRootPart = child.HumanoidRootPart
                n1 = (child.HumanoidRootPart.Position - p7).Magnitude
            end
        end

        return HumanoidRootPart
    end

    local v9

    script.GetCam.OnServerEvent:Connect(function(p8, p9, p10) -- line: 107
        -- upvalues: v9 (ref)
        if p8 == game.Players:GetPlayerFromCharacter(p10) then
            v9 = p9
        end
    end)

    function FireTentacles(p11) -- line: 113
        -- upvalues: v3 (copy), v9 (ref)
        local v10 = homingcast.new()
        local _ = p11.Stats
        local n2 = 0

        v9 = nil

        local function TentacleCheck(p12, p13) -- line: 121
            -- upvalues: p11 (copy)
            local PlayerFromCharacter = game.Players:GetPlayerFromCharacter(p11)
            local v11 = false

            while v11 == false and p12 ~= nil do
                task.wait()

                local v12 = hitboxmodule.createRadius(p12.Position, 3, workspace.Players.Users, "Players", { p11 })

                if #v12 >= 1 then
                    for _, v14 in v12 do
                        if v14:FindFirstChild("TentacleIframes") == nil and v14.Stats.IFrames.Value <= 0 and v14.Humanoid.Health > 0 and v11 == false then
                            datamanager.AwardPointsAndXP(player, "Jack Noir", 4, 20, "Caught user with Eldritch Tentacles")

                            local BoolValue = Instance.new("BoolValue", v14)

                            BoolValue.Name = "TentacleIframes"
                            game:GetService("Debris"):AddItem(BoolValue, 0.5)
                            p12.Tentacle_Latch:Play()
                            damagemodule.Damage(v14, 1, PlayerFromCharacter, true)

                            local Weld = Instance.new("Weld", p12)

                            Weld.Part0 = p12
                            Weld.Part1 = v14.HumanoidRootPart
                            v11 = true
                            p13.TerminateCast(p13)
                        end
                    end
                end

                if v11 == true or p12 == nil then
                    break
                end
            end
        end

        v10.PositionChanged:Connect(function(p14, p15, p16, _, p18, p19) -- line: 157
            -- upvalues: p11 (copy), n2 (ref), TentacleCheck (copy), v9 (ref)
            if not p19 then
                return
            end

            if p19.Ready.Value == false then
                p19.Ready.Value = true
                TentacleCheck(p19, p14)
            end

            p19.CFrame = CFrame.lookAt(p15, p15 + p16)

            if typeof(p18) ~= "Instance" then
                script.GetCam:FireClient(game.Players:GetPlayerFromCharacter(p11), p15)
                p14.SetTarget(p14, p11.HumanoidRootPart.Position + v9 * 500)
            end

            local v15 = CheckNearby(p15)

            if v15 and typeof(p18) ~= "Instance" then
                p14.SetTarget(p14, v15)
            end

            if p19.Number.Value ~= 0 then
                return
            end

            p19.Number.Value = n2
            task.wait()

            local v16 = p11.UpperTorso:FindFirstChild("Tentacle" .. p19.Number.Value)

            if v16 then
                v16.Attachment1 = p19.Attachment
            end
        end)
        v10.RayHit:Connect(function(_, _, _, p23) -- line: 192
            -- upvalues: p11 (copy)
            if p23 then
                task.wait(0.25)
                Pull(p23, p11)
            end
        end)
        v10.Terminated:Connect(function(_, _, p26) -- line: 200
            -- upvalues: p11 (copy)
            if p26 then
                Pull(p26, p11)
            end
        end)
        workspace.Players.Users:GetChildren()
        script.GetCam:FireClient(game.Players:GetPlayerFromCharacter(p11))

        repeat
            task.wait(0.1)
        until v9 ~= nil

        for _ = 1, 2 do
            n2 += 1
            v10:Fire(p11.HumanoidRootPart.Position, v9, 150, p11.HumanoidRootPart.Position + v9 * 500, v3)
            task.wait(0.25)
        end
    end

    function FireMiles(p27) -- line: 231
        -- upvalues: v4 (copy)
        local v18 = homingcast.new()
        local _ = p27.Stats

        v18.PositionChanged:Connect(function(p28, p29, p30, _, p32, p33) -- line: 237
            -- upvalues: p27 (copy)
            if not (p33 and #game.Teams.Users:GetPlayers() > 0) then
                return
            end

            p33.CFrame = CFrame.lookAt(p29, p29 + p30)

            local Magnitude = (p32.Position - p29).Magnitude

            if Magnitude <= 5 then
                if p33.GrazedTarget.Value == false then
                    p33.GrazedTarget.Value = true
                end
            elseif Magnitude > 5 and p33.GrazedTarget.Value == true then
                p33.GrazedTarget.Value = false

                local v19 = GetRandomTarget(workspace.Players.Users:GetChildren())

                p33.Target.Value = v19
                p28.SetTarget(p28, v19)
            end

            local PlayerFromCharacter = game.Players:GetPlayerFromCharacter(p27)
            local v20 = hitboxmodule.createRadius(p33.Position, 1, workspace.Players.Users, "Players", { p27 })

            if #v20 >= 1 then
                for _, v21 in v20 do
                    if v21:FindFirstChild("Redmilesiframes") == nil then
                        local BoolValue = Instance.new("BoolValue", v21)

                        BoolValue.Name = "Redmilesiframes"
                        game:GetService("Debris"):AddItem(BoolValue, 0.2)

                        if v21.Stats.IFrames.Value <= 0 then
                            local v22 = 10

                            if v21.Humanoid.Health - 10 <= 0 then
                                local PlayerFromCharacter = game.Players:GetPlayerFromCharacter(v21)

                                v22 = if PlayerFromCharacter.PlayerGui.LobbyGUI.SelectedUser.Value == "The Kit" then 10 else PlayerFromCharacter.Humanoid.Health - 1
                            end

                            damagemodule.Damage(v21, v22, PlayerFromCharacter)
                        end
                    end
                end
            end
        end)
        v18.Terminated:Connect(function(_, _, p36) -- line: 281
            if p36 then
                game:GetService("Debris"):AddItem(p36, 10)
            end
        end)

        local _ = p27.HumanoidRootPart.CFrame.LookVector
        local HumanoidRootPartPosition = p27.HumanoidRootPart.Position

        for _ = 1, 3 + math.round(#game.Teams.Users:GetPlayers() / 7 * 6) do
            if p27:FindFirstChild("RedMilesPos", true) then
                HumanoidRootPartPosition = p27:FindFirstChild("RedMilesPos", true).WorldPosition
            end

            v18:Fire(HumanoidRootPartPosition, (p27.HumanoidRootPart.Position + Vector3.new(math.random(-1, 1), math.random(0.2, 1), math.random(-1, 1)) - p27.HumanoidRootPart.Position).Unit, 150, GetRandomTarget(workspace.Players.Users:GetChildren()), v4)
            task.wait(0.25)
        end
    end
elseif runservice:IsServer() == false then
    local CurrentCamera = workspace.CurrentCamera

    player = game.Players.LocalPlayer
    script.GetPlayers.OnClientEvent:Connect(function() -- line: 313
        local t2 = {}

        for _, child in pairs(workspace.Players.Users:GetChildren()) do
            local _, v26 = workspace.CurrentCamera:WorldToScreenPoint(child.HumanoidRootPart.Position)

            if v26 and #workspace.CurrentCamera:GetPartsObscuringTarget({
                workspace.CurrentCamera.CFrame.Position,
                child.HumanoidRootPart.Position
            }, {
                child,
                workspace.Players,
                workspace.GameObjects,
                workspace.LocalObjects,
                workspace.Hitboxes
            }) == 0 then
                table.insert(t2, child)
            end
        end

        local CurrentCamera = workspace.CurrentCamera
        local LookVector = CurrentCamera.CFrame.LookVector

        if LookVector.Y < 0 then
            LookVector = (CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
        end

        script.GetPlayers:FireServer(t2, LookVector)
    end)
    script.GetCam.OnClientEvent:Connect(function(p37) -- line: 333
        -- upvalues: CurrentCamera (copy)
        local LookVector = CurrentCamera.CFrame.LookVector
        local v27 = LookVector

        if LookVector.Y < 0 and (not p37 or not not workspace:Raycast(p37, (Vector3.new(0, -player.Character.Humanoid.HipHeight * 2, 0)))) == true then
            v27 = (CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
        end

        script.GetCam:FireServer(v27, player.Character)
    end)
end

swing = 1

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 1.3,
        Icon = "rbxassetid://107350535666460",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.E,
        Variables = {
            { "RageMeter", "Number", 0 },
            { "RageMeterMax", "Number", 50 }
        }
    },
    Function = function(p38) -- Function | line: 370
        local Character = p38.Character

        if runservice:IsServer() ~= true then
            coroutine.resume(coroutine.create(function() -- line: 465
                -- upvalues: Character (copy)
                if not (Character.Stats.Variables.RageMeter.Value >= Character.Stats.Variables.RageMeterMax.Value) or Character.Stats.Variables.BeheadComboActive.Value ~= false then
                    return
                end

                local FieldOfView = workspace.CurrentCamera.FieldOfView
                local v30 = tweenservice:Create(workspace.CurrentCamera, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
                    FieldOfView = 20
                })
                local v31 = tweenservice:Create(workspace.CurrentCamera, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
                    FieldOfView = 150
                })
                local v32 = tweenservice:Create(workspace.CurrentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                    FieldOfView = FieldOfView
                })

                task.delay(1, function() -- line: 472
                    -- upvalues: v30 (copy)
                    v30:Play()
                end)
                animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("RedMilesStart")):Play()
                task.wait(2.25)
                v30:Cancel()
                v31:Play()

                local clone = script.ColorCorrection:Clone()

                clone.Parent = game.Lighting

                local v33 = tweenservice:Create(clone, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                    Brightness = 0,
                    Saturation = 0,
                    TintColor = Color3.new(1, 1, 1)
                })

                task.delay(0.15, function() -- line: 484
                    -- upvalues: v32 (copy), v33 (copy)
                    v32:Play()
                    v33:Play()
                end)

                local v34 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("RedMilesLoop"))

                v34:Play()
                task.wait(3)
                v34:Stop()
            end))

            return
        end

        if not (Character.Stats.Variables.RageMeter.Value >= Character.Stats.Variables.RageMeterMax.Value) or Character.Stats.Variables.BeheadComboActive.Value ~= false then
            local Highlight = Instance.new("Highlight", Character)

            Highlight.OutlineTransparency = 0
            Highlight.FillTransparency = 0.35
            Highlight.FillColor = Color3.fromRGB(255, 0, 0)
            game:GetService("Debris"):AddItem(Highlight, 0.3)
            task.delay(0.1, function() -- line: 454
                -- upvalues: Highlight (copy)
                tweenservice:Create(Highlight, TweenInfo.new(0.15), {
                    FillTransparency = 1,
                    OutlineTransparency = 1
                }):Play()
            end)
            Character.HumanoidRootPart.Indicator2:Play()
            task.wait(0.5)
            Character.HumanoidRootPart.Tentacle_Cast:Play()
            FireTentacles(Character)
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 15
        else
            datamanager.AwardPointsAndXP(p38, "Jack Noir", 10, 30, "Activated Red Miles")
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 20
            Character.Stats.Variables.RageMeter.Value = 0

            local BodyPosition = Instance.new("BodyPosition", Character.HumanoidRootPart)

            BodyPosition.Position = Character.HumanoidRootPart.Position

            local HumanoidRootPartPosition = Character.HumanoidRootPart.Position

            BodyPosition.MaxForce = Vector3.new(50000, 50000, 50000)

            local v35 = Character:FindFirstChild("RedMilesPos", true)

            for _, player in pairs(game.Players:GetPlayers()) do
                if player.Team ~= game.Teams.Lobby then
                    local clone = script.RedMilesAnimation:Clone()

                    clone.Parent = player.PlayerGui
                    clone.PlayAnim:FireClient(player)
                    game:GetService("Debris"):AddItem(clone, 11)
                end
            end

            for _, child in pairs(Character.Stats.Cooldowns:GetChildren()) do
                if child.Value <= 5 then
                    child.Value = 5
                end
            end

            Character.Stats.IFrames.Value = 5
            task.delay(0.25, function() -- line: 399
                -- upvalues: Character (copy)
                Character.HumanoidRootPart.MilesStab:Play()
                Character.ChestSword.Transparency = 0
                Character.ChestSword.Outline.Transparency = 0
                Character.Sword.Transparency = 1
                Character.Sword.Outline.Transparency = 1
            end)
            task.delay(0.5, function() -- line: 406
                -- upvalues: Character (copy), BodyPosition (copy), v35 (copy)
                BodyPosition.Position = Character.HumanoidRootPart.Position + Vector3.new(0, 25, 0)
                Character.HumanoidRootPart.MilesLeap:Play()
                Character.HumanoidRootPart.MilesCast1:Play()
                Character.HumanoidRootPart.MilesCast2:Play()
                Character.HumanoidRootPart.MilesCast3:Play()
                v35.In.Enabled = true
            end)
            task.wait(2.25)
            v35.In.Enabled = false
            v35.Out.Enabled = true
            coroutine.resume(coroutine.create(function() -- line: 417
                -- upvalues: Character (copy)
                local Part = Instance.new("Part", workspace)

                Part.Size = Vector3.new(0.01, 0.01, 0.01)
                Part.CanCollide = false
                Part.Anchored = true
                Part.Position = Character:FindFirstChild("RedMilesPos", true).WorldPosition
                Part.Transparency = 1

                local clone = Character.HumanoidRootPart.MilesCast4:Clone()

                clone.Parent = Part
                clone:Play()

                local clone2 = Character.HumanoidRootPart.MilesAmbience:Clone()

                clone2.Parent = Part
                clone2:Play()
                game:GetService("Debris"):AddItem(Part, clone2.TimeLength)
                FireMiles(Character)
            end))
            task.wait(2.5)

            for _, child in pairs(Character.Stats.Cooldowns:GetChildren()) do
                if child.Value <= 4 then
                    child.Value = 4
                end
            end

            v35.Out.Enabled = false
            BodyPosition.Position = HumanoidRootPartPosition
            game:GetService("Debris"):AddItem(BodyPosition, 2)
            Character.ChestSword.Transparency = 1
            Character.ChestSword.Outline.Transparency = 1
            Character.Sword.Transparency = 0
            Character.Sword.Outline.Transparency = 0
        end
    end
}
