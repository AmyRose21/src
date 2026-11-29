--[[
    Author: Nextix (ne_tix)
    Date: 06/24/2025
    Description: Log System (GLOBAL)
]]

-- <- Services -> --
local DataStoreService = game:GetService("DataStoreService");

-- <- Private Variables -> --
local LogBase = DataStoreService:GetDataStore('Logs_8');

local ServerLogs = {}

-- <- Script -> --
coroutine.wrap(function()
	game:BindToClose(function()
		for Index, Stuff in ServerLogs do 
			local LogSuccess, LogReturn = pcall(function()
				return LogBase:GetAsync(`{Index}_ActionsLogs`)
			end)
			--
			if not LogReturn then
				LogReturn = {}
			end
			--
			for _, Value in Stuff do 
				table.insert(LogReturn, Value);
			end
			--
			LogBase:SetAsync(`{Index}_ActionsLogs`, LogReturn);
			--
			continue
		end
	end)
	--
	while task.wait(30) do 
		for Index, Stuff in ServerLogs do 
			local LogSuccess, LogReturn = pcall(function()
				return LogBase:GetAsync(`{Index}_ActionsLogs`)
			end)
			--
			if not LogReturn then
				LogReturn = {}
			end
			--
			for _, Value in Stuff do 
				table.insert(LogReturn, Value);
			end
			--
			LogBase:SetAsync(`{Index}_ActionsLogs`, LogReturn);
			--
			continue
		end
		--
		ServerLogs = {}
	end
end)()

-- <- Return -> --
return {
	Permission = 0,
	Callback = function(Player: Player, PlayerTolook: string)
		if PlayerTolook then
			
		else 
			local ReturnTable = {}
			local Success, Return = pcall(function()
				return LogBase:ListKeysAsync();
			end)
			--
			if Success then
				while true do 
					local Stuff = Return:GetCurrentPage();
					for Index, Value in Stuff do
						local Prefix = LogBase:GetAsync(Value.KeyName);
						ReturnTable[Value.KeyName] = Prefix
					end
					--
					if Return.IsFinished then
						break
					end
					--
					Return:AdvanceToNextPageAsync();
				end
			end
			--
			return ReturnTable
		end
	end,
	SetLog = function(Player: Player, NewLog)
		if not ServerLogs[Player.UserId] then
			ServerLogs[Player.UserId] = {}
		end
		--
		table.insert(ServerLogs[Player.UserId], NewLog);
	end,
}