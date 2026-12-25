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
        Name = "FAKER COUNTER",
        Mouse1 = false,
        Icon = "rbxassetid://13299409361",
        Cooldown = 5,
        LayoutOrder = 3,
        Debounce = 3,
        Keybind = Enum.KeyCode.E
    },
    Function = function(p2) -- Function | line: 30
        local Character = p2.Character
        local _ = game.ReplicatedStorage.GameData.UserStacks

        if Character.Stats.Variables.InSpectator.Value ~= false or Character.Stats.Variables.Spindashing.Value ~= false or runservice:IsServer() ~= true then
            return
        end

        local Size = Character.Hurtbox.Size

        task.wait()
        Character.Hurtbox.Size *= Vector3.new(2, 1, 2)
        Character.HumanoidRootPart.Counter:Play()
        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 18
        Character.Humanoid.WalkSpeed -= 10
        Character.Humanoid.JumpPower = 0

        local v1

        if Character:FindFirstChild("Animations") and Character.Animations:FindFirstChild("CustomCounterHighlight") then
            local clone = Character.Animations.CustomCounterHighlight:Clone()

            v1 = clone
            clone.Parent = Character
        else
            local Highlight = Instance.new("Highlight", Character)

            v1 = Highlight
            Highlight.OutlineTransparency = 1
            Highlight.DepthMode = Enum.HighlightDepthMode.Occluded
            Highlight.FillTransparency = 1
            Highlight.FillColor = Color3.fromRGB(0, 0, 0)
        end

        task.delay(0.1, function() -- line: 62
            -- upvalues: v1 (ref)
            if not v1:HasTag("NoFade") then
                tweenservice:Create(v1, TweenInfo.new(0.25), {
                    FillTransparency = 0.75,
                    OutlineTransparency = 0.5
                }):Play()
            end
        end)

        local BindableEvent = Instance.new("BindableEvent", Character.Humanoid)

        BindableEvent.Name = "HitEvent"

        local v2 = false
        local n1 = 0

        BindableEvent.Event:Connect(function(p3) -- line: 76
            -- upvalues: p2 (copy), Character (copy), v2 (ref), n1 (ref)
            if v2 ~= false then
                return
            end

            v2 = true
            n1 = 2

            if Character.Stats.StunTime.Value > 0 then
                Character.Stats.StunTime.Value = 0
            end

            for _, child in pairs(p3.HumanoidRootPart:GetChildren()) do
                if child:IsA("BodyVelocity") then
                    child.MaxForce = Vector3.new(0, 0, 0)
                end
            end

            for _, child in pairs(Character.HumanoidRootPart:GetChildren()) do
                if child:IsA("BodyVelocity") then
                    local StunVelocity = Character.HumanoidRootPart:FindFirstChild("StunVelocity")

                    if StunVelocity then
                        StunVelocity.MaxForce = Vector3.new(0, 0, 0)
                    end
                end
            end

            task.wait()

            for _, child in pairs(Character.Stats.Cooldowns:GetChildren()) do
                if child.Value < 4 then
                    child.Value = 4
                end
            end

            Character.Stats.IFrames.Value = 4
            task.delay(0.25, function() -- line: 115
                -- upvalues: Character (copy)
                if Character:FindFirstChild("Poison") ~= nil then
                    Character:FindFirstChild("Poison").Timer.Value = 0.2
                end
            end)
            Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 12
            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Necksnap")):Play()

            local Attachment = Instance.new("Attachment", p3.HumanoidRootPart)

            task.wait()

            local LinearVelocity = Instance.new("LinearVelocity", p3.HumanoidRootPart)

            LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
            LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
            LinearVelocity.MaxAxesForce = Vector3.new(1E+05, 0, 1E+05)
            LinearVelocity.Attachment0 = Attachment
            LinearVelocity.VectorVelocity = Vector3.new(0, 0, 0)

            local LinearVelocity2 = Instance.new("LinearVelocity", Character.HumanoidRootPart)

            LinearVelocity2.ForceLimitMode = Enum.ForceLimitMode.PerAxis
            LinearVelocity2.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
            LinearVelocity2.MaxAxesForce = Vector3.new(1E+05, 0, 1E+05)
            LinearVelocity2.Attachment0 = Character.HumanoidRootPart.LVAttach
            LinearVelocity2.VectorVelocity = Vector3.new(0, 0, 0)
            Character:SetPrimaryPartCFrame(p3.HumanoidRootPart.CFrame)
            Character.HumanoidRootPart.Teleport:Play()
            datamanager.AwardPointsAndXP(p2, "DotX", 6, 20, "Countered a stun")
            task.wait(0.25)
            damagemodule.Damage(p3, 25, p2)

            if p3.Head:FindFirstChild("Neck") then
                p3.Head.Neck.C0 = p3.Head.Neck.C0 * CFrame.Angles(0, -3.141592653589793, 0)
            end

            Character.HumanoidRootPart.huzzahnecksnap:Play()
            task.wait(0.25)

            if p3.Head:FindFirstChild("Neck") then
                p3.Head.Neck.C0 = p3.Head.Neck.C0 * CFrame.Angles(0, -3.141592653589793, 0)
            end

            p3.Stats.StunTime.Value = 0.6
            Character.HumanoidRootPart.Laugh:Play()
            task.wait()
            LinearVelocity.VectorVelocity = Character.HumanoidRootPart.CFrame.LookVector * 75
            game:GetService("Debris"):AddItem(LinearVelocity, 0.05)
            game:GetService("Debris"):AddItem(LinearVelocity2, 1)
            task.wait()
        end)

        repeat
            n1 += 0.1
            task.wait(0.1)
        until n1 >= 2

        Character.Hurtbox.Size = Size
        v1:Destroy()
        BindableEvent:Destroy()
        task.wait(1)
        Character.Humanoid.JumpPower = 60
        task.wait()
        Character.Humanoid.WalkSpeed += 10
    end
}
