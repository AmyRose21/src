--[[
	--- Admin Panel for Sonic.EXE The Disaster Reborn ---
	--- @gameripper665 & Nextix
	--- 17/05/25
	--- @backend
]]

-- Services
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local MessagingService = game:GetService('MessagingService');

-- Reference
local modGui = ServerStorage:FindFirstChild("modguiOLD")
local remotes = modGui:FindFirstChild("remotes")
local isStudio = RunService:IsStudio()
local Modules = ServerScriptService.modules

local RepRemotes = ReplicatedStorage.remotes
local AnnouncementRemote = RepRemotes.Announcement

-- Modules
local Firebase = require(Modules.FirebaseService)('https://td-reborn-panel-default-rtdb.firebaseio.com/', 'HUYSM8sb6LeTIdSHFE2kBUDiZgODDZZQS8rpXAIG');

-- Variables
local hasAccessRemote = remotes:FindFirstChild("hasAccess")
local WhiteBase = Firebase:GetFirebase('Whitelist');

--warn(WhiteBase:SetAsync("701511332", {
--	Rank = "Community Manager";
--	Level = 3;
--}))

-- Internal
function canBypass(player: Player): boolean
	if not player then
		return false
	end
	--
	local Info = WhiteBase:GetAsync(`{player.UserId}`);
	if not Info then
		return false
	end
	--
	if string.lower(Info.Rank) == 'dev' then
		Info.Rank = 'developer'
	end
	Info.Rank = string.lower(Info.Rank) 
	--
	player:SetAttribute('FireBaseRank', Info.Rank and Info.Rank or 'none');
	player:SetAttribute('RankLevel', Info.Level and Info.Level or 0);
	--
	return true
end

function onPlayerAdded(player: Player): ()
	if not canBypass(player) then
		return
	end
	
	player:SetAttribute("playerInfoLoaded", true)
	
	local playerGui = player:FindFirstChild("PlayerGui")
	local clone = modGui:Clone()
	
	if playerGui then
		clone.Parent = playerGui
	end
	--
	local CloneRemotes = clone.remotes
	local CloneRF = CloneRemotes.RemoteFunction
	--
	CloneRF.OnServerInvoke = function(Player: Player, ...)
		if not canBypass(Player) then
			return
		end
		--
		return HandleRF(Player, ...)
	end
end

function HandleRF(Player: Player, ...): any
	if not Player:GetAttribute('FireBaseRank') or Player:GetAttribute('FireBaseRank') == 'None' then
		Player:Kick('No Access.')
		--
		return
	end
	--
	local Arguments = {...}
	--
	if Arguments[1] == 'GetCommands' then
		local ReturnLol = {}
		--
		for Index, Value in script:GetChildren() do 
			if Value:IsA('ModuleScript') then
				local Success, Result = pcall(function()
					return require(Value);
				end)
				--
				if Success and Result then
					ReturnLol[Value.Name] = Result
				end
			end
		end
		--
		return ReturnLol
	end
	--
	local ModuleName = Arguments[1]
	if not ModuleName then
		return
	end
	--
	table.remove(Arguments, 1);
	--
	local FoundModule: ModuleScript = script:FindFirstChild(ModuleName);
	if not FoundModule or FoundModule.ClassName ~= 'ModuleScript' then
		return
	end
	--
	local NewLog = {
		Action = ModuleName;
		Args = Arguments;
		Tick = tick();
		Player = Player.Name;
	}
	--
	local Success, Return = pcall(function()
		local ModuleLol = require(FoundModule);
		--
		if Player:GetAttribute('RankLevel') and Player:GetAttribute('RankLevel') >= (ModuleLol.Permission or 0) then
			if ModuleName ~= 'Logging' and ModuleName ~= 'BanUser' and ModuleName ~= 'History' then
				coroutine.wrap(function()
					require(script.Logging).SetLog(Player, NewLog);
				end)()
			end
			--
			return ModuleLol.Callback(Player, table.unpack(Arguments));
		end
	end)
	--
	return Return
end

-- External
task.spawn(function()
	-- for all players in server
	for _, player in pairs(Players:GetPlayers()) do
		task.delay(0.1, onPlayerAdded, player)
	end
	
	-- on player added
	Players.PlayerAdded:Connect(onPlayerAdded)
end)

MessagingService:SubscribeAsync('Announcement', function(Data)
	for _, Value in Players:GetChildren() do 
		AnnouncementRemote:InvokeClient(Value, {Message = Data.Data.Message, User = Data.Data.User})
	end
end)