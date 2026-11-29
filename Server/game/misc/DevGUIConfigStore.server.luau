--!strict
-- ServerScriptService/DevGUIConfigStore.server.luau
-- Sistema Universal de Guardado en la Nube para GUIs (Posiciones, Estados, etc.)
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Base de datos en la nube
local guiDataStore = DataStoreService:GetDataStore("DeveloperGUIConfigs_Cloud_V1")

-- Caché temporal para no saturar los límites de Roblox
local playerCache = {}

-- Crear Puentes de Comunicación (Remotes)
local remotes = ReplicatedStorage:WaitForChild("remotes")

local saveEvent = remotes:FindFirstChild("SaveGUIConfig") or Instance.new("RemoteEvent")
saveEvent.Name = "SaveGUIConfig"
saveEvent.Parent = remotes

local getFunc = remotes:FindFirstChild("GetGUIConfigs") or Instance.new("RemoteFunction")
getFunc.Name = "GetGUIConfigs"
getFunc.Parent = remotes

-- [ARSENAL V3 · PROHIBICIÓN EXE] Tails Doll es un EXE: sus ranuras SOLO
-- aceptan "Nativa". Las habilidades de superviviente (curación, bloqueo,
-- iframes, escapes) en un EXE de 800 de vida serían muy rotas, así que el
-- servidor las neutraliza de raíz aunque un cliente modificado intente
-- guardarlas. Los datos viejos de la nube (Arsenal V2) se auto-corrijen:
-- al cargarse se convierten en "Nativa" y al guardarse se reescriben.
local EXE_FIJO_CHARS = {
        tailsdoll = true,
}
local function sanitizeLoadoutValue(key: string, value: any): any
        if value == nil then return nil end
        local charName = string.match(key, "^Loadout_([%w]+)_Slot%d+$")
        if charName and EXE_FIJO_CHARS[charName] and value ~= "Nativa" then
                return "Nativa"
        end
        return value
end

-- [FIX SALLY/LOADOUT] Espejar los loadouts equipados como atributos del
-- Player. El servidor (spellThief) valida con ellos qué habilidades
-- personalizadas puede castear cada jugador, sin leer el DataStore.
local function mirrorLoadoutAttributes(player: Player, data: { [string]: any })
        for key, value in pairs(data) do
                if string.sub(key, 1, 8) == "Loadout_" then
                        local safeValue = sanitizeLoadoutValue(key, value)
                        if safeValue ~= value then
                                data[key] = safeValue -- auto-corrige la caché/nube heredada
                        end
                        pcall(function()
                                player:SetAttribute(key, safeValue)
                        end)
                end
        end
end

-- Cargar datos cuando el jugador entra
Players.PlayerAdded:Connect(function(player)
        local success, data = pcall(function()
                return guiDataStore:GetAsync(tostring(player.UserId))
        end)
        
        if success and data then
                playerCache[player] = data
                print("☁️ [Nube GUI] Configuraciones cargadas para " .. player.Name)
        else
                playerCache[player] = {} -- Si es nuevo o hubo error, crear tabla limpia
        end

        -- [FIX SALLY/LOADOUT] Espejo inicial de los loadouts guardados.
        mirrorLoadoutAttributes(player, playerCache[player])
end)

-- Guardar datos cuando el jugador se va
Players.PlayerRemoving:Connect(function(player)
        local data = playerCache[player]
        if data then
                local success, err = pcall(function()
                        guiDataStore:SetAsync(tostring(player.UserId), data)
                end)
                if not success then
                        warn("☁️ [Nube GUI] Error guardando datos de " .. player.Name .. ": " .. tostring(err))
                else
                        print("☁️ [Nube GUI] Configuraciones guardadas exitosamente para " .. player.Name)
                end
                playerCache[player] = nil
        end
end)

-- Escuchar cuando un Script Local quiere guardar un dato
saveEvent.OnServerEvent:Connect(function(player, key: string, value: any)
        if playerCache[player] then
                -- [ARSENAL V3 · PROHIBICIÓN EXE] Sanear ANTES de guardar: un
                -- cliente modificado no puede meter habilidades custom en las
                -- ranuras de un EXE (Tails Doll). El gate de casteo de
                -- spellThief queda como segunda capa de defensa.
                if string.sub(key, 1, 8) == "Loadout_" then
                        value = sanitizeLoadoutValue(key, value)
                        pcall(function()
                                player:SetAttribute(key, value)
                        end)
                end
                playerCache[player][key] = value
        end
end)

-- Escuchar cuando un Script Local pide sus datos
getFunc.OnServerInvoke = function(player)
        -- Esperar a que los datos hayan cargado de la nube
        while not playerCache[player] and player.Parent do
                task.wait(0.1)
        end
        return playerCache[player] or {}
end