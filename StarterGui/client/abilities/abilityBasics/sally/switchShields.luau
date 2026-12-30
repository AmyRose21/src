--[[
    SALLY · SWITCH SHIELDS  (client side)

    Cycles Sally's shield type between "shield", "waterShield" and "fireShield"
    every time the "switchShields" slot is pressed, mirrors the current type on the
    slot text and forwards it to the ability detector (client indicators module)
    so the live indicator shows the right shield. requestShieldType() is defined
    as soon as the module loads and is what sally/shield reads before asking the
    server for a shield.

    The Spanish comments of the original were translated to English; the warning
    text is a string literal and is kept as it was.

    setSwitchShields(...) arguments (from the real call site in sally/init.luau):
      slots                table         { switchShields = { regularSlot, mobileSlot }, ... }
      _                    BoolValue     settingsDisplay.debugMode (unused here)
]]
local switchShields = {}
local currentShieldType = "shield"

-- defined immediately when the module loads so that it never returns nil
function switchShields.requestShieldType()
	return currentShieldType
end

function switchShields.setSwitchShields(slots, _)
	function switchShields.switchShields(inputState)
		if inputState == Enum.UserInputState.Begin then
			switchShields.callSwitchShields()
		end
	end

	function switchShields.callSwitchShields()
		if currentShieldType == "shield" then
			currentShieldType = "waterShield"
		elseif currentShieldType == "waterShield" then
			currentShieldType = "fireShield"
		elseif currentShieldType == "fireShield" then
			currentShieldType = "shield"
		end

		if slots.switchShields and slots.switchShields[1] then
			slots.switchShields[1].abilityText.Text = currentShieldType
		end

		-- SAFE LOAD: the detector is loaded dynamically, only when the button is pressed.
		-- This completely avoids any freeze or yield when the round starts.
		local success, detector = pcall(function()
			local clientFolder = script.Parent.Parent.Parent.Parent
			return require(clientFolder:WaitForChild("indicators"):WaitForChild("detectors"):WaitForChild("abilityDetector"))
		end)

		if success and detector then
			detector.updateCurrentShieldType(currentShieldType)
		else
			warn("⚠️ [Sally Error]: No se pudo actualizar el tipo de escudo en el detector en vivo: ", detector)
		end
	end

	if slots.switchShields and slots.switchShields[1] then
		slots.switchShields[1].abilityText.Text = currentShieldType
	end

	function switchShields.cancelSwitchShields() end
end

return switchShields
