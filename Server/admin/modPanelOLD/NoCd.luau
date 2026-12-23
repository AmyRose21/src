--[[
    Author: Nextix (ne_tix)
    Date: 06/24/2025
    Description: Turn on and off the cooldowns (Server Setting)
]]

-- <- Services -> --
local ReplicatedStorage = game:GetService('ReplicatedStorage');
local Players = game:GetService('Players');

-- <- Private Variables -> --
local displayPlayers = ReplicatedStorage:FindFirstChild('displayPlayers');

local Connection

-- <- Modules -> --
local CooldownModule = require(game.ServerScriptService.modules.cooldowns);

-- <- Return -> --
return {
	Place = 'serverSettings',
	Permission = 2,
	Callback = function(Player: Player)
		if not workspace:GetAttribute('NoCd') then
			workspace:SetAttribute('NoCd', true);
		else 
			workspace:SetAttribute('NoCd', nil);
		end
	end,
}