--[[
    EXE DETECTOR  (client side)

    Starts once the LOCAL character is tagged "exe" (the first signal connection
    disconnects itself). From then on every other "exe" gets a red name tag, a red
    outline and a radar arrow, characters tagged "invisible" are made see-through
    (sensorDetector.hideTarget) and decoys get a cyan name tag plus an outline-only
    Highlight. A decoy's tag and Highlight are removed when the decoy tag leaves the
    local character or when the local humanoid dies. Other "exe" instances losing the
    tag lose their radar arrow.

    setExeDetector(...) arguments (from the call in indicators/init.luau):
      shortcuts          module       indicators/shortcuts
      sensorDetector     module       detectors/sensorDetector (hideTarget)
      collectionService  CollectionService (tag signals)
      character          Model        the local player's character
      humanoid           Humanoid     the local character's Humanoid (Died)
]]

return {
	setExeDetector = function(shortcuts, sensorDetector, collectionService, character, humanoid)
		local exeColor = Color3.fromRGB(255, 0, 0)
		-- never read in the original; kept so the declaration order stays identical
		local _ = Color3.fromRGB(0, 0, 0)
		local exeOutlineColor = Color3.fromRGB(255, 0, 0)
		local decoyColor = Color3.fromRGB(170, 255, 255)
		local exeAddedConnection = nil
		exeAddedConnection = collectionService:GetInstanceAddedSignal("exe"):Connect(function(instance)
			if instance == character then
				exeAddedConnection:Disconnect()
				exeAddedConnection = nil
				local otherExeAddedConnection = nil
				local invisibleAddedConnection = nil
				local decoyAddedConnection = nil
				local exeRemovedConnection = nil
				otherExeAddedConnection = collectionService:GetInstanceAddedSignal("exe"):Connect(function(otherExe)
					if otherExe ~= character then
						shortcuts.createTag(otherExe, exeColor, nil)
						shortcuts.setHighlightColors(otherExe, exeOutlineColor)
						shortcuts.showHighlight(otherExe, 0)
						shortcuts.createDirectionalIndicator(otherExe, exeColor)
					end
				end)
				invisibleAddedConnection = collectionService:GetInstanceAddedSignal("invisible"):Connect(function(invisibleCharacter)
					if invisibleCharacter ~= character then
						sensorDetector.hideTarget(invisibleCharacter, 2, 0.999)
					end
				end)
				decoyAddedConnection = collectionService:GetInstanceAddedSignal("decoy"):Connect(function(decoy)
					local highlight = Instance.new("Highlight")
					highlight.Parent = decoy
					highlight.FillTransparency = 1
					shortcuts.createTag(decoy, decoyColor, nil)
					shortcuts.setHighlightColors(decoy, decoyColor)
					local humanoidDiedConnection = nil
					local decoyRemovedConnection = nil
					humanoidDiedConnection = humanoid.Died:Connect(function()
						highlight:Destroy()
						if decoy:FindFirstChild("tag") then
							decoy.tag:Destroy()
						end
					end)
					decoyRemovedConnection = collectionService:GetInstanceRemovedSignal("decoy"):Connect(function(removedInstance)
						-- kept as in the original: the removed instance is compared with the LOCAL
						-- character, not with this decoy
						if removedInstance == character then
							highlight:Destroy()
							if decoy:FindFirstChild("tag") then
								decoy.tag:Destroy()
							end
							decoyRemovedConnection:Disconnect()
							decoyRemovedConnection = nil
							humanoidDiedConnection:Disconnect()
							humanoidDiedConnection = nil
						end
					end)
				end)
				exeRemovedConnection = collectionService:GetInstanceRemovedSignal("exe"):Connect(function(removedInstance)
					if removedInstance ~= character then
						shortcuts.removeSpecificDirectionalIndicator(removedInstance)
					end
				end)
				for _, otherExe in pairs(collectionService:GetTagged("exe")) do
					if otherExe ~= character then
						shortcuts.createTag(otherExe, exeColor, nil)
						shortcuts.setHighlightColors(otherExe, exeOutlineColor)
						shortcuts.showHighlight(otherExe, 0)
						shortcuts.createDirectionalIndicator(otherExe, exeColor)
					end
				end
			end
		end)
	end
}
