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
        Icon = "rbxassetid://119297387899192",
        LayoutOrder = 2,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q
    },
    Function = function(p1) -- Function | line: 21
        local Character = p1.Character

        if runservice:IsServer() ~= true then
            animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Slide")):Play()

            return
        end

        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 16
        Character.Stats.IFrames.Value = 1
        require(game.ReplicatedStorage.GameModules.StatusEffectIndicators).AddStatusEffectIndicator(game.Players:GetPlayerFromCharacter(Character), "Invulnerable", "rbxassetid://11322093465", 1)

        local Attachment = Instance.new("Attachment", Character.HumanoidRootPart)
        local LinearVelocity = Instance.new("LinearVelocity", Character.HumanoidRootPart)

        LinearVelocity.Attachment0 = Attachment
        LinearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis

        local LookVector = Character.HumanoidRootPart.CFrame.LookVector
        local v1 = Character.Humanoid.WalkSpeed + 10

        LinearVelocity.MaxAxesForce = Vector3.new(50000, 0, 50000)
        Character.Humanoid.AutoRotate = false
        Character.HumanoidRootPart.Slide:Play()
        game.ReplicatedStorage.Remotes.LocalVisual:FireAllClients("Afterimage", {
            Count = 15,
            Interval = 0.0375,
            FadeTime = 0.5,
            Transparency = 0.5,
            Model = Character,
            ColorData = {
                Color3.fromRGB(255, 0, 0),
                Color3.fromRGB(255, 125, 0),
                Color3.fromRGB(255, 255, 0),
                Color3.fromRGB(0, 255, 0),
                Color3.fromRGB(0, 0, 255),
                Color3.fromRGB(255, 0, 255)
            }
        })
        LinearVelocity.VectorVelocity = LookVector * (v1 * 2.5)
        task.wait(0.25)
        tweenservice:Create(LinearVelocity, TweenInfo.new(0.5), {
            VectorVelocity = LookVector * (v1 - 10)
        }):Play()
        task.wait(0.5)
        Character.Humanoid.AutoRotate = true
        LinearVelocity:Destroy()
        Attachment:Destroy()
    end
}
