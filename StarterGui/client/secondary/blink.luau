--!strict
local module = {}

-- [FIX] Variable de conexión remota
local remoteConnection = nil

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

-- Reference
local localPlayer = Players.LocalPlayer
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local playerGui = localPlayer:FindFirstChild("PlayerGui")
local stats = playerGui:FindFirstChild("stats")
local remotes = ReplicatedStorage:FindFirstChild("remotes")
local blinkRemote = remotes:FindFirstChild("blink")
local isBlinking = false
local blinkConnection = nil
local blinkTextures = { 175158447, 8820778024, 8820778321, 8820778543, 8820778680, 8820778874 }

-- Internal
function module.setBlinkingSystem(character: Model, localPlayer: Player, stats: Configuration, collectionService: any, runService: any, blinkRemote: RemoteEvent): ()
    local function performBlinkAnimation(targetCharacter)
        if targetCharacter == nil then return end
        if collectionService:HasTag(targetCharacter, "exe") then return end
        if not targetCharacter:FindFirstChild("head") then return end

        local head = targetCharacter:WaitForChild("head")
        local blinkGui = head:WaitForChild("eyes"):FindFirstChild("blink")
        if not head or not blinkGui then return end
        if not blinkGui:FindFirstChild("frame") then return end

        local frame = blinkGui:FindFirstChild("frame")
        local textureIndex = 1

        frame.Transparency = 0
        frame.Texture = "rbxassetid://" .. blinkTextures[1]

        if targetCharacter.Parent == nil then return end

        for _, texture in pairs(blinkTextures) do
            if textureIndex + 1 < #blinkTextures then
                textureIndex = textureIndex + 1
            end
            if targetCharacter.Parent == nil then return end
            frame.Texture = "rbxassetid://" .. blinkTextures[textureIndex]
            task.wait(textureIndex == #blinkTextures and 0.2 or 0.01)
        end

        for _, texture in pairs(blinkTextures) do
            if textureIndex - 1 > 0 then
                textureIndex = textureIndex - 1
            end
            if targetCharacter.Parent == nil then return end
            frame.Texture = "rbxassetid://" .. blinkTextures[textureIndex]
            task.wait(0.01)
        end

        frame.Transparency = 1
    end

    function module.handleRemoteBlinking()
        -- [FIX] Limpieza de conexión anterior
        if remoteConnection then
            remoteConnection:Disconnect()
            remoteConnection = nil
        end

        remoteConnection = blinkRemote.OnClientEvent:Connect(function(targetCharacter)
            if targetCharacter == character then return end
            performBlinkAnimation(targetCharacter)
        end)
    end

    function module.setupAutomaticBlinking()
        collectionService:GetInstanceAddedSignal("morphed"):Connect(function(morph)
            if morph ~= character then return end
            
            if blinkConnection then blinkConnection:Disconnect() end -- Safety

            blinkConnection = runService.Stepped:Connect(function()
                if isBlinking == true then return end
                if stats:GetAttribute("isDead") == true then return end
                if collectionService:HasTag(character, "exe") then return end

                isBlinking = true
                performBlinkAnimation(character)
                blinkRemote:FireServer()
                task.wait(math.random(4, 8))
                isBlinking = false
            end)
        end)
    end
end

-- Init
task.spawn(function()
    module.setBlinkingSystem(character, localPlayer, stats, CollectionService, RunService, blinkRemote)
    module.handleRemoteBlinking()
    module.setupAutomaticBlinking()
end)

return module