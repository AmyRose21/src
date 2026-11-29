--[[
	--- Admin panel client side (EFFECTS / REMOTES Stuff) ---
	--- Nextix
	--- 06/24/2025
	--- @frontend
]]

-- <- Services -> --
local Players = game:GetService('Players');
local ReplicatedStorage = game:GetService('ReplicatedStorage');
local TweenService = game:GetService('TweenService');
local Debris = game:GetService('Debris');

-- <- Private Variable -> --
local Remotes = ReplicatedStorage.remotes
local Announcement = Remotes.announcement

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer.PlayerGui
local MiscStuff = PlayerGui.misc

local CurrentAnnouncementFrame
local CurrentTask

local FinishedPos = script.announcement.Position

-- <- Connection -> --
Announcement.OnClientEvent:Connect(function(Data: {Message: string, User: string})
	local function Delete(Frame: Frame)
		Frame:SetAttribute('Destroying', true)
		--
		task.cancel(CurrentTask);
		--
		CurrentTask = nil
		CurrentAnnouncementFrame = nil
		--
		TweenService:Create(Frame, TweenInfo.new(1.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.fromScale(0.269, -1.5)}):Play()
		--
		Debris:AddItem(Frame, 1.5);
	end
	--
	if Data.Message and Data.User then
		if CurrentAnnouncementFrame then
			Delete(CurrentAnnouncementFrame);
		end
		--
		local NewCopy = script.announcement:Clone();
		NewCopy.Position = UDim2.fromScale(0.269, -1);
		NewCopy.User.Text = Data.User
		NewCopy.Message.Text = Data.Message
		NewCopy.Parent = MiscStuff
		--
		CurrentAnnouncementFrame = NewCopy
		--
		CurrentTask = task.spawn(function()
			local CurrentIndex = 0
			for Index, Value in utf8.graphemes(Data.Message) do 
				CurrentIndex += 1
				--
				NewCopy.Message.MaxVisibleGraphemes = CurrentIndex
				--
				task.wait(math.clamp(.1 - (#Data.Message * .002), .03, .08))
			end
		end)
		--
		TweenService:Create(NewCopy, TweenInfo.new(1.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = FinishedPos}):Play()
		--
		task.delay(7, function()
			if NewCopy and not NewCopy:GetAttribute('Destroying') then
				Delete(NewCopy);
			end
		end)
	end
end)