--[[
    SILVER · ORB  (client side)

    Wires the "orb" ability slot. Pressing it asks the server for an orb ("orb"),
    plays the holding animation, locks the look / shift lock and binds the throw
    (left click / R2 on PC and consoles, a tap on mobile). After a successful grab
    the server fires "silverGrabSuccess" on the abilities remote, which switches to
    the EXE aiming mode and binds "ExecuteSilverThrow". The server's "orbTimer"
    child in the player's display folder drives the slot text and cancels the orb
    when it runs out. A mobile button ("switchOrb") toggles the orb crosshair.

    Two checks below test the "SilverHolding" tag on the CAMERA, not on the
    character; that is how the original is written (they never match) and it is
    kept as is. The Spanish comments of the original were translated to English.

    setOrb(...) arguments (from the real call site in silver/init.luau):
      currentCamera        Camera        workspace.CurrentCamera (origin of the mobile throw ray)
      stats                Folder        PlayerGui.stats ("currentActiveDevice" attribute)
      displayFolder        Folder        displayPlayers.<player> (ChildAdded "orbTimer")
      character            Model         the local player's character
      humanoid             Humanoid      (Died unbinds the actions)
      mouse                Mouse         (UnitRay / Button1Down)
      userInputService     UserInputService (TouchTapInWorld on mobile)
      contextActionService ContextActionService (BindActionAtPriority / UnbindAction)
      _                    CollectionService (unused here; the module gets its own reference below)
      abilitiesRemote      RemoteEvent   remotes.abilities (FireServer "orb" / "throwOrb" / "cancelOrb", OnClientEvent)
      slots                table         { orb = { regularSlot, mobileSlot }, barrier = {...}, ... }
      animations           table         { holdingOrb = Animation, orbThrow = Animation, ... }
      shortcuts            module        abilities/shortcuts (checkForCooldowns / verifyTap / requestRaycastParams)
      camera               module        client secondary/camera (look-at-mouse and shift lock helpers)
      dataStorage          module        client dataStorage (requestAsset "bindIcons")
      mobileButtons        module        client mobileButtons (createMobileButton)
      crosshair            module        client secondary/crosshair (createCrosshair / destroyAllCrosshairs)
      cooldowns            Folder        displayPlayers.<player>.cooldowns (local cooldown values)
      secondaryHud         Folder        hud.secondaryHud (actionText / hintText)
      clientReplication    ModuleScript  secondary/clientReplication (require(clientReplication.shortcuts))
      currentMap           Folder        hud.currentMap (passed to shortcuts.requestRaycastParams)
]]
local orb = {}
local CollectionService = game:GetService("CollectionService")

function orb.setOrb(currentCamera, stats, displayFolder, character, humanoid, mouse, userInputService, contextActionService, _, abilitiesRemote, slots, animations, shortcuts, camera, dataStorage, mobileButtons, crosshair, cooldowns, secondaryHud, clientReplication, currentMap)
	local switchOrbButton = mobileButtons.createMobileButton("switchOrb", "tailsCannonSwitch", "button4", false, nil, true)
	-- captured once here; throwOrb() reads this copy instead of the live attribute
	local activeDeviceAtSetup = stats:GetAttribute("currentActiveDevice")
	local middleFinger = character:WaitForChild("arm2"):WaitForChild("hand"):WaitForChild("hand2"):WaitForChild("middle")
	local actionText = secondaryHud:WaitForChild("actionText")
	local hintText = secondaryHud:WaitForChild("hintText")
	local orbThrown = false
	local switchButtonConnection = nil
	local throwConnection = nil
	switchOrbButton.button.message.Text = "SWITCH"

	-- [[!]] NEW STATE VARIABLE (DEBOUNCE) [[!]]
	local isPreparingThrow = false

	-- [[!]] CENTRALISED FUNCTION TO ENTER AIMING MODE (PHASE 2) [[!]]
	local function enterAimingMode()
		if isPreparingThrow then
			return -- avoids running twice
		end
		isPreparingThrow = true

		-- clear any bind of phase 1
		contextActionService:UnbindAction("throwOrb")

		-- 1. Visually active
		slots.orb[1]:SetAttribute("active", true)

		-- 2. RE-ENABLE AIMING MODE (Crosshair + ShiftLock)
		if stats:GetAttribute("currentActiveDevice") ~= "mobile" then
			actionText.Visible = true
			camera.activateLookAtMouse()

			-- [FIX 1] the crosshair is no longer created here on PC / consoles: it only exists on mobile

			if stats:GetAttribute("currentActiveDevice") == "computer" then
				actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "click")
			end

			slots.orb[1].abilityText.Text = "CLICK TO THROW!"
		else
			camera.activateShiftLock()
			switchOrbButton.button.message.Text = "THROW"
			switchOrbButton.Visible = true
			slots.orb[1].abilityText.Text = "TAP SCREEN!"
		end

		-- 3. EXE throw logic
		local function executeSilverThrow(action, state, input)
			if state == Enum.UserInputState.Begin then
				-- get the mouse / camera direction
				local ray = mouse.UnitRay
				if stats:GetAttribute("currentActiveDevice") == "mobile" then
					ray = Ray.new(currentCamera.CFrame.Position, currentCamera.CFrame.LookVector)
				end

				local rayParams = shortcuts.requestRaycastParams(currentMap)
				local result = workspace:Raycast(ray.Origin, ray.Direction * 250, rayParams)
				local targetPos = result and result.Position or (ray.Origin + ray.Direction * 250)

				abilitiesRemote:FireServer("throwOrb", targetPos)
				animations.orbThrow:Play(0.2)

				contextActionService:UnbindAction("ExecuteSilverThrow")
				orb.cancelOrb(true)
			end
		end

		-- [FIX CONTROLS] bind left click, R2 and also the "E" key
		contextActionService:BindActionAtPriority("ExecuteSilverThrow", executeSilverThrow, false, 3000, Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch, Enum.KeyCode.ButtonR2, Enum.KeyCode.E)
	end

	function orb.orb(inputState)
		if inputState == Enum.UserInputState.Begin then
			-- kept as in the original: the tag is tested on the CAMERA, so this never matches
			if currentCamera:HasTag("SilverHolding") then
				return
			end

			if shortcuts.checkForCooldowns(cooldowns, "silverOrbCooldown") == false then
				if slots.barrier[1]:GetAttribute("active") == false then
					shortcuts.secureLocalCooldowns(cooldowns, "silverOrbCooldown")
					orb.callOrb()
					return
				end
			elseif slots.orb[1]:GetAttribute("active") == true then
				orb.cancelOrb()
			end
		end
	end

	-- bound action handler for "cancelOrb" (Q / B)
	local function cancelOrbAction(actionName, inputState)
		if actionName == "cancelOrb" and inputState == Enum.UserInputState.Begin then
			orb.cancelOrb()
		end
	end

	function orb.callOrb()
		orbThrown = false
		abilitiesRemote:FireServer("orb")
		require(clientReplication.shortcuts).setOrbStartUpParticles(character, true)

		if stats:GetAttribute("currentActiveDevice") ~= "mobile" then
			actionText.Visible = true
			camera.activateLookAtMouse()
			if stats:GetAttribute("currentActiveDevice") == "computer" then
				actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "Q")
			elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
				actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonB")
			elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
				actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCircle")
			end
			throwConnection = mouse.Button1Down:Connect(function()
				orb.throwOrb("throwOrb", Enum.UserInputState.Begin)
			end)
		else
			switchOrbButton.Visible = true
			hintText.Visible = true
			if secondaryHud.Parent:FindFirstChild("crosshair") == nil then
				hintText.Text = "TAP TO THROW"
			else
				hintText.Text = "TAP TO THROW (AT CROSSHAIR)"
			end
			camera.activateShiftLock()
			switchButtonConnection = switchOrbButton.button.MouseButton1Click:Connect(function()
				if secondaryHud.Parent:FindFirstChild("crosshair") == nil then
					crosshair.createCrosshair("orbCrosshair")
					hintText.Text = "TAP TO THROW (AT CROSSHAIR)"
					return
				else
					crosshair.destroyAllCrosshairs()
					hintText.Text = "TAP TO THROW"
					return
				end
			end)
			throwConnection = userInputService.TouchTapInWorld:Connect(function(tapPosition, gameProcessed)
				if shortcuts.verifyTap(tapPosition, gameProcessed) ~= nil then
					orb.throwOrb("throwOrb", Enum.UserInputState.Begin, tapPosition)
				end
			end)
		end
		animations.holdingOrb:Play(0.2)
		slots.orb[1]:SetAttribute("active", true)
		contextActionService:BindActionAtPriority("throwOrb", orb.throwOrb, false, 2002, Enum.KeyCode.ButtonR2)
		contextActionService:BindActionAtPriority("cancelOrb", cancelOrbAction, false, 2002, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
	end

	function orb.throwOrb(actionName, inputState, inputObject)
		if actionName == "throwOrb" and inputState == Enum.UserInputState.Begin then
			local ray = nil
			local raycastParams = shortcuts.requestRaycastParams(currentMap)
			ray = if inputObject ~= nil and activeDeviceAtSetup == "mobile"
				then workspace.CurrentCamera:ViewportPointToRay(inputObject.X, inputObject.Y)
				else mouse.UnitRay
			local direction = ray.Direction * 200
			local fallbackRay = Ray.new(ray.Origin, direction)
			local result = workspace:Raycast(ray.Origin, direction, raycastParams)

			if result ~= nil then
				abilitiesRemote:FireServer("throwOrb", result.Position)
			else
				abilitiesRemote:FireServer("throwOrb", fallbackRay.Direction * 200)
			end
			animations.orbThrow:Play(0.2)
			orbThrown = true
			orb.cancelOrb(true)
		end
	end

	function orb.cancelOrb(isFired)
		middleFinger.charge.Enabled = false
		crosshair.destroyAllCrosshairs()
		switchOrbButton.Visible = false
		hintText.Visible = false
		actionText.Visible = false
		contextActionService:UnbindAction("throwOrb")
		contextActionService:UnbindAction("cancelOrb")
		contextActionService:UnbindAction("ExecuteSilverThrow")

		if not isFired then
			abilitiesRemote:FireServer("cancelOrb")
		end

		camera.deactivateLookAtMouse()
		camera.deactivateShiftLock()
		animations.holdingOrb:Stop(0.2)
		slots.orb[1]:SetAttribute("active", false)
		if throwConnection ~= nil then
			throwConnection:Disconnect()
			throwConnection = nil
		end
		if switchButtonConnection ~= nil then
			switchButtonConnection:Disconnect()
			switchButtonConnection = nil
		end

		isPreparingThrow = false

		-- [FIX 2 and 3] always force the text cleanup on cancel / release
		if slots.orb[1] then
			slots.orb[1].abilityText.Text = ""
		end
	end

	-- [[!]] NEW DIRECT REMOTE EVENT LISTENER [[!]]
	local replicationConnection = abilitiesRemote.OnClientEvent:Connect(function(eventName)
		if eventName == "silverGrabSuccess" then
			enterAimingMode()
		end
	end)

	-- kept as a fallback in case the event fails, but the event is faster
	-- (kept as in the original: like orb() above, this compares the tagged instance with the CAMERA)
	CollectionService:GetInstanceAddedSignal("SilverHolding"):Connect(function(char)
		if char == currentCamera then
			enterAimingMode()
		end
	end)

	CollectionService:GetInstanceRemovedSignal("SilverHolding"):Connect(function(char)
		if char == currentCamera then
			orb.cancelOrb(false)
		end
	end)

	-- NOTE: the original stores the next two connections and the Destroying connection further down
	-- in GLOBALS (no `local`); that is kept, only the names changed.
	orbTimerConnection = displayFolder.ChildAdded:Connect(function(orbTimer)
		if orbTimer.Name == "orbTimer" and orbTimer.Parent ~= nil then
			-- the second local is declared but never used in the original (the Destroying
			-- connection goes to the global orbTimerDestroyingConnection below)
			local valueConnection, _
			slots.orb[1].abilityText.Text = orbTimer.Value
			slots.orb[2].button.message.Text = "CANCEL (" .. orbTimer.Value .. ")"
			valueConnection = orbTimer:GetPropertyChangedSignal("Value"):Connect(function()
				slots.orb[1].abilityText.Text = orbTimer.Value
				slots.orb[2].button.message.Text = "CANCEL (" .. orbTimer.Value .. ")"
			end)
			orbTimerDestroyingConnection = orbTimer.Destroying:Connect(function()
				if orbTimerDestroyingConnection then
					orbTimerDestroyingConnection:Disconnect()
					orbTimerDestroyingConnection = nil
				end
				if valueConnection then
					valueConnection:Disconnect()
					valueConnection = nil
				end
				if not orbThrown then
					orb.cancelOrb()
				end
				slots.orb[1].abilityText.Text = ""
				slots.orb[2].button.message.Text = ""
			end)
		end
	end)
	diedConnection = humanoid.Died:Connect(function()
		contextActionService:UnbindAction("throwOrb")
		contextActionService:UnbindAction("cancelOrb")
		contextActionService:UnbindAction("ExecuteSilverThrow")
		if replicationConnection then
			replicationConnection:Disconnect()
		end
	end)
end

return orb
