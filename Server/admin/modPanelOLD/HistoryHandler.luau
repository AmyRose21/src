--[[
    Author: Nextix (ne_tix)
    Date: 06/08/2025
    Description: Handles the ban history.
]]

-- <- Services -> --
local Players = game:GetService("Players");

-- <- Return -> --
return function(UserId: number | string)
	if type(UserId) ~= 'number' then
		pcall(function()
			UserId = Players:GetUserIdFromNameAsync(UserId)
		end)
	end
	--
	warn(`[MODERATION]: Trying to get ban history for userid, {UserId}`);
	--
	local Success, History = pcall(function()
		return Players:GetBanHistoryAsync(UserId)
	end)
	--
	if not Success then 
		warn('[MODERATION]: Couldnt get ban history.');
		return {}
	end
	--
	local Recent = History:GetCurrentPage()[1]
	return Recent
end