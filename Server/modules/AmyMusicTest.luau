-- Script de prueba para el sistema de música de Amy
-- Para uso administrativo durante pruebas

local AmyMusicTest = {}

-- Servicios
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local SoundService = game:GetService("SoundService")
local ServerScriptService = game:GetService("ServerScriptService")

-- Módulos
local amyMusicManager = require(ServerScriptService.modules:FindFirstChild("AmyMusicManager"))

-- Función para etiquetar un jugador como Amy (para prueba)
function AmyMusicTest.tagPlayerAsAmy(playerName)
    local player = Players:FindFirstChild(playerName)
    if not player then
        return "Jugador no encontrado: " .. playerName
    end
    
    if not player.Character then
        return "El jugador " .. playerName .. " no tiene personaje"
    end
    
    player.Character:AddTag("amy")
    return "Jugador " .. playerName .. " etiquetado como Amy"
end

-- Función para activar música LMS (para prueba)
function AmyMusicTest.activateLMSMusic()
    local chaseSound = SoundService.mainSounds:FindFirstChild("chase")
    if chaseSound then
        chaseSound.Volume = 1.0
        return "Música LMS activada (volumen: 1.0)"
    else
        return "No se encontró el sonido chase"
    end
end

-- Función para desactivar música LMS (para prueba)
function AmyMusicTest.deactivateLMSMusic()
    local chaseSound = SoundService.mainSounds:FindFirstChild("chase")
    if chaseSound then
        chaseSound.Volume = 0
        return "Música LMS desactivada (volumen: 0)"
    else
        return "No se encontró el sonido chase"
    end
end

-- Función para verificar estado actual
function AmyMusicTest.checkStatus()
    local status = {
        amyInGame = false,
        lmsPlaying = false,
        amyMusicActive = false,
        amyHealthBonusGiven = false
    }
    
    -- Verificar si Amy está en juego
    for _, player in Players:GetPlayers() do
        local character = player.Character
        if character and CollectionService:HasTag(character, "amy") then
            status.amyInGame = true
            status.amyPlayer = player.Name
            
            -- Obtener información de salud de Amy
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                status.amyHealth = humanoid.Health
                status.amyMaxHealth = humanoid.MaxHealth
            end
            break
        end
    end
    
    -- Verificar si LMS está sonando
    local chaseSound = SoundService.mainSounds:FindFirstChild("chase")
    if chaseSound and chaseSound.Playing and chaseSound.Volume > 0 then
        status.lmsPlaying = true
        status.lmsVolume = chaseSound.Volume
    end
    
    -- Verificar si hay música de Amy activa
    local amySounds = SoundService.mainSounds:GetChildren()
    for _, sound in amySounds do
        if sound.SoundId == "rbxassetid://129769059732788" and sound.Playing then
            status.amyMusicActive = true
            status.amyMusicVolume = sound.Volume
            break
        end
    end
    
    return status
end

-- Función para forzar activación de música de Amy
function AmyMusicTest.forceActivateAmyMusic()
    return amyMusicManager.activateAmyMusic()
end

-- Función para forzar desactivación de música de Amy
function AmyMusicTest.forceDeactivateAmyMusic()
    return amyMusicManager.deactivateAmyMusic()
end

-- Función para dar vida adicional a Amy manualmente (para prueba)
function AmyMusicTest.giveAmyHealthBonus()
    for _, player in Players:GetPlayers() do
        local character = player.Character
        if character and CollectionService:HasTag(character, "amy") then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then
                local maxHealth = humanoid.MaxHealth
                local newHealth = math.min(humanoid.Health + 100, maxHealth)
                humanoid.Health = newHealth
                return "Amy ganó 100 de vida. Vida actual: " .. newHealth .. "/" .. maxHealth
            else
                return "Amy no tiene vida o está muerto"
            end
        end
    end
    
    return "No hay jugadores Amy en el juego"
end

-- Función para reiniciar el estado del bonus de vida
function AmyMusicTest.resetHealthBonusState()
    return amyMusicManager.resetHealthBonusState()
end

-- Función para verificar estado de la ronda
function AmyMusicTest.checkRoundState()
    local Players = game:GetService("Players")
    local CollectionService = game:GetService("CollectionService")
    
    local status = {
        roundInProgress = false,
        playersInSelection = false,
        playersInGame = false
    }
    
    -- Verificar si hay jugadores en selección
    for _, player in Players:GetPlayers() do
        local character = player.Character
        if character then
            if CollectionService:HasTag(character, "selecting") then
                status.playersInSelection = true
            end
            if CollectionService:HasTag(character, "in-game") then
                status.playersInGame = true
                status.roundInProgress = true
            end
        end
    end
    
    return status
end

-- Función para forzar inicio de ronda (para prueba)
function AmyMusicTest.forceRoundStart()
    return amyMusicManager.onRoundStart()
end

-- Función para forzar fin de ronda (para prueba)
function AmyMusicTest.forceRoundEnd()
    return amyMusicManager.onRoundEnd()
end

-- Función para actualizar estado de ronda manualmente
function AmyMusicTest.updateRoundState(inProgress)
    return amyMusicManager.updateRoundState(inProgress)
end

return AmyMusicTest