--[[
    MORPHED DETECTOR  (client side)

    Indicator sub-detector: makes sure every player character owns a Highlight
    instance. shortcuts.createHighlight clones the blank Highlight built in
    indicators/init.luau and does nothing when the character already has one, so this
    module only ever ADDS highlights; the other detectors recolour or hide them.

    setMorphedDetector(...) arguments (from the call in indicators/init.luau):
      shortcuts          module       indicators/shortcuts (createHighlight)
      _                  CollectionService (not used here)
      players            Players      PlayerAdded / GetPlayers list the characters
]]

return {
	setMorphedDetector = function(shortcuts, _, players)
		local playerAddedConnection = nil
		playerAddedConnection = players.PlayerAdded:Connect(function(player)
			player.CharacterAdded:Connect(function(character)
				shortcuts.createHighlight(character)
			end)
		end)
		for _, player in pairs(players:GetPlayers()) do
			if player.Character ~= nil then
				shortcuts.createHighlight(player.Character)
			end
			player.CharacterAdded:Connect(function(character)
				shortcuts.createHighlight(character)
			end)
		end
	end
}
