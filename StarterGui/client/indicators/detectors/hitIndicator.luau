--[[
    HIT INDICATOR  (client side)

    When the server tags a character "damagedTarget", this module paints that
    character with the survivor (teammate) colour, gives it a name tag and shows it
    for 4 seconds - unless a blackout is running, the target is the local character,
    either of them is not "alive", the local character has "hallucinations" or the
    target already owns a "hitIndicator". A "shieldTag" or "healTag" on the target
    postpones the painting until both are gone. When the target or the local character
    stops being "alive" the indicator is removed at once; when the 4 seconds run out
    the name tag always goes and a target that still has the teammate colour is
    recoloured with the speed-radius boost colour (local "speedRadius" + target
    "speedRadiusBoost") or hidden.

    It also publishes the survivor colour the other detectors ask for
    (requestTeammateOutlineColor, read by sensorDetector).

    setHitIndicator(...) arguments (from the call in indicators/init.luau):
      shortcuts          module       indicators/shortcuts
      abilityDetector    module       detectors/abilityDetector (requestSpeedRadiusBoostColor)
      character          Model        the local player's character
      collectionService  CollectionService (tag queries and signals)
]]

local hitIndicator = {}

function hitIndicator.setHitIndicator(shortcuts, abilityDetector, character, collectionService)
	local teammateOutlineColor = Color3.fromRGB(254, 254, 254)
	local speedRadiusBoostColor = abilityDetector.requestSpeedRadiusBoostColor()
	local damagedTargetConnection = nil
	function hitIndicator.requestTeammateOutlineColor()
		return teammateOutlineColor
	end
	damagedTargetConnection = collectionService:GetInstanceAddedSignal("damagedTarget"):Connect(function(damagedTarget)
		if #collectionService:GetTagged("blackout") <= 0
			and damagedTarget ~= character
			and collectionService:HasTag(character, "alive")
			and not collectionService:HasTag(character, "hallucinations")
			and collectionService:HasTag(damagedTarget, "alive")
			and damagedTarget:FindFirstChild("hitIndicator") == nil then

			if damagedTarget:FindFirstChild("shieldTag") == nil and damagedTarget:FindFirstChild("healTag") == nil then
				shortcuts.setHighlightColors(damagedTarget, teammateOutlineColor)
				shortcuts.showHighlight(damagedTarget, 0, false)
				shortcuts.createTag(damagedTarget, teammateOutlineColor, nil, false)
				shortcuts.changeTag(damagedTarget, teammateOutlineColor, nil)
			end
			local childRemovedConnectionRegister = nil
			local aliveRemovedConnectionRegister = nil
			childRemovedConnectionRegister = damagedTarget.ChildRemoved:Connect(function(removedChild)
				if (removedChild.Name == "shieldTag" or removedChild.Name == "healTag")
					and damagedTarget:FindFirstChild("shieldTag") == nil
					and damagedTarget:FindFirstChild("healTag") == nil then

					shortcuts.setHighlightColors(damagedTarget, teammateOutlineColor)
					shortcuts.showHighlight(damagedTarget, 0, false)
					shortcuts.createTag(damagedTarget, teammateOutlineColor, nil, false)
					shortcuts.changeTag(damagedTarget, teammateOutlineColor, nil)
				end
			end)
			do
				-- scope copies made by the decompiler: the cleanup callbacks below close over
				-- these copies; the outer variables above are never read again
				local childRemovedConnection, aliveRemovedConnection = childRemovedConnectionRegister, aliveRemovedConnectionRegister
				aliveRemovedConnection = collectionService:GetInstanceRemovedSignal("alive"):Connect(function(instance)
					if instance == damagedTarget or instance == character then
						aliveRemovedConnection:Disconnect()
						aliveRemovedConnection = nil
						childRemovedConnection:Disconnect()
						childRemovedConnection = nil
						shortcuts.hideHighlight(damagedTarget)
						shortcuts.removeTag(damagedTarget)
					end
				end)
				task.delay(4, function()
					if aliveRemovedConnection ~= nil then
						aliveRemovedConnection:Disconnect()
						aliveRemovedConnection = nil
						childRemovedConnection:Disconnect()
						childRemovedConnection = nil
						if shortcuts.getHighlightColor(damagedTarget) == teammateOutlineColor then
							if collectionService:HasTag(character, "speedRadius")
								and collectionService:HasTag(damagedTarget, "speedRadiusBoost") then

								shortcuts.setHighlightColors(damagedTarget, speedRadiusBoostColor)
							else
								shortcuts.hideHighlight(damagedTarget)
							end
						end
						shortcuts.removeTag(damagedTarget)
					end
				end)
			end
		end
	end)
end

return hitIndicator
