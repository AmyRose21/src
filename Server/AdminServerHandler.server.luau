-- Servidor: Manejar eventos de administrador
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Crear RemoteEvent para comunicación cliente-servidor
local adminRemote = Instance.new("RemoteEvent")
adminRemote.Name = "AdminRemote"
adminRemote.Parent = ReplicatedStorage

-- Lista de IDs de administradores (debe coincidir con el cliente)
local adminIds = {
    9052988857, -- Tu ID
    -- Agrega aquí otros IDs de administradores
    -- Ejemplo: 123456789, -- Otro administrador
}

-- Función para verificar si es administrador
local function isAdmin(player)
    for _, adminId in ipairs(adminIds) do
        if player.UserId == adminId then
            return true
        end
    end
    return false
end

-- Función para saltar el mapa
local function skipMap(player)
    if not isAdmin(player) then return end
    
    local settingsDisplay = ReplicatedStorage:FindFirstChild("settingsDisplay")
    if settingsDisplay then
        local intermission = settingsDisplay:FindFirstChild("intermission")
        local ingameTimer = settingsDisplay:FindFirstChild("ingameTimer")
        
        if intermission then
            intermission.Value = 1
        end
        
        if ingameTimer then
            ingameTimer.Value = 1
        end
        
        -- Notificar a todos los jugadores
        for _, plr in Players:GetPlayers() do
            local message = Instance.new("Message")
            message.Text = "🗺️ Mapa saltado por " .. player.Name
            message.Parent = plr:FindFirstChild("PlayerGui") or workspace
            game:GetService("Debris"):AddItem(message, 3)
        end
    end
end

-- Función para cambiar modo de juego
local function setGameMode(player, mode)
    if not isAdmin(player) then return end
    
    local settingsDisplay = ReplicatedStorage:FindFirstChild("settingsDisplay")
    if settingsDisplay then
        local gamemode = settingsDisplay:FindFirstChild("gamemode")
        if gamemode then
            local oldMode = gamemode.Value
            gamemode.Value = mode
            
            -- Notificar a todos los jugadores
            for _, plr in Players:GetPlayers() do
                local message = Instance.new("Message")
                message.Text = "🎯 Modo cambiado de " .. oldMode .. " a " .. mode .. " por " .. player.Name
                message.Parent = plr:FindFirstChild("PlayerGui") or workspace
                game:GetService("Debris"):AddItem(message, 3)
            end
        end
    end
end

-- Manejar eventos del cliente
adminRemote.OnServerEvent:Connect(function(player, action, ...)
    if action == "skipMap" then
        skipMap(player)
    elseif action == "setMode" then
        local mode = ...
        setGameMode(player, mode)
    end
end)

print("✅ AdminServerHandler iniciado")