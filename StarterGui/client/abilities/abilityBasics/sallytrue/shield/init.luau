--[[
    SALLY (TRUE) · SHIELD  (client side)

    Variant of sally/shield kept in the sallytrue folder (the code is the same).
    Pressing the "shield" slot asks the server for the currently selected shield
    type ("shield"); a share target instead asks for "shieldShare". The server
    drives the charging countdown and the deactivation through the abilities
    remote. This module also starts the shield-share target loop
    (shield/shieldShareLoop).

    NOTE: this module is not loaded today (the router maps "sallytrue" to the
    sally kit). The "sallytrue" tag check in shield() below is made on the CAMERA
    (the first argument), not on the character, so the tag is never found and the
    local cooldown always starts; that is how the original is written and it is
    kept as is. The Spanish comments of the original were translated to English.

    setShield(...) arguments (from the real call site in sallytrue/init.luau):
      currentCamera        Camera        workspace.CurrentCamera (passed on to setShieldShareLoop)
      character            Model         the local player's character
      torso                Part          bodyParts.torso.torso (its "devicePressed" sound)
      humanoid             Humanoid      (passed on to setShieldShareLoop)
      humanoidRootPart     Part          character.HumanoidRootPart (passed on to setShieldShareLoop)
      collectionService    CollectionService (passed on to setShieldShareLoop)
      runService           RunService    (passed on to setShieldShareLoop)
      displayFolder        Folder        displayPlayers.<player> (passed on to setShieldShareLoop)
      displayPlayers       Folder        ReplicatedStorage.displayPlayers (passed on to setShieldShareLoop)
      cooldowns            Folder        displayPlayers.<player>.cooldowns (local cooldown values)
      localStorage         Folder        PlayerGui.localStorage (passed on to setShieldShareLoop)
      slots                table         { shield = { regularSlot, mobileSlot }, shieldShare = {...}, ... }
      animations           table         { shield = Animation } built by sallytrue/init.luau
      abilitiesRemote      RemoteEvent   remotes.abilities (FireServer "shield" / "shieldShare" / "cancelShield" / "playShieldSound", OnClientEvent)
      shortcuts            module        abilities/shortcuts (checkForCooldowns / secureLocalCooldowns / disconnectStuff)
      switchShieldsModule module        sallytrue/switchShields (requestShieldType)
]]
local shield = {}

function shield.setShield(currentCamera, character, torso, humanoid, humanoidRootPart, collectionService, runService, displayFolder, displayPlayers, cooldowns, localStorage, slots, animations, abilitiesRemote, shortcuts, switchShieldsModule)
	local shieldEventConnection = nil
	require(script.shieldShareLoop).setShieldShareLoop(currentCamera, character, humanoid, humanoidRootPart, collectionService, runService, displayFolder, displayPlayers, cooldowns, localStorage, slots.shield[1], shortcuts)

	function shield.shield(inputState)
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "sallyShieldCooldown") == false then
			shield.callShield()

			-- CHANGE: only start the local cooldown if NOT sallytrue
			-- (kept as in the original: the tag is tested on the CAMERA, so the cooldown always starts)
			if not currentCamera:HasTag("sallytrue") then
				shortcuts.secureLocalCooldowns(cooldowns, "sallyShieldCooldown")
			end
		end
	end

	-- shareTarget: the character model to share the shield with (nil = own shield)
	function shield.callShield(shareTarget)
		local shieldType = switchShieldsModule.requestShieldType()
		local stoppedConnection = nil
		local markerConnection = nil
		if shareTarget ~= nil then
			slots.shieldShare[1]:SetAttribute("active", true)
			abilitiesRemote:FireServer("shieldShare", shareTarget, shieldType)
		else
			slots.shield[1]:SetAttribute("active", true)
			abilitiesRemote:FireServer("shield", shieldType)
		end
		stoppedConnection = animations.shield.Stopped:Connect(function()
			shortcuts.disconnectStuff({
				stoppedConnection,
				markerConnection
			})
		end)
		markerConnection = animations.shield:GetMarkerReachedSignal("pressed"):Connect(function()
			torso.devicePressed:Play()
			abilitiesRemote:FireServer("playShieldSound")
			shortcuts.disconnectStuff({
				markerConnection
			})
		end)
		animations.shield:Play(0.1)
	end

	function shield.cancelShield()
		abilitiesRemote:FireServer("cancelShield")
	end

	-- the connection is only stored (never read); the statement stays for its side effect
	shieldEventConnection = abilitiesRemote.OnClientEvent:Connect(function(eventName, chargeDuration)
		if eventName == "shield" or eventName == "shieldShare" then
			slots[eventName][1]:SetAttribute("charging", true)
			slots[eventName][1].charging.Visible = true
			chargeDuration = chargeDuration + 1
			for _ = chargeDuration, 0, -1 do
				if chargeDuration > 0 and slots[eventName][1].charging.Visible == true then
					chargeDuration = chargeDuration - 1
					slots[eventName][1].charging.text.Text = chargeDuration
					task.wait(1)
				end
			end
			-- [ADDED] hide the indicator and clear the attribute when the count finishes
			slots[eventName][1].charging.Visible = false
			slots[eventName][1]:SetAttribute("charging", false)
			return
		elseif eventName == "deactivateShield" then
			slots.shield[1]:SetAttribute("active", false)
			slots.shield[1]:SetAttribute("charging", false)
			-- [ADDED] make sure the visual is cleared on deactivation
			if slots.shield[1]:FindFirstChild("charging") then
				slots.shield[1].charging.Visible = false
			end
			return
		else
			if eventName == "deactivateShieldShare" then
				slots.shieldShare[1]:SetAttribute("active", false)
				slots.shieldShare[1]:SetAttribute("charging", false)
				-- [ADDED] make sure the visual is cleared on deactivation
				if slots.shieldShare[1]:FindFirstChild("charging") then
					slots.shieldShare[1].charging.Visible = false
				end
			end
			return
		end
	end)
end

return shield
