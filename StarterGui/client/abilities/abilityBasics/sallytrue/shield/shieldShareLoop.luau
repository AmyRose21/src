--[[
    SALLY (TRUE) · SHIELD SHARE LOOP  (client side)

    Variant of sally/shield/shieldShareLoop kept in the sallytrue folder (the
    code is the same). Every RunService.Stepped, while the character is alive,
    not stunned, not on the share cooldown and nothing is being grabbed, it looks
    for the closest alive, on-screen, same-team survivor within 80 studs that has
    no "shieldHealth"; the first one found is tagged with a clone of
    localStorage.shieldTag and becomes requestClosestTarget()'s result. While a
    target is held, six connections watch for reasons to drop it (a grab, the
    character being stunned, the slot being disabled, the target getting a shield,
    an "alive" tag removal, or a closer candidate appearing). When the character
    dies every remaining shield tag is removed.

    The decompiled original declares the share state twice: once as plain locals
    and once as block-local copies that the handlers actually use. That structure
    is kept.

    setShieldShareLoop(...) arguments (from the real call site in sallytrue/shield/init.luau):
      currentCamera        Camera        workspace.CurrentCamera (WorldToScreenPoint)
      character            Model         the local player's character
      humanoid             Humanoid      (Died)
      humanoidRootPart     Part          character.HumanoidRootPart (distance origin)
      collectionService    CollectionService (tags alive / downed / stunned / team1 / team2)
      runService           RunService    (Stepped)
      displayFolder        Folder        displayPlayers.<player> (ChildAdded "grabbed")
      displayPlayers       Folder        ReplicatedStorage.displayPlayers (per-player folders)
      cooldowns            Folder        displayPlayers.<player>.cooldowns ("sallyShieldShareCooldown")
      localStorage         Folder        PlayerGui.localStorage (its "shieldTag" child is cloned onto the target)
      shieldSlot           Instance      slots.shield[1], the PC shield slot ("enabled" attribute)
      shortcuts            module        abilities/shortcuts (disconnectStuff)
]]
local shieldShareLoop = {}

function shieldShareLoop.setShieldShareLoop(currentCamera, character, humanoid, humanoidRootPart, collectionService, runService, displayFolder, displayPlayers, cooldowns, localStorage, shieldSlot, shortcuts)
	local closestTarget = nil
	local scanning = false
	local steppedConnection = nil
	local diedConnection = nil

	function shieldShareLoop.requestClosestTarget()
		return closestTarget
	end

	steppedConnection = runService.Stepped:Connect(function()
		if scanning == false
			and collectionService:HasTag(character, "alive")
			and cooldowns:FindFirstChild("sallyShieldShareCooldown") == nil
			and displayFolder:FindFirstChild("grabbed") == nil
			and closestTarget == nil
			and shieldSlot:GetAttribute("enabled") == true
			and not collectionService:HasTag(character, "stunned") then
			scanning = true
			local maxDistance = 80
			local ownTeam = collectionService:HasTag(character, "team1") and "team1"
				or collectionService:HasTag(character, "team2") and "team2"
				or nil
			for _, candidate in pairs(collectionService:GetTagged("alive")) do
				if candidate ~= character
					and candidate:FindFirstChild("HumanoidRootPart")
					and displayPlayers:FindFirstChild(candidate.Name) then
					local candidateDisplayFolder = displayPlayers[candidate.Name]
					local candidateRootPart = candidate.HumanoidRootPart
					local _, candidateOnScreen = currentCamera:WorldToScreenPoint(candidateRootPart.Position)
					local candidateTeam = collectionService:HasTag(candidate, "team1") and "team1"
						or collectionService:HasTag(candidate, "team2") and "team2"
						or nil
					local candidateDistance = (humanoidRootPart.Position - candidateRootPart.Position).Magnitude
					if candidateOnScreen == true
						and candidateDistance < maxDistance
						and collectionService:HasTag(candidate, "alive")
						and (ownTeam == candidateTeam or candidateTeam == nil)
						and candidateDisplayFolder:FindFirstChild("shieldHealth") == nil then
						if candidate ~= closestTarget then
							closestTarget = candidate
						end
						maxDistance = (humanoidRootPart.Position - candidateRootPart.Position).Magnitude
					end
				end
			end
			if closestTarget ~= nil then
				if closestTarget:FindFirstChild("shieldTag") == nil then
					localStorage.shieldTag:Clone().Parent = closestTarget
				end
				local targetRootPart = closestTarget.HumanoidRootPart
				local targetDisplayFolder = displayPlayers[closestTarget.Name]
				-- initial values of the share state; the block below copies them into the locals the handlers use
				local initialShieldActive = false
				local initialRechecking = false
				local initialTargetDistance = maxDistance
				local initialGrabbedConnection = nil
				local initialStunnedConnection = nil
				local initialEnabledConnection = nil
				local initialShieldHealthConnection = nil
				local initialAliveRemovedConnection = nil
				local initialRecheckConnection = nil
				do
					-- block-local copies of the state above (as in the original): every handler below uses these
					local shieldActive, rechecking, targetDistance, grabbedConnection, stunnedConnection, enabledConnection, shieldHealthConnection, aliveRemovedConnection, recheckConnection =
						initialShieldActive, initialRechecking, initialTargetDistance, initialGrabbedConnection, initialStunnedConnection, initialEnabledConnection, initialShieldHealthConnection, initialAliveRemovedConnection, initialRecheckConnection
					local function stopSharing()
						shortcuts.disconnectStuff({
							grabbedConnection,
							stunnedConnection,
							enabledConnection,
							recheckConnection,
							aliveRemovedConnection,
							shieldHealthConnection
						})
						if closestTarget:FindFirstChild("shieldTag") then
							closestTarget.shieldTag:Destroy()
						end
						closestTarget = nil
					end
					grabbedConnection = displayFolder.ChildAdded:Connect(function(child)
						if child.Name == "grabbed" and shieldActive == false then
							stopSharing()
							stopSharing = nil
						end
					end)
					stunnedConnection = collectionService:GetInstanceAddedSignal("stunned"):Connect(function(instance)
						if instance == character and shieldActive == false then
							stopSharing()
							stopSharing = nil
						end
					end)
					enabledConnection = shieldSlot:GetAttributeChangedSignal("enabled"):Connect(function()
						if shieldSlot:GetAttribute("enabled") == false and shieldActive == false then
							stopSharing()
							stopSharing = nil
						end
					end)
					shieldHealthConnection = targetDisplayFolder.ChildAdded:Connect(function(child)
						if child.Name == "shieldHealth" then
							shieldActive = true
							local initialDestroyingConnection = nil
							do
								-- block-local copy (as in the original) of the connection the handler disconnects
								local destroyingConnection = initialDestroyingConnection
								destroyingConnection = child.Destroying:Connect(function()
									shortcuts.disconnectStuff({
										destroyingConnection
									})
									shieldActive = false
									if stopSharing ~= nil then
										stopSharing()
										stopSharing = nil
									end
								end)
							end
						end
					end)
					aliveRemovedConnection = collectionService:GetInstanceRemovedSignal("alive"):Connect(function(instance)
						if (instance == closestTarget or instance == character)
							and (instance == character and shieldActive == false or instance == closestTarget) then
							stopSharing()
							stopSharing = nil
						end
					end)
					recheckConnection = runService.Stepped:Connect(function()
						if rechecking == false and shieldActive == false then
							rechecking = true
							targetDistance = (humanoidRootPart.Position - targetRootPart.Position).Magnitude
							local _, targetOnScreen = currentCamera:WorldToScreenPoint(targetRootPart.Position)
							if targetDistance > 80 or targetOnScreen == false or cooldowns:FindFirstChild("sallyShieldShareCooldown") then
								stopSharing()
								stopSharing = nil
							else
								for _, otherAlive in pairs(collectionService:GetTagged("alive")) do
									if otherAlive ~= character
										and otherAlive ~= closestTarget
										and otherAlive:FindFirstChild("HumanoidRootPart") then
										local otherDisplayFolder = displayPlayers[otherAlive.Name]
										local otherRootPart = otherAlive.HumanoidRootPart
										local _, otherOnScreen = currentCamera:WorldToScreenPoint(otherRootPart.Position)
										local otherTeam = collectionService:HasTag(otherAlive, "team1") and "team1"
											or collectionService:HasTag(otherAlive, "team2") and "team2"
											or nil
										local otherDistance = (humanoidRootPart.Position - otherRootPart.Position).Magnitude
										if otherOnScreen == true
											and otherDistance < targetDistance
											and (ownTeam == otherTeam or otherTeam == nil)
											and otherDisplayFolder:FindFirstChild("shieldHealth") == nil
											and stopSharing ~= nil then
											stopSharing()
											stopSharing = nil
										end
									end
								end
							end
							task.wait(0.1)
							rechecking = false
						end
					end)
				end
			end
			task.wait(0.1)
			scanning = false
		end
	end)

	-- the connection is only stored (never read); the statement stays for its side effect
	diedConnection = humanoid.Died:Connect(function()
		shortcuts.disconnectStuff({
			steppedConnection
		})
		for _, alivePlayer in pairs(collectionService:GetTagged("alive")) do
			if alivePlayer:FindFirstChild("shieldTag") then
				alivePlayer.shieldTag:Destroy()
			end
		end
	end)
end

return shieldShareLoop
