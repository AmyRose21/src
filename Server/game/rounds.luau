--!strict
-- Server/game/rounds.luau
-- FIX: Lógica de fin de ronda, Final Escape sin bugs visuales, y Raycast Anti-Atasco en el suelo.

local rounds = {}

-- // SERVICIOS //
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- // REFERENCIAS //
local assetsFolder = ServerStorage:WaitForChild("assets")
local gameFolder = workspace:FindFirstChild("game")
local gameCurrentMap = gameFolder:FindFirstChild("currentMap")
local globalFolder = ServerScriptService:FindFirstChild("global")
local signalsFolder = globalFolder:FindFirstChild("signals")
local studioSettings = globalFolder:FindFirstChild("studioSettings")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local modulesFolder = ServerScriptService:FindFirstChild("modules")

-- // VARIABLES DE ESTADO //
local selectionTimer = settingsDisplay:WaitForChild("selectionTimer")
local intermissionTimer = settingsDisplay:WaitForChild("intermission")
local ingameTimer = settingsDisplay:WaitForChild("ingameTimer")
local gameMessage = settingsDisplay:WaitForChild("message")
local lockedIntermission = settingsDisplay:WaitForChild("lockIntermission")
local gameOverValue = settingsDisplay:WaitForChild("gameOver")
local gamemodeValue = settingsDisplay:WaitForChild("gamemode")

-- // MÓDULOS //
local replication = require(serverGameFolder:FindFirstChild("replication"))
local mapsModule = require(serverGameFolder:FindFirstChild("maps"))
local playerModule = require(serverGameFolder:FindFirstChild("player"))
local exeList = require(serverGameFolder:FindFirstChild("exeList"))
local revives = require(serverGameFolder:FindFirstChild("revives"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local stunModule = require(serverGameFolder:FindFirstChild("stunning"))
local guiModule = require(serverGameFolder:FindFirstChild("gui"))
local amyMusicManager = require(modulesFolder:FindFirstChild("AmyMusicManager"))

-- // SIGNALS //
local signal_RoundStarted = signalsFolder:WaitForChild("roundStarted")
local signal_RoundEnded = signalsFolder:WaitForChild("roundEnded")
local signal_SkipMap = signalsFolder:WaitForChild("skipMap")

-- [FIX FINAL ESCAPE] Remote que avisa al cliente en cada salto de zona, para
-- refrescar la musica de la zona nueva, el entorno (cielo/ambiente) y soltar
-- la camara de modo espectador en la que quedaba clavado el que escapó.
local zoneChangedRemote = ReplicatedStorage:FindFirstChild("finalEscapeZone")
if not zoneChangedRemote then
	zoneChangedRemote = Instance.new("RemoteEvent")
	zoneChangedRemote.Name = "finalEscapeZone"
	zoneChangedRemote.Parent = ReplicatedStorage
end

-- // CONFIGURACIÓN //
local disableStudioTest = false
local isStudio = not disableStudioTest and RunService:IsStudio()

local CHARACTER_NAMES = {
        "sonicexe", "kolossos", "tailsdoll", "tails", "knuckles", "eggman",
        "amy", "cream", "sally", "shadow", "rouge", "metalsonic",
        "silver", "blaze", "sallytrue", "amylegacy", "amyrosefrontier", "amyspectr" , "sallyspect", "lilac", -- [FIX] se quito el amylegacy duplicado
        "dante", -- [DANTE PARTE 1] limpieza de tags del rig nativo
        "thekit" -- [THE KIT · S74] limpieza de tags
}

-- // TABLAS DE CONTROL //
local ringEscapeCooldowns = {}
local dullRingEscapeCooldowns = {}
local haveWentToReactorStage = {}
local activeThreads = {} -- Control de corrutinas para limpieza

-- Variables de Estado
local isRoundActive = false
local hasExitSpawned = false
local hasDullRingSpawned = false
local hasStage2DamageStarted = false
local intermissionMap = nil -- Mapa seleccionado durante la intermisión

-- // HELPERS //

local function cleanupThreads()
        local runningThread = coroutine.running()
        for key, thread in pairs(activeThreads) do
                -- [FIX DEFINITIVO] Usar pcall para ignorar de forma segura el error si el hilo ya ha terminado.
                -- [S69 · FINAL ESCAPE] El bucle de partida llama a esto DESDE DENTRO: cancelar el hilo
                -- que se esta ejecutando no esta permitido (task.cancel errora; el pcall lo tragaba).
                -- Se omite explicitamente: el bucle termina solo con su `break` y la entrada se borra.
                if thread and thread ~= runningThread then
                        pcall(task.cancel, thread)
                end
                activeThreads[key] = nil
        end
end

-- [S69 · FINAL ESCAPE · ZONA LISTA] Confirmacion de los clientes en el salto de zona.
-- El servidor ancla a los jugadores en el mapa nuevo, avisa (name, "prepare") y espera a
-- que cada cliente responda (name, "ready") = "ya tengo el mapa replicado y suelo bajo
-- mi personaje" antes de soltarlos. Antes habia 2 s fijos: en telefonos lentos con mapas
-- de 20-47 mil instancias el suelo aun no habia llegado, el personaje caia al vacio y el
-- rescate lo mandaba a espectador. Ahora: minimo 2 s + confirmaciones (max. 3 s mas).
local zoneReadyPlayers: { [Player]: boolean } = {}
local currentZoneName: string? = nil
zoneChangedRemote.OnServerEvent:Connect(function(player, mapName, phase)
        -- (player siempre es el Player que disparo el RemoteEvent: el motor lo garantiza)
        if phase ~= "ready" or typeof(mapName) ~= "string" or player == nil then
                return
        end
        if currentZoneName == nil or currentZoneName ~= mapName then
                return -- confirmacion de una zona anterior: se ignora
        end
        zoneReadyPlayers[player] = true
end)

local function cleanUpMapObjects()
        -- Limpieza de entidades dinámicas
        for _, obj in ipairs(gameFolder:GetChildren()) do
                if obj:HasTag("turret") or obj.Name == "destroyedTurret" or obj:HasTag("destroyedTurret") or obj:HasTag("barrier") then
                        obj:Destroy()
                end
        end
        
        -- Limpieza de proyectiles sueltos
        for _, obj in ipairs(workspace:GetChildren()) do
                if obj.Name == "pickUpHammer" or obj.Name == "orb" or obj.Name == "HeatwaveRadius" then
                        obj:Destroy()
                end
        end
end

-- [FIX DUMMYS FANTASMA] Limpieza de dummys de prueba y sus displayPlayers.
-- Sin esta funcion, los dummys quedan en workspace con tags (in-game, alive, exe, etc.)
-- y aparecen al fondo de la camara en la siguiente seleccion de personajes.
local function cleanupDummies()
        -- 1. Dummys del DummySetup.server.luau (tag "Dummy") y del DummySpawnerSystem.luau (tag "ActiveTestDummy")
        local dummyTags = {"Dummy", "ActiveTestDummy"}
        for _, tagName in ipairs(dummyTags) do
                for _, dummy in ipairs(CollectionService:GetTagged(tagName)) do
                        -- Quitar todos los tags de juego antes de destruir, por si algun sistema los referencia
                        pcall(function()
                                for _, t in ipairs(dummy:GetTags()) do
                                        if t ~= tagName and t ~= "Dummy" and t ~= "ActiveTestDummy" then
                                                dummy:RemoveTag(t)
                                        end
                                end
                        end)
                        dummy:Destroy()
                end
        end

        -- 2. Limpiar la carpeta displayPlayers de cualquier entrada Dummy_ o que empiece con "Dummy"
        if displayPlayers then
                for _, child in ipairs(displayPlayers:GetChildren()) do
                        if string.find(child.Name, "Dummy") or string.sub(child.Name, 1, 6) == "Dummy_" then
                                child:Destroy()
                        end
                end
        end

        -- 3. Limpiar proxies globales (si DummySetup los creo)
        if _G.DummyProxies then
                table.clear(_G.DummyProxies)
        end
end

local function countPlayersWithCanPlayTag(): number
        local count = 0
        for _, player in ipairs(Players:GetPlayers()) do
                if player.Character and player.Character:HasTag("canPlay") then
                        count += 1
                end
        end
        return count
end

local function calculateRoundTime(): number
        if isStudio and studioSettings:FindFirstChild("ingameTimer") then
                return studioSettings.ingameTimer.Value or 999
        end

        local survivorCount = 0
        for _, player in ipairs(Players:GetPlayers()) do
                if player.Character and player.Character:HasTag("in-game") then
                        survivorCount += 1
                end
        end

        if survivorCount <= 1 then return 180 end
        if survivorCount == 2 then return 220 end
        if survivorCount == 3 then return 280 end
        if survivorCount == 4 then return 320 end
        if survivorCount == 5 then return 350 end
        if survivorCount == 6 then return 400 end
        
        return 400 + (survivorCount - 7) * 50
end

-- // API PÚBLICA //

function rounds.inProgress(): boolean
        return isRoundActive
end

function rounds.getTime(): number
        return ingameTimer.Value or 0
end

function rounds.skipMap()
        -- Solo funciona durante la intermisión (lobby), no durante una ronda activa
        if isRoundActive then return end
        if not intermissionMap then return end

        -- Re-rollear un mapa diferente
        local newMap = mapsModule.rollRandom()
        intermissionMap = newMap
        mapsModule.changeMapBillboard(newMap.name)
        gameMessage.Value = "MAP CHANGED: " .. string.upper(newMap.name)
end

-- // LÓGICA DEL JUEGO //

local function resetForNextRound()
        gameOverValue.Value = false
        displayPlayers:ClearAllChildren()
        cleanupDummies() -- [FIX DUMMYS FANTASMA] Limpiar dummys antes de resetear la ronda

        for _, p in ipairs(Players:GetPlayers()) do
                if p.Character then
                        p.Character:RemoveTag("in-game")
                        p.Character:RemoveTag("alive")
                        p.Character:RemoveTag("exe")
                        p.Character:RemoveTag("morphed")
                        p.Character:RemoveTag("blackout")

                        for _, name in ipairs(CHARACTER_NAMES) do
                                p.Character:RemoveTag(name)
                        end
                        
                        local hum = p.Character:FindFirstChild("Humanoid")
                        if hum then hum.Health = 0 end
                end
        end
        
        task.wait(1)

        mapsModule.cleanup()
        revives.resetAllEligibilities()
        exeList.passExeAndCycle()
        
        hasExitSpawned = false
        hasDullRingSpawned = false
        hasStage2DamageStarted = false
        haveWentToReactorStage = {}
        
        task.delay(2, function()
                rounds.startIntermissionLoop()
        end)
end

function rounds.endRound()
        if not isRoundActive then return end

        isRoundActive = false
        cleanUpMapObjects()
        cleanupDummies() -- [FIX DUMMYS FANTASMA] Limpiar dummys de inmediato, no esperar 35s de cinematica
        cleanupThreads()

        -- Iniciar secuencia de Game Over
        gameOverValue.Value = true
        gameMessage.Value = "GAME OVER!"
        signal_RoundEnded:Fire()
        amyMusicManager.onRoundEnd()
        
        -- Notificar a los clientes para reiniciar el fanart
        local roundEndedRemote = ReplicatedStorage:FindFirstChild("roundEnded")
        if roundEndedRemote then
                roundEndedRemote:FireAllClients()
        end

        -- Programar la limpieza DESPUÉS del tiempo de la cinemática (33s + 2s de margen)
        task.delay(35, resetForNextRound)
end

-- Bucle de aparición de Anillos Rojos
local function startRedRingSpawner()
        activeThreads["RedRingSpawner"] = task.spawn(function()
                while isRoundActive do
                        task.wait(30)
                        if not isRoundActive then break end

                        local currentMap, _ : any = mapsModule.get(true)
                        if not currentMap then continue end

                        local default = currentMap:FindFirstChild("default")
                        local ringSpawns = default and default:FindFirstChild("rings")
                        
                        if ringSpawns then
                                -- Anillos Asegurados
                                local secured = ringSpawns:FindFirstChild("secured")
                                if secured then
                                        for _, spawnPoint in pairs(secured:GetChildren()) do
                                                if not spawnPoint:FindFirstChild("red ring") then
                                                        local ring = assetsFolder:FindFirstChild("red ring"):Clone()
                                                        ring.Parent = spawnPoint
                                                        ring:PivotTo(CFrame.new(spawnPoint.Position + Vector3.new(0, 1, 0)))
                                                end
                                        end
                                end

                                -- Anillos Aleatorios
                                local randomized = ringSpawns:FindFirstChild("randomized")
                                if randomized then
                                        local children = randomized:GetChildren()
                                        if #children > 0 then
                                                local randomSpot = children[math.random(1, #children)]
                                                if not randomSpot:FindFirstChild("red ring") then
                                                        local ring = assetsFolder:FindFirstChild("red ring"):Clone()
                                                        ring.Parent = randomSpot
                                                        ring:PivotTo(CFrame.new(randomSpot.Position + Vector3.new(0, 5, 0)))
                                                end
                                        end
                                end
                        end
                end
        end)
end

-- Bucle Principal de la Partida (Victoria/Derrota/Tiempo)
local function beginMatchLoop()
        local roundTime = calculateRoundTime()
        ingameTimer.Value = roundTime
        
        activeThreads["MatchLoop"] = task.spawn(function()
                while isRoundActive do
                        task.wait(1)
                        if not isRoundActive then break end

                        -- 1. Chequeo de Jugadores
                        local hasExe = false
                        local hasSurvivor = false
                        local totalInGame = 0
                        local team1Count = 0
                        local team2Count = 0

                        for _, p in ipairs(Players:GetPlayers()) do
                                local c = p.Character
                                if c and c:HasTag("in-game") then
                                        totalInGame += 1
                                        
                                        -- Verificación absoluta: Revisa la vida en displayPlayers además del tag
                                        -- [S76 · THE KIT "SAVE & LOAD"] The Kit muerto con un save queda unos segundos a la
                                        -- espera de ESPACIO (habilidad beta); la marca TheKitLoadPending la pone el servidor
                                        -- (abilities/thekit.luau). Mientras dure, cuenta como superviviente: la ronda no termina
                                        -- por un "muerto" que todavia puede continuar desde su punto de guardado.
                                        local kitWaiting = c:GetAttribute("TheKitLoadPending") == true
                                        local isAlive = not c:HasTag("dead") or kitWaiting
                                        local disp = displayPlayers:FindFirstChild(p.Name)
                                        if disp then
                                                local hp = disp:FindFirstChild("health")
                                                local blood = disp:FindFirstChild("blood")
                                                -- [S63 · KC "nota falsa"] Si el marcador esta en ILUSION
                                                -- (King Crimson), su vida a 0 NO es real: no se le pone la
                                                -- etiqueta de muerta y NO termina la ronda. La marca la pone
                                                -- el servidor (StandPowers) mientras dura el tiempo borrado.
                                                if hp and blood and hp.Value <= 0 and blood.Value <= 0
                                                        and disp:GetAttribute("KCPhantom") ~= true and not kitWaiting then
                                                        isAlive = false
                                                        if not c:HasTag("dead") then c:AddTag("dead") end
                                                end
                                        end

                                        if c:HasTag("exe") and isAlive then hasExe = true end
                                        if (c:HasTag("alive") or kitWaiting) and isAlive then hasSurvivor = true end
                                        
                                        if gamemodeValue.Value == "teamVsTeam" then
                                                if c:HasTag("alive") then
                                                        if c:HasTag("team1") then team1Count += 1 end
                                                        if c:HasTag("team2") then team2Count += 1 end
                                                end
                                        end
                                end
                        end

                        -- 2. Condiciones de Fin
                        local shouldEnd = false

                        if totalInGame == 0 and not isStudio then
                                shouldEnd = true
                        elseif not isStudio then
                                if gamemodeValue.Value == "teamVsTeam" then
                                        if team1Count == 0 or team2Count == 0 then shouldEnd = true end
                                else
                                        if (not hasExe or not hasSurvivor) then shouldEnd = true end
                                end
                        end
                        
                        -- =========================================================
                        -- MODO SEGURIDAD: ALMA DE AMY PRIME
                        -- =========================================================
                        local isSomeoneWaitingForSoul = #CollectionService:GetTagged("WaitingForSoul") > 0
                        local isLMS = ReplicatedStorage:GetAttribute("LMSActive") == true

                        if isSomeoneWaitingForSoul then
                                shouldEnd = false -- Cancelamos el Game Over
                                -- Solo pausamos el tiempo si estamos en LMS
                                if isLMS then
                                        settingsDisplay.ingameTimer:SetAttribute("StopTimer", true)
                                end
                        else
                                -- Si ya decidió y estamos en LMS, reanudamos el tiempo
                                if isLMS and settingsDisplay.ingameTimer:GetAttribute("StopTimer") then
                                        settingsDisplay.ingameTimer:SetAttribute("StopTimer", nil)
                                end
                        end
                        -- =========================================================

                        -- 3. Gestión del Tiempo
                        if ingameTimer.Value <= 0 then
                                shouldEnd = true
                        else
                                -- [S60 · THE WORLD] Con el tiempo detenido por un stand el
                                -- tiempo de la partida tampoco corre (lo pone StandPowers).
                                if not ingameTimer:GetAttribute("StopTimer") and not ingameTimer:GetAttribute("StandTimeStopped") then
                                        gameMessage.Value = "GAME IN PROGRESS... (" .. tostring(ingameTimer.Value) .. ")"
                                        ingameTimer.Value -= 1
                                end
                                
                                -- Eventos por Tiempo
                                local mapName = mapsModule.getName()
                                
                                -- Dull Ring (Not Perfect)
                                if ingameTimer.Value <= 140 and mapName == "not perfect" and not hasDullRingSpawned then
                                        rounds.prepareDullRing()
                                end

                                -- Daño de Fase 2 (Not Perfect)
                                if ingameTimer.Value <= 100 and mapName == "not perfect" and not hasStage2DamageStarted then
                                        hasStage2DamageStarted = true
                                        activeThreads["Stage2Damage"] = task.spawn(function()
                                                while isRoundActive do
                                                        for _, p in ipairs(Players:GetPlayers()) do
                                                                if p.Character and p.Character:HasTag("in-game") and not p.Character:HasTag("exe") then
                                                                        local d = displayPlayers:FindFirstChild(p.Name)
                                                                        local reactorInfo = guiModule.getPlayerStats(p, {"reactorZone"})
                                                                        
                                                                        -- Si no escapó por el anillo aburrido
                                                                        if not table.find(haveWentToReactorStage, p) then
                                                                                -- Forzar cambio de ambiente visual
                                                                                if reactorInfo and reactorInfo.reactorZone ~= "not perfect stage 2" then
                                                                                        guiModule.changeReactorState(p, "not perfect stage 2")
                                                                                end
                                                                                
                                                                                -- Aplicar daño
                                                                                if d then
                                                                                        local hp = d:FindFirstChild("health") :: NumberValue
                                                                                        local blood = d:FindFirstChild("blood") :: NumberValue
                                                                                        
                                                                                        if hp and hp.Value > 0 then
                                                                                                hp.Value = math.max(0, hp.Value - 5)
                                                                                                replication.handleReplication(p, "setHurtFrame")
                                                                                        elseif blood and blood.Value > 0 then
                                                                                                blood.Value = math.max(0, blood.Value - 5)
                                                                                                replication.handleReplication(p, "setHurtFrame")
                                                                                        end
                                                                                end
                                                                        end
                                                                end
                                                        end
                                                        task.wait(5)
                                                end
                                        end)
                                end

                                -- Salida (Escape Ring)
                                if ingameTimer.Value <= 80 and not hasExitSpawned and gamemodeValue.Value ~= "teamVsTeam" then
                                        rounds.prepareExit()
                                end
                        end

                        if shouldEnd then
                                local isFinalEscape = (gamemodeValue.Value == "finalEscape")
                                local escapedPlayers = {}
                                local leftBehindPlayers = {}
                                local currentExe = nil

                                for _, p in ipairs(Players:GetPlayers()) do
                                        local disp = displayPlayers:FindFirstChild(p.Name)
                                        if disp and disp:FindFirstChild("escaped") then
                                                table.insert(escapedPlayers, p)
                                        else
                                                if p.Character and p.Character:HasTag("alive") then
                                                        table.insert(leftBehindPlayers, p)
                                                elseif p.Character and p.Character:HasTag("exe") then
                                                        currentExe = p
                                                end
                                        end
                                end

                                local currentMapName = mapsModule.getName()
                                local nextMapName = nil

                                -- Solo viaja si el EXE está vivo. Si no, debe declarar la victoria directamente.
                                if isFinalEscape and hasExe and #escapedPlayers > 0 then
                                        if currentMapName == "hill" or currentMapName == "GREEN HILL" then
                                                nextMapName = (math.random(1, 2) == 1) and "not perfect" or "hide and seek"
                                        elseif currentMapName == "not perfect" then nextMapName = "kind and fair"
                                        elseif currentMapName == "kind and fair" then nextMapName = "act 9"
                                        elseif currentMapName == "hide and seek" then nextMapName = "hide and seek act 2"
                                        elseif currentMapName == "hide and seek act 2" then nextMapName = "you can't run"
                                        elseif currentMapName == "you can't run" then nextMapName = "base"
                                        elseif currentMapName == "base" then nextMapName = "..."
                                        end
                                end

                                if nextMapName then
                                        isRoundActive = false
                                        cleanupThreads()
                                        gameMessage.Value = "ESCAPED! TRAVELING TO NEXT ZONE..."
                                        -- [FIX FINAL ESCAPE] Barrido TOTAL de los que no escaparon: antes solo se
                                        -- mataba a los taggeados 'alive', y los downed/agarrados quedaban colgados
                                        -- en el mapa viejo (que se destruye) o llegaban a la zona nueva en estado roto.
                                        for _, p in ipairs(Players:GetPlayers()) do
                                                local c = p.Character
                                                local disp = displayPlayers:FindFirstChild(p.Name)
                                                local didEscape = disp and disp:FindFirstChild("escaped") ~= nil
                                                if c and not didEscape and c:HasTag("in-game") then
                                                        c:RemoveTag("in-game")
                                                        c:RemoveTag("alive")
                                                        local hum = c:FindFirstChild("Humanoid")
                                                        if hum and hum.Health > 0 then
                                                                hum.Health = 0
                                                        end
                                                end
                                        end
                                        task.wait(3)
                                        for _, p in ipairs(escapedPlayers) do
                                                local disp = displayPlayers:FindFirstChild(p.Name)
                                                if disp and disp:FindFirstChild("health") then
                                                        local hp = disp.health
                                                        local max = hp:GetAttribute("maxHealth") or 100
                                                        hp.Value = math.min(max, hp.Value + 20)
                                                end
                                        end
                                        if currentExe then
                                                local disp = displayPlayers:FindFirstChild(currentExe.Name)
                                                if disp and disp:FindFirstChild("health") then
                                                        local hp = disp.health
                                                        local max = hp:GetAttribute("maxHealth") or 100
                                                        hp.Value = math.min(max, hp.Value + 50)
                                                end
                                        end
                                        cleanUpMapObjects()
                                        hasExitSpawned = false
                                        hasDullRingSpawned = false
                                        hasStage2DamageStarted = false
                                        haveWentToReactorStage = {}
                                        local nextMapData = mapsModule.rollRandom(nextMapName)
                                        -- [S69] nueva zona: se reinician las confirmaciones de los clientes
                                        table.clear(zoneReadyPlayers)
                                        currentZoneName = nextMapData and nextMapData.name or nil
                                        if not nextMapData then
                                                -- [FIX FINAL ESCAPE] endRound exige isRoundActive=true; aqui ya valia false
                                                -- desde el inicio de la transicion y el Game Over nunca se disparaba.
                                                isRoundActive = true
                                                rounds.endRound()
                                                break
                                        end
                                        mapsModule.cleanup()
                                        mapsModule.addMap(nextMapData)
                                        mapsModule.changeMapBillboard(nextMapData.name)

                                        -- [FIX] Darle tiempo al cliente para que renderice el mapa y no caigan al vacío
                                        task.wait(2)

                                        local participants = {}
                                        for _, p in ipairs(escapedPlayers) do
                                                if p.Character then
                                                        local disp = displayPlayers:FindFirstChild(p.Name)
                                                        if disp and disp:FindFirstChild("escaped") then
                                                                disp.escaped:Destroy()
                                                        end
                                                        p.Character:AddTag("morphed")
                                                        p.Character:AddTag("alive")
                                                        p.Character:AddTag("in-game")

                                                        -- [FIX] Ya no usamos el tag "selecting" para evitar bugeos en la UI
                                                        -- [FIX FINAL ESCAPE] TP con reintentos: antes, si el mapa tardaba o no tenia
                                                        -- spawns validos, el TP fallaba EN SILENCIO y el jugador se quedaba clavado
                                                        -- en la caja negra (el famoso 'sitio tp') durante toda la zona.
                                                        local tpOk = false
                                                        for _intento = 1, 3 do
                                                                tpOk = playerModule.teleportRandomLocation(p, false)
                                                                if tpOk then break end
                                                                task.wait(1)
                                                        end
                                                        if tpOk then
                                                                table.insert(participants, p)

                                                                -- [FIX] Anclamos al jugador para evitar que caiga al vacío mientras carga
                                                                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                                                                if hrp then hrp.Anchored = true end
                                                        else
                                                                -- El mapa no lo recibio: espectador limpio en la caja negra
                                                                p.Character:RemoveTag("in-game")
                                                                p.Character:RemoveTag("alive")
                                                                p.Character:RemoveTag("morphed")
                                                                playerModule.teleportToBlackBox(p)
                                                                task.delay(0.2, function()
                                                                        if p.Parent then guiModule.showSpectate(p) end
                                                                end)
                                                        end

                                                        local pGui = p:FindFirstChild("PlayerGui")
                                                        if pGui then
                                                                local hud = pGui:FindFirstChild("gui") and pGui.gui:FindFirstChild("hud")
                                                                if hud then
                                                                        if hud:FindFirstChild("spectate") then hud.spectate.Visible = false end
                                                                        if hud:FindFirstChild("selection") then hud.selection.Visible = false end
                                                                        if hud:FindFirstChild("abilities") then hud.abilities.Visible = true end
                                                                        if hud:FindFirstChild("timer") then hud.timer.Visible = true end
                                                                        if hud:FindFirstChild("healthbars") then
                                                                                hud.healthbars.Visible = false
                                                                        end
                                                                        local intro = hud:FindFirstChild("intro")
                                                                        if intro then
                                                                                local dummiesF = intro:FindFirstChild("dummies")
                                                                                if dummiesF then
                                                                                        for _, child in ipairs(dummiesF:GetChildren()) do
                                                                                                if child.Name ~= "playerTemplate" and child.Name ~= "exeTemplate" then
                                                                                                        child:Destroy()
                                                                                                end
                                                                                        end
                                                                                end
                                                                        end
                                                                end
                                                        end
                                                end
                                        end
                                        if currentExe then
                                                if currentExe.Character then
                                                        currentExe.Character:AddTag("morphed")
                                                        currentExe.Character:AddTag("in-game")
                                                        currentExe.Character:AddTag("exe")
                                                end
                                                -- [FIX FINAL ESCAPE] El exe tambien con reintentos (side2 y si no side1).
                                                -- Antes, si el lado del exe no existia, el TP fallaba en silencio y el exe
                                                -- quedaba cayendo en el vacio del mapa viejo con el anti-caida re-TP sin fin.
                                                local exeTpOk = false
                                                for _intentoExe = 1, 3 do
                                                        exeTpOk = playerModule.teleportRandomLocation(currentExe, true) or playerModule.teleportRandomLocation(currentExe, false)
                                                        if exeTpOk then break end
                                                        task.wait(1)
                                                end
                                                if exeTpOk then
                                                        table.insert(participants, currentExe)

                                                        -- [FIX] Anclamos al Exe también
                                                        local exHrp = currentExe.Character and currentExe.Character:FindFirstChild("HumanoidRootPart")
                                                        if exHrp then exHrp.Anchored = true end
                                                else
                                                        -- Sin exe no hay zona posible: Game Over normal (antes: ronda congelada)
                                                        task.wait(1)
                                                        isRoundActive = true
                                                        rounds.endRound()
                                                        return
                                                end

                                                local pGui = currentExe:FindFirstChild("PlayerGui")
                                                if pGui then
                                                        local hud = pGui:FindFirstChild("gui") and pGui.gui:FindFirstChild("hud")
                                                        if hud then
                                                                if hud:FindFirstChild("healthbars") then
                                                                        hud.healthbars.Visible = false
                                                                end
                                                                local intro = hud:FindFirstChild("intro")
                                                                if intro then
                                                                        local dummiesF = intro:FindFirstChild("dummies")
                                                                        if dummiesF then
                                                                                for _, child in ipairs(dummiesF:GetChildren()) do
                                                                                        if child.Name ~= "playerTemplate" and child.Name ~= "exeTemplate" then
                                                                                                child:Destroy()
                                                                                        end
                                                                                end
                                                                        end
                                                                end
                                                        end
                                                end
                                        end
                                        -- [S69 · FINAL ESCAPE] Aviso de salto de zona, en dos fases por el mismo RemoteEvent:
                                        --   (name, "prepare") AHORA, con todos ya anclados en el mapa nuevo. Cada cliente
                                        --   cubre la pantalla (transición), congela el movimiento, recupera su HUD y su
                                        --   cámara, cambia entorno/música, reproduce la intro del mapa NUEVO (nombre +
                                        --   animación, la misma del inicio de ronda) y, cuando ya tiene el suelo bajo su
                                        --   personaje, responde (name, "ready"). A TODOS los clientes: los espectadores
                                        --   también cambian de zona y su cielo/música deben seguir al mapa nuevo.
                                        --   Antes el aviso llegaba DESPUÉS de soltar el ancla y solo a los participantes:
                                        --   ni el nombre del mapa ni la animación salían, y las barras de vida quedaban
                                        --   ocultas (el cliente las esconde al cerrar el espectador y nadie las devolvía).
                                        zoneChangedRemote:FireAllClients(nextMapData.name, "prepare")
                                        isRoundActive = true
                                        task.spawn(function()
                                                -- [FIX FINAL ESCAPE] Ancla mas larga (antes 1s): con mapas grandes el cliente
                                                -- aun no habia replicado el suelo al desanclar y el personaje se caia al vacio.
                                                task.wait(2)

                                                -- [S69] Espera activa: hasta 3 s más mientras algún participante no haya
                                                -- confirmado ("ready") que ya tiene el mapa y el suelo. Tope para el que no
                                                -- responda (muy lento, desconectado, cliente modificado).
                                                local readyDeadline = os.clock() + 3
                                                while os.clock() < readyDeadline do
                                                        local waiting = false
                                                        for _, p in ipairs(participants) do
                                                                if p.Parent and p.Character and not zoneReadyPlayers[p] then
                                                                        waiting = true
                                                                        break
                                                                end
                                                        end
                                                        if not waiting then break end
                                                        task.wait(0.1)
                                                end

                                                local rescueCounts = {}
                                                local deathY = math.max(workspace.FallenPartsDestroyHeight + 50, -100) + 20

                                                -- [FIX] Raycast directo hacia abajo para asegurar que el suelo exista antes de desanclar
                                                -- [S69] Tres arreglos de "el personaje no se posiciona bien":
                                                --   · el rayo solo cuenta partes COLISIONABLES (RespectCanCollide): antes podía
                                                --     aterrizar encima de un hitbox/decoración invisible y quedar flotando;
                                                --   · llega 30 studs (antes 10): los spawns altos quedaban "sin suelo";
                                                --   · conserva hacia dónde mira el personaje (CFrame.new(pos) lo giraba al eje Z).
                                                local groundParams = RaycastParams.new()
                                                groundParams.FilterType = Enum.RaycastFilterType.Exclude
                                                groundParams.RespectCanCollide = true

                                                local function placeOnGround(p)
                                                        local c = p.Character
                                                        if not c or not c.Parent then return end
                                                        local hrp = c:FindFirstChild("HumanoidRootPart")
                                                        local hum = c:FindFirstChild("Humanoid")
                                                        if not hrp or not hum then return end
                                                        hrp.AssemblyLinearVelocity = Vector3.zero
                                                        hrp.AssemblyAngularVelocity = Vector3.zero
                                                        hum.PlatformStand = false
                                                        hum.Sit = false
                                                        hum:ChangeState(Enum.HumanoidStateType.GettingUp)

                                                        local look = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
                                                        if look.Magnitude < 0.001 then
                                                                look = Vector3.new(0, 0, -1)
                                                        end
                                                        local position = hrp.Position
                                                        groundParams.FilterDescendantsInstances = {c}
                                                        local hit = workspace:Raycast(position, Vector3.new(0, -30, 0), groundParams)
                                                        if hit then
                                                                local hipHeight = hum.HipHeight > 0 and hum.HipHeight or 2
                                                                position = hit.Position + Vector3.new(0, hipHeight + (hrp.Size.Y / 2) + 0.5, 0)
                                                        end
                                                        -- sin suelo colisionable debajo: se queda donde el spawn lo puso
                                                        -- (el vigilante de abajo lo rescata si de verdad cae)
                                                        hrp.CFrame = CFrame.lookAt(position, position + look)

                                                        -- [FIX] Lo desanclamos ya seguro en el suelo
                                                        hrp.Anchored = false
                                                end

                                                for _, p in ipairs(participants) do
                                                        if p.Character then
                                                                placeOnGround(p)
                                                        end
                                                end

                                                -- [S69] El aviso a los clientes ya se envió como "prepare" antes de la espera;
                                                -- aquí solo queda soltar a quien no respondió.

                                                signal_RoundStarted:Fire(participants, { mapData = nextMapData })
                                                amyMusicManager.onRoundStart()
                                                startRedRingSpawner()
                                                task.delay(12, function()
                                                        beginMatchLoop()
                                                end)

                                                -- [FIX FINAL ESCAPE] Vigilancia post-desanclaje: si el cliente aun no cargo el
                                                -- suelo y el personaje se empieza a caer, lo rescatamos (re-TP + ancla breve)
                                                -- en vez de dejarlo en el bucle infinito de TP del anti-caida.
                                                local watchDeadline = os.clock() + 6
                                                while os.clock() < watchDeadline and isRoundActive do
                                                        task.wait(0.5)
                                                        for _, p in ipairs(participants) do
                                                                local c = p.Character
                                                                if c and c:HasTag("in-game") then
                                                                        local hrp = c:FindFirstChild("HumanoidRootPart")
                                                                        local hum = c:FindFirstChild("Humanoid")
                                                                        if hrp and hum and hum.Health > 0 and not hrp.Anchored and hrp.Position.Y < deathY then
                                                                                rescueCounts[p] = (rescueCounts[p] or 0) + 1
                                                                                if rescueCounts[p] <= 3 then
                                                                                        playerModule.teleportRandomLocation(p, c:HasTag("exe"))
                                                                                        hrp.Anchored = true
                                                                                        task.delay(1.5, function()
                                                                                                if p.Parent and p.Character and isRoundActive then
                                                                                                        placeOnGround(p)
                                                                                                end
                                                                                        end)
                                                                                else
                                                                                        -- Este cliente no logro cargar la zona: espectador limpio
                                                                                        c:RemoveTag("in-game")
                                                                                        c:RemoveTag("alive")
                                                                                        c:RemoveTag("morphed")
                                                                                        playerModule.teleportToBlackBox(p)
                                                                                        guiModule.showSpectate(p)
                                                                                end
                                                                        end
                                                                end
                                                        end
                                                end
                                        end)
                                        break
                                else
                                        rounds.endRound()
                                        break
                                end
                        end
                end
        end)
end

-- Fase de Selección de Personajes
local function processSelectionPhase()
        selectionTimer.Value = 30
        
        while selectionTimer.Value > 0 do
                task.wait(1)
                
                -- Chequeo de cancelaciones (Jugadores saliendo)
                if not isStudio then
                        local exes, survivors, total = 0, 0, 0
                        for _, p in ipairs(Players:GetPlayers()) do
                                local c = p.Character
                                if c and (c:HasTag("selecting") or c:HasTag("selected")) then
                                        total += 1
                                        if c:HasTag("exe") then exes += 1 else survivors += 1 end
                                end
                        end
                        
                        local abort = false
                        local reason = ""
                        
                        if gamemodeValue.Value == "teamVsTeam" and total < 4 then
                                abort = true; reason = "NOT ENOUGH PLAYERS FOR TVT!"
                        elseif gamemodeValue.Value == "doubleTrouble" then
                                if exes < 2 then abort = true; reason = "AN EXE LEFT!" end
                                if survivors < 1 then abort = true; reason = "SURVIVORS LEFT!" end
                        else -- Classic
                                if exes < 1 then abort = true; reason = "EXE LEFT!" end
                                if survivors < 1 then abort = true; reason = "ALL SURVIVORS LEFT!" end
                        end
                        
                        if abort then
                                gameMessage.Value = reason .. " RESTARTING..."
                                selectionTimer.Value = 0
                                intermissionTimer.Value = 15
                                
                                -- Resetear a todos
                                for _, p in ipairs(Players:GetPlayers()) do
                                        if p.Character then
                                                p.Character:RemoveTag("selecting"); p.Character:RemoveTag("selected")
                                                p.Character:RemoveTag("exe"); p.Character:RemoveTag("morphed")
                                                p:LoadCharacter()
                                        end
                                end
                                displayPlayers:ClearAllChildren()

                                -- [FIX PROTECCIÓN DE SELECCIÓN]: Avisar a los sistemas que la ronda se canceló
                                signal_RoundEnded:Fire()
                                cleanUpMapObjects()
                                cleanupDummies() -- [FIX DUMMYS FANTASMA] Limpiar dummys al abortar seleccion
                                mapsModule.cleanup()
                                
                                -- Reiniciar ciclo
                                rounds.startIntermissionLoop()
                                return 
                        end
                end

                -- Reducción de tiempo si todos eligieron
                local allReady = true
                local count = 0
                for _, p in ipairs(Players:GetPlayers()) do
                        if p.Character and p.Character:HasTag("canPlay") then
                                count += 1
                                if not p.Character:HasTag("morphed") then allReady = false end
                        end
                end

                if count > 0 and allReady and selectionTimer.Value > 4 then
                        selectionTimer.Value = 4
                end

                selectionTimer.Value = math.max(0, selectionTimer.Value - 1)
                gameMessage.Value = "PLAYERS ARE SELECTING... (" .. tostring(selectionTimer.Value) .. ")"
        end
        
        -- Fin de Selección: Validar e Iniciar
        local finalPlayers = {}
        local morphedExes = 0
        local morphedSurvivors = 0
        
        for _, p in ipairs(Players:GetPlayers()) do
                if p.Character and p.Character:HasTag("selected") then
                        -- Limpiar tags de selección
                        p.Character:RemoveTag("selecting")
                        
                        -- Si no eligió personaje a tiempo, forzar carga
                        if not p.Character:HasTag("morphed") then
                                p:LoadCharacter()
                        else
                                -- Jugador válido
                                table.insert(finalPlayers, p)
                                if p.Character:HasTag("exe") then
                                        morphedExes += 1
                                else
                                        morphedSurvivors += 1
                                end
                        end
                end
        end
        
        -- [NUEVO] PROTECCIÓN DE INICIO DE RONDA
        local abortRound = false
        local abortReason = ""
        
        if not isStudio then
                if gamemodeValue.Value == "doubleTrouble" then
                        if morphedExes < 2 then abortRound = true; abortReason = "NOT ENOUGH EXES SELECTED!" end
                        if morphedSurvivors < 1 then abortRound = true; abortReason = "NO SURVIVORS SELECTED!" end
                elseif gamemodeValue.Value == "teamVsTeam" then
                        if morphedExes + morphedSurvivors < 2 then abortRound = true; abortReason = "NOT ENOUGH PLAYERS SELECTED!" end
                else
                        if morphedExes < 1 then abortRound = true; abortReason = "THE EXE DID NOT SELECT!" end
                        if morphedSurvivors < 1 then abortRound = true; abortReason = "NO SURVIVORS SELECTED!" end
                end
        end
        
        if abortRound then
                gameMessage.Value = abortReason .. " SKIPPING TURN..."
                
                -- Resetear a los que sí llegaron a elegir
                for _, p in ipairs(finalPlayers) do
                        if p.Character then
                                p.Character:RemoveTag("exe")
                                p.Character:RemoveTag("morphed")
                                p.Character:RemoveTag("selected")
                                for _, n in ipairs(CHARACTER_NAMES) do
                                        p.Character:RemoveTag(n)
                                end
                                p:LoadCharacter()
                        end
                end
                displayPlayers:ClearAllChildren()
                
                -- Penalización: Pasar el turno del EXE a la siguiente persona en la lista
                exeList.passExeAndCycle()
                
                -- Limpiar todo para evitar bugs de mapas superpuestos
                signal_RoundEnded:Fire()
                cleanUpMapObjects()
                cleanupDummies() -- [FIX DUMMYS FANTASMA] Limpiar dummys al abortar inicio de ronda
                mapsModule.cleanup()
                
                -- Volver al Intermission
                intermissionTimer.Value = 15
                rounds.startIntermissionLoop()
                return
        end
        
        -- Si pasó la protección, continuamos el inicio normal:
        for _, p in ipairs(finalPlayers) do
                if p.Character then
                        p.Character:AddTag("in-game")
                        
                        local doubleTroubleTeamMate = exeList.getDoubleTroubleTeammate(p)
                        if not exeList.isExe(p) or doubleTroubleTeamMate == p then
                                p.Character:AddTag("canHit")
                                p.Character:AddTag("canGrab")
                        end
                        playerModule.teleportRandomLocation(p, exeList.isExe(p))
                end
        end
        
        -- Iniciar Juego
        isRoundActive = true
        startRedRingSpawner()
        beginMatchLoop()
end

function rounds.startRound()
        if isRoundActive then return end
        
        cleanUpMapObjects()
        
        local lastTeam = nil
        local function assignTeam(plr)
                if lastTeam == 'team1' then
                        plr.Character:AddTag('team2')
                        lastTeam = 'team2'
                else
                        plr.Character:AddTag('team1')
                        lastTeam = 'team1'
                end
        end

        -- Preparar jugadores
        for _, p in ipairs(Players:GetPlayers()) do
                if p.Character and p.Character:HasTag("canPlay") then
                        -- Resetear stats visuales
                        local disp = displayPlayers:FindFirstChild(p.Name)
                        if disp then
                                disp:SetAttribute("isDowned", false)
                                disp:SetAttribute("isDead", false)
                        end

                        -- Teleport a la caja negra (selección)
                        playerModule.teleportToBlackBox(p)
                        
                        -- Limpiar tags viejos
                        for _, n in ipairs(CHARACTER_NAMES) do
                                if p.Character:HasTag(n) then p.Character:RemoveTag(n) end
                        end

                        p.Character:AddTag("selected")
                        p.Character:AddTag("selecting")

                        -- Asignar Equipos
                        if gamemodeValue.Value == 'teamVsTeam' then assignTeam(p) end

                        -- Asignar EXE
                        if exeList.isExe(p) then
                                if not isStudio then
                                        p.Character:AddTag("exe")
                                        -- Double Trouble Logic
                                        if gamemodeValue.Value == "doubleTrouble" or gamemodeValue.Value == "teamVsTeam" then
                                                local mate = exeList.getDoubleTroubleTeammate()
                                                if mate then mate.Character:AddTag("exe") end
                                        end
                                end
                        end
                end
        end

        -- Iniciar fase de selección
        task.spawn(processSelectionPhase)
end

function rounds.startIntermissionLoop()
        local checking = true
        local cleanedMap = false
        
        -- Limpieza inicial
        task.spawn(function()
                if not cleanedMap then
                        mapsModule.cleanup()
                        cleanedMap = true
                end
        end)

        -- Rollear mapa
        intermissionMap = mapsModule.rollRandom()
        mapsModule.changeMapBillboard(intermissionMap.name)
        
        intermissionTimer.Value = 15

        task.spawn(function()
                while checking do
                        task.wait(1)

                        -- Validaciones
                        local playerCount = #Players:GetPlayers()
                        if not isStudio and playerCount <= 1 then
                                gameMessage.Value = "WAITING FOR MORE PLAYERS..."
                                continue
                        end

                        if lockedIntermission.Value == true then
                                gameMessage.Value = "INTERMISSION LOCKED!"
                                continue
                        end

                        local readyPlayers = countPlayersWithCanPlayTag()
                        if not isStudio and readyPlayers <= 1 then
                                gameMessage.Value = "NOT ENOUGH READY PLAYERS!"
                                intermissionTimer.Value = 15
                                continue
                        end

                        -- Cuenta regresiva
                        if intermissionTimer.Value > 0 then
                                intermissionTimer.Value -= 1
                                gameMessage.Value = "GAME STARTS IN " .. intermissionTimer.Value
                        else
                                -- INICIAR
                                checking = false
                                
                                -- Setup final de mapa (usar intermissionMap que puede haber cambiado por skipMap)
                                mapsModule.cleanup()
                                mapsModule.addMap(intermissionMap)
                                
                                -- [FIX MÚSICA SELECCIÓN] Retraso para que el mapa cargue en los clientes
                                task.wait(1.5)

                                local participants = {}
                                for _, p in ipairs(Players:GetPlayers()) do
                                        if p.Character and p.Character:HasTag("canPlay") then
                                                table.insert(participants, p)
                                        end
                                end

                                signal_RoundStarted:Fire(participants, { mapData = intermissionMap })
                                amyMusicManager.onRoundStart()
                                
                                rounds.startRound()
                        end
                end
        end)
end

-- // FUNCIONES ESPECÍFICAS DE MAPA //

function rounds.prepareDullRing()
        if not isRoundActive or hasDullRingSpawned then return end
        hasDullRingSpawned = true

        local currentMap, _ : any = mapsModule.get(false)       
        if not currentMap or currentMap.name ~= "not perfect" then 
                hasDullRingSpawned = false
                return 
        end

        local mapInWorkspace = gameCurrentMap:FindFirstChild(currentMap.name)
        if not mapInWorkspace then hasDullRingSpawned = false return end

        local mechanics = mapInWorkspace:FindFirstChild("mechanics")
        if not mechanics then return end

        local dullRing = assetsFolder:FindFirstChild("dull ring"):Clone()
        local exeRedRing = assetsFolder:FindFirstChild("exe red ring"):Clone()

        -- Lógica de Escape Dull Ring
        local function teleportPlayer(p, spawns, offset)
                if not p.Character then return end
                if p.Character:GetAttribute("dullRingEscape") then return end
                
                local chosen = spawns[math.random(1, #spawns:GetChildren())]
                if chosen then
                        p.Character:SetAttribute('dullRingEscape', true)
                        table.insert(haveWentToReactorStage, p)
                        guiModule.changeReactorState(p, "not perfect stage 2")
                        playerModule.teleportTo(p, CFrame.new(chosen.Position + Vector3.new(0, 2, offset)))
                        
                        task.delay(5, function()
                                if p.Character then p.Character:SetAttribute('dullRingEscape', nil) end
                        end)
                end
        end

        -- Spawn Dull Ring (Survivor)
        local dullExits = mechanics:FindFirstChild("dullExits")
        if dullExits then
                local exit = dullExits[math.random(1, #dullExits:GetChildren())]
                dullRing:AddTag("dullRing")
                dullRing:PivotTo(CFrame.new(exit.Position + Vector3.new(0, 10, 0)))
                dullRing.Parent = exit
                
                dullRing.hitbox.Touched:Connect(function(hit)
                        local p = Players:GetPlayerFromCharacter(hit.Parent)
                        if p and p.Character:HasTag("in-game") then
                                -- Cooldown
                                if dullRingEscapeCooldowns[p] and dullRingEscapeCooldowns[p] >= os.clock() then return end
                                dullRingEscapeCooldowns[p] = os.clock() + 0.5
                                
                                -- Efectos
                                dullRing:WaitForChild("ring"):WaitForChild("ringTeleportation"):Play()
                                teleportPlayer(p, mechanics:FindFirstChild("dullSpawns"), 0)
                        end
                end)
        end

        -- Spawn Exe Ring
        local exeExits = mechanics:FindFirstChild("exeExits")
        if exeExits then
                local exit = exeExits[math.random(1, #exeExits:GetChildren())]
                exeRedRing:PivotTo(CFrame.new(exit.Position + Vector3.new(0, 10, 0)))
                exeRedRing.Parent = exit
                
                exeRedRing.hitbox.Touched:Connect(function(hit)
                        local p = Players:GetPlayerFromCharacter(hit.Parent)
                        if p and p.Character:HasTag("exe") then
                                exeRedRing:WaitForChild("ring"):WaitForChild("ringTeleportation"):Play()
                                teleportPlayer(p, mechanics:FindFirstChild("dullExeSpawns"), 15)
                        end
                end)
                
                -- Despawn visual a los 80s (Sincronizado con timer)
                task.spawn(function()
                        while isRoundActive do
                                if ingameTimer.Value == 80 then
                                        if exeRedRing:FindFirstChild("ring") then
                                                exeRedRing.ring.Transparency = 1
                                        end
                                        break
                                end
                                task.wait(1)
                        end
                end)
        end
end

function rounds.prepareExit()
        if not isRoundActive or hasExitSpawned then return end
        hasExitSpawned = true

        local currentMap, _ = mapsModule.get(true)
        if not currentMap then hasExitSpawned = false return end

        local mapInstance = gameCurrentMap:FindFirstChild(currentMap.Name)
        if not mapInstance then hasExitSpawned = false return end

        local exits = mapInstance:FindFirstChild("default"):FindFirstChild("exits")
        if not exits then return end

        local chosenExit = exits:GetChildren()[math.random(1, #exits:GetChildren())]
        local escapeRing = assetsFolder:FindFirstChild("escape ring"):Clone()
        
        -- Detectar si el mapa ya tiene exits visuales (como en Hill)
        local isVisualMap = false
        for _, d in ipairs(chosenExit:GetDescendants()) do
                if d:IsA("Decal") and (d.Name == "hitbox" or d.Name == "ring") then
                        isVisualMap = true
                        d.Transparency = 1 -- Ocultar el dummy, mostrar el real
                end
        end

        if not isVisualMap then
                escapeRing:AddTag("exit")
                escapeRing:PivotTo(CFrame.new(chosenExit.Position + Vector3.new(0, 10, 0)))
                escapeRing.Parent = chosenExit
        else
                chosenExit:AddTag("exit")
        end

        -- Lógica de Escape
        local function onTouch(hit)
                -- [FIX EXIT CRÍTICO] Buscar el modelo principal en lugar de asumir que es hit.Parent.
                -- Esto evita que el pelo o los accesorios bloqueen el evento de escape.
                local hitModel = hit:FindFirstAncestorOfClass("Model")
                if not hitModel then return end
                
                local p = Players:GetPlayerFromCharacter(hitModel)
                if not p or p.Character:HasTag("exe") or not p.Character:HasTag("alive") then return end
                
                if ringEscapeCooldowns[p] and ringEscapeCooldowns[p] > os.clock() then return end
                ringEscapeCooldowns[p] = os.clock() + 0.5

                local disp = displayPlayers:FindFirstChild(p.Name)
                if not disp or disp:FindFirstChild("escaped") or disp:FindFirstChild("pushing") or disp:FindFirstChild("pushed") then return end

                -- Éxito
                local ringRef = isVisualMap and chosenExit or escapeRing
                replication.handleReplication(nil, "exitRingEffect", ringRef)
                
                local escVal = Instance.new("BoolValue", disp)
                escVal.Name = "escaped"; escVal.Value = true
                
                replication.handleReplication(p, "escapedTransition")
                p.Character:RemoveTag("alive")
                playerModule.teleportToBlackBox(p)
                
                if isRoundActive then
                        guiModule.showSpectate(p)
                end
                
                task.wait(1)
                if p.Character then
                        p.Character:RemoveTag("in-game")
                        p.Character:RemoveTag("morphed")
                        if gamemodeValue.Value ~= "finalEscape" then
                                for _, n in ipairs(CHARACTER_NAMES) do p.Character:RemoveTag(n) end
                        end
                end
        end

        if not isVisualMap then
                escapeRing.hitbox.Touched:Connect(onTouch)
        else
                chosenExit.Touched:Connect(onTouch)
        end

        if currentMap.Name == "base" or currentMap.Name == "you can't run" then
                local deco = mapInstance:FindFirstChild("layout"):FindFirstChild("decoration")
                local doors = deco and deco:FindFirstChild("exitDoors")
                if doors then
                        local exitNumber = string.match(chosenExit.Name, "%d+")
                        if exitNumber then
                                local doorName = "exitDoor" .. exitNumber
                                local door = doors:FindFirstChild(doorName)
                                if door then
                                        local tween = TweenService:Create(door.PrimaryPart, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                                                CFrame = door.PrimaryPart.CFrame - Vector3.new(0, 15, 0)
                                        })
                                        local openSound = Instance.new("Sound")
                                        openSound.SoundId = "rbxassetid://4416840411"
                                        openSound.RollOffMinDistance = 25
                                        openSound.Volume = 1
                                        openSound.Parent = door.PrimaryPart
                                        task.delay(1, function()
                                                tween:Play()
                                                openSound:Play()
                                                task.delay(2, function()
                                                        if door then door:Destroy() end
                                                        if openSound then openSound:Destroy() end
                                                end)
                                        end)
                                end
                        end
                end
        end
end

-- // INICIALIZACIÓN //
intermissionTimer.Value = 15
task.spawn(rounds.startIntermissionLoop)
amyMusicManager.startMonitoring()

-- Escuchar señal de skipMap desde el panel VIP
signal_SkipMap.Event:Connect(function()
        rounds.skipMap()
end)

-- [FIX MEMORIA] ringEscapeCooldowns usa claves Player: este archivo no tenia
-- ningun PlayerRemoving, asi que la tabla retenia a cada jugador que se fuera.
Players.PlayerRemoving:Connect(function(player: Player)
        ringEscapeCooldowns[player] = nil
end)

return rounds