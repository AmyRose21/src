local revivesModule = {}
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local remotesFolder = ReplicatedStorage:WaitForChild("remotes")
local actionsRemote = remotesFolder:WaitForChild("actions")
local gamemodeValue = settingsDisplay:WaitForChild("gamemode")
local guiModule = require(serverGameFolder:FindFirstChild("gui"))
local replication = require(serverGameFolder:FindFirstChild("replication"))
local playerEligibility = {}
local R6_STANDARD_PART_NAMES = {
	["Head"] = true,
	["Torso"] = true,
	["Left Arm"] = true,
	["Right Arm"] = true,
	["Left Leg"] = true,
	["Right Leg"] = true,
	["HumanoidRootPart"] = true
}

local function ungrabPlayer(targetPlayer: Player, targetCharacter: Model)
	local targetDisplay = displayPlayers:FindFirstChild(targetPlayer.Name)
	if not targetDisplay or not targetDisplay:FindFirstChild("grabbed") then
		return
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local grabberDisplay = displayPlayers:FindFirstChild(player.Name)
		local grabberChar = player.Character
		if grabberDisplay and grabberDisplay:FindFirstChild("grabbing") and grabberChar then
			local torso = grabberChar:FindFirstChild("torso")
			if torso then
				local grabMotor = torso:FindFirstChild("grabPart")
				if not grabMotor then
					grabMotor = torso:FindFirstChild("eggmanGrabPart")
				end
				if grabMotor then
					local motor = grabMotor:FindFirstChild(targetPlayer.Name)
					if motor then
						player:RemoveTag("grabbing")
						targetPlayer:RemoveTag("grabbed")
						local grabbingValue = grabberDisplay:FindFirstChild("grabbing")
						local grabbedValue = targetDisplay:FindFirstChild("grabbed")
						if grabbingValue then
							grabbingValue:Destroy()
						end
						if grabbedValue then
							grabbedValue:Destroy()
						end
						if motor then
							motor:Destroy()
						end
						for name: any, _ in R6_STANDARD_PART_NAMES do
							local standartPart: any = targetCharacter:FindFirstChild(name)
							if standartPart then
								standartPart.Massless = false
							end
						end
						local targetHumanoid: any = targetCharacter:FindFirstChild("Humanoid")
						if targetHumanoid then
							targetHumanoid.PlatformStand = false
						end
						break
					end
				end
			end
		end
	end
end

function revivesModule.isEligibleForRevive(targetPlayer: Player): boolean
	local playerDisplay = displayPlayers:FindFirstChild(targetPlayer.Name)
	if not playerDisplay then
		return false
	end
	local character = targetPlayer.Character
	if not character then
		return false
	end
	if character:HasTag("dead") then
		return false
	end
	-- [THE KIT · S74] pasiva FRAGILE (juego de origen): "no puede ser derribado,
	-- muere al instante". Sin elegibilidad para revive, downed.server lo manda
	-- directo a handlePlayerDeath (como a los EXE).
	if character:HasTag("thekit") then
		return false
	end
	if playerEligibility[targetPlayer] and playerEligibility[targetPlayer] == true then
		return true
	end
	return false
end

function revivesModule.attemptRevive(reviverPlayer: Player, targetCharacterModel: Model): (boolean, string?)
	local targetPlayer = Players:GetPlayerFromCharacter(targetCharacterModel)
	if not targetPlayer then
		return false, "Target character not found."
	end
	if not revivesModule.isEligibleForRevive(targetPlayer) then
		return false, targetPlayer.Name .. " is not eligible for revive (already used or dead)."
	end
	local targetPlayerDisplay = displayPlayers:FindFirstChild(targetPlayer.Name)
	if not targetPlayerDisplay then
		return false, "Target display data not found."
	end
	local reviverCharacter = reviverPlayer.Character
	if not reviverCharacter or reviverCharacter:HasTag("exe") then
		return false, "Reviver cannot perform this action."
	end
	if gamemodeValue.Value == "teamVsTeam" then
		local reviverHasTeam1 = reviverCharacter:HasTag("team1")
		local reviverHasTeam2 = reviverCharacter:HasTag("team2")
		local targetHasTeam1 = targetCharacterModel:HasTag("team1")
		local targetHasTeam2 = targetCharacterModel:HasTag("team2")
		if (reviverHasTeam1 and not targetHasTeam1) or (reviverHasTeam2 and not targetHasTeam2) then
			return false, "Cannot revive players from different teams."
		end
	end
	local targetHealthValue = targetPlayerDisplay:FindFirstChild("health")
	local targetBloodValue = targetPlayerDisplay:FindFirstChild("blood")
	local targetHumanoid = targetCharacterModel:FindFirstChildOfClass("Humanoid")
	if not targetHealthValue or not targetBloodValue or not targetHumanoid then
		return false
	end
	if targetPlayerDisplay:GetAttribute("isDowned") ~= true then
		return false, targetPlayer.Name .. " is not downed."
	end
	ungrabPlayer(targetPlayer, targetCharacterModel)
	if targetPlayerDisplay:GetAttribute("isDowned") then
		targetPlayerDisplay:SetAttribute("isDowned", false)
	end
	if targetPlayerDisplay:GetAttribute("isDead") then
		targetPlayerDisplay:SetAttribute("isDead", false)
	end
	if targetCharacterModel:HasTag("downed") then
		targetCharacterModel:RemoveTag("downed")
	end
	if targetCharacterModel:HasTag("dead") then
		targetCharacterModel:RemoveTag("dead")
	end
	if not targetCharacterModel:HasTag("alive") then
		targetCharacterModel:AddTag("alive")
	end
	local healthToSet
	if targetBloodValue.Value <= 300 then
		healthToSet = 35
	elseif targetBloodValue.Value <= 200 then
		healthToSet = 25
	else
		healthToSet = 10
	end
	task.spawn(function()
		if not targetCharacterModel:HasTag("recentlyRevived") then
			targetCharacterModel:AddTag("recentlyRevived")
		end
		if not targetCharacterModel:HasTag("revivedBoost") then
			targetCharacterModel:AddTag("revivedBoost")
		end
		targetCharacterModel:AddTag("iframes")
		targetCharacterModel:AddTag("invincibility")
		guiModule.changePlayerStats(targetPlayer, {
			walkingSpeed = 24, 
			runningSpeed = 45  
		})
		task.wait(4)
		if targetCharacterModel and targetCharacterModel.Parent then
			if targetCharacterModel:HasTag("recentlyRevived") then
				targetCharacterModel:RemoveTag("recentlyRevived")
			end
			if targetCharacterModel:HasTag("revivedBoost") then
				targetCharacterModel:RemoveTag("revivedBoost")
			end
			if targetCharacterModel:HasTag("iframes") then
				targetCharacterModel:RemoveTag("iframes")
			end
			if targetCharacterModel:HasTag("invincibility") then
				targetCharacterModel:RemoveTag("invincibility")
			end
			guiModule.changePlayerStats(targetPlayer, {
				walkingSpeed = 16,
				runningSpeed = 30
			})
		end
	end)
	targetHealthValue.Value = healthToSet or 35
	targetBloodValue.Value = 0
	targetHealthValue:SetAttribute('temporalHealth', 0);
	if not targetCharacterModel:HasTag("injured") then
		targetCharacterModel:AddTag("injured")
	end
	local PlayerStats = displayPlayers:FindFirstChild(reviverPlayer.Name);
	if PlayerStats then 
		local StatsLol = PlayerStats:FindFirstChild('stats');
		if StatsLol then
			local reviveValue = StatsLol:FindFirstChild('revives')
			if reviveValue then
				reviveValue.Value += 1
			end
		end
	end
	coroutine.wrap(function()
		if targetCharacterModel:HasTag('slashBleedout') or targetCharacterModel:HasTag('bleeding') then
			local slashBleedoutValue = targetPlayerDisplay:FindFirstChild("slashBleedout")
			if slashBleedoutValue then
				slashBleedoutValue:Destroy()
			end
			targetCharacterModel:RemoveTag("slashing")
			targetCharacterModel:RemoveTag("slashBleedout")
			targetCharacterModel:RemoveTag("canHit")
		end
	end)()
	coroutine.wrap(function()
		local reviverGui = reviverPlayer.PlayerGui
		if reviverGui then
			local statsConfig = reviverGui:FindFirstChild("stats")
			if statsConfig then
				local walkSpeedCurrent = statsConfig:GetAttribute("walkingSpeed")
				local runSpeedCurrent = statsConfig:GetAttribute("runningSpeed")
				guiModule.changePlayerStats(reviverPlayer, {
					walkingSpeed = walkSpeedCurrent + 4
				})
				guiModule.changePlayerStats(reviverPlayer, {
					runningSpeed = runSpeedCurrent + 8
				})
				task.wait(1.5)
				guiModule.changePlayerStats(reviverPlayer, {
					walkingSpeed = walkSpeedCurrent
				})
				guiModule.changePlayerStats(reviverPlayer, {
					runningSpeed = runSpeedCurrent
				})
			end
		end
	end)()
	playerEligibility[targetPlayer] = false
	return true, nil
end

function revivesModule.resetAllEligibilities()
	for p, _ in pairs(playerEligibility) do
		if Players:GetPlayerByUserId(p.UserId) then
			playerEligibility[p] = true
		else
			playerEligibility[p] = nil
		end
	end
	for _, currentPlayer in ipairs(Players:GetPlayers()) do
		if playerEligibility[currentPlayer] == nil then
			playerEligibility[currentPlayer] = true
		end
	end
end

function revivesModule.resetEligibilityForPlayer(player: Player)
	if playerEligibility[player] ~= nil or Players:GetPlayerByUserId(player.UserId) then
		playerEligibility[player] = true
	end
end

Players.PlayerAdded:Connect(function(player: Player)
	playerEligibility[player] = true
end)

Players.PlayerRemoving:Connect(function(player: Player)
	playerEligibility[player] = nil
end)

CollectionService:GetInstanceAddedSignal("downed"):Connect(function(character)
	if ReplicatedStorage:GetAttribute("LMSActive") == true then
		local player = Players:GetPlayerFromCharacter(character)
		if player and not character:HasTag("exe") then
			local targetDisplay = displayPlayers:FindFirstChild(player.Name)
			if targetDisplay then
				local hp = targetDisplay:FindFirstChild("health")
				local blood = targetDisplay:FindFirstChild("blood")
				if hp then hp.Value = 0 end
				if blood then blood.Value = 0 end
			end
			character:RemoveTag("downed")
			if not character:HasTag("dead") then
				character:AddTag("dead")
			end
		end
	end
end)

return revivesModule