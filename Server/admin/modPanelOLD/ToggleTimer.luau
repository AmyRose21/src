--[[
    Author: Nextix (ne_tix)
    Date: 06/24/2025
    Description: Handle the toggle timer (Turn off / on the game timer)
]]

-- <- Services -> --
local ReplicatedStorage = game:GetService('ReplicatedStorage');

-- <- Private Variables -> --
local settingsDisplay = ReplicatedStorage:FindFirstChild('settingsDisplay');

-- <- Return -> --
return {
	Place = 'serverSettings',
	Permission = 1,
	Callback = function(Player: Player)
		if settingsDisplay.ingameTimer:GetAttribute('StopTimer') then
			settingsDisplay.ingameTimer:SetAttribute('StopTimer', nil)
		else
			settingsDisplay.ingameTimer:SetAttribute('StopTimer', true)
		end
	end,
}