local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")

local gameFolder = ServerScriptService:WaitForChild("game")
-- [S60/S64] El contraataque pasa por StandPowers.requiemStun (que usa el motor
-- de daño); este require se conserva solo para mantener el orden de carga.
local _stunning = require(gameFolder:WaitForChild("stunning"))
-- [S60] motor compartido de los stands (contraataque + escudo de GER, S64)
local StandPowers = require(gameFolder:WaitForChild("misc"):WaitForChild("StandPowers"))

local globalFolder = ServerScriptService:WaitForChild("global")
local signalsFolder = globalFolder:WaitForChild("signals")
local roundEnded = signalsFolder:WaitForChild("roundEnded")
local roundStarted = signalsFolder:WaitForChild("roundStarted")

local remotes = ReplicatedStorage:WaitForChild("remotes")
local requiemRemote = remotes:FindFirstChild("RequiemAction")
if not requiemRemote then
	requiemRemote = Instance.new("RemoteEvent")
	requiemRemote.Name = "RequiemAction"
	requiemRemote.Parent = remotes
end

local REVERT_TIME = 4.5
local HISTORY_TICK_RATE = 0.1
local MAX_SNAPSHOTS = math.floor(REVERT_TIME / HISTORY_TICK_RATE)
local AUTO_DEFENSE_RANGE = 25
-- [S64 · GER] Un mismo EXE no puede ser rebobinado dos veces en menos de este
-- tiempo: antes, el historial volvía a grabar 0.1 s después del rebobinado y si
-- el EXE seguía "agresivo" se le anclaba y aturdía en bucle cada 0.1 s.
local RTZ_COOLDOWN = 2.5

local exeHistory = {}
local lastRtzAt = {} -- [Player] = tick del último Return to Zero
local requiemActive = false
local protectedPlayer: Player? = nil
local amyPrimePlayer: Player? = nil
local shieldedChar: Model? = nil -- el personaje que lleva el escudo de GER ahora

local AGGRESSIVE_TAGS = {
	"canHit", "charging", "spindash", "slashing",
	"flying", "pushing", "grabbing", "canGrab", "canGrabPunch",
	"ChargeChokeActive", "chokeGrabbing" -- [AÑADIDO] Soportar bloqueo contra el agarre aéreo
}

-- [S64 · FIX] El módulo de habilidades del EXE vive en game.abilities.others
-- (antes se pedía game.others, que no existe: esa rama se quedaba colgada
-- para siempre en WaitForChild cuando el EXE era invisible).
local othersModule = nil
local function others()
	if othersModule == nil then
		local abilities = gameFolder:FindFirstChild("abilities")
		local module = abilities and abilities:FindFirstChild("others")
		if not module then module = gameFolder:FindFirstChild("others") end
		if module then othersModule = require(module) end
	end
	return othersModule
end

-- ¿Este personaje puede ser protegido por GER? (un EXE o un minion, no)
local function isProtectable(char: Model?): boolean
	if not char or not char.Parent then return false end
	return not char:HasTag("exe") and not char:HasTag("minion")
end

-- El personaje que GER protege ahora mismo: el elegido en el menú o Amy Prime.
local function currentProtectedChar(): Model?
	local chosen = protectedPlayer and protectedPlayer.Character
	if isProtectable(chosen) then return chosen end
	local own = amyPrimePlayer and amyPrimePlayer.Character
	if isProtectable(own) then return own end
	return nil
end

local function notifyOwner()
	if amyPrimePlayer and amyPrimePlayer.Parent then
		requiemRemote:FireClient(amyPrimePlayer, "UpdateStatus", requiemActive, protectedPlayer)
	end
end

-- Pone el escudo donde toca (sin duplicar guardas si ya está en ese personaje)
local function refreshShield()
	local target = currentProtectedChar()
	if requiemActive then
		if target and target ~= shieldedChar then
			if shieldedChar then StandPowers.clearGerShield(shieldedChar) end
			shieldedChar = StandPowers.applyGerShield(target)
		elseif target == nil and shieldedChar then
			-- no hay a quien proteger (el elegido se fue / es EXE): nada que hacer
			StandPowers.clearGerShield(shieldedChar)
			shieldedChar = nil
		end
	else
		if shieldedChar then
			StandPowers.clearGerShield(shieldedChar)
			shieldedChar = nil
		end
	end
end

-- [NUEVO] Limpieza absoluta de historiales al iniciar o terminar rondas para evitar tirones a supervivientes
-- [S64] También se APAGA GER: antes `requiemActive` sobrevivía a la ronda con
-- los tags perdidos en el personaje antiguo (Amy "protegida" pero sin
-- protección) y, si la dueña era EXE en la ronda siguiente, el bucle la
-- rebobinaba a ELLA misma. Cada ronda empieza limpia y el cliente se entera.
local function resetRequiem()
	exeHistory = {}
	lastRtzAt = {}
	requiemActive = false
	refreshShield()
	notifyOwner()
end
roundEnded.Event:Connect(resetRequiem)
roundStarted.Event:Connect(resetRequiem)

-- Si el personaje protegido se reemplaza (respawn dentro de la misma ronda) el
-- escudo se vuelve a poner sobre el nuevo; los tags no viajan solos.
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		if requiemActive and (player == protectedPlayer or player == amyPrimePlayer) then
			task.defer(function()
				refreshShield()
				if requiemActive then notifyOwner() end
			end)
		end
	end)
end)
for _, player in ipairs(Players:GetPlayers()) do
	player.CharacterAdded:Connect(function()
		if requiemActive and (player == protectedPlayer or player == amyPrimePlayer) then
			task.defer(function()
				refreshShield()
				if requiemActive then notifyOwner() end
			end)
		end
	end)
end

local function executeReturnToZero(targetExePlayer: Player, manual: boolean?)
	local char = targetExePlayer.Character
	-- [REGRA DE SEGURIDAD] Si el personaje ya no es EXE o minion, abortar inmediatamente
	if not char or (not char:HasTag("exe") and not char:HasTag("minion")) then return end
	-- [S64] Nunca contra el propio dueño de GER (estado residual de otra ronda)
	if targetExePlayer == amyPrimePlayer then return end
	-- [S64] Sin bucles en la defensa AUTOMÁTICA: un rebobinado por EXE cada
	-- RTZ_COOLDOWN segundos. El disparo manual (tecla H) es una decisión de la
	-- dueña y no espera.
	local now = tick()
	local last = lastRtzAt[targetExePlayer]
	if not manual and last and now - last < RTZ_COOLDOWN then return end

	local history = exeHistory[targetExePlayer]

	local hrp = char:FindFirstChild("HumanoidRootPart")
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not hrp then return end

	lastRtzAt[targetExePlayer] = now
	-- El dano reflejado se calcula ANTES de quitar los tags: el ataque que
	-- estaba haciendo (spindash 20, agarre 25...) es lo que se le devuelve.
	local reflectedDamage = StandPowers.counterDamage(char)
	-- [S72 · GER · RETROCESO] Sin historial (acaba de reaparecer o de salir de un aturdimiento
	-- y ataca en menos de 0.1 s) no hay posicion anterior a la que volver, pero el contraataque
	-- SIGUE: anclaje, aturdimiento y dano. Antes se abandonaba aqui sin mas y el atacante
	-- quedaba en libertad.
	local oldestCFrame = (history and #history > 0) and history[#history] or hrp.CFrame
	hrp.Anchored = true -- Anclar instantáneamente

	if humanoid then
		humanoid.Jump = false
		humanoid.Sit = false
	end

	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("LinearVelocity") or obj:IsA("BodyVelocity") or obj:IsA("VectorForce") or obj:IsA("AlignOrientation") or obj:IsA("BodyGyro") or obj:IsA("BodyForce") then
			obj:Destroy()
		end
	end

	-- [S64 · SPINDASH] El spindash del EXE se termina en el SERVIDOR (su estado
	-- y su hitbox dejan de existir aquí; el impulso "spindashBoost" lo crea el
	-- cliente y el servidor no puede destruirlo, por eso antes el EXE volvía a
	-- salir disparado en cuanto se soltaba el ancla). El stun de abajo llega un
	-- segundo después y el cliente cancela la habilidad por su lado.
	local wasSpindashing = char:HasTag("spindash")
	for _, tag in ipairs(AGGRESSIVE_TAGS) do
		if char:HasTag(tag) then char:RemoveTag(tag) end
	end

	if char:HasTag("invisible") then
		local mod = others()
		if mod and mod.visible then mod.visible(targetExePlayer) end
		if char:HasTag("canHit") then char:RemoveTag("canHit") end
	end

	for _, decoy in ipairs(CollectionService:GetTagged(targetExePlayer.Name .. "'s decoy")) do
		decoy:Destroy()
	end

	for _, trap in ipairs(CollectionService:GetTagged("trap")) do
		trap:Destroy()
	end

	for _, rTrap in ipairs(CollectionService:GetTagged(targetExePlayer.Name .. "'s remote trap")) do
		rTrap:Destroy()
	end

	if wasSpindashing then
		local mod = others()
		if mod and mod.cancelSpindash then mod.cancelSpindash(targetExePlayer) end
	end

	requiemRemote:FireAllClients("PlayRewind", targetExePlayer)
	char:PivotTo(oldestCFrame)
	-- [AC-V1] Gracia para el guardián de movimiento (rebobinado de Requiem).
	do local g = char; if g then g:AddTag("acTpGrace"); task.delay(2.5, function() if g and g.Parent then g:RemoveTag("acTpGrace") end end) end end
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero

	task.delay(1, function()
		if hrp and hrp.Parent then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			hrp.Anchored = false
		end
		if targetExePlayer then
			-- [S60] el contraataque ahora hace dano (el que iba a infligir el
			-- ataque del EXE, minimo 15) y el stun atraviesa el anti-aturdimiento
			-- y los i-frames reales del EXE (clave "Requiem").
			local sourceChar = amyPrimePlayer and amyPrimePlayer.Character or nil
			StandPowers.requiemStun(targetExePlayer, sourceChar, reflectedDamage, 6)
		end
	end)

	-- [S72 · GER · RETROCESO] El historial YA NO se borra despues de un rebobinado. Antes se
	-- eliminaba por completo: el siguiente contraataque (o el disparo manual con H) contra el
	-- mismo EXE solo encontraba los instantes posteriores al rebobinado anterior y lo mandaba
	-- apenas unos studs atras, o a ningun sitio ("no hace el retroceso"). El historial esta
	-- acotado a MAX_SNAPSHOTS (4.5 s) y se libera cuando el EXE se va; el bucle de S64 sigue
	-- evitado por RTZ_COOLDOWN (un rebobinado por EXE cada 2.5 s) y por el stun de 6 s.
end

RunService.Heartbeat:Connect(function()
	local now = tick()
	if not _G.LastRtzTick then _G.LastRtzTick = 0 end
	local recordHistory = (now - _G.LastRtzTick >= HISTORY_TICK_RATE)
	if recordHistory then _G.LastRtzTick = now end

	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if char and (char:HasTag("exe") or char:HasTag("minion")) then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if not hrp or char:HasTag("dead") or char:HasTag("stunned") then continue end

			if recordHistory then
				if not exeHistory[player] then exeHistory[player] = {}
				end
				table.insert(exeHistory[player], 1, hrp.CFrame)
				if #exeHistory[player] > MAX_SNAPSHOTS then
					table.remove(exeHistory[player], #exeHistory[player])
				end
			end

			if requiemActive and amyPrimePlayer then
				local targetToProtect = (protectedPlayer and protectedPlayer.Character) or amyPrimePlayer.Character
				if targetToProtect and targetToProtect:FindFirstChild("HumanoidRootPart") then
					local protHrp = targetToProtect.HumanoidRootPart
					local dist = (hrp.Position - protHrp.Position).Magnitude
					if dist <= AUTO_DEFENSE_RANGE then
						local isAggressive = false
						for _, tag in ipairs(AGGRESSIVE_TAGS) do
							if char:HasTag(tag) then isAggressive = true break end
						end

						-- Detección infalible por físicas
						if hrp and (hrp:FindFirstChild("spindashBoost") or hrp:FindFirstChild("chargeBoost") or hrp:FindFirstChild("slashBoost") or hrp:FindFirstChild("pushBoost") or hrp:FindFirstChild("attackBoost")) then
							isAggressive = true
						end

						if isAggressive then
							executeReturnToZero(player)
						end
					end
				end
			end
		end
	end
end)

requiemRemote.OnServerEvent:Connect(function(player, action, targetArg)
	local char = player.Character
	if not char or not char:GetAttribute("IsAmyPrime") then return end
	amyPrimePlayer = player

	if action == "TogglePassive" then
		requiemActive = not requiemActive

		-- [S64 · GER] El escudo lo pone/quita StandPowers (marca GERShield +
		-- tags con guardián). Antes se añadían los tags a mano UNA vez y
		-- cualquier otra habilidad que los quitara dejaba a Amy expuesta.
		refreshShield()
		notifyOwner()
	elseif action == "ManualRequiem" then
		for exePlayer, _ in pairs(exeHistory) do
			if exePlayer and exePlayer.Character then
				executeReturnToZero(exePlayer, true)
			end
		end
		-- [S60 · GER completo] con la opcion del panel, el disparo manual
		-- rebobina ademas la partida entera (posiciones, barras, cooldowns,
		-- stuns, proyectiles) los segundos elegidos.
		if StandPowers.getOption("GerFullManual") then
			StandPowers.rewind(StandPowers.getOption("RewindSeconds"))
		end
	elseif action == "SetProtected" then
		if requiemActive then return end
		if targetArg == "Revoke" then
			protectedPlayer = nil
		elseif typeof(targetArg) == "Instance" and targetArg:IsA("Player") and targetArg.Parent then
			-- [S64] higiene: solo jugadores presentes; un EXE/minion no se protege
			if isProtectable(targetArg.Character) then
				protectedPlayer = targetArg
			else
				protectedPlayer = nil
			end
		else
			protectedPlayer = nil
		end
		requiemRemote:FireClient(player, "UpdateStatus", requiemActive, protectedPlayer)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	exeHistory[player] = nil
	lastRtzAt[player] = nil
	if protectedPlayer == player then
		-- [S64] El protegido se fue: si GER está activo el escudo pasa a Amy
		-- Prime (el mismo destino que ya usaba la defensa automática).
		protectedPlayer = nil
		if requiemActive then
			refreshShield()
			notifyOwner()
		end
	end
	if amyPrimePlayer == player then
		requiemActive = false
		refreshShield()
	end
end)
