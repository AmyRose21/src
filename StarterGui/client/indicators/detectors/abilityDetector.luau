--[[
    ABILITY DETECTOR  (client side)

    Paints every "alive" character according to the status effects it carries and
    cleans up when they end or the character dies:
      * a "shieldTag" / "healTag" child        shield colour (water / fire / default) or healing green
      * the "healing" tag while the LOCAL character is "beingHealed"
                                               green outline, a clone of localStorage.creamTag
                                               and a radar arrow (everybody but the local player)
    It also answers the colour the other detectors use for speed-radius boosted players
    (requestSpeedRadiusBoostColor, read by hitIndicator) and lets the shield kits switch
    the shield colour (updateCurrentShieldType / getShieldColor, called from
    abilities/abilityBasics/sally/switchShields.luau and sallytrue/switchShields.luau).

    setAbilityDetector(...) arguments (from the call in indicators/init.luau):
      shortcuts          module       indicators/shortcuts
      collectionService  CollectionService (tag queries and signals)
      character          Model        the local player's character
      localStorage       Folder       ReplicatedStorage.localStorage (creamTag template)
      displayPlayers     Folder       ReplicatedStorage.displayPlayers (per-player folders by name;
                                       "shieldHealth" child)
]]

local abilityDetector = {}

function abilityDetector.setAbilityDetector(shortcuts, collectionService, character, localStorage, displayPlayers)
	local currentShieldType = "shield"
	local healingColor = Color3.fromRGB(0, 250, 0)
	local speedRadiusBoostColor = Color3.fromRGB(255, 255, 127)
	local defaultShieldColor = Color3.fromRGB(0, 255, 179)
	local waterShieldColor = Color3.fromRGB(0, 85, 255)
	local fireShieldColor = Color3.fromRGB(255, 66, 3)
	local speedRadiusConnection = nil
	local aliveAddedConnection = nil
	function abilityDetector.requestSpeedRadiusBoostColor()
		return speedRadiusBoostColor
	end
	function abilityDetector.updateCurrentShieldType(shieldType)
		currentShieldType = shieldType
		for _, aliveTarget in pairs(collectionService:GetTagged("alive")) do
			if aliveTarget:FindFirstChild("shieldTag") then
				local shieldTag = aliveTarget.shieldTag
				if displayPlayers:FindFirstChild(aliveTarget.Name):FindFirstChild("shieldHealth") == nil then
					shortcuts.setHighlightColors(aliveTarget, abilityDetector.getShieldColor(aliveTarget))
					shieldTag.icon.ImageColor3 = abilityDetector.getShieldColor(aliveTarget)
				end
			end
		end
	end
	function abilityDetector.getShieldColor(_)
		local color = defaultShieldColor
		if currentShieldType == "waterShield" then
			return waterShieldColor
		else
			if currentShieldType == "fireShield" then
				color = fireShieldColor
			end
			return color
		end
	end
	local function setAbilityOutlines(target)
		local childAddedConnection = nil
		local beingHealedAddedConnection = nil
		local aliveRemovedConnection = nil
		childAddedConnection = target.ChildAdded:Connect(function(addedTag)
			if addedTag.Name == "shieldTag" or addedTag.Name == "healTag" then
				local beingHealedAddedConnectionRegister = nil
				local beingHealedRemovedConnectionRegister = nil
				local tagDestroyingConnectionRegister = nil
				shortcuts.removeTag(target)
				shortcuts.showHighlight(target, 0)
				if collectionService:HasTag(character, "beingHealed") and collectionService:HasTag(target, "healing") then
					shortcuts.setHighlightColors(target, healingColor)
					if addedTag.Name == "shieldTag" then
						addedTag.StudsOffset = Vector3.new(0, 13, 0, 0)
						addedTag.icon.ImageColor3 = healingColor
					end
				elseif addedTag.Name == "shieldTag" then
					shortcuts.setHighlightColors(target, abilityDetector.getShieldColor(target))
					addedTag.icon.ImageColor3 = abilityDetector.getShieldColor(target)
				elseif addedTag.Name == "healTag" then
					shortcuts.setHighlightColors(target, healingColor)
				end
				beingHealedAddedConnectionRegister = collectionService:GetInstanceAddedSignal("beingHealed"):Connect(function(instance)
					if instance == character
						and collectionService:HasTag(character, "beingHealed")
						and collectionService:HasTag(target, "healing") then

						shortcuts.setHighlightColors(target, healingColor)
						if addedTag.Name == "shieldTag" then
							addedTag.StudsOffset = Vector3.new(0, 13, 0, 0)
							addedTag.icon.ImageColor3 = healingColor
						end
					end
				end)
				beingHealedRemovedConnectionRegister = collectionService:GetInstanceRemovedSignal("beingHealed"):Connect(function(instance)
					if instance == character then
						if addedTag.Name == "shieldTag" then
							shortcuts.setHighlightColors(target, abilityDetector.getShieldColor(target))
							addedTag.icon.ImageColor3 = abilityDetector.getShieldColor(target)
							addedTag.StudsOffset = Vector3.new(0, 8, 0, 0)
							return
						elseif addedTag.Name == "healTag" then
							shortcuts.setHighlightColors(target, healingColor)
							addedTag.icon.ImageColor3 = healingColor
						end
					end
				end)
				do
					-- scope copies made by the decompiler: the callback below closes over these
					-- copies; the outer variables above are never read again
					local beingHealedAddedConnection, beingHealedRemovedConnection, tagDestroyingConnection = beingHealedAddedConnectionRegister,
						beingHealedRemovedConnectionRegister, tagDestroyingConnectionRegister
					tagDestroyingConnection = addedTag.Destroying:Connect(function()
						tagDestroyingConnection:Disconnect()
						tagDestroyingConnection = nil
						beingHealedAddedConnection:Disconnect()
						beingHealedAddedConnection = nil
						beingHealedRemovedConnection:Disconnect()
						beingHealedRemovedConnection = nil
						local outlineColor = shortcuts.getHighlightColor(target)
						local isAbilityColor = false
						for _, abilityColor in pairs({
							healingColor,
							defaultShieldColor,
							waterShieldColor,
							fireShieldColor
						}) do
							if outlineColor == abilityColor then
								isAbilityColor = true
							end
						end
						if isAbilityColor == true then
							if collectionService:HasTag(character, "beingHealed") and collectionService:HasTag(target, "healing") then
								shortcuts.createTag(target, healingColor, "")
								return
							else
								shortcuts.hideHighlight(target)
							end
						end
					end)
				end
			end
		end)
		beingHealedAddedConnection = collectionService:GetInstanceAddedSignal("beingHealed"):Connect(function(_)
			if collectionService:HasTag(character, "alive") then
				for _, healingTarget in pairs(collectionService:GetTagged("healing")) do
					if healingTarget ~= character then
						localStorage:WaitForChild("creamTag"):Clone().Parent = healingTarget
						shortcuts.setHighlightColors(healingTarget, healingColor)
						shortcuts.showHighlight(healingTarget, 0, false)
						shortcuts.createDirectionalIndicator(healingTarget, Color3.fromRGB(0, 255, 0), nil, false)
						local healingRemovedConnectionRegister = nil
						do
							-- scope copy made by the decompiler: the callback below closes over this copy
							local healingRemovedConnection = healingRemovedConnectionRegister
							healingRemovedConnection = collectionService:GetInstanceRemovedSignal("healing"):Connect(function(removedInstance)
								if removedInstance == healingTarget then
									healingRemovedConnection:Disconnect()
									healingRemovedConnection = nil
									local outlineColor = shortcuts.getHighlightColor(healingTarget)
									shortcuts.removeSpecificDirectionalIndicator(healingTarget)
									if healingTarget:FindFirstChild("creamTag") then
										healingTarget.creamTag:Destroy()
									end
									if outlineColor == healingColor
										and healingTarget:FindFirstChild("shieldTag") == nil
										and healingTarget:FindFirstChild("healTag") == nil then

										shortcuts.hideHighlight(healingTarget)
									end
								end
							end)
						end
					end
				end
			end
		end)
		aliveRemovedConnection = collectionService:GetInstanceRemovedSignal("alive"):Connect(function(instance)
			if instance == target then
				local outlineColor = shortcuts.getHighlightColor(target)
				if outlineColor == healingColor or outlineColor == defaultShieldColor then
					shortcuts.hideHighlight(target)
				end
				aliveRemovedConnection:Disconnect()
				aliveRemovedConnection = nil
				childAddedConnection:Disconnect()
				childAddedConnection = nil
				beingHealedAddedConnection:Disconnect()
				beingHealedAddedConnection = nil
			end
		end)
	end
	-- Defined but never called in this build (kept 1:1 from the original): the speed-radius
	-- outline setup. The live version is the inline "speedRadius" connection at the end of
	-- this setter, which also cleans the remaining boosted allies when the tag goes away.
	local _setSpeedRadiusOutlines = function()
		speedRadiusConnection = collectionService:GetInstanceAddedSignal("speedRadius"):Connect(function(instance)
			if instance == character then
				local speedRadiusBoostAddedConnectionRegister = nil
				local speedRadiusRemovedConnectionRegister = nil
				for _, boostedTarget in pairs(collectionService:GetTagged("speedRadiusBoost")) do
					shortcuts.showHighlight(boostedTarget, 0)
					shortcuts.setHighlightColors(boostedTarget, speedRadiusBoostColor)
					shortcuts.changeTag(boostedTarget, speedRadiusBoostColor, nil)
					local boostRemovedConnectionRegister = nil
					do
						-- scope copy made by the decompiler: the callback below closes over this copy
						local boostRemovedConnection = boostRemovedConnectionRegister
						boostRemovedConnection = collectionService:GetInstanceRemovedSignal("speedRadiusBoost"):Connect(function(removedInstance)
							if boostedTarget == removedInstance then
								if shortcuts.getHighlightColor(removedInstance) == speedRadiusBoostColor then
									shortcuts.hideHighlight(boostedTarget)
									shortcuts.removeTag(boostedTarget)
								end
								boostRemovedConnection:Disconnect()
								boostRemovedConnection = nil
							end
						end)
					end
				end
				speedRadiusBoostAddedConnectionRegister = collectionService:GetInstanceAddedSignal("speedRadiusBoost"):Connect(function(newBoosted)
					shortcuts.showHighlight(newBoosted, 0)
					shortcuts.setHighlightColors(newBoosted, speedRadiusBoostColor)
					shortcuts.changeTag(newBoosted, speedRadiusBoostColor, nil)
					local boostRemovedConnection = nil
					boostRemovedConnection = collectionService:GetInstanceRemovedSignal("speedRadiusBoost"):Connect(function(removedInstance)
						if newBoosted == removedInstance then
							if shortcuts.getHighlightColor(newBoosted) == speedRadiusBoostColor then
								shortcuts.hideHighlight(newBoosted)
								shortcuts.removeTag(newBoosted)
							end
							boostRemovedConnection:Disconnect()
							boostRemovedConnection = nil
						end
					end)
				end)
				do
					-- scope copies made by the decompiler: the callback below closes over these
					-- copies; the outer variables above are never read again
					local speedRadiusBoostAddedConnection, speedRadiusRemovedConnection = speedRadiusBoostAddedConnectionRegister,
						speedRadiusRemovedConnectionRegister
					speedRadiusRemovedConnection = collectionService:GetInstanceRemovedSignal("speedRadius"):Connect(function(removedInstance)
						if removedInstance == character then
							speedRadiusRemovedConnection:Disconnect()
							speedRadiusRemovedConnection = nil
							speedRadiusBoostAddedConnection:Disconnect()
							speedRadiusBoostAddedConnection = nil
						end
					end)
				end
			end
		end)
	end
	aliveAddedConnection = collectionService:GetInstanceAddedSignal("alive"):Connect(function(instance)
		setAbilityOutlines(instance)
	end)
	for _, aliveTarget in pairs(collectionService:GetTagged("alive")) do
		setAbilityOutlines(aliveTarget)
	end
	speedRadiusConnection = collectionService:GetInstanceAddedSignal("speedRadius"):Connect(function(instance)
		if instance == character then
			local speedRadiusBoostAddedConnectionRegister = nil
			local speedRadiusRemovedConnectionRegister = nil
			for _, boostedTarget in pairs(collectionService:GetTagged("speedRadiusBoost")) do
				shortcuts.showHighlight(boostedTarget, 0)
				shortcuts.setHighlightColors(boostedTarget, speedRadiusBoostColor)
				shortcuts.changeTag(boostedTarget, speedRadiusBoostColor, nil)
				local boostRemovedConnectionRegister = nil
				do
					-- scope copy made by the decompiler: the callback below closes over this copy
					local boostRemovedConnection = boostRemovedConnectionRegister
					boostRemovedConnection = collectionService:GetInstanceRemovedSignal("speedRadiusBoost"):Connect(function(removedInstance)
						if boostedTarget == removedInstance then
							if shortcuts.getHighlightColor(removedInstance) == speedRadiusBoostColor then
								shortcuts.hideHighlight(boostedTarget)
								shortcuts.removeTag(boostedTarget)
							end
							boostRemovedConnection:Disconnect()
							boostRemovedConnection = nil
						end
					end)
				end
			end
			speedRadiusBoostAddedConnectionRegister = collectionService:GetInstanceAddedSignal("speedRadiusBoost"):Connect(function(newBoosted)
				shortcuts.showHighlight(newBoosted, 0)
				shortcuts.setHighlightColors(newBoosted, speedRadiusBoostColor)
				shortcuts.changeTag(newBoosted, speedRadiusBoostColor, nil)
				local boostRemovedConnection = nil
				boostRemovedConnection = collectionService:GetInstanceRemovedSignal("speedRadiusBoost"):Connect(function(removedInstance)
					if newBoosted == removedInstance then
						if shortcuts.getHighlightColor(newBoosted) == speedRadiusBoostColor then
							shortcuts.hideHighlight(newBoosted)
							shortcuts.removeTag(newBoosted)
						end
						boostRemovedConnection:Disconnect()
						boostRemovedConnection = nil
					end
				end)
			end)

			do
				-- scope copies made by the decompiler: the callback below closes over these
				-- copies; the outer variables above are never read again
				local speedRadiusBoostAddedConnection, speedRadiusRemovedConnection = speedRadiusBoostAddedConnectionRegister,
					speedRadiusRemovedConnectionRegister
				speedRadiusRemovedConnection = collectionService:GetInstanceRemovedSignal("speedRadius"):Connect(function(removedInstance)
					if removedInstance == character then
						-- FIX: manually clean the visuals of the remaining allies before disconnecting
						-- (translated from the Spanish original)
						for _, ally in pairs(collectionService:GetTagged("speedRadiusBoost")) do
							if shortcuts.getHighlightColor(ally) == speedRadiusBoostColor then
								shortcuts.hideHighlight(ally)
								shortcuts.removeTag(ally)
							end
						end

						speedRadiusRemovedConnection:Disconnect()
						speedRadiusRemovedConnection = nil
						speedRadiusBoostAddedConnection:Disconnect()
						speedRadiusBoostAddedConnection = nil
					end
				end)
			end
		end
	end)
end

return abilityDetector
