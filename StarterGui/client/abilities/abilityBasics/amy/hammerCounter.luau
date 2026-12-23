--!strict
-- hammerCounter.luau
-- Implementación del ataque defensivo de Amy (Outcoming Memories Style)
-- Mantiene la estructura del sistema de habilidades existente.

local v0 = {}

-- Variables de limpieza
local detectionConnection = nil
local stopConnection = nil
local enabledConnection = nil
local durationThread = nil

v0.setHammerCounter = function(v1, v2, v3, v4, v5, v6, v7, v8) --[[ Name: setHammerCounter ]]
	-- upvalues: v0 (copy)
	
	-- Actualizar tabla de habilidades (Scope local)
	v0.updateAbilityTable = function(v9)
		v4 = v9
	end

	-- Referencias de animación (Se pasan desde init)
	-- v5 ahora contiene: hammerCounterStart, hammerCounterLoop, hammerCounterHit
	
	v0.hammerCounter = function(v10) --[[ Name: hammerCounterInput ]]
		-- Verificamos input y cooldowns (Usamos el cooldown de hammerAttack para mantener balance)
		if v10 == Enum.UserInputState.Begin and v8.checkForCooldowns(v2, "amyHammerAttackCooldown") == false and v4.hammerThrow[1]:GetAttribute("active") == false and v4.hammerSpin[1]:GetAttribute("active") == false then
			v0.callHammerCounter()
		end
	end

	v0.callHammerCounter = function() --[[ Name: callHammerCounter ]]
		-- Limpieza preventiva
		v0.cleanup()

		v4.hammerAttack[1]:SetAttribute("active", true)
		
		-- 1. Iniciar Animación de Preparación y luego Loop
		if v5.hammerCounterStart then
			v5.hammerCounterStart:Play(0.1)
			
			-- Encadenar el loop cuando termine el start
			task.delay(v5.hammerCounterStart.Length * 0.9, function()
				if v4.hammerAttack[1]:GetAttribute("active") then
					if v5.hammerCounterLoop then
						v5.hammerCounterLoop:Play(0.1)
					end
				end
			end)
		elseif v5.hammerCounterLoop then
			v5.hammerCounterLoop:Play(0.1)
		end
		
		-- 2. Informar al servidor (Activar Iframes/Defensa)
		v6:FireServer("hammerCounterStart")
		
		-- 3. Iniciar Detección de Enemigos (Counter Logic)
		-- Duración máxima de la postura: 3 segundos
		local startTime = tick()
		local maxDuration = 3
		local hitDetected = false

		detectionConnection = game:GetService("RunService").Stepped:Connect(function()
			-- Chequeo de tiempo
			if tick() - startTime >= maxDuration then
				v0.finishCounter(false) -- Terminar sin golpe (Timeout)
				return
			end
			
			-- Detección de EXE cercano
			local detectionRadius = 14 -- Rango de detección del counter
			local myRoot = v1:FindFirstChild("HumanoidRootPart")
			
			if myRoot then
				local overlapParams = OverlapParams.new()
				overlapParams.FilterType = Enum.RaycastFilterType.Exclude
				overlapParams.FilterDescendantsInstances = {v1, v3} -- Ignorar a Amy y sus accesorios

				local parts = workspace:GetPartBoundsInRadius(myRoot.Position, detectionRadius, overlapParams)
				
				for _, part in ipairs(parts) do
					local model = part.Parent
					if model and model:IsA("Model") then
						-- Verificar si es un EXE y está vivo/activo
						if (model:HasTag("exe") or model:HasTag("minion")) and not model:HasTag("dead") and not model:HasTag("stunned") then
							-- Validar línea de visión o ángulo frontal (Opcional, aquí es radio 360)
							v0.triggerHit(model)
							return
						end
					end
				end
			end
		end)
		
		-- Monitorear si la habilidad se desactiva externamente
		enabledConnection = v4.hammerAttack[1]:GetAttributeChangedSignal("enabled"):Connect(function()
			if v4.hammerAttack[1]:GetAttribute("enabled") == false then
				v0.cancelHammerCounter()
			end
		end)
	end

	v0.triggerHit = function(target) --[[ Name: triggerHit ]]
		v0.cleanup() -- Detener detección y loops
		
		-- Reproducir animación de golpe
		if v5.hammerCounterLoop then v5.hammerCounterLoop:Stop(0.1) end
		if v5.hammerCounterStart then v5.hammerCounterStart:Stop(0.1) end
		
		if v5.hammerCounterHit then
			v5.hammerCounterHit:Play(0.05)
		end
		
		-- Enviar al servidor el objetivo golpeado
		v6:FireServer("hammerCounterHit", target)
		
		-- Cooldown y limpieza final
		v8.secureLocalCooldowns(v2, "amyHammerAttackCooldown")
		
		-- Esperar a que termine la animación de golpe para liberar
		task.delay(0.8, function()
			v4.hammerAttack[1]:SetAttribute("active", false)
		end)
	end

	v0.finishCounter = function(wasHit) --[[ Name: finishCounter ]]
		v0.cleanup()
		
		if v5.hammerCounterLoop then v5.hammerCounterLoop:Stop(0.2) end
		if v5.hammerCounterStart then v5.hammerCounterStart:Stop(0.2) end
		
		v6:FireServer("hammerCounterEnd")
		
		if not wasHit then
			-- Si no golpeó a nadie, aplicar cooldown normal
			v8.secureLocalCooldowns(v2, "amyHammerAttackCooldown")
			v4.hammerAttack[1]:SetAttribute("active", false)
		end
	end

	v0.cancelHammerCounter = function() --[[ Name: cancelHammerCounter ]]
		v0.cleanup()
		
		if v5.hammerCounterStart then v5.hammerCounterStart:Stop(0.1) end
		if v5.hammerCounterLoop then v5.hammerCounterLoop:Stop(0.1) end
		if v5.hammerCounterHit then v5.hammerCounterHit:Stop(0.1) end

		v6:FireServer("hammerCounterEnd")
		
		if v4 and v4.hammerAttack and v4.hammerAttack[1] then
			v4.hammerAttack[1]:SetAttribute("active", false)
		end
	end
	
	v0.cleanup = function()
		if detectionConnection then detectionConnection:Disconnect() detectionConnection = nil end
		if enabledConnection then enabledConnection:Disconnect() enabledConnection = nil end
		if durationThread then task.cancel(durationThread) durationThread = nil end
	end
end

return v0