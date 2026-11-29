--!strict

-- Services
local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")

-- Reference
local serverGameFolder = ServerScriptService:FindFirstChild("game")

-- Modules
local rounds = require(serverGameFolder:FindFirstChild("rounds"))

-- External
task.spawn(function()
	while true do
		task.wait(1)

		local isRoundInProgress = rounds.inProgress()
		if isRoundInProgress then
			local currentAlivePlayers = CollectionService:GetTagged("alive")
			local currentDownedPlayers = CollectionService:GetTagged("downed")
			
			-- FIX: Solo se activa el estado LMS (solo) si hay 1 (o 0) vivos Y ningún jugador derribado.
			if currentAlivePlayers and #currentAlivePlayers <= 1 and currentDownedPlayers and #currentDownedPlayers == 0 then
				for _, object in pairs(currentAlivePlayers) do
					if object:IsA("Model") and not object:HasTag("solo") then
						object:AddTag("solo")
					end
				end
			else
				-- Si alguien es derribado (o hay más de 1 vivo), nos aseguramos de que nadie tenga el tag "solo"
				local playersWithSoloTag = CollectionService:GetTagged("solo")
				for _, object in pairs(playersWithSoloTag) do
					if object:IsA("Model") then
						object:RemoveTag("solo")
					end
				end
			end
		else
			-- Limpieza al terminar la ronda
			local playersWithSoloTag = CollectionService:GetTagged("solo")
			for _, object in pairs(playersWithSoloTag) do
				if object:IsA("Model") then
					object:RemoveTag("solo")
				end
			end
		end
	end
end)