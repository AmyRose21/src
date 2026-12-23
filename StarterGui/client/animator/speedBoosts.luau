-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
	setSpeedBoosts = function(character, collectionService, stats, dataStorage)
		local speedsData = dataStorage.requestAsset("speedsBoosts")
		
		stats:SetAttribute("runningSpeed", speedsData.defaultRunningSpeed[1])

		-- Función guardián: Evalúa todos los tags activos y aplica la velocidad más alta
		local function evaluateSpeed()
			local maxSpeed = speedsData.defaultRunningSpeed[1]
			local hasBuff = false

			for _, boostInfo in pairs(speedsData) do
				local speedVal = boostInfo[1]
				local reqTag = boostInfo[2]

				if reqTag and collectionService:HasTag(character, reqTag) then
					hasBuff = true
					if speedVal > maxSpeed then
						maxSpeed = speedVal
					end
				end
			end

			local currentRun = stats:GetAttribute("runningSpeed")
			
			-- Si tenemos un buff activo, y nuestra velocidad es menor de lo que debería, la forzamos.
			-- (Esto soluciona el problema de perder la velocidad por un golpe mientras la habilidad sigue activa)
			if hasBuff then
				if typeof(currentRun) ~= "number" or currentRun < maxSpeed then
					stats:SetAttribute("runningSpeed", maxSpeed)
				end
			else
				-- Si perdimos todos los buffs, volvemos a la velocidad normal (A menos que estemos heridos)
				if typeof(currentRun) == "number" and currentRun > speedsData.defaultRunningSpeed[1] then
					stats:SetAttribute("runningSpeed", speedsData.defaultRunningSpeed[1])
				end
			end
		end

		-- Conectar escucha a todos los Tags de velocidad conocidos
		for _, boostInfo in pairs(speedsData) do
			local reqTag = boostInfo[2]
			if reqTag then
				collectionService:GetInstanceAddedSignal(reqTag):Connect(function(obj)
					if obj == character then evaluateSpeed() end
				end)
				collectionService:GetInstanceRemovedSignal(reqTag):Connect(function(obj)
					if obj == character then evaluateSpeed() end
				end)
			end
		end

		-- [FIX DEFINITIVO] Si el atributo cambia forzosamente desde el servidor (Ej: Daño), lo reevaluamos
		stats:GetAttributeChangedSignal("runningSpeed"):Connect(function()
			evaluateSpeed()
		end)
	end
}