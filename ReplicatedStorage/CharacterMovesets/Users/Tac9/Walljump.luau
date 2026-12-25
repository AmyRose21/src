-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
statusmodule = require(game.ReplicatedStorage.GameModules.StatusEffectIndicators)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

swing = 1
camera = workspace.CurrentCamera
rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.CollisionGroup = "Player"
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes
}

if runservice:IsServer() == true then
    script.RemoteThatDestroysTheGame.OnServerEvent:Connect(function(_, p2, p3) -- line: 20
        if p3 == "CD" then
            p2.Stats.Cooldowns:FindFirstChild(script.Name).Value = 8

            if p2.Stats.Cooldowns:FindFirstChild("Dropkick").Value <= 2 then
                p2.Stats.Cooldowns:FindFirstChild("Dropkick").Value = 2
            end
        elseif p3 == "KickSound" then
            p2.HumanoidRootPart.Wallkick:Play()
            p2.Stats.Variables.AltDropkickReady.Value = true
            p2.Stats.Variables.ClientCheck.Value = true

            local Highlight = Instance.new("Highlight", p2)

            Highlight.Name = "DangerHighlight"
            Highlight.OutlineTransparency = 0
            Highlight.FillTransparency = 1
            Highlight.OutlineColor = Color3.fromRGB(255, 150, 0)
            Highlight.DepthMode = Enum.HighlightDepthMode.Occluded
        elseif p3 == "SwingSound" then
            p2.HumanoidRootPart.WallkickSwing:Play()
        elseif p3 == "DeleteHighlight" then
            p2.Stats.Variables.ClientCheck.Value = false
            p2.Stats.Variables.AltDropkickReady.Value = false

            local DangerHighlight = p2:FindFirstChild("DangerHighlight")

            if DangerHighlight ~= nil then
                DangerHighlight:Destroy()
            end

            p2.Humanoid.WalkSpeed -= 5
            task.delay(1, function() -- line: 47
                -- upvalues: p2 (copy)
                p2.Humanoid.WalkSpeed += 5
            end)
        end
    end)
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.5,
        Icon = "rbxassetid://130600665086049",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.Space,
        Variables = {
            { "AltDropkickReady", "Bool", false },
            { "ClientCheck", "Bool", false }
        }
    },
    Function = function(p4) -- Function | line: 73
        local Character = p4.Character
        local _ = game.ReplicatedStorage.GameData.UserStacks

        if runservice:IsServer() == true then
            return
        end

        Character.Stats.Variables.ClientCheck.Value = false
        coroutine.resume(coroutine.create(function() -- line: 81
            -- upvalues: Character (copy)
            if Character.Humanoid.FloorMaterial ~= Enum.Material.Air then
                return
            end

            local _ = Character.HumanoidRootPart
            local v1 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Swing" .. swing))

            v1:Play()
            script.RemoteThatDestroysTheGame:FireServer(Character, "SwingSound")

            local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

            BodyVelocity.Velocity = Character.HumanoidRootPart.CFrame.LookVector * Character.Humanoid.WalkSpeed + Vector3.new(0, 15, 0)
            BodyVelocity.MaxForce = Vector3.new(50000, 50000, 50000)
            tweenservice:Create(BodyVelocity, TweenInfo.new(0.1), {
                MaxForce = Vector3.new(50000, 0, 50000)
            }):Play()

            local LookVector = Character.HumanoidRootPart.CFrame.LookVector

            script.RemoteThatDestroysTheGame:FireServer(Character, "CD")
            task.wait(0.1)

            local v2 = false
            local Y

            while true do
                local Y2 = Y
                local v3 = v2

                if v2 == false then
                    local v4 = workspace:Raycast(Character.HumanoidRootPart.Position, LookVector * 3, rayparams)

                    if v4 and v2 == false then
                        script.RemoteThatDestroysTheGame:FireServer(Character, "KickSound")
                        BodyVelocity.MaxForce = Vector3.new(50000, 50000, 50000)
                        BodyVelocity.Velocity = v4.Normal * Character.Humanoid.WalkSpeed + Vector3.new(0, 60, 0)
                        tweenservice:Create(BodyVelocity, TweenInfo.new(0.1), {
                            MaxForce = Vector3.new(50000, 0, 50000)
                        }):Play()
                        Y2 = Character.HumanoidRootPart.Position.Y
                        task.wait()
                        Character:SetPrimaryPartCFrame(Character.HumanoidRootPart.CFrame * CFrame.Angles(0, 3.141592653589793, 0))
                        v1:Stop()
                        v3 = true
                        animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Hop")):Play()
                    end
                elseif v2 == true then
                    local _ = (Character.HumanoidRootPart.Position + Character.HumanoidRootPart.Velocity - Character.HumanoidRootPart.Position).Unit

                    if workspace:Raycast(Character.HumanoidRootPart.Position, Character.HumanoidRootPart.Velocity, rayparams) then
                        BodyVelocity.MaxForce = Vector3.new(0, 0, 0)
                    end

                    if Y and Character.HumanoidRootPart.Position.Y <= Y then
                        BodyVelocity.MaxForce = Vector3.new(0, 0, 0)
                    end

                    if Character.HumanoidRootPart:FindFirstChild("FallVelocity") ~= nil then
                        if BodyVelocity ~= nil then
                            BodyVelocity.MaxForce = Vector3.new(0, 0, 0)
                        end

                        game:GetService("Debris"):AddItem(BodyVelocity, 0)
                    end
                end

                task.wait()

                if Character.Humanoid.FloorMaterial == Enum.Material.Air then
                    v2 = v3
                    Y = Y2
                    continue
                end

                break
            end

            game:GetService("Debris"):AddItem(BodyVelocity, 0.1)
            script.RemoteThatDestroysTheGame:FireServer(Character, "DeleteHighlight")
        end))
    end
}
