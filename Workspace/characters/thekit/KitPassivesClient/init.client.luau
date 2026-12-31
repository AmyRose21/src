-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- https://lua.expert

task.wait(2)

local UserInputService = game:GetService("UserInputService")
local Parent = script.Parent
local v1 = false
local TweenService = game:GetService("TweenService")
local v2 = script:WaitForChild("RemoteEvent", 1e999)
local track = Parent.Humanoid:LoadAnimation(script.Animation)
local LightingFX = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("GameGUI"):WaitForChild("Health"):WaitForChild("LightingFX")

LightingFX:WaitForChild("DeadColor").Enabled = false
LightingFX:WaitForChild("LastLifeColor").Enabled = false
LightingFX.Parent.Parent.HealthOverlay.Visible = false
LightingFX.Parent.Heartbeat.Volume = 0
LightingFX.Parent.Parent.Music.Music.dyingvro.PlaybackSpeed = 0

local v3 = true
local v4 = false

UserInputService.JumpRequest:Connect(function() -- line: 30
    -- upvalues: Parent (copy), v1 (ref), track (copy), v3 (ref), v4 (ref)
    if v4 then
        return
    end

    v4 = true
    task.delay(0.1, function() -- line: 37
        -- upvalues: v4 (ref)
        v4 = false
    end)

    if Parent.Humanoid.FloorMaterial == Enum.Material.Air then
        if v1 == false and v3 then
            v1 = true
            track:Play(0)
            Parent.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    else
        v1 = false
        v3 = false
        task.delay(0.1, function() -- line: 45
            -- upvalues: v3 (ref)
            v3 = true
        end)
    end
end)
Parent.Humanoid.StateChanged:Connect(function(_, p2) -- line: 61
    -- upvalues: Parent (copy), v1 (ref), v2 (copy)
    if p2 == Enum.HumanoidStateType.Landed then
        v1 = false
    elseif p2 == Enum.HumanoidStateType.Jumping then
        if v1 == false then
            v2:FireServer(Parent, "Jump")
        else
            v2:FireServer(Parent, "DoubleJump")
        end
    end
end)
Parent.Humanoid.HealthChanged:Connect(function(p3) -- line: 73
    -- upvalues: TweenService (copy)
    if not (p3 <= 0) then
        return
    end

    local clone = script.KitDeath:Clone()

    clone.Parent = game.Players.LocalPlayer.PlayerGui
    task.delay(0.25, function() -- line: 77
        -- upvalues: clone (copy)
        clone.Sound:Play()
    end)
    task.delay(5, function() -- line: 80
        -- upvalues: clone (copy), TweenService (copy)
        TweenService:Create(clone.Frame.T1, TweenInfo.new(4), {
            TextTransparency = 1
        }):Play()
        TweenService:Create(clone.Frame.T2, TweenInfo.new(4), {
            TextTransparency = 1
        }):Play()
        TweenService:Create(clone.Frame.T3, TweenInfo.new(4), {
            TextTransparency = 1
        }):Play()
    end)
end)
Parent.Humanoid.AutoRotate = false
Parent.Humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(function() -- line: 89
    -- upvalues: Parent (copy)
    if not (Parent.Stats.StunTime.Value <= 0) then
        return
    end

    local MoveDirection = Parent.Humanoid.MoveDirection
    local v5 = Vector3.new(MoveDirection.X, 0, MoveDirection.Z)
    local HumanoidRootPartPosition = Parent.HumanoidRootPart.Position

    if Parent.Humanoid.MoveDirection.Magnitude > 0.5 then
        Parent.HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPartPosition, HumanoidRootPartPosition + v5)
    end
end)
