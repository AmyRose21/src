--[[
    Author: Nextix (ne_tix)
    Date: 06/08/2025
    Description: Handle the kick command.
]]

-- <- Services -> --
local Players = game:GetService("Players");

-- <- Return -> --
return {
	Permission = 1,
	Callback = function(Player: Player, Arguments: {any})
		Arguments = table.pack(Arguments);
		warn(Arguments)
		--
		local Target: Player
		--
		for Index, Value in Players:GetChildren() do 
			if string.lower(Value.Name) == string.lower(Arguments[1]) then 
				Target = Value
			end
		end
		--
		if not Target then
			warn(`[MODERATION]: Couldn't find user, {Arguments[1]}`);
			--
			return false
		end
		--
		if Target:GetAttribute('FireBaseRank') and Player:GetAttribute('FireBaseRank') ~= 'developer' or Target:GetAttribute('RankLevel') and Target:GetAttribute('RankLevel') > Player:GetAttribute('RankLevel') then -- devs just bypass the rule
			return
		end
		--
		Target:Kick(`You have been kicked from the experience by {Player.Name}.`);
		--
		return true, 'Kicked user.'
	end,
}