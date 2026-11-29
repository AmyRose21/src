--!strict
-- Server/headRotation.server.luau
-- Manejador de Rotación de Cabeza Optimizado sin conflicto de réplica
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remotes = ReplicatedStorage:WaitForChild("remotes")
local headRotation = remotes:WaitForChild("headRotation")

headRotation.OnServerEvent:Connect(function(player: Player, rotateCFrame: any): ()
	local character = player.Character
	if character then
		-- Guardamos la rotación lógicamente para que el clon de King Crimson pueda reconstruirla
		-- sin alterar físicamente el C0 del jugador activo en el servidor (evita tirones).
		character:SetAttribute("HeadC0", rotateCFrame)
	end
	-- Enviamos a todos los clientes para que hagan la interpolación local súper fluida
	headRotation:FireAllClients(character, rotateCFrame)
end)