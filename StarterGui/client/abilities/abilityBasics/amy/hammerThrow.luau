--!nocheck
--[[
    AMY ROSE · HAMMER THROW  (client side)

    Amy's hammer throw plus the whole "hammer lost / picked up" HUD flow. Pressing the slot on
    the ground starts the throw: regular Amy plays the throw loop and the mouse, a tap or the
    gamepad button releases the hammer along a ray ("throwHammer" with the hit position or the
    ray direction); Spectr Amy freezes the throw animation at its "freeze" marker and aims.
    While the hammer is gone the server sends "clearAbilities" and this module rebuilds the HUD
    without the hammer moves (roll, boost and the custom loadout slots); "resetAbilities" puts
    the full kit back. Picking the hammer up is bound to F / ButtonX ("pickUpHammer") while a
    "<player>'s projectile" exists.

    setHammerThrow(...) arguments (verified at runtime):
      camera               Camera       workspace.CurrentCamera (not used)
      mouse                Mouse        LocalPlayer.Mouse (Button1Down, UnitRay)
      abilitiesModule      ModuleScript the abilities module (createAbility / setupAbilitySlot / cloudData)
      abilitiesGui         ScreenGui    hud.abilities (abilitiesScreen.regular / .mobile are cleared and rebuilt)
      character            Model        the local player's character (its Name builds the projectile tag)
      hrp                  Part         HumanoidRootPart (distance to the dropped hammer)
      humanoid             Humanoid     (Died)
      torsoPart            Part         character.torso.torso (not used)
      runService           RunService   Stepped (pick-up range check)
      contextActionService ContextActionService ("throw" / "pickUpHammer" binds)
      collectionService    CollectionService ("<player>'s projectile" tag)
      userInputService     UserInputService (TouchTapInWorld)
      stats                Folder       PlayerGui.stats (currentActiveDevice, canRun / canJump, isDead)
      displayFolder        Folder       displayPlayers.<player>
      cooldowns            Folder       displayPlayers.<player>.cooldowns ("amyHammerThrowCooldown")
      cameraModule         table        secondary/camera module (shift lock / look at mouse)
      mobileButtons        table        mobileButtons module (createMobileButton)
      shortcuts            table        abilities/shortcuts (cooldowns, verifyTap, disconnectStuff, setAbilityCooldowns)
      abilitiesRemote      RemoteEvent  remotes.abilities (FireServer "hammerThrow" / "throwHammer" / "cancelHammerThrow" / "pickUpHammer")
      cooldownList         table        { { "hammerAttack", "amyHammerAttackCooldown" }, ... }
      slots                table        { hammerThrow = { regularSlot, mobileSlot }, ... } (refreshed through updateAbilityTable)
      animations           table        animation tracks (hammerThrow, hammerThrowLoop)
      secondaryHud         Folder       hud.secondaryHud (actionText / hintText)
      currentMap           Folder       hud.currentMap (never read: re-resolved from workspace.game.currentMap below)
      (unused)             Folder       localStorage.particlesStorage (never read: replaced by a fresh require of secondary.crosshair)
      (unused)             table        crosshair module (never read: replaced by a fresh require of dataStorage)
]]
local hammerThrow = {} -- the functions and the Spectr freeze connections are attached below
local amyBoostModule = require(script.Parent:WaitForChild("amyBoost"))
local function debugLog(msg)
	warn("[HAMMER THROW DEBUG]: " .. tostring(msg))
end

local isAimingThrow = false

function hammerThrow.updateAbilityTable(newTable)
end

function hammerThrow.setHammerThrow(_, mouse, abilitiesModule, abilitiesGui, character, hrp, humanoid, _, runService, contextActionService, collectionService, userInputService, stats, displayFolder, cooldowns, cameraModule, mobileButtons, shortcuts, abilitiesRemote, cooldownList, slots, animations, secondaryHud, _, _, _)
	local clientFolder = game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("client")
	-- the last three parameters are never read: the kit resolves the modules and the map itself
	local dataStorage = require(clientFolder:WaitForChild("dataStorage"))
	local crosshair = require(clientFolder:WaitForChild("secondary"):WaitForChild("crosshair"))
	local currentMap = workspace:WaitForChild("game"):WaitForChild("currentMap")
	local abilitiesScreen = abilitiesGui:WaitForChild("abilitiesScreen")
	local switchButton = mobileButtons.createMobileButton("switchThrow", "tailsCannonSwitch", "button4", false, nil, true)
	local defaultBindImage = slots.hammerThrow[1].bind.Image
	local actionText = secondaryHud:WaitForChild("actionText")
	local hintText = secondaryHud:WaitForChild("hintText")
	local switchButtonConnection = nil
	local throwInputConnection = nil

	-- the pick-up button and its handler are kept so the key can be bound again after a revive
	local pickUpHammerBtn = nil
	local pickUpHammerFunc = nil

	-- hammerThrow (init) calls this with the rebuilt slot table
	function hammerThrow.updateAbilityTable(newTable)
		slots = newTable
	end

	-- removes the purple highlight from every live hammer projectile
	local function removeProjectileHighlights()
		for _, projectile in pairs(collectionService:GetTagged(character.Name .. "'s projectile")) do
			if projectile:FindFirstChildOfClass("Highlight") then
				projectile:FindFirstChildOfClass("Highlight"):Destroy()
			end
		end
	end

	-- shows or hides everything the aiming state needs (binds, hints, camera locks)
	local function handleAimingUI(isActive)
		if isActive then
			slots.hammerThrow[1]:SetAttribute("active", true)
			stats:SetAttribute("enableHeadRotation", false)
			stats:SetAttribute("canRun", false)
			stats:SetAttribute("canJump", false)
			task.delay(0.5, function()
				local isAmySpectr = (game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:HasTag("amyspectr")) or false
				-- Spectr aims until cancelled, everyone else aims while the loop plays
				local stillPlaying = isAmySpectr and isAimingThrow or animations.hammerThrowLoop.IsPlaying
				if stillPlaying then
					if slots.hammerThrow[2] then
						slots.hammerThrow[2].button.message.Text = "CANCEL"
					end
					if stats:GetAttribute("currentActiveDevice") == "computer" then
						slots.hammerThrow[1].bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "click")
					elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
						slots.hammerThrow[1].bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonRT")
					elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
						slots.hammerThrow[1].bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonR2")
					end

					-- the mobile switch button is recreated when it was removed
					if switchButton.Parent == nil then
						switchButton = mobileButtons.createMobileButton("switchThrow", "tailsCannonSwitch", "button4", false, nil, true)
					end
					switchButton.button.message.Text = "SWITCH"

					-- the switch toggles between throwing straight ahead and throwing at the crosshair
					if switchButtonConnection then switchButtonConnection:Disconnect() end
					switchButtonConnection = switchButton.button.MouseButton1Click:Connect(function()
						if secondaryHud.Parent:FindFirstChild("crosshair") == nil then
							crosshair.createCrosshair("hammerThrowCrosshair")
							hintText.Text = "TAP TO SHOOT (AT CROSSHAIR)"
						else
							crosshair.destroyAllCrosshairs()
							hintText.Text = "TAP TO SHOOT"
						end
					end)

					if stats:GetAttribute("currentActiveDevice") == "computer" then
						actionText.Visible = true
						actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "Q")
					elseif stats:GetAttribute("currentActiveDevice") == "xbox" or stats:GetAttribute("currentActiveDevice") == "playstation" then
						actionText.Visible = true
						if stats:GetAttribute("currentActiveDevice") == "xbox" then
							actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonB")
						elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
							actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCircle")
						end
					elseif stats:GetAttribute("currentActiveDevice") == "mobile" then
						hintText.Visible = true
						switchButton.Visible = true
						if secondaryHud.Parent:FindFirstChild("crosshair") == nil then
							hintText.Text = "TAP TO THROW HAMMER"
						else
							hintText.Text = "TAP TO THROW HAMMER (AT CROSSHAIR)"
						end
					end

					if stats:GetAttribute("currentActiveDevice") == "mobile" then
						cameraModule.activateShiftLock()
					elseif stats:GetAttribute("currentActiveDevice") == "xbox" or stats:GetAttribute("currentActiveDevice") == "playstation" then
						cameraModule.activateShiftLock()
					elseif stats:GetAttribute("currentActiveDevice") == "computer" then
						cameraModule.activateLookAtMouse()
					end

					-- the release input: mouse, R2 or a tap on the screen
					if stats:GetAttribute("currentActiveDevice") == "computer" then
						if throwInputConnection then throwInputConnection:Disconnect() end
						throwInputConnection = mouse.Button1Down:Connect(function()
							hammerThrow.throwBind("throw", Enum.UserInputState.Begin)
						end)
					elseif stats:GetAttribute("currentActiveDevice") == "xbox" or stats:GetAttribute("currentActiveDevice") == "playstation" then
						contextActionService:BindActionAtPriority("throw", hammerThrow.throwBind, false, 2002, Enum.KeyCode.ButtonR2)
					elseif stats:GetAttribute("currentActiveDevice") == "mobile" then
						if throwInputConnection then throwInputConnection:Disconnect() end
						throwInputConnection = userInputService.TouchTapInWorld:Connect(function(tapPosition, processedByUI)
							if shortcuts.verifyTap(tapPosition, processedByUI) ~= nil then
								hammerThrow.throwBind("throw", Enum.UserInputState.Begin, tapPosition)
							end
						end)
					end
				end
			end)
		else
			-- gives the movement back and hides the UI
			if slots.hammerThrow[1] then slots.hammerThrow[1]:SetAttribute("active", false) end
			if stats then stats:SetAttribute("enableHeadRotation", true) end
			if slots.hammerThrow[2] then slots.hammerThrow[2].button.message.Text = "" end
			if actionText then actionText.Visible = false end
			if hintText then hintText.Visible = false end
			if switchButton then switchButton.Visible = false end
			if cameraModule then
				cameraModule.deactivateLookAtMouse()
				cameraModule.deactivateShiftLock()
			end
			shortcuts.disconnectStuff({
				throwInputConnection,
				switchButtonConnection
			})
			throwInputConnection = nil
			switchButtonConnection = nil
			if stats then
				stats:SetAttribute("canRun", true)
				stats:SetAttribute("canJump", true)
			end
		end
	end

	function hammerThrow.hammerThrow(inputState) -- inputState = UserInputState of the bound action
		if inputState == Enum.UserInputState.Begin and slots.hammerAttack[1]:GetAttribute("active") == false and slots.hammerSpin[1]:GetAttribute("active") == false then
			local isAmySpectr = (game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:HasTag("amyspectr")) or false
			local isPlaying = isAmySpectr and isAimingThrow or animations.hammerThrowLoop.IsPlaying

			-- on the ground: start the throw; while already aiming or spinning: cancel it
			if humanoid.FloorMaterial ~= Enum.Material.Air and not isPlaying and shortcuts.checkForCooldowns(cooldowns, "amyHammerThrowCooldown") == false then
				hammerThrow.callHammerThrow()
				shortcuts.secureLocalCooldowns(cooldowns, "amyHammerThrowCooldown")
				abilitiesRemote:FireServer("hammerThrow")
				return
			elseif isPlaying then
				hammerThrow.cancelHammerThrow()
			end
		end
	end

	function hammerThrow.callHammerThrow()
		local isAmySpectr = (game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:HasTag("amyspectr")) or false
		if isAmySpectr then
			-- Spectr: play the throw up to its freeze marker and hold that pose
			isAimingThrow = true
			animations.hammerThrow:Play(0.1)
			local function onFreeze()
				if isAimingThrow then
					animations.hammerThrow:AdjustSpeed(0)
				end
			end
			if hammerThrow.spectrFreezeConn then hammerThrow.spectrFreezeConn:Disconnect() end
			if hammerThrow.spectrFreezeConn2 then hammerThrow.spectrFreezeConn2:Disconnect() end
			hammerThrow.spectrFreezeConn = animations.hammerThrow:GetMarkerReachedSignal("freeze"):Connect(onFreeze)
			hammerThrow.spectrFreezeConn2 = animations.hammerThrow:GetMarkerReachedSignal("Freeze"):Connect(onFreeze)
			handleAimingUI(true)
		else
			animations.hammerThrowLoop:Play(0.25)
		end
	end

	function hammerThrow.cancelHammerThrow()
		contextActionService:UnbindAction("throw")
		if slots.hammerThrow[1] then slots.hammerThrow[1].bind.Image = defaultBindImage end
		crosshair.destroyAllCrosshairs()
		local isAmySpectr = (game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:HasTag("amyspectr")) or false
		if isAmySpectr then
			isAimingThrow = false
			if hammerThrow.spectrFreezeConn then
				hammerThrow.spectrFreezeConn:Disconnect()
				hammerThrow.spectrFreezeConn = nil
			end
			if hammerThrow.spectrFreezeConn2 then
				hammerThrow.spectrFreezeConn2:Disconnect()
				hammerThrow.spectrFreezeConn2 = nil
			end
			animations.hammerThrow:Stop(0.2)
		else
			animations.hammerThrowLoop:Stop(0.2, nil, 0.8)
		end
		handleAimingUI(false) -- gives the movement back in both cases
		abilitiesRemote:FireServer("cancelHammerThrow")
	end

	-- bound to the "throw" action: releases the hammer
	function hammerThrow.throwBind(actionName, inputState, tapPosition) -- tapPosition = position of the tap that released the throw (mobile)
		if actionName == "throw" and inputState == Enum.UserInputState.Begin then
			handleAimingUI(false) -- gives the movement back as soon as the hammer is thrown
			local isAmySpectr = (game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:HasTag("amyspectr")) or false
			if isAmySpectr then
				isAimingThrow = false
				if hammerThrow.spectrFreezeConn then
					hammerThrow.spectrFreezeConn:Disconnect()
					hammerThrow.spectrFreezeConn = nil
				end
				if hammerThrow.spectrFreezeConn2 then
					hammerThrow.spectrFreezeConn2:Disconnect()
					hammerThrow.spectrFreezeConn2 = nil
				end
			else
				animations.hammerThrowLoop:Stop(0.2)
				if not isAmySpectr then animations.hammerThrow:Stop() end
			end

			contextActionService:UnbindAction("throw")

			-- the throw ray: from the camera through the mouse, or through the tap on mobile
			local ray = nil
			local rayParams = shortcuts.requestRaycastParams(currentMap)
			ray = if tapPosition ~= nil and stats:GetAttribute("currentActiveDevice") == "mobile" then workspace.CurrentCamera:ViewportPointToRay(tapPosition.X, tapPosition.Y) else mouse.UnitRay
			local rayDirection = ray.Direction * 200
			local throwRay = Ray.new(ray.Origin, rayDirection)
			local raycastResult = workspace:Raycast(ray.Origin, rayDirection, rayParams) -- raycast result
			-- a crosshair on screen overrides the mouse: throw at its centre
			local hudParent = secondaryHud.Parent
			local currentCamera = workspace.CurrentCamera
			if hudParent:FindFirstChild("crosshair") then
				local crosshairFrame = hudParent.crosshair
				local crosshairPosition = crosshairFrame.AbsolutePosition
				local halfWidth = crosshairFrame.AbsoluteSize.X / 2
				local halfHeight = crosshairFrame.AbsoluteSize.Y / 2
				local screenRay = currentCamera:ScreenPointToRay(crosshairPosition.X + halfWidth, crosshairPosition.Y + halfHeight)
				local screenRayRay = Ray.new(screenRay.Origin, screenRay.Direction * 200)
				ray = screenRay
				rayDirection = ray.Direction * 200
				throwRay = screenRayRay
				raycastResult = workspace:Raycast(ray.Origin, rayDirection, rayParams)
			end
			if raycastResult ~= nil then
				abilitiesRemote:FireServer("throwHammer", raycastResult.Position)
			else
				abilitiesRemote:FireServer("throwHammer", throwRay.Direction * 200)
			end

			if isAmySpectr then
				animations.hammerThrow:AdjustSpeed(1)
			else
				animations.hammerThrow:Play(0.2)
			end
		end
	end

	-- regular Amy: the aiming UI follows the throw loop animation
	animations.hammerThrowLoop.Changed:Connect(function()
		local isAmySpectr = (game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:HasTag("amyspectr")) or false
		if not isAmySpectr then
			if animations.hammerThrowLoop.IsPlaying then
				handleAimingUI(true)
			else
				hammerThrow.cancelHammerThrow()
			end
		end
	end)

	-- the first projectile (the dropped hammer) shows the pick-up prompt
	collectionService:GetInstanceAddedSignal(character.Name .. "'s projectile"):Connect(function(projectile)
		if #collectionService:GetTagged(character.Name .. "'s projectile") == 1 then
			local pickUpSlot = require(abilitiesModule).createAbility("pickUpHammer", "F", "ButtonX", "amyPickUpHammer", false, "empty", true, nil, nil)
			local hammerLostSlot = require(abilitiesModule).createAbility("hammerLost", "F", "ButtonX", "amyHammerAttack", false, "empty", true, false, false)
			local highlight = Instance.new("Highlight")
			local pickUpClickConnection = nil
			local pickUpRangeConnection = nil
			local pickUpDestroyConnection = nil
			local pickUpRangeCheckRunning = false
			local activePickUpHandler = nil
			hammerLostSlot[1].Visible = false
			hammerLostSlot[1].icon.ImageColor3 = Color3.fromRGB(150, 150, 150)
			hammerLostSlot[1]:SetAttribute("enabled", false)
			hammerLostSlot[1].disabled.Visible = true
			hammerLostSlot[1].abilityName.Visible = false
			hammerLostSlot[1].bind.Visible = false
			hammerLostSlot[1].bindBackground.Visible = false
			hammerLostSlot[1].blood.ImageColor3 = Color3.fromRGB(255, 0, 0)
			hammerLostSlot[2].disabled.Visible = true
			hammerLostSlot[2].button.ImageColor3 = Color3.fromRGB(150, 150, 150)
			hammerLostSlot[2].abilityName.Visible = false
			hammerLostSlot[2].blood.ImageColor3 = Color3.fromRGB(255, 0, 0)
			highlight.OutlineColor = Color3.fromRGB(255, 170, 255)
			highlight.FillColor = Color3.fromRGB(255, 0, 255)
			highlight.FillTransparency = 0.3
			highlight.Parent = projectile

			pickUpHammerBtn = pickUpSlot
			pickUpHammerFunc = function(actionName, inputState)
				if actionName == "pickUpHammer" and inputState == Enum.UserInputState.Begin then
					-- the prompt is only visible close to the hammer, but Prime / Super Amy can call it from anywhere
					if pickUpSlot[1].Visible == true then
						abilitiesRemote:FireServer("pickUpHammer")
					else
						local character = game.Players.LocalPlayer.Character
						if character and (character:GetAttribute("IsAmyPrime") or character:GetAttribute("IsSuperForm")) then
							abilitiesRemote:FireServer("pickUpHammer")
						end
					end
				end
			end
			activePickUpHandler = pickUpHammerFunc

			contextActionService:BindActionAtPriority("pickUpHammer", activePickUpHandler, false, 2001, Enum.KeyCode.F, Enum.KeyCode.ButtonX)

			pickUpClickConnection = pickUpSlot[2].button.MouseButton1Click:Connect(function()
				if activePickUpHandler ~= nil then
					activePickUpHandler("pickUpHammer", Enum.UserInputState.Begin)
					return
				else
					return
				end
			end)
			-- the pick-up prompt is only visible within 8 studs of the hammer (always for Prime / Super Amy)
			pickUpRangeConnection = runService.Stepped:Connect(function()
				if pickUpRangeCheckRunning == false then
					pickUpRangeCheckRunning = true
					if projectile.PrimaryPart ~= nil then
						local isSuper = false
						local character = game.Players.LocalPlayer.Character
						if character and (character:GetAttribute("IsAmyPrime") or character:GetAttribute("IsSuperForm")) then
							isSuper = true
						end
						if isSuper or math.round((hrp.Position - projectile.PrimaryPart.Position).Magnitude) <= 8 then
							pickUpSlot[1].Visible = true
						else
							pickUpSlot[1].Visible = false
						end
					else
						pickUpRangeConnection:Disconnect()
						pickUpRangeConnection = nil
						hammerLostSlot[1].Visible = true
					end
					task.wait(0.1)
					pickUpRangeCheckRunning = false
				end
			end)
			pickUpDestroyConnection = projectile.Destroying:Connect(function()
				shortcuts.disconnectStuff({
					pickUpDestroyConnection,
					pickUpRangeConnection,
					pickUpClickConnection
				})
				activePickUpHandler = nil
			end)
		end
	end)

	-- the server drives the HUD rebuild when the hammer is lost or comes back
	abilitiesRemote.OnClientEvent:Connect(function(serverAction) -- serverAction = action sent by the server
		if serverAction == "clearAbilities" then
			debugLog("ESTADO: clearAbilities (Martillo lanzado)")
			abilitiesScreen.regular:ClearAllChildren()
			abilitiesScreen.mobile:ClearAllChildren()
			task.wait()
			if amyBoostModule and amyBoostModule.resetState then
				amyBoostModule.resetState()
			end
			local cloudData = require(abilitiesModule).cloudData or {}
			require(abilitiesModule).setupAbilitySlot("amy", "Slot2", "roll", "E", "ButtonR2", "amyRoll")
			local customQ = cloudData["Loadout_amy_Slot3"] or "Nativa"
			if customQ ~= "Nativa" then
				require(abilitiesModule).setupAbilitySlot("amy", "Slot3", "dummyQ", "Q", "ButtonB", "amyHammerThrow")
			end
			local customC = cloudData["Loadout_amy_Slot4"] or "Nativa"
			if customC == "Nativa" then
				require(abilitiesModule).createAbility("amyBoost", "C", "ButtonL1", "amySpeedBoost", false, function(action, state)
					if amyBoostModule then amyBoostModule.amyBoost(state) end
				end, true)
			else
				require(abilitiesModule).setupAbilitySlot("amy", "Slot4", "dummyC", "C", "ButtonL1", "amySpeedBoost")
			end
			cooldownList = {}
			slots = {}
			local function registerActiveSlot(name)
				if abilitiesScreen.regular:FindFirstChild(name) then
					slots[name] = {
						abilitiesScreen.regular:WaitForChild(name),
						abilitiesScreen.mobile:WaitForChild(name)
					}
				end
			end
			registerActiveSlot("roll")
			registerActiveSlot("amyBoost")
			registerActiveSlot("dummyQ")
			registerActiveSlot("dummyC")
			if slots.roll then require(script.Parent.roll).updateAbilityTable(slots) end
			if amyBoostModule then amyBoostModule.updateAbilityTable(slots) end
			hammerThrow.updateAbilityTable(slots)
			return
		elseif serverAction == "resetAbilities" then
			debugLog("ESTADO: resetAbilities (Martillo recogido)")
			abilitiesScreen.regular:ClearAllChildren()
			abilitiesScreen.mobile:ClearAllChildren()
			task.wait()
			if amyBoostModule and amyBoostModule.resetState then
				amyBoostModule.resetState()
			end
			require(abilitiesModule).createAbility("hammerAttack", "F", "ButtonR2", "amyHammerAttack", false, nil, true)
			require(abilitiesModule).createAbility("hammerSpin", "E", "ButtonX", "amyHammerSpin", false, nil, true)
			require(abilitiesModule).createAbility("hammerThrow", "Q", "ButtonB", "amyHammerThrow", false, nil, true)
			require(abilitiesModule).createAbility("amyBoost", "C", "ButtonL1", "amySpeedBoost", false, function(action, state)
				if amyBoostModule then amyBoostModule.amyBoost(state) end
			end, true)
			cooldownList = {
				{ "hammerAttack", "amyHammerAttackCooldown" },
				{ "hammerSpin", "amyHammerSpinCooldown" },
				{ "hammerThrow", "amyHammerThrowCooldown" },
				{ "amyBoost", "amyBoostCooldown" }
			}
			slots = require(script.Parent).updateAbilitiesTable()
			if not slots.amyBoost then
				slots.amyBoost = {
					abilitiesScreen.regular:WaitForChild("amyBoost"),
					abilitiesScreen.mobile:WaitForChild("amyBoost")
				}
			end
			require(script.Parent.hammerAttack).updateAbilityTable(slots)
			require(script.Parent.hammerSpin).updateAbilityTable(slots)
			require(script.Parent.roll).updateAbilityTable(slots)
			if amyBoostModule then amyBoostModule.updateAbilityTable(slots) end
			hammerThrow.updateAbilityTable(slots)
			shortcuts.setAbilityCooldowns(displayFolder, cooldowns, slots, cooldownList, script.Parent, nil)
		end
	end)

	-- the server action and projectile connections stay alive through death (a broken HUD and
	-- endless hammers otherwise); dying only drops the binds, a revive binds the pick-up key again
	stats:GetAttributeChangedSignal("isDead"):Connect(function()
		if stats:GetAttribute("isDead") == true then
			removeProjectileHighlights()
			contextActionService:UnbindAction("throw")
			contextActionService:UnbindAction("pickUpHammer")
		elseif stats:GetAttribute("isDead") == false then
			-- Amy came back (through the Soul): give the HUD a moment, then rebind the pick-up key if the hammer is still out
			task.wait(1.5)
			if #collectionService:GetTagged(character.Name .. "'s projectile") > 0 then
				if pickUpHammerBtn and pickUpHammerBtn[1] and pickUpHammerBtn[1].Parent and pickUpHammerFunc then
					contextActionService:BindActionAtPriority("pickUpHammer", pickUpHammerFunc, false, 2001, Enum.KeyCode.F, Enum.KeyCode.ButtonX)
				end
			end
		end
	end)

	humanoid.Died:Connect(function()
		removeProjectileHighlights()
		contextActionService:UnbindAction("throw")
		contextActionService:UnbindAction("pickUpHammer")
	end)
end

return hammerThrow
