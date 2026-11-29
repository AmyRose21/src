--!strict
--@localonex

local Players = game:GetService("Players")
local module = {}

-- this is the permission level of the script, you don't want people with a lower execution level
-- to execute this script, or even see it for that matter
module.permissionLevel = 2

-- execute the command
function module.callback(player: Player, targetID: number)
	assert(typeof(player) == "Instance")
	assert(typeof(targetID) == "number") 
	
	if not Players:GetNameFromUserIdAsync(targetID) then
		return false, "Invalid input."
	end
	
	local banHistory = Players:GetBanHistoryAsync(targetID) :: BanHistoryPages 
	--local lastBanActivity = banHistory:GetCurrentPage()[1]
	--if not lastBanActivity then
	--	return false, "Player is not banned."
	--end
	
	warn(targetID)
	Players:UnbanAsync({
		UserIds = {targetID};  
		ApplyToUniverse = true;
	})
	return true, nil
end

return module