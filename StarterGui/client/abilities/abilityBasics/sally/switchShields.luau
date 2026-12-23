local v0 = {}
local v3 = "shield"

-- La función se define inmediatamente al cargar el módulo para evitar valores "nil"
v0.requestShieldType = function()
	return v3
end

v0.setSwitchShields = function(v1, v2)
	v0.switchShields = function(v5)
		if v5 == Enum.UserInputState.Begin then
			v0.callSwitchShields()
		end
	end

	v0.callSwitchShields = function()
		if v3 == "shield" then
			v3 = "waterShield"
		elseif v3 == "waterShield" then
			v3 = "fireShield"
		elseif v3 == "fireShield" then
			v3 = "shield"
		end

		if v1.switchShields and v1.switchShields[1] then
			v1.switchShields[1].abilityText.Text = v3
		end

		-- CARGA SEGURA: Cargamos el detector de forma dinámica solo al presionar el botón.
		-- Esto evita por completo cualquier congelamiento o yield al iniciar la partida.
		local success, detector = pcall(function()
			local clientFolder = script.Parent.Parent.Parent.Parent
			return require(clientFolder:WaitForChild("indicators"):WaitForChild("detectors"):WaitForChild("abilityDetector"))
		end)

		if success and detector then
			detector.updateCurrentShieldType(v3)
		else
			warn("⚠️ [Sally Error]: No se pudo actualizar el tipo de escudo en el detector en vivo: ", detector)
		end
	end

	if v1.switchShields and v1.switchShields[1] then
		v1.switchShields[1].abilityText.Text = v3
	end

	v0.cancelSwitchShields = function()
	end
end

return v0