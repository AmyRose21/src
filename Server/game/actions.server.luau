--!strict
-- Server/game/actions.server.luau
-- [REFACTORIZADO] Implementación de Dispatch Table y Fix de recursividad.

-- // SERVICIOS //
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

-- // REFERENCIAS //
local remotes = ReplicatedStorage:WaitForChild("remotes")
local displayStats = ReplicatedStorage:WaitForChild("displayStats")
local assetFolder = ServerStorage:FindFirstChild("assets")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local gameFolder = ServerScriptService:FindFirstChild("game")
local modulesFolder = ServerScriptService:FindFirstChild("modules")

-- // MÓDULOS //
local stunModule = require(gameFolder:FindFirstChild("stunning"))
local revivesModule = require(gameFolder:FindFirstChild("revives"))
local replicationModule = require(gameFolder:FindFirstChild("replication"))
local soundEffects = require(gameFolder:FindFirstChild("soundEffects"))
local guiModule = require(gameFolder:FindFirstChild("gui"))
local playerModule = require(gameFolder:FindFirstChild("player"))
local roundsModule = require(gameFolder:FindFirstChild("rounds"))
local cooldowns = require(modulesFolder:FindFirstChild("cooldowns"))
local hazardChain = require(gameFolder:FindFirstChild("mapMechanics"):FindFirstChild("hazardChain"))

-- // VARIABLES //
local actionRemote = remotes:WaitForChild("actions")
local forceRemoveShield = ServerScriptService:FindFirstChild("global"):FindFirstChild("signals"):FindFirstChild("forceRemoveShield")
local isOnSpeedBoost = {}
local temporalLoopStates = {}
local BUZZSAW_HIT_INTERVAL = 25
local characterNames = {
        "sonicexe", "kolossos", "tailsdoll", "tails", "knuckles", "eggman",
        "amy", "cream", "sally", "shadow", "rouge", "metalsonic", "silver",
        "blaze", "sallytrue", "sonic", "amylegacy", "amyspectr", "lilac",
        "dante", -- [DANTE PARTE 1] limpieza de tags
        "thekit" -- [THE KIT · S74] limpieza de tags
}

-- // FUNCIONES INTERNAS //

-- [FIX] Corregido error de variable 'child' no definida y lógica recursiva
local function findSetting(parentFolder: Instance, settingName: string): Instance?
    local directFind = parentFolder:FindFirstChild(settingName)
    
    -- Si encontramos el objeto y NO es una carpeta contenedora, es el setting
    if directFind and not directFind:IsA("Folder") then
        return directFind
    end

    -- Búsqueda recursiva
    for _, child in ipairs(parentFolder:GetChildren()) do
        if child:IsA("Folder") then
            local foundInSubfolder = findSetting(child, settingName)
            if foundInSubfolder then
                return foundInSubfolder
            end
        end
    end
    
    return nil
end

-- // MANEJADORES DE ACCIONES (DISPATCH TABLE) //
local ActionHandlers = {
    
    ["playSpringSound"] = function(player, instanceName, _)
        local springPad = instanceName
        if springPad and springPad:IsA("BasePart") then
            local sound = springPad:FindFirstChild("springSfx")
            if not sound then -- Fallback por si el cliente no lo creó bien
                sound = Instance.new("Sound")
                sound.Name = "springSfx"
                sound.SoundId = "rbxassetid://134566795784027"
                sound.Parent = springPad
            end
            
            sound.Volume = 2
            sound:Play()

            local attachment = springPad:FindFirstChild("attachment")
            if attachment then
                local smoke = attachment:FindFirstChild("smoke")
                if smoke then smoke:Emit(1) end
            end
        end
    end,

        ["requestPeelOutDrop"] = function(player)
                local char = player.Character
                if char and char:HasTag("CarriedBySonic") then
                        local sonicModule = require(game.ServerScriptService.game.abilities.sonic)
                        if sonicModule and sonicModule.forceDropAmy then
                                sonicModule.forceDropAmy(char)
                        end
                end
        end,

    ["setSettingState"] = function(player, instanceName, extraParameter)
        local displayStatFolder = displayStats:FindFirstChild(player.Name)
        if not displayStatFolder then return end

        local settingsFolder = displayStatFolder:FindFirstChild("settings")
        if settingsFolder and typeof(instanceName) == "string" then
            local actualSettingInstance: any = findSetting(settingsFolder, instanceName)
            if actualSettingInstance then
                local valueToSet = extraParameter
                -- Si es una tabla (argumentos variádicos empaquetados), tomamos el primero
                if typeof(extraParameter) == "table" then
                    for _, v in pairs(extraParameter) do
                        valueToSet = v
                        break 
                    end
                end

                if valueToSet ~= nil then
                    actualSettingInstance.Value = valueToSet
                end
            end
        end
    end,

    ["addAfk"] = function(player)
        if not player.Character or not player.Character:HasTag("canPlay") then return end
        player.Character:RemoveTag("canPlay")
        
        local displayStatFolder = displayStats:FindFirstChild(player.Name)
        local settingsFolder = displayStatFolder and displayStatFolder:FindFirstChild("settings")
        if settingsFolder then
            local afkVal = settingsFolder:FindFirstChild("IsAFK")
            if afkVal then afkVal.Value = true end
        end
    end,

    ["removeAfk"] = function(player)
        if not player.Character or player.Character:HasTag("canPlay") then return end

        -- <INYECCIÓN: IMPEDIR QUE EL MARTILLO SE QUITE EL AFK>
        if player:GetAttribute("IsAmyHammerTarget") then
                local chatEvent = remotes:FindFirstChild("ChatMessage")
                if chatEvent then
                        chatEvent:FireClient(player, "Sistema", "No puedes participar, eres el martillo de Amy Prime.", Color3.fromRGB(255, 50, 50))
                end
                return
        end
        -- </INYECCIÓN>

        player.Character:AddTag("canPlay")
        local displayStatFolder = displayStats:FindFirstChild(player.Name)
        local settingsFolder = displayStatFolder and displayStatFolder:FindFirstChild("settings")
        if settingsFolder then
                local afkVal = settingsFolder:FindFirstChild("IsAFK")
                if afkVal then afkVal.Value = false end
        end
end,

    ["revive"] = function(player, instanceName)
        revivesModule.attemptRevive(player, instanceName)
    end,

    ["damagePlayer"] = function(player)
        local displayPlayer = displayPlayers:FindFirstChild(player.Name)
        if not displayPlayer then return end
        
        local character = player.Character
        if character and not character:HasTag("exe") then
            local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
            
            -- Búsqueda segura del tornado en el mapa actual
            local workspaceGame = workspace:FindFirstChild("game")
            local currentMap = workspaceGame and workspaceGame:FindFirstChild("currentMap")
            local hill = currentMap and currentMap:FindFirstChild("hill")
            
            if hill then
                local tornado = hill:FindFirstChild("layout") 
                    and hill.layout:FindFirstChild("corpse") 
                    and hill.layout.corpse:FindFirstChild("tornado") 
                    and hill.layout.corpse.tornado:FindFirstChild("tornado")

                if humanoidRootPart and tornado then
                    if (humanoidRootPart.Position - tornado.Position).Magnitude <= 50 then
                        -- [PELIGROS V1] El daño del tornado pasa por hazardChain:
                        -- misma cadena (evasión -> escudo -> temporal -> vida) y
                        -- mismos números (25), pero con cooldown compartido y
                        -- guardas (iframes/invencibilidad/downed) del módulo.
                        hazardChain.applyTornado(player)
                    end
                end
            end
        end
    end,

    ["buzzsawHit"] = function(player)
        -- [PELIGROS V1] Toda la lógica vive ahora en hazardChain (módulo
        -- compartido con el watchdog del servidor): exe = stun igual que
        -- siempre; superviviente = daño 25 por la cadena evasión ->
        -- escudo -> vida temporal -> vida. La sierra SIEMPRE quita
        -- evasión (25 por golpe): si el cliente no reporta el contacto,
        -- el watchdog del servidor aplica el golpe igual.
        hazardChain.trySaw(player)
    end,

    ["drown"] = function(player)
        -- [PELIGROS V1] NUEVO: el cliente ya disparaba "drown" al terminar
        -- la secuencia de oxígeno, pero el servidor NO tenía handler (el
        -- ahogo no hacía nada). Ahora: 50 de daño por la cadena completa.
        hazardChain.tryDrown(player)
    end,

    ["laserHit"] = function(player)
        -- [PELIGROS V1] NUEVO: las puertas láser solo empujaban (el
        -- servidor no tenía handler para "laserHit"). Ahora dañan 15 por
        -- la cadena. El exe sigue recibiendo solo el empujón del cliente.
        hazardChain.tryLaser(player)
    end,

    ["ringCollected"] = function(player, instanceName)
        -- [FIX] Validación robusta del tipo de instancia
        if not (typeof(instanceName) == "Instance" and instanceName:IsA("Model") and instanceName.Name == "red ring") then return end
        
        local char = player.Character
        if not char or char:HasTag("exe") or char:HasTag("downed") or char:HasTag("dead") or 
            not char:HasTag("alive") or not char:HasTag("in-game") then
            return
        end

        -- [SEGURIDAD FIX-4] El anillo debe estar CERCA (<= 12 studs). Antes se
        -- podía "recoger" (y destruir) un red ring desde cualquier punto del mapa.
        local charRoot = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
        local ringRoot = instanceName:FindFirstChild("HumanoidRootPart") or instanceName.PrimaryPart
                or instanceName:FindFirstChildWhichIsA("BasePart")
        if not charRoot or not ringRoot then return end
        if (charRoot.Position - ringRoot.Position).Magnitude > 12 then return end

        if not char:FindFirstChild("hallucinations") then
            char:AddTag("hallucinating")
            if assetFolder then
                local clone = assetFolder:FindFirstChild("hallucinations")
                if clone then clone:Clone().Parent = char end
            end
        end
        
        if not char:HasTag("blinded") then char:AddTag("blinded") end
        
        instanceName:Destroy()
        replicationModule.handleReplication(player, "setHallucinations")
        
        task.spawn(function()
            local displayPlayer = displayPlayers:FindFirstChild(player.Name)
            if not displayPlayer then return end
            local hp = displayPlayer:FindFirstChild("health")
            
            for i = 1, 20 do
                task.wait(1)
                if not hp or not hp.Parent then break end
                
                if char:HasTag("dead") or char:HasTag("downed") then
                    if char:FindFirstChild("hallucinations") then char.hallucinations:Destroy() end
                    char:RemoveTag("hallucinating")
                    char:RemoveTag("blinded")
                    replicationModule.handleReplication(player, "removeHallucinations")
                    return
                end
                
                -- [S71 · ORDEN DEFENSIVO] La maldición del anillo rojo respeta las capas defensivas en
                -- orden: escudo -> evasión -> vida temporal -> vida (antes la evasión se pagaba primero).
                local curseDamage = 1
                local curseShield = displayPlayer:FindFirstChild("shieldHealth")
                if curseShield and curseShield.Value > 0 and curseDamage > 0 then
                    local absorbedByShield = math.min(curseShield.Value, curseDamage)
                    curseShield.Value -= absorbedByShield
                    curseDamage -= absorbedByShield
                    if curseShield.Value <= 0 then curseShield:Destroy() end
                end
                local curseEvasion = displayPlayer:FindFirstChild("evasionMeter")
                if curseEvasion and curseEvasion.Value > 0 then
                    local absorbed = math.min(curseEvasion.Value, curseDamage)
                    curseEvasion.Value -= absorbed
                    curseDamage -= absorbed
                end
                if curseDamage > 0 then
                    local curseTemp = hp:GetAttribute("temporalHealth") or 0
                    if curseTemp > 0 then
                        local absorbedByTemp = math.min(curseTemp, curseDamage)
                        hp:SetAttribute("temporalHealth", curseTemp - absorbedByTemp)
                        curseDamage -= absorbedByTemp
                    end
                end
                if curseDamage > 0 then
                    hp.Value = math.max(0, hp.Value - curseDamage)
                end
            end
            
            if char:FindFirstChild("hallucinations") then char.hallucinations:Destroy() end
            char:RemoveTag("hallucinating")
            char:RemoveTag("blinded")
            replicationModule.handleReplication(player, "removeHallucinations")
        end)
    end,

    ["debug"] = function(player, instanceName)
        local debugMode = settingsDisplay:FindFirstChild("debugMode")
        if not debugMode or not debugMode.Value then return end
        
        local character = player.Character
        local displayPlayer = displayPlayers:FindFirstChild(player.Name)
        
        if instanceName == "speedBoostEnabled" then
            local hitGui = player.PlayerGui
            if hitGui and hitGui:FindFirstChild("stats") and not isOnSpeedBoost[player] then
                isOnSpeedBoost[player] = true
                local stats = hitGui.stats
                local baseWalk = stats:GetAttribute("walkingSpeed") or 16
                local baseRun = stats:GetAttribute("runningSpeed") or 25
                
                guiModule.changePlayerStats(player, { walkingSpeed = baseWalk + 6, runningSpeed = baseRun + 15 })
                task.delay(5, function()
                    guiModule.changePlayerStats(player, { walkingSpeed = baseWalk, runningSpeed = baseRun })
                    isOnSpeedBoost[player] = false
                end)
            end
            
        elseif instanceName == "ingameTimer" then
            settingsDisplay.ingameTimer.Value -= 5
            
        elseif instanceName == "addIngameTimer" then
            settingsDisplay.ingameTimer.Value += 5
            
        elseif instanceName == "team1" then
            character:RemoveTag("team2")
            if not character:HasTag("team1") then character:AddTag("team1") end
            
        elseif instanceName == "team2" then
            character:RemoveTag("team1")
            if not character:HasTag("team2") then character:AddTag("team2") end
            
        elseif instanceName == "9999" then
            local hp = displayPlayer and displayPlayer:FindFirstChild("health")
            if hp then
                local max = hp:GetAttribute("maxHealth") or 100
                hp:SetAttribute("maxHealth", math.min(99999, max + 9999))
                hp.Value = hp:GetAttribute("maxHealth")
            end
            
        elseif instanceName == "-20" then
            local hp = displayPlayer and displayPlayer:FindFirstChild("health")
            if hp then
                local max = hp:GetAttribute("maxHealth") or 100
                hp:SetAttribute("maxHealth", math.max(1, max - 20))
                hp.Value = hp:GetAttribute("maxHealth")
            end
            
        elseif instanceName == "remove cooldowns" then
            local plrCooldowns = cooldowns.getPlrCooldowns(player)
            if plrCooldowns then
                for cooldownName in pairs(plrCooldowns) do
                    cooldowns.forceEndCooldown(player, cooldownName)
                end
            end 
            
        elseif instanceName == "injured" then
            if not character:HasTag("injured") then
                character:AddTag("injured")
            else
                character:RemoveTag("injured")
            end
            
        elseif instanceName == "-5 cooldown" then
            cooldowns.decreaseCooldown(player, nil, 5)
            
        elseif instanceName == "downed" then
             local hp = displayPlayer and displayPlayer:FindFirstChild("health")
             if hp then hp.Value = 0 end
             
        elseif instanceName == "dead" then
            character:AddTag("dead")
            
        elseif instanceName == "+25 temporal" then
             local hp = displayPlayer and displayPlayer:FindFirstChild("health")
             if hp then
                local cur = hp:GetAttribute("temporalHealth") or 0
                hp:SetAttribute("temporalHealth", cur + 25)
                
                if not temporalLoopStates[player] then
                    temporalLoopStates[player] = true
                    task.spawn(function()
                        while task.wait(0.25) do
                            if not hp or not hp.Parent or not player or not player.Character then break end
                             local temp = hp:GetAttribute("temporalHealth")
                             if temp and temp > 0 then
                                 hp:SetAttribute("temporalHealth", temp - 1)
                             else
                                 break
                             end
                        end
                        temporalLoopStates[player] = nil
                    end)
                end
             end
             
        elseif instanceName == "escape" then
            if roundsModule.inProgress() then
                if not displayPlayer:FindFirstChild("escaped") then
                    local esc = Instance.new("BoolValue", displayPlayer)
                    esc.Name = "escaped"; esc.Value = true
                    replicationModule.handleReplication(player, "escapedTransition")
                    character:RemoveTag("alive")
                    playerModule.teleportToBlackBox(player)
                    task.wait(1)
                    character:RemoveTag("in-game")
                    character:RemoveTag("morphed")
                    for _, name in ipairs(characterNames) do character:RemoveTag(name) end
                    guiModule.showSpectate(player)
                end
            end
            
        elseif instanceName == "reset" then
            player:LoadCharacter()
            
        elseif instanceName == "grabbed" then
             local isGrabbed = displayPlayer:FindFirstChild("grabbed") or character:HasTag("grabbed")
             if isGrabbed then
                 if displayPlayer:FindFirstChild("grabbed") then displayPlayer.grabbed:Destroy() end
                 character:RemoveTag("grabbed")
             else
                 local g = Instance.new("BoolValue", displayPlayer)
                 g.Name = "grabbed"
                 character:AddTag("grabbed")
             end
             
        elseif instanceName == "stunned" then
            if stunModule.IsStunned(player) then
                stunModule.forceRemoveStun(player)
            else
                stunModule.ApplyStun(player, 9999, nil)
            end
            
        elseif instanceName == "knocked" then
             if not character:HasTag("knocked") then
                 character:AddTag("knocked")
             end
             
        elseif instanceName == "remove shield" then
            if forceRemoveShield then forceRemoveShield:Fire(player) end
        end
    end
}

-- Sistema Memoria en Top para prevenir abuso remoto veloz.
local eventLimiterThrottleLog = {} 

-- // EVENTO PRINCIPAL LIMITADOR ESTATICO-PREVENSION ABUSO RENDIMIENTO DDOS (Spam Rate Protection) //
actionRemote.OnServerEvent:Connect(function(player: Player, actionName: string, instanceName: any, extraParameter: any)
    if not player or not player.Parent then return end
    if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
        
    -- 🔥 SISTEMA ESCUDO PARA NO RECIBIR EL BUG DEL LAG EXPLOTADORES A CERO YIELD🔥
    local pUserId = player.UserId
    if not eventLimiterThrottleLog[pUserId] then 
        eventLimiterThrottleLog[pUserId] = tick()
    else
                -- Un margen milisegundo anti-flood: Si invoca Acciones del Main antes de pasar ~20 milisegundos nativos lo cancela 
        if tick() - eventLimiterThrottleLog[pUserId] < 0.02 then return end 
        eventLimiterThrottleLog[pUserId] = tick() 
    end

    local handler = ActionHandlers[actionName]
    
    if handler then
        -- Despliegue Limpio sin ahogo computacional sobre API global de interrupciones
        handler(player, instanceName, extraParameter)
    end
end)

-- // LIMPIEZA //
game.Players.PlayerAdded:Connect(function(player: Player)
    temporalLoopStates[player] = false
    isOnSpeedBoost[player] = false
end)

game.Players.PlayerRemoving:Connect(function(player: Player)
    temporalLoopStates[player] = nil
    isOnSpeedBoost[player] = nil
    -- [FIX MEMORIA] eventLimiterThrottleLog crecia sin limite (una entrada
    -- por UserId unico visto, nunca se limpiaba).
    eventLimiterThrottleLog[player.UserId] = nil
end)