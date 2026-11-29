--!nonstrict
--@gameripper665
local module = {}

-- Services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

-- Modules
local enviroment = require(script.Parent.Parent:WaitForChild("enviroment"))
local clientReplication = script.Parent:WaitForChild("clientReplication")
local screenEffects = require(clientReplication:WaitForChild("screenEffects"))

-- Reference
local localPlayer = Players.LocalPlayer
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local playerGui = localPlayer:WaitForChild("PlayerGui")
local stats = playerGui:WaitForChild("stats")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local isGameOver = settingsDisplay:WaitForChild("gameOver")
local remotes = ReplicatedStorage:WaitForChild("remotes")
local actionsRemote = remotes:WaitForChild("actions")
local mainSounds = SoundService:WaitForChild("mainSounds")
local chaseMusic = mainSounds:WaitForChild("chase")
local mainMusic = mainSounds:WaitForChild("current")

-- [FIX] Variables de rastreo de conexiones
local remoteConnection = nil
local lmsConnection = nil

-- Internal
function module.setChaseMechanic()
    local chaseMusicIds = {
        sonicexe = 112617711508670,
        kolossos = 113992123262601,
        tailsdoll = 105662243512068
    }
    local musicConnection = nil
    local grabConnection = nil
    local gameOverConnection = nil
    
    -- [FIX] Limpieza previa de conexiones globales
    if remoteConnection then remoteConnection:Disconnect() remoteConnection = nil end
    if lmsConnection then lmsConnection:Disconnect() lmsConnection = nil end

    local baseVolume = chaseMusic.Volume
    local tweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Linear)
    local volumeFadeTween = TweenService:Create(chaseMusic, tweenInfo, { Volume = 0 })
    local speedFadeTween = TweenService:Create(chaseMusic, tweenInfo, { PlaybackSpeed = 0.5 })

    chaseMusic:Stop()
    
    -- [LMS FIX]
    lmsConnection = ReplicatedStorage:GetAttributeChangedSignal("LMSActive"):Connect(function()
        if ReplicatedStorage:GetAttribute("LMSActive") == true then
            chaseMusic:Stop()
            chaseMusic.Volume = 0
            if volumeFadeTween.PlaybackState == Enum.PlaybackState.Playing then
                volumeFadeTween:Cancel()
            end
        end
    end)

    -- [FIX] Asignar a variable de módulo
    remoteConnection = actionsRemote.OnClientEvent:Connect(function(action, target, chaser)
        if not target or target.Name ~= localPlayer.Name or (action ~= "beingChased" and action ~= "doubleChase") then
            if target and target.Name == character.Name and action == "notBeingChased" then
                if stats:GetAttribute("isBeingChased") == true then
                    stats:SetAttribute("isBeingChased", false)
                    
                    if musicConnection then musicConnection:Disconnect() musicConnection = nil end
                    if grabConnection then grabConnection:Disconnect() grabConnection = nil end
                    if gameOverConnection then gameOverConnection:Disconnect() gameOverConnection = nil end

                    volumeFadeTween:Play()
                    speedFadeTween:Play()

                    if CollectionService:HasTag(character, "alive") or CollectionService:HasTag(character, "exe") then
                        local map = enviroment.findCurrentMap()
                        enviroment.requestEnviroment(map)
                    end
                end
                if screenEffects then
                    screenEffects.removeStatic("chaseStatic")
                end
            end
            return
        end

        if ReplicatedStorage:GetAttribute("LMSActive") == true then
            return 
        end

        if CollectionService:HasTag(chaser, "sonicexe") then
            chaseMusic.SoundId = "rbxassetid://" .. chaseMusicIds.sonicexe
            baseVolume = 1
        elseif CollectionService:HasTag(chaser, "kolossos") then
            chaseMusic.SoundId = "rbxassetid://" .. chaseMusicIds.kolossos
            baseVolume = 1.6
        elseif CollectionService:HasTag(chaser, "tailsdoll") then
            chaseMusic.SoundId = "rbxassetid://" .. chaseMusicIds.tailsdoll
            baseVolume = 1.8
        end

        local playerState = displayPlayers:FindFirstChild(localPlayer.Name)
        if #CollectionService:GetTagged("exit") <= 0 and stats:GetAttribute("isBeingChased") == false then
            if not stats:GetAttribute("solo") then
                mainMusic:Pause()
                chaseMusic.PlaybackSpeed = 1
                chaseMusic.Volume = baseVolume
            end

            stats:SetAttribute("isBeingChased", true)
            
            if playerState:FindFirstChild("grabbed") or playerState:FindFirstChild("grabbing") then
                local grabValue = playerState:FindFirstChild("grabbed") or playerState:FindFirstChild("grabbing")
                local onGrabEnd = nil
                
                onGrabEnd = grabValue.Destroying:Connect(function()
                    if stats:GetAttribute("isBeingChased") == true and not stats:GetAttribute("solo") then
                        if ReplicatedStorage:GetAttribute("LMSActive") ~= true then
                            chaseMusic.PlaybackSpeed = 1
                            chaseMusic.Volume = baseVolume
                            chaseMusic:Play()
                        end
                    end
                    onGrabEnd:Disconnect()
                end)
            else
                if isGameOver.Value == false and not stats:GetAttribute("solo") then
                    if ReplicatedStorage:GetAttribute("LMSActive") ~= true then
                        chaseMusic:Play()
                    end
                end
            end

            if musicConnection then musicConnection:Disconnect() end
            musicConnection = mainMusic:GetPropertyChangedSignal("Playing"):Connect(function()
                if mainMusic.IsPlaying then
                    volumeFadeTween:Play()
                    speedFadeTween:Play()
                    musicConnection:Disconnect()
                    musicConnection = nil
                end
            end)

            if grabConnection then grabConnection:Disconnect() end
            grabConnection = playerState.ChildAdded:Connect(function(child)
                if child.Name == "grabbed" or child.Name == "grabbing" then
                    volumeFadeTween:Play()
                    speedFadeTween:Play()
                    
                    local onGrabEnd = nil
                    onGrabEnd = child.Destroying:Connect(function()
                        if stats:GetAttribute("isBeingChased") == true and not stats:GetAttribute("solo") then
                             if ReplicatedStorage:GetAttribute("LMSActive") ~= true then
                                volumeFadeTween:Cancel()
                                chaseMusic.PlaybackSpeed = 1
                                chaseMusic.Volume = baseVolume
                                chaseMusic:Play()
                            end
                        end
                        onGrabEnd:Disconnect()
                    end)
                end
            end)

            if gameOverConnection then gameOverConnection:Disconnect() end
            gameOverConnection = isGameOver:GetPropertyChangedSignal("Value"):Connect(function()
                if isGameOver.Value == true then
                    volumeFadeTween:Play()
                    speedFadeTween:Play()
                    gameOverConnection:Disconnect()
                    gameOverConnection = nil
                end
            end)
        end
        
        screenEffects.createChaseStatic()
    end)
end

-- Init
task.spawn(function()
    module.setChaseMechanic()
end)

return module