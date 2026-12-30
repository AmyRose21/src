--[[
    BLAZE THE CAT · HEAT WAVE  (client side)

    Wired by blaze/init.luau. Pressing the slot while grounded (outside the cooldown and
    while the fire tornado is not active) asks the server for "heatWave" and waits for a
    release input: a left click on computer, a tap on the screen on mobile and the X
    (Playstation: square) button on gamepads; secondaryHud.bind / secondaryHud.hintText
    show the prompt. The release plays the heat wave animation, locks movement, sends
    "heatWaveAboutToRelease" and, at the animation's "release" marker, "releaseHeatWave"
    with the target position (the mouse hit, or 100 studs ahead of the root part on
    mobile). While a "heatWave" tagged part exists, every "exe" model of another team (or
    with a team-less side) that is not stunned and whose collision part enters the part's
    hitbox is reported once ("heatWaveTarget"). A "heatWaveTimer" child of the display
    folder drives the slot text; when it is destroyed the ability is cancelled.

    setHeatWave(...) arguments (from the call in blaze/init.luau):
      localStorage              Folder              PlayerGui.localStorage (waits for its "arrowBeam" child)
      mouse                     Mouse               local player's mouse (Button1Down on computer)
      displayFolder             Folder              displayPlayers.<player> (its "heatWaveTimer" child drives the slot text)
      cooldowns                 Folder              displayPlayers.<player>.cooldowns (local cooldown values)
      stats                     Folder              PlayerGui.stats (currentActiveDevice / canMove / canJump)
      character                 Model               the local player's character (own parts are ignored by the hitbox loop)
      humanoidRootPart          Part                character.HumanoidRootPart (mobile aim origin)
      humanoid                  Humanoid            character.Humanoid (FloorMaterial, AutoRotate, Died)
      animations                table               { heatWave = AnimationTrack }
      slots                     table               { heatWave = { regularSlot, mobileSlot }, fireTornado = {...} }
      abilitiesRemote           RemoteEvent         remotes.abilities (FireServer "heatWave" / "heatWaveAboutToRelease" / "setHeatWaveParticles" / "releaseHeatWave" / "heatWaveTarget" / "cancelHeatWave")
      shortcuts                 module              abilities/shortcuts (checkForCooldowns / secureLocalCooldowns / verifyTap)
      camera                    module              client camera module (activates / deactivates LookAtMouse and ShiftLock)
      clientReplication         ModuleScript        secondary/clientReplication folder (require(...).shortcuts.shakeScreen)
      collectionService         CollectionService   ("heatWave" tag signals; team / exe / stunned tags)
      runService                RunService           (RenderStepped hitbox loop)
      contextActionService      ContextActionService (BindActionAtPriority / UnbindAction "releaseHeatWave")
      userInputService          UserInputService    (TouchTapInWorld on touch devices)
      secondaryHud              Folder              hud.secondaryHud (bind / hintText)
      dataStorage               module              client dataStorage (requestAsset for the bind icons)

    Spanish comments of the decompiled file were translated to English.
]]
local heatWave = {}

function heatWave.setHeatWave(localStorage, mouse, displayFolder, cooldowns, stats, character, humanoidRootPart, humanoid, animations, slots, abilitiesRemote, shortcuts, camera, clientReplication, collectionService, runService, contextActionService, userInputService, secondaryHud, dataStorage)
	-- waits for the arrow beam to exist (the instance itself is never read)
	local _arrowBeam = localStorage:WaitForChild("arrowBeam")
	local hitTargets = {}
	local releaseConnection = nil
	local _heatWaveAddedConnection = nil
	local _displayFolderChildAddedConnection = nil
	local _diedConnection = nil
	local bindPrompt = secondaryHud:WaitForChild("bind")
	local hintText = secondaryHud:WaitForChild("hintText")

	function heatWave.heatWave(inputState)
		if inputState == Enum.UserInputState.Begin
			and humanoid.FloorMaterial ~= Enum.Material.Air
			and slots.fireTornado[1]:GetAttribute("active") == false
			and shortcuts.checkForCooldowns(cooldowns, "blazeHeatWaveCooldown") == false then
			shortcuts.secureLocalCooldowns(cooldowns, "blazeHeatWaveCooldown")
			heatWave.callHeatWave()
		end
	end

	function heatWave.callHeatWave()
		slots.heatWave[1]:SetAttribute("active", true)
		abilitiesRemote:FireServer("heatWave")
		if stats:GetAttribute("currentActiveDevice") == "computer" then
			camera.activateLookAtMouse()
			releaseConnection = mouse.Button1Down:Connect(function()
				heatWave.releaseHeatWave("releaseHeatWave", Enum.UserInputState.Begin)
			end)
			bindPrompt.Visible = true
			bindPrompt.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "click")
			return
		else
			camera.activateShiftLock()
			releaseConnection = userInputService.TouchTapInWorld:Connect(function(tapPosition, processed)
				if shortcuts.verifyTap(tapPosition, processed) ~= nil then
					heatWave.releaseHeatWave("releaseHeatWave", Enum.UserInputState.Begin, tapPosition)
				end
			end)
			contextActionService:BindActionAtPriority("releaseHeatWave", heatWave.releaseHeatWave, false, 2002, Enum.KeyCode.ButtonX)
			if stats:GetAttribute("currentActiveDevice") == "mobile" then
				hintText.Text = "TAP THE SCREEN"
				hintText.Visible = true
				return
			else
				bindPrompt.Visible = true
				if stats:GetAttribute("currentActiveDevice") == "xbox" then
					bindPrompt.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonX")
					return
				else
					if stats:GetAttribute("currentActiveDevice") == "playstation" then
						bindPrompt.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonSquare")
					end
					return
				end
			end
		end
	end

	-- BindAction handler shape: (actionName, inputState); the tap connection passes a third argument that is ignored
	function heatWave.releaseHeatWave(actionName, inputState)
		if actionName == "releaseHeatWave" and inputState == Enum.UserInputState.Begin then
			local outerFireMarkerConnection = nil
			local outerSwingMarkerConnection = nil
			local outerReleaseMarkerConnection = nil
			local outerPunchMarkerConnection = nil
			local outerStoppedConnection = nil
			if releaseConnection ~= nil then
				releaseConnection:Disconnect()
				releaseConnection = nil
			end
			bindPrompt.Visible = false
			hintText.Visible = false
			contextActionService:UnbindAction("releaseHeatWave")
			animations.heatWave:Play(0.2, nil, 1.2)

			camera.deactivateShiftLock()
			camera.deactivateLookAtMouse()
			stats:SetAttribute("canMove", false)
			stats:SetAttribute("canJump", false)

			-- [IMMOBILITY FIX] Disable rotation while the animation plays
			if humanoid then
				humanoid.AutoRotate = false
			end

			abilitiesRemote:FireServer("heatWaveAboutToRelease")

			outerFireMarkerConnection = animations.heatWave:GetMarkerReachedSignal("fire"):Connect(function()
				abilitiesRemote:FireServer("setHeatWaveParticles")
			end)
			outerSwingMarkerConnection = animations.heatWave:GetMarkerReachedSignal("swing"):Connect(function()
				abilitiesRemote:FireServer("setHeatWaveParticles", "swing")
			end)

			do
				-- scope copies made by the decompiler: the Stopped handler below disconnects
				-- these copies; the outer variables above are never read again
				local fireMarkerConnection, swingMarkerConnection, releaseMarkerConnection, punchMarkerConnection, stoppedConnection
					= outerFireMarkerConnection, outerSwingMarkerConnection, outerReleaseMarkerConnection,
						outerPunchMarkerConnection, outerStoppedConnection
				releaseMarkerConnection = animations.heatWave:GetMarkerReachedSignal("release"):Connect(function()
					-- [PERFECT AIM FIX] We capture the position exactly at the impact
					local targetPos = nil
					local playerMouse = game.Players.LocalPlayer:GetMouse()
					if stats:GetAttribute("currentActiveDevice") == "mobile" then
						targetPos = humanoidRootPart.CFrame.Position + humanoidRootPart.CFrame.LookVector * 100
					else
						if playerMouse and playerMouse.Hit then
							targetPos = playerMouse.Hit.Position
						end
					end

					local hrp = humanoid and humanoid.Parent and humanoid.Parent:FindFirstChild("HumanoidRootPart")
					if hrp and targetPos then
						local lookDir = Vector3.new(targetPos.X - hrp.Position.X, 0, targetPos.Z - hrp.Position.Z).Unit
						-- We pin Blaze staring firmly towards where she fired
						hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + lookDir)
					end

					-- We send the exact position to the server
					abilitiesRemote:FireServer("releaseHeatWave", targetPos)
					require(clientReplication.shortcuts).shakeScreen(6, 5, 10)

					-- [ENDLAG FIX] We give a 0.2 s movement penalty to make sure it does not glitch
					task.delay(0.2, function()
						stats:SetAttribute("canMove", true)
						stats:SetAttribute("canJump", true)
						if humanoid then
							humanoid.AutoRotate = true
						end
					end)
				end)

				punchMarkerConnection = animations.heatWave:GetMarkerReachedSignal("punch"):Connect(function()
					abilitiesRemote:FireServer("setHeatWaveParticles", "punch")
				end)

				stoppedConnection = animations.heatWave.Stopped:Connect(function()
					stoppedConnection:Disconnect()
					stoppedConnection = nil
					fireMarkerConnection:Disconnect()
					fireMarkerConnection = nil
					swingMarkerConnection:Disconnect()
					swingMarkerConnection = nil
					releaseMarkerConnection:Disconnect()
					releaseMarkerConnection = nil
					punchMarkerConnection:Disconnect()
					punchMarkerConnection = nil
					heatWave.cancelHeatWave()
				end)
			end
		end
	end

	function heatWave.cancelHeatWave()
		if releaseConnection ~= nil then
			releaseConnection:Disconnect()
			releaseConnection = nil
		end
		bindPrompt.Visible = false
		hintText.Visible = false
		slots.heatWave[1]:SetAttribute("active", false)
		camera.deactivateShiftLock()
		camera.deactivateLookAtMouse()
		stats:SetAttribute("canMove", true)
		stats:SetAttribute("canJump", true)
		slots.heatWave[1].abilityText.Text = ""
		contextActionService:UnbindAction("releaseHeatWave")
		abilitiesRemote:FireServer("cancelHeatWave")
	end
	_heatWaveAddedConnection = collectionService:GetInstanceAddedSignal("heatWave"):Connect(function(heatWavePart)
		local hitbox = heatWavePart:WaitForChild("hitbox")
		local ownTeam = collectionService:HasTag(character, "team1") and "team1"
			or collectionService:HasTag(character, "team2") and "team2" or nil
		local hitboxConnection = nil
		local removedConnection = nil
		hitboxConnection = runService.RenderStepped:Connect(function()
			local partsInHitbox = workspace:GetPartsInPart(hitbox)
			for _, part in pairs(partsInHitbox) do
				if part:IsDescendantOf(character) == false and part.Name == "collision" then
					local exeModel = part.Parent.Parent
					local targetTeam = collectionService:HasTag(exeModel, "team1") and "team1"
						or collectionService:HasTag(exeModel, "team2") and "team2" or nil
					if (ownTeam ~= targetTeam or ownTeam == nil or targetTeam == nil)
						and table.find(hitTargets, exeModel) == nil
						and collectionService:HasTag(exeModel, "exe")
						and not collectionService:HasTag(exeModel, "stunned") then
						table.insert(hitTargets, exeModel)
						abilitiesRemote:FireServer("heatWaveTarget", exeModel)
					end
				end
			end
		end)
		removedConnection = collectionService:GetInstanceRemovedSignal("heatWave"):Connect(function(removedPart)
			if heatWavePart == removedPart then
				removedConnection:Disconnect()
				removedConnection = nil
				hitboxConnection:Disconnect()
				hitboxConnection = nil
				table.clear(hitTargets)
			end
		end)
	end)
	_displayFolderChildAddedConnection = displayFolder.ChildAdded:Connect(function(child)
		if child.Name == "heatWaveTimer" then
			local outerTimerConnection = nil
			local outerDestroyingConnection = nil
			slots.heatWave[1].abilityText.Text = child.Value
			outerTimerConnection = child:GetPropertyChangedSignal("Value"):Connect(function()
				slots.heatWave[1].abilityText.Text = child.Value
			end)
			do
				-- scope copies made by the decompiler: the Destroying handler below disconnects
				-- these copies; the outer variables above are never read again
				local timerConnection, destroyingConnection = outerTimerConnection, outerDestroyingConnection
				destroyingConnection = child.Destroying:Connect(function()
					heatWave.cancelHeatWave()
					destroyingConnection:Disconnect()
					destroyingConnection = nil
					timerConnection:Disconnect()
					timerConnection = nil
				end)
			end
		end
	end)
	_diedConnection = humanoid.Died:Connect(function()
		contextActionService:UnbindAction("releaseHeatWave")
	end)
end

return heatWave
