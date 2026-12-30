--!strict
--[[
    VANILLA · GRAB  (client side)

    Wired by vanilla/init.luau. Pressing the grab slot (not already grabbing and outside its
    cooldown) secures the cooldown, marks the slot active, plays the grab animation, reports
    "vanillaGrab" to the server and syncs the arm hitboxes (the HumanoidRootPart when the arms
    have none) through shortcuts.syncHitboxes; unless the server answers, the slot goes inactive
    again after 0.6 s. "vanillaGrabSuccess" locks movement and enables the punch (left click /
    R2 on PC and console, the mobile PUNCH button; "vanillaPunch", 0.5 s debounce) and
    "vanillaGrabEnd" calls cancelGrab(), which stops the animations, unlocks movement,
    disconnects the hitbox connections and hides the punch button. The module-level remote and
    input connections are disconnected and re-created on every setGrab call.

    setGrab(...) arguments (from the call in vanilla/init.luau):
      _                  Model         the local player's character (unused here)
      humanoidRootPart   Part          character.HumanoidRootPart (fallback hitbox)
      _                  Humanoid      character.Humanoid (unused here)
      abilitiesUI        table         { grab = { regularSlot, mobileSlot } }
      stats              Folder        PlayerGui.stats (canMove / canJump)
      cooldownsFolder    Folder        displayPlayers.<player>.cooldowns
      abilityRemote      RemoteEvent   remotes.abilities
      animationsTable    table         { grab, grabbing, grabPunch = AnimationTrack }
      shortcuts          module        abilities/shortcuts (checkForCooldowns / secureLocalCooldowns / syncHitboxes / disconnectStuff)
      userInputService   UserInputService (InputBegan for the punch)
      mobileButtons      module        client mobileButtons (createMobileButton)
      bodyParts          table         { arm1, arm2, ... } folders (the arm hitboxes)

    Spanish comments of the decompiled file were translated to English.
]]
local grab = {}

local remoteConn = nil
local inputConn = nil

function grab.setGrab(_, humanoidRootPart, _, abilitiesUI, stats, cooldownsFolder, abilityRemote, animationsTable, shortcuts, userInputService, mobileButtons, bodyParts)
	local isGrabbing = false
	local canPunch = false
	local punchDebounce = false

	-- [FIX] Hitbox connection table, for the "attempt to index nil/RemoteEvent" error
	local hitboxConns = { mainHitbox = nil, secondaryHitbox = nil }

	local mobilePunchBtn = mobileButtons.createMobileButton("vanillaPunch", "sonicExeAttack", "reviveButton", false, nil, true)
	if mobilePunchBtn then mobilePunchBtn.button.message.Text = "PUNCH" end

	function grab.grab(inputState)
		if inputState == Enum.UserInputState.Begin and not isGrabbing then
			if shortcuts.checkForCooldowns(cooldownsFolder, "vanillaGrabCooldown") == false then
				shortcuts.secureLocalCooldowns(cooldownsFolder, "vanillaGrabCooldown")

				abilitiesUI.grab[1]:SetAttribute("active", true)
				animationsTable.grab:Play(0.1)
				abilityRemote:FireServer("vanillaGrab")

				local hitboxes = {}
				-- Arm hitboxes first when they exist, the HRP otherwise
				if bodyParts and bodyParts.arm1 and bodyParts.arm1:FindFirstChild("hitbox") then table.insert(hitboxes, bodyParts.arm1.hitbox) end
				if bodyParts and bodyParts.arm2 and bodyParts.arm2:FindFirstChild("hitbox") then table.insert(hitboxes, bodyParts.arm2.hitbox) end
				if #hitboxes == 0 then table.insert(hitboxes, humanoidRootPart) end

				local hitTargets = {}
				-- [FIX CORRECTED] hitboxConns is passed instead of the RemoteEvent
				shortcuts.syncHitboxes(animationsTable.grab, hitboxes, hitTargets, hitboxConns, false, 1.5)

				task.delay(0.6, function()
					if not isGrabbing and abilitiesUI.grab[1] then
						abilitiesUI.grab[1]:SetAttribute("active", false)
					end
				end)
			end
		end
	end

	function grab.cancelGrab()
		isGrabbing = false
		canPunch = false
		animationsTable.grab:Stop(0.2)
		animationsTable.grabbing:Stop(0.2)
		animationsTable.grabPunch:Stop()
		stats:SetAttribute("canMove", true)
		stats:SetAttribute("canJump", true)

		-- Hitbox connection cleanup when cancelled
		shortcuts.disconnectStuff({ hitboxConns.mainHitbox, hitboxConns.secondaryHitbox })

		if mobilePunchBtn then mobilePunchBtn.Visible = false end
		if abilitiesUI.grab[1] then abilitiesUI.grab[1]:SetAttribute("active", false) end
	end

	local function attemptPunch()
		if not isGrabbing or not canPunch or punchDebounce then return end
		punchDebounce = true

		animationsTable.grabPunch:Play(0.05)
		abilityRemote:FireServer("vanillaPunch")

		task.delay(0.5, function() punchDebounce = false end)
	end

	if remoteConn then remoteConn:Disconnect() end
	if inputConn then inputConn:Disconnect() end

	remoteConn = abilityRemote.OnClientEvent:Connect(function(action)
		if action == "vanillaGrabSuccess" then
			isGrabbing = true
			canPunch = true
			animationsTable.grabbing:Play(0.2)
			stats:SetAttribute("canMove", false)
			stats:SetAttribute("canJump", false)
			if mobilePunchBtn then mobilePunchBtn.Visible = true end

		elseif action == "vanillaGrabEnd" then
			grab.cancelGrab()
		end
	end)

	inputConn = userInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if isGrabbing and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2) then
			attemptPunch()
		end
	end)

	if mobilePunchBtn then
		mobilePunchBtn.button.MouseButton1Click:Connect(attemptPunch)
	end
end

return grab
