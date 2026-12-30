--[[
    intro.Lua
    This module handles the animated introduction sequence that plays at the start
    of a round. It displays the map name, player counts, and animates character
    morphs running across the screen (intro anim).

    [ I HATE THIS CODE, ITS SUPER UNORGANIZED. ]

    [S69 · FINAL ESCAPE] The whole sequence now lives in module.playIntro(delay):
    the selection-timer listener still calls it exactly as before (3 s after the
    selection ends), and StarterGui/client/FinalEscapeFix.client.luau calls it
    again on every zone jump of the Final Escape mode (map name + players + tips
    + running morphs for the NEW zone). playIntro is re-entrant: it resets the
    positions the previous play-through left, removes its dummies and ignores
    the late steps of a play-through that was replaced by a newer one.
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

    -- [S69] hidden (rest) state of every element that moves, captured once, so a
    -- second play-through starts exactly like the first one
    local restPositions: { [GuiObject]: UDim2 } = {
        [background] = background.Position,
        [mapNameLabel] = mapNameLabel.Position,
        [playersLabel] = playersLabel.Position,
        [layer1] = layer1.Position,
        [layer2] = layer2.Position,
        [tipsFrame] = tipsFrame.Position,
        [enviromentFrame] = enviromentFrame.Position,
    }
    local restBackgroundTransparency = background.ImageTransparency
    local restSubBackgroundTransparency = background.background.ImageTransparency
    local playToken = 0
    local lastMapEnvFrame: GuiObject? = nil

    introFrame:GetPropertyChangedSignal("Visible"):Connect(function()
        if introFrame.Visible == true then
            stats:SetAttribute("canMove", false)
            stats:SetAttribute("canJump", false)
        else
            stats:SetAttribute("canMove", true)
            stats:SetAttribute("canJump", true)
        end
    end)

    -- mapName: name of the map folder inside currentMap (what the title shows);
    -- delaySeconds: how long to wait before the frame appears. Returns false when
    -- there is no map to show.
    function module.playIntro(delaySeconds: number?, mapName: string?): boolean
        local mapFolder = currentMap:FindFirstChildOfClass("Folder")
        if not mapFolder then
            return false
        end
        local title: string = mapName or mapFolder.Name

        playToken += 1
        local myToken = playToken

        -- [S69] reset everything the previous play-through may have left behind
        for guiObject, restPosition in pairs(restPositions) do
            guiObject.Position = restPosition
        end
        background.ImageTransparency = restBackgroundTransparency
        background.background.ImageTransparency = restSubBackgroundTransparency
        for _, child in ipairs(dummiesFrame:GetChildren()) do
            if child.Name ~= "playerTemplate" and child.Name ~= "exeTemplate" then
                child:Destroy()
            end
        end
        if lastMapEnvFrame then
            lastMapEnvFrame.Visible = false
            lastMapEnvFrame = nil
        end

        backgroundScrollTween:Play()
        ring1Animation:Play(0, nil, 2)
        ring2Animation:Play(0, nil, 2)

        if CollectionService:HasTag(character, "exe") then
            ring1.ImageColor3 = Color3.fromRGB(255, 0, 0)
            ring2.ImageColor3 = Color3.fromRGB(255, 0, 0)
        end

        mapNameLabel.Text = string.upper(title)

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

        task.delay(delaySeconds or 3, function()
            if playToken ~= myToken then
                return
            end

            introFrame.Visible = true

            task.wait(2)

            if playToken ~= myToken then
                return
            end

            layer1IntroTween:Play()
            layer2IntroTween:Play()

            task.wait(1)

            if playToken ~= myToken then
                return
            end

            playersIntroTween:Play()
            enviromentFrame.Visible = true

            -- [FIX] Usar FindFirstChild evita errores fatales si el mapa no tiene decoración configurada en la UI
            local mapEnvFrame = enviromentFrame:FindFirstChild(title)
            if mapEnvFrame then
                lastMapEnvFrame = mapEnvFrame :: any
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
                                if playToken ~= myToken then
                                    return
                                end
                                local exitTween = TweenService:Create(prop, propTweenInfo, { Position = startPosition })
                                exitTween:Play()
                            end)
                        end
                    end
                end
            end

            task.wait(0.3)

            if playToken ~= myToken then
                return
            end

            local characterNames = dataStorage.requestAsset("characters", "names")
            for _, name in pairs(characterNames) do
                if CollectionService:HasTag(character, name) then
                    local tips = shortcuts.requestTips(name)
                    tipsFrame.Text = tips[math.random(1, #tips)]
                    break
                end
            end

            tipsIntroTween:Play()

            for _, playerCharacter in pairs(CollectionService:GetTagged("morphed")) do
                for _, name in pairs(characterNames) do
                    if CollectionService:HasTag(playerCharacter, name) then
                        local playerTemplate = dummiesFrame.playerTemplate:Clone()
                        local dummyModel = selectionDummy[name .. " dummy"]:Clone()
						local runSpeed = dataStorage.requestAsset("characters", name, 2)
						local animNameForIntro = name
						if animNameForIntro == "amyspectr" then animNameForIntro = "amy" end
						if animNameForIntro == "sallyspect" then animNameForIntro = "sally" end
                        local runAnimationId = dataStorage.requestAsset("animations", name, "run", 1)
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
                            if playToken ~= myToken then
                                return
                            end
                            TweenService:Create(playerTemplate, tweenInfo, { Position = UDim2.new(1, 0, 0, 0) }):Play()
                        end)
                        break
                    end
                end
            end

            task.wait(0.3)

            if playToken ~= myToken then
                return
            end

            mapNameIntroTween:Play()

            task.wait(4)

            if playToken ~= myToken then
                return
            end

            tipsOutroTween:Play()

            task.wait(0.2)

            if playToken ~= myToken then
                return
            end

            enviromentOutroTween:Play()

            task.wait(0.3)

            if playToken ~= myToken then
                return
            end

            layer1OutroTween:Play()
            layer2OutroTween:Play()

            task.wait(0.3)

            if playToken ~= myToken then
                return
            end

            mapNameOutroTween:Play()

            task.wait(0.2)

            if playToken ~= myToken then
                return
            end

            mainBackgroundOutroTween:Play()
            subBackgroundOutroTween:Play()
            playersOutroTween:Play()
        end)

        task.delay((delaySeconds or 3) + 10, function()
            if playToken == myToken then
                introFrame.Visible = false
            end
        end)
        return true
    end

    selectionTimer:GetPropertyChangedSignal("Value"):Connect(function()
        if selectionTimer.Value > 0 or not CollectionService:HasTag(character, "morphed") then
            return
        end

        module.playIntro(3)
    end)
end

-- Init
task.spawn(function()
    module.setIntroStuff()
end)

return module
