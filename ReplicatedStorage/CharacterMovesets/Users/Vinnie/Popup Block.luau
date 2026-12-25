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
        Name = "Popup Block",
        Mouse1 = false,
        Icon = "rbxassetid://12117834546",
        Cooldown = 5,
        Debounce = 1,
        LayoutOrder = 2,
        Keybind = Enum.KeyCode.E
    },
    Function = function(p2) -- Function | line: 30
        local Character = p2.Character
        local UserStacks = game.ReplicatedStorage.GameData.UserStacks

        if runservice:IsServer() ~= true then
            animmodule.LoadAnimation(Character.Humanoid, script.Block):Play()

            return
        end

        local Size = Character.Hurtbox.Size

        task.wait()
        Character.Hurtbox.Size *= Vector3.new(1.65, 1, 1.65)
        Character.Stats.Variables.CanProduceApple.Value = false

        local v1 = animmodule.LoadAnimation(Character.Humanoid, script.BlockHit)

        Character.Humanoid:SetAttribute("DamageMult", 0)
        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 22

        if Character.Stats.Cooldowns:FindFirstChild("Serpent Crash").Value <= 5 then
            Character.Stats.Cooldowns:FindFirstChild("Serpent Crash").Value = 5
        end

        Character.Humanoid.WalkSpeed -= 10
        Character.Humanoid.JumpPower = 0
        Character.HumanoidRootPart.Indicator:Play()

        local Highlight = Instance.new("Highlight", Character)

        Highlight.OutlineTransparency = 0
        Highlight.FillTransparency = 0.35
        Highlight.FillColor = Color3.fromRGB(0, 255, 0)
        task.delay(0.1, function() -- line: 52
            -- upvalues: Highlight (copy)
            tweenservice:Create(Highlight, TweenInfo.new(0.25), {
                FillTransparency = 1,
                OutlineTransparency = 0
            }):Play()
        end)

        local BindableEvent = Instance.new("BindableEvent", Character.Humanoid)

        BindableEvent.Name = "HitEvent"

        local v2 = false
        local n1 = 0
        local n2 = 1

        BindableEvent.Event:Connect(function(p3) -- line: 64
            -- upvalues: p2 (copy), Character (copy), UserStacks (copy), v1 (copy), v2 (ref), n1 (ref), n2 (ref)
            if v2 ~= false then
                return
            end

            v2 = true
            n1 = 0

            local v3 = if p3.Stats.IFrames.Value > 0 then 100 else 50

            if Character.Stats.Cooldowns:FindFirstChild("Serpent Crash").Value <= 5 then
                Character.Stats.Cooldowns:FindFirstChild("Serpent Crash").Value = 0
            end

            Character.HumanoidRootPart.Parry:Play()
            Character.Humanoid.AutoRotate = false
            datamanager.AwardPointsAndXP(p2, "Vinnie", 4, 15, "Blocked the terminator")

            if Character.Stats.Variables.PoisonApple.Value < 3 then
                Character.Stats.Variables.PoisonApple.Value += 1
            end

            v1:Play()

            local HumanoidRootPartPosition = Character.HumanoidRootPart.Position
            local HumanoidRootPartPosition2 = p3.HumanoidRootPart.Position
            local HumanoidRootPartPosition3 = Character.HumanoidRootPart.Position
            local Unit = (HumanoidRootPartPosition - HumanoidRootPartPosition2).Unit

            if (Vector3.new(Unit.X, HumanoidRootPartPosition3.Y, Unit.Z) - HumanoidRootPartPosition3).Magnitude > 0.05 then
                Character:PivotTo(CFrame.lookAt(HumanoidRootPartPosition, (Vector3.new(HumanoidRootPartPosition2.X, HumanoidRootPartPosition.Y, HumanoidRootPartPosition2.Z))))
            end

            local BodyVelocity = Instance.new("BodyVelocity", Character.HumanoidRootPart)

            BodyVelocity.MaxForce = Vector3.new(4E+05, 0, 4E+05)
            BodyVelocity.Velocity = Character.HumanoidRootPart.CFrame.LookVector * -v3
            tweenservice:Create(BodyVelocity, TweenInfo.new(1), {
                Velocity = Vector3.new(0, 0, 0)
            }):Play()
            n1 = 0.75
            Character.Stats.IFrames.Value = 2
            n2 = 0
            game:GetService("Debris"):AddItem(BodyVelocity, 1.25)

            if p3.Stats.IFrames.Value <= 0 then
                local v4 = 1.25 - 0.1 * (UserStacks:FindFirstChild("Vinnie").Value - 1)

                damagemodule.Stun(p3, v4, 50, Character.HumanoidRootPart.Position, p2)

                if hit.Parent.Parent == workspace.Players.Zombies then
                    Character.Stats.Cooldowns:FindFirstChild(script.Name).Value /= 2
                end
            end

            if Character.Stats.StunTime.Value > 0 then
                Character.Stats.StunTime.Value = 0
            end
        end)

        repeat
            n1 += 0.1
            task.wait(0.1)
        until n1 >= 1.5

        v1:Stop()
        Character.Hurtbox.Size = Size
        Character.Humanoid.AutoRotate = true
        Character.Humanoid:SetAttribute("DamageMult", 1)
        Highlight:Destroy()
        BindableEvent:Destroy()
        task.wait(n2)
        Character.Stats.Variables.CanProduceApple.Value = true
        Character.Humanoid.JumpPower = 50
        Character.Humanoid.WalkSpeed += 10
    end
}
