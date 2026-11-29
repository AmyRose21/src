--!strict
--[[
	MODIFICADO:
	- Añadida RemoteFunction "GetAutoCompleteCommands".
	- El cliente llama a esta función para obtener una lista de comandos que puede autocompletar.
	- La lista se filtra según el nivel de permiso del jugador.
]]

local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage") -- [NUEVO]

type adminConfigOptions = {
	AUTO_ALLOW_STUDIO: boolean,
}

local global = ServerScriptService:FindFirstChild("global")
local adminCommandsConfig = global:FindFirstChild("adminCommands")
local adminConfigOptions: adminConfigOptions = adminCommandsConfig:GetAttributes()

local textCommandStorage = TextChatService:FindFirstChild("adminTextChatCommands")
if not textCommandStorage then
	textCommandStorage = Instance.new("Folder")
	textCommandStorage.Name = "adminTextChatCommands"
	textCommandStorage.Parent = TextChatService
end

-- [NUEVO] Creación de la RemoteFunction para autocompletado
local remotes = ReplicatedStorage:WaitForChild("remotes")
local getCommandsFunc = Instance.new("RemoteFunction")
getCommandsFunc.Name = "GetAutoCompleteCommands"
getCommandsFunc.Parent = remotes

-- register a text chat command from the instance.
local function registerTextChatCommand(commandInstance: ModuleScript)
	local success, returnedCallback = pcall(require, commandInstance)
	if not success then
		warn(`⚠ Failure to require textchatcommand named '{commandInstance.Name}'`)
		return
	end
	
	local textChatCommand = Instance.new("TextChatCommand")
	textChatCommand.Name = commandInstance.Name
	textChatCommand.PrimaryAlias = "/"..commandInstance.Name
	textChatCommand:SetAttribute("EXECUTION_LEVEL", commandInstance:GetAttribute("EXECUTION_LEVEL"))
	textChatCommand.Parent = textCommandStorage
	textChatCommand.Triggered:Connect(function(originTextSource: TextSource, unfilteredText: string) 
		local splitText = unfilteredText:gsub("/"..commandInstance.Name, " "):split(" ")
		local filteredArgs = {}
		for i, v in splitText do
			if v ~= "" then
				table.insert(filteredArgs, v)
			end
		end
		
		local player = Players:GetPlayerByUserId(originTextSource.UserId)	
		if not player then
			return
		end
		
		local plrRank = player:GetAttribute("RankLevel")
		if not plrRank then
			return
		end
		 
		if tonumber(plrRank) < tonumber(textChatCommand:GetAttribute("EXECUTION_LEVEL")) then
			return
		end
		 
		returnedCallback(player, unpack(filteredArgs))
	end)
end

-- register all the commands in the adminCommandsConfig folder
do
	for _, commandInstance in adminCommandsConfig:GetChildren() do
		if commandInstance:IsA("ModuleScript") then
			registerTextChatCommand(commandInstance)
		end
	end
end

-- [NUEVO] Lógica para responder al cliente con los comandos disponibles
getCommandsFunc.OnServerInvoke = function(player: Player)
	local plrRank = player:GetAttribute("RankLevel") or 0
	local availableCmds = {"/w ", "/whisper "} -- Comandos base para todos

	for _, command in ipairs(textCommandStorage:GetChildren()) do
		if command:IsA("TextChatCommand") then
			local cmdLevel = command:GetAttribute("EXECUTION_LEVEL") or 999
			if plrRank >= cmdLevel then
				table.insert(availableCmds, command.PrimaryAlias .. " ")
			end
		end
	end
	
	table.sort(availableCmds)
	return availableCmds
end