--!strict
-- Server/game/mapMechanics/hazardChain.luau
-- [PELIGROS DEL MAPA V1] Nucleo unico de daño ambiental del servidor.
--
-- PROBLEMA QUE RESUELVE (reporte de la dueña):
--   "la sierra del mapa de not can run y otras cosas no hieren al jugador
--    con eva, osea no le quita evasion"
--   * La sierra (buzzsawHit) tenia absorcion de evasion desde Evasión V1,
--     pero dependia 100% de que el CLIENTE disparara el remote: si el
--     cliente no lo hacia (referencia de personaje obsoleta, tags, lag),
--     la sierra no hacia NADA (ni daño ni quitar evasion).
--   * "drown" (ahogo) y "laserHit" (puertas laser) los dispara el cliente
--     pero el servidor NO tenia handler: peligros muertos para TODOS.
--
-- QUÉ HACE ESTE MODULO:
--   * Cadena defensiva UNICA: evasion -> escudo -> vida temporal -> vida.
--     Los peligros SIEMPRE quitan evasion 1:1 mientras haya (convencion
--     Evasión V1 / trampa Tails Doll) y solo bajan la vida cuando la
--     evasion ya esta vacia.
--   * Cooldowns por jugador y tipo de peligro COMPARTIDOS entre el remote
--     (cliente) y el watchdog (servidor): imposible el doble golpe.
--   * Guardas: muertos/downed fuera, iframes/invencibilidad fuera (las
--     habilidades de invulnerabilidad siguen a salvo de los peligros).
--
-- USO (desde actions.server o el watchdog):
--   hazardChain.trySaw(player)       -- sierra (exe: stun; superviviente: 25)
--   hazardChain.tryLaser(player)     -- puerta laser (superviviente: 15)
--   hazardChain.tryDrown(player)     -- ahogo (superviviente: 50)
--   hazardChain.applyTornado(player) -- tornado del hill (superviviente: 25)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local gameFolder = ServerScriptService:FindFirstChild("game")

local stunModule = require(gameFolder:FindFirstChild("stunning"))
local replication = require(gameFolder:FindFirstChild("replication"))
local soundEffects = require(gameFolder:FindFirstChild("soundEffects"))

-- // CONFIG: daño por peligro (mismos numeros donde ya existia) //
local HAZARD_DAMAGE = {
	saw = 25,     -- igual que el buzzsawHit original
	laser = 15,   -- [NUEVO] puerta laser (antes no hacia nada)
	drown = 50,   -- [NUEVO] ahogo (antes no hacia nada)
	tornado = 25, -- igual que el damagePlayer original
}

-- // CONFIG: cooldown por peligro (evita spam y doble golpe remote+watchdog) //
local HAZARD_COOLDOWN = {
	saw = 1.0,
	laser = 1.0,
	drown = 2.0,
	tornado = 1.0,
}

-- // ESTADO: cooldowns [UserId][tipoPeligro] = tick del ultimo golpe //
local cooldowns: { [number]: { [string]: number } } = {}

local hazardChain = {}

-- ¿Pasa el cooldown? (marca el timestamp solo si pasa)
local function cooldownReady(userId: number, hazardType: string, now: number): boolean
	local perPlayer = cooldowns[userId]
	local cd = HAZARD_COOLDOWN[hazardType] or 1.0
	if perPlayer and perPlayer[hazardType] and (now - perPlayer[hazardType]) < cd then
		return false
	end
	if not perPlayer then
		perPlayer = {}
		cooldowns[userId] = perPlayer
	end
	perPlayer[hazardType] = now
	return true
end

-- Guardas compartidas: ¿este personaje puede recibir daño ambiental?
local function canTakeHazardDamage(character: Model): boolean
	if character:HasTag("dead") or character:HasTag("downed") then return false end
	if character:HasTag("iframes") or character:HasTag("invincibility") then return false end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return false end
	return true
end

-- Cadena completa: evasion -> escudo -> vida temporal -> vida.
-- Feedback identico al buzzsawHit original: hitAnimation siempre;
-- setHurtFrame + particulas solo cuando baja vida de verdad.
local function applyChain(player: Player, damage: number): boolean
	local displayPlayer = displayPlayers:FindFirstChild(player.Name)
	if not displayPlayer then return false end
	local hp = displayPlayer:FindFirstChild("health")
	if not hp then return false end

	local remaining = damage

	-- 1) EVASION (absorcion 1:1: el peligro LE QUITA la evasion)
	local evasionMeter = displayPlayer:FindFirstChild("evasionMeter")
	if evasionMeter and evasionMeter.Value > 0 then
		local absorbed = math.min(evasionMeter.Value, remaining)
		evasionMeter.Value -= absorbed
		remaining -= absorbed
	end

	-- 2) ESCUDO
	if remaining > 0 then
		local shield = displayPlayer:FindFirstChild("shieldHealth")
		if shield and shield.Value > 0 then
			local absorbed = math.min(shield.Value, remaining)
			shield.Value -= absorbed
			remaining -= absorbed
			if shield.Value <= 0 then shield:Destroy() end
		end
	end

	-- 3) VIDA TEMPORAL
	if remaining > 0 then
		local temp = hp:GetAttribute("temporalHealth") or 0
		if temp > 0 then
			local absorbed = math.min(temp, remaining)
			hp:SetAttribute("temporalHealth", temp - absorbed)
			remaining -= absorbed
		end
	end

	-- 4) VIDA REAL
	replication.handleReplication(player, "hitAnimation")
	if remaining > 0 then
		replication.handleReplication(player, "setHurtFrame")
		local character = player.Character
		if character then
			replication.handleReplication(nil, "bloodyHitParticles", character)
		end
		hp.Value = math.max(0, hp.Value - remaining)
	end
	return true
end

-- ======================================================================
-- PELIGRO: SIERRA (exe = stun igual que el original; superviviente = daño)
-- ======================================================================
function hazardChain.trySaw(player: Player): boolean
	local character = player.Character
	if not character then return false end

	-- Rama EXE: stun 1.25s + knockback (identico al buzzsawHit original)
	if character:HasTag("exe") then
		-- Paridad con el gate del cliente (mechanics.luau): si esta
		-- en iframes/invencibilidad, la sierra no hace nada.
		if character:HasTag("iframes") or character:HasTag("invincibility") then return false end
		if not cooldownReady(player.UserId, "saw", tick()) then return false end
		coroutine.wrap(function()
			local s = soundEffects.createSound(player, "secondaryStun", {
				soundId = "rbxassetid://75419277489043", volume = 0.85, playbackSpeed = 1
			})
			if s then s:Play(); task.wait(1); s:Destroy() end
		end)()
		local hrp = character:FindFirstChild("HumanoidRootPart")
		local hum = character:FindFirstChild("Humanoid")
		if hrp and hum then
			local dir = -hum.MoveDirection.Unit
			if hum.MoveDirection.Magnitude < 0.1 then dir = hrp.Position.Unit end
			stunModule.ApplyStun(player, 1.25, nil, { vector = dir * 100, power = Vector3.new(25000, 0, 25000), duration = 0.4 })
		end
		return true
	end

	-- Rama superviviente: daño por la cadena (quita evasion primero)
	if not canTakeHazardDamage(character) then return false end
	if not cooldownReady(player.UserId, "saw", tick()) then return false end
	coroutine.wrap(function()
		local s = soundEffects.createSound(player, "playerCut", {
			soundId = "rbxassetid://6881026094", volume = 0.75
		})
		if s then s:Play(); task.wait(1); s:Destroy() end
	end)()
	return applyChain(player, HAZARD_DAMAGE.saw)
end

-- ======================================================================
-- PELIGRO: PUERTA LASER (solo supervivientes; el exe solo recibe el
-- empujon visual del cliente, no daño)
-- ======================================================================
function hazardChain.tryLaser(player: Player): boolean
	local character = player.Character
	if not character or character:HasTag("exe") then return false end
	if not canTakeHazardDamage(character) then return false end
	if not cooldownReady(player.UserId, "laser", tick()) then return false end
	return applyChain(player, HAZARD_DAMAGE.laser)
end

-- ======================================================================
-- PELIGRO: AHOGO (solo supervivientes; el cliente ya reproducjo la
-- secuencia completa de oxigeno antes de disparar "drown")
-- ======================================================================
function hazardChain.tryDrown(player: Player): boolean
	local character = player.Character
	if not character or character:HasTag("exe") then return false end
	if not canTakeHazardDamage(character) then return false end
	if not cooldownReady(player.UserId, "drown", tick()) then return false end
	return applyChain(player, HAZARD_DAMAGE.drown)
end

-- ======================================================================
-- PELIGRO: TORNADO del hill (la validacion de distancia al tornado la
-- hace el caller en actions.server; aqui solo el daño)
-- ======================================================================
function hazardChain.applyTornado(player: Player): boolean
	local character = player.Character
	if not character or character:HasTag("exe") then return false end
	if not canTakeHazardDamage(character) then return false end
	if not cooldownReady(player.UserId, "tornado", tick()) then return false end
	return applyChain(player, HAZARD_DAMAGE.tornado)
end

-- // LIMPIEZA: los cooldowns no deben sobrevivir al jugador //
Players.PlayerRemoving:Connect(function(player)
	cooldowns[player.UserId] = nil
end)

return hazardChain
