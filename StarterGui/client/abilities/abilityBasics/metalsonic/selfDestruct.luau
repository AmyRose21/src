--[[
    METAL SONIC · SELF DESTRUCT  (client side)

    Wires the "selfDestruct" ability slot. The slot stays hidden until the
    character's blood value drops to 0. Pressing it then asks the server for the
    self destruct ("selfDestruct") and, if the server tags the local character
    "selfDestructing", runs the 3-second countdown on the slot's charging label.

    setSelfDestruct(...) arguments (from the real call site in metalsonic/init.luau):
      _                    Model         the local player's character (unused here)
      slots                table         { selfDestruct = { regularSlot, mobileSlot }, ... }
      _                    CollectionService (unused here)
      blood                Instance      displayPlayers.<player>.blood (its Value gates the ability)
      abilitiesRemote      RemoteEvent   remotes.abilities (FireServer "selfDestruct")
]]
local selfDestruct = {}

function selfDestruct.setSelfDestruct(_, slots, _, blood, abilitiesRemote)
	local bloodChangedConnection = nil
	slots.selfDestruct[1].Visible = false

	function selfDestruct.selfDestruct(inputState)
		if inputState == Enum.UserInputState.Begin then
			selfDestruct.callSelfDestruct()
		end
	end

	function selfDestruct.callSelfDestruct()
		if blood.Value == 0 then
			abilitiesRemote:FireServer("selfDestruct")
			task.wait(0.1)
			if game.Players.LocalPlayer.Character:HasTag("selfDestructing") then
				slots.selfDestruct[1]:SetAttribute("charging", true)
				slots.selfDestruct[1].charging.text.Text = 3
				local countdownFrom = 3
				slots.selfDestruct[1].charging.text.Text = countdownFrom
				for i = countdownFrom, 1, -1 do
					slots.selfDestruct[1].charging.text.Text = i
					task.wait(1)
				end
				slots.selfDestruct[1].charging.text.Text = 0
				task.wait(0.1)
				slots.selfDestruct[1]:SetAttribute("charging", false)
				return
			end
			return
		else
			return
		end
	end

	function selfDestruct.cancelSelfDestruct() end

	-- the connection is only stored (never read); the statement stays for its side effect
	bloodChangedConnection = blood:GetPropertyChangedSignal("Value"):Connect(function()
		if blood.Value <= 0 then
			slots.selfDestruct[1].Visible = true
		end
	end)
end

return selfDestruct
