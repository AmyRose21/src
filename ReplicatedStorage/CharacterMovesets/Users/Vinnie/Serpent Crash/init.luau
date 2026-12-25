-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

function Swing(_) -- line: 12
end

return {
    Stats = {
        Name = "Serpent Crash",
        Mouse1 = false,
        Icon = "rbxassetid://13050670424",
        Cooldown = 5,
        Debounce = 2.5,
        LayoutOrder = 1,
        Keybind = Enum.KeyCode.Q,
        Variables = {
            { "PoisonApple", "Number", 0 },
            { "CanProduceApple", "Bool", true }
        }
    },
    Function = function(p2) -- Function | line: 34
        local Character = p2.Character
        local Stats = Character.Stats
        local UserStacks = game.ReplicatedStorage.GameData.UserStacks

        if runservice:IsServer() ~= true then
            animmodule.LoadAnimation(Character.Humanoid, script.Punch):Play()

            return
        end

        Character.Stats.IFrames.Value = 1.2
        Character.Stats.Variables.CanProduceApple.Value = false
        require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).AddStatusEffectIndicator(game.Players:GetPlayerFromCharacter(Character), "Invulnerable", "rbxassetid://11322093465", 1.2)
        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 0

        local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

        BodyVelocity.MaxForce = Vector3.new(0, 0, 0)
        BodyVelocity.Velocity = Vector3.new(0, 0, 0)
        Character.Stats.Sprinting.Value = false
        Character.HumanoidRootPart.SwingStart:Play()
        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 20
        task.wait()
        Character.Stats.Sprinting.CanSprintToggle.Value = false
        Character.Humanoid.JumpPower = 0

        if Stats.Variables.PoisonApple.Value > 0 then
            Character.RightLowerArm.Fire.Rate = 50 * Stats.Variables.PoisonApple.Value
            Character.RightLowerArm.Fire.Enabled = true
            Character.HumanoidRootPart.Ignite:Play()
        end

        task.delay(0.4, function() -- line: 57
            -- upvalues: p2 (copy), Character (copy), Stats (copy), UserStacks (copy), BodyVelocity (copy)
            Character.HumanoidRootPart.Swing:Play()
            BodyVelocity.MaxForce = Vector3.new(5E+05, 0, 5E+05)
            BodyVelocity.Velocity = Character.HumanoidRootPart.CFrame.LookVector * Character.Humanoid:GetAttribute("RunSpeed") * 3
            game:GetService("Debris"):AddItem(BodyVelocity, 0.25)
            tweenservice:Create(BodyVelocity, TweenInfo.new(0.25), {
                Velocity = Vector3.new(0, 0, 0)
            }):Play()

            local Value = Stats.Variables.PoisonApple.Value

            task.wait()
            Stats.Variables.PoisonApple.Value = 0
            Character.Humanoid.AutoRotate = false

            local v1 = hitboxmodule.createHitbox(p2, Vector3.new(4.5, 6, 7), CFrame.new((Vector3.new(0, 0, -1))), 20)

            if not v1 then
                return
            end

            Character.HumanoidRootPart.Punch:Play()

            local v2 = 1.5 - 0.125 * (UserStacks:FindFirstChild("Vinnie").Value - 1)

            damagemodule.Stun(v1.Parent, v2, 35, p2.Character.HumanoidRootPart.Position, p2)

            if v1.Parent.Parent == workspace.Players.Zombies then
                Character.Stats.Cooldowns:FindFirstChild(script.Name).Value /= 2
            end

            if BodyVelocity then
                BodyVelocity:Destroy()
            end

            datamanager.AwardPointsAndXP(p2, "Vinnie", 4, 15, "Punched the terminator")

            if Value > 0 then
                local clone = script.Poison:Clone()

                clone.Parent = v1.Parent
                clone.Enabled = true
                clone.Timer.Value = (1.66 - 0.1 * (UserStacks:FindFirstChild("Vinnie").Value - 1)) * Value
                require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).AddStatusEffectIndicator(game.Players:GetPlayerFromCharacter(v1.Parent), "Venom", "rbxassetid://4467460485", clone.Timer.Value)
                datamanager.AwardPointsAndXP(p2, "Vinnie", 1 * Value, 5 * Value, "Inflicted venom")
            end

            Character.Humanoid.AutoRotate = true
            Character.Humanoid.WalkSpeed += 10
            task.delay(1, function() -- line: 96
                -- upvalues: Character (copy)
                Character.Humanoid.WalkSpeed -= 10
            end)
            Character.Stats.Sprinting.CanSprintToggle.Value = true
            task.wait()
            Character.Stats.Sprinting.Value = true
        end)
        task.wait(0.5)
        Character.RightLowerArm.Fire.Enabled = false
        Character.Humanoid.AutoRotate = true
        task.wait(1.5)
        Character.Stats.Variables.CanProduceApple.Value = true
        Character.Humanoid.JumpPower = 50
        Character.Stats.Sprinting.CanSprintToggle.Value = true
        task.wait()
        Character.Stats.Sprinting.Value = true
    end
}
