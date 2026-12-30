--[[
    SILVER · BARRIER  (client side)

    Wires the "barrier" ability slot. Activating it asks the server for a barrier
    ("barrier") and shows a green preview part that follows the aim point; the
    player then confirms the placement (left click / R2 on PC and consoles, a tap on
    mobile), which sends "placeBarrier". The server's "barrierTimer" child in the
    player's display folder drives the countdown text and, when it is destroyed,
    the cancel. cancelBarrier() always sends "cancelBarrier", even when no barrier
    was being placed.

    setBarrier(...) arguments (from the real call site in silver/init.luau):
      mouse                Mouse        (Button1Down confirms the placement on PC)
      humanoidRootPart     Part         character.HumanoidRootPart (preview position on PC)
      humanoid             Humanoid     (Died unbinds the action)
      abilitiesRemote      RemoteEvent  remotes.abilities (FireServer "barrier" / "placeBarrier" / "cancelBarrier")
      runService           RunService   (RenderStepped moves the preview)
      userInputService     UserInputService (TouchTapInWorld on mobile)
      contextActionService ContextActionService (BindActionAtPriority / UnbindAction "placeBarrier")
      shortcuts            module       abilities/shortcuts (checkForCooldowns / verifyTap)
      camera               module       client secondary/camera (look-at-mouse and shift lock helpers)
      dataStorage          module       client dataStorage (requestAsset "bindIcons")
      cooldowns            Folder       displayPlayers.<player>.cooldowns (local cooldown values)
      stats                Folder       PlayerGui.stats ("currentActiveDevice" attribute)
      animations           table        { barrier = Animation, ... } built by silver/init.luau
      slots                table        { orb = { regularSlot, mobileSlot }, barrier = {...}, ... }
      secondaryHud         Folder       hud.secondaryHud (its "bind" frame shows the key icon)
      displayFolder        Folder       displayPlayers.<player> (ChildAdded "barrierTimer")
      localStorage        Folder       PlayerGui.localStorage (its "barrier" child is cloned as the preview)
      currentMap           Folder       hud.currentMap (parents the "fakeBarrier" preview)
]]
local placeBarrier = {}

function placeBarrier.setBarrier(mouse, humanoidRootPart, humanoid, abilitiesRemote, runService, userInputService, contextActionService, shortcuts, camera, dataStorage, cooldowns, stats, animations, slots, secondaryHud, displayFolder, localStorage, currentMap)
	local diedConnection = nil
	local confirmConnection = nil
	local renderConnection = nil
	local timerConnection = nil
	local tappedCFrame = nil
	local bindFrame = secondaryHud:WaitForChild("bind")

	function placeBarrier.barrier(inputState)
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "silverBarrierCooldown") == false
			and slots.orb[1]:GetAttribute("active") == false then
			placeBarrier.callBarrier()
		end
	end

	-- bound action handler; also called directly by the mouse / tap connections below
	local function confirmPlacement(actionName, inputState)
		if actionName == "placeBarrier" and inputState == Enum.UserInputState.Begin then
			local aimCFrame = camera.activateLookAtMouseOnce(true)
			if tappedCFrame ~= nil then
				aimCFrame = tappedCFrame
			end
			local barrierCFrame = aimCFrame + Vector3.new(0, 3, 0, 0) + aimCFrame.LookVector * 4
			animations.barrier:Play(0.1, nil, 1.2)
			abilitiesRemote:FireServer("placeBarrier", barrierCFrame)
			contextActionService:UnbindAction("placeBarrier")
			placeBarrier.cancelBarrier()
		end
	end

	function placeBarrier.callBarrier()
		if currentMap:FindFirstChild("fakeBarrier") then
			return
		end

		local fakeBarrier = localStorage.barrier:Clone()
		fakeBarrier.Color = Color3.fromRGB(0, 255, 0)
		fakeBarrier.Name = "fakeBarrier"
		fakeBarrier.Transparency = 0.5
		fakeBarrier.Parent = currentMap

		tappedCFrame = nil
		abilitiesRemote:FireServer("barrier")
		slots.barrier[1]:SetAttribute("active", true)

		if stats:GetAttribute("currentActiveDevice") ~= "mobile" then
			camera.activateLookAtMouse()
			bindFrame.Visible = true

			if stats:GetAttribute("currentActiveDevice") == "computer" then
				bindFrame.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "click")
			elseif stats:GetAttribute("currentActiveDevice") == "xbox" then
				bindFrame.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonRT")
			elseif stats:GetAttribute("currentActiveDevice") == "playstation" then
				bindFrame.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonR2")
			end

			confirmConnection = mouse.Button1Down:Connect(function()
				confirmPlacement("placeBarrier", Enum.UserInputState.Begin)
			end)

			contextActionService:BindActionAtPriority("placeBarrier", confirmPlacement, false, 2003, Enum.KeyCode.ButtonR2)
		else
			camera.activateShiftLock()

			confirmConnection = userInputService.TouchTapInWorld:Connect(function(tapPosition, gameProcessed)
				if shortcuts.verifyTap(tapPosition, gameProcessed) ~= nil then
					tappedCFrame = humanoidRootPart.CFrame

					confirmPlacement("placeBarrier", Enum.UserInputState.Begin)
				end
			end)
		end

		renderConnection = runService.RenderStepped:Connect(function()
			local previewCFrame = nil
			previewCFrame = if stats:GetAttribute("currentActiveDevice") == "computer"
				then camera.activateLookAtMouseOnce(true)
				else humanoidRootPart.CFrame
			fakeBarrier.CFrame = previewCFrame + Vector3.new(0, 3, 0, 0) + previewCFrame.LookVector * 4
		end)
	end

	function placeBarrier.cancelBarrier()
		contextActionService:UnbindAction("placeBarrier")
		abilitiesRemote:FireServer("cancelBarrier")

		if currentMap:FindFirstChild("fakeBarrier") then
			currentMap.fakeBarrier:Destroy()
		end

		if confirmConnection ~= nil then
			confirmConnection:Disconnect()
			confirmConnection = nil
		end

		if renderConnection ~= nil then
			renderConnection:Disconnect()
			renderConnection = nil
		end

		slots.barrier[1]:SetAttribute("active", false)

		camera.deactivateLookAtMouse()
		camera.deactivateShiftLock()

		bindFrame.Visible = false
	end

	-- the connection is only stored (never read); the statement stays for its side effect
	timerConnection = displayFolder.ChildAdded:Connect(function(child)
		if child.Name == "barrierTimer" and child.Parent ~= nil then
			local initialValueConnection = nil
			local initialDestroyingConnection = nil
			slots.barrier[1].abilityText.Text = child.Value
			initialValueConnection = child:GetPropertyChangedSignal("Value"):Connect(function()
				slots.barrier[1].abilityText.Text = child.Value
			end)
			do
				-- block-local copies of the two connections above (as in the original): the
				-- Destroying handler below disconnects these copies, not the outer locals
				local valueConnection, destroyingConnection = initialValueConnection, initialDestroyingConnection
				destroyingConnection = child.Destroying:Connect(function()
					destroyingConnection:Disconnect()
					destroyingConnection = nil
					valueConnection:Disconnect()
					valueConnection = nil
					placeBarrier.cancelBarrier()
					slots.barrier[1].abilityText.Text = ""
				end)
			end
		end
	end)

	diedConnection = humanoid.Died:Connect(function()
		contextActionService:UnbindAction("placeBarrier")
	end)
end

return placeBarrier
