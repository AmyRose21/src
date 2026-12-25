-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
uis = game:GetService("UserInputService")
require(game.ReplicatedStorage.GameModules.OldRobloxExplosionReplaceLater)

local CraterModule = require(game.ReplicatedStorage.GameModules.CraterModule)

indicatormodule = require(game.ReplicatedStorage.GameModules.IndicatorModule)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

camera = workspace.CurrentCamera
rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude

local track, track2, track3

if runservice:IsServer() then
    script.MightAswellJump.OnServerEvent:Connect(function(p1, p2, p3) -- line: 29
        -- upvalues: CraterModule (copy)
        if p2 ~= p1.Character or p2.Stats.Variables:FindFirstChild("Aiming").Value ~= false or p2.Stats.Variables:FindFirstChild("HookAiming").Value ~= false then
            return
        end

        if p3 == 1 then
            p2.HumanoidRootPart.SmokeTrail.Enabled = true
            p2.HumanoidRootPart.Smoke.Enabled = true
            p2.HumanoidRootPart.ExplosionAttach.blast1:Emit(1)
            p2.HumanoidRootPart.ExplosionAttach.leapboom1:Emit(1)
            p2.HumanoidRootPart.ExplosionAttach.fireblast55:Emit(55)
            p2.HumanoidRootPart.ExplosionAttach.fire55:Emit(55)
            p2.HumanoidRootPart.Explosion:Play()
            p2.HumanoidRootPart.FallStart:Play()
        elseif p3 == 2 then
            local v1 = hitboxmodule.createHitbox(p1, Vector3.new(15, 5, 15), CFrame.new((Vector3.new(0, -2, 0))), 15, false, nil, true)

            if v1 then
                for _, v2 in v1 do
                    datamanager.AwardPointsAndXP(p1, "Limewire", 4, 15, "Landed on user with Torrential Leap")
                    damagemodule.Damage(v2.Parent, 25, p1)
                    damagemodule.Stun(v2.Parent, 1, 75, p2.HumanoidRootPart.Position)
                end
            end

            p2.Head.CanCollide = false

            local v3 = RaycastParams.new()

            v3.FilterDescendantsInstances = { p2 }
            v3.FilterType = Enum.RaycastFilterType.Exclude

            local v4 = workspace:Raycast(p2.HumanoidRootPart.Position, Vector3.new(0, -10, 0), v3)

            if v4 then
                CraterModule.Ground(v4.Position, v4.Normal, 10, Vector3.new(3, 3, 3), nil, 10)
                p2.HumanoidRootPart.ExplosionAttach.boom1:Emit(1)
                p2.HumanoidRootPart.ExplosionAttach.crater1:Emit(1)
                p2.HumanoidRootPart.ExplosionAttach.dust50:Emit(50)
            end

            p2.HumanoidRootPart.SmokeTrail.Enabled = false
            p2.HumanoidRootPart.Smoke.Enabled = false
            p2.Stats.Variables.WingbeatJump.Value = false

            for _, child in pairs(p2.Stats.Cooldowns:GetChildren()) do
                if child.Value <= 1 then
                    child.Value = 1
                end
            end
        end
    end)
end

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.1,
        Icon = "rbxassetid://12523386777",
        LayoutOrder = 4,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q,
        Variables = { { "WingbeatJump", "Bool", false } }
    },
    Function = function(p4) -- Function | line: 95
        -- upvalues: track (ref), track2 (ref), track3 (ref)
        local Character = p4.Character
        local Stats = Character.Stats

        rayparams.FilterDescendantsInstances = {
            workspace.Players,
            workspace.Hitboxes,
            workspace.LocalObjects,
            Character
        }

        if runservice:IsServer() == true then
            if Character.Stats.Variables:FindFirstChild("Aiming").Value == false and Character.Stats.Variables:FindFirstChild("HookAiming").Value == false then
                Stats.Cooldowns:FindFirstChild(script.Name).Value = 17
                Character.Stats.Variables.WingbeatJump.Value = true
            end
        elseif Character.Stats.Variables:FindFirstChild("Aiming").Value == false and Character.Stats.Variables:FindFirstChild("HookAiming").Value == false then
            coroutine.resume(coroutine.create(function() -- line: 109
                -- upvalues: Character (copy), track (ref), track2 (ref), track3 (ref)
                task.wait()

                local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

                BodyVelocity.MaxForce = Vector3.new(50000, 0, 50000)
                BodyVelocity.Velocity = Vector3.new(0, 0, 0)
                track2 = Character.Humanoid.Animator:LoadAnimation(script.Prepare)
                track = Character.Humanoid.Animator:LoadAnimation(script.Leap)
                track3 = Character.Humanoid.Animator:LoadAnimation(script.Land)
                track2:Play()
                task.delay(0.33, function() -- line: 121
                    -- upvalues: Character (copy), track (ref), track2 (ref)
                    track2:Stop()
                    track:Play()
                    script.MightAswellJump:FireServer(Character, 1)
                end)
                task.wait(0.33)

                local v5 = camera.ViewportSize / 2
                local v6 = camera:ViewportPointToRay(v5.X, v5.Y, 0)
                local Direction = v6.Direction
                local HumanoidRootPart = Character.HumanoidRootPart

                if v6.Direction.Y < 0.2 then
                    Direction = Vector3.new(Direction.X, 0.2, Direction.Z)
                end

                HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))
                BodyVelocity.Velocity = Direction * 120 + Vector3.new(0, 120, 0)
                BodyVelocity.MaxForce = Vector3.new(50000, 50000, 50000)
                Character.Humanoid.AutoRotate = false
                HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))

                local t1 = {}

                for _, child in pairs(workspace.Players.Users:GetChildren()) do
                    table.insert(t1, (indicatormodule.Indicate(child, Color3.fromRGB(255, 255, 255))))
                end

                task.wait(0.1)

                local n1 = 0.4
                local v8

                repeat
                    BodyVelocity.Velocity = BodyVelocity.Velocity - (Vector3.new(0, 6, 0) - Vector3.new(Character.Humanoid.MoveDirection.X, 0, Character.Humanoid.MoveDirection.Z) * 2.5)

                    if n1 <= 0 then
                        v8 = workspace:Raycast(Character.HumanoidRootPart.Position, Vector3.new(0, -Character.Humanoid.HipHeight, 0), rayparams)
                    else
                        n1 -= 0.1
                    end

                    wait()
                until (Character.Humanoid.FloorMaterial ~= Enum.Material.Air or v8 ~= nil) and n1 <= 0

                for _, v10 in t1 do
                    indicatormodule.Destroy(v10)
                end

                Character.Humanoid.AutoRotate = true
                track:Stop()
                script.MightAswellJump:FireServer(Character, 2)
                Character.HumanoidRootPart.FallStart:Stop()
                Character.HumanoidRootPart.FallLand:Play()
                track3:Play()
                BodyVelocity.Velocity = Vector3.new(0, 0, 0)
                BodyVelocity.MaxForce = Vector3.new(50000, 0, 50000)
                task.wait(0.7)
                BodyVelocity:Destroy()
            end))
        end
    end
}
