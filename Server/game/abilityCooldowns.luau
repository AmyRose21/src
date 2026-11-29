--!strict

-- Top
local abilityCooldowns = {}

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Reference
local remotes = ReplicatedStorage:WaitForChild("remotes")
local colorDirectory = {
	canUse = Color3.new(1, 1, 1),
	onUse = Color3.new(0, 1, 0)
}

-- Variables
local cooldownRemote = remotes:WaitForChild("abilityCooldowns")
local cooldownTable = {}

-- Internal
function abilityCooldowns.onServerEvent(...): ()	
	local params = { ... }
	local player = params[1]
	local canUseColor = params[2]
	local abilityName = params[3]
	
	local playerCooldowns = cooldownTable[player.UserId]
	if not playerCooldowns  then
		cooldownTable[player.UserId] = {}
		playerCooldowns = cooldownTable[player.UserId]
	end
	
	cooldownTable[player.UserId][abilityName] = canUseColor
	-- [FIX RED + CROSS-TALK] Eco solo al dueño: antes FireAllClients hacia que la
	-- UI de cooldown de OTROS jugadores parpadeara con tus colores (el mensaje no
	-- lleva identidad de jugador y el cliente lo aplica a sus propios iconos).
	cooldownRemote:FireClient(player, canUseColor, abilityName)
end

function abilityCooldowns.canUseAbility(player: Player, abilityName: string): boolean
	local playerCooldowns = cooldownTable[player.UserId]
	if not playerCooldowns  then
		-- [FIX MEMORIA] Clave por UserId: antes se creaba una tabla con clave Player
		-- (retiene la instancia del jugador) que nadie leia ni se limpiaba jamas.
		cooldownTable[player.UserId] = {}
		return false
	end
	
	local cooldownColor = playerCooldowns[abilityName]
	if cooldownColor then
		if cooldownColor == colorDirectory.canUse then
			return true
		end
	end
	
	return false
end

-- External
cooldownRemote.OnServerEvent:Connect(abilityCooldowns.onServerEvent)

Players.PlayerRemoving:Connect(function(player: Player): ()
	cooldownTable[player.UserId] = nil
end)

return abilityCooldowns