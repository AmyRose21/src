--[[
    Author: Nextix (ne_tix)
    Date: 06/25/2025
    Description: Set timer
]]

-- <- Services -> --
local ReplicatedStorage = game:GetService('ReplicatedStorage');

-- <- Private Variables -> --
local settingsDisplay = ReplicatedStorage:FindFirstChild('settingsDisplay');

-- <- Return -> --
return {
	Place = 'serverSettings',
	Permission = 2,
	Callback = function(Player: Player, Time: number) -- Had to use richard ways cause this fucking gameis coded with the ass..
		settingsDisplay.ingameTimer:SetAttribute('StopTimer', true) 
		settingsDisplay.ingameTimer.Value = Time and Time or 1
		--
		task.wait(.4)
		--
		settingsDisplay.ingameTimer:SetAttribute('StopTimer', nil)
	end,
}