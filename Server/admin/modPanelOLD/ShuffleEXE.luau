--[[
    Author: Nextix (ne_tix)
    Date: 07/08/2025
    Description: Shuffle Exe List
]]

-- <- Services -> --
-- <- Private Variables -> --
-- <- Modules -> --
local ExeList = require(game.ServerScriptService.game:FindFirstChild("exeList"));

-- <- Return -> --
return {
	Place = 'serverSettings',
	Permission = 2,
	Callback = function(Player: Player)
		ExeList.Shuffle();
	end,
}