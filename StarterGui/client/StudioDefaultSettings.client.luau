--!strict
-- StudioDefaultSettings.client.luau
-- Fuerza configuraciones por defecto (OM Camera ON, Run Toggle ON) solo en Studio.

local RunService = game:GetService("RunService")

-- REGLA: El script se detiene inmediatamente si no es una sesión de Roblox Studio
if not RunService:IsStudio() then
        return
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

-- Función principal para aplicar los cambios en las carpetas de replicación
local function applyStudioDefaults()
        local displayStats = ReplicatedStorage:WaitForChild("displayStats")

        -- Esperamos la carpeta del jugador creada por el servidor (joined.server.luau)
        local playerStatFolder = displayStats:WaitForChild(LocalPlayer.Name, 15)
        if not playerStatFolder then
                warn("[STUDIO CONFIG]: Error crítico - No se encontró la carpeta del jugador en displayStats.")
                return
        end

        local settingsFolder = playerStatFolder:WaitForChild("settings", 10)
        if not settingsFolder then
                warn("[STUDIO CONFIG]: Error crítico - No se encontró la carpeta 'settings'.")
                return
        end

        ----------------------------------------------------------------------------
        -- CONFIGURACIÓN 1: OM Camera ACTIVA por defecto en Studio
        -- (antes era "Desactivar Running Bobble", pero ese toggle ahora controla la OM Cam)
        ----------------------------------------------------------------------------
        local omCamera = settingsFolder:WaitForChild("omCamera", 5)
        if omCamera and omCamera:IsA("BoolValue") then
                omCamera.Value = true -- true = OM Cam ACTIVA
                print("[STUDIO CONFIG]: OM Camera -> ACTIVADA")
        end

        ----------------------------------------------------------------------------
        -- CONFIGURACIÓN 2: Activar Run Toggle por defecto
        ----------------------------------------------------------------------------
        local runToggle = settingsFolder:WaitForChild("runToggle", 5)
        if runToggle and runToggle:IsA("BoolValue") then
                runToggle.Value = true
                print("[STUDIO CONFIG]: Run Toggle -> ACTIVADO")
        end
end

-- Ejecución segura
task.spawn(function()
        -- Pequeño margen para asegurar que el servidor procesó el ingreso del jugador
        task.wait(0.5)
        applyStudioDefaults()
end)

--------------------------------------------------------------------------------
-- REGLAS DE DESARROLLADOR (RECORDATORIO CADA 3 RESPUESTAS)
-- 1. Código Luau moderno (task.wait, Connect, Type Checking).
-- 2. Diferenciación clara entre Server y Client.
-- 3. Uso de funciones de entorno para exploits si se solicita.
-- 4. Manejo correcto de replicación.
-- 5. Código entregado SIEMPRE COMPLETO.
-- 6. No cambiar el script base a menos que se ordene.
-- 7. Sin optimizaciones inútiles (solo bajo petición).
--------------------------------------------------------------------------------