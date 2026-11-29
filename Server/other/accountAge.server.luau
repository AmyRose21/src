--!strict

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- Reference
local isStudio = RunService:IsStudio()
if isStudio then
	return
end

-- External
Players.PlayerAdded:Connect(function(player: Player)
	-- [SEGURIDAD P0] El filtro estaba muerto: AccountAge (en días) nunca es
	-- < 0, así que entraban cuentas recién creadas. Ahora exige 7 días real.
	local accountAge = player.AccountAge
	if accountAge < 7 then
		player:Kick("Your account must be atleast a week old!")
	end
end)