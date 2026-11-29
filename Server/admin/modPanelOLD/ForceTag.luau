--[[
    Author: Nextix (ne_tix)
    Date: 06/24/2025
    Description: Turn on and off the cooldowns (Server Setting)
]]

-- <- Services -> --
-- <- Private Variables -> --
-- <- Return -> --
return {
	Place = 'developerSettings',
	Permission = 2,
	Callback = function(Player: Player, Tag: string)
		if Player.Character then
			Player.Character:AddTag(Tag)
		end
	end,
}