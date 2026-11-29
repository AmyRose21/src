--!strict
-- @gameripper665

local module = {}

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Reference
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local exeList = workspace.game:FindFirstChild("exeList")
local listUI = exeList:FindFirstChild("gui")
local leaderboardHolders = listUI:FindFirstChild("holder")

-- Variables
local exePlayer: Model = script:FindFirstChild("exePlayer") :: Model
local normalPlayer: Model = script:FindFirstChild("player") :: Model
local designatedExePlayerName: string? = nil
local actingExePlayerName: string? = nil
local formerExeCycledPlayerName: string? = nil
local function _updateActingExe(): ()
	if not designatedExePlayerName then
		actingExePlayerName = nil
		return
	end

	local designatedPlayer = Players:FindFirstChild(designatedExePlayerName)
	local designatedPlayerCanPlay = designatedPlayer and designatedPlayer.Character and designatedPlayer.Character:HasTag("canPlay")

	if designatedPlayerCanPlay then
		actingExePlayerName = designatedExePlayerName
	else
		actingExePlayerName = nil
		local children = leaderboardHolders:GetChildren()
		local designatedFrameFound = false

		table.sort(children, function(a, b)
			if not a:IsA("Frame") or not b:IsA("Frame") then
				return false
			end
			return (a :: Frame).Position.Y.Scale < (b :: Frame).Position.Y.Scale
		end)

		for _, frameChild in ipairs(children) do
			if frameChild:IsA("Frame") then
				local frame = frameChild :: Frame
				if designatedFrameFound then
					local tempExePlayer = Players:FindFirstChild(frame.Name)
					if tempExePlayer and tempExePlayer.Character and tempExePlayer.Character:HasTag("canPlay") then
						actingExePlayerName = tempExePlayer.Name
						break
					end
				end

				if frame.Name == designatedExePlayerName then
					designatedFrameFound = true
				end
			end
		end
	end
end
local activePlayerCoroutines: {[string]: {thread: thread, frame: Frame}} = {}

-- Internal
local function _killPlayerAfkCoroutine(playerName: string): ()
	if activePlayerCoroutines[playerName] then
		activePlayerCoroutines[playerName] = nil
	end
end

local function _startPlayerAfkCoroutine(player: Player | any, frame: any): ()
	_killPlayerAfkCoroutine(player.Name)

	local afkCoroutineThread = coroutine.create(function()
		while activePlayerCoroutines[player.Name] and activePlayerCoroutines[player.Name].thread == coroutine.running() do
			if not player or not player.Parent or not frame or not frame.Parent then
				_killPlayerAfkCoroutine(player.Name)
				return
			end

			if player.Character then
				frame.afk.Visible = not player.Character:HasTag("canPlay")
			else
				frame.afk.Visible = true
			end
			task.wait(0.33)
		end
	end)

	activePlayerCoroutines[player.Name] = {thread = afkCoroutineThread, frame = frame}

	local success, err = coroutine.resume(afkCoroutineThread)
	if not success then
		_killPlayerAfkCoroutine(player.Name)
	end
end

local function _switchToCorrectFrameStyle(playerToStyle: Player, makeExe: boolean): ()
	local existingFrame = leaderboardHolders:FindFirstChild(playerToStyle.Name)
	if not existingFrame or not existingFrame:IsA("Frame") then
		return
	end

	local avatarImage = existingFrame.avatar.Image
	local usernameText = existingFrame.username.Text
	local afkVisibleState = existingFrame.afk.Visible
	local isNewAttribute = existingFrame:GetAttribute("IsNewInLayout")

	_killPlayerAfkCoroutine(playerToStyle.Name)
	existingFrame:Destroy()

	local newFrameTemplate = makeExe and exePlayer or normalPlayer
	local newFrame: any = newFrameTemplate:Clone()
	newFrame.Visible = true
	newFrame.Name = playerToStyle.Name
	newFrame.avatar.Image = avatarImage
	newFrame.username.Text = usernameText
	newFrame.afk.Visible = afkVisibleState

	if isNewAttribute ~= nil then
		newFrame:SetAttribute("IsNewInLayout", isNewAttribute)
	end

	newFrame.Parent = leaderboardHolders
	_startPlayerAfkCoroutine(playerToStyle, newFrame)
end

local function updateLayout(): ()
	local children = leaderboardHolders:GetChildren()
	local exeFrameInstance: Frame? = nil
	local otherFrameInstances: {Frame} = {}
	local cycledFrameInstance: Frame? = nil

	for _, child in ipairs(children) do
		if child:IsA("Frame") then
			local frame = child :: Frame
			if designatedExePlayerName and frame.Name == designatedExePlayerName then
				exeFrameInstance = frame
			elseif formerExeCycledPlayerName and frame.Name == formerExeCycledPlayerName then
				cycledFrameInstance = frame
			else
				table.insert(otherFrameInstances, frame)
			end
		end
	end

	table.sort(otherFrameInstances, function(a: Frame,b: Frame)
		local a_isNew = a:GetAttribute("IsNewInLayout") == true
		local b_isNew = b:GetAttribute("IsNewInLayout") == true

		if not a_isNew and b_isNew then
			return true
		end
		
		if a_isNew and not b_isNew then
			return false
		end

		local playerObjA = Players:FindFirstChild(a.Name)
		local playerObjB = Players:FindFirstChild(b.Name)
		local a_canPlay = playerObjA and playerObjA.Character and playerObjA.Character:HasTag("canPlay") or false
		local b_canPlay = playerObjB and playerObjB.Character and playerObjB.Character:HasTag("canPlay") or false

		if a_canPlay and not b_canPlay then
			return true 
		end
		
		if not a_canPlay and b_canPlay then 
			return false 
		end

		if not a_isNew then
			return a.Position.Y.Scale < b.Position.Y.Scale
		else
			if playerObjA and playerObjB then
				return playerObjA.UserId < playerObjB.UserId
			elseif playerObjA then
				return true
			elseif playerObjB then
				return false
			else
				return a.Name < b.Name
			end
		end
	end)

	local currentDisplayIndex = 0
	if exeFrameInstance then
		exeFrameInstance.Position = UDim2.new(0, 0, currentDisplayIndex * 0.1, 0)
		exeFrameInstance:SetAttribute("IsNewInLayout", nil)
		currentDisplayIndex += 1
	end

	for _, frame in ipairs(otherFrameInstances) do
		frame.Position = UDim2.new(0, 0, currentDisplayIndex * 0.1, 0)
		frame:SetAttribute("IsNewInLayout", nil)
		currentDisplayIndex += 1
	end

	if cycledFrameInstance then
		cycledFrameInstance.Position = UDim2.new(0, 0, currentDisplayIndex * 0.1, 0)
		cycledFrameInstance:SetAttribute("IsNewInLayout", nil)
		formerExeCycledPlayerName = nil
	end
end

function _updateActingExe(): ()
	if not designatedExePlayerName then
		actingExePlayerName = nil
		return
	end

	local designatedPlayer = Players:FindFirstChild(designatedExePlayerName)
	local designatedPlayerCanPlay = designatedPlayer and designatedPlayer.Character and designatedPlayer.Character:HasTag("canPlay")
	if designatedPlayerCanPlay then
		actingExePlayerName = designatedExePlayerName
	else
		actingExePlayerName = nil
		local children = leaderboardHolders:GetChildren()
		local designatedFrameFound = false
		table.sort(children, function(a, b)
			if not a:IsA("Frame") or not b:IsA("Frame") then
				return false 
			end
			
			return (a :: Frame).Position.Y.Scale < (b :: Frame).Position.Y.Scale
		end)

		for _, frameChild in ipairs(children) do
			if frameChild:IsA("Frame") then
				local frame = frameChild :: Frame
				if designatedFrameFound then
					local tempExePlayer = Players:FindFirstChild(frame.Name)
					if tempExePlayer and tempExePlayer.Character and tempExePlayer.Character:HasTag("canPlay") then
						actingExePlayerName = tempExePlayer.Name
						break
					end
				end
				
				if frame.Name == designatedExePlayerName then
					designatedFrameFound = true
				end
			end
		end
	end
end

function module.isExe(player: Player): boolean
	if not actingExePlayerName then
		return false
	end
	return actingExePlayerName == player.Name
end

function module.getDesignatedExePlayerName(): string?
	return designatedExePlayerName
end

function module.getActingExePlayerName(): string?
	return actingExePlayerName
end

function module.getDoubleTroubleTeammate(): Player?
	if not designatedExePlayerName then
		return nil
	end

	local children = leaderboardHolders:GetChildren()
	local sortedFrames: {Frame} = {}
	for _, child in ipairs(children) do
		if child:IsA("Frame") then
			table.insert(sortedFrames, child :: Frame)
		end
	end

	table.sort(sortedFrames, function(a: Frame, b: Frame)
		return a.Position.Y.Scale < b.Position.Y.Scale
	end)

	for i, frame in ipairs(sortedFrames) do -- PRAY that this works.
		if frame.Name == designatedExePlayerName then
			if i + 1 <= #sortedFrames then
				local nextFrame = sortedFrames[i + 1]
				local nextPlayer = Players:FindFirstChild(nextFrame.Name)
				return nextPlayer
			end
			break
		end
	end

	return nil
end

function module.addToList(player: Player): ()
	if leaderboardHolders:FindFirstChild(player.Name) then
		return
	end

	local isFirstPlayerEver = (#leaderboardHolders:GetChildren() == 0 and not designatedExePlayerName)
	if isFirstPlayerEver then
		designatedExePlayerName = player.Name
	end

	local shouldUseExeTemplate = (designatedExePlayerName == player.Name)
	local templateToClone = shouldUseExeTemplate and exePlayer or normalPlayer

	local cloneHolder: any = templateToClone:Clone()
	cloneHolder.Visible = true
	cloneHolder.Name = player.Name
	cloneHolder.avatar.Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. player.UserId .. "&width=420&height=420&format=png"
	cloneHolder.afk.Visible = false
	cloneHolder.username.Text = player.Name

	if not isFirstPlayerEver and not shouldUseExeTemplate then
		cloneHolder:SetAttribute("IsNewInLayout", true)
	end

	cloneHolder.Parent = leaderboardHolders

	_startPlayerAfkCoroutine(player, cloneHolder)
	updateLayout()
	_updateActingExe()
end

function module.removeFromList(player: Player): ()
	local frameToRemove = leaderboardHolders:FindFirstChild(player.Name)
	if not frameToRemove then
		return
	end

	local wasDesignatedExe = (designatedExePlayerName == player.Name)
	_killPlayerAfkCoroutine(player.Name)
	frameToRemove:Destroy()

	if wasDesignatedExe then
		designatedExePlayerName = nil
		local currentChildren = leaderboardHolders:GetChildren()
		if #currentChildren > 0 then
			table.sort(currentChildren, function(a,b)
				if not a:IsA("Frame") or not b:IsA("Frame") then return false end
				local frameA = a :: Frame local playerA_obj = Players:FindFirstChild(frameA.Name)
				local playerA_canPlay = playerA_obj and playerA_obj.Character and playerA_obj.Character:HasTag("canPlay") or false
				local frameB = b :: Frame local playerB_obj = Players:FindFirstChild(frameB.Name)
				local playerB_canPlay = playerB_obj and playerB_obj.Character and playerB_obj.Character:HasTag("canPlay") or false

				if playerA_canPlay and not playerB_canPlay then
					return true
				end
				
				if not playerA_canPlay and playerB_canPlay then
					return false 
				end
				return frameA.Position.Y.Scale < frameB.Position.Y.Scale
			end)

			local newExeCandidateFrame = currentChildren[1]
			if newExeCandidateFrame and newExeCandidateFrame:IsA("Frame") then
				local newExePlayer = Players:FindFirstChild(newExeCandidateFrame.Name)
				if newExePlayer then
					designatedExePlayerName = newExePlayer.Name
					_switchToCorrectFrameStyle(newExePlayer, true)
				end
			end
		end
	end

	updateLayout()
	_updateActingExe()
end

function module.Shuffle()
	if not designatedExePlayerName then
		return 
	end
	--
	local PlayerList = {}
	--
	for Index, Value: Player in Players:GetChildren() do 
		if Value.Character and Value.Character:HasTag('canPlay') then
			table.insert(PlayerList, Value);
		end
	end
	--
	local Shuffle = {}
	--
	for Index = 1, #PlayerList do 
		Shuffle[Index] = PlayerList[Index]
	end
	--
	for Index = #PlayerList, 2, -1 do
		local RandomLol = math.random(Index)
		Shuffle[Index], Shuffle[RandomLol] = Shuffle[RandomLol], Shuffle[Index]
	end
	--
	local currentExePlayer = Players:FindFirstChild(designatedExePlayerName)
	_switchToCorrectFrameStyle(currentExePlayer, false);
	--
	formerExeCycledPlayerName = currentExePlayer.Name
	--
	if Shuffle[1] then
		if Shuffle[1].Name == currentExePlayer.Name and Shuffle[2] then -- // So it isn't the same player.
			designatedExePlayerName = Shuffle[2].Name
			--
			_switchToCorrectFrameStyle(Shuffle[2], true);
		else
			designatedExePlayerName = Shuffle[1].Name
			--
			_switchToCorrectFrameStyle(Shuffle[1], true);
		end
	end
	--
	updateLayout();
	_updateActingExe();
end

function module.passExeAndCycle(): ()
	if not designatedExePlayerName then
		return 
	end

	local currentExePlayer = Players:FindFirstChild(designatedExePlayerName)
	if not currentExePlayer then
		designatedExePlayerName = nil
		updateLayout()
		
		local childrenAfterLayout = leaderboardHolders:GetChildren()
		if #childrenAfterLayout > 0 and childrenAfterLayout[1]:IsA("Frame") then
			local topPlayer = Players:FindFirstChild(childrenAfterLayout[1].Name)
			if topPlayer then
				designatedExePlayerName = topPlayer.Name
				_switchToCorrectFrameStyle(topPlayer, true)
			end
		end
		
		_updateActingExe()
		return
	end

	if #leaderboardHolders:GetChildren() <= 1 then
		_updateActingExe()
		return
	end

	local oldExePlayerName = currentExePlayer.Name
	local potentialSuccessors: {Frame} = {}
	for _, child in ipairs(leaderboardHolders:GetChildren()) do
		if child:IsA("Frame") and child.Name ~= oldExePlayerName then
			table.insert(potentialSuccessors, child :: Frame)
		end
	end

	local newDesignatedSuccessorFrame: Frame? = nil

	for _, frame in ipairs(potentialSuccessors) do
		local player = Players:FindFirstChild(frame.Name)
		if player and player.Character and player.Character:HasTag("canPlay") then
			newDesignatedSuccessorFrame = frame
			break
		end
	end

	if not newDesignatedSuccessorFrame and #potentialSuccessors > 0 then
		newDesignatedSuccessorFrame = potentialSuccessors[1]
	end

	_switchToCorrectFrameStyle(currentExePlayer, false)
	formerExeCycledPlayerName = oldExePlayerName

	if newDesignatedSuccessorFrame then
		local successorPlayer = Players:FindFirstChild(newDesignatedSuccessorFrame.Name)
		if successorPlayer then
			designatedExePlayerName = successorPlayer.Name
			_switchToCorrectFrameStyle(successorPlayer, true)
		else
			newDesignatedSuccessorFrame:Destroy()
			designatedExePlayerName = nil
		end
	else
		designatedExePlayerName = nil
	end

	updateLayout() 

	if not designatedExePlayerName and #leaderboardHolders:GetChildren() > 0 then
		local postLayoutChildren = leaderboardHolders:GetChildren()
		if postLayoutChildren[1] and postLayoutChildren[1]:IsA("Frame") and postLayoutChildren[1].Name ~= formerExeCycledPlayerName then
			local topCandidate = Players:FindFirstChild(postLayoutChildren[1].Name)
			if topCandidate then
				designatedExePlayerName = topCandidate.Name
				_switchToCorrectFrameStyle(topCandidate, true)
			end
		elseif #postLayoutChildren > 1 and postLayoutChildren[1].Name == formerExeCycledPlayerName and postLayoutChildren[2]:IsA("Frame") then
			local secondCandidate = Players:FindFirstChild(postLayoutChildren[2].Name)
			if secondCandidate then
				designatedExePlayerName = secondCandidate.Name
				_switchToCorrectFrameStyle(secondCandidate, true)
			end
		end
	end
	
	_updateActingExe()
end


task.spawn(function()
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(function()
			module.addToList(player)
		end)
	end

	Players.PlayerAdded:Connect(function(player: Player): ()
		module.addToList(player)
	end)

	Players.PlayerRemoving:Connect(function(player: Player): ()
		_killPlayerAfkCoroutine(player.Name)
		module.removeFromList(player)
	end)

	local lastKnownCanPlayStatusForDesignatedExe: boolean? = nil
	while true do
		task.wait(1)
		if designatedExePlayerName then
			local p = Players:FindFirstChild(designatedExePlayerName)
			local currentCanPlay = p and p.Character and p.Character:HasTag("canPlay")
			if currentCanPlay ~= lastKnownCanPlayStatusForDesignatedExe then
				_updateActingExe()
				lastKnownCanPlayStatusForDesignatedExe = currentCanPlay
			end
		else
			if lastKnownCanPlayStatusForDesignatedExe ~= nil or actingExePlayerName ~=nil then
				_updateActingExe()
				lastKnownCanPlayStatusForDesignatedExe = nil
			end
			
			if not designatedExePlayerName and #leaderboardHolders:GetChildren() > 0 then
				local children = leaderboardHolders:GetChildren()
				if children[1] and children[1]:IsA("Frame") then
					local topPlayer = Players:FindFirstChild(children[1].Name)
					if topPlayer then
						designatedExePlayerName = topPlayer.Name
						_switchToCorrectFrameStyle(topPlayer, true)
						_updateActingExe()
					end
				end
			end
		end
	end
end)

return module