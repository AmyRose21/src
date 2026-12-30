--[[
    TEAM DETECTOR  (client side)

    When the local character receives the "team1" or "team2" tag, every OTHER
    instance carrying the same tag gets a grey outline and a white name tag with
    its own name; instances added to the team tag later follow the same rule, except
    turrets and sensors, which are skipped there and - when the local character is
    the "exe" - get a plain outline Highlight instead. When the local character loses
    the team tag both signal connections are disconnected. Nothing is removed from
    the teammates at that point.

    setTeamsDetector(...) arguments (from the call in indicators/init.luau):
      character          Model        the local player's character (its team / exe tags are read)
      collectionService  CollectionService (team tag queries and signals)
      shortcuts          module       indicators/shortcuts (setHighlightColors / showHighlight / createTag)
]]

return {
	setTeamsDetector = function(character, collectionService, shortcuts)
		local teammateOutlineColor = Color3.fromRGB(222, 222, 222)
		local function setTeammates(teamTag)
			local teamAddedConnection = nil
			local teamRemovedConnection = nil
			for _, teammate in pairs(collectionService:GetTagged(teamTag)) do
				if teammate ~= character then
					shortcuts.setHighlightColors(teammate, teammateOutlineColor)
					shortcuts.showHighlight(teammate, 0, nil)
					shortcuts.createTag(teammate, Color3.fromRGB(255, 255, 255), teammate.Name, false)
				end
			end
			teamAddedConnection = collectionService:GetInstanceAddedSignal(teamTag):Connect(function(instance)
				if not collectionService:HasTag(instance, "turret") and not collectionService:HasTag(instance, "sensor") then
					shortcuts.setHighlightColors(instance, teammateOutlineColor)
					shortcuts.showHighlight(instance, 0, nil)
					shortcuts.createTag(instance, Color3.fromRGB(255, 255, 255), instance.Name, false)
					return
				else
					if collectionService:HasTag(character, "exe") then
						local highlight = Instance.new("Highlight")
						local turretHighlightRemovedConnectionRegister = nil
						highlight.FillTransparency = 1
						highlight.OutlineTransparency = 0
						highlight.Parent = instance
						do
							-- scope copy made by the decompiler: the callback below closes over this copy
							local turretHighlightRemovedConnection = turretHighlightRemovedConnectionRegister
							turretHighlightRemovedConnection = collectionService:GetInstanceRemovedSignal(teamTag):Connect(function(removedInstance)
								if removedInstance == instance then
									turretHighlightRemovedConnection:Disconnect()
									turretHighlightRemovedConnection = nil
									highlight:Destroy()
								end
							end)
						end
					end
					return
				end
			end)
			teamRemovedConnection = collectionService:GetInstanceRemovedSignal(teamTag):Connect(function(removedInstance)
				if removedInstance == character then
					teamRemovedConnection:Disconnect()
					teamRemovedConnection = nil
					teamAddedConnection:Disconnect()
					teamAddedConnection = nil
				end
			end)
		end
		local function indicateTeammates(teamTag)
			if collectionService:HasTag(character, teamTag) then
				setTeammates(teamTag)
				return
			else
				local teamTagAddedConnection = nil
				teamTagAddedConnection = collectionService:GetInstanceAddedSignal(teamTag):Connect(function(instance)
					if instance == character then
						teamTagAddedConnection:Disconnect()
						teamTagAddedConnection = nil
						setTeammates(teamTag)
					end
				end)
				return
			end
		end
		indicateTeammates("team1")
		indicateTeammates("team2")
	end
}
