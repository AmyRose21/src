--!strict
-- Server/game/misc/beingChased.server.luau
-- [RECODIFICADO V2] Sistema robusto: DangerTime por segundos y Fix de Estática/Música.

-- // SERVICIOS //
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")

-- // REFERENCIAS //
local settingsDisplay = ReplicatedStorage:WaitForChild('settingsDisplay')
local remotes = ReplicatedStorage:WaitForChild("remotes")
local actionRemote = remotes:WaitForChild("actions")
local displayPlayersFolder = ReplicatedStorage:WaitForChild("displayPlayers")
local gamemodeValue = settingsDisplay:WaitForChild('gamemode')

-- // CONFIGURACIÓN //
local TICK_RATE = 0.1 -- Velocidad de actualización (10 veces por segundo para precisión)
local BUFFER_TIME = 2.5 -- Tiempo que dura el efecto si el Exe se esconde un momento
local DANGER_TIME_INCREMENT = 1 -- Se suma 1 punto cada segundo completo

-- Distancias de Activación
local DISTANCE_PASSIVE = 22     -- Exe caminando normal
local DISTANCE_AGGRESSIVE = 65  -- Exe atacando/corriendo hacia ti
local DISTANCE_MINION = 25      -- Rango de Minions

-- Tags que definen "Agresividad" (Amplían el rango de detección)
local AGGRESSIVE_TAGS = {
	"canHit", "canGrab", "charging", "spindash", 
	"slashing", "flying", "hammerSpinning", "pushing", "grappling"
}

-- // ESTADO DEL JUGADOR //
type ChaseState = {
	lastStatus: string,         -- Estado enviado al cliente ("beingChased", etc)
	lastMinionStatus: string,   -- Estado de minion enviado
	stopChaseTime: number,      -- Tiempo (os.clock) cuando debe parar la música
	dangerAccumulator: number,  -- Acumulador para sumar segundos enteros
	lastKnownChaser: Model?     -- Último Exe visto (para mantener la música correcta)
}

local playerStates: { [Player]: ChaseState } = {}

-- // FUNCIONES AUXILIARES //

-- Verifica si el Exe está usando una habilidad ofensiva
local function isCharacterAggressive(char: Model): boolean
	for _, tag in ipairs(AGGRESSIVE_TAGS) do
		if char:HasTag(tag) then
			return true
		end
	end
	return false
end

-- Suma puntos al Danger Time solo cuando se completa 1 segundo entero
local function processDangerTime(player: Player, state: ChaseState)
	state.dangerAccumulator += TICK_RATE
	
	-- Si acumulamos 1 segundo o más, actualizamos el valor real
	if state.dangerAccumulator >= 1 then
		local display = displayPlayersFolder:FindFirstChild(player.Name)
		if display then
			local stats = display:FindFirstChild("stats")
			local dangerVal = stats and stats:FindFirstChild("dangerTime") :: NumberValue
			
			if dangerVal then
				dangerVal.Value += DANGER_TIME_INCREMENT
			end
		end
		-- Restamos 1 segundo del acumulador (manteniendo el remanente decimal para precisión)
		state.dangerAccumulator -= 1
	end
end

-- // BUCLE PRINCIPAL //

task.spawn(function()
	while true do
		task.wait(TICK_RATE)
		
		-- [FIX RENDIMIENTO] Lobby/intermision (0 superviventes en juego): no pedir
		-- las otras dos listas ni calcular nada, el bucle de abajo no haria nada.
		local survivors = CollectionService:GetTagged("in-game")
		if #survivors == 0 then continue end
		
		local now = os.clock()
		
		-- Obtener listas una sola vez
		local exes = CollectionService:GetTagged("exe")
		local minions = CollectionService:GetTagged("minion")
		
		for _, survivorChar in ipairs(survivors) do
			if not survivorChar:IsA("Model") or not survivorChar:FindFirstChild("HumanoidRootPart") then continue end
			if survivorChar:HasTag("exe") then continue end -- Exe no se persigue a sí mismo
			
			local player = Players:GetPlayerFromCharacter(survivorChar)
			if not player then continue end
			
			local survivorHRP = survivorChar.HumanoidRootPart
			
			-- Inicializar memoria del jugador
			if not playerStates[player] then
				playerStates[player] = {
					lastStatus = "notBeingChased",
					lastMinionStatus = "minionNotBeingChased",
					stopChaseTime = 0,
					dangerAccumulator = 0,
					lastKnownChaser = nil
				}
			end
			
			local state = playerStates[player]
			
			-- 1. DETECCIÓN DE EXE
			local exeCount = 0
			local activeExe = nil
			
			for _, exeChar in ipairs(exes) do
				if exeChar == survivorChar then continue end
				if exeChar:HasTag("stunned") then continue end -- Si está aturdido no cuenta
				
				local exeHRP = exeChar:FindFirstChild("HumanoidRootPart")
				if not exeHRP then continue end
				
				-- Filtro Team Vs Team
				local isAlly = false
				if gamemodeValue.Value == "teamVsTeam" then
					local sTeam1 = survivorChar:HasTag("team1")
					local eTeam1 = exeChar:HasTag("team1")
					if (sTeam1 and eTeam1) or (not sTeam1 and not eTeam1) then isAlly = true end
				end
				
				if not isAlly then
					local dist = (survivorHRP.Position - exeHRP.Position).Magnitude
					local detectionRange = isCharacterAggressive(exeChar) and DISTANCE_AGGRESSIVE or DISTANCE_PASSIVE
					
					if dist <= detectionRange then
						exeCount += 1
						activeExe = exeChar
						state.stopChaseTime = now + BUFFER_TIME -- Reiniciar contador de calma
					end
				end
			end
			
			-- Actualizar el último chaser conocido (necesario para la música y efectos del cliente)
			if activeExe then
				state.lastKnownChaser = activeExe
			end
			
			-- 2. DETECCIÓN DE MINIONS
			local minionCount = 0
			for _, minionChar in ipairs(minions) do
				if minionChar:HasTag("stunned") then continue end
				local mHRP = minionChar:FindFirstChild("HumanoidRootPart")
				if mHRP then
					-- Filtro Team Vs Team Minions
					local isAlly = false
					if gamemodeValue.Value == "teamVsTeam" then
						local sTeam1 = survivorChar:HasTag("team1")
						local mTeam1 = minionChar:HasTag("team1")
						if (sTeam1 and mTeam1) or (not sTeam1 and not mTeam1) then isAlly = true end
					end
					
					if not isAlly and (survivorHRP.Position - mHRP.Position).Magnitude <= DISTANCE_MINION then
						minionCount += 1
					end
				end
			end
			
			-- 3. ESTADOS Y EVENTOS
			local isInChase = (now < state.stopChaseTime) -- Usamos el buffer para evitar cortes
			
			-- Calcular estado actual
			local currentStatus = "notBeingChased"
			if isInChase then
				if exeCount > 1 then
					currentStatus = "doubleChase"
				else
					currentStatus = "beingChased"
				end
				
				-- DANGER TIME: Solo suma si hay un Exe FÍSICAMENTE cerca ahora mismo
				if exeCount > 0 then
					processDangerTime(player, state)
				end
			else
				-- Si no hay persecución, reseteamos el acumulador para que no guarde "milisegundos" para la próxima
				state.dangerAccumulator = 0
			end
			
			-- ENVIAR A CLIENTE
			-- Enviamos si el estado cambió O si el chaser cambió (para cambiar la música correcta)
			if state.lastStatus ~= currentStatus or (isInChase and activeExe and activeExe ~= state.lastKnownChaser) then
				
				-- [FIX IMPORTANTE] Siempre enviar un chaser válido si estamos en persecución.
				-- Si estamos en "buffer time" (exe escondido), usamos el último conocido.
				local chaserToSend = activeExe or state.lastKnownChaser
				
				actionRemote:FireAllClients(currentStatus, player, chaserToSend)
				state.lastStatus = currentStatus
			end
			
			-- MANEJO DE MINIONS
			local currentMinionStatus = (minionCount > 0) and "minionBeingChased" or "minionNotBeingChased"
			if state.lastMinionEventName ~= currentMinionStatus then
				actionRemote:FireAllClients(currentMinionStatus, player, nil)
				state.lastMinionEventName = currentMinionStatus
			end
		end
	end
end)

-- Limpieza de memoria
Players.PlayerRemoving:Connect(function(player)
	playerStates[player] = nil
end)