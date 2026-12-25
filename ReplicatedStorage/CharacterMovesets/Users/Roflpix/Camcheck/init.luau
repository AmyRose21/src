-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 0.1,
        Icon = "rbxassetid://120728087277193",
        LayoutOrder = 1,
        Debounce = 0,
        Name = script.Name,
        Keybind = Enum.KeyCode.E,
        Variables = {
            { "Camcheck", "Bool", false },
            { "SnapshotCD", "Number", 0 }
        }
    },
    Function = function(p1) -- Function | line: 26
        local Character = p1.Character
        local _ = workspace.CurrentCamera

        if runservice:IsServer() ~= true then
            coroutine.resume(coroutine.create(function() -- line: 69
                -- upvalues: p1 (copy), Character (copy)
                if Character.Stats.Variables.Camcheck.Value ~= false then
                    return
                end

                local CurrentCamera = workspace.CurrentCamera

                repeat
                    task.wait()
                until Character.Stats.Variables.Camcheck.Value == true

                p1.CameraMode = Enum.CameraMode.LockFirstPerson

                local v1 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Camcheck"))

                v1:Play()
                p1.PlayerGui.GameGUI.HealthFrame.Visible = false
                p1.PlayerGui.GameGUI.JumpCooldown.Visible = false
                p1.PlayerGui.GameGUI.ObjectiveFrame.Visible = false
                p1.PlayerGui.GameGUI.AllyHealth.Visible = false
                task.wait(0.15)

                repeat
                    task.wait()

                    local v2 = CurrentCamera.ViewportSize / 2
                    local v3 = CurrentCamera:ViewportPointToRay(v2.X, v2.Y, 0)
                    local Direction = v3.Direction

                    if v3.Direction.Y < 0.2 then
                        Direction = Vector3.new(Direction.X, 0.2, Direction.Z)
                    end

                    local v4 = CFrame.lookAt(Character.HumanoidRootPart.Position, Character.HumanoidRootPart.Position + Vector3.new(Direction.X, 0, Direction.Z))

                    Character.HumanoidRootPart.CFrame = v4
                until Character.Stats.Variables.Camcheck.Value == false

                p1.PlayerGui.GameGUI.HealthFrame.Visible = true
                p1.PlayerGui.GameGUI.JumpCooldown.Visible = true
                p1.PlayerGui.GameGUI.ObjectiveFrame.Visible = true
                p1.PlayerGui.GameGUI.AllyHealth.Visible = true
                p1.CameraMode = Enum.CameraMode.Classic
                v1:Stop()
                task.wait(0.15)
            end))

            return
        end

        if Character.Stats.Variables.Camcheck.Value ~= false then
            Character.Stats.Variables.Camcheck.Value = false

            return
        end

        Character.Stats.Variables.Camcheck.Value = true
        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 2
        Character.PowerServer.Regen.Value = 0

        if #game.Teams.Users:GetPlayers() > 1 then
            Character.Stats.Sprinting.Value = false
        end

        task.wait()
        Character.Stats.Sprinting.CanSprintToggle.Value = false

        local clone = script.CamcheckUI:Clone()

        clone.Parent = p1.PlayerGui
        clone.LocalScript.Enabled = true
        task.wait()
        p1.Character.Stats.Variables.SnapshotCD.Value = 100
        tweenservice:Create(p1.Character.Stats.Variables.SnapshotCD, TweenInfo.new(1), {
            Value = 0
        }):Play()
        p1.Character.Face.SurfaceLight.Enabled = true

        repeat
            task.wait()
        until Character.Stats.Variables.Camcheck.Value == false or Character.Humanoid.Health <= 0

        Character.Stats.Variables.Camcheck.Value = false
        p1.Character.Face.SurfaceLight.Enabled = false
        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 7
        clone.LocalScript.Close:FireClient(p1)
        Character.Stats.Sprinting.Value = true
        Character.Stats.Sprinting.CanSprintToggle.Value = true
        game:GetService("Debris"):AddItem(clone, 5)
        Character.PowerServer.Regen.Value = 1
    end
}
