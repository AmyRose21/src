--!strict

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Reference
local remotes = ReplicatedStorage:WaitForChild("remotes")
local modules = ServerScriptService:WaitForChild("modules")

-- Variables
local movement = remotes:WaitForChild("movement")

-- [AC-V1] Endurecimiento del remote «movement» (agujero P1 de la auditoría):
-- antes retransmitía CUALQUIER argumento a todos los clientes sin filtro ni ritmo.
-- Ahora exige Vector3, estrangula el ritmo por jugador y rechaza posiciones
-- que se alejen de la verdad del servidor.
local ultimoEnvio = {}
local ULTIMO_INTERVALO = 0.05
local DISTANCIA_MAXIMA = 50

movement.OnServerEvent:Connect(function(player: Player, position: any): ()
	if not player then
		return
	end
	
	-- [AC-V1] Tipo estricto: sin Vector3 no hay nada que replicar.
	if typeof(position) ~= "Vector3" then
		return
	end
	
	local character = player.Character
	if not character then
		return
	end
	
	if not character:HasTag("in-game") then
		return
	end
	
	-- [AC-V1] Estrangulador por jugador (anti-inundación).
	local ahora = os.clock()
	local previo = ultimoEnvio[player]
	if previo and (ahora - previo) < ULTIMO_INTERVALO then
		return
	end
	ultimoEnvio[player] = ahora
	
	-- [AC-V1] La posición no puede alejarse de la posición real del servidor.
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if hrp and (hrp.Position - position).Magnitude > DISTANCIA_MAXIMA then
		return
	end
	
	movement:FireAllClients(character, position)
end)

game:GetService("Players").PlayerRemoving:Connect(function(player)
	ultimoEnvio[player] = nil
end)