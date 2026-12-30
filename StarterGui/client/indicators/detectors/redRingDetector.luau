--[[
    RED RING DETECTOR  (client side)

    Runs only while the LOCAL character is tagged "exe" (it waits for the tag when the
    module starts). For every child of displayPlayers that owns a "hallucinations"
    child - and is not the local player - the workspace model with the same name gets a
    white outline, a white name tag and a white radar arrow; when that "hallucinations"
    child is destroyed and the model's highlight is still white, all three are removed.
    Children added to displayPlayers later are tracked the same way.

    setRedRingDetector(...) arguments (from the call in indicators/init.luau):
      shortcuts          module       indicators/shortcuts
      collectionService  CollectionService (exe tag check and signal)
      character          Model        the local player's character
      displayPlayers     Folder       ReplicatedStorage.displayPlayers (one child per player)
      indicatorList      Instance     hud.indicators.list (existing radar arrows)
]]

return {
	setRedRingDetector = function(shortcuts, collectionService, character, displayPlayers, indicatorList)
		local targetColor = Color3.fromRGB(255, 255, 255)
		local function setTarget(playerEntry)
			if playerEntry ~= nil then
				local targetModel = workspace:WaitForChild(playerEntry.Name)
				if targetModel ~= character then
					if playerEntry:FindFirstChild("hallucinations") then
						shortcuts.setHighlightColors(targetModel, targetColor)
						shortcuts.showHighlight(targetModel, 0)
						shortcuts.createTag(targetModel, targetColor, nil)
						shortcuts.removeArrowTag(targetModel)
						if indicatorList:FindFirstChild(playerEntry.Name) then
							shortcuts.changeDirectionalIndicatorColor(targetModel, targetColor)
						else
							shortcuts.createDirectionalIndicator(targetModel, targetColor)
						end
						local hallucinations = playerEntry.hallucinations
						local hallucinationsDestroyingConnectionRegister = nil
						do
							-- scope copy made by the decompiler: the callback below closes over this copy
							local hallucinationsDestroyingConnection = hallucinationsDestroyingConnectionRegister
							hallucinationsDestroyingConnection = hallucinations.Destroying:Connect(function()
								hallucinationsDestroyingConnection:Disconnect()
								hallucinationsDestroyingConnection = nil
								if shortcuts.getHighlightColor(targetModel) == targetColor then
									shortcuts.hideHighlight(targetModel, 1)
									shortcuts.removeTag(targetModel)
									shortcuts.removeSpecificDirectionalIndicator(targetModel)
								end
							end)
						end
					end
					local childAddedConnection = nil
					childAddedConnection = playerEntry.ChildAdded:Connect(function(addedChild)
						if addedChild.Name == "hallucinations" then
							shortcuts.setHighlightColors(targetModel, targetColor)
							shortcuts.showHighlight(targetModel, 0)
							shortcuts.createTag(targetModel, targetColor, nil)
							shortcuts.removeArrowTag(targetModel)
							if indicatorList:FindFirstChild(playerEntry.Name) then
								shortcuts.changeDirectionalIndicatorColor(targetModel, targetColor)
							else
								shortcuts.createDirectionalIndicator(targetModel, targetColor)
							end
							local hallucinations = playerEntry.hallucinations
							local hallucinationsDestroyingConnectionRegister = nil
							do
								-- scope copy made by the decompiler: the callback below closes over this copy
								local hallucinationsDestroyingConnection = hallucinationsDestroyingConnectionRegister
								hallucinationsDestroyingConnection = hallucinations.Destroying:Connect(function()
									hallucinationsDestroyingConnection:Disconnect()
									hallucinationsDestroyingConnection = nil
									if shortcuts.getHighlightColor(targetModel) == targetColor then
										shortcuts.hideHighlight(targetModel, 1)
										shortcuts.removeTag(targetModel)
										shortcuts.removeSpecificDirectionalIndicator(targetModel)
									end
								end)
							end
						end
					end)
				end
			end
		end
		local function trackDisplayPlayers()
			local childAddedConnection = nil
			for _, playerEntry in pairs(displayPlayers:GetChildren()) do
				setTarget(playerEntry)
			end
			childAddedConnection = displayPlayers.ChildAdded:Connect(function(addedEntry)
				setTarget(addedEntry)
			end)
		end
		if collectionService:HasTag(character, "exe") then
			trackDisplayPlayers()
			return
		else
			local exeAddedConnection = nil
			exeAddedConnection = collectionService:GetInstanceAddedSignal("exe"):Connect(function(instance)
				if instance == character then
					trackDisplayPlayers()
				end
			end)
			return
		end
	end
}
