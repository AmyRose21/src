--!strict
--@gameripper665
--[[
    intro.Lua
    This module handles the animated introduction sequence that plays at the start
    of a round. It displays the map name, player counts, and animates character
    morphs running across the screen (intro anim).
    
    [ I HATE THIS CODE, ITS SUPER UNORGANIZED. ]
]]

-- Top
local module = {}

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- Modules
local dataStorage = require(script.Parent.Parent:WaitForChild("dataStorage"))
local shortcuts = require(script.shortcuts)

-- Reference
local localPlayer = Players.LocalPlayer
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local playerGui = localPlayer:WaitForChild("PlayerGui")
local stats = playerGui:WaitForChild("stats")
local gui = playerGui:WaitForChild("gui")
local hud = gui:WaitForChild("hud")
local introFrame = hud:WaitForChild("intro")
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local gamemodeSetting = settingsDisplay:WaitForChild("gamemode")
local selectionTimer = settingsDisplay:WaitForChild("selectionTimer")
local dummies = ReplicatedStorage:WaitForChild("dummies")
local selectionDummy = dummies:WaitForChild("selection")
local gameFolder = Workspace:WaitForChild("game")
local currentMap = gameFolder:WaitForChild("currentMap")

-- Internal
function module.setIntroStuff()
    local mapNameLabel = introFrame:WaitForChild("mapName")
    local playersLabel = introFrame:WaitForChild("players")
    local tipsFrame = introFrame:WaitForChild("tips")
    local enviromentFrame = introFrame:WaitForChild("enviroment")
    local dummiesFrame = introFrame:WaitForChild("dummies")
    local layer1 = introFrame:WaitForChild("layer1")
    local layer2 = introFrame:WaitForChild("layer2")
    local background = introFrame:WaitForChild("background")
    local ring1 = tipsFrame.ring1
    local ring1Controller = ring1.simulation.ring.controller
    local ring2 = tipsFrame.ring2
    local ring2Controller = ring2.simulation.ring.controller
    
    -- tween infos
    local backgroundTweenInfo = TweenInfo.new(25, Enum.EasingStyle.Linear)
    local shortSlideTweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local mediumSlideTweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local longSlideTweenInfo = TweenInfo.new(0.75, Enum.EasingStyle.Linear)
    local dummyLongRunTweenInfo = TweenInfo.new(2.5, Enum.EasingStyle.Linear)
    local dummyShortRunTweenInfo = TweenInfo.new(1.75, Enum.EasingStyle.Linear)
    
    -- animations
    local ring1Animation = dataStorage.createAnimation(74483348364935, ring1Controller)
    local ring2Animation = dataStorage.createAnimation(74483348364935, ring2Controller)
    
    -- tweens
    local backgroundScrollTween = TweenService:Create(background, backgroundTweenInfo, { Position = UDim2.new(0, 0, 0, 0) })
    local mapNameIntroTween = TweenService:Create(mapNameLabel, shortSlideTweenInfo, { Position = UDim2.new(0.196, 0, 0.249, 0) })
    local playersIntroTween = TweenService:Create(playersLabel, mediumSlideTweenInfo, { Position = UDim2.new(0.196, 0, 0.432, 0) })
    local layer1IntroTween = TweenService:Create(layer1, shortSlideTweenInfo, { Position = UDim2.new(0.721, 0, 0.6, 0) })
    local layer2IntroTween = TweenService:Create(layer2, shortSlideTweenInfo, { Position = UDim2.new(0.056, 0, -0.25, 0) })
    local tipsIntroTween = TweenService:Create(tipsFrame, mediumSlideTweenInfo, { Position = UDim2.new(0.143, 0, 0.826, 0) })
    local mainBackgroundOutroTween = TweenService:Create(background, longSlideTweenInfo, { ImageTransparency = 1 })
    local subBackgroundOutroTween = TweenService:Create(background.background, longSlideTweenInfo, { ImageTransparency = 1 })
    local mapNameOutroTween = TweenService:Create(mapNameLabel, mediumSlideTweenInfo, { Position = mapNameLabel.Position })
    local playersOutroTween = TweenService:Create(playersLabel, mediumSlideTweenInfo, { Position = playersLabel.Position })
    local layer1OutroTween = TweenService:Create(layer1, shortSlideTweenInfo, { Position = layer1.Position })
    local layer2OutroTween = TweenService:Create(layer2, mediumSlideTweenInfo, { Position = layer2.Position })
    local enviromentOutroTween = TweenService:Create(enviromentFrame, shortSlideTweenInfo, { Position = enviromentFrame.Position })
    local tipsOutroTween = TweenService:Create(tipsFrame, mediumSlideTweenInfo, { Position = tipsFrame.Position })

    introFrame:GetPropertyChangedSignal("Visible"):Connect(function()
        if introFrame.Visible == true then
            stats:SetAttribute("canMove", false)
            stats:SetAttribute("canJump", false)
        else
            stats:SetAttribute("canMove", true)
            stats:SetAttribute("canJump", true)
        end
    end)

    selectionTimer:GetPropertyChangedSignal("Value"):Connect(function()
        if selectionTimer.Value > 0 or not CollectionService:HasTag(character, "morphed") then
            return
        end

        local mapFolder = currentMap:FindFirstChildOfClass("Folder")
        if not mapFolder then
            return
        end

        local mapName = mapFolder.Name
        backgroundScrollTween:Play()
        ring1Animation:Play(0, nil, 2)
        ring2Animation:Play(0, nil, 2)

        if CollectionService:HasTag(character, "exe") then
            ring1.ImageColor3 = Color3.fromRGB(255, 0, 0)
            ring2.ImageColor3 = Color3.fromRGB(255, 0, 0)
        end

        mapNameLabel.Text = string.upper(mapName)

        if gamemodeSetting.Value == "teamVsTeam" then
            local localPlayerTeam = CollectionService:HasTag(character, "team1") and "team1" or (CollectionService:HasTag(character, "team2") and "team2")
            if localPlayerTeam then
                local myTeamCount = #CollectionService:GetTagged(localPlayerTeam)
                local enemyTeamCount = #CollectionService:GetTagged("morphed") - myTeamCount
                playersLabel.Text = tostring(myTeamCount) .. " VS " .. tostring(enemyTeamCount)
            else
                playersLabel.Text = #CollectionService:GetTagged("alive") .. " VS " .. #CollectionService:GetTagged("exe")
            end
        else
            playersLabel.Text = #CollectionService:GetTagged("alive") .. " VS " .. #CollectionService:GetTagged("exe")
        end

        task.delay(3, function()
            introFrame.Visible = true
            
            task.wait(2)
            
            layer1IntroTween:Play()
            layer2IntroTween:Play()
            
            task.wait(1)

            playersIntroTween:Play()
            enviromentFrame.Visible = true
            
            -- [FIX] Usar FindFirstChild evita errores fatales si el mapa no tiene decoración configurada en la UI
            local mapEnvFrame = enviromentFrame:FindFirstChild(mapName)
            if mapEnvFrame then
                mapEnvFrame.Visible = true

                for _, prop in pairs(mapEnvFrame:GetChildren()) do
                    if prop:IsA("ViewportFrame") then
                        local originalPosition = prop.Position
                        local startPosition
                        if prop.Name == "upperProp" then
                            startPosition = UDim2.new(originalPosition.X.Scale, 0, -1.3, 0)
                        elseif prop.Name == "lowerProp" then
                            startPosition = UDim2.new(originalPosition.X.Scale, 0, 1.3, 0)
                        end

                        if startPosition then
                            prop.Position = startPosition
                            
                            local propTweenInfo = TweenInfo.new(math.random(5, 15) / 10, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                            local enterTween = TweenService:Create(prop, propTweenInfo, { Position = originalPosition })
                            enterTween:Play()

                            task.delay(4, function()
                                local exitTween = TweenService:Create(prop, propTweenInfo, { Position = startPosition })
                                exitTween:Play()
                            end)
                        end
                    end
                end
            end

            task.wait(0.3)
            
            local characterNames = dataStorage.requestAsset("characters", "names")
            for _, name in pairs(characterNames) do
                if CollectionService:HasTag(character, name) then
                    local tips = shortcuts.requestTips(name)
                    -- [FIX SESION 21] Tips nil-safe: si un personaje no tiene
                    -- tips (nuevo OC sin entrada), usa uno genérico en vez de
                    -- morir el hilo del intro (eso dejaba canJump=false para
                    -- siempre: el bug del salto de Dante).
                    if type(tips) ~= "table" or #tips == 0 then
                        tips = { "Survive." }
                    end
                    tipsFrame.Text = tips[math.random(1, #tips)]
                    break
                end
            end
            
            tipsIntroTween:Play()

            for _, playerCharacter in pairs(CollectionService:GetTagged("morphed")) do
                print(playerCharacter)
                for _, name in pairs(characterNames) do
                    if CollectionService:HasTag(playerCharacter, name) then
                        -- [FIX SESION 21] Dummy nil-safe: los personajes de
                        -- PursuitCore (dante) NO tienen dummy TD en
                        -- dummies.selection. Antes esta línea lanzaba un error
                        -- que MATABA el hilo del intro -> introFrame.Visible
                        -- jamás pasaba a false -> canJump quedaba en false
                        -- PARA SIEMPRE (Dante no podía saltar). Ahora: sin
                        -- dummy, ese personaje simplemente no desfila.
                        local dummyModel = selectionDummy:FindFirstChild(name .. " dummy")
                        if not dummyModel then
                            warn("[PursuitCore] intro: sin dummy de selección para '" .. name .. "' (se salta su desfile).")
                            continue
                        end
                        local playerTemplate = dummiesFrame.playerTemplate:Clone()
                        dummyModel = dummyModel:Clone()
						local runSpeed = dataStorage.requestAsset("characters", name, 2)
						local animNameForIntro = name
						if animNameForIntro == "amyspectr" then animNameForIntro = "amy" end
						if animNameForIntro == "sallyspect" then animNameForIntro = "sally" end
                        local runAnimationId = dataStorage.requestAsset("animations", name, "run", 1)
                        -- [SESION 16] PursuitCore: si el personaje no tiene animacion TD cargada
                        -- (dante y futuros OC aun sin IDs reales), usa la run por defecto del
                        -- juego para que su dummy corra en el intro como el resto.
                        if not runAnimationId or runAnimationId == 0 then
                                runAnimationId = 136766999330568
                        end
                        local tweenInfo = dummyLongRunTweenInfo
                        local delayTime = math.random(1, 15) / 10
                        local animationSpeed = 25

                        if name == "sonicexe" or name == "kolossos" or name == "tailsdoll" then
                            delayTime = math.random(22, 27) / 10
                            animationSpeed = 40
                            tweenInfo = dummyShortRunTweenInfo
                        end

                        dummyModel.Parent = playerTemplate.simulation
                        dummyModel:PivotTo(CFrame.new(math.random(-3, 4), -2, -15) * CFrame.Angles(0, -1.57, 0))
                        playerTemplate.Name = playerCharacter.Name
                        playerTemplate.Visible = true
                        playerTemplate.Parent = dummiesFrame

                        dataStorage.createAnimation(runAnimationId, dummyModel.controller):Play(0.1, nil, animationSpeed / runSpeed)

                        task.delay(delayTime, function()
                            TweenService:Create(playerTemplate, tweenInfo, { Position = UDim2.new(1, 0, 0, 0) }):Play()
                        end)
                        break
                    end
                end
            end

            task.wait(0.3)
            
            mapNameIntroTween:Play()
            
            task.wait(4)
            
            tipsOutroTween:Play()
            
            task.wait(0.2)
            
            enviromentOutroTween:Play()
            
            task.wait(0.3)
            
            layer1OutroTween:Play()
            layer2OutroTween:Play()
            
            task.wait(0.3)
            
            mapNameOutroTween:Play()
            
            task.wait(0.2)
            
            mainBackgroundOutroTween:Play()
            subBackgroundOutroTween:Play()
            playersOutroTween:Play()
        end)

        task.delay(13, function()
            introFrame.Visible = false
        end)
    end)
end

-- Init
task.spawn(function()
    module.setIntroStuff()
end)

return module
