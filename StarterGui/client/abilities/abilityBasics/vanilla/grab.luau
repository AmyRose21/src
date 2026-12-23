--!strict
-- StarterGui/client/abilities/abilityBasics/vanilla/grab.luau
local v0 = {}

local remoteConn = nil
local inputConn = nil

v0.setGrab = function(character, hrp, humanoid, abilitiesUI, stats, cooldownsFolder, abilityRemote, animationsTable, shortcuts, userInputService, mobileButtons, bodyParts)
	local isGrabbing = false
	local canPunch = false
	local punchDebounce = false
	
	-- [FIX] Tabla de conexiones de hitbox que causaba el error "attempt to index nil/RemoteEvent"
	local hitboxConns = { mainHitbox = nil, secondaryHitbox = nil }

	local mobilePunchBtn = mobileButtons.createMobileButton("vanillaPunch", "sonicExeAttack", "reviveButton", false, nil, true)
	if mobilePunchBtn then mobilePunchBtn.button.message.Text = "PUNCH" end

	v0.grab = function(inputState)
		if inputState == Enum.UserInputState.Begin and not isGrabbing then
			if shortcuts.checkForCooldowns(cooldownsFolder, "vanillaGrabCooldown") == false then
				shortcuts.secureLocalCooldowns(cooldownsFolder, "vanillaGrabCooldown")
				
				abilitiesUI.grab[1]:SetAttribute("active", true)
				animationsTable.grab:Play(0.1)
				abilityRemote:FireServer("vanillaGrab")
				
				local hitboxes = {}
				-- Prioridad a los hitboxes de los brazos si existen, si no, usa el HRP.
				if bodyParts and bodyParts.arm1 and bodyParts.arm1:FindFirstChild("hitbox") then table.insert(hitboxes, bodyParts.arm1.hitbox) end
				if bodyParts and bodyParts.arm2 and bodyParts.arm2:FindFirstChild("hitbox") then table.insert(hitboxes, bodyParts.arm2.hitbox) end
				if #hitboxes == 0 then table.insert(hitboxes, hrp) end

				local hitTargets = {}
				-- [FIX CORREGIDO] Le pasamos 'hitboxConns' en vez del RemoteEvent
				shortcuts.syncHitboxes(animationsTable.grab, hitboxes, hitTargets, hitboxConns, false, 1.5)
				
				task.delay(0.6, function()
					if not isGrabbing and abilitiesUI.grab[1] then 
						abilitiesUI.grab[1]:SetAttribute("active", false) 
					end
				end)
			end
		end
	end

	v0.cancelGrab = function()
		isGrabbing = false
		canPunch = false
		animationsTable.grab:Stop(0.2)
		animationsTable.grabbing:Stop(0.2)
		animationsTable.grabPunch:Stop()
		stats:SetAttribute("canMove", true)
		stats:SetAttribute("canJump", true)
		
		-- Limpieza de conexiones de hitbox si se cancela
		shortcuts.disconnectStuff({hitboxConns.mainHitbox, hitboxConns.secondaryHitbox})
		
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
			v0.cancelGrab()
		end
	end)

	inputConn = userInputService.InputBegan:Connect(function(input, gpe)
		if gpe then return end
		if isGrabbing and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2) then
			attemptPunch()
		end
	end)

	if mobilePunchBtn then
		mobilePunchBtn.button.MouseButton1Click:Connect(attemptPunch)
	end
end

return v0