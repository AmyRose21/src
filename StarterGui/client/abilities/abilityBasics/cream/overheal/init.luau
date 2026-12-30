--[[
    CREAM THE RABBIT · OVERHEAL  (client side)

    Wired by cream/init.luau. Pressing the slot (outside the cooldown and while the slot
    is not already active) plays the heal animation, marks the slot active, locks jumping
    and asks the server for "overheal"; cream/overheal/healLoop then looks for an ally to
    tag. The heal ends when the "healing" tag is removed from Cream, when her health value
    drops by 5 or more, or through a 7.5 s safety timer. cancelOverheal deliberately sends
    nothing to the server (see the comment inside it).

    setOverheal(...) arguments (from the call in cream/init.luau):
      currentCamera        Camera             Workspace.CurrentCamera (only re-passed to healLoop)
      character            Model              the local player's character
      humanoid             Humanoid           character.Humanoid (Died; only re-passed to healLoop)
      humanoidRootPart     Part               character.HumanoidRootPart (only re-passed to healLoop)
      stats                Folder             PlayerGui.stats (canJump attribute)
      collectionService    CollectionService  ("alive" / "healing" / "downed" tag signals)
      runService           RunService         (only re-passed to healLoop)
      displayFolder        Folder             displayPlayers.<player> (only re-passed to healLoop)
      displayPlayers       Folder             ReplicatedStorage.displayPlayers (only re-passed to healLoop)
      cooldowns            Folder             displayPlayers.<player>.cooldowns (local cooldown values)
      localStorage         Folder             PlayerGui.localStorage (healTag source; only re-passed to healLoop)
      animations           table              { heal = AnimationTrack }
      slots                table              { overheal = { regularSlot, mobileSlot } }
      abilitiesRemote      RemoteEvent        remotes.abilities (FireServer "overheal")
      shortcuts            module             abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
      health               NumberValue        displayFolder.health (its Value is watched for damage)

    Spanish comments of the decompiled file were translated to English.
]]
local overheal = {}

function overheal.setOverheal(currentCamera, character, humanoid, humanoidRootPart, stats, collectionService, runService, displayFolder, displayPlayers, cooldowns, localStorage, animations, slots, abilitiesRemote, shortcuts, health)
	local healLoopModule = require(script.healLoop)
	healLoopModule.setHealLoop(
		currentCamera, character, humanoid, humanoidRootPart, collectionService, runService,
		displayFolder, displayPlayers, cooldowns, localStorage, slots.overheal[1], shortcuts
	)

	local lastHealthValue = health.Value
	local _healingRemovedConnection = nil
	local _healthChangedConnection = nil
	local _aliveAddedConnection = nil
	local _aliveRemovedConnection = nil
	local _downedRemovedConnection = nil

	function overheal.overheal(inputState)
		if inputState == Enum.UserInputState.Begin then
			-- [FIX] Check that it is not already active, to avoid visual lock-ups
			if shortcuts.checkForCooldowns(cooldowns, "creamOverhealCooldown") == false
				and slots.overheal[1]:GetAttribute("active") == false then
				overheal.callOverheal()
			end
		end
	end

	function overheal.callOverheal()
		animations.heal:Play(0.2)
		slots.overheal[1]:SetAttribute("active", true)
		shortcuts.secureLocalCooldowns(cooldowns, "creamOverhealCooldown")
		abilitiesRemote:FireServer("overheal", nil)
		stats:SetAttribute("canJump", false)

		-- [ADDED] Insurance against desynchronisation and fast replication failures from the server
		local currentHealSession = tick()
		overheal.latestHealSession = currentHealSession
		task.delay(7.5, function()
			if overheal.latestHealSession == currentHealSession and slots.overheal[1]:GetAttribute("active") == true then
				overheal.cancelOverheal()
			end
		end)
	end

	function overheal.cancelOverheal()
		-- [FIX] We only cancel if it is visually active
		if slots.overheal[1]:GetAttribute("active") == true then
			animations.heal:Stop(0.2)
			slots.overheal[1]:SetAttribute("active", false)

			-- [CRITICAL FIX] REMOVED: abilitiesRemote:FireServer("cancelOverheal")
			-- The server handles its own cooldowns. Sending this caused the cooldown
			-- to be reset to 15 s when Cream was hit.

			stats:SetAttribute("canJump", true)
		end
	end

	local function checkForSoloState()

		-- [FIX] THE SOLO RESTRICTION WAS REMOVED
		-- Before, this disabled the button if #alive == 1.
		-- Now we always leave it enabled to allow the "Instant Self-Heal".

		if collectionService:HasTag(character, "alive") then
			slots.overheal[1].disabled.Visible = false
			slots.overheal[2].disabled.Visible = false
			slots.overheal[1]:SetAttribute("enabled", true)
		end
	end

	_healingRemovedConnection = collectionService:GetInstanceRemovedSignal("healing"):Connect(function(removedCharacter)
		if removedCharacter == character then
			overheal.cancelOverheal()
		end
	end)

	_healthChangedConnection = health:GetPropertyChangedSignal("Value"):Connect(function()
		if lastHealthValue - health.Value >= 5 then
			overheal.cancelOverheal()
		end
		lastHealthValue = health.Value
	end)

	-- We keep the connections in case in the future you want to change icons / text depending on the state
	_aliveAddedConnection = collectionService:GetInstanceAddedSignal("alive"):Connect(checkForSoloState)
	_aliveRemovedConnection = collectionService:GetInstanceRemovedSignal("alive"):Connect(checkForSoloState)
	_downedRemovedConnection = collectionService:GetInstanceRemovedSignal("downed"):Connect(checkForSoloState)
	checkForSoloState()
end

return overheal
