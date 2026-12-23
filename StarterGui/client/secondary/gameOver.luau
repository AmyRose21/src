--!nonstrict
--@gameripper665
--[[
    gameOver.luau
    [FIXED VERSION 3]: 
    - Replaced character "in-game" tag check with a more reliable check for the player's data folder.
    - This fixes the cinematic skip on PC for survivors who have died and respawned.
]]

-- Top
local module = {}

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

-- Reference 
local localPlayer = Players.LocalPlayer
-- Referencia inicial (se actualizará dinámicamente)
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

local camera = workspace.CurrentCamera
local gameWorkspace = workspace:WaitForChild("game")
local currentMap = gameWorkspace:WaitForChild("currentMap")
local playerGui = localPlayer:WaitForChild("PlayerGui")
local gui = playerGui:WaitForChild("gui")
local hud = gui:WaitForChild("hud")
local spectateGui = hud:WaitForChild("spectate")
local gameOverGui = hud:WaitForChild("gameOver")
local message = gameOverGui:WaitForChild("message")
local screen = gameOverGui:WaitForChild("screen")
local list = screen:WaitForChild("list")
local stats = list:WaitForChild("stats")
local template = screen:WaitForChild("template")
local title = message:WaitForChild("title")
local subtitle = message:WaitForChild("subtitle")
local screenSubtitle = screen:WaitForChild("subtitle")
local static = screen:WaitForChild("static")
local transition = screen:WaitForChild("transition")
local fullTransition = screen:WaitForChild("fullTransition")
local displayStats = ReplicatedStorage:WaitForChild("displayStats")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local gamemode = settingsDisplay:WaitForChild("gamemode")
local isGameOver = settingsDisplay:WaitForChild("gameOver")
local mainSounds = SoundService:WaitForChild("mainSounds")
local currentMusic = mainSounds:WaitForChild("current")

-- Modules
local dataStorage = require(script.Parent.Parent:WaitForChild("dataStorage"))
local shortcuts = require(script.Parent.Parent.enviroment:WaitForChild("shortcuts"))

shortcuts.setShortcuts(localPlayer.Character or character, gamemode, Players, displayStats, RunService, TweenService, CollectionService)

-- Internal
-- =====================================================================
-- [NUEVO] SISTEMA DE PUNTUACIÓN Y RANGOS (SPRITESHEET)
-- =====================================================================
local function getRankData(score: number)
    -- Devuelve el índice para mover el SpriteSheet (0=S, 1=A, 2=B, 3=C, 4=D, 5=E, 6=F)
    if score >= 9000 then return 0
    elseif score >= 7000 then return 1
    elseif score >= 5000 then return 2
    elseif score >= 3000 then return 3
    elseif score >= 1000 then return 4
    elseif score >= 500 then return 5
    else return 6 end
end

local function animateTally(label: TextLabel, targetValue: number, duration: number, formatStr: string?, playFinishSound: boolean?)
    if not label then return end

    local startTime = tick()
    
    local tickSfx = nil
    if targetValue > 0 then
        tickSfx = Instance.new("Sound")
        tickSfx.SoundId = "rbxassetid://105524295182668" 
        tickSfx.Volume = 0.5
        tickSfx.Looped = true
        tickSfx.Parent = script
        tickSfx:Play()
    end

    local connection
    connection = RunService.RenderStepped:Connect(function()
        local elapsed = tick() - startTime
        local alpha = math.clamp(elapsed / duration, 0, 1)
        local current = math.floor(targetValue * alpha)
        
        label.Text = formatStr and string.format(formatStr, current) or tostring(current)
        
        if alpha >= 1 then
            connection:Disconnect()
            if tickSfx then
                tickSfx:Stop()
                tickSfx:Destroy()
            end

            -- La campana siempre suena al final del Score, sin importar si es 0
            if playFinishSound then
                local finishSfx = Instance.new("Sound")
                finishSfx.SoundId = "rbxassetid://99809118275236" 
                finishSfx.Volume = 0.6
                finishSfx.Parent = script
                finishSfx:Play()
                game:GetService("Debris"):AddItem(finishSfx, 2)
            end
        end
    end)
end

local function populateGameOverList()
    local currentMyChar = localPlayer.Character
    local players = {}
    local exes = {}
    
    for _, player in pairs(displayPlayers:GetChildren()) do
        if workspace:FindFirstChild(player.Name) then
            local workspaceChar = workspace[player.Name]
            local playerStats = player:FindFirstChild("stats")
            if playerStats then
                local characterType = playerStats:WaitForChild("character")
                local isExe = CollectionService:HasTag(workspaceChar, "exe") and not CollectionService:HasTag(workspaceChar, "minion")
                if isExe then
                    table.insert(exes, {player = player, workspace = workspaceChar, stats = playerStats, character = characterType})
                else
                    table.insert(players, {player = player, workspace = workspaceChar, stats = playerStats, character = characterType})
                end
            end
        end
    end

    local playerIndex = 0
    for _, playerData in ipairs(players) do
        local player = playerData.player
        local workspaceChar = playerData.workspace
        local playerStats = playerData.stats
        local characterType = playerData.character
        local playerEntry = template:Clone()
        
        local username = playerEntry:FindFirstChild("username")
        local statDisplay = playerEntry:FindFirstChild("stats")
        local icon = playerEntry:FindFirstChild("icon")
        
        if not username or not statDisplay or not icon then
            playerEntry:Destroy()
            continue
        end

        local displayName = player.Name
        
        -- ====== INICIO DEL FIX: CREACIÓN DINÁMICA DE LABELS ======
        local scoreLabel = playerEntry:FindFirstChild("TotalScoreSA2")
        if not scoreLabel then
            scoreLabel = Instance.new("TextLabel")
            scoreLabel.Name = "TotalScoreSA2"
            scoreLabel.BackgroundTransparency = 1
            scoreLabel.Position = UDim2.new(1.1, 0, 0.1, 0)
            scoreLabel.Size = UDim2.new(0.8, 0, 0.5, 0)
            scoreLabel.Font = Enum.Font.FredokaOne
            scoreLabel.TextSize = 22
            scoreLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
            scoreLabel.TextStrokeTransparency = 0
            scoreLabel.TextXAlignment = Enum.TextXAlignment.Left
            scoreLabel.Text = "SCORE: 00000"
            scoreLabel.Parent = playerEntry
        end

        local rankLabel = playerEntry:FindFirstChild("RankSA2")
        if not rankLabel then
            rankLabel = Instance.new("TextLabel")
            rankLabel.Name = "RankSA2"
            rankLabel.BackgroundTransparency = 1
            rankLabel.Position = UDim2.new(1.9, 0, -0.3, 0)
            rankLabel.Size = UDim2.new(0.4, 0, 1.2, 0)
            rankLabel.Font = Enum.Font.FredokaOne
            rankLabel.TextSize = 50
            rankLabel.TextStrokeTransparency = 0
            rankLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
            rankLabel.Visible = false
            rankLabel.Parent = playerEntry
        end
        -- ====== FIN DEL FIX ======
        
        local username = playerEntry:FindFirstChild("username")
        local statDisplay = playerEntry:FindFirstChild("stats")
        local icon = playerEntry:FindFirstChild("icon")
        
        if not username or not statDisplay or not icon then
            playerEntry:Destroy()
            continue
        end

        local displayName = player.Name
        local displayStatsPlr = displayStats:FindFirstChild(player.Name)
        local health = player:FindFirstChild("health")
        local blood = player:FindFirstChild("blood")
        local dangerTime = playerStats:FindFirstChild("dangerTime")
        local revives = playerStats:FindFirstChild("revives")
        local timeSurvived = playerStats:FindFirstChild("timeSurvived")
        local damage = playerStats:FindFirstChild("damage")

        if currentMyChar and player.Name == currentMyChar.Name then
            playerEntry.background.ImageColor3 = Color3.fromRGB(150, 0, 0)
        end

        if CollectionService:HasTag(workspaceChar, "team1") then
            playerEntry.background.ImageColor3 = Color3.fromRGB(193, 193, 96)
        elseif CollectionService:HasTag(workspaceChar, "team2") then
            playerEntry.background.ImageColor3 = Color3.fromRGB(94, 141, 141)
        end

        if stats:FindFirstChild("revives") and stats.revives.Visible == false then
            if statDisplay:FindFirstChild("revives") then
                statDisplay.revives.Visible = false
            end
        end

        if displayStatsPlr then
            local adminSettings = displayStatsPlr:FindFirstChild("adminSettings")
            if adminSettings then
                local fakeUsername = adminSettings:FindFirstChild("fakeUsername")
                if fakeUsername and fakeUsername.Value ~= "" then displayName = fakeUsername.Value end
            end
        end

        playerEntry.Name = player.Name
        username.Text = displayName

        local characterValue = characterType.Value
        icon.Image = "rbxassetid://" .. tostring(dataStorage.requestAsset("characterIcons", characterValue, 1))

        pcall(function() icon.Size = dataStorage.requestAsset("gameOverIconStats", characterValue, 1) end)
        pcall(function() icon.Position = dataStorage.requestAsset("gameOverIconStats", characterValue, 2) end)

        local totalListPlayers = #players + #exes
        local ySpacing = totalListPlayers > 6 and (0.45 / totalListPlayers) or 0.08
        local yPosition = 0.275 + (playerIndex * ySpacing)
        playerEntry.Position = UDim2.new(0.209, 0, yPosition, 0)
        playerIndex = playerIndex + 1
        playerEntry.Parent = list

        -- ====== UI DE SCORE Y RANK (SPRITESHEET) ======
        local scoreLabel = playerEntry:FindFirstChild("TotalScoreSA2")
        if not scoreLabel then
            scoreLabel = Instance.new("TextLabel")
            scoreLabel.Name = "TotalScoreSA2"
            scoreLabel.Parent = playerEntry
        end
        
        -- [FIX] Forzamos las propiedades siempre por si el template ya lo tenía con mala posición
        scoreLabel.BackgroundTransparency = 1
        scoreLabel.Position = UDim2.new(0.74, 0, 0.1, 0) -- Colocado justo a la derecha del rango
        scoreLabel.Size = UDim2.new(0.25, 0, 0.8, 0)
        scoreLabel.Font = Enum.Font.FredokaOne
        scoreLabel.TextSize = 19
        scoreLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
        scoreLabel.TextStrokeTransparency = 0
        scoreLabel.TextXAlignment = Enum.TextXAlignment.Left -- Alineado a la izquierda para estar pegado al icono
        scoreLabel.Text = "SCORE: 00000"
        scoreLabel.ZIndex = 20

        local oldRank = playerEntry:FindFirstChild("RankSA2")
        if oldRank and oldRank:IsA("TextLabel") then oldRank:Destroy() end

        local rankContainer = playerEntry:FindFirstChild("RankSA2")
        if not rankContainer then
            rankContainer = Instance.new("Frame")
            rankContainer.Name = "RankSA2"
            rankContainer.Parent = playerEntry

            local aspect = Instance.new("UIAspectRatioConstraint")
            aspect.AspectRatio = 1
            aspect.Parent = rankContainer

            local rankImage = Instance.new("ImageLabel")
            rankImage.Name = "SpriteSheet"
            rankImage.BackgroundTransparency = 1
            rankImage.Size = UDim2.new(7, 0, 1, 0)
            rankImage.Position = UDim2.new(0, 0, 0, 0)
            rankImage.Image = "rbxassetid://82921588573933"
            rankImage.ScaleType = Enum.ScaleType.Stretch
            rankImage.ZIndex = 25
            rankImage.Parent = rankContainer
        end
        
        -- Forzamos propiedades del rango
        rankContainer.BackgroundTransparency = 1
        rankContainer.AnchorPoint = Vector2.new(0.5, 0.5)
        rankContainer.Position = UDim2.new(0.69, 0, 0.5, 0) -- Acomodado perfectamente en la barra roja
        rankContainer.Size = UDim2.new(0, 45, 0, 45)
        rankContainer.ClipsDescendants = true
        rankContainer.Visible = false
        rankContainer.ZIndex = 25
        -- ================================================

        -- LECTURA DE STATS
        local valDanger = dangerTime and dangerTime.Value or 0
        local valRevives = revives and revives.Value or 0
        local valTime = timeSurvived and timeSurvived.Value or 0
        local isEscaped = player:FindFirstChild("escaped") ~= nil
        local isDead = (health and blood and health.Value <= 0 and blood.Value <= 0)

        if dangerTime then statDisplay.dangerTime.Text = "0" end
        if revives then statDisplay.revives.Text = "0" end
        if timeSurvived then statDisplay.timeSurvived.Text = "0" end

        local totalScore = (valTime * 15) + (valDanger * 35) + (valRevives * 600)
        if isEscaped then totalScore += 3500 end
        if isDead then totalScore = math.floor(totalScore * 0.5) end

        local rankIndex = getRankData(totalScore)

        pcall(function()
            if not CollectionService:HasTag(workspaceChar, "dead") and not CollectionService:HasTag(workspaceChar, "minion") and gamemode.Value == "teamVsTeam" then
                statDisplay.timeSurvived.Text = "[SURVIVED]"
                statDisplay.timeSurvived.TextColor3 = Color3.fromRGB(0, 255, 0)
            elseif isEscaped then
                statDisplay.timeSurvived.Text = "[ESCAPED]"
                statDisplay.timeSurvived.TextColor3 = Color3.fromRGB(0, 255, 0)
                icon.Image = "rbxassetid://" .. dataStorage.requestAsset("characterIcons", characterValue, 3)
            elseif player:FindFirstChild("infected") then
                if screen.list.stats:FindFirstChild("minionDamage") then screen.list.stats.minionDamage.Visible = true end
                statDisplay.damage.Visible = true
                if damage then statDisplay.damage.Text = damage.Value end
                icon.Image = "rbxassetid://" .. dataStorage.requestAsset("characterIcons", characterValue, 2)
            elseif isDead then
                icon.ImageTransparency = 0.5
                if playerEntry:FindFirstChild("dead") then
                    playerEntry.dead.Visible = true
                    if playerEntry.dead:FindFirstChild("pattern" .. (playerIndex - 1)) then
                        playerEntry.dead["pattern" .. (playerIndex - 1)].Visible = true
                    end
                end
            end
        end)

        if valDanger >= 100 then statDisplay.dangerTime.TextColor3 = Color3.fromRGB(255, 0, 0) end

        -- ANIMACIÓN DE CONTEO Y RANGO
        task.spawn(function()
            task.wait(6.5)

            if timeSurvived and not isEscaped and gamemode.Value ~= "teamVsTeam" then animateTally(statDisplay.timeSurvived, valTime, 1) end
            if dangerTime then animateTally(statDisplay.dangerTime, valDanger, 1) end
            if revives then animateTally(statDisplay.revives, valRevives, 1) end
            
            task.wait(1.2)

            animateTally(scoreLabel, totalScore, 1.5, "SCORE: %05d", true)
            
            task.wait(1.5 + 2.5)

            -- 3. Impacto del Rango
            local container = playerEntry:FindFirstChild("RankSA2")
            if container then
                local sprite = container:FindFirstChild("SpriteSheet")
                if sprite then
                    sprite.Position = UDim2.new(-rankIndex, 0, 0, 0)
                end
                
                container.Size = UDim2.new(0, 200, 0, 200) -- Gigante inicial en píxeles
                container.Visible = true

                local slamSfx = Instance.new("Sound")
                if rankIndex == 0 then
                    slamSfx.SoundId = "rbxassetid://124296719262076"
                else
                    slamSfx.SoundId = "rbxassetid://84423146667395"
                end
                slamSfx.Volume = 1
                slamSfx.Parent = script
                slamSfx:Play()
                game:GetService("Debris"):AddItem(slamSfx, 2)

                TweenService:Create(container, TweenInfo.new(0.3, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
                    Size = UDim2.new(0, 45, 0, 45) -- Tamaño perfecto final
                }):Play()
            end
        end)

        spectateGui.Visible = false
        playerEntry.Visible = true
    end

    -- [2] PROCESAR EXES
    local exeIndex = 0
    for _, exeData in ipairs(exes) do
        local player = exeData.player
        local workspaceChar = exeData.workspace
        local playerStats = exeData.stats
        local characterType = exeData.character
        local exeEntry = template:Clone()
        
        local username = exeEntry:FindFirstChild("username")
        local statDisplay = exeEntry:FindFirstChild("stats")
        local icon = exeEntry:FindFirstChild("icon")
        
        if not username or not statDisplay or not icon then
            exeEntry:Destroy()
            continue
        end

        local displayName = player.Name
        local displayStatsPlr = displayStats:FindFirstChild(player.Name)
        local damage = playerStats:WaitForChild("damage")
        
        if currentMyChar and player.Name == currentMyChar.Name then
            exeEntry.background.ImageColor3 = Color3.fromRGB(150, 0, 0)
        end

        if CollectionService:HasTag(workspaceChar, "team1") then
            exeEntry.background.ImageColor3 = Color3.fromRGB(193, 193, 96)
        elseif CollectionService:HasTag(workspaceChar, "team2") then
            exeEntry.background.ImageColor3 = Color3.fromRGB(94, 141, 141)
        end

        if displayStatsPlr then
            local adminSettings = displayStatsPlr:FindFirstChild("adminSettings")
            if adminSettings then
                local fakeUsername = adminSettings:FindFirstChild("fakeUsername")
                if fakeUsername and fakeUsername.Value ~= "" then displayName = fakeUsername.Value end
            end
        end

        exeEntry.Name = player.Name
        username.Text = displayName

        local characterValue = characterType.Value
        icon.Image = "rbxassetid://" .. dataStorage.requestAsset("characterIcons", characterValue, 1)
        icon.Size = dataStorage.requestAsset("gameOverIconStats", characterValue, 1)
        icon.Position = dataStorage.requestAsset("gameOverIconStats", characterValue, 2)

        local yPosition = 0.255 + (playerIndex * 0.08) + 0.04 + (exeIndex * 0.08)
        exeEntry.Position = UDim2.new(0.209, 0, yPosition, 0)
        exeIndex = exeIndex + 1

        exeEntry.Parent = list

        if exeIndex == 1 then
            if stats:FindFirstChild("damage") and stats:FindFirstChild("timeSurvived") then
                stats.damage.Position = UDim2.new(stats.timeSurvived.Position.X.Scale, 0, yPosition - 0.04, 0)
            end
        end

        statDisplay.dangerTime.Visible = false
        statDisplay.revives.Visible = false
        statDisplay.timeSurvived.Text = "0" -- INICIALIZAR PARA ANIMACIÓN

        if damage.Value >= 800 then
            statDisplay.timeSurvived.TextColor3 = Color3.fromRGB(255, 0, 0)
        end

        -- ====== UI DE SCORE Y RANK (SPRITESHEET) ======
        local scoreLabel = exeEntry:FindFirstChild("TotalScoreSA2")
        if not scoreLabel then
            scoreLabel = Instance.new("TextLabel")
            scoreLabel.Name = "TotalScoreSA2"
            scoreLabel.Parent = exeEntry
        end
        
        -- [FIX] Forzamos propiedades
        scoreLabel.BackgroundTransparency = 1
        scoreLabel.Position = UDim2.new(0.74, 0, 0.1, 0)
        scoreLabel.Size = UDim2.new(0.25, 0, 0.8, 0)
        scoreLabel.Font = Enum.Font.FredokaOne
        scoreLabel.TextSize = 19
        scoreLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
        scoreLabel.TextStrokeTransparency = 0
        scoreLabel.TextXAlignment = Enum.TextXAlignment.Left
        scoreLabel.Text = "SCORE: 00000"
        scoreLabel.ZIndex = 20

        local oldRank = exeEntry:FindFirstChild("RankSA2")
        if oldRank and oldRank:IsA("TextLabel") then oldRank:Destroy() end

        local rankContainer = exeEntry:FindFirstChild("RankSA2")
        if not rankContainer then
            rankContainer = Instance.new("Frame")
            rankContainer.Name = "RankSA2"
            rankContainer.Parent = exeEntry

            local aspect = Instance.new("UIAspectRatioConstraint")
            aspect.AspectRatio = 1
            aspect.Parent = rankContainer

            local rankImage = Instance.new("ImageLabel")
            rankImage.Name = "SpriteSheet"
            rankImage.BackgroundTransparency = 1
            rankImage.Size = UDim2.new(7, 0, 1, 0)
            rankImage.Position = UDim2.new(0, 0, 0, 0)
            rankImage.Image = "rbxassetid://82921588573933"
            rankImage.ScaleType = Enum.ScaleType.Stretch
            rankImage.ZIndex = 25
            rankImage.Parent = rankContainer
        end
        
        rankContainer.BackgroundTransparency = 1
        rankContainer.AnchorPoint = Vector2.new(0.5, 0.5)
        rankContainer.Position = UDim2.new(0.69, 0, 0.5, 0)
        rankContainer.Size = UDim2.new(0, 45, 0, 45)
        rankContainer.ClipsDescendants = true
        rankContainer.Visible = false
        rankContainer.ZIndex = 25
        -- ================================================

        local valDamage = damage and damage.Value or 0
        local totalExeScore = valDamage * 12
        local rankIndex = getRankData(totalExeScore)

        task.spawn(function()
            task.wait(6.5)

            animateTally(statDisplay.timeSurvived, valDamage, 1)
            
            task.wait(1.2)

            animateTally(scoreLabel, totalExeScore, 1.5, "SCORE: %05d", true)
            
            task.wait(1.5 + 2.5)

            -- 3. Impacto del Rango
            local container = exeEntry:FindFirstChild("RankSA2")
            if container then
                local sprite = container:FindFirstChild("SpriteSheet")
                if sprite then
                    sprite.Position = UDim2.new(-rankIndex, 0, 0, 0)
                end
                
                container.Size = UDim2.new(0, 200, 0, 200) -- Gigante inicial
                container.Visible = true

                local slamSfx = Instance.new("Sound")
                if rankIndex == 0 then
                    slamSfx.SoundId = "rbxassetid://124296719262076"
                else
                    slamSfx.SoundId = "rbxassetid://84423146667395"
                end
                slamSfx.Volume = 1
                slamSfx.Parent = script
                slamSfx:Play()
                game:GetService("Debris"):AddItem(slamSfx, 2)

                TweenService:Create(container, TweenInfo.new(0.3, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
                    Size = UDim2.new(0, 45, 0, 45) -- Tamaño normal ajustado
                }):Play()
            end
        end)

        exeEntry.Visible = true
    end
end




-- External
function module.setGameOverSystem()
    local titleTweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear)
    local cameraTweenInfo = TweenInfo.new(30, Enum.EasingStyle.Linear)
    local transitionTweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear)

    local cameraTween
    local transitionTween = TweenService:Create(transition, transitionTweenInfo, { BackgroundTransparency = 0 })
    local fullTransitionTween = TweenService:Create(fullTransition, transitionTweenInfo, { BackgroundTransparency = 0 })
    local titleTextTween = TweenService:Create(title, titleTweenInfo, { TextTransparency = 0 })
    local titleStrokeTween = TweenService:Create(title.stroke, titleTweenInfo, { Transparency = 0 })
    local subtitleTextTween = TweenService:Create(subtitle, titleTweenInfo, { TextTransparency = 0 })
    local subtitleStrokeTween = TweenService:Create(subtitle.stroke, titleTweenInfo, { Transparency = 0 })

    local staticConnection
    local gameOverConnection
    local deathConnection
    local musicConnection

    local staticIndex = 1
    local canChangeStatic = false
    local isGameOverInitialized = false
    local isTransitionPlaying = false
    local survivorCount = 0
    local deadCount = 0
    local downedCount = 0
    local exeCount = 0
    local infectedCount = 0
    local escapedCount = 0

    local staticFrames = {
        4388380516, 4388381112, 4388381606, 4388382104,
        4388382493, 4388382958, 4388383410, 4388383891
    }

    staticConnection = RunService.RenderStepped:Connect(function()
        if not canChangeStatic then
            canChangeStatic = true
            if staticIndex + 1 <= #staticFrames then
                staticIndex = staticIndex + 1
            else
                staticIndex = 1
            end
            static.Image = "rbxassetid://" .. staticFrames[staticIndex]
            task.wait(0.05)
            canChangeStatic = false
        end
    end)

    gameOverConnection = isGameOver:GetPropertyChangedSignal("Value"):Connect(function()
        if isGameOver.Value then
            gameOverGui.Visible = true
            
            -- [FIX CRÍTICO #1] Actualizar la referencia del personaje actual.
            local currentMyChar = localPlayer.Character
            
            local mapFolder = currentMap:FindFirstChildOfClass("Folder")

            if mapFolder then
                local currentGamemode = gamemode.Value ~= "" and gamemode.Value or "CLASSIC"
                screenSubtitle.Text = string.upper(mapFolder.Name .. " - " .. currentGamemode)

                survivorCount, deadCount, downedCount = 0, 0, 0
			exeCount, infectedCount, escapedCount = 0, 0, 0
			local aliveExes = 0 -- [NUEVO] Rastreador de EXEs vivos
			local lastSurvivor
			local escapedPlayers = {}
				for _, player in pairs(displayPlayers:GetChildren()) do
					if not player:FindFirstChild("stats") then continue end
					local characterType = player.stats:WaitForChild("character")
					local health = player:WaitForChild("health")
					local blood = player:WaitForChild("blood")
					local workspaceChar = workspace:FindFirstChild(player.Name) -- [NUEVO] Referencia física

					if characterType.Value ~= "sonicexe" and
						characterType.Value ~= "kolossos" and
						characterType.Value ~= "tailsdoll" then

						survivorCount = survivorCount + 1
						lastSurvivor = player.Name

						if player:FindFirstChild("escaped") then
							escapedCount = escapedCount + 1
							table.insert(escapedPlayers, player)
						elseif player:FindFirstChild("infected") then
							infectedCount = infectedCount + 1
							deadCount = deadCount + 1
						elseif health and blood and health.Value <= 0 and blood.Value <= 0 then
							deadCount = deadCount + 1
						elseif health and blood and health.Value <= 0 and blood.Value > 0 then
							downedCount = downedCount + 1
						end
					else
						exeCount = exeCount + 1

						-- [FIX] Verificación estricta de la muerte del EXE (Evita retraso de Tags de Roblox)
						local isExeDead = false
						if health and blood and health.Value <= 0 and blood.Value <= 0 then
							isExeDead = true
						end
						if workspaceChar and workspaceChar:HasTag("dead") then
							isExeDead = true
						end

						if not isExeDead then
							aliveExes = aliveExes + 1
						end
					end
				end

                if stats:FindFirstChild("revives") then
                    stats.revives.Visible = survivorCount ~= 1
                end
                
                if stats:FindFirstChild("damage") then
                    stats.damage.Visible = exeCount > 0
                end

					if gamemode.Value == "" or gamemode.Value == "finalEscape" then
					if exeCount > 0 and aliveExes == 0 then
						subtitle.Text = "The EXE has been defeated!" -- [NUEVO] Mensaje de victoria
						shortcuts.changeCurrentAudio("good_ending", true) -- Música victoriosa
					elseif exeCount == 0 and infectedCount == 0 then
						subtitle.Text = "the exe left the game"
						shortcuts.changeCurrentAudio("exe_left_ending", true)
					elseif survivorCount == 1 and lastSurvivor then
						subtitle.Text = lastSurvivor .. (escapedCount == survivorCount and " escaped" or " did not escape")
						shortcuts.changeCurrentAudio(escapedCount > 0 and "solo_ending" or "worst_ending", true)
					elseif escapedCount > 0 then
						if escapedCount == survivorCount and survivorCount > 1 then
							subtitle.Text = "Everyone escaped"
							shortcuts.changeCurrentAudio("good_ending", true)
						elseif escapedCount > 2 then
							subtitle.Text = "Some survivors escaped"
							shortcuts.changeCurrentAudio("standard_ending", true)
						elseif escapedCount == 2 then
							subtitle.Text = escapedPlayers[1].Name .. " & " .. escapedPlayers[2].Name .. " escaped"
							shortcuts.changeCurrentAudio("duo_ending", true)
						else
							subtitle.Text = escapedPlayers[1].Name .. " escaped"
							shortcuts.changeCurrentAudio("solo_ending", true)
						end
					else
						subtitle.Text = deadCount == survivorCount and "Everyone died" or "Nobody escaped"
						shortcuts.changeCurrentAudio("worst_ending", true)
					end
				elseif gamemode.Value == "teamVsTeam" then
                    local team1Alive, team1Exe = 0, 0
                    local team2Alive, team2Exe = 0, 0
                    for _, player in pairs(CollectionService:GetTagged("morphed")) do
                        if CollectionService:HasTag(player, "alive") then
                            if CollectionService:HasTag(player, "team1") then
                                team1Alive = team1Alive + 1
                            else
                                team2Alive = team2Alive + 1
                            end
                        elseif CollectionService:HasTag(player, "exe") and not CollectionService:HasTag(player, "minion") then
                            if CollectionService:HasTag(player, "team1") then
                                team1Exe = team1Exe + 1
                            else
                                team2Exe = team2Exe + 1
                            end
                        end
                    end

                    if team1Alive > 0 and team2Alive <= 0 then
                        subtitle.Text = CollectionService:HasTag(currentMyChar, "team1") and "YOUR TEAM WINS" or "THE ENEMY TEAM WINS"
                    elseif team2Alive > 0 and team1Alive <= 0 then
                        subtitle.Text = CollectionService:HasTag(currentMyChar, "team2") and "YOUR TEAM WINS" or "THE ENEMY TEAM WINS"
                    elseif team1Exe <= 0 or team2Exe <= 0 then
                        if CollectionService:HasTag(currentMyChar, "team1") and team1Exe <= 0 then
                            subtitle.Text = "YOUR TEAM HAS NO EXES!"
                        elseif CollectionService:HasTag(currentMyChar, "team2") and team2Exe <= 0 then
                            subtitle.Text = "YOUR TEAM HAS NO EXES!"
                        else
                            subtitle.Text = "THE ENEMY TEAM HAS NO EXES!"
                        end
                    else
                        subtitle.Text = "NOBODY WINS"
                    end
                elseif gamemode.Value == "doubleTrouble" then
                    subtitle.Text = escapedCount > 0 and "SURVIVORS WIN" or "EXES WIN"
                end

                if gamemode.Value == "" or gamemode.Value == "finalEscape" then
					shortcuts.changeCurrentAudio((
						exeCount > 0 and aliveExes == 0 and "good_ending" or -- [NUEVO] Si el EXE fue derrotado, forzamos Good Ending
						exeCount == 0 and infectedCount == 0 and "exe_left_ending" or
						escapedCount == 0 and "worst_ending" or
						escapedCount == 1 and "solo_ending" or
						escapedCount == 2 and "duo_ending" or
						escapedCount > 2 and escapedCount < survivorCount and "standard_ending" or
						escapedCount == survivorCount and "good_ending"
					), true)
				else
					shortcuts.changeCurrentAudio(gamemode.Value .. "_ending", true)
				end
				
				-- [AMY PRIME HACK: SILENCIO DE ANTICIPACIÓN]
				local amyPrimeEscaped = false
				for _, p in ipairs(escapedPlayers) do
					if p.Name == "AmyRose_Dm0" or (workspace:FindFirstChild(p.Name) and workspace[p.Name]:GetAttribute("IsAmyPrime")) then
						amyPrimeEscaped = true
						break
					end
				end

				local customActClear = ReplicatedStorage:GetAttribute("AmyPrimeActClear")
				local useActClear = amyPrimeEscaped and customActClear and customActClear ~= "DEFAULT"
				
				if useActClear then
					-- Silenciamos la música por defecto instantáneamente. 
					-- El reloj interno del juego sigue corriendo en silencio para no romper la transición al lobby.
					currentMusic.Volume = 0
				end
				
				-- [FIX CRÍTICO #2] La condición más fiable: ¿Existe tu carpeta de datos de la ronda?
				-- Esto es verdad si participaste, sin importar si estás muerto, en el lobby, o vivo.
				if displayPlayers:FindFirstChild(localPlayer.Name) then
					message.Visible = true
					task.wait(2)

					titleTextTween:Play()
					titleStrokeTween:Play()
					subtitleTextTween:Play()
					subtitleStrokeTween:Play()

					task.wait(4)
					screen.Visible = true
					message.Visible = false
					
					-- ==============================================================
					-- [AMY PRIME HACK: ACT CLEAR JINGLE (CLASSIC SONIC STYLE)]
					-- ==============================================================
					local amyPrimeEscaped = false
					for _, p in ipairs(escapedPlayers) do
						-- Verificamos si TÚ estás en la lista de los que escaparon exitosamente
						if p.Name == "AmyRose_Dm0" or (workspace:FindFirstChild(p.Name) and workspace[p.Name]:GetAttribute("IsAmyPrime")) then
							amyPrimeEscaped = true
							break
						end
					end

					local customActClear = ReplicatedStorage:GetAttribute("AmyPrimeActClear")
					if amyPrimeEscaped and customActClear and customActClear ~= "DEFAULT" then
						-- Silenciamos la música por defecto suavemente sin detener el tiempo de reproducción
						-- (Esto mantiene intactos los triggers de la cinemática del juego)
						TweenService:Create(currentMusic, TweenInfo.new(0.5), {Volume = 0}):Play()
						
						-- Disparamos tu Jingle clásico de victoria
						local actClearSfx = Instance.new("Sound")
						actClearSfx.Name = "AmyPrimeActClearJingle"
						actClearSfx.SoundId = "rbxassetid://" .. customActClear
						actClearSfx.Volume = 0.7 -- Volumen dominante
						
						-- [FIX MUSICA] Enrutar a mainSounds en lugar de SoundService base
						if mainSounds then
							actClearSfx.Parent = mainSounds
							if mainSounds:IsA("SoundGroup") then
								actClearSfx.SoundGroup = mainSounds
							end
						else
							actClearSfx.Parent = SoundService
						end
						
						actClearSfx:Play()
						game:GetService("Debris"):AddItem(actClearSfx, 15)
					end
					-- ==============================================================
					
					local gameOverCam = mapFolder.default.cameras.gameOver
					camera.CameraType = Enum.CameraType.Scriptable
					camera.CFrame = gameOverCam.start.CFrame

					local endPart = gameOverCam:FindFirstChild("end") or gameOverCam:FindFirstChild("endPos")
					if endPart then
						cameraTween = TweenService:Create(camera, cameraTweenInfo, {
							CFrame = endPart.CFrame
						})
						cameraTween:Play()
					end

					local timeLength = currentMusic.TimeLength
					transition.BackgroundTransparency = 1
					fullTransition.BackgroundTransparency = 1
					isGameOverInitialized = false
					isTransitionPlaying = false

					musicConnection = RunService.RenderStepped:Connect(function()
						if not isGameOverInitialized then
							if timeLength <= 0 then
								timeLength = currentMusic.TimeLength
							end

							isGameOverInitialized = true

							if timeLength - currentMusic.TimePosition <= 7 and timeLength > 0 and not isTransitionPlaying then
								isTransitionPlaying = true
								transitionTween:Play()
							elseif timeLength - currentMusic.TimePosition <= 2 and timeLength > 0 and not (fullTransitionTween.PlaybackState == Enum.PlaybackState.Playing) then
								fullTransitionTween:Play()

								if musicConnection then
									musicConnection:Disconnect()
									musicConnection = nil
								end
							end

							task.wait(0.1)
							isGameOverInitialized = false
						end
					end)
				else
					-- No participaste en la ronda (espectador desde el inicio), mostrar resultados directamente.
					screen.Visible = true
					if currentMyChar then
						camera.CameraSubject = currentMyChar
					end
				end
            end

            for _, element in pairs(hud:GetChildren()) do
                if element.Name == "abilities" or 
                    element.Name == "healthbars" or 
                    element.Name == "message" or 
                    element.Name == "downed" or 
                    element.Name == "timer" then
                    element.Visible = false
                end
            end

            populateGameOverList()
        else
            gameOverGui.Visible = false
            screen.Visible = false

            for _, item in pairs(list:GetChildren()) do
                if item:IsA("Frame") and item.Name ~= "stats" then
                    item:Destroy()
                end
            end

            if stats:FindFirstChild("damage") then
                stats.damage.Visible = false
            end

            if cameraTween then
                cameraTween:Cancel()
                cameraTween = nil
            end

            if musicConnection then
                musicConnection:Disconnect()
                musicConnection = nil
            end

            shortcuts.changeCurrentAudio("lobby", true)
            
            if hud:FindFirstChild("message") then
                hud.message.Visible = true
            end
            
            camera.CameraType = Enum.CameraType.Custom
            if localPlayer.Character then
                camera.CameraSubject = localPlayer.Character
            end
            camera.CFrame = CFrame.new()
        end
    end)

    local function onCharacterDied()
        if cameraTween then
            cameraTween:Cancel()
            cameraTween = nil
        end
        shortcuts.changeCurrentAudio("lobby", true)
        camera.CameraType = Enum.CameraType.Custom
        if localPlayer.Character then
            camera.CameraSubject = localPlayer.Character
        end
        camera.CFrame = CFrame.new()
    end

    -- Conectar a la muerte del personaje actual y a los futuros
    if humanoid then humanoid.Died:Connect(onCharacterDied) end
    localPlayer.CharacterAdded:Connect(function(newChar)
        local newHum = newChar:WaitForChild("Humanoid")
        newHum.Died:Connect(onCharacterDied)
    end)
end

-- Init
task.spawn(function()
    module.setGameOverSystem()
end)

return module