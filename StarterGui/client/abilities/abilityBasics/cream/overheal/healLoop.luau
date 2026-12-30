--[[
    CREAM THE RABBIT · OVERHEAL · HEAL LOOP  (client side)

    Wired by cream/overheal/init.luau. A RunService.Stepped loop scans for a heal target
    while Cream is alive, not stunned, not grabbed, has no target yet, the overheal slot
    is enabled and the server's overheal cooldown value is absent: the closest on-screen
    ally within 50 studs (same team or no team, missing health or below the preventive
    shield cap) gets a clone of localStorage.healTag. While the target is locked, a second
    Stepped loop re-checks it every 0.1 s while the slot is idle and calls stopHealing
    (removes the tag and the connections) when the target is off screen or too far away,
    when the overheal cooldown value appears, when a closer wounded ally exists, when
    Cream is stunned / grabbed / disabled / removed from "alive", or when the target leaves
    "alive". When Cream dies every healTag on "alive" players is destroyed.

    setHealLoop(...) arguments (from the call in cream/overheal/init.luau):
      currentCamera        Camera             Workspace.CurrentCamera (WorldToScreenPoint)
      character            Model              the local player's character
      humanoid             Humanoid           character.Humanoid (Died)
      humanoidRootPart     Part               character.HumanoidRootPart (distances)
      collectionService    CollectionService  ("alive" / "stunned" tags and signals)
      runService           RunService         (Stepped)
      displayFolder        Folder             displayPlayers.<player> (its "grabbed" child drops the lock)
      displayPlayers       Folder             ReplicatedStorage.displayPlayers (per-player health values)
      cooldowns            Folder             displayPlayers.<player>.cooldowns ("creamOverhealCooldown" gates the search)
      localStorage         Folder             PlayerGui.localStorage (healTag is cloned from here)
      overhealSlot         GuiObject         the PC overheal slot, slots.overheal[1] ("enabled" / "active" attributes)
      shortcuts            module             abilities/shortcuts (disconnectStuff)

    Spanish comments of the decompiled file were translated to English.
]]
local healLoop = {}

function healLoop.setHealLoop(currentCamera, character, humanoid, humanoidRootPart, collectionService, runService, displayFolder, displayPlayers, cooldowns, localStorage, overhealSlot, shortcuts)
	local currentTarget = nil
	local scanning = false
	local scanConnection = nil
	local _diedConnection = nil

	function healLoop.requestClosestTarget()
		return currentTarget
	end

	scanConnection = runService.Stepped:Connect(function()
		if scanning == false
			and collectionService:HasTag(character, "alive")
			and cooldowns:FindFirstChild("creamOverhealCooldown") == nil
			and displayFolder:FindFirstChild("grabbed") == nil
			and currentTarget == nil
			and overhealSlot:GetAttribute("enabled") == true
			and not collectionService:HasTag(character, "stunned") then
			scanning = true
			local nearestDistance = 50
			local ownTeam = collectionService:HasTag(character, "team1") and "team1"
				or collectionService:HasTag(character, "team2") and "team2" or nil
			for _, otherCharacter in pairs(collectionService:GetTagged("alive")) do
				if otherCharacter ~= character
					and otherCharacter:FindFirstChild("HumanoidRootPart")
					and displayPlayers:FindFirstChild(otherCharacter.Name) then
					local otherHealth = displayPlayers[otherCharacter.Name].health
					local otherRootPart = otherCharacter.HumanoidRootPart
					local _, onScreen = currentCamera:WorldToScreenPoint(otherRootPart.Position)
					local otherTeam = collectionService:HasTag(otherCharacter, "team1") and "team1"
						or collectionService:HasTag(otherCharacter, "team2") and "team2" or nil
					local distance = (humanoidRootPart.Position - otherRootPart.Position).Magnitude
					local currentTemp = otherHealth:GetAttribute("temporalHealth") or 0
					local needsShield = currentTemp < 50 -- preventive shield cap
					local needsHealth = otherHealth.Value < otherHealth:GetAttribute("maxHealth")

					if onScreen == true and distance < nearestDistance
						and (ownTeam == otherTeam or otherTeam == nil)
						and (needsHealth or needsShield) then
						if otherCharacter ~= currentTarget then
							currentTarget = otherCharacter
						end
						nearestDistance = (humanoidRootPart.Position - otherRootPart.Position).Magnitude
					end
				end
			end
			if currentTarget ~= nil then
				if currentTarget:FindFirstChild("healTag") == nil then
					localStorage.healTag:Clone().Parent = currentTarget
				end
				local targetRootPart = currentTarget.HumanoidRootPart
				-- the per-player display folder of the target (indexed, never read)
				local _targetDisplayFolder = displayPlayers[currentTarget.Name]
				local outerLockBusy = false
				local outerTargetDistance = nearestDistance
				local outerStunnedConnection = nil
				local outerGrabbedConnection = nil
				local outerEnabledConnection = nil
				local outerAliveRemovedConnection = nil
				local outerCheckConnection = nil
				do
					-- scope copies made by the decompiler: everything below works on these copies,
					-- the outer variables above are never read again
					local lockBusy, targetDistance, stunnedConnection, grabbedConnection, enabledConnection, aliveRemovedConnection, checkConnection
						= outerLockBusy, outerTargetDistance, outerStunnedConnection, outerGrabbedConnection,
							outerEnabledConnection, outerAliveRemovedConnection, outerCheckConnection
					local function stopHealing()
						shortcuts.disconnectStuff({
							stunnedConnection,
							grabbedConnection,
							enabledConnection,
							checkConnection,
							aliveRemovedConnection
						})
						if currentTarget:FindFirstChild("healTag") then
							currentTarget.healTag:Destroy()
						end
						currentTarget = nil
					end
					stunnedConnection = collectionService:GetInstanceAddedSignal("stunned"):Connect(function(addedInstance)
						if addedInstance == character then
							stopHealing()
							stopHealing = nil
						end
					end)
					grabbedConnection = displayFolder.ChildAdded:Connect(function(child)
						if child.Name == "grabbed" then
							stopHealing()
							stopHealing = nil
						end
					end)
					enabledConnection = overhealSlot:GetAttributeChangedSignal("enabled"):Connect(function()
						if overhealSlot:GetAttribute("enabled") == false then
							stopHealing()
							stopHealing = nil
						end
					end)
					aliveRemovedConnection = collectionService:GetInstanceRemovedSignal("alive"):Connect(function(removedInstance)
						if removedInstance == currentTarget or removedInstance == character then
							stopHealing()
							stopHealing = nil
						end
					end)
					checkConnection = runService.Stepped:Connect(function()
						if lockBusy == false and overhealSlot:GetAttribute("active") == false then
							lockBusy = true
							targetDistance = (humanoidRootPart.Position - targetRootPart.Position).Magnitude
							local _, targetOnScreen = currentCamera:WorldToScreenPoint(targetRootPart.Position)
							if targetDistance > 50 or targetOnScreen == false or cooldowns:FindFirstChild("creamOverhealCooldown") then
								stopHealing()
								stopHealing = nil
							else
								local currentOwnTeam = collectionService:HasTag(character, "team1") and "team1"
									or collectionService:HasTag(character, "team2") and "team2" or nil
								for _, closerCharacter in pairs(collectionService:GetTagged("alive")) do
									if closerCharacter ~= character and closerCharacter ~= currentTarget
										and closerCharacter:FindFirstChild("HumanoidRootPart")
										and displayPlayers:FindFirstChild(closerCharacter.Name) then
										local closerHealth = displayPlayers[closerCharacter.Name].health
										local closerRootPart = closerCharacter.HumanoidRootPart
										local _, closerOnScreen = currentCamera:WorldToScreenPoint(closerRootPart.Position)
										local closerTeam = collectionService:HasTag(closerCharacter, "team1") and "team1"
											or collectionService:HasTag(closerCharacter, "team2") and "team2" or nil
										local closerDistance = (humanoidRootPart.Position - closerRootPart.Position).Magnitude
										if closerOnScreen == true and closerDistance < targetDistance
											and (currentOwnTeam == closerTeam or closerTeam == nil)
											and closerHealth.Value <= closerHealth:GetAttribute("maxHealth") - 15
											and stopHealing ~= nil then
											stopHealing()
											stopHealing = nil
										end
									end
								end
							end
							task.wait(0.1)
							lockBusy = false
						end
					end)
				end
			end
			task.wait(0.2)
			scanning = false
		end
	end)
	_diedConnection = humanoid.Died:Connect(function()
		shortcuts.disconnectStuff({
			scanConnection
		})
		for _, aliveCharacter in pairs(collectionService:GetTagged("alive")) do
			if aliveCharacter:FindFirstChild("healTag") then
				aliveCharacter.healTag:Destroy()
			end
		end
	end)
end

return healLoop
