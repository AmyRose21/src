local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local remotes = ReplicatedStorage:FindFirstChild("remotes")
if not remotes then remotes = Instance.new("Folder", ReplicatedStorage); remotes.Name = "remotes" end

local hammerRemote = remotes:FindFirstChild("PlayerHammerRemote")
if not hammerRemote then
	hammerRemote = Instance.new("RemoteEvent")
	hammerRemote.Name = "PlayerHammerRemote"
	hammerRemote.Parent = remotes
end

local getCustomHammersFunc = remotes:FindFirstChild("GetCustomHammers")
if not getCustomHammersFunc then
	getCustomHammersFunc = Instance.new("RemoteFunction")
	getCustomHammersFunc.Name = "GetCustomHammers"
	getCustomHammersFunc.Parent = remotes
end

local hammerCollection = ServerStorage:FindFirstChild("HammerCollection")
if not hammerCollection then
	hammerCollection = Instance.new("Folder")
	hammerCollection.Name = "HammerCollection"
	hammerCollection.Parent = ServerStorage
end

getCustomHammersFunc.OnServerInvoke = function(player)
	local list = {}
	for _, model in ipairs(hammerCollection:GetChildren()) do
		if model:IsA("Model") then table.insert(list, model.Name) end
	end
	return list
end

local function forceReEquip(amyPlayer)
	local char = amyPlayer.Character
	if char and char:FindFirstChild("arm1") then
		local hammer = char.arm1:FindFirstChild("hammer")
		if hammer then hammer:Destroy() end
	end
	
	-- [BUFF SALLE]: Aplicar Tag de Bloqueo permanentemente
	local customHammer = amyPlayer:GetAttribute("CustomHammerName")
	if customHammer and string.lower(customHammer) == "salle" then
		if char and not char:HasTag("blocking") then
			char:AddTag("blocking")
		end
	else
		if char and char:HasTag("blocking") then
			char:RemoveTag("blocking")
		end
	end

	task.spawn(function()
		local success, amyModule = pcall(require, ServerScriptService:WaitForChild("game"):WaitForChild("abilities"):WaitForChild("amy"))
		if success and amyModule and amyModule.internal and amyModule.internal.reEquipHammer then
			amyModule.internal.reEquipHammer(amyPlayer)
		end
	end)
end

local function releaseVictim(player)
	local oldTargetName = player:GetAttribute("PlayerHammerName")
	player:SetAttribute("PlayerHammerName", nil)

	if oldTargetName then
		local targetPlayer = Players:FindFirstChild(oldTargetName)
		if targetPlayer then
			targetPlayer:SetAttribute("IsAmyHammerTarget", nil)
			if targetPlayer.Character and not targetPlayer.Character:HasTag("morphed") then
				targetPlayer.Character:AddTag("canPlay")
			end
			hammerRemote:FireClient(targetPlayer, "StopSpectate")
		end
	end
end

hammerRemote.OnServerEvent:Connect(function(player, action, targetName, extraValue)
	local isAmy = (player.Name == "AmyRose_Dm0" or (player.Character and player.Character:GetAttribute("IsAmyPrime")))
	if not isAmy then return end

	if action == "Set" then
		releaseVictim(player)
		player:SetAttribute("CustomHammerName", nil)

		local targetPlayer = Players:FindFirstChild(targetName)
		if targetPlayer and targetPlayer.Character and not targetPlayer.Character:HasTag("morphed") then
			player:SetAttribute("PlayerHammerName", targetPlayer.Name)
			targetPlayer:SetAttribute("IsAmyHammerTarget", true)
			if targetPlayer.Character:HasTag("canPlay") then targetPlayer.Character:RemoveTag("canPlay") end
			hammerRemote:FireClient(targetPlayer, "Spectate", player)
			forceReEquip(player)
		end
	elseif action == "SetCustom" then
		releaseVictim(player)
		player:SetAttribute("CustomHammerName", targetName)
		forceReEquip(player)
	elseif action == "Release" then
		releaseVictim(player)
		player:SetAttribute("CustomHammerName", nil)
		forceReEquip(player)
	elseif action == "SetSetting" then
		player:SetAttribute(targetName, extraValue)
		forceReEquip(player)
	end
end)

Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function(char)
		if plr:GetAttribute("IsAmyHammerTarget") then
			task.wait(0.2)
			if char:HasTag("canPlay") then char:RemoveTag("canPlay") end
		end
	end)
end)

Players.PlayerRemoving:Connect(function(plr)
	if plr:GetAttribute("IsAmyHammerTarget") then
		for _, amy in ipairs(Players:GetPlayers()) do
			if amy:GetAttribute("PlayerHammerName") == plr.Name then
				amy:SetAttribute("PlayerHammerName", nil)
				forceReEquip(amy)
			end
		end
	end
end)