-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
uis = game:GetService("UserInputService")
lootpool = require(script.LootPool)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.CollisionGroup = "Player"
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes,
    workspace.GameObjects
}
laserparams = RaycastParams.new()
laserparams.FilterType = Enum.RaycastFilterType.Exclude
laserparams.FilterDescendantsInstances = {
    workspace.Players.Users,
    workspace.Hitboxes,
    workspace.LocalObjects
}

local t1 = {
    Dirt = "rbxassetid://95459054882777",
    Stone = "rbxassetid://92803667555468",
    Iron = "rbxassetid://388003730",
    Gold = "rbxassetid://122091851",
    Diamond = "rbxassetid://5396931907"
}
local t2 = {
    Wood = {
        MineRate = 1,
        SlowTime = 0.8,
        DashMult = 1
    },
    Stone = {
        MineRate = 1.05,
        SlowTime = 1.3,
        DashMult = 1.5
    },
    Iron = {
        MineRate = 1.1,
        StunTime = 1.2,
        DashMult = 2
    },
    Gold = {
        MineRate = 1.3,
        SlowTime = 1.6,
        DashMult = 2.5
    },
    Diamond = {
        MineRate = 1.2,
        StunTime = 1.6,
        DashMult = 2.5
    }
}
local t3 = { "Dirt", "Stone", "Iron", "Gold", "Diamond" }

function Iterate(p1) -- line: 71
    -- upvalues: t3 (copy)
    local v1

    for _, v2 in pairs(t3) do
        if v1 == nil and p1:FindFirstChild(v2).Value > 0 then
            v1 = v2
        end
    end

    return v1
end

function ApplySlowness(p2, p3) -- line: 83
    if p2:FindFirstChild("Slowness") ~= nil then
        p2.Slowness.Timer.Value = p3

        return
    end

    local clone = script.Slowness:Clone()
    local v3 = p3 - 0.1 * (game.ReplicatedStorage.GameData.UserStacks:FindFirstChild("Crafter").Value - 1)

    clone.Parent = p2
    clone.Timer.Value = v3
    clone.Enabled = true
end

return {
    Stats = {
        Name = "Tool",
        Mouse1 = false,
        Icon = "rbxassetid://8046000698",
        LayoutOrder = 3,
        Cooldown = 5,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "Mining", "Bool", false },
            { "ToolUse", "Bool", false },
            { "UtilityDeb", "Bool", false },
            { "UIOpen", "Bool", false },
            { "ToolTier", "String", "Wood" },
            { "Utility", "String", "None" },
            { "SwordCD", "Number", 0 },
            { "UtilityCD", "Number", 0 }
        }
    },
    Function = function(p4) -- Function | line: 121
        -- upvalues: t1 (copy), t2 (copy)
        local Character = p4.Character
        local Value = Character.Stats.Variables.CurrentTool.Value
        local UserStacks = game.ReplicatedStorage.GameData.UserStacks

        if Character.Stats.Variables.UIOpen.Value == false then
            if Value == "Sword" then
                if runservice:IsServer() == true then
                    local v4 = t2[Character.Stats.Variables.ToolTier.Value]

                    Character.Stats.IFrames.Value = 0.8
                    require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).AddStatusEffectIndicator(game.Players:GetPlayerFromCharacter(Character), "Invulnerable", "rbxassetid://11322093465", 1.2)

                    if Character.Stats.Variables.ToolTier.Value == "Gold" then
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 18
                    else
                        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 23
                    end

                    local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

                    task.delay(0.16, function() -- line: 138
                        -- upvalues: p4 (copy), Character (copy), UserStacks (copy), v4 (copy), BodyVelocity (copy)
                        BodyVelocity.MaxForce = Vector3.new(0, 0, 0)
                        Character.HumanoidRootPart:FindFirstChild("Swing"):Play()
                        BodyVelocity.MaxForce = Vector3.new(5E+05, 0, 5E+05)
                        BodyVelocity.Velocity = Character.HumanoidRootPart.CFrame.LookVector * Character.Humanoid:GetAttribute("RunSpeed") * v4.DashMult
                        Character.Humanoid.AutoRotate = false

                        local v5 = hitboxmodule.createHitbox(p4, Vector3.new(5, 4, 6), CFrame.new((Vector3.new(0, 0, -1.25))), 20)

                        if not v5 then
                            return
                        end

                        Character.Tools.Sword.Hit:Play()
                        datamanager.AwardPointsAndXP(p4, "Crafter", 5, 20, "Hit the terminator")

                        if v4.StunTime then
                            local v6 = v4.StunTime - 0.1 * (UserStacks:FindFirstChild("Crafter").Value - 1)

                            damagemodule.Stun(v5.Parent, v6, 5, p4.Character.HumanoidRootPart.Position, p4)

                            if v5.Parent.Parent == workspace.Players.Zombies then
                                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value /= 2
                            end
                        end

                        if v4.SlowTime then
                            ApplySlowness(v5.Parent, v4.SlowTime)
                        end

                        local t5 = {}

                        for v7, v8 in pairs(lootpool[Character.Stats.Variables.ToolTier.Value]) do
                            for _ = 1, v8 do
                                table.insert(t5, v7)
                            end
                        end

                        for _ = 1, 10 do
                            local v9 = t5[math.random(1, #t5)]

                            Character.InventoryServer:FindFirstChild(v9).Value += 1
                        end
                    end)
                    task.wait(0.5)
                    tweenservice:Create(BodyVelocity, TweenInfo.new(0.5), {
                        MaxForce = Vector3.new(0, 0, 0),
                        Velocity = Character.HumanoidRootPart.CFrame.LookVector * Character.Humanoid.WalkSpeed / 2
                    }):Play()
                    Character.Humanoid.AutoRotate = true
                    game:GetService("Debris"):AddItem(BodyVelocity, 0.5)
                else
                    Character.Humanoid.Animator:LoadAnimation(script.SwordSwing):Play()
                end
            elseif Value == "Pickaxe" then
                if runservice:IsServer() == true then
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 1

                    if Character.Stats.Variables.Mining.Value == false then
                        Character.Stats.Variables.Mining.Value = true

                        local track = Character.Humanoid.Animator:LoadAnimation(script.Mine)

                        track:Play()
                        track:AdjustSpeed(t2[Character.Stats.Variables.ToolTier.Value].MineRate)

                        local n1 = 0

                        track.KeyframeReached:Connect(function() -- line: 202
                            -- upvalues: Character (copy), n1 (ref)
                            local v10 = math.random(1, 3)

                            n1 += 1
                            Character.HumanoidRootPart.MiningCracks.crack:Emit(1)
                            Character.Tools.Pickaxe["Mine" .. v10]:Play()
                        end)

                        if #game.Teams.Users:GetPlayers() > 1 then
                            Character.Stats.Sprinting.Value = false
                            task.wait()
                            Character.Stats.Sprinting.CanSprintToggle.Value = false
                        end

                        local t6 = {}
                        local n2 = 0

                        for v11, v12 in pairs(lootpool[Character.Stats.Variables.ToolTier.Value]) do
                            for _ = 1, v12 do
                                table.insert(t6, v11)
                            end
                        end

                        repeat
                            task.wait()

                            if n1 >= 1 then
                                local v13 = t6[math.random(1, #t6)]

                                if (not (Character.InventoryServer.Total.Value >= 64) or Iterate(Character.InventoryServer) ~= v13) == true then
                                    if v13 == "Diamond" or v13 == "Gold" then
                                        Character.Tools.Pickaxe.Success:Play()
                                    end

                                    Character.InventoryServer:FindFirstChild(v13).Value += 1
                                end

                                Character.Tools.Pickaxe.Pickup:Play()
                                Character.HumanoidRootPart.MiningCracks.material.Texture = t1[v13]
                                Character.HumanoidRootPart.MiningCracks.material:Emit(1)
                                n1 = 0
                                n2 = 0
                            end
                        until Character.Stats.Variables.Mining.Value == false or Character.Humanoid.Health <= 0

                        track:Stop()
                        Character.Stats.Sprinting.Value = true
                        Character.Stats.Sprinting.CanSprintToggle.Value = true
                    else
                        Character.Stats.Variables.Mining.Value = false
                    end
                end
            elseif Value == "Utility" then
                local v14
                local v15 = Character:WaitForChild("Stats", 1e999)
                local ToolUse = v15.Variables.ToolUse
                local v16 = false

                if runservice:IsServer() == true then
                    if ToolUse.Value == false then
                        ToolUse.Value = true
                        v15.Cooldowns:FindFirstChild(script.Name).Value = 0.5
                    elseif ToolUse.Value == true then
                        ToolUse.Value = false
                        v15.Cooldowns:FindFirstChild(script.Name).Value = 5
                    end

                    script.DontMineAtNight.OnServerEvent:Connect(function(p5, p6, p7) -- line: 274
                        -- upvalues: p4 (copy), Character (copy), v15 (copy), ToolUse (copy)
                        if p4 ~= p5 or v15.Variables.UtilityDeb.Value ~= false then
                            return
                        end

                        v15.Variables.UtilityDeb.Value = true
                        Character.Stats.Variables:FindFirstChild("UtilityCD").Value = 29
                        tweenservice:Create(Character.Stats.Variables:FindFirstChild("UtilityCD"), TweenInfo.new(Character.Stats.Variables:FindFirstChild("UtilityCD").Value, Enum.EasingStyle.Linear), {
                            Value = 0
                        }):Play()
                        task.delay(5, function() -- line: 284
                            -- upvalues: v15 (copy)
                            v15.Variables.UtilityDeb.Value = false
                        end)
                        animmodule.LoadAnimation(Character.Humanoid, script.UtilityUse):Play()

                        local clone = game.ServerStorage.CharacterFolders.Users.Crafter.UtilityModels:FindFirstChild(Character.Stats.Variables.Utility.Value).Placeable:Clone()

                        clone.Parent = workspace.GameObjects
                        clone:SetPrimaryPartCFrame(p6 + p7, Character.HumanoidRootPart.Position)
                        clone:FindFirstChild("Particle", true):Emit(1000)
                        clone:FindFirstChild("PlaceSound", true):Play()
                        ToolUse.Value = false

                        if v15.Variables.Utility.Value == "Dirt Barrier" then
                            local t7 = {}

                            for _, child in ipairs(clone:GetChildren()) do
                                if tonumber(child.Name) then
                                    table.insert(t7, child)
                                end
                            end

                            table.sort(t7, function(p8, p9) -- line: 309
                                return tonumber(p8.Name) < tonumber(p9.Name)
                            end)
                            task.spawn(function() -- line: 313
                                -- upvalues: clone (copy), t7 (copy)
                                for _, v18 in ipairs(t7) do
                                    if v18:IsA("BasePart") then
                                        v18.PlaceSound.PlaybackSpeed = math.random(900, 1100) / 1000
                                        v18.PlaceSound:Play()

                                        for _, child in pairs(v18:GetChildren()) do
                                            if child:IsA("Texture") then
                                                child.Transparency = 0
                                            end
                                        end

                                        v18.Transparency = 0
                                    end

                                    task.wait(0.06)
                                end

                                task.wait(5)

                                for _, v19 in ipairs(t7) do
                                    if v19:IsA("BasePart") then
                                        v19.PlaceSound.PlaybackSpeed = math.random(800, 1000) / 1000
                                        v19.PlaceSound:Play()
                                        v19.Particle:Emit(5)

                                        for _, child in pairs(v19:GetChildren()) do
                                            if child:IsA("Texture") then
                                                child.Transparency = 1
                                            end
                                        end

                                        v19.Transparency = 1
                                    end

                                    v19.CanCollide = false
                                    v19.CanQuery = false
                                    v19.CanTouch = false
                                    task.wait(0.06)
                                end

                                game:GetService("Debris"):AddItem(clone, 1)
                            end)
                        elseif v15.Variables.Utility.Value == "Stone Wall" then
                            local t8 = {}

                            for _, child in ipairs(clone:GetChildren()) do
                                if tonumber(child.Name) then
                                    table.insert(t8, child)
                                end
                            end

                            table.sort(t8, function(p10, p11) -- line: 359
                                return tonumber(p10.Name) < tonumber(p11.Name)
                            end)
                            task.spawn(function() -- line: 363
                                -- upvalues: clone (copy), t8 (copy)
                                for _, v21 in ipairs(t8) do
                                    if v21:IsA("BasePart") then
                                        v21.PlaceSound.PlaybackSpeed = math.random(900, 1100) / 1000
                                        v21.PlaceSound:Play()

                                        for _, child in pairs(v21:GetChildren()) do
                                            if child:IsA("Texture") then
                                                child.Transparency = 0
                                            end
                                        end

                                        v21.Transparency = 0
                                    end

                                    task.wait(0.06)
                                end

                                task.wait(5)

                                for _, v22 in ipairs(t8) do
                                    if v22:IsA("BasePart") then
                                        v22.PlaceSound.PlaybackSpeed = math.random(800, 1000) / 1000
                                        v22.PlaceSound:Play()
                                        v22.Particle:Emit(5)

                                        for _, child in pairs(v22:GetChildren()) do
                                            if child:IsA("Texture") then
                                                child.Transparency = 1
                                            end
                                        end

                                        v22.Transparency = 1
                                    end

                                    v22.CanCollide = false
                                    v22.CanQuery = false
                                    v22.CanTouch = false
                                    task.wait(0.06)
                                end

                                clone.Barrier.CanCollide = false
                                clone.Barrier.CanQuery = false
                                game:GetService("Debris"):AddItem(clone, 1)
                            end)
                        elseif v15.Variables.Utility.Value == "Minecart" then
                            local BodyVelocity = Instance.new("BodyVelocity", clone.Core)

                            BodyVelocity.MaxForce = Vector3.new(5E+05, 0, 5E+05)
                            BodyVelocity.Velocity = p7 * 15

                            local BodyGyro = Instance.new("BodyGyro", clone.Core)

                            BodyGyro.MaxTorque = Vector3.new(5E+05, 5E+05, 5E+05)
                            BodyGyro.CFrame = p6
                            clone.Collide.Minecart:Play()
                            clone.Core:SetNetworkOwner(p4)
                            task.delay(0.01, function() -- line: 413
                                -- upvalues: clone (copy), BodyVelocity (copy), BodyGyro (copy), p4 (copy), Character (copy)
                                local v23
                                local v24 = false
                                local n3 = 0
                                local WeldConstraint
                                local n4 = 3
                                local v25 = false
                                local Position = clone.Core.Position
                                local v26 = 0

                                repeat
                                    task.wait(0.1)
                                    n3 += 1

                                    if v24 == false then
                                        coroutine.resume(coroutine.create(function() -- line: 429
                                            -- upvalues: v23 (ref), v24 (ref), n3 (ref), WeldConstraint (ref), n4 (ref), clone (copy), p4 (copy)
                                            local v27 = hitboxmodule.createHitbox(p4, Vector3.new(5, 4.25, 5.5), clone.Collide.CFrame, 2, true)

                                            if not v27 or v24 ~= false then
                                                return
                                            end

                                            n4 = 7
                                            clone.Collide.Hit:Play()
                                            v24 = true
                                            datamanager.AwardPointsAndXP(p4, "Crafter", 7, 25, "Hit the terminator with Minecart")

                                            if v27.Parent:FindFirstChild("DemonForm") then
                                                damagemodule.Stun(v27.Parent, 2, 10, p4.Character.HumanoidRootPart.Position, p4)
                                            else
                                                n3 /= 2
                                                v23 = v27
                                                v23.Parent:SetPrimaryPartCFrame(clone.Core.CFrame)
                                                WeldConstraint = Instance.new("WeldConstraint", clone.Core)
                                                WeldConstraint.Name = "HRPWeld"
                                                WeldConstraint.Part0 = clone.Core
                                                WeldConstraint.Part1 = v23.Parent.HumanoidRootPart
                                                clone.Core:SetNetworkOwner(game.Players:GetPlayerFromCharacter(v23.Parent))
                                            end
                                        end))
                                    end

                                    if (clone.Core.Position - Position).Magnitude < 0.1 then
                                        v26 += 1
                                    else
                                        v26 = 0
                                    end

                                    if v26 >= 10 then
                                        v25 = true
                                    end

                                    Position = clone.Core.Position

                                    if v23 ~= nil then
                                        v23.Parent.Stats.StunTime.Value = 1
                                    end

                                    if n3 > 5 and workspace:Raycast(clone.Core.GroundDetect.WorldPosition, clone.Core.GroundDetect.WorldCFrame.LookVector * n4, rayparams) then
                                        v25 = true
                                    end

                                    if n3 >= 50 then
                                        v25 = true
                                    end
                                until v25 == true or n3 >= 50 or Character.Humanoid.Health <= 0

                                if clone.Core:FindFirstChild("HRPWeld") then
                                    clone.Core.HRPWeld:Destroy()
                                end

                                if v23 ~= nil then
                                    damagemodule.Stun(v23.Parent, 0.5, 0, p4.Character.HumanoidRootPart.Position, p4)
                                end

                                BodyVelocity:Destroy()
                                BodyGyro:Destroy()
                                clone.Collide.Crash:Play()
                                clone.Collide.Minecart:Stop()
                                game:GetService("Debris"):AddItem(clone, 5)
                            end)
                        end

                        task.wait()
                        v15.Cooldowns:FindFirstChild(script.Name).Value = 3
                        game:GetService("Debris"):AddItem(Character.Tools.Utility:FindFirstChild("Handheld"), 0.02)
                        Character.Stats.Variables.Utility.Value = "None"
                        Character.Stats.Variables.PreviousTool.Value = "Utility"
                        Character.Stats.Variables.CurrentTool.Value = "Pickaxe"
                        Character.Tools:FindFirstChild("Pickaxe").Transparency = 0
                    end)
                    Character.Humanoid.WalkSpeed -= 7

                    repeat
                        if Character.Humanoid.Health <= 0 then
                            ToolUse.Value = false
                        end

                        task.wait()
                    until ToolUse.Value == false or Character.Humanoid.Health <= 0

                    Character.Humanoid.WalkSpeed += 7
                elseif runservice:IsServer() == false then
                    local v28 = animmodule.LoadAnimation(Character.Humanoid, script.UtilityPrepare)

                    v14 = game.Players.LocalPlayer:GetMouse()

                    local CurrentCamera = workspace.CurrentCamera
                    local v29

                    local function BlockPlace() -- line: 530
                        -- upvalues: Character (copy), v15 (copy), ToolUse (copy), v16 (ref)
                        if v15.Cooldowns:FindFirstChild(script.Name).Value <= 0 and ToolUse.Value == true and v16 == false then
                            v16 = true
                            script.DontMineAtNight:FireServer(Character.HumanoidRootPart.CFrame, Character.HumanoidRootPart.CFrame.LookVector * 5)
                        end
                    end

                    task.delay(0.01, function() -- line: 539
                        -- upvalues: p4 (copy), Character (copy), v14 (ref), ToolUse (copy), v16 (ref), v28 (copy), CurrentCamera (copy), v29 (ref), BlockPlace (copy)
                        repeat
                            task.wait()
                        until ToolUse.Value == true

                        if ToolUse.Value ~= true then
                            return
                        end

                        v16 = true
                        task.delay(0.01, function() -- line: 543
                            -- upvalues: v16 (ref)
                            v16 = false
                        end)
                        Character.Humanoid.AutoRotate = false
                        v28:Play()

                        local clone = script.ClickPrompt:Clone()

                        clone.Parent = p4.PlayerGui

                        local HumanoidRootPart = Character.HumanoidRootPart

                        uis.InputBegan:Connect(function(p12) -- line: 552
                            -- upvalues: v16 (ref), BlockPlace (copy)
                            if p12.UserInputType == Enum.UserInputType.MouseButton1 or p12.KeyCode == Enum.KeyCode.ButtonR2 and v16 == false then
                                BlockPlace()
                            end
                        end)
                        coroutine.resume(coroutine.create(function() -- line: 559
                            -- upvalues: clone (copy), BlockPlace (copy)
                            clone.MobileFrame.AttackButton.TouchTap:Connect(function() -- line: 560
                                -- upvalues: BlockPlace (copy)
                                BlockPlace()
                            end)
                        end))

                        repeat
                            task.wait()

                            if p4.PlayerGui.LobbyGUI.Device.Value == "Mobile" then
                                local v30 = CurrentCamera.ViewportSize / 2
                                local v31 = CurrentCamera:ViewportPointToRay(v30.X, v30.Y, 0)

                                v29 = v31.Direction

                                if v31.Direction.Y < 0.2 then
                                    v29 = Vector3.new(v29.X, 0.2, v29.Z)
                                end

                                HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(v29.X, 0, v29.Z))
                            else
                                local HitPosition = v14.Hit.Position

                                tweenservice:Create(HumanoidRootPart, TweenInfo.new(0.1), {
                                    CFrame = CFrame.lookAt(HumanoidRootPart.Position, (Vector3.new(HitPosition.X, HumanoidRootPart.Position.Y, HitPosition.Z)))
                                }):Play()
                            end
                        until ToolUse.Value == false or Character.Humanoid.Health <= 0

                        v28:Stop()
                        Character.Humanoid.AutoRotate = true
                        clone:Destroy()
                    end)
                end
            end
        end
    end
}
