--!strict

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

-- Reference
local remotes = ReplicatedStorage:WaitForChild("remotes")
local displayStats = ReplicatedStorage:WaitForChild("displayStats")
local playerSettingsDataStore = DataStoreService:GetDataStore("PlayerSettingsStoreV2")

-- Variables
local gameStatsRemote = remotes:FindFirstChild("gameStats")
local plrStatsTemplate = script.Parent:FindFirstChild("settings")

-- Internal
local function serializeSettings(folderInstance: Instance): {[string]: any}
        local data = {}
        if not folderInstance then
                return data 
        end

        for _, child in ipairs(folderInstance:GetChildren()) do
                local isFolder = child:IsA("Folder")
                if isFolder then
                        data[child.Name] = serializeSettings(child)
                else
                        local success, value = pcall(function() 
                                return child.Value 
                        end)
                        
                        if success then
                                data[child.Name] = value
                        end
                end
        end
        
        return data
end

local function deserializeSettings(targetFolderInstance: Instance, savedData: {[string]: any})
        if not targetFolderInstance or not savedData then
                return 
        end

        for name, value in pairs(savedData) do
                local targetChild = targetFolderInstance:FindFirstChild(name)
                if targetChild then
                        if type(value) == "table" and targetChild:IsA("Folder") then
                                deserializeSettings(targetChild, value)
                        else
                                pcall(function()
                                        targetChild.Value = value 
                                end)
                        end
                end
        end
end

local function createStatFolder(player: Player)
        local statFolder = Instance.new("Folder")
        statFolder.Name = player.Name
        statFolder.Parent = displayStats

        local characterValue = Instance.new("StringValue")
        characterValue.Name = "character"
        characterValue.Value = "N\\A"
        characterValue.Parent = statFolder

        local deviceValue = Instance.new("StringValue")
        deviceValue.Name = "device"
        deviceValue.Value = "N\\A"
        deviceValue.Parent = statFolder

        local pingValue = Instance.new("NumberValue")
        pingValue.Name = "ping"
        pingValue.Value = 0
        pingValue.Parent = statFolder

        if not plrStatsTemplate then 
                return 
        end
        
        local playerSettingsFolder = plrStatsTemplate:Clone()
        playerSettingsFolder.Parent = statFolder

        local success, data = pcall(function()
                return playerSettingsDataStore:GetAsync(tostring(player.UserId) .. "_Settings")
        end)

        if success then
                if type(data) == "table" then
                        deserializeSettings(playerSettingsFolder, data)
                end
        end
        
        -- [NUEVO: PERSISTENCIA AFK]
        -- Aseguramos que existe el valor "IsAFK" dentro de los settings para que se guarde al salir
        if not playerSettingsFolder:FindFirstChild("IsAFK") then
                local afkBool = Instance.new("BoolValue")
                afkBool.Name = "IsAFK"
                afkBool.Value = false -- Por defecto empieza jugando
                afkBool.Parent = playerSettingsFolder
        end

        -- [NUEVO: OM CAMERA TOGGLE]
        -- Aseguramos que existe el valor "omCamera" dentro de los settings.
        -- El valor por defecto depende del dispositivo del jugador:
        --   - PC (teclado/raton): true  -> OM Cam ACTIVA por defecto
        --   - Mobile (touch):    false -> OM Cam APAGADA por defecto
        -- El servidor no puede saber el dispositivo del cliente en este punto (todavia no recibe inputs),
        -- asi que el cliente debe reportarlo via el RemoteEvent "reportDevice" (ver mas abajo).
        -- Mientras tanto, dejamos el valor en true (default para PC) y el cliente lo corregira si es mobile.
        local omCamExisting = playerSettingsFolder:FindFirstChild("omCamera")
        if not omCamExisting then
                local omCamBool = Instance.new("BoolValue")
                omCamBool.Name = "omCamera"
                omCamBool.Value = true -- default: PC. El cliente lo cambiara a false si es mobile.
                -- Marcar como default (no cargado del DataStore). El RemoteEvent reportDevice
                -- podra sobrescribirlo si el jugador es mobile.
                omCamBool:SetAttribute("isDefault", true)
                omCamBool.Parent = playerSettingsFolder
        else
                -- Si ya existe (cargado del DataStore), es una preferencia del jugador.
                -- No tocarlo.
                omCamExisting:SetAttribute("isDefault", false)
        end
end

-- ============================================================
-- REMOTE EVENT: reportDevice
-- El cliente llama a este remote al entrar para informar al servidor su plataforma.
-- Si es mobile y el valor es default (no guardado en DataStore), forzar omCamera = false.
-- ============================================================
local reportDeviceRemote = remotes:FindFirstChild("reportDevice")
if not reportDeviceRemote then
        reportDeviceRemote = Instance.new("RemoteEvent")
        reportDeviceRemote.Name = "reportDevice"
        reportDeviceRemote.Parent = remotes
end

-- Variable para recordar si el jugador ya reporto su dispositivo
local playersWhoReportedDevice = {}

reportDeviceRemote.OnServerEvent:Connect(function(player, device)
        if not player or not player.Parent then return end
        if typeof(device) ~= "string" then return end
        -- Solo procesar la primera vez que el jugador reporta su dispositivo
        if playersWhoReportedDevice[player] then return end
        playersWhoReportedDevice[player] = device

        local statFolder = displayStats:FindFirstChild(player.Name)
        if not statFolder then return end
        local settingsFolder = statFolder:FindFirstChild("settings")
        if not settingsFolder then return end
        local omCamVal = settingsFolder:FindFirstChild("omCamera")
        if not omCamVal then return end

        -- Solo ajustar si es default (no cargado del DataStore).
        -- Si el jugador ya tenia una preferencia guardada (true o false), respetarla.
        if omCamVal:GetAttribute("isDefault") == true then
                if device == "mobile" then
                        omCamVal.Value = false
                elseif device == "pc" then
                        omCamVal.Value = true
                end
                -- Marcar como ya procesado para que futuros cambios del jugador sean respetados
                omCamVal:SetAttribute("isDefault", false)
        end
end)

-- Limpiar memoria cuando el jugador se va
Players.PlayerRemoving:Connect(function(player)
        playersWhoReportedDevice[player] = nil
end)

gameStatsRemote.OnServerInvoke = function(player: Player, fps: number, ping: number)
        if not player or not player.Parent then
                return nil
        end
        
        local plrDisplayStats = displayStats:FindFirstChild(player.Name)
        if plrDisplayStats then
                local pingInstance = plrDisplayStats:FindFirstChild("ping")
                if pingInstance then
                        pcall(function()
                                pingInstance.Value = math.round(ping) 
                        end)
                end
        end
        
        return nil 
end

local function onPlayerAdded(player: Player): ()
        -- [IMPORTANTE] Cargamos los datos (y el estado AFK) PRIMERO
        createStatFolder(player)

        player.CharacterAdded:Connect(function(character: Model): ()
                -- [MODIFICADO: CHEQUEO AFK]
                -- Verificamos si el jugador guardó su estado como AFK antes de darle el tag "canPlay"
                local canPlay = true
                local statFolder = displayStats:FindFirstChild(player.Name)
                
                if statFolder then
                        local settingsFolder = statFolder:FindFirstChild("settings")
                        local afkValue = settingsFolder and settingsFolder:FindFirstChild("IsAFK")
                        
                        -- Si el valor IsAFK es verdadero, NO le damos permiso para jugar
                        if afkValue and afkValue.Value == true then
                                canPlay = false
                        end
                end

                if canPlay and character then
                        character:AddTag("canPlay")
                end
                
                local humanoid = character:FindFirstChild("Humanoid") :: Humanoid
                if humanoid then
                        humanoid.Died:Connect(function()
                                for i, v in character:GetTags() do
                                        character:RemoveTag(v);
                                end
                                
                                for i, v in player:GetTags() do
                                        player:RemoveTag(v)
                                end
                        end)
                end
        end)
end

local function onPlayerRemoving(player: Player): ()
        local statFolder = displayStats:FindFirstChild(player.Name)
        if not statFolder then
                return
        end

        local settingsFolder = statFolder:FindFirstChild("settings")
        if not settingsFolder then
                return
        end

        local settingsToSave = serializeSettings(settingsFolder)
        if not next(settingsToSave) then
                return 
        end

        local success, err = pcall(function()
                playerSettingsDataStore:SetAsync(tostring(player.UserId) .. "_Settings", settingsToSave)
        end)

        if not success then
                warn("Failed to save settings for player " .. player.Name .. ": " .. tostring(err))
        end
end

Players.PlayerAdded:Connect(function(player: Player): ()
        task.spawn(onPlayerAdded, player)
end)

Players.PlayerRemoving:Connect(onPlayerRemoving)