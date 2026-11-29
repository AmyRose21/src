--!nonstrict
--@gameripper665
--[[
    cutscene.Lua
    This module handles the creation and management of various in-world cutscenes,
    such as the Tails Tornado plane crash and eggman cubot and orbot door opening interactions.
]]

-- Top
local module = {}

-- Services
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- Modules
local dataStorage = require(script.Parent.Parent:WaitForChild("dataStorage"))
local clientReplication = script.Parent:WaitForChild("clientReplication")
local shortcuts = require(clientReplication:WaitForChild("shortcuts"))

-- Reference
local localPlayer = Players.LocalPlayer
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")
local animator = character:WaitForChild("Humanoid"):WaitForChild("Animator")
local remotes = ReplicatedStorage:WaitForChild("remotes")
local actionsRemote = remotes:WaitForChild("actions")

-- Internal
function module.setCutsceneStuff()
    local shortTween = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local mediumTween = TweenInfo.new(1.5, Enum.EasingStyle.Linear)
    local longTween = TweenInfo.new(2, Enum.EasingStyle.Linear)
    local damageAnim = dataStorage.createAnimation(87135346511911, animator)
    
    -- on tornado added
    CollectionService:GetInstanceAddedSignal("tornado"):Connect(function(cutscene)
        local tornado = cutscene:WaitForChild("tornado")
        local planeRoot = tornado:WaitForChild("rootPart")
        local hitbox = tornado:WaitForChild("hitbox")
        local planeController = tornado:WaitForChild("controller")
        local tails = cutscene:WaitForChild("tails")
        local tailsController = tails:WaitForChild("controller")
        local wounds = tails:WaitForChild("wounds")
        local head = tails:WaitForChild("head")
        local expressions = head:WaitForChild("expressions")
        local mouths = head:WaitForChild("mouths")
        local goal1 = cutscene:WaitForChild("goal1")
        local goal2 = cutscene:WaitForChild("goal2")
        local goal3 = cutscene:WaitForChild("goal3")
        local flyAnim = dataStorage.createAnimation(96395829086229, planeController)
        local tailsFlyAnim = dataStorage.createAnimation(119736650319063, tailsController)
        local tailsCrashAnim = dataStorage.createAnimation(89149310064260, tailsController)
        local moveToGoal1 = TweenService:Create(planeRoot, mediumTween, { CFrame = goal1.CFrame })
        local onCompletion = nil
        
        -- play tails being a bad driver crashing
        planeRoot.plane:Play()
        flyAnim:Play()
        tailsFlyAnim:Play()

        onCompletion = moveToGoal1.Changed:Connect(function()
            if moveToGoal1.PlaybackState == Enum.PlaybackState.Completed or moveToGoal1.PlaybackState == Enum.PlaybackState.Cancelled then
                onCompletion:Disconnect()
                
                local moveToGoal2 = TweenService:Create(planeRoot, mediumTween, { CFrame = goal2.CFrame })
                moveToGoal2:Play()

                onCompletion = moveToGoal2.Changed:Connect(function()
                    if moveToGoal2.PlaybackState == Enum.PlaybackState.Completed or moveToGoal2.PlaybackState == Enum.PlaybackState.Cancelled then
                        onCompletion:Disconnect()
                        
                        local moveToGoal3 = TweenService:Create(planeRoot, mediumTween, { CFrame = goal3.CFrame })
                        moveToGoal3:Play()

                        onCompletion = moveToGoal3.Changed:Connect(function()
                            if moveToGoal3.PlaybackState == Enum.PlaybackState.Completed or moveToGoal3.PlaybackState == Enum.PlaybackState.Cancelled then
                                onCompletion:Disconnect()
                                
                                for _, part in pairs(Workspace:GetPartsInPart(hitbox)) do
                                    if part.Name == "collision" and character:IsAncestorOf(part) then
                                        local lookAtCFrame = CFrame.new(planeRoot.Position, rootPart.Position)
                                        local knockback = -lookAtCFrame.LookVector * 70
                                        actionsRemote:FireServer("damagePlayer")
                                        damageAnim:Play(0.1, nil, 0.7)
                                        shortcuts.createKnockback(knockback, 1.5, 0.9)
                                    end
                                end

                                shortcuts.positionShake(planeRoot.Position)
                                
                                planeRoot.crash:Play()
                                planeRoot.plane:Stop()
                                
                                tailsCrashAnim:Play(0.4)
                                flyAnim:Stop()
                                
                                planeRoot.particles.explosion1:Emit(25)
                                planeRoot.particles.explosion2:Emit(25)
                                planeRoot.particles.specks:Emit(50)

                                for _, part in pairs(wounds:GetDescendants()) do
                                    if part:IsA("MeshPart") then
                                        part.Transparency = (part.Name == "wound") and 0 or 0.5
                                    elseif part:IsA("Decal") then
                                        part.Transparency = 0.5
                                    end
                                end
                                
                                for _, expression in pairs(expressions:GetChildren()) do
                                    if expression.Name == "dead" then
                                        for _, part in pairs(expression:GetChildren()) do
                                            part.Transparency = 0
                                        end
                                    end
                                end
                                
                                for _, mouth in pairs(mouths:GetChildren()) do
                                    mouth.Transparency = (mouth.Name == "openMouth") and 0 or 1
                                end
                            end
                        end)
                    end
                end)
            end
        end)
        
        moveToGoal1:Play()
    end)
    
    -- eggman npc added (cubot, orbot)
    CollectionService:GetInstanceAddedSignal("eggmanNpc"):Connect(function(npc)
        local controller = npc:WaitForChild("controller")
        local npcRoot = npc:WaitForChild("HumanoidRootPart")
        local rooms = npc.Parent:WaitForChild("rooms")
        local spawns = rooms:WaitForChild("spawns")
        local exit = CollectionService:GetTagged("exit")[1]
        if not exit then
            return 
        end

        local exitNum = tonumber(exit.Name)
        local spawnPoint = spawns:WaitForChild(exitNum)
        local door = rooms:WaitForChild("door" .. exitNum)
        local goal = spawnPoint:WaitForChild("goal")
        local yOffset, idleId, walkId = 5, 137013810121563, 123581038817026
        if npc.Name == "metalsonic" then
            yOffset, idleId, walkId = 3, 139610410575153, 116098775818064
        elseif npc.Name == "orbot" or npc.Name == "cubot" then
            yOffset, idleId, walkId = 6, 80861860940186, 80861860940186
            goal = (npc.Name == "orbot") and spawnPoint:WaitForChild("goal2") or spawnPoint:WaitForChild("goal3")
        end

        local idleAnim = dataStorage.createAnimation(idleId, controller)
        local walkAnim = dataStorage.createAnimation(walkId, controller)
        local doorOpenTween = TweenService:Create(door.PrimaryPart, shortTween, { CFrame = door.PrimaryPart.CFrame + Vector3.new(0, 10, 0) })
        local moveToGoalTween = TweenService:Create(npcRoot, shortTween, { CFrame = goal.WorldCFrame + Vector3.new(0, yOffset, 0) })
        local onCompletion = nil

        idleAnim:Play(0.1, nil, math.random(80, 120) / 100)
        npc:PivotTo(spawnPoint.CFrame + Vector3.new(0, 5, 0))

        local doorSound = Instance.new("Sound")
        doorSound.SoundId = "rbxassetid://4416840411"
        doorSound.RollOffMinDistance = 25
        doorSound.Volume = 1
        doorSound.Parent = door.PrimaryPart

        task.delay(1, function()
            doorOpenTween:Play()
            doorSound:Play()
            
            task.delay(2, function()
                onCompletion = moveToGoalTween.Changed:Connect(function()
                    if moveToGoalTween.PlaybackState == Enum.PlaybackState.Completed or moveToGoalTween.PlaybackState == Enum.PlaybackState.Cancelled then
                        onCompletion:Disconnect()
                        walkAnim:Stop(0.2)
                        idleAnim:Play(0.2)
                    end
                end)
                
                moveToGoalTween:Play()
                walkAnim:Play(0.2)
            end)
        end)
    end)
    
    -- on cream npc added
    CollectionService:GetInstanceAddedSignal("creamNpc"):Connect(function(npc)
        local npcRoot = npc:WaitForChild("HumanoidRootPart")
        local controller = npc:WaitForChild("controller")
        local bloodFolder = npcRoot:WaitForChild("blood")
        local parent = npc.Parent
        local goal = parent:WaitForChild("goal")
        local stuff = parent:WaitForChild("stuff")
        local monitors = parent:WaitForChild("monitors")
        local runAnim = dataStorage.createAnimation(126308525891480, controller)
        local deathAnim = dataStorage.createAnimation(90172581250728, controller)
        local usedMonitors = {}
        local moveToGoalTween = TweenService:Create(npcRoot, longTween, { CFrame = goal.CFrame })
        local onCompletion, onFoostep, onUpdate = nil, nil, nil
        local footstepSound = Instance.new("Sound")
        footstepSound.RollOffMinDistance = 15
        footstepSound.Volume = 1.5
        footstepSound.SoundId = "rbxassetid://7483914685"
        footstepSound.Parent = npcRoot

        moveToGoalTween:Play()
        runAnim:Play(0, nil, 2.5)

        onFoostep = runAnim:GetMarkerReachedSignal("foostep"):Connect(function()
            footstepSound.PlaybackSpeed = math.random(110, 130) / 100
            footstepSound:Play()
        end)

        onUpdate = RunService.RenderStepped:Connect(function()
            for _, monitor in pairs(monitors:GetChildren()) do
                if not table.find(usedMonitors, monitor) then
                    if (npcRoot.Position - monitor.PrimaryPart.Position).Magnitude <= 10 then
                        table.insert(usedMonitors, monitor)
                        
                        monitor.PrimaryPart.used:Play()
                        monitor.PrimaryPart.smoke:Emit(10)
                        
                        for _, child in pairs(monitor:GetChildren()) do
                            child.Transparency = 1
                        end
                        
                        Debris:AddItem(monitor, 3)
                    end
                end
            end
        end)

        onCompletion = moveToGoalTween.Changed:Connect(function()
            if moveToGoalTween.PlaybackState == Enum.PlaybackState.Completed or moveToGoalTween.PlaybackState == Enum.PlaybackState.Cancelled then
                onCompletion:Disconnect()
                onUpdate:Disconnect()
                onFoostep:Disconnect()

                runAnim:Stop(0.1)
                deathAnim:Play(0.1)

                for _, child in pairs(stuff:GetChildren()) do
                    child.Transparency = 0.5
                end
                
                bloodFolder.blood:Emit(10)
                bloodFolder.blood_2:Emit(25)
                
                npcRoot:WaitForChild("first"):Play()
                npcRoot:WaitForChild("second"):Play()
            end
        end)
    end)
end

-- Init
task.spawn(function()
    module.setCutsceneStuff()
end)

return module