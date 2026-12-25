-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

remotes = game.ReplicatedStorage.Remotes
tweenservice = game:GetService("TweenService")
runservice = game:GetService("RunService")
hitboxmodule = require(game.ReplicatedStorage.GameModules.HitboxModule)
damagemodule = require(game.ReplicatedStorage.GameModules.DamageModule)
animmodule = require(game.ReplicatedStorage.GameModules.AnimHandler)
fastcast = require(game.ReplicatedStorage.GameModules.FastCastRedux)

if runservice:IsServer() == true then
    datamanager = require(game.ServerScriptService.ProfileFolder.DataManager)
end

swing = 1
rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Exclude
rayparams.FilterDescendantsInstances = {
    workspace.Players,
    workspace.Hitboxes,
    workspace.LocalObjects,
    workspace.GameObjects
}

return {
    Stats = {
        Mouse1 = false,
        Cooldown = 2,
        Icon = "rbxassetid://93128054651045",
        LayoutOrder = 1,
        Name = script.Name,
        Keybind = Enum.KeyCode.Q
    },
    Function = function(p1) -- Function | line: 34
        local Character = p1.Character
        local v1 = animmodule.LoadAnimation(Character.Humanoid, script:FindFirstChild("Swing"))

        if runservice:IsServer() ~= true then
            v1:Play()

            return
        end

        local t1 = {}

        Character.Stats.Cooldowns:FindFirstChild(script.Name).Value = 15
        Character.Head.vomite:Play()

        local v2 = fastcast.new()
        local v3 = fastcast.newBehavior()
        local vomite = script.vomite
        local v4 = RaycastParams.new()

        v4.FilterType = Enum.RaycastFilterType.Exclude
        v4.FilterDescendantsInstances = {
            game.Workspace.Players.Zombies,
            game.Workspace.Players.Terminators
        }
        v3.RaycastParams = v4
        v3.Acceleration = Vector3.new(0, -150, 0)
        v3.AutoIgnoreContainer = true
        v3.CosmeticBulletTemplate = vomite
        v3.CosmeticBulletContainer = workspace.Hitboxes
        v2.LengthChanged:Connect(function(_, p3, p4, p5, _, p7) -- line: 60
            p7.Position = p3 + p4 * p5
        end)
        v2.RayHit:Connect(function(_, p9, _, p11) -- line: 67
            -- upvalues: p1 (copy), t1 (copy)
            if p9.Instance:FindFirstAncestorOfClass("Model") and p9.Instance:FindFirstAncestorOfClass("Model"):FindFirstChild("Humanoid") then
                local Model = p9.Instance:FindFirstAncestorOfClass("Model")
                local PlayerFromCharacter = game.Players:GetPlayerFromCharacter(Model)

                game.ReplicatedStorage.Remotes.LocalVisual:FireClient(PlayerFromCharacter, "Bleed", {
                    Type = "Screen",
                    Rainbow = true,
                    Victim = Model
                })
                p11.splat.PlayOnRemove = true

                if not table.find(t1, Model) then
                    table.insert(t1, Model)
                    datamanager.AwardPointsAndXP(p1, "Dante", 4, 0, "Blinded user")
                end
            end

            task.wait()
            p11:Destroy()
        end)

        for _ = 1, 40 do
            local Unit = (p1.Character.HumanoidRootPart.Position + Vector3.new(math.random(-1, 1), math.random(2, 3), math.random(-1, 1)) + p1.Character.HumanoidRootPart.CFrame.LookVector * 10 - p1.Character.HumanoidRootPart.Position).Unit

            v2:Fire(p1.Character.Head.Position, Unit, 100, v3)
            task.wait(0.025)
        end
    end
}
