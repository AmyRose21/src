--[[
    Author: Nextix (ne_tix)
    Date: 06/08/2025
    Description: Handles the ban command.
]]

-- <- Services -> --
local Players = game:GetService("Players");

-- <- Modules -> --
local History = require(script.Parent.HistoryHandler);
local Logs = require(script.Parent.Logging);
local UnbanUser = require(script.UnbanUser);
local Firebase = require(game.ServerScriptService.modules.FirebaseService)('https://td-reborn-panel-default-rtdb.firebaseio.com/', 'HUYSM8sb6LeTIdSHFE2kBUDiZgODDZZQS8rpXAIG');

-- <- Private Variables -> --
local Whitelist = Firebase:GetFirebase('Whitelist');

-- <- Return -> --
return {
	Permission = 1,
	Callback = function(Player: Player, Arguments: {string})
		Arguments = table.pack(Arguments)
		--
		local HistoryPlayer = History(Arguments[1].Player)
		if (HistoryPlayer and not HistoryPlayer.Ban) or (not HistoryPlayer) then 
			local SuccessTest, PlayerInfo = pcall(function()
				return Whitelist:GetAsync(`{Arguments[1].UserId}`)
			end)
			--
			if SuccessTest and PlayerInfo and PlayerInfo.Level and PlayerInfo.Level >= Player:GetAttribute('RankLevel') then -- So you can't ban admins / devs :p
				warn('[MODERATION]: Player have a higher / the same rank than / as the player.. (Cant ban)')
				--
				return
			end
			--
			if Player.UserId == Arguments[1].UserId then
				warn(`[MODERATION]: You cant ban yourself..`)
				--
				return
			end
			--
			local Success, Error = pcall(function()
				Players:BanAsync({
					UserIds = {Arguments[1].UserId};
					Duration = Arguments[1].Duration or -1;
					DisplayReason = Arguments[1].Reason or 'None';
					PrivateReason = tostring(Player.UserId);
					ExcludeAltAccounts = Arguments[1].Alts or false;
					ApplyToUniverse = true
				})
			end)
			--
			if Success then 
				warn(`[MODERATION]: Banned user, {Arguments[1].Player}, reason, {Arguments[1].Reason}`);
				--
				task.spawn(function()
					Logs.SetLog(Player, {
						Action = 'BanUser';
						Tick = tick();
						Duration = Arguments[1].Duration or -1;
						Player = Player.Name;
						Reason = Arguments[1].Reason or 'None';
					});
				end)
			else 
				warn(`[MODERATION]: Couldn't ban user, {Arguments[1].Player} (Error, {Error})`);
			end
			--
			return Success, Error
		else 
			return UnbanUser(Player, Arguments)
		end
	end,
}