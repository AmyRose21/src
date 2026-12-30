--[[
    ROUGE THE BAT · SENSORS  (client side)

    Wired by rouge/init.luau. Pressing the slot while grounded throws sensors through the
    server at the point a short ray hits: at once while the slide animation is playing,
    otherwise after the "placed" marker of the throw animation. The server tags every live
    sensor "<player name>'s sensor"; the slot text mirrors how many of the 10 are left.

    setSensors(...) arguments (from the call in rouge/init.luau):
      character           Model              the local player's character (its Name builds the sensor tag; ray filter)
      humanoidRootPart    Part               character.HumanoidRootPart (origin of the landing ray)
      humanoid            Humanoid           character.Humanoid (FloorMaterial)
      collectionService   CollectionService  (sensor tag counting / added / removed signals)
      stats               Folder             PlayerGui.stats (canMove attribute)
      cooldowns           Folder             displayPlayers.<player>.cooldowns (local cooldown values)
      abilitiesRemote     RemoteEvent        remotes.abilities (FireServer "sensors")
      slots               table              { sensors = { regularSlot, mobileSlot }, slide = {...} }
      animations          table              { sensor = AnimationTrack, slide = AnimationTrack }
      shortcuts           module             abilities/shortcuts (checkForCooldowns / secureLocalCooldowns / disconnectStuff)

    Spanish comments of the decompiled file were translated to English.
]]
local sensors = {}

function sensors.setSensors(character, humanoidRootPart, humanoid, collectionService, stats, cooldowns, abilitiesRemote, slots, animations, shortcuts)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = {
		character
	}
	local remainingSensors = 10 - #collectionService:GetTagged(character.Name .. "'s sensor")

	function sensors.sensors(inputState)
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "rougeSensorCooldown") == false then
			sensors.callSensors()
		end
	end

	function sensors.callSensors()
		if humanoid.FloorMaterial ~= Enum.Material.Air and not animations.sensor.IsPlaying then
			if #collectionService:GetTagged(character.Name .. "'s sensor") < 10 then
				local raycastHit = workspace:Raycast(
					humanoidRootPart.Position,
					humanoidRootPart.CFrame.LookVector * 4 + Vector3.new(0, -8, 0, 0),
					raycastParams
				)
				if raycastHit ~= nil then
					if animations.slide.IsPlaying then
						-- sliding: throw at once at the point the ray hit
						shortcuts.secureLocalCooldowns(cooldowns, "rougeSensorCooldown")
						abilitiesRemote:FireServer("sensors", raycastHit.Position)
						return
					else
						-- [FIX] Apply the cooldown IMMEDIATELY before animating / validating
						-- This prevents a freeze if the animation fails or the event does not fire
						shortcuts.secureLocalCooldowns(cooldowns, "rougeSensorCooldown")

						slots.sensors[1]:SetAttribute("active", true)
						stats:SetAttribute("canMove", false)
						animations.sensor:Play(0.1, nil, 2)

						local stoppedConnection = nil
						local placedConnection = nil
						local floorMaterialConnection = nil
						placedConnection = animations.sensor:GetMarkerReachedSignal("placed"):Connect(function()
							shortcuts.disconnectStuff({
								placedConnection
							})
							local markerHit = workspace:Raycast(
								humanoidRootPart.CFrame.Position,
								humanoidRootPart.CFrame.LookVector * 4 + Vector3.new(0, -8, 0, 0)
							)
							if markerHit ~= nil then
								-- [FIX] secureLocalCooldowns was removed from here because we already call it above
								abilitiesRemote:FireServer("sensors", markerHit.Position)
							end
						end)
						stoppedConnection = animations.sensor.Stopped:Connect(function()
							slots.sensors[1]:SetAttribute("active", false)
							shortcuts.disconnectStuff({
								stoppedConnection,
								placedConnection,
								floorMaterialConnection
							})
							stats:SetAttribute("canMove", true)
						end)
						floorMaterialConnection = humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
							if humanoid.FloorMaterial == Enum.Material.Air then
								shortcuts.disconnectStuff({
									floorMaterialConnection
								})
								animations.sensor:Stop(0.1)
							end
						end)
						return
					end
				end
			end
		end
	end

	local _sensorAddedConnection = nil
	local _sensorRemovedConnection = nil
	_sensorAddedConnection = collectionService:GetInstanceAddedSignal(character.Name .. "'s sensor"):Connect(function()
		remainingSensors = 10 - #collectionService:GetTagged(character.Name .. "'s sensor")
		slots.sensors[1].abilityText.Text = remainingSensors
	end)
	_sensorRemovedConnection = collectionService:GetInstanceRemovedSignal(character.Name .. "'s sensor"):Connect(function()
		remainingSensors = 10 - #collectionService:GetTagged(character.Name .. "'s sensor")
		slots.sensors[1].abilityText.Text = remainingSensors
	end)
	slots.sensors[1].abilityText.Text = remainingSensors

	function sensors.cancelSensors()
		animations.sensor:Stop(0.1)
	end
end

return sensors
