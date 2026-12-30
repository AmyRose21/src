--[[
    DOWNED DETECTOR  (client side)

    Shows who is downed. A character tagged "downed" gets an orange outline and name
    tag (teammates only); while its "blood" value is between 1 and 100 it turns red
    and gets a radar arrow, and during a blackout the name becomes "???" and the
    highlight is hidden. Whoever is "grabbing" a downed player is outlined dark red.
    A downed character that dies fades its tag and highlight out and loses them.
    While the LOCAL player is downed every other "alive" character gets a white
    outline and name tag, removed when the local player stops being downed.

    setDownedDetector(...) arguments (from the call in indicators/init.luau):
      shortcuts          module       indicators/shortcuts
      collectionService  CollectionService (tag queries and signals)
      tweenService       TweenService (fade-out tweens)
      character          Model        the local player's character
      displayPlayers     Folder       ReplicatedStorage.displayPlayers (per-player folders by name:
                                       "blood" value, "grabbed" / "grabbing" objects)
      indicatorList      Instance     hud.indicators.list (radar arrows; "has this target an arrow?")
]]

return {
	setDownedDetector = function(shortcuts, collectionService, tweenService, character, displayPlayers, indicatorList)
		local whiteColor = Color3.fromRGB(255, 255, 255)
		local downedColor = Color3.fromRGB(255, 85, 0)
		local lowBloodColor = Color3.fromRGB(255, 30, 0)
		local deadColor = Color3.fromRGB(150, 0, 0)
		local fadeTweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
		local aliveAddedConnection = nil
		local downedAddedConnection = nil
		local function checkOutlineColor(target)
			if target:FindFirstChild("shieldTag") == nil then
				shortcuts.setHighlightColors(target, whiteColor)
				return
			else
				local shieldTagDestroyingConnection = nil
				shieldTagDestroyingConnection = target.shieldTag.Destroying:Connect(function()
					shieldTagDestroyingConnection:Disconnect()
					shieldTagDestroyingConnection = nil
					if collectionService:HasTag(target, "alive") and collectionService:HasTag(character, "downed") then
						shortcuts.setHighlightColors(target, whiteColor)
					end
				end)
				return
			end
		end
		local function setDownedTarget(target)
			shortcuts.setHighlightColors(target, downedColor)
			shortcuts.showHighlight(target, 0, false)
			shortcuts.createTag(target, downedColor, nil, false)
			local playerEntry = displayPlayers:FindFirstChild(target.Name)
			local downedRemovedConnection = nil
			local aliveRemovedConnection = nil
			local grabberEntry = nil
			local grabberModel = nil
			if playerEntry ~= nil then
				local blood = playerEntry:FindFirstChild("blood")
				if blood ~= nil then
					local blackoutAddedConnectionRegister = nil
					local bloodChangedConnectionRegister = nil
					if #collectionService:GetTagged("blackout") > 0 then
						shortcuts.changeTag(target, downedColor, "???")
						shortcuts.hideHighlight(target)
						local blackoutRemovedConnectionRegister = nil
						do
							-- scope copy made by the decompiler: the callback below closes over this copy
							local blackoutRemovedConnection = blackoutRemovedConnectionRegister
							blackoutRemovedConnection = collectionService:GetInstanceRemovedSignal("blackout"):Connect(function()
								blackoutRemovedConnection:Disconnect()
								blackoutRemovedConnection = nil
								if collectionService:HasTag(target, "downed") then
									shortcuts.changeTag(target, downedColor, target.Name)
									shortcuts.showHighlight(target, 0, false)
								end
							end)
						end
					end
					blackoutAddedConnectionRegister = collectionService:GetInstanceAddedSignal("blackout"):Connect(function(_)
						shortcuts.changeTag(target, downedColor, "???")
						shortcuts.hideHighlight(target)
						local blackoutRemovedConnection = nil
						blackoutRemovedConnection = collectionService:GetInstanceRemovedSignal("blackout"):Connect(function()
							blackoutRemovedConnection:Disconnect()
							blackoutRemovedConnection = nil
							if collectionService:HasTag(target, "downed") then
								shortcuts.changeTag(target, downedColor, target.Name)
								shortcuts.showHighlight(target, 0, false)
							end
						end)
					end)
					do
						-- scope copies made by the decompiler: the callback below closes over these
						-- copies; the outer variables above are never read again
						local blackoutAddedConnection, bloodChangedConnection = blackoutAddedConnectionRegister, bloodChangedConnectionRegister
						bloodChangedConnection = blood:GetPropertyChangedSignal("Value"):Connect(function()
							if blood.Value <= 100
								and blood.Value > 0
								and indicatorList:FindFirstChild(target.Name) == nil then

								shortcuts.setHighlightColors(target, lowBloodColor)
								shortcuts.changeTag(target, lowBloodColor, nil)
								shortcuts.createDirectionalIndicator(target, lowBloodColor, deadColor)
							end
							if blood.Value <= 0 then
								shortcuts.removeSpecificDirectionalIndicator(target)
								bloodChangedConnection:Disconnect()
								bloodChangedConnection = nil
								blackoutAddedConnection:Disconnect()
								blackoutAddedConnection = nil
							end
						end)
					end
				elseif playerEntry:FindFirstChild("grabbed") then
					local grabbed = playerEntry.grabbed
					for _, entry in pairs(displayPlayers:GetChildren()) do
						if entry:FindFirstChild("grabbing") then
							grabberEntry = entry
							grabberModel = workspace:FindFirstChild(grabberEntry.Name)
						end
					end
					if grabberEntry ~= nil and grabberModel ~= nil then
						shortcuts.setHighlightColors(grabberModel, deadColor)
						shortcuts.showHighlight(grabberModel, 0, false)
						local grabbedDestroyingConnectionRegister = nil
						do
							-- scope copy made by the decompiler: the callback below closes over this copy
							local grabbedDestroyingConnection = grabbedDestroyingConnectionRegister
							grabbedDestroyingConnection = grabbed.Destroying:Connect(function()
								grabbedDestroyingConnection:Disconnect()
								grabbedDestroyingConnection = nil
								local highlight = grabberModel:FindFirstChildOfClass("Highlight")
								-- kept as in the original: the stored colour IS this highlight's outline colour,
								-- so this only hides the grabber when it owns a Highlight (it errors otherwise)
								if shortcuts.getHighlightColor(grabberModel) == highlight.OutlineColor then
									shortcuts.hideHighlight(grabberModel)
								end
							end)
						end
					end
				end
			end
			downedRemovedConnection = collectionService:GetInstanceRemovedSignal("downed"):Connect(function(instance)
				if instance == target then
					if not collectionService:HasTag(target, "alive") then
						local tag = target:FindFirstChild("tag")
						local highlight = target:FindFirstChildOfClass("Highlight")
						if tag ~= nil and highlight ~= nil then
							tag.dead.Visible = true
							tag.username.TextColor3 = Color3.fromRGB(255, 255, 255)
							highlight.OutlineColor = deadColor
							highlight.FillColor = deadColor
							local deadImageTween = tweenService:Create(tag.dead, fadeTweenInfo, {
								ImageTransparency = 1
							})
							local usernameTextTween = tweenService:Create(tag.username, fadeTweenInfo, {
								TextTransparency = 1
							})
							local usernameStrokeTween = tweenService:Create(tag.username.stroke, fadeTweenInfo, {
								Transparency = 1
							})
							local outlineTween = tweenService:Create(highlight, fadeTweenInfo, {
								OutlineTransparency = 1
							})
							local fillTween = tweenService:Create(highlight, fadeTweenInfo, {
								FillTransparency = 1
							})
							task.delay(2, function()
								deadImageTween:Play()
								usernameTextTween:Play()
								usernameStrokeTween:Play()
								outlineTween:Play()
								fillTween:Play()
								task.delay(3, function()
									shortcuts.removeTag(instance)
									shortcuts.hideHighlight(instance)
								end)
							end)
						else
							shortcuts.removeTag(instance)
							shortcuts.hideHighlight(instance)
						end
					else
						shortcuts.removeTag(instance)
						shortcuts.hideHighlight(instance)
					end
					downedRemovedConnection:Disconnect()
					downedRemovedConnection = nil
					aliveRemovedConnection:Disconnect()
					aliveRemovedConnection = nil
				end
			end)
			aliveRemovedConnection = collectionService:GetInstanceRemovedSignal("alive"):Connect(function(instance)
				if instance == character then
					aliveRemovedConnection:Disconnect()
					aliveRemovedConnection = nil
					downedRemovedConnection:Disconnect()
					downedRemovedConnection = nil
					shortcuts.removeTag(target)
					shortcuts.hideHighlight(target)
				end
			end)
		end
		aliveAddedConnection = collectionService:GetInstanceAddedSignal("alive"):Connect(function(instance)
			if instance == character then
				for _, downedTarget in pairs(collectionService:GetTagged("downed")) do
					setDownedTarget(downedTarget)
				end
			end
		end)
		downedAddedConnection = collectionService:GetInstanceAddedSignal("downed"):Connect(function(instance)
			if instance ~= character and collectionService:HasTag(character, "alive") then
				setDownedTarget(instance)
				return
			else
				if instance == character then
					-- the local player is downed: white outline + name tag for everybody alive
					local overviewAliveAddedConnectionRegister = nil
					local overviewAliveRemovedConnectionRegister = nil
					local overviewDownedRemovedConnectionRegister = nil
					overviewAliveAddedConnectionRegister = collectionService:GetInstanceAddedSignal("alive"):Connect(function(newAlive)
						if newAlive ~= character then
							checkOutlineColor(newAlive)
							shortcuts.createTag(newAlive, whiteColor, nil, false)
							shortcuts.showHighlight(newAlive, 0, false)
						end
					end)
					overviewAliveRemovedConnectionRegister = collectionService:GetInstanceRemovedSignal("alive"):Connect(function(removedAlive)
						shortcuts.removeTag(removedAlive)
						shortcuts.hideHighlight(removedAlive)
					end)
					for _, aliveTarget in pairs(collectionService:GetTagged("alive")) do
						checkOutlineColor(aliveTarget)
						shortcuts.createTag(aliveTarget, whiteColor, nil, false)
						shortcuts.showHighlight(aliveTarget, 0, false)
					end
					do
						-- scope copies made by the decompiler: the callback below closes over these
						-- copies; the outer variables above are never read again
						local overviewAliveAddedConnection, overviewAliveRemovedConnection, overviewDownedRemovedConnection = overviewAliveAddedConnectionRegister,
							overviewAliveRemovedConnectionRegister, overviewDownedRemovedConnectionRegister
						overviewDownedRemovedConnection = collectionService:GetInstanceRemovedSignal("downed"):Connect(function(removedDowned)
							if removedDowned == character then
								for _, aliveTarget in pairs(collectionService:GetTagged("alive")) do
									if aliveTarget:FindFirstChildOfClass("Highlight") then
										local highlight = aliveTarget:FindFirstChildOfClass("Highlight")
										shortcuts.removeTag(aliveTarget)
										if highlight.OutlineColor == whiteColor then
											shortcuts.hideHighlight(aliveTarget)
										end
									end
								end
								overviewDownedRemovedConnection:Disconnect()
								overviewDownedRemovedConnection = nil
								overviewAliveAddedConnection:Disconnect()
								overviewAliveAddedConnection = nil
								overviewAliveRemovedConnection:Disconnect()
								overviewAliveRemovedConnection = nil
							end
						end)
					end
				end
				return
			end
		end)
	end
}
