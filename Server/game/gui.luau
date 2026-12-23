--!strict

-- Top
local gui = {}

-- Services
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

-- Reference
local isStudio = RunService:IsStudio()

-- Modules

-- Variables

function gui.showSpectate(player: Player): boolean
	if not player or not player.Parent then
		return false
	end
	
	local playerGui = player.PlayerGui
	if playerGui then
		local mainGui = playerGui:FindFirstChild("gui")
		if not mainGui then
			return false
		end
		
		local hudFrame = mainGui:FindFirstChild("hud")
		if not hudFrame then
			return false
		end
		
		local spectateFrame: any = hudFrame:FindFirstChild("spectate")
		if spectateFrame then
			spectateFrame.Visible = true
			return true
		end
	end
	
	return false
end

function gui.changeReactorState(player: Player, reactorStage: string): boolean
	if not player or not player.Parent then
		return false
	end

	local playerGui = player.PlayerGui
	if playerGui then
		local statsSettings = playerGui:FindFirstChild("stats")
		if not statsSettings then
			return false
		end

		if statsSettings then
			statsSettings:SetAttribute("reactorZone", reactorStage or "none")
			return true
		end
		
		return false
	end
	
	return false
end

function gui.getPlayerStats(player: Player, statsTable: { string }): any
	if not player or not player.Parent then
		return nil
	end

	local playerGui = player.PlayerGui
	if not playerGui then
		return nil
	end

	local statsSettings = playerGui:FindFirstChild("stats")
	if not statsSettings then
		return nil
	end

	if #statsTable == 1 then
		return statsSettings:GetAttribute(statsTable[1])
	else
		local result = {}
		for _, statName in ipairs(statsTable) do
			result[statName] = statsSettings:GetAttribute(statName)
		end
		
		return result
	end
end

function gui.changePlayerStats(player: Player, statsTable: { [string]: any }, delay: number?): boolean
	if not player or not player.Parent then
		return false
	end

	local playerGui = player.PlayerGui
	if playerGui then
		local statsSettings = playerGui:FindFirstChild("stats")
		if not statsSettings then
			return false
		end

		if delay and delay > 0 then
			coroutine.wrap(function()
				task.wait(delay)
				
				for attributeName, attributeValue in pairs(statsTable) do
					statsSettings:SetAttribute(attributeName, attributeValue)
				end
			end)()
		else
			for attributeName, attributeValue in pairs(statsTable) do
				statsSettings:SetAttribute(attributeName, attributeValue)
			end
		end

		return true
	end

	return false
end

-- [[ INICIO DE LA MODIFICACIÓN: SANITY CHECK DE VELOCIDAD EN SERVIDOR ]]
-- Este bucle actúa como un "abogado defensor". Si tu velocidad es injustamente baja, te la devuelve.
task.spawn(function()
	-- Definimos los mínimos aceptables (Basado en dataStorage.luau)
	local DEFAULT_WALK_SPEED = 10 -- Aunque mencionaste 16, dataStorage dice 10. Si usas 16, cámbialo aquí.
	local DEFAULT_RUN_SPEED = 30

	while task.wait(2) do -- Revisar cada 2 segundos es suficiente y no causa lag.
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			
			-- Omitir si no hay personaje o está en un estado donde DEBE ser lento/inmóvil
			-- Agregué 'recentlyRevived' para no interferir con la lógica de revivir.
			if not character or not character.Parent or 
			   character:HasTag("dead") or 
			   character:HasTag("downed") or 
			   character:HasTag("stunned") or 
			   character:HasTag("recentlyRevived") then
				continue
			end

			local playerGui = player:FindFirstChild("PlayerGui")
			if not playerGui then continue end

			local statsConfig = playerGui:FindFirstChild("stats")
			if not statsConfig then continue end
			
			local currentWalk = statsConfig:GetAttribute("walkingSpeed")
			local currentRun = statsConfig:GetAttribute("runningSpeed")
			local correctedStats = {}

			-- Lógica de Corrección:
			-- Si la velocidad es menor a la base Y mayor que 0 (0 suele significar stun intencional), corregir.
			
			if typeof(currentWalk) == "number" and currentWalk < DEFAULT_WALK_SPEED and currentWalk > 0 then
				-- Detectamos bug de velocidad baja
				correctedStats.walkingSpeed = DEFAULT_WALK_SPEED
			end
			
			if typeof(currentRun) == "number" and currentRun < DEFAULT_RUN_SPEED and currentRun > 0 then
				-- Detectamos bug de carrera baja
				correctedStats.runningSpeed = DEFAULT_RUN_SPEED
			end
			
			-- Aplicar corrección solo si se encontró un error
			if next(correctedStats) then
				-- print("[SPEED FIX]: Restaurando velocidad de " .. player.Name) -- Debug opcional
				gui.changePlayerStats(player, correctedStats)
			end
		end
	end
end)
-- [[ FIN DE LA MODIFICACIÓN ]]

-- [[ INICIO DE LA MODIFICACIÓN V1.1: FISCAL DE VELOCIDAD (tope superior) ]]
-- El bloque de arriba solo defiende velocidades BAJAS; este complemento
-- vigila el otro extremo: si una habilidad no restaura la velocidad (p. ej.
-- el jugador muere a mitad del impulso), el boost queda guardado en
-- PlayerGui.stats y sobrevive a los respawns (el clásico "bug de velocidad"
-- que hace correr a un inocente cada vez más rápido). Topes generosos:
-- walk <= 50 / run <= 150 (techo legítimo real del juego: jetpack 104,
-- TimeErase +25 => ~129). Exenciones: súper forma, TimeErase y velocidad
-- autorizada por comandos admin (atributo «acMaxSpeed»).
task.spawn(function()
	local MAX_WALK = 50
	local MAX_RUN = 150
	local WALK_BASE = 10
	local RUN_BASE = 30

	while task.wait(2) do
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			if not character or not character.Parent then
				continue
			end
			if character:HasTag("Super") or character:GetAttribute("IsSuperForm") or character:HasTag("TimeEraseActive") then
				continue
			end

			local playerGui = player:FindFirstChild("PlayerGui")
			if not playerGui then continue end
			local statsConfig = playerGui:FindFirstChild("stats")
			if not statsConfig then continue end

			-- Velocidad autorizada por administración (eventos): no tocar.
			local adminMax = statsConfig:GetAttribute("acMaxSpeed")
			if typeof(adminMax) == "number" and adminMax > 0 then
				continue
			end

			local currentWalk = statsConfig:GetAttribute("walkingSpeed")
			local currentRun = statsConfig:GetAttribute("runningSpeed")
			local corregidas = {}

			if typeof(currentWalk) == "number" and currentWalk > MAX_WALK then
				corregidas.walkingSpeed = WALK_BASE
			end
			if typeof(currentRun) == "number" and currentRun > MAX_RUN then
				corregidas.runningSpeed = RUN_BASE
			end

			if next(corregidas) then
				warn(string.format(
					"[SPEED-FISCAL] %s tenía velocidad inflada (walk=%s, run=%s) y se restauró a la base. Si no había habilidad activa, alguna habilidad no restauró su velocidad: revisar F9.",
					player.Name, tostring(currentWalk), tostring(currentRun)
				))
				gui.changePlayerStats(player, corregidas)
			end
		end
	end
end)
-- [[ FIN DE LA MODIFICACIÓN V1.1: FISCAL DE VELOCIDAD ]]

return gui