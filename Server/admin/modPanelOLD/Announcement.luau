--[[
    Author: Nextix (ne_tix)
    Date: 06/24/2025
    Description: Announcement System
]]

-- <- Services -> --
local ReplicatedStorage = game:GetService('ReplicatedStorage');
local Players = game:GetService('Players');
local MessagingService = game:GetService('MessagingService');

-- <- Private Variables -> --
local Remotes = ReplicatedStorage.remotes
local AnnouncementRemote = Remotes.Announcement

-- <- Return -> --
return {
	Permission = 3, -- Dev
	Callback = function(Player: Player, Type, Message)
		if Type == 'Server' then
			for _, Value in Players:GetChildren() do 
				AnnouncementRemote:InvokeClient(Value, {Message = Message, User = Player.Name})
			end
		elseif Type == 'Global' then
			MessagingService:PublishAsync('Announcement', {Message = Message, User = Player.Name})
		else
			warn(`[ANNOUNCEMENT], Something is wrong: No Type`);
		end
	end,
}