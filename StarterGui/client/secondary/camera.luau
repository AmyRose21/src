--!nonstrict
--@gameripper665
--[[
    camera.lua
    This module provides shift-lock and look-at-mouse functionality for morphs.
    FIXED: Memory Leak on connections.
]]

-- Top
local module = {}

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

-- Reference
local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")
local humanoid = character:FindFirstChildOfClass("Humanoid")
local mouse = localPlayer:GetMouse()
local target = nil

-- [FIX] Variables de conexión
local shiftLockConnection = nil
local lookAtMouseConnection = nil

local attachment = Instance.new("Attachment")
local savedAttachmentCFrame = nil

-- Internal
function module.activateShiftLock()
    -- [FIX] Limpieza preventiva
    if shiftLockConnection then
        shiftLockConnection:Disconnect()
        shiftLockConnection = nil
    end

    local offset = CFrame.new(0, 1, 0)
    if CollectionService:HasTag(character, "tails") then
        offset = CFrame.new(2, 1, 0)
    elseif CollectionService:HasTag(character, "eggman") then
        offset = CFrame.new(2, 1, 0)
    elseif CollectionService:HasTag(character, "silver") then
        offset = CFrame.new(2, 1, 0)
    elseif CollectionService:HasTag(character, "metalsonic") then
        offset = CFrame.new(3, 1, 0)
    end

    shiftLockConnection = RunService.RenderStepped:Connect(function()
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
        
        -- [FIX MOBILE/PC ROTATION]
        local lookVector = camera.CFrame.LookVector
        local yaw = math.atan2(-lookVector.X, -lookVector.Z)
        
        if rootPart and rootPart.Parent then
            rootPart.CFrame = CFrame.new(rootPart.Position) * CFrame.Angles(0, yaw, 0)
        end
    end)
end

function module.deactivateShiftLock()
    if shiftLockConnection ~= nil then
        shiftLockConnection:Disconnect()
        shiftLockConnection = nil
    end

    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

function module.activateLookAtMouse()
    if humanoid == nil then return end

    -- [FIX] Limpieza preventiva
    if lookAtMouseConnection then
        lookAtMouseConnection:Disconnect()
        lookAtMouseConnection = nil
    end

    humanoid.AutoRotate = false
    attachment.Parent = rootPart
    savedAttachmentCFrame = attachment.CFrame

    local alignOrientation = rootPart:FindFirstChild("orientation")

    if alignOrientation == nil then
        alignOrientation = Instance.new("AlignOrientation")
    end

    alignOrientation.Name = "orientation"
    alignOrientation.Attachment0 = attachment
    alignOrientation.RigidityEnabled = true
    alignOrientation.Visible = true
    alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
    alignOrientation.Parent = rootPart

    local offset = Vector3.new(0, 0, 0)
    if CollectionService:HasTag(character, "amy") then
        offset = Vector3.new(0, 1, 0)
    end

    lookAtMouseConnection = RunService.RenderStepped:Connect(function()
        local hitPosition = nil
        if target ~= nil then
            hitPosition = target.PrimaryPart.Position
        else
            hitPosition = mouse.Hit.Position
        end

        local adjustedHit = hitPosition + offset
        local lookVector = Vector3.new(adjustedHit.X, rootPart.Position.Y, adjustedHit.Z)
        attachment.CFrame = CFrame.lookAt(rootPart.Position, lookVector)
        
        local orientation = attachment.Orientation
        attachment.Orientation = Vector3.new(0, -orientation.Y, -orientation.Z)
    end)
end

function module.deactivateLookAtMouse()
    if lookAtMouseConnection ~= nil then
        lookAtMouseConnection:Disconnect()
        lookAtMouseConnection = nil
    end

    for _, obj in pairs(rootPart:GetChildren()) do
        if obj.Name == "orientation" then
            obj:Destroy()
        end
    end
    
    if savedAttachmentCFrame then
        attachment.CFrame = savedAttachmentCFrame
    end

    if humanoid ~= nil then
        humanoid.AutoRotate = true
    end
end

function module.activateLookAtMouseOnce(returnOnly)
    local targetPosition = mouse.Hit.Position
    local flattened = Vector3.new(targetPosition.X, rootPart.Position.Y, targetPosition.Z)
    local lookCFrame = CFrame.lookAt(rootPart.Position, flattened)
    if returnOnly == true then
        return lookCFrame
    end
    
    rootPart.CFrame = lookCFrame
end

return module