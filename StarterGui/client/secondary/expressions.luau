--!nonstrict
--@gameripper665
--[[
    expressions.Lua
    This module handles dynamic facial expressions for the local player's morph
    based on like taking damage, being chased, getting downed or well dying.
]]

-- Top
local module = {}

-- Services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Modules
local dataStorage = require(script.Parent.Parent:WaitForChild("dataStorage"))
local headRotationModule = require(script.Parent:WaitForChild("headRotation"))

-- Reference
local localPlayer = Players.LocalPlayer
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local playerGui = localPlayer:WaitForChild("PlayerGui")
local stats = playerGui:WaitForChild("stats")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local remotes = ReplicatedStorage:WaitForChild("remotes")
local expressionsRemote = remotes:WaitForChild("expressions")

-- Internal
function module.setExpressionsSystem()
    local characterNames = dataStorage.requestAsset("characters", "names")
    local onMorphedConnection = nil
    local downedExpressions = {
        -- scared
        tails = "scared", 
        cream = "scared",
        
        -- angry
        knuckles = "enraged",
        shadow = "enraged",
        blaze = "enraged",
        
        -- sad
        eggman = "sad",
        amy = "sad",
        amyrosefrontier = "sad",
        
        -- hurt
        sally = "hurt", 
        rouge = "hurt",
        silver = "hurt",
        
        -- damaged
        metalsonic = "metalDamaged"
    }
    
    local chasedExpressions = {
        -- shocked
        tails = "shocked", 
        cream = "shocked",
        
        -- enraged
        knuckles = "enraged",
        shadow = "enraged",
        sally = "enraged",
        blaze = "enraged",
        
        -- sad
        eggman = "sad",
        amy = "sad",
        amyrosefrontier = "sad",
        rouge = "sad",
        silver = "sad",
        
        -- metal suprised
        metalsonic = "metalSurprised"
    }
    
    local chasedAftershockExpressions = {
        -- scared
        tails = "scared",
        cream = "scared",
        
        -- metal
        metalsonic = "metalDefault"
    }
    
    local hallucinationEndExpressions = {
        -- scared
        tails = "scared",
        cream = "scared",
        amy = "scared",
        amyrosefrontier = "scared",
        rouge = "scared",
        silver = "scared",
        
        -- angry
        knuckles = "angry",
        shadow = "angry",
        
        -- worry
        sally = "worried", 
        eggman = "worried",
        blaze = "worried", 
        
        -- metal
        metalsonic = "metalDefault"
    }

    onMorphedConnection = CollectionService:GetInstanceAddedSignal("morphed"):Connect(function(morphedCharacter)
        if morphedCharacter == character then
            if onMorphedConnection then
                onMorphedConnection:Disconnect()
                onMorphedConnection = nil
            end

            local characterName = nil
            local playerState = displayPlayers:WaitForChild(character.Name)
            local health = playerState:WaitForChild("health")
            local lastHealth = health.Value
            for _, name in pairs(characterNames) do
                if CollectionService:HasTag(character, name) then
                    characterName = name
                    break
                end
            end

            stats:GetAttributeChangedSignal("isDowned"):Connect(function()
                if stats:GetAttribute("isDowned") == true then
                    if characterName ~= "metalsonic" then
                        expressionsRemote:FireServer("bloodshot")
                        expressionsRemote:FireServer("mouthBlood")
                        expressionsRemote:FireServer("scaredEyes")
                    end

                    local expression = downedExpressions[characterName]
                    if expression then
                        expressionsRemote:FireServer(expression)
                    end
                end
            end)

            stats:GetAttributeChangedSignal("isDead"):Connect(function()
                if stats:GetAttribute("isDead") == true then
                    if characterName ~= "metalsonic" then
                        expressionsRemote:FireServer("bloodshot")
                        expressionsRemote:FireServer("mouthBlood")
                        expressionsRemote:FireServer("noseBlood")
                        expressionsRemote:FireServer("scaredEyes")
                        expressionsRemote:FireServer("dead")
                        return
                    end
                    
                    expressionsRemote:FireServer("metalDamaged")
                end
            end)

            stats:GetAttributeChangedSignal("isBeingChased"):Connect(function()
                if stats:GetAttribute("isBeingChased") == true and CollectionService:HasTag(character, "alive") then
                    expressionsRemote:FireServer("scaredEyes")
                    local chaser = CollectionService:GetTagged("sonicexe")[1] or CollectionService:GetTagged("kolossos")[1]
                    
                    pcall(function()
                        if chaser then
                            headRotationModule.lookHere(chaser.head.head)
                        end
                    end)

                    task.delay(2, function()
                        headRotationModule.stopLooking()
                    end)

                    local expression = chasedExpressions[characterName]
                    if expression then
                        expressionsRemote:FireServer(expression)
                    end

                    local aftershock = chasedAftershockExpressions[characterName]
                    if aftershock then
                        task.delay(2, function()
                            expressionsRemote:FireServer(aftershock)
                        end)
                    end
                end
            end)

            health:GetPropertyChangedSignal("Value"):Connect(function()
                if lastHealth - health.Value >= 20 and health.Value > 0 then
                    if characterName ~= "metalsonic" then
                        expressionsRemote:FireServer("scaredEyes")
                    else
                        expressionsRemote:FireServer("metalDamaged")
                        task.delay(1.5, function()
                            expressionsRemote:FireServer("metalDefault")
                        end)
                    end
                end
                
                lastHealth = health.Value
            end)

            CollectionService:GetInstanceAddedSignal("hallucinating"):Connect(function(player)
                if player == character then
                    if characterName ~= "metalsonic" then
                        expressionsRemote:FireServer("scaredEyes")
                        expressionsRemote:FireServer("surprised")
                    else
                        expressionsRemote:FireServer("metalSurprised")
                    end

                    local afterHalucination = nil
                    afterHalucination = CollectionService:GetInstanceRemovedSignal("hallucinating"):Connect(function(removedPlayer)
                        if removedPlayer == character then
                            afterHalucination:Disconnect()
                            
                            local expression = hallucinationEndExpressions[characterName]
                            if expression then
                                expressionsRemote:FireServer(expression)
                            end
                        end
                    end)
                end
            end)
        end
    end)
end

-- Init
task.spawn(function()
    module.setExpressionsSystem()
end)

return module