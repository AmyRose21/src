--[[
    SALLY (TRUE) · SWITCH SHIELDS  (client side)

    Variant of sally/switchShields kept for the "sallytrue" character. It cycles
    the shield type between "shield", "waterShield" and "fireShield" every time
    the "switchShields" slot is pressed, mirrors the current type on the slot
    text and forwards it to the ability detector. Unlike the sally version, the
    detector is required eagerly when the setter runs, the slot access is not
    guarded and requestShieldType() only exists after setSwitchShields has run.

    NOTE: this module is not loaded today (the router maps "sallytrue" to the
    sally kit). Its only call site, sallytrue/init.luau, would pass the debugMode
    BoolValue as second argument, while the require below reads
    <second argument>.detectors.abilityDetector (the client indicators folder).
    That mismatch is kept as it was.

    setSwitchShields(...) arguments (from the call site in sallytrue/init.luau):
      slots                table         { switchShields = { regularSlot, mobileSlot }, ... }
      debugMode            BoolValue     settingsDisplay.debugMode as passed by sallytrue/init.luau
                                         (the body treats it as the indicators folder, see the note above)
]]
local switchShields = {}

function switchShields.setSwitchShields(slots, debugMode)
	local currentShieldType = "shield"
	local abilityDetector = require(debugMode.detectors.abilityDetector)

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
		slots.switchShields[1].abilityText.Text = currentShieldType
		abilityDetector.updateCurrentShieldType(currentShieldType)
	end

	slots.switchShields[1].abilityText.Text = currentShieldType

	function switchShields.cancelSwitchShields() end

	function switchShields.requestShieldType()
		return currentShieldType
	end
end

return switchShields
