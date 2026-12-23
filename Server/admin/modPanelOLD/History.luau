--[[
    Author: Nextix (ne_tix)
    Date: 06/08/2025
    Description: Handle the history.
]]

-- <- Return -> --
return {
	Callback = function(Player: Player, UserId: number | string)
		return require(script.Parent.HistoryHandler)(UserId)
	end,	
}