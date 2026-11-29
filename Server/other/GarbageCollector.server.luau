--!strict
-- GarbageCollector.server.luau
-- Autor: Assistant
-- Descripción: Monitor de saneamiento que elimina instancias de habilidades duplicadas o huérfanas.
-- Soluciona: Efectos de curación apilados (Cream), físicas infinitas (Sonic/Shadow), tags bloqueados.

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

-- Referencias a señales de ronda (para limpieza masiva)
local globalFolder = ServerScriptService:WaitForChild("global")
local signalsFolder = globalFolder:WaitForChild("signals")
local roundEndedSignal = signalsFolder:WaitForChild("roundEnded")

-- [CONFIGURACIÓN]
-- Lista de nombres de instancias FÍSICAS o VISUALES que suelen quedarse pegadas.
-- Si notas otro objeto que se bugea, agrégalo a esta lista.
local INSTANCE_BLACKLIST = {
    -- Físicas de Movimiento
    "knockback", "knockbackOrientation",      -- Stuns
    "lunge", "lungeSlowdown", "spindashBoost", -- Sonic
    "chargeBoost", "chargeOrientation",       -- Kolossos
    "liftBoost", "liftBoostAttack", "shadowBoost", -- Shadow
    "glideBoost",                             -- Tails
    "lockMovement", "jetpackBoost",           -- Eggman
    "fireTornadoBoost",                       -- Blaze
    "pushBoost",                              -- Metal Sonic
    "rollBoost", "rollOrientation",           -- Amy
    "waterShieldBoost",                       -- Sally
    "attackBoost",                            -- Genérico
    
    -- Visuales / Lógica
    "healTag",                                -- Cream (El causante de tu video)
    "shieldTag",                              -- Sally Shield
    "panicTimer",                             -- Panic Mechanic
    "grabbed", "grabbing"                     -- Agarre
}

-- [FIX RENDIMIENTO] Set de busqueda O(1): antes, cada descendiente de cada
-- personaje pasaba por table.find (comparaciones de strings lineales) en cada
-- escaneo de 1s. Con el set es un hash lookup por descendiente.
local INSTANCE_SET: { [string]: boolean } = {}
for _, name in ipairs(INSTANCE_BLACKLIST) do
    INSTANCE_SET[name] = true
end

-- Lista de Tags que deben limpiarse si el jugador muere o termina la ronda
local STATUS_TAGS = {
    "stunned", "iframes", "invincibility",
    "charging", "pushing", "spinning", "gliding", "flying", "rolling",
    "grabbed", "grabbing", "heatWaveTarget", "canGrabPunch",
    "speedBoostEnabled", "healing"
}

-- [LÓGICA]

-- Función: Escanea un personaje buscando duplicados de la misma habilidad
local function SanitizeCharacter(character: Model)
    if not character then return end
    
    local foundInstances = {}

    -- Escaneo profundo
    for _, desc in ipairs(character:GetDescendants()) do
        -- Solo nos interesan los objetos en nuestra lista negra
        if INSTANCE_SET[desc.Name] then
            if not foundInstances[desc.Name] then
                foundInstances[desc.Name] = {desc}
            else
                table.insert(foundInstances[desc.Name], desc)
            end
        end
    end

    -- Procesar duplicados
    for name, list in pairs(foundInstances) do
        -- Si hay más de 1 objeto con el mismo nombre (Ej: 2 'healTag' o 2 'glideBoost')
        if #list > 1 then
            warn("[GarbageCollector] Limpiando duplicados de: " .. name .. " en " .. character.Name)
            
            -- Opción A: Destruir TODOS para resetear el estado (Más seguro contra bugs físicos)
            for _, instance in ipairs(list) do
                instance:Destroy()
            end

            -- Si era una física, aseguramos que el Humanoide no quede flotando
            local hum = character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.PlatformStand = false
            end
        end
    end
end

-- Función: Limpieza total (Muerte o Fin de Ronda)
local function HardResetCharacter(character: Model)
    if not character then return end
    
    -- 1. Limpiar Tags
    for _, tag in ipairs(STATUS_TAGS) do
        if character:HasTag(tag) then
            character:RemoveTag(tag)
        end
    end

    -- 2. Destruir instancias huérfanas
    for _, desc in ipairs(character:GetDescendants()) do
        if INSTANCE_SET[desc.Name] then
            desc:Destroy()
        end
    end
    
    -- 3. Limpieza específica de Motores (Grabs glitcheados)
    local torso = character:FindFirstChild("torso")
    if torso then
        -- Limpiar motores de agarre viejos en el torso
        for _, child in ipairs(torso:GetChildren()) do
            if child:IsA("Motor6D") and (child.Name == "grabPart" or child.Name == "eggmanGrabPart") then
                -- No destruimos el motor base, solo si tiene un Part1 conectado inválido
                if child.Part1 == nil then
                   -- child:Destroy() -- Opcional, cuidado aquí
                end
            elseif child:IsA("Motor6D") and child.Name ~= "neck" and child.Name ~= "Root" then
                -- Motores creados dinámicamente suelen tener el nombre del jugador agarrado
                if Players:FindFirstChild(child.Name) then
                    child:Destroy()
                end
            end
        end
    end
end

-- [BUCLES DE EJECUCIÓN]

-- 1. Chequeo periódico (Cada 1 segundo)
-- Esto corrige el bug visual de Cream en tiempo real si se stackea.
task.spawn(function()
    while true do
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Character then
                SanitizeCharacter(player.Character)
            end
        end
        task.wait(1)
    end
end)

-- 2. Evento al Morir (Limpieza Inmediata)
local function onCharacterAdded(character)
    local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid
    if humanoid then
        humanoid.Died:Connect(function()
            HardResetCharacter(character)
        end)
    end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(onCharacterAdded)
    if player.Character then onCharacterAdded(player.Character) end
end)

-- 3. Evento Fin de Ronda
if roundEndedSignal then
    roundEndedSignal.Event:Connect(function()
        print("[GarbageCollector] Limpieza masiva por fin de ronda.")
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Character then
                HardResetCharacter(player.Character)
            end
        end
        
        -- Limpieza extra del Workspace
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj.Name == "pickUpHammer" or obj.Name == "orb" or obj.Name == "HeatwaveRadius" then
                obj:Destroy()
            end
        end
    end)
end

print("[System] GarbageCollector v1.0 Activo")