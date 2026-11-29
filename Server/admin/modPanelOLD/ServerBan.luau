--[[
    Author: Nextix (ne_tix)
    Date: 06/08/2025
    Description: Ban players from one server only.
]]
-- <- Services -> --

-- <- Services -> --
local Players = game:GetService('Players');

-- <- Private Variables -> --
local BannedUsers = {}

-- <- Functions -> --
local function Init()
	Players.PlayerAdded:Connect(function(Player: Player)
		if table.find(BannedUsers, Player.UserId) then
			Player:Kick(`You've been server banned.`);
		end
	end)
end

local function Kick(UserId: number)
	local Name = Players:GetNameFromUserIdAsync(UserId)
	local Target
	--
	for Index, Value in Players:GetChildren() do 
		if string.lower(Value.Name) == string.lower(Name) then 
			Target = Value
		end
	end
	--
	if not Target then
		warn(`[MODERATION]: Couldn't find user, {Name}`);
		--
		return false
	end
	--
	Target:Kick(`You've been server banned.`);
end

-- <- Return -> --
return {
	Permission = 1,
	Callback = function(Player: Player, UserId: number)
		if not script:GetAttribute('Loaded') then
			script:SetAttribute('Loaded', true);
			--
			Init()
		end
		--
		if table.find(BannedUsers, UserId) then
			table.remove(BannedUsers, table.find(BannedUsers, UserId));
			--
			return true, 'Unbanned user.'
		else 
			table.insert(BannedUsers, UserId);
			--
			Kick(UserId);
		end
		--
		return true, 'Banned user.'
	end
}