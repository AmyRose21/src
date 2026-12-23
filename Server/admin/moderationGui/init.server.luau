--!strict
--[[
	Moderation gui backend, this handles all the commands and sending
	to the client side handler. @localonex
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local remotes = ReplicatedStorage:FindFirstChild("remotes")
local modules = ServerScriptService:FindFirstChild("modules")
	
local moderationGui = ServerStorage.assets:FindFirstChild("moderationGui")
local SecureWebhook = require(game.ServerScriptService.modules.SecureWebhook)

-- [SEGURIDAD P0] WEBHOOK VIEJO ELIMINADO (mismo criterio que GameLogger:
-- se da por filtrado). Creá uno nuevo en Discord y pegalo entre las comillas;
-- mientras esté vacía no se envía el log de comandos del panel.
local MOD_WEBHOOK_URL = ""

local presetRankRoles = {
	["Owner"] = 999,
	["Developers"] = 999,
	["Admins"] = 6,
	["Moderators"] = 4,
	["Tester"] = 0, 
}

-- Devs : 999
-- Community Manager : 999
-- Admins : 6
-- Moderators : 4

--warn(firebase:SetAsync("482622187", {
--	Rank = "godspeed";
--	Level = 999;
--}))

local commands = {}
for i, v in script:GetChildren() do
	if not v:GetAttribute("ignore") then
		local success, returnedValue = pcall(require, v)
		if success then
			commands[v.Name] = returnedValue
		else
			warn(returnedValue)
		end
	end
end

-- checks if the player can bypass restrictions
local function canBypass(player: Player) 
	assert(typeof(player) == "Instance")
	
		-- [OWNER FIX] ACCESO DIRECTO DE PROPIETARIO
	-- Reemplaza 12345678 con TU UserId real de Roblox (o tu nombre)
	-- Puedes obtener tu ID en tu perfil de Roblox (los números en la URL)
	if player.UserId == 9052988857 or player.Name == "AmyRose_Dm0" then
		player:SetAttribute('RankLevel', 999) -- Nivel máximo
		player:SetAttribute('FireBaseRank', 'developer') -- Rango interno necesario
		return true
	end
	
			-- [OWNER FIX] ACCESO DIRECTO DE PROPIETARIO
	-- Reemplaza 12345678 con TU UserId real de Roblox (o tu nombre)
	-- Puedes obtener tu ID en tu perfil de Roblox (los números en la URL)
	if player.UserId == 7206874776 or player.Name == "SonicTheHedgehog_Dm0" then
		player:SetAttribute('RankLevel', 999) -- Nivel máximo
		player:SetAttribute('FireBaseRank', 'developer') -- Rango interno necesario
		return true
	end

	local success, plrGroupRole = pcall(function()
		return player:GetRoleInGroup(35960318)
	end)

	if not success then 
		return false
	end
	
	--if plrGroupRole == "Admins" then
	--	plrGroupRole = "Admin"
	--end  

	local plrInfo 
	if presetRankRoles[plrGroupRole] then
		local t = plrGroupRole
		if plrGroupRole:sub(#plrGroupRole, #plrGroupRole) == 's' then
			t = plrGroupRole:sub(1, #plrGroupRole - 1)
		end
		plrInfo = {
			Level = presetRankRoles[plrGroupRole];
			Rank = t or "???";
		}
    end
    
	if not plrInfo then
		return false
	end 

	if string.lower(plrInfo.Rank) == 'dev' then
		plrInfo.Rank = 'developer'
	end

	plrInfo.Rank = string.lower(plrInfo.Rank) 
	player:SetAttribute('RankLevel', plrInfo.Level or 0); 

	if plrInfo.Level <= 0 then
		return false
	end

	return true
end

remotes.moderationGui.OnServerInvoke = function(player: Player, method: string, ...)
	local args = {...}
	if not canBypass(player) then
		return false, "..."
	end
 
	local returnedValue = commands[method]
	assert(typeof(returnedValue) == "table", "(invalid method)") 

	local plrLevel = player:GetAttribute("RankLevel")
	if not plrLevel then
		return false, "Please Try Again."
	end

	if returnedValue.permissionLevel > plrLevel then
		return false, "You don't have permission to use this command!"
	end

	local s, r = pcall(returnedValue.callback, player, ...)
	if s then 
		local text = game:GetService("HttpService"):JSONEncode({...}) --table.concat({...}, ", ")
		local body = `The user [@{player.Name}](https://www.roblox.com/users/{player.UserId}/profile) has used the panel command \`{method}\`\n> \`Command Permission Level: {returnedValue.permissionLevel}\`\n> \`Player Permission Level: {plrLevel}\`\n> \`Player Rank: "{plrRank}"\`\n \Json Params:\n\`\`\`json\n{text}\n\`\`\``
		
		-- [SEGURIDAD P0] Solo se envía si hay webhook configurado.
		if MOD_WEBHOOK_URL ~= "" then
			SecureWebhook.default(
				MOD_WEBHOOK_URL,
				body
			)
		end
	end
	 
	return s, r
end

Players.PlayerAdded:Connect(function(player: Player)
	if canBypass(player) then
		local playerGui = player.PlayerGui
		local modGui = moderationGui:Clone()
		if modGui then
			modGui.Parent = playerGui
		end
	end
end)