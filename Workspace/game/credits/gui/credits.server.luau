--!strict
--[[
	The old one was inconsistent and broken, and it looks a bit messy. 
	So here's the rescripted version with a much easier and cleaner feeling. @LocalOnex
	Relies heavily on UserService and userInfo, if you want you can integrate display names into the
	table that i've premade below <333 @LocalOnex (nvm it was using too much api)
	TODO: Fix the canvas scaling, there is WAY too many people (50+) to fit on UDim2.fromScale(0, 2)
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserService = game:GetService("UserService")
local HttpService = game:GetService("HttpService")
local workspace = game:GetService("Workspace")

type userData = { USER_NAME: string, ROLE_NAME: string, DISPLAY_NAME: string }

local gameFolder = workspace:WaitForChild("game")
local creditsInstance = gameFolder:FindFirstChild("credits")
if not creditsInstance then
	print('Credits were destroyed. The credits script has canceled.')
	return
end 

local creditsGui = creditsInstance:FindFirstChild("gui")
local templateInstance = creditsGui:FindFirstChild("template")

local roleConfig: { [string]: { ROLE_COLOR: Color3, ROLE_PRIORITY: number } } = {
	["game_creator"] = { ROLE_COLOR = Color3.fromRGB(255, 0, 0), ROLE_PRIORITY = -1 },
	["game_owner"] = { ROLE_COLOR = Color3.fromRGB(255, 170, 0), ROLE_PRIORITY = 1 },
	["developer"] = { ROLE_COLOR = Color3.fromRGB(255, 255, 0), ROLE_PRIORITY = 2 },
	["community_manager"] = { ROLE_COLOR = Color3.fromRGB(85, 255, 0), ROLE_PRIORITY = 3 },
}
local originalCreditsData: { {username: string, displayName: string, role: string} } = HttpService:JSONDecode(script:GetAttribute("ORIGINAL_DATA"))
local creditsData: { userData } = {
--	{ USER_NAME = "outlaikrblx", ROLE_NAME = "game_creator", DISPLAY_NAME = "OutLaik" },
	{ USER_NAME = "AmyRose_Dm0", ROLE_NAME = "game_creator", DISPLAY_NAME = "Amy Rose Original" },
	{ USER_NAME = "SonicTheHedgehog_Dm0", ROLE_NAME = "game_owner", DISPLAY_NAME = "Sonic Original" },
	{ USER_NAME = "SophiaTH_Dm0", ROLE_NAME = "developer", DISPLAY_NAME = "Shady" },
	{ USER_NAME = "Galletita_rrellena", ROLE_NAME = "developer", DISPLAY_NAME = "Sally Acorn" },
	{ USER_NAME = "wxaa_flire", ROLE_NAME = "community_manager", DISPLAY_NAME = "Rouge" },
	{ USER_NAME = "HolasoymatiasloveyYT", ROLE_NAME = "community_manager", DISPLAY_NAME = "Sheaker" },
}

-- just for safety since sometimes it might be pasted incorrectly.
for idx, packedData in creditsData do 
	local userName = packedData.USER_NAME
	local roleName = packedData.ROLE_NAME 
	
	creditsData[idx] = { USER_NAME = userName:lower(), ROLE_NAME = roleName:lower(), DISPLAY_NAME = packedData.DISPLAY_NAME }
end

-- search for a user inside of the creditsData
local function searchForUser(userName: string): userData?
	for idx, packedData in creditsData do
		if packedData.USER_NAME:lower() == userName:lower() then
			return packedData
		end
	end
	return nil
end

-- get role config safely, this is mostly for when one hasn't been implement (early on)
local function getRoleConfig(roleName: string)
	return roleConfig[roleName] or { ROLE_COLOR = Color3.new(1,1,1), ROLE_PRIORITY = 99 }	
end

-- this will automatically convert the old data table to the new one.
-- these datas will probably be pasted into the new table.
local function autoConvertOriginal()
	for i, v in originalCreditsData do 
		local role = v.role:gsub("[()]",""):gsub(" ", "_"):lower()
		local userName = v.username:lower()
		
		if not searchForUser(userName) then
			table.insert(creditsData, { USER_NAME = userName, ROLE_NAME = role, DISPLAY_NAME = v.displayName })
			print(`The user '{userName}' wasn't found in the new credits table. Might want to change this.`)
		end
	end
end

--autoConvertOriginal() 
-- sort them so that it will list them by priority
table.sort(creditsData, function(a: userData, b: userData): boolean 
	local roleDataA = getRoleConfig(a.ROLE_NAME)
	local roleDataB = getRoleConfig(b.ROLE_NAME)
	
	if roleDataA.ROLE_PRIORITY == roleDataB.ROLE_PRIORITY then
		return a.USER_NAME:len() < b.USER_NAME:len()
	end
	
	return roleDataA.ROLE_PRIORITY < roleDataB.ROLE_PRIORITY
end)

-- create a credit clone onto the creditsGui to show on the client.
local function creditEntry(userData: userData): typeof(templateInstance)
	local roleData = getRoleConfig(userData.ROLE_NAME)
	local success, userId = pcall(function() 
		return Players:GetUserIdFromNameAsync(userData.USER_NAME)	
    end)
    
	if not success then
		print(`Failed to get userId for user '{userData.USER_NAME}' :{userId}:`)
		return 
	end
	
	local success, plrThumbnail	= pcall(function()
		return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
	end)
	
	if not success then
		print(`Failed to retrieve user thumbnail for user '{userData.USER_NAME}' :{plrThumbnail}:`)
		return
	end

	local entryInstance = templateInstance:Clone()
	entryInstance.Name = userData.USER_NAME  
	entryInstance.username.Text = userData.DISPLAY_NAME
	entryInstance.avatar.Image = plrThumbnail
	entryInstance.role.Text = `({userData.ROLE_NAME:upper():gsub("_", " ")})`
	entryInstance.role.TextColor3 = roleData.ROLE_COLOR
	entryInstance.Parent = creditsGui.list
	entryInstance.Visible = true
	
	return entryInstance
end

-- actually do the task to create the credit instances
do
	for idx, userData in creditsData do
		task.spawn(function()
			local entryInstance = creditEntry(userData)
			if entryInstance then
				entryInstance.LayoutOrder = idx
			end 
		end)
	end
	--creditsGui.list.CanvasSize = UDim2.fromScale(0, 10)
	--creditsGui.list.AutomaticCanvasSize = Enum.AutomaticSize.XY
	
	--creditsGui.list.list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	--	local contentSize = creditsGui.list.list.AbsoluteContentSize
	--	creditsGui.list.CanvasSize = UDim2.fromOffset(0, contentSize.Y)
	--end) 
end