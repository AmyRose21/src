--[[
    Author: Nextix (ne_tix)
    Date: 06/08/2025
    Description: Handle the unban command.
]]

-- <- Services -> --
local Players = game:GetService("Players");

-- <- Modules -> --
local Logs = require(script.Parent.Parent.Logging);

-- <- Return -> --
return function(Player: Player, Arguments: {string})
	local Success, Error = pcall(function()
		Players:UnbanAsync({
			UserIds = {Arguments[1].UserId};
			ApplyToUniverse = true
		})
	end)
	--
	if Success then 
		warn(`[MODERATION]: Unbanned user, {Arguments[1].UserId}, reason, {Arguments[1].Reason}`);
		--
		task.spawn(function()
			Logs.SetLog(Player, {
				Action = 'UnBanUser';
				Reason = Arguments[1].Reason or 'None';
				Tick = tick();
				Player = Player.Name;
				UnBanType = 'Global';
			});
		end)
	else 
		warn(`[MODERATION]: Couldn't unban user, {Arguments[1].UserId} (Error, {Error})`);
	end
	--
	return Success, Error
end