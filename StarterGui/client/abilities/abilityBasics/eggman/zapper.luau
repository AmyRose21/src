--[[
    EGGMAN · ZAPPER  (client side)

    Wires Eggman's zapper. The "zapper" action activates the ability slot and asks the
    server for the weapon. When a child named "canShoot" is added to the player's display
    folder the player can shoot (left click, R2 or a tap): the module traces a ray from
    the camera or from the crosshair, draws the laser through
    clientReplication.shortcuts.setZapperLaser and fires "shootZapper". The server's
    "zapperTimer" child shows the remaining time on the slot; when it is destroyed the
    zapper is cancelled. Set up once by eggman/init.luau (setZapper).

    setZapper(...) arguments (from the real call site in eggman/init.luau):
      currentCamera        Camera         workspace.CurrentCamera (screen point to ray)
      mouse                Mouse          the local player's mouse (UnitRay, Button1Down)
      character            Model          the local player's character (Head.Position is the laser length reference)
      humanoid             Humanoid       character.Humanoid (Died unbinds "shootZapper")
      humanoidRootPart     Part           character.HumanoidRootPart (laser length reference when aiming at a crosshair)
      stats                Folder         PlayerGui.stats (currentActiveDevice attribute)
      cooldowns            Folder         displayPlayers.<player>.cooldowns (local cooldown values)
      displayFolder        Folder         displayPlayers.<player> ("canShoot" / "zapperTimer" children drive the state)
      userInputService     UserInputService (TouchTapInWorld)
      collectionService    CollectionService (HasTag "exe" on the hit character)
      contextActionService ContextActionService (BindActionAtPriority / UnbindAction "shootZapper")
      abilitiesRemote      RemoteEvent    remotes.abilities (FireServer "zapper" / "shootZapper" / "cancelZapper")
      slots                table          { turret, jetpack, zapper } = { regularSlot, mobileSlot }
      animations           table          the kit's animation tracks (zapperIdle, zapper)
      shortcuts            module         abilities/shortcuts (requestRaycastParams, checkForCooldowns,
                                          checkForTargetsInTheWay, verifyTap)
      clientReplication    ModuleScript   secondary/clientReplication (require(clientReplication.shortcuts).setZapperLaser)
      currentMap           Folder         hud.currentMap (only passed to shortcuts.requestRaycastParams)
      camera               module         secondary/camera (look-at-mouse and shift lock activation)
      mobileButtons        module         client mobileButtons (createMobileButton)
      crosshair            module         secondary/crosshair (createCrosshair / destroyAllCrosshairs)
      secondaryHud         Folder         hud.secondaryHud (hintText shown on mobile)
]]
local zapper = {}

function zapper.setZapper(currentCamera, mouse, character, humanoid, humanoidRootPart, stats, cooldowns, displayFolder, userInputService, collectionService, contextActionService, abilitiesRemote, slots, animations, shortcuts, clientReplication, currentMap, camera, mobileButtons, crosshair, secondaryHud)
	local switchButton = mobileButtons.createMobileButton("switchZapper", "tailsCannonSwitch", "button4", false, nil, true)
	local hintText = secondaryHud:WaitForChild("hintText")
	local canShootConnection = nil
	local mobileSwitchConnection = nil
	local shootInputConnection = nil
	local zapperTimerConnection = nil
	local diedConnection = nil
	switchButton.button.message.Text = "SWITCH"
	function zapper.zapper(inputState)
		-- Begin only: legal while the zapper and the turret are both idle and outside the cooldown
		if inputState == Enum.UserInputState.Begin and slots.zapper[1]:GetAttribute("active") == false and slots.turret[1]:GetAttribute("active") == false and shortcuts.checkForCooldowns(cooldowns, "eggmanZapperCooldown") == false then
			zapper.callZapper()
		end
	end
	function zapper.callZapper()
		slots.zapper[1]:SetAttribute("active", true)
		animations.zapperIdle:Play(0.2)
		abilitiesRemote:FireServer("zapper")
	end
	-- Bound to the "shootZapper" action (action name, input state, input object) and also
	-- called directly with the tap position on mobile.
	function zapper.setZapperShootingState(actionName, inputState, tapPositionOrInputObject)
		if actionName == "shootZapper" and inputState == Enum.UserInputState.Begin then
			local aimRay = nil
			local raycastParams = shortcuts.requestRaycastParams(currentMap)
			aimRay = if tapPositionOrInputObject ~= nil and stats:GetAttribute("currentActiveDevice") == "mobile" then currentCamera:ViewportPointToRay(tapPositionOrInputObject.X, tapPositionOrInputObject.Y) else mouse.UnitRay
			local rayDirection = aimRay.Direction * 250
			local laserRay = Ray.new(aimRay.Origin, rayDirection)
			local raycastResult = workspace:Raycast(aimRay.Origin, rayDirection, raycastParams)
			local laserLength = (laserRay.Direction * 250 - character.Head.Position).Magnitude
			local targetPosition = nil
			local targetCharacter = nil
			local hud = secondaryHud.Parent
			-- with a crosshair on screen the laser is aimed at its centre instead of the tap / mouse
			if hud:FindFirstChild("crosshair") then
				local crosshairGui = hud.crosshair
				local crosshairPosition = crosshairGui.AbsolutePosition
				local halfWidth = crosshairGui.AbsoluteSize.X / 2
				local halfHeight = crosshairGui.AbsoluteSize.Y / 2
				local crosshairRay = currentCamera:ScreenPointToRay(crosshairPosition.X + halfWidth, crosshairPosition.Y + halfHeight)
				local crosshairLaserRay = Ray.new(crosshairRay.Origin, crosshairRay.Direction * 250)
				aimRay = crosshairRay
				rayDirection = aimRay.Direction * 250
				laserRay = crosshairLaserRay
				raycastResult = workspace:Raycast(aimRay.Origin, rayDirection, raycastParams)
				laserLength = (laserRay.Direction * 250 - humanoidRootPart.Position).Magnitude
			end
			if raycastResult ~= nil then
				targetPosition = raycastResult.Position
				laserLength = (targetPosition - character.Head.Position).Magnitude
				local hitInstance = raycastResult.Instance
				if hitInstance.Name == "collision" and hitInstance.Parent.Parent then
					local hitCharacter = hitInstance.Parent.Parent
					-- both branches are the same in the original: the "exe" tag check has no effect here
					targetCharacter = if collectionService:HasTag(hitCharacter, "exe") then hitCharacter else hitCharacter
				end
			else
				targetPosition = laserRay.Direction * 250
			end
			-- first pass with the laser returned, so a character standing in the way can override the target
			local laser = require(clientReplication.shortcuts).setZapperLaser(character, targetPosition, laserLength, targetCharacter, true, true)
			local targetOverride = shortcuts.checkForTargetsInTheWay(laser)
			if targetOverride[1] ~= nil then
				targetCharacter = targetOverride[1]
				targetPosition = targetOverride[2]
				laserLength = targetOverride[3]
			end
			require(clientReplication.shortcuts).setZapperLaser(character, targetPosition, laserLength, targetCharacter, false, false)
			abilitiesRemote:FireServer("shootZapper", targetCharacter, targetPosition)
			animations.zapper:Play(0.1)
			zapper.cancelZapper()
		end
	end
	function zapper.cancelZapper()
		if shootInputConnection ~= nil then
			shootInputConnection:Disconnect()
			shootInputConnection = nil
		end
		if mobileSwitchConnection ~= nil then
			mobileSwitchConnection:Disconnect()
			mobileSwitchConnection = nil
		end
		task.delay(0.1, function()
			slots.zapper[1]:SetAttribute("active", false)
		end)
		switchButton.Visible = false
		hintText.Visible = false
		animations.zapperIdle:Stop(0.2)
		camera.deactivateLookAtMouse()
		camera.deactivateShiftLock()
		contextActionService:UnbindAction("shootZapper")
		abilitiesRemote:FireServer("cancelZapper")
		slots.zapper[1].abilityText.Text = ""
		crosshair.destroyAllCrosshairs()
	end
	canShootConnection = displayFolder.ChildAdded:Connect(function(child)
		if child.Name == "canShoot" then
			if stats:GetAttribute("currentActiveDevice") == "computer" then
				camera.activateLookAtMouse()
				shootInputConnection = mouse.Button1Down:Connect(function()
					zapper.setZapperShootingState("shootZapper", Enum.UserInputState.Begin)
				end)
				return
			elseif stats:GetAttribute("currentActiveDevice") == "xbox" or stats:GetAttribute("currentActiveDevice") == "playstation" then
				camera.activateLookAtMouse()
				contextActionService:BindActionAtPriority("shootZapper", zapper.setZapperShootingState, false, 2002, Enum.KeyCode.ButtonR2)
				return
			elseif stats:GetAttribute("currentActiveDevice") == "mobile" then
				camera.activateShiftLock()
				switchButton.Visible = true
				hintText.Visible = true
				if secondaryHud.Parent:FindFirstChild("crosshair") == nil then
					hintText.Text = "TAP TO SHOOT"
				else
					hintText.Text = "TAP TO SHOOT (AT CROSSHAIR)"
				end
				-- the switch button toggles the crosshair on / off
				mobileSwitchConnection = switchButton.button.MouseButton1Click:Connect(function()
					if secondaryHud.Parent:FindFirstChild("crosshair") == nil then
						crosshair.createCrosshair("cannonCrosshair")
						hintText.Text = "TAP TO SHOOT (AT CROSSHAIR)"
						return
					else
						crosshair.destroyAllCrosshairs()
						hintText.Text = "TAP TO SHOOT"
						return
					end
				end)
				shootInputConnection = userInputService.TouchTapInWorld:Connect(function(tapPosition, gameProcessed)
					if shortcuts.verifyTap(tapPosition, gameProcessed) ~= nil then
						zapper.setZapperShootingState("shootZapper", Enum.UserInputState.Begin, tapPosition)
					end
				end)
			end
		end
	end)
	zapperTimerConnection = displayFolder.ChildAdded:Connect(function(child)
		if child.Name == "zapperTimer" then
			local valueConnection = nil
			local destroyingConnection = nil
			valueConnection = child:GetPropertyChangedSignal("Value"):Connect(function()
				slots.zapper[1].abilityText.Text = child.Value
			end)
			destroyingConnection = child.Destroying:Connect(function()
				zapper.cancelZapper()
			end)
		end
	end)
	diedConnection = humanoid.Died:Connect(function()
		contextActionService:UnbindAction("shootZapper")
	end)
end
return zapper
