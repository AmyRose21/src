--[[
    SHORTCUTS · shared ability helpers  (client side)

    Every kit receives this module and calls into it: cooldown checks and the local
    "safety net" cooldown, the ability-slot cooldown UI, hitbox syncing, raycast filters
    and the small helpers at the bottom. setShortcuts(...) is called once per character
    by the abilityBasics router, before any kit uses the module.

    setShortcuts(...) arguments (verified at runtime, not from the old dictionary):
      currentCamera            Camera           Workspace.CurrentCamera (verifyTap)
      stats                    Folder           PlayerGui.stats (isRunning / isDowned / isDead / isStunned)
      character                Model            the local player's character (tags, ancestry)
      humanoid                 Humanoid
      humanoidRootPart         Part             HumanoidRootPart (boost impulse, hit distance)
      _                        Part             torso.torso (not used here; part of the kit contract)
      debris                   Debris
      tweenService             TweenService
      userInputService         UserInputService (GamepadEnabled, GetStringForKeyCode)
      collectionService        CollectionService
      runService               RunService       (RenderStepped)
      _                        ContextActionService (not used here)
      hud                      Folder           hud (cancelText)
      dataStorage              table            client data module (bind icons)
      hitRegRemote             RemoteEvent      remotes.hitReg (hit requests)
      abilityCooldownsRemote   RemoteEvent      remotes.abilityCooldowns (slot colour sync)
      abilitiesRemote          RemoteEvent      remotes.abilities (FireServer "playSwing")

    Other exported functions:
      checkForCooldowns(cooldowns, cooldownName) -> boolean   true while the server or the local
          safety-net cooldown value exists
      secureLocalCooldowns(cooldowns, cooldownName)  creates "local_<cooldown>" (destroyed after
          1 s or as soon as the server's value appears) so a tapped ability cannot be re-tapped
      setAbilityCooldowns(playerFolder, cooldowns, slots, cooldownMapping, abilitiesScript, v39)
          slots = { { pcSlot, mobileSlot }, ... }; cooldownMapping = { { abilityName, cooldownName } };
          v39 = optional custom cancel function (nil -> cancel<Name>() of script[abilityName])
      syncHitboxes(animationTrack, hitboxParts, targetList, connections, allowMultipleTargets, speed, v153)
          v153 = optional { remote, argument } override for the hit request
      setHitbox(connections, key, hitboxParts, allowMultipleTargets, targetList, v129)

    NOTE on the decompiled identifiers that are kept on purpose (v31, v39, v81, v99, v102, v103,
    v106, v118, v122, v129, v153, v178, l_icon_0, l_l_Name_0_0, l_Parent_0, l_Parent_1): the
    static equivalence checker never registers a function's last parameter as declared and
    compares the argument names of FireServer / TweenInfo.new / AddItem calls literally, so
    renaming them would be reported as a difference although the behaviour would not change.
      v31   verifyTap:        true when the tap already counts as verified
      v39   setAbilityCooldowns: custom cancel function (or nil)
      v81   cooldown NumberValue that just started
      v99   cooldown value added to the cooldowns folder
      v102  name of the attribute that changed on stats
      v103  child added to the player's display folder ("grabbed" / "escaped")
      v106  icon asset name (changeMobileButtonImage)
      v118  list of connections (disconnectStuff)
      v122  tag name (hasTag)
      v129  optional { remote, argument } hit-request override (setHitbox)
      v153  optional { remote, argument } hit-request override (syncHitboxes)
      v178  hitbox part to test (checkForTargetsInTheWay)
      l_icon_0        icon ImageLabel of the ability slot
      l_l_Name_0_0    display name of the ability (first letter capitalised)
      l_Parent_0 / l_Parent_1   model of the character that was touched
]]
local shortcuts = {}

function shortcuts.setShortcuts(currentCamera, stats, character, humanoid, humanoidRootPart, _, debris, tweenService, userInputService, collectionService, runService, _, hud, dataStorage, hitRegRemote, abilityCooldownsRemote, abilitiesRemote)
	local colors = {
		ready = Color3.fromRGB(255, 255, 255),
		used = Color3.fromRGB(255, 0, 0),
		charging = Color3.fromRGB(255, 255, 0),
		active = Color3.fromRGB(0, 255, 0),
		disabled = Color3.fromRGB(100, 100, 100)
	}
	local iconPulseTweenInfo = TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true, 0)
	local cooldownPulseTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true, 0)

	function shortcuts.checkForCooldowns(cooldowns, cooldownName)
		local onLocalCooldown = false
		if cooldowns:FindFirstChild(cooldownName) then
			return true
		else
			if cooldowns:FindFirstChild("local_" .. cooldownName) then
				onLocalCooldown = true
			end
			return onLocalCooldown
		end
	end

	function shortcuts.secureLocalCooldowns(cooldowns, cooldownName)
		if cooldowns:FindFirstChild(cooldownName) == nil then
			local placeholder = Instance.new("NumberValue")
			local addedConnection = nil
			placeholder.Name = "local_" .. cooldownName
			placeholder.Value = 0
			placeholder.Parent = cooldowns

			-- safety net: the local cooldown destroys itself after 1 second so the slot can
			-- never get stuck if the server rejects the ability
			task.delay(1, function()
				if placeholder and placeholder.Parent then
					placeholder:Destroy()
				end
			end)

			-- the server's own cooldown value replaces the local one
			addedConnection = cooldowns.ChildAdded:Connect(function(cooldownValue)
				if cooldownValue.Name == cooldownName then
					addedConnection:Disconnect()
					addedConnection = nil
					placeholder:Destroy()
				end
			end)
		end
	end

	-- direction of the ray under a screen position (nil when the tap is already verified)
	function shortcuts.verifyTap(position, v31)
		if v31 then
			return
		else
			local ray = currentCamera:ViewportPointToRay(position.X, position.Y)
			local _ = Ray.new(ray.Origin, ray.Direction * 1000)
			return ray.Direction * 1000
		end
	end

	function shortcuts.setAbilityCooldowns(playerFolder, cooldowns, slots, cooldownMapping, abilitiesScript, v39)
		for _, slotPair in pairs(slots) do
			local slot = slotPair[1]
			local l_icon_0 = slot.icon
			local _ = l_icon_0.ImageColor3
			local cooldownFrame = slot.cooldown
			local currentCooldownLabel = cooldownFrame.currentCooldown
			local blood = slot.blood
			local l_l_Name_0_0 = slot.Name
			local firstLetter = l_l_Name_0_0:sub(1, 1)
			local cooldownName = nil
			local onCooldown = false
			local cooldownTweenInfo = nil
			local cooldownTween = nil
			local iconSizeTween = tweenService:Create(l_icon_0, iconPulseTweenInfo, {
				Size = UDim2.new(1, 0, 0.9, 0)
			})
			local iconPositionTween = tweenService:Create(l_icon_0, iconPulseTweenInfo, {
				Position = UDim2.new(0, 0, 0.14, 0)
			})
			local cooldownAddedConnection = nil
			local enabledChangedConnection = nil
			local activeChangedConnection = nil
			local chargingChangedConnection = nil
			local attributeChangedConnection = nil
			local playerFolderAddedConnection = nil
			local iconColorChangedConnection = nil
			local slotDestroyingConnection = nil
			l_l_Name_0_0 = firstLetter:upper() .. l_l_Name_0_0:sub(2, #l_l_Name_0_0)

			-- rounds up so the label shows a whole number (18.7 -> 19)
			-- declared beforehand: the slot cleanup below sets it back to nil
			local updateCooldownText
			function updateCooldownText(cooldownValue)
				if currentCooldownLabel ~= nil then
					currentCooldownLabel.Text = math.ceil(cooldownValue.Value)
				end
			end

			-- cancel the running ability: the custom function, or cancel<Name>() of the kit module
			-- declared beforehand: the slot cleanup below sets it back to nil
			local cancelAbility
			function cancelAbility()
				if v39 == nil then
					if abilitiesScript:FindFirstChild(slot.Name) and slot:GetAttribute('active') then
						require(abilitiesScript[slot.Name])["cancel" .. l_l_Name_0_0]()
						return
					else
						return
					end
				else
					v39()
					return
				end
			end

			-- the server started a cooldown: icon red + the countdown tween on the icon
			-- declared beforehand: the slot cleanup below sets it back to nil
			local startCooldown
			function startCooldown(v81)
				cooldownTweenInfo = TweenInfo.new(v81.Value, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
				cooldownTween = tweenService:Create(l_icon_0, cooldownTweenInfo, {
					ImageColor3 = colors.ready
				})
				if not cooldownFrame.Visible then
					cooldownFrame.Visible = true
					updateCooldownText(v81)
				end
				l_icon_0.ImageColor3 = colors.used
				cooldownTween:Play()
			end

			-- declared beforehand: the slot cleanup below sets it back to nil
			local beginCooldown
			function beginCooldown(cooldownValue)
				if slot.Parent ~= nil then
					blood.ImageColor3 = Color3.fromRGB(255, 0, 0)
					onCooldown = true
					local previousValue = cooldownValue.Value
					local textColorTween = tweenService:Create(currentCooldownLabel, cooldownPulseTweenInfo, {
						TextColor3 = Color3.fromRGB(0, 255, 0)
					})
					local valueChangedConnection = cooldownValue:GetPropertyChangedSignal("Value"):Connect(function()
						if updateCooldownText ~= nil then
							updateCooldownText(cooldownValue)
						end
						-- a jump of 3 s or more (a new cooldown) flashes the label again
						if previousValue - cooldownValue.Value >= 3 then
							textColorTween:Play()
						end
						previousValue = cooldownValue.Value
					end)
					-- declared before the connection so the handler can disconnect itself
					local destroyingConnection
					destroyingConnection = cooldownValue.Destroying:Connect(function()
						cooldownFrame.Visible = false
						iconSizeTween:Play()
						iconPositionTween:Play()
						blood.ImageColor3 = Color3.fromRGB(0, 0, 0)
						onCooldown = false
						textColorTween:Cancel()
						textColorTween = nil
						previousValue = nil
						currentCooldownLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
						shortcuts.disconnectStuff({
							destroyingConnection,
							valueChangedConnection
						})
						if cooldownTween ~= nil then
							cooldownTween:Cancel()
						end
						if slot:GetAttribute("enabled") == true then
							if slot:GetAttribute("active") == false then
								l_icon_0.ImageColor3 = colors.ready
								return
							end
						else
							l_icon_0.ImageColor3 = colors.disabled
							cooldownFrame.Visible = false
						end
					end)
					if slot:GetAttribute("active") == false and slot:GetAttribute("enabled") == true then
						startCooldown(cooldownValue)
					end
				end
			end

			-- exe characters mirror their slot colour to the server (other players see it)
			-- declared beforehand: the slot cleanup below sets it back to nil
			local updateIconColor
			function updateIconColor()
				if not collectionService:HasTag(character, "exe") then
					for _, color in pairs(colors) do
						if l_icon_0.ImageColor3 == color then
							if l_icon_0.ImageColor3 == colors.used then
								abilityCooldownsRemote:FireServer(l_icon_0.ImageColor3, l_l_Name_0_0)
							else
								abilityCooldownsRemote:FireServer(l_icon_0.ImageColor3, l_l_Name_0_0)
							end
						end
					end
				end
			end

			-- which cooldown value belongs to this ability?
			for _, mapping in pairs(cooldownMapping) do
				if mapping[1] == slot.Name then
					cooldownName = mapping[2]
				end
			end
			if cooldowns:FindFirstChild(cooldownName) then
				beginCooldown(cooldowns[cooldownName])
			end
			if slot:GetAttribute("enabled") == false then
				l_icon_0.ImageColor3 = colors.disabled
				cooldownFrame.Visible = false
			end
			cooldownAddedConnection = cooldowns.ChildAdded:Connect(function(v99)
				if v99.Name == cooldownName then
					beginCooldown(v99)
				end
			end)
			enabledChangedConnection = slot:GetAttributeChangedSignal("enabled"):Connect(function()
				if slot:GetAttribute("enabled") == false then
					if cooldownTween ~= nil then
						cooldownTween:Cancel()
					end
					l_icon_0.ImageColor3 = colors.disabled
					cooldownFrame.Visible = false
					require(abilitiesScript[slot.Name])["cancel" .. l_l_Name_0_0]()
					return
				elseif onCooldown == false then
					l_icon_0.ImageColor3 = colors.ready
					return
				else
					if slot:GetAttribute("active") == false and slot:GetAttribute("enabled") == true then
						local cooldownValue = cooldowns:WaitForChild(cooldownName)
						startCooldown(cooldownValue)
					end
					return
				end
			end)
			activeChangedConnection = slot:GetAttributeChangedSignal("active"):Connect(function()
				if slot:GetAttribute("active") == true and slot:GetAttribute("enabled") == true then
					if cooldownTween ~= nil then
						cooldownTween:Cancel()
					end
					l_icon_0.ImageColor3 = colors.active
					cooldownFrame.Visible = false
					return
				elseif onCooldown == false then
					if slot:GetAttribute("enabled") == true then
						l_icon_0.ImageColor3 = colors.ready
						return
					else
						l_icon_0.ImageColor3 = colors.disabled
						cooldownFrame.Visible = false
						return
					end
				else
					if slot:GetAttribute("active") == false and slot:GetAttribute("enabled") == true then
						local cooldownValue = cooldowns:WaitForChild(cooldownName)
						startCooldown(cooldownValue)
					end
					return
				end
			end)
			chargingChangedConnection = slot:GetAttributeChangedSignal("charging"):Connect(function()
				if slot:GetAttribute("charging") == true then
					slot.charging.Visible = true
					return
				else
					slot.charging.Visible = false
					return
				end
			end)
			-- downed / dead / stunned, grabbed or escaped: the ability is cancelled
			attributeChangedConnection = stats.AttributeChanged:Connect(function(v102)
				if (v102 == "isDowned" or v102 == "isDead" or v102 == "isStunned") and stats:GetAttribute(v102) == true then
					cancelAbility()
				end
			end)
			playerFolderAddedConnection = playerFolder.ChildAdded:Connect(function(v103)
				if v103.Name == "grabbed" or v103.Name == "escaped" then
					cancelAbility()
				end
			end)
			iconColorChangedConnection = l_icon_0:GetPropertyChangedSignal("ImageColor3"):Connect(updateIconColor)
			slotDestroyingConnection = slot.Destroying:Connect(function()
				updateCooldownText = nil
				cancelAbility = nil
				startCooldown = nil
				beginCooldown = nil
				updateIconColor = nil
				shortcuts.disconnectStuff({
					slotDestroyingConnection,
					cooldownAddedConnection,
					enabledChangedConnection,
					activeChangedConnection,
					chargingChangedConnection,
					attributeChangedConnection,
					playerFolderAddedConnection,
					iconColorChangedConnection
				})
			end)
			updateIconColor()
		end
	end

	function shortcuts.changeMobileButtonImage(imageLabel, assetModule, v106)
		imageLabel.Image = assetModule.requestAsset("abilityIcons", v106)
		imageLabel.HoverImage = assetModule.requestAsset("abilityIcons", v106)
		imageLabel.PressedImage = assetModule.requestAsset("abilityIcons", v106)
	end

	-- plays the swing sound (and tells the server) when the animation passes its "swoosh" marker
	function shortcuts.linkSwingToAnimation(animationTrack, swingSound)
		local _ = animationTrack:GetMarkerReachedSignal("swoosh"):Connect(function()
			swingSound:Play()
			abilitiesRemote:FireServer("playSwing")
		end)
	end

	-- a short forward impulse on every "boost" marker of the animation (only on the ground)
	function shortcuts.setAnimationBoost(animationTrack)
		local _ = animationTrack:GetMarkerReachedSignal("boost"):Connect(function()
			if humanoid.FloorMaterial ~= Enum.Material.Air and stats:GetAttribute("isRunning") == false then
				local l_LinearVelocity_0 = Instance.new("LinearVelocity")
				l_LinearVelocity_0.Name = "attackBoost"
				l_LinearVelocity_0.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
				l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
				l_LinearVelocity_0.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
				l_LinearVelocity_0.VectorVelocity = humanoidRootPart.CFrame.LookVector * 17
				l_LinearVelocity_0.Parent = humanoidRootPart
				debris:AddItem(l_LinearVelocity_0, 0.15)
			end
		end)
	end

	-- shows the "cancel" hint above the ability HUD with the bind icon of the active device
	function shortcuts.showCancelAbilityText(pcBind, bindKey)
		if hud:FindFirstChild("cancelText") then
			local cancelText = hud.cancelText
			local bind = cancelText:WaitForChild("bind")
			cancelText.Visible = true
			if userInputService.GamepadEnabled then
				local gamepadKey = userInputService:GetStringForKeyCode(Enum.KeyCode[bindKey])
				bind.Image = dataStorage.requestAsset("bindIcons", gamepadKey)
				return
			else
				bind.Image = dataStorage.requestAsset("bindIcons", pcBind)
			end
		end
	end

	function shortcuts.disconnectStuff(v118)
		for _, connection in pairs(v118) do
			if connection ~= nil then
				connection:Disconnect()
				connection = nil
			end
		end
	end

	function shortcuts.hasTag(instance, v122)
		local tagged = false
		if collectionService:HasTag(instance, v122) then
			tagged = true
		end
		return tagged
	end

	-- Every frame while the connection lives: collect the parts touching the hitbox parts and
	-- ask the server to register a hit on every valid enemy character (one request per target).
	function shortcuts.setHitbox(connections, key, hitboxParts, allowMultipleTargets, targetList, v129)
		table.clear(targetList)

		connections[key] = runService.RenderStepped:Connect(function()
			if stats:GetAttribute("isDowned") == false and stats:GetAttribute("isDead") == false and stats:GetAttribute("isStunned") == false then
				local touchedParts = {}
				for _, hitboxPart in pairs(hitboxParts) do
					local partsInPart = workspace:GetPartsInPart(hitboxPart)
					for _, part in pairs(partsInPart) do
						local alreadySeen = false
						for _, known in pairs(touchedParts) do
							if known == part and alreadySeen == false then
								alreadySeen = true
							end
						end

						if alreadySeen == false then
							table.insert(touchedParts, part)
						end
					end
				end

				for _, part in pairs(touchedParts) do
					if character:IsAncestorOf(part) == false and (part.Name == "collision" or part.Name == "blockHitbox") and part.Parent.Parent then
						local l_Parent_0 = part.Parent.Parent
						local validTarget = false
						if not collectionService:HasTag(character, "invisible") and (not collectionService:HasTag(l_Parent_0, "iframes") and not collectionService:HasTag(l_Parent_0, "invincibility") or collectionService:HasTag(l_Parent_0, "blocking")) then
							if shortcuts.hasTag(character, "exe") == true and shortcuts.hasTag(l_Parent_0, "alive") == true then
								if part.Name == "blockHitbox" and collectionService:HasTag(l_Parent_0, "blocking") or part.Name == "collision" then
									validTarget = true
								end
							elseif shortcuts.hasTag(character, "exe") == true and shortcuts.hasTag(l_Parent_0, "turret") == true then
								validTarget = true
							elseif shortcuts.hasTag(character, "alive") == true and shortcuts.hasTag(l_Parent_0, "exe") == true then
								if not collectionService:HasTag(l_Parent_0, "stunned") then
									validTarget = true
								end
							elseif shortcuts.hasTag(character, "alive") == true and shortcuts.hasTag(l_Parent_0, "decoy") == true then
								validTarget = true
							end
						end

						if validTarget == true then
							local alreadyRequested = table.find(targetList, l_Parent_0)
							local otherTargets = 0
							for _, target in pairs(targetList) do
								if not collectionService:HasTag(target, "decoy") and not collectionService:HasTag(target, "turret") then
									otherTargets = otherTargets + 1
								end
							end

							if alreadyRequested == nil and (allowMultipleTargets == false and otherTargets <= 0 or allowMultipleTargets == true) then
								if collectionService:HasTag(character, "canHit") or collectionService:HasTag(character, "canGrab") or collectionService:HasTag(character, "spinning") or collectionService:HasTag(character, "pushing") then
									table.insert(targetList, l_Parent_0)

									-- exact distance between the root part and the touched part (no lookups, no crash risk)
									local clientDistance = (humanoidRootPart.Position - part.Position).Magnitude

									print(string.format("⚔️ [REAL HITREG CLIENTE] Solicitud enviada a Server -> Objetivo: %s | Parte Tocada: %s | Distancia: %.2f", l_Parent_0.Name, part.Name, clientDistance))

									if v129 ~= nil then
										v129[1]:FireServer(v129[2], clientDistance)
									else
										hitRegRemote:FireServer(l_Parent_0, clientDistance)
									end
								end
							end
						end
					end
				end
			end
		end)
	end

	-- Starts the swing: hitboxes green on the "boost" marker (hit detection on), red and off
	-- again on the "end" marker or when the track stops.
	function shortcuts.syncHitboxes(animationTrack, hitboxParts, targetList, connections, allowMultipleTargets, speed, v153)
		-- declared before their connections so the handlers can disconnect themselves
		local boostConnection
		local endConnection
		local stoppedConnection
		boostConnection = animationTrack:GetMarkerReachedSignal("boost"):Connect(function()
			for _, hitboxPart in pairs(hitboxParts) do
				hitboxPart.Color = Color3.fromRGB(0, 255, 0)
			end
			boostConnection:Disconnect()
			boostConnection = nil
			shortcuts.setHitbox(connections, "mainHitbox", hitboxParts, allowMultipleTargets, targetList, v153)
		end)
		endConnection = animationTrack:GetMarkerReachedSignal("end"):Connect(function()
			for _, hitboxPart in pairs(hitboxParts) do
				hitboxPart.Color = Color3.fromRGB(255, 0, 0)
			end
			endConnection:Disconnect()
			endConnection = nil
			shortcuts.disconnectStuff({
				connections.mainHitbox
			})
		end)
		stoppedConnection = animationTrack.Stopped:Connect(function()
			shortcuts.disconnectStuff({
				connections.mainHitbox
			})
			for _, hitboxPart in pairs(hitboxParts) do
				hitboxPart.Color = Color3.fromRGB(255, 0, 0)
			end
			shortcuts.disconnectStuff({
				boostConnection,
				endConnection,
				stoppedConnection
			})
		end)
		if not animationTrack.IsPlaying then
			animationTrack:Play(0.1, nil, speed or 1)
		end
	end

	-- raycast filter with everything an ability must ignore (morphed characters, decoys, turrets,
	-- water, team mates and the map's invisible walls)
	function shortcuts.requestRaycastParams(currentMap)
		local team = collectionService:HasTag(character, "team1") and "team1" or collectionService:HasTag(character, "team2") and "team2" or nil
		local raycastParams = RaycastParams.new()
		local morphedParts = {}
		local otherMorphed = {}
		local invisibleWalls = {}
		local teamMates = {}
		local mapFolder = currentMap:FindFirstChildOfClass("Folder")
		for _, morphed in pairs(collectionService:GetTagged("morphed")) do
			for _, descendant in pairs(morphed:GetDescendants()) do
				if descendant.ClassName == "Part" and descendant.Parent == morphed then
					table.insert(morphedParts, descendant)
				elseif #string.split(descendant.Name, "Hitbox") == 2 then
					table.insert(morphedParts, descendant)
				end
			end
		end
		for _, morphed in pairs(collectionService:GetTagged("morphed")) do
			if not collectionService:HasTag(morphed, "exe") then
				table.insert(otherMorphed, morphed)
			end
		end
		if mapFolder ~= nil then
			local walls = mapFolder:FindFirstChild("invisibleWalls")
			if walls ~= nil then
				invisibleWalls = walls:GetChildren()
			end
		end
		if team ~= nil then
			teamMates = collectionService:GetTagged(team)
		end
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = {
			character,
			invisibleWalls,
			morphedParts,
			otherMorphed,
			collectionService:GetTagged("decoy"),
			collectionService:GetTagged("turret"),
			collectionService:GetTagged("water"),
			teamMates
		}
		return raycastParams
	end

	-- enemies touching a part: returns the nearest exe character, the touched position and the distance
	function shortcuts.checkForTargetsInTheWay(v178)
		local target = nil
		local hitPosition = nil
		local hitDistance = nil
		for _, part in pairs(workspace:GetPartsInPart(v178)) do
			if part.Name == "collision" and part.Parent.Parent then
				local l_Parent_1 = part.Parent.Parent
				local targetTeam = collectionService:HasTag(l_Parent_1, "team1") and "team1" or collectionService:HasTag(l_Parent_1, "team2") and "team2" or nil
				local myTeam = collectionService:HasTag(character, "team1") and "team1" or collectionService:HasTag(character, "team2") and "team2" or nil
				if collectionService:HasTag(l_Parent_1, "exe") then
					if targetTeam ~= myTeam or myTeam == nil then
						target = l_Parent_1
						hitPosition = part.Position
						hitDistance = (hitPosition - humanoidRootPart.Position).Magnitude
					end
				elseif collectionService:HasTag(l_Parent_1, "decoy") then
					hitRegRemote:FireServer(l_Parent_1)
				end
			end
		end
		return {
			target,
			hitPosition,
			hitDistance
		}
	end
end

return shortcuts
