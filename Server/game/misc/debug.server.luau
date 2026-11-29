--!strict
-- Server/game/misc/debug.server.luau
-- [RECODIFICADO] Optimización mediante Dispatch Table y limpieza de lógica condicional.

-- // SERVICIOS //
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")

-- // REFERENCIAS //
local remotes = ReplicatedStorage:WaitForChild("remotes")
local displayStats = ReplicatedStorage:WaitForChild("displayStats")
local assetFolder = ServerStorage:FindFirstChild("assets")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local modulesFolder = ServerScriptService:FindFirstChild("modules")
local globalFolder = ServerScriptService:FindFirstChild("global")
local signalsFolder = globalFolder:FindFirstChild("signals")
local gameFolder = ServerScriptService:FindFirstChild("game")

-- // SIGNALS //
local forceRemoveShield = signalsFolder:FindFirstChild("forceRemoveShield")

-- // MÓDULOS //
local stunModule = require(gameFolder:FindFirstChild("stunning"))
local replicationModule = require(gameFolder:FindFirstChild("replication"))
local playerModule = require(gameFolder:FindFirstChild("player"))
local roundsModule = require(gameFolder:FindFirstChild("rounds"))
local guiModule = require(gameFolder:FindFirstChild("gui"))
local cooldowns = require(modulesFolder:FindFirstChild("cooldowns"))

-- // VARIABLES //
local actionRemote = remotes:WaitForChild("actions")
local isOnSpeedBoost = {}
local temporalLoopStates = {}
local characterNames = {
    "sonicexe", "kolossos", "tailsdoll", "tails", "knuckles", "eggman",
    "amy", "cream", "sally", "shadow", "rouge", "metalsonic", "silver",
    "blaze", "sallytrue", "sonic", "amylegacy"
}

-- // DISPATCH TABLE (COMANDOS DE DEBUG) //
local DebugHandlers = {
    
    ["speedBoostEnabled"] = function(player, displayPlayer, character)
        local hitGui = player.PlayerGui
        if hitGui and not isOnSpeedBoost[player] then
            local statsConfig = hitGui:FindFirstChild("stats")
            if statsConfig then
                local displayStatsPlr = displayPlayers:FindFirstChild(player.Name)
                if not displayStatsPlr:FindFirstChild("grabbed") and not character:HasTag("grabbed") then
                    isOnSpeedBoost[player] = true
                    
                    local baseWalk = statsConfig:GetAttribute("walkingSpeed") or 16
                    local baseRun = statsConfig:GetAttribute("runningSpeed") or 30

                    guiModule.changePlayerStats(player, { walkingSpeed = baseWalk + 6, runningSpeed = baseRun + 15 })
                    
                    task.delay(5, function()
                        guiModule.changePlayerStats(player, { walkingSpeed = baseWalk, runningSpeed = baseRun })
                        isOnSpeedBoost[player] = false
                    end)
                end
            end
        end
    end,

    ["ingameTimer"] = function()
        settingsDisplay.ingameTimer.Value -= 5
    end,

    ["addIngameTimer"] = function()
        settingsDisplay.ingameTimer.Value += 5
    end,

    ["team1"] = function(player, _, character)
        character:RemoveTag("team2")
        if not character:HasTag("team1") then character:AddTag("team1") end
    end,

    ["team2"] = function(player, _, character)
        character:RemoveTag("team1")
        if not character:HasTag("team2") then character:AddTag("team2") end
    end,

    ["9999"] = function(player, displayPlayer)
        local hp = displayPlayer:FindFirstChild("health")
        if hp then
            local max = hp:GetAttribute("maxHealth") or 100
            local newMax = math.min(99999, max + 9999)
            hp:SetAttribute("maxHealth", newMax)
            hp.Value = newMax
        end
    end,

    ["-20"] = function(player, displayPlayer)
        local hp = displayPlayer:FindFirstChild("health")
        if hp then
            local max = hp:GetAttribute("maxHealth") or 100
            local newMax = math.max(1, max - 20)
            hp:SetAttribute("maxHealth", newMax)
            hp.Value = newMax
        end
    end,

    ["-1"] = function(player, displayPlayer)
        local hp = displayPlayer:FindFirstChild("health")
        if hp then
            local max = hp:GetAttribute("maxHealth") or 100
            local newMax = math.max(1, max - 1)
            hp:SetAttribute("maxHealth", newMax)
            hp.Value = newMax
        end
    end,

    ["remove cooldowns"] = function(player)
        local plrCooldowns = cooldowns.getPlrCooldowns(player)
        if plrCooldowns then
            for cooldownName in pairs(plrCooldowns) do
                cooldowns.forceEndCooldown(player, cooldownName)
            end
        end 
    end,

    ["injured"] = function(player, _, character)
        if not character:HasTag("injured") then
            character:AddTag("injured")
        else
            character:RemoveTag("injured")
        end
    end,

    ["-5 cooldown"] = function(player)
        cooldowns.decreaseCooldown(player, nil, 5)
    end,

    ["hallucinating"] = function(player, displayPlayer, character)
        if character:HasTag("blinded") then return end
        if character:HasTag("exe") or character:HasTag("downed") or character:HasTag("dead") 
           or not character:HasTag("alive") or not character:HasTag("in-game") then return end

        if not character:FindFirstChild("hallucinations") then
            character:AddTag("hallucinating")
            if assetFolder then
                local halluClone = assetFolder:FindFirstChild("hallucinations")
                if halluClone then halluClone:Clone().Parent = character end
            end
        end

        character:AddTag("blinded")
        replicationModule.handleReplication(player, "setHallucinations")

        -- Logic Loop encapsulado
        task.spawn(function()
            for i = 1, 20 do
                task.wait(1)
                
                local hp = displayPlayer:FindFirstChild("health")
                if not hp then break end

                if character:HasTag("dead") or character:HasTag("downed") then
                    -- Limpieza anticipada
                    local decal = character:FindFirstChild("hallucinations")
                    if decal then decal:Destroy() end
                    character:RemoveTag("hallucinating")
                    character:RemoveTag("blinded")
                    replicationModule.handleReplication(player, "removeHallucinations")
                    return
                end
                
                hp.Value = math.max(0, hp.Value - 1)
            end

            -- Fin del efecto
            local decal = character:FindFirstChild("hallucinations")
            if decal then decal:Destroy() end
            character:RemoveTag("hallucinating")
            character:RemoveTag("blinded")
            replicationModule.handleReplication(player, "removeHallucinations")
        end)
    end,

    ["downed"] = function(player, displayPlayer)
        local hp = displayPlayer:FindFirstChild("health")
        if hp then hp.Value = 0 end
    end,

	["dead"] = function(player, displayPlayer, character)
		local hp = displayPlayer:FindFirstChild("health")
		local blood = displayPlayer:FindFirstChild("blood")
		if hp then hp.Value = 0 end
		if blood then blood.Value = 0 end
	end,

    ["+25 temporal"] = function(player, displayPlayer, character)
        local hp = displayPlayer:FindFirstChild("health")
        if hp then
            local current = hp:GetAttribute("temporalHealth") or 0
            hp:SetAttribute("temporalHealth", current + 25)

            if not temporalLoopStates[player] then
                temporalLoopStates[player] = true
                task.spawn(function()
                    while task.wait(0.25) do
                        if not hp or not hp.Parent or not player or not player.Character then break end
                        
                        local hum = character:FindFirstChildWhichIsA("Humanoid")
                        if not hum or hum.Health <= 0 then
                            hp:SetAttribute("temporalHealth", 0)
                            break
                        end

                        local temp = hp:GetAttribute("temporalHealth")
                        if temp and temp > 0 then
                            hp:SetAttribute("temporalHealth", temp - 1)
                        else
                            hp:SetAttribute("temporalHealth", 0)
                            break
                        end
                    end
                    temporalLoopStates[player] = nil
                end)
            end
        end
    end,

    ["escape"] = function(player, displayPlayer, character)
        if roundsModule.inProgress() then
            if displayPlayer:FindFirstChild("escaped") then return end

            local escaped = Instance.new("BoolValue")
            escaped.Value = true; escaped.Name = "escaped"; escaped.Parent = displayPlayer

            replicationModule.handleReplication(player, "escapedTransition")
            character:RemoveTag("alive")
            playerModule.teleportToBlackBox(player)

            task.wait(1)
            character:RemoveTag("in-game")
            character:RemoveTag("morphed")
            
            for _, charName in pairs(characterNames) do
                character:RemoveTag(charName)
            end

            guiModule.showSpectate(player)
        end
    end,

    ["reset"] = function(player)
        player:LoadCharacter()
    end,

    ["grabbed"] = function(player, displayPlayer, character)
        local isGrabbed = displayPlayer:FindFirstChild("grabbed") or character:HasTag("grabbed")
        if isGrabbed then
            if displayPlayer:FindFirstChild("grabbed") then displayPlayer.grabbed:Destroy() end
            character:RemoveTag("grabbed")
        else
            local g = Instance.new("BoolValue", displayPlayer)
            g.Name = "grabbed"
            character:AddTag("grabbed")
        end
    end,

    ["stunned"] = function(player)
        if stunModule.IsStunned(player) then
            stunModule.forceRemoveStun(player)
        else
            stunModule.ApplyStun(player, 9999, nil)
        end
    end,

    ["knocked"] = function(player, _, character)
        if character:HasTag("knocked") then
             character:RemoveTag("knocked") -- Toggle Off (AddTag was duplicating in original code)
        else
             character:AddTag("knocked")
        end
    end,

    ["remove shield"] = function(player)
        forceRemoveShield:Fire(player)
    end,

    -- [NUEVO] Comando Debug para probar la pasiva de Resurrección
    ["fillDetermination"] = function(player, displayPlayer, character)
        if character then
            character:SetAttribute("DeterminationMeter", 100)
        end
    end
}

-- // EVENTO PRINCIPAL //
actionRemote.OnServerEvent:Connect(function(player: Player, actionName: string, instanceName: string, extraParameter: any)
    if not player or not player.Parent then return end

    local character = player.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return end

    local displayStatFolder = displayStats:FindFirstChild(player.Name)
    local displayPlayer = displayPlayers:FindFirstChild(player.Name)
    if not displayStatFolder or not displayPlayer then return end

    -- Solo procesar acciones de debug si el modo debug está activo
    if actionName == "debug" then
        local debugMode = settingsDisplay:FindFirstChild("debugMode")
        if debugMode and debugMode.Value == true then
            
            local handler = DebugHandlers[instanceName]
            if handler then
                handler(player, displayPlayer, character)
            else
                -- print("[DEBUG] Comando no reconocido:", instanceName)
            end
        end
    end
end)

-- // LIMPIEZA //
Players.PlayerAdded:Connect(function(player: Player)
    temporalLoopStates[player] = false
    isOnSpeedBoost[player] = false
end)

Players.PlayerRemoving:Connect(function(player: Player)
    temporalLoopStates[player] = nil
    isOnSpeedBoost[player] = nil
end)