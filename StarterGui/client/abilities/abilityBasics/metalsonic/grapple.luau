--[[
    METAL SONIC · GRAPPLE  (client side)

    Wires the "grapple" ability slot. Pressing it asks the server to equip the
    grapple ("equipGrapple"), plays the idle animation, locks running / jumping and
    binds the shot (left click / R2 on PC and consoles, a tap on mobile) and the
    cancel (Q / B). shootGrapple() raycasts from the mouse, the tap or the
    crosshair, resolves an EXE target behind "collision" parts, builds the laser
    projectile through clientReplication.shortcuts.setGrappleProjectile (its return
    value goes to shortcuts.checkForTargetsInTheWay, which may correct the target,
    after which the projectile is built a second time) and finally sends "grapple".
    When the server adds a "grappling" child to the display folder the look-at-mouse
    mode follows the grappled model.

    Note: when nothing is hit, the position sent to the server is the ray DIRECTION
    scaled by 100 (not a point); that is how the original is written.

    setGrapple(...) arguments (from the real call site in metalsonic/init.luau):
      cooldowns            Folder        displayPlayers.<player>.cooldowns (local cooldown values)
      stats                Folder        PlayerGui.stats ("currentActiveDevice" attribute, canRun / canJump)
      character            Model         the local player's character (shooter of the projectile)
      humanoid             Humanoid      (CameraSubject check, Died)
      humanoidRootPart     Part          character.HumanoidRootPart (distance origin)
      currentCamera        Camera        workspace.CurrentCamera (rays)
      mouse                Mouse         (UnitRay / Button1Down)
      abilitiesRemote      RemoteEvent   remotes.abilities (FireServer "equipGrapple" / "cancelGrapple" / "grapple")
      _                    RemoteEvent   remotes.hitReg (unused here)
      userInputService     UserInputService (TouchTapInWorld on mobile)
      contextActionService ContextActionService (BindActionAtPriority / UnbindAction)
      collectionService    CollectionService (HasTag "exe" / "stunned" / "kolossos")
      _                    Debris        (unused here)
      shortcuts            module        abilities/shortcuts (checkForCooldowns / verifyTap / requestRaycastParams / checkForTargetsInTheWay)
      dataStorage          module        client dataStorage (requestAsset "bindIcons")
      camera               module        client secondary/camera (look-at-mouse and shift lock helpers)
      crosshair            module        client secondary/crosshair (createCrosshair / destroyAllCrosshairs)
      mobileButtons        module        client mobileButtons (createMobileButton)
      animations           table         { grapple, grappleStruggle, grappleIdle } built by metalsonic/init.luau
      slots                table         { grapple = { regularSlot, mobileSlot }, push = {...}, ... }
      currentMap           Folder        hud.currentMap (passed to shortcuts.requestRaycastParams)
      clientReplication    ModuleScript  secondary/clientReplication (require(clientReplication.shortcuts))
      secondaryHud         Folder        hud.secondaryHud (actionText / hintText; its parent holds the crosshair)
      displayFolder        Folder        displayPlayers.<player> (ChildAdded "grappling")
]]
local grapple = {}

function grapple.setGrapple(cooldowns, stats, character, humanoid, humanoidRootPart, currentCamera, mouse, abilitiesRemote, _, userInputService, contextActionService, collectionService, _, shortcuts, dataStorage, camera, crosshair, mobileButtons, animations, slots, currentMap, clientReplication, secondaryHud, displayFolder)
	local hasFired = false
	local fireConnection = nil
	local grapplingConnection = nil
	local diedConnection = nil
	local cancelGrappleButton = mobileButtons.createMobileButton("cancelCannon", "metalsonicGrapple", "button3", false, nil, true)
	local switchCannonButton = mobileButtons.createMobileButton("switchCannon", "tailsCannonSwitch", "button4", false, nil, true)
	local actionText = secondaryHud:WaitForChild("actionText")
	local hintText = secondaryHud:WaitForChild("hintText")
	local cancelButtonClickConnection = nil
	local switchButtonClickConnection = nil
	cancelGrappleButton.button.message.Text = "CANCEL"
	switchCannonButton.button.message.Text = "SWITCH"

	function grapple.grapple(inputState)
		if inputState == Enum.UserInputState.Begin
			and slots.push[1]:GetAttribute("active") == false
			and slots.grapple[1]:GetAttribute("active") == false
			and shortcuts.checkForCooldowns(cooldowns, "metalsonicGrappleCooldown") == false then
			shortcuts.secureLocalCooldowns(cooldowns, "metalsonicGrappleCooldown")
			grapple.callGrapple()
		end
	end

	function grapple.callGrapple()
		hasFired = false
		abilitiesRemote:FireServer("equipGrapple")
		if stats:GetAttribute("currentActiveDevice") == "computer" then
			actionText.Visible = true
			actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "Q")
		elseif stats:GetAttribute("currentActiveDevice") == "xbox"
			or stats:GetAttribute("currentActiveDevice") == "playstation" then
			actionText.Visible = true
			if stats:GetAttribute("currentActiveDevice") == "xbox" then
				actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonB")
			elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
				actionText.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonCircle")
			end
		end
		if stats:GetAttribute("currentActiveDevice") == "mobile" then
			camera.activateShiftLock()
		elseif stats:GetAttribute("currentActiveDevice") == "xbox"
			or stats:GetAttribute("currentActiveDevice") == "playstation" then
			camera.activateShiftLock()
		elseif stats:GetAttribute("currentActiveDevice") == "computer" then
			camera.activateLookAtMouse()
		end
		animations.grappleIdle:Play(0.2)
		stats:SetAttribute("canRun", false)
		stats:SetAttribute("canJump", false)
		slots.grapple[1]:SetAttribute("active", true)
		contextActionService:BindActionAtPriority("cancelGrapple", grapple.cancelGrappleBind, false, 2002, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
		if stats:GetAttribute("currentActiveDevice") == "computer" then
			fireConnection = mouse.Button1Down:Connect(function()
				grapple.shootGrapple("shootGrapple", Enum.UserInputState.Begin)
			end)
			return
		elseif stats:GetAttribute("currentActiveDevice") == "xbox"
			or stats:GetAttribute("currentActiveDevice") == "playstation" then
			contextActionService:BindActionAtPriority("shootGrapple", grapple.shootGrapple, false, 2002, Enum.KeyCode.ButtonR2)
			return
		else
			if stats:GetAttribute("currentActiveDevice") == "mobile" then
				cancelButtonClickConnection = cancelGrappleButton.button.MouseButton1Click:Connect(function()
					grapple.cancelGrapple("cancelGrapple", Enum.UserInputState.Begin)
				end)
				switchCannonButton.Visible = true
				cancelGrappleButton.Visible = true
				hintText.Visible = true
				if secondaryHud.Parent:FindFirstChild("crosshair") == nil then
					hintText.Text = "TAP TO SHOOT"
				else
					hintText.Text = "TAP TO SHOOT (AT CROSSHAIR)"
				end
				switchButtonClickConnection = switchCannonButton.button.MouseButton1Click:Connect(function()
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
				fireConnection = userInputService.TouchTapInWorld:Connect(function(tapPosition, gameProcessed)
					if shortcuts.verifyTap(tapPosition, gameProcessed) ~= nil then
						grapple.shootGrapple("shootGrapple", Enum.UserInputState.Begin, tapPosition)
					end
				end)
			end
			return
		end
	end

	function grapple.cancelGrapple()
		abilitiesRemote:FireServer("cancelGrapple")
		crosshair.destroyAllCrosshairs()
		camera.deactivateLookAtMouse()
		camera.deactivateShiftLock()
		if switchButtonClickConnection ~= nil then
			switchButtonClickConnection:Disconnect()
			switchButtonClickConnection = nil
		end
		animations.grappleIdle:Stop(0.2)
		hintText.Visible = false
		switchCannonButton.Visible = false
		cancelGrappleButton.Visible = false
		stats:SetAttribute("canRun", true)
		stats:SetAttribute("canJump", true)
		contextActionService:UnbindAction("cancelGrapple")
		contextActionService:UnbindAction("shootGrapple")
		actionText.Visible = false
		if fireConnection ~= nil then
			fireConnection:Disconnect()
			fireConnection = nil
		end
		slots.grapple[1]:SetAttribute("active", false)
		contextActionService:UnbindAction("shoot")
	end

	-- bound action handler for "cancelGrapple" (Q / B)
	function grapple.cancelGrappleBind(actionName, inputState)
		if actionName == "cancelGrapple" and inputState == Enum.UserInputState.Begin then
			grapple.cancelGrapple()
		end
	end

	function grapple.shootGrapple(actionName, inputState, inputObject)
		if actionName == "shootGrapple"
			and inputState == Enum.UserInputState.Begin
			and currentCamera.CameraSubject == humanoid then
			if hasFired then
				return
			end
			hasFired = true

			if fireConnection ~= nil then
				fireConnection:Disconnect()
				fireConnection = nil
			end
			animations.grappleIdle:Stop(0.2)
			animations.grapple:Play(0.1)
			local ray = nil
			local raycastParams = shortcuts.requestRaycastParams(currentMap)
			ray = if inputObject ~= nil and stats:GetAttribute("currentActiveDevice") == "mobile"
				then currentCamera:ViewportPointToRay(inputObject.X, inputObject.Y)
				else mouse.UnitRay
			local direction = ray.Direction * 100
			local fallbackRay = Ray.new(ray.Origin, direction)
			local result = workspace:Raycast(ray.Origin, direction, raycastParams)
			local distance = (fallbackRay.Direction * 100 - humanoidRootPart.Position).Magnitude
			local targetPosition = nil
			local targetCharacter = nil
			local secondaryHudParent = secondaryHud.Parent
			if secondaryHudParent:FindFirstChild("crosshair") then
				local crosshairFrame = secondaryHudParent.crosshair
				local crosshairPosition = crosshairFrame.AbsolutePosition
				local halfWidth = crosshairFrame.AbsoluteSize.X / 2
				local halfHeight = crosshairFrame.AbsoluteSize.Y / 2
				local crosshairRay = currentCamera:ScreenPointToRay(crosshairPosition.X + halfWidth, crosshairPosition.Y + halfHeight)
				local crosshairFallbackRay = Ray.new(crosshairRay.Origin, crosshairRay.Direction * 100)
				ray = crosshairRay
				direction = ray.Direction * 100
				fallbackRay = crosshairFallbackRay
				result = workspace:Raycast(ray.Origin, direction, raycastParams)
				distance = (fallbackRay.Direction * 100 - humanoidRootPart.Position).Magnitude
			end
			if result ~= nil then
				targetPosition = result.Position
				distance = (targetPosition - humanoidRootPart.Position).Magnitude
				local hitInstance = result.Instance
				if hitInstance.Name == "collision" and hitInstance.Parent.Parent then
					local hitModel = hitInstance.Parent.Parent
					if collectionService:HasTag(hitModel, "exe") and not collectionService:HasTag(hitModel, "stunned") then
						targetCharacter = hitModel
					end
				end
			else
				targetPosition = fallbackRay.Direction * 100
			end
			local projectile = require(clientReplication.shortcuts).setGrappleProjectile(character, targetPosition, distance, targetCharacter, true, true)
			local targetCheck = shortcuts.checkForTargetsInTheWay(projectile)
			if targetCheck[1] ~= nil then
				targetCharacter = targetCheck[1]
				targetPosition = targetCheck[2]
				distance = targetCheck[3]
			end
			abilitiesRemote:FireServer("grapple", targetCharacter, targetPosition)
			require(clientReplication.shortcuts).setGrappleProjectile(character, targetPosition, distance, targetCharacter, false, false)
			grapple.cancelGrapple("cancelGrapple", Enum.UserInputState.Begin)
		end
	end

	-- the next two connections are only stored (never read); the statements stay for their side effects
	grapplingConnection = displayFolder.ChildAdded:Connect(function(child)
		if child.Name == "grappling" then
			if child.Parent ~= nil then
				local destroyingConnection = nil
				local target = workspace:WaitForChild(child.Value)
				camera.activateLookAtMouse(target)
				if collectionService:HasTag(target, "kolossos") then
					animations.grappleStruggle:Play(0.2)
				else
					animations.grappleIdle:Play(0.2)
				end
				destroyingConnection = child.Destroying:Connect(function()
					animations.grappleIdle:Stop(0.2)
					animations.grappleStruggle:Stop(0.2)
					task.delay(1, function()
						camera.deactivateLookAtMouse()
					end)
					destroyingConnection:Disconnect()
					destroyingConnection = nil
				end)
				return
			else
				task.delay(1, function()
					camera.deactivateLookAtMouse()
				end)
			end
		end
	end)

	diedConnection = humanoid.Died:Connect(function()
		contextActionService:UnbindAction("cancelGrapple")
	end)
end

return grapple
