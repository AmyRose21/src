--!nonstrict
--@gameripper665
--[[
    bloodPool.Lua
    This module does the creation of blood pools and blood trails for players
    when they are downed or killed, when the gore setting is enabled.
]]

-- Top
local module = {}

-- Services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- Reference
local localPlayer = Players.LocalPlayer
local displayStats = ReplicatedStorage:WaitForChild("displayStats")
local playerSettings = displayStats:WaitForChild(localPlayer.Name):WaitForChild("settings")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local localStorage = ReplicatedStorage:WaitForChild("localStorage")
local gameFolder = Workspace:FindFirstChild("game")
local currentMap = gameFolder:FindFirstChild("currentMap")

-- Internal
function module.setBloodPoolSystem()
    local bloodPoolTweenInfo = TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local bloodTrailTweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local bloodTrailRotations = { 0, 180 }

    local function setupPlayerBloodSystem(playerState)
        local playerCharacter = Workspace:WaitForChild(playerState.Name)
        local humanoidRootPart = playerCharacter:WaitForChild("HumanoidRootPart")
        local healthValue = playerState:WaitForChild("health")
        local bloodValue = playerState:WaitForChild("blood")
        local isBleeding = false
        local renderSteppedConnection = nil
        local destroyingConnection = nil
        local healthChangedConnection = nil
        local bloodChangedConnection = nil

        local function updateBloodState()
            if healthValue.Value <= 0 and bloodValue.Value <= 0 then
                isBleeding = false

                if renderSteppedConnection then
                    renderSteppedConnection:Disconnect()
                    renderSteppedConnection = nil
                end

                task.delay(2, function()
                    local goreAndBloodEnabled = playerSettings.goreAndBlood
                    if goreAndBloodEnabled.Value == false then
                        return
                    end

                    local raycastParams = RaycastParams.new()
                    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                    raycastParams.FilterDescendantsInstances = { 
                        playerCharacter, 
                        CollectionService:GetTagged("morphed"),
                        CollectionService:GetTagged("blood"),
                        CollectionService:GetTagged("alive") 
                    }

                    local startPosition = humanoidRootPart.Position + Vector3.new(0, 1, 0)
                    local raycastResult = Workspace:Raycast(startPosition, Vector3.new(0, -15, 0), raycastParams)
                    if raycastResult then
                        local bloodPool = localStorage.blood:Clone()
                        local finalSize = bloodPool.Size
                        local upVector = bloodPool.CFrame.UpVector
                        local normal = raycastResult.Normal
                        local axis = upVector:Cross(normal)
                        local rotation = CFrame.Angles(axis.X, axis.Y, axis.Z)
                        local expandTween = TweenService:Create(bloodPool, bloodPoolTweenInfo, { Size = finalSize })
                        if CollectionService:HasTag(playerCharacter, "metalsonic") then
                            bloodPool.Color = Color3.fromRGB(0, 0, 0)
                        end

                        bloodPool.Size = Vector3.new(0, 0, 0)
                        bloodPool.Position = raycastResult.Position
                        bloodPool.CFrame = bloodPool.CFrame * rotation
                        bloodPool.Parent = currentMap
                        expandTween:Play()
                    end

                end)

            elseif healthValue.Value > 0 and isBleeding then
                isBleeding = false

                if renderSteppedConnection then
                    renderSteppedConnection:Disconnect()
                    renderSteppedConnection = nil
                end

            -- [S62 · KC "nota falsa"] Si este marcador es una ILUSION de King
            -- Crimson, no se pinta charco: revelaria donde esta la jugadora real
            -- (invisible). La sangre de la ilusion la lleva el clon.
            elseif healthValue.Value <= 0 and bloodValue.Value > 0 and not isBleeding
                and playerState:GetAttribute("KCPhantom") ~= true then
                isBleeding = true

                task.delay(2, function()
                    if not isBleeding then
                        return
                    end

                    local isDrawingTrail = false
                    local lastTrailPosition = nil
                    renderSteppedConnection = RunService.RenderStepped:Connect(function()
                        if playerSettings.goreAndBlood.Value == false or isDrawingTrail or playerState:FindFirstChild("grabbed") then
                            return
                        end

                        isDrawingTrail = true

                        local raycastParams = RaycastParams.new()
                        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                        raycastParams.FilterDescendantsInstances = { 
                            playerCharacter, 
                            CollectionService:GetTagged("morphed"),
                            CollectionService:GetTagged("blood"),
                            CollectionService:GetTagged("alive") 
                        }

                        local startPosition = humanoidRootPart.Position + Vector3.new(0, 1, 0)
                        local groundRay = Workspace:Raycast(startPosition, Vector3.new(0, -15, 0), raycastParams)
                        local currentPosition = humanoidRootPart.Position

                        task.wait(0.4)

                        local groundRayAfterWait = Workspace:Raycast(startPosition, Vector3.new(0, -15, 0), raycastParams)
                        local distanceMoved = (humanoidRootPart.Position - currentPosition).Magnitude

                        if math.round(distanceMoved) >= 1 and groundRay and groundRayAfterWait then
                            lastTrailPosition = groundRay.Position
                            local randomRotation = bloodTrailRotations[math.random(1, #bloodTrailRotations)]
                            local bloodTrail = localStorage.bloodTrail:Clone()
                            local upVector = bloodTrail.CFrame.UpVector
                            local normal = groundRayAfterWait.Normal
                            local axis = upVector:Cross(normal)
                            local rotation = CFrame.Angles(axis.X, axis.Y, axis.Z)
                            local originalSize = bloodTrail.Size

                            local width = originalSize.X * 2 - 150 / bloodValue.Value
                            width = width < 1 and 1 or width

                            local length = (groundRay.Position - groundRayAfterWait.Position).Magnitude
                            local newSize = Vector3.new(width, originalSize.Y, originalSize.Z) + Vector3.new(0, 0, length)

                            TweenService:Create(bloodTrail, bloodTrailTweenInfo, { Size = newSize }):Play()

                            if CollectionService:HasTag(playerCharacter, "metalsonic") then
                                bloodTrail.Color = Color3.fromRGB(0, 0, 0)
                            end

                            bloodTrail.Parent = currentMap
                            bloodTrail.Position = lastTrailPosition
                            bloodTrail.CFrame = bloodTrail.CFrame * rotation
                            bloodTrail.CFrame = bloodTrail.CFrame * CFrame.Angles(0, math.rad(randomRotation + humanoidRootPart.Orientation.Y), 0)
                        end

                        isDrawingTrail = false
                    end)
                end)
            end
        end

        destroyingConnection = playerState.Destroying:Connect(function()
            if destroyingConnection then
                destroyingConnection:Disconnect()
            end

            if healthChangedConnection then
                healthChangedConnection:Disconnect()
            end

            if bloodChangedConnection then
                bloodChangedConnection:Disconnect()
            end

            if renderSteppedConnection then
                renderSteppedConnection:Disconnect()
            end
        end)

        healthChangedConnection = healthValue:GetPropertyChangedSignal("Value"):Connect(updateBloodState)
        bloodChangedConnection = bloodValue:GetPropertyChangedSignal("Value"):Connect(updateBloodState)
    end

    for _, playerState in pairs(displayPlayers:GetChildren()) do
        setupPlayerBloodSystem(playerState)
    end

    displayPlayers.ChildAdded:Connect(setupPlayerBloodSystem)
end

-- Init
task.spawn(function()
    module.setBloodPoolSystem()
end)

return module