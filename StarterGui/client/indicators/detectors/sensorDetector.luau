--[[
    SENSOR DETECTOR  (client side)

    Three trackers for the survivor side, started when the local character is alive or
    morphed:
      * invisible players: a character tagged "invisible" is made see-through (if the
        tag is already gone when the handler runs, its parts are restored instead);
        there is no "invisible removed" handler here (hideTarget, also used by exeDetector)
      * sensors: while at least one "sensor" exists, every 0.25 s every "alive"
        character within 40 studs of a sensor gets a cyan outline, name tag and radar
        arrow (unless a shield, a heal, the team rule or an earlier colour hides it);
        players tagged "indicated" are shown in red while the local player is not the exe
      * structures: while the local player is NOT the exe, "structure" instances within
        40 studs of a sensor (turrets / remote traps, except the local player's own kit)
        get a blue enabled Highlight

    hideTarget(target, matchTransparency, appliedTransparency) walks the descendants of
    the target: decals / textures named "blood" or "wound" become fully transparent
    when appliedTransparency >= 0.5 and fully visible otherwise; parts whose
    transparency equals matchTransparency (or every part when it is 2) get 0.999 when
    appliedTransparency >= 0.9 and appliedTransparency otherwise.

    The Spanish comments of the hand-written additions were translated to English.

    setSensorDetector(...) arguments (from the call in indicators/init.luau):
      shortcuts          module       indicators/shortcuts
      hitIndicator       module       detectors/hitIndicator (requestTeammateOutlineColor)
      collectionService  CollectionService (tag queries and signals)
      runService         RunService   Stepped / RenderStepped loops
      character          Model        the local player's character
      _                  Humanoid     the local character's Humanoid (not used here)
      stats              Instance     PlayerGui.stats (its "isDead" attribute stops the structure loop)
]]

local sensorDetector = {}
-- [FIX] module-level connection variables (translated), so a restarted loop replaces the old one
local sensorLoopConnection = nil
local structureLoopConnection = nil

function sensorDetector.setSensorDetector(shortcuts, hitIndicator, collectionService, runService, character, _, stats)
	-- never read in the original; kept so the declaration order stays identical
	local _ = {}
	local aliveAddedConnection = nil
	local morphedAddedConnection = nil
	local structureAddedConnection = nil
	local sensorColor = Color3.fromRGB(0, 200, 255)
	local structureColor = Color3.fromRGB(0, 135, 255)
	local indicatedTargetColor = Color3.fromRGB(255, 0, 0)
	local teammateOutlineColor = hitIndicator.requestTeammateOutlineColor()

	-- [FIX] hideTarget function fixed (from the previous fix) (translated)
	function sensorDetector.hideTarget(target, matchTransparency, appliedTransparency)
		-- [OPTIMIZED] we search ALL the descendants of the character (including Torso and Head)
		-- (translated)
		for _, descendant in pairs(target:GetDescendants()) do
			if (descendant:IsA("Decal") or descendant:IsA("Texture")) then
				local lowName = string.lower(descendant.Name)
				-- if the name contains the word "blood" or "wound", hide / show it (translated)
				if string.find(lowName, "blood") or string.find(lowName, "wound") then
					if appliedTransparency >= 0.5 then
						descendant.Transparency = 1
					else
						descendant.Transparency = 0
					end
				end
			elseif (descendant:IsA("BasePart") or descendant:IsA("UnionOperation") or descendant:IsA("MeshPart")) then
				-- collision filters and hitboxes of the game (translated)
				if descendant.Name ~= "collision"
					and descendant.Name ~= "main"
					and descendant.Name ~= "hitbox"
					and descendant.Name ~= "grabPart"
					and descendant.Name ~= "spindash"
					and descendant.Name ~= "spindashHitbox"
					and descendant.Name ~= "chargeHitbox"
					and descendant.Parent.Name ~= "spindashChargeFrames"
					and descendant.Name ~= "HumanoidRootPart"
					and descendant.Name ~= "CollisionPart"
					and descendant.Parent.Name ~= "RigBuffer" then

					if descendant.Transparency == matchTransparency or matchTransparency == 2 then
						if appliedTransparency >= 0.9 then
							descendant.Transparency = 0.999
						else
							descendant.Transparency = appliedTransparency
						end
					end
				end
			end
		end
	end

	local function setInvisiblePlayers()
		local invisibleAddedConnection = nil
		invisibleAddedConnection = collectionService:GetInstanceAddedSignal("invisible"):Connect(function(instance)
			if instance ~= character then
				if collectionService:HasTag(instance, "invisible") then
					local head = instance:WaitForChild("head"):WaitForChild("head")
					if head.Transparency == 2 then
						sensorDetector.hideTarget(instance, 2, 0.999)
						return
					else
						local headTransparencyConnection = nil
						headTransparencyConnection = head:GetPropertyChangedSignal("Transparency"):Connect(function()
							if head.Transparency == 2 or head.Transparency == 0 then
								headTransparencyConnection:Disconnect()
								headTransparencyConnection = nil
								if collectionService:HasTag(instance, "invisible") and head.Transparency == 2 then
									sensorDetector.hideTarget(instance, 2, 0.999)
								end
							end
						end)
						return
					end
				else
					sensorDetector.hideTarget(instance, 0.999, 0)
				end
			end
		end)
	end

	local function setSensors(_)
		local scanBusy = false
		local indicatedAddedConnection = nil
		local sensorAddedConnection = nil
		-- the loop connection itself lives in the module-level sensorLoopConnection
		local aliveRemovedConnection = nil

		local function setSensorLoops()
			-- [FIX] cleanup (translated)
			if sensorLoopConnection then
				sensorLoopConnection:Disconnect()
				sensorLoopConnection = nil
			end

			local sensorRemovedConnection = nil
			sensorRemovedConnection = collectionService:GetInstanceRemovedSignal("sensor"):Connect(function(_)
				if #collectionService:GetTagged("sensor") <= 0 then
					sensorRemovedConnection:Disconnect()
					sensorRemovedConnection = nil
					if sensorLoopConnection then
						sensorLoopConnection:Disconnect()
						sensorLoopConnection = nil
					end
					for _, morphedCharacter in pairs(collectionService:GetTagged("morphed")) do
						if morphedCharacter:FindFirstChildOfClass("Highlight")
							and morphedCharacter:FindFirstChildOfClass("Highlight").OutlineColor == sensorColor then

							shortcuts.removeTag(morphedCharacter)
							shortcuts.hideHighlight(morphedCharacter)
							shortcuts.removeSpecificDirectionalIndicator(morphedCharacter)
						end
					end
				end
			end)

			sensorLoopConnection = runService.Stepped:Connect(function()
				if scanBusy == false then
					scanBusy = true
					for _, aliveTarget in pairs(collectionService:GetTagged("alive")) do
						if aliveTarget:HasTag("TimeEraseActive") then
							continue -- [ADDED] ignore Amy during Time Erase (translated)
						end
						if aliveTarget ~= character and aliveTarget:FindFirstChild("HumanoidRootPart") then
							local nearSensor = false
							local humanoidRootPart = aliveTarget.HumanoidRootPart
							for _, sensor in pairs(collectionService:GetTagged("sensor")) do
								if (sensor.main.Position - humanoidRootPart.Position).Magnitude <= 40
									and nearSensor == false
									and collectionService:HasTag(character, "alive") then

									nearSensor = true
								end
							end
							-- highlight logic (unchanged) (translated)
							if nearSensor == true
								and aliveTarget:FindFirstChild("shieldTag") == nil
								and aliveTarget:FindFirstChild("healTag") == nil then

								local outlineColor = shortcuts.getHighlightColor(aliveTarget)
								local highlight = aliveTarget:FindFirstChildOfClass("Highlight")
								local localTeam = collectionService:HasTag(character, "team1") and "team1"
									or collectionService:HasTag(character, "team2") and "team2"
									or nil
								local canHighlight = true
								if outlineColor ~= sensorColor or highlight.OutlineTransparency ~= 0 then
									if collectionService:HasTag(character, "beingHealed")
										and collectionService:HasTag(aliveTarget, "healing") then

										canHighlight = false
									elseif outlineColor == teammateOutlineColor and highlight.OutlineTransparency <= 0 then
										canHighlight = false
									elseif collectionService:HasTag(character, "speedRadius")
										and collectionService:HasTag(aliveTarget, "speedRadiusBoost") then

										canHighlight = false
									elseif localTeam ~= nil and not collectionService:HasTag(aliveTarget, localTeam) then
										canHighlight = false
									end
									if canHighlight == true then
										shortcuts.setHighlightColors(aliveTarget, sensorColor)
										shortcuts.showHighlight(aliveTarget, 0)
										shortcuts.createDirectionalIndicator(aliveTarget, sensorColor)
										shortcuts.createTag(aliveTarget, sensorColor, nil)
										shortcuts.changeTag(aliveTarget, sensorColor, nil)
									end
								end
							elseif nearSensor == false
								or aliveTarget:FindFirstChild("shieldTag")
								or aliveTarget:FindFirstChild("healTag") then

								local tag = aliveTarget:FindFirstChild("tag")
								if tag ~= nil and tag:FindFirstChild("username").TextColor3 == sensorColor then
									shortcuts.removeTag(aliveTarget)
									shortcuts.removeSpecificDirectionalIndicator(aliveTarget)
									local currentOutlineColor = shortcuts.getHighlightColor(aliveTarget)
									if currentOutlineColor == sensorColor then
										shortcuts.hideHighlight(aliveTarget)
									end
								end
							end
						end
					end
					task.wait(0.25)
					scanBusy = false
				end
			end)

			aliveRemovedConnection = collectionService:GetInstanceRemovedSignal("alive"):Connect(function(instance)
				local indicatorColor = shortcuts.getDirectionalIndicatorColor(instance)
				local highlight = instance:FindFirstChildOfClass("Highlight")
				if highlight ~= nil and highlight.OutlineColor == sensorColor then
					shortcuts.removeTag(instance)
					shortcuts.hideHighlight(instance)
				end
				if indicatorColor == sensorColor then
					shortcuts.removeSpecificDirectionalIndicator(instance)
				end
			end)
		end
		indicatedAddedConnection = collectionService:GetInstanceAddedSignal("indicated"):Connect(function(indicatedTarget)
			if indicatedTarget ~= character and not collectionService:HasTag(character, "exe") then
				shortcuts.setHighlightColors(indicatedTarget, indicatedTargetColor)
				shortcuts.showHighlight(indicatedTarget, 0)
				shortcuts.createDirectionalIndicator(indicatedTarget, indicatedTargetColor)
				if sensorDetector.hideTarget then
					sensorDetector.hideTarget(indicatedTarget, 1, 0.999)
				end

				local indicatedRemovedConnectionRegister = nil
				do
					-- scope copy made by the decompiler: the callback below closes over this copy
					local indicatedRemovedConnection = indicatedRemovedConnectionRegister
					indicatedRemovedConnection = collectionService:GetInstanceRemovedSignal("indicated"):Connect(function(removedInstance)
						if removedInstance == indicatedTarget then
							indicatedRemovedConnection:Disconnect()
							indicatedRemovedConnection = nil
							if not collectionService:HasTag(character, "exe") then
								shortcuts.hideHighlight(indicatedTarget)
							end
							shortcuts.removeSpecificDirectionalIndicator(indicatedTarget)
							if sensorDetector.hideTarget then
								sensorDetector.hideTarget(indicatedTarget, 0.999, 1)
							end
						end
					end)
				end
			end
		end)
		if #collectionService:GetTagged("sensor") > 0 and sensorLoopConnection == nil then
			setSensorLoops()
		end
		sensorAddedConnection = collectionService:GetInstanceAddedSignal("sensor"):Connect(function(_)
			if #collectionService:GetTagged("sensor") > 0 and sensorLoopConnection == nil then
				setSensorLoops()
			end
		end)
	end
	aliveAddedConnection = collectionService:GetInstanceAddedSignal("alive"):Connect(function(instance)
		if instance == character then
			aliveAddedConnection:Disconnect()
			aliveAddedConnection = nil
			setSensors()
		end
	end)
	setInvisiblePlayers()
	morphedAddedConnection = collectionService:GetInstanceAddedSignal("morphed"):Connect(function(instance)
		if instance == character then
			morphedAddedConnection:Disconnect()
			morphedAddedConnection = nil
			if not collectionService:HasTag(character, "exe") then
				-- in the original build this slot held the structure loop connection; the loop
				-- now lives in the module-level structureLoopConnection (see the note below),
				-- so this slot and its copy are never assigned
				local unusedStructureLoopConnectionRegister = nil
				local isDeadConnectionRegister = nil
				-- never read in the original; kept so the declaration order stays identical
				local _ = nil
				local structureScanBusyRegister = false
				do
					-- scope copies made by the decompiler: the callbacks below close over these
					-- copies; the outer variables above are never read again
					local unusedStructureLoopConnection, isDeadConnection, structureScanBusy = unusedStructureLoopConnectionRegister,
						isDeadConnectionRegister, structureScanBusyRegister
					local function setStructureLoop()
						-- [FIX] cleanup (translated)
						if structureLoopConnection then
							structureLoopConnection:Disconnect()
							structureLoopConnection = nil
						end

						structureLoopConnection = runService.RenderStepped:Connect(function()
							if structureScanBusy == false then
								structureScanBusy = true
								for _, structure in pairs(collectionService:GetTagged("structure")) do
									if structure and structure.PrimaryPart then
										local nearSensor = false
										local canHighlight = true
										if collectionService:HasTag(structure, "turret") and collectionService:HasTag(character, "eggman") then
											canHighlight = false
										elseif collectionService:HasTag(structure, "remoteTrap")
											and (collectionService:HasTag(character, "rouge") or collectionService:HasTag(character, "fiona")) then

											canHighlight = false
										end
										if canHighlight == true then
											for _, sensor in pairs(collectionService:GetTagged("sensor")) do
												if nearSensor == false
													and (structure.PrimaryPart.Position - sensor.PrimaryPart.Position).Magnitude <= 40 then

													nearSensor = true
												end
											end
											local highlight = structure:FindFirstChildOfClass("Highlight") or structure:FindFirstChild("highlight")
											if highlight ~= nil then
												if nearSensor == true and highlight.Enabled ~= true then
													highlight.OutlineColor = structureColor
													highlight.FillColor = structureColor
													highlight.Enabled = true
													shortcuts.showHighlight(structure, 0)
												elseif nearSensor == false and highlight.Enabled == true then
													highlight.Enabled = false
													shortcuts.hideHighlight(structure)
												end
											end
										end
									end
								end
								task.wait(0.25)
								structureScanBusy = false
							end
						end)
					end
					if #collectionService:GetTagged("structure") > 0 and structureLoopConnection == nil then
						setStructureLoop()
					end
					-- (the rest of the structure code is the same; just make sure to use
					-- structureLoopConnection instead of the old local loop connection) (translated)
					structureAddedConnection = collectionService:GetInstanceAddedSignal("structure"):Connect(function(_)
						if structureLoopConnection == nil then
							setStructureLoop()
						end
						-- ...
					end)

					isDeadConnection = stats:GetAttributeChangedSignal("isDead"):Connect(function()
						if stats:GetAttribute("isDead") == true then
							if structureLoopConnection then
								structureLoopConnection:Disconnect()
								structureLoopConnection = nil
							end
							-- ...
						end
					end)
				end
			end
		end
	end)
end

return sensorDetector
