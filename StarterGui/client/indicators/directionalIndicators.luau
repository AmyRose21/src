--[[
    DIRECTIONAL INDICATORS  (client side)

    Runs the radar arrows. As soon as the indicator list receives its first child, a
    Stepped loop updates every child (one radar frame per tracked target, named after
    it): the target model is looked up in the workspace or through its tag, the
    direction from the camera to the target is computed and the radar frame and its
    arrow are placed accordingly; the frame is hidden while the target is on screen.
    The loop stops when the list empties or when the indicator GUI loses its list or
    its parent, and a second call to setDirectionalIndicators first disconnects the
    loop left by the previous one.

    The Spanish comments of the hand-written additions were translated to English.

    setDirectionalIndicators(...) arguments (from the call in indicators/init.luau):
      currentCamera      Camera       workspace.CurrentCamera (position, look vector, WorldToScreenPoint;
                                       the previous version of this file called it "playerPos")
      indicatorList      Instance     hud.indicators.list (children = directional indicator frames)
      indicatorsHud      Instance     hud.indicators (its "list" child and its Parent are watched)
      runService         RunService   Stepped loop
      collectionService  CollectionService (fallback lookup of a target through its tag)
]]

local directionalIndicators = {}
-- [FIX] external variable (translated): the Stepped loop connection, shared by every call
local updateConnection = nil

function directionalIndicators.setDirectionalIndicators(currentCamera, indicatorList, indicatorsHud, runService,
	collectionService)
	local loopStarted = false
	local childAddedConnection = nil
	local childRemovedConnection = nil

	-- [FIX] cleanup when the function is called again (translated)
	if updateConnection then
		updateConnection:Disconnect()
		updateConnection = nil
	end

	childAddedConnection = indicatorList.ChildAdded:Connect(function(_)
		if loopStarted == false then
			loopStarted = true
			if updateConnection == nil then
				updateConnection = runService.Stepped:Connect(function()
					-- if the GUI disappears or the player dies, we stop this (translated)
					if not indicatorsHud or not indicatorsHud.list or not indicatorsHud.Parent then
						if updateConnection then
							updateConnection:Disconnect()
							updateConnection = nil
						end
						return
					end

					for _, indicatorFrame in pairs(indicatorsHud.list:GetChildren()) do
						local targetModel = workspace:FindFirstChild(indicatorFrame.Name)
							or collectionService:GetTagged(indicatorFrame.Name)[1]
						if targetModel ~= nil then
							local primaryPart = targetModel.PrimaryPart
							local radar = indicatorFrame:FindFirstChild("radar")
							if radar ~= nil and primaryPart ~= nil then
								local arrow = radar.arrow
								local cameraPosition = currentCamera.CFrame.Position
								local flatDirection = (CFrame.new(cameraPosition,
									cameraPosition + currentCamera.CFrame.LookVector * Vector3.new(1, 0, 1, 0)
								):PointToObjectSpace(primaryPart.Position) * Vector3.new(1, 0, 1, 0)).Unit
								local angle = math.atan2(flatDirection.Z, flatDirection.X)
								radar.Position = UDim2.new(0.435, flatDirection.X * 150, 0.41, flatDirection.Z * 150)
								arrow.Position = UDim2.new(0.333, flatDirection.X * 25, 0.213, flatDirection.Z * 25)
								arrow.Rotation = math.deg(angle)
								local _, onScreen = currentCamera:WorldToScreenPoint(primaryPart.Position)
								if onScreen then
									indicatorFrame.Visible = false
								else
									indicatorFrame.Visible = true
								end
							end
						end
					end
				end)
			end
		end
	end)

	childRemovedConnection = indicatorList.ChildRemoved:Connect(function()
		if #indicatorList:GetChildren() <= 0 and loopStarted == true then
			loopStarted = false
			if updateConnection ~= nil then
				updateConnection:Disconnect()
				updateConnection = nil
			end
		end
	end)
end

return directionalIndicators
