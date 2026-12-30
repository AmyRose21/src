--[[
    ROUGE THE BAT · FLASHBANG  (client side)

    Wired by rouge/init.luau. The ability slot's input handler throws a flashbang through
    the server: a short ray in front of the bat decides where it lands. The module also
    mirrors the server's "activateFlashbang" / "deactivateFlashbang" messages on the slot's
    "active" attribute.

    setFlashbang(...) arguments (from the call in rouge/init.luau):
      character          Model         the local player's character (not used here)
      humanoidRootPart   Part          character.HumanoidRootPart (origin of the landing ray)
      humanoid           Humanoid      character.Humanoid (not used here)
      cooldowns          Folder        displayPlayers.<player>.cooldowns (local cooldown values)
      abilitiesRemote    RemoteEvent   remotes.abilities (FireServer "flashbang"; OnClientEvent slot state)
      slots              table         { flashbang = { regularSlot, mobileSlot } }
      animations         table         { flashbang = AnimationTrack }
      shortcuts          module        abilities/shortcuts (checkForCooldowns / requestRaycastParams / secureLocalCooldowns)
      currentMap         Folder        hud.currentMap (filter for shortcuts.requestRaycastParams)
]]
local flashbang = {}

function flashbang.setFlashbang(_, humanoidRootPart, _, cooldowns, abilitiesRemote, slots, animations, shortcuts, currentMap)
	-- Begin only and outside the cooldown; the grenade lands where a short ray in front
	-- of the bat hits something
	function flashbang.flashbang(inputState)
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "rougeFlashbangCooldown") == false then
			local raycastParams = shortcuts.requestRaycastParams(currentMap)
			local raycastHit = workspace:Raycast(
				humanoidRootPart.Position,
				humanoidRootPart.CFrame.LookVector * 5 - Vector3.new(0, 40, 0, 0),
				raycastParams
			)
			if raycastHit ~= nil then
				shortcuts.secureLocalCooldowns(cooldowns, "rougeFlashbangCooldown")
				animations.flashbang:Play(0.1)
				abilitiesRemote:FireServer("flashbang", raycastHit.Position)
			end
		end
	end

	function flashbang.cancelFlashbang() end

	local _slotStateConnection = nil
	_slotStateConnection = abilitiesRemote.OnClientEvent:Connect(function(message)
		if message == "activateFlashbang" then
			slots.flashbang[1]:SetAttribute("active", true)
			return
		else
			if message == "deactivateFlashbang" then
				slots.flashbang[1]:SetAttribute("active", false)
			end
			return
		end
	end)
end

return flashbang
