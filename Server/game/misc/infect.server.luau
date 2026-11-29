--!strict
-- ServerScriptService/game/infect.server.luau
-- [SISTEMA DE INFECCIÓN PURGADO]
-- Toda la lógica que transformaba al jugador en un Minion/EXE ha sido eliminada.
-- El evento se mantiene activo (pero vacío) como puente seguro para la futura
-- pantalla de Continue, evitando errores de desconexión en el cliente. [1]
-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
-- Reference
local remotes = ReplicatedStorage:WaitForChild("remotes")
local infectRemote = remotes:WaitForChild("infect")
-- External
infectRemote.OnServerEvent:Connect(function(player: Player): ()
if not player or not player.Character then
return
end
-- El jugador ha decidido "Continuar" (o se le acabó el tiempo en la UI).
-- Anteriormente, aquí iba el código que destruía sus texturas, lo soldaba
-- a un dummy de Exe y le otorgaba las físicas de Minion.

-- Ahora no ocurre nada. El jugador permanecerá como un cadáver/espectador
-- hasta que decidas qué nueva mecánica de Continue implementarás en el futuro.

-- print("[Continue System]: El jugador " .. player.Name .. " ha procesado la decisión del Continue.")
end)