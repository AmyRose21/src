--!nonstrict
-- [S72 · SPEED LEDGER] Aumentos de velocidad "blindados" (servidor).
-- ============================================================================
-- POR QUE EXISTE: antes, cada habilidad que daba velocidad la escribia a mano
-- (changePlayerStats 26/45) y luego la "restauraba" a 16/30 con un task.delay
-- condicionado. Cualquier otra habilidad que sumara/restara velocidad en medio
-- (el golpe del EXE: -5/-10 y despues +5/+10) dejaba el numero alterado para
-- siempre: el clasico "speed permanente" (Sally con escudo + golpe = 40 fijo).
--
-- COMO FUNCIONA (la velocidad BASE nunca se toca):
--   * walkingSpeed / runningSpeed de PlayerGui.stats siguen siendo la velocidad
--     SIN bonificacion. Todo el juego sigue leyendolas y escribiendolas igual.
--   * Un aumento es un MULTIPLICADOR con caducidad: speedEffects.apply(player,
--     id, { walk = 1.2, run = 1.2, duration = 3.5 }).
--   * El producto de todos los aumentos activos se publica en el personaje como
--     atributos replicados: SpeedScaleWalk / SpeedScaleRun.
--   * El cliente (animator/movement.luau · setWalkSpeed) multiplica por ellos
--     al escribir el WalkSpeed real. Ralentizaciones y aumentos viejos siguen
--     funcionando igual porque la base no cambia.
-- COMO SE BLINDA:
--   * Caducidad por TIEMPO (bucle cada 0.2 s), no por callbacks con condiciones.
--   * El personaje se reemplaza (respawn, revive, re-morph) -> los atributos
--     viven en el personaje viejo y mueren con el; el registro se descarta solo.
--   * Un mismo id se reemplaza a si mismo (no se apila); dos ids distintos se
--     multiplican entre si.
--   * apply valida todo lo que recibe; nada aqui puede lanzar un error que deje
--     un multiplicador colgado (el bucle va dentro de pcall).
-- API: speedEffects.apply(player, id, config) -> boolean
--      speedEffects.remove(player, id)
--      speedEffects.clear(player)
--      speedEffects.get(player) -> { [id] = { walk, run, expiresAt } }
local Players = game:GetService("Players")

local speedEffects = {}

local WALK_ATTRIBUTE = "SpeedScaleWalk"
local RUN_ATTRIBUTE = "SpeedScaleRun"
local TICK = 0.2

-- [Player] = { character = Model, entries = { [id] = { walk, run, expiresAt } } }
local ledger = {}

local function clearScale(character)
	if character and character.Parent then
		pcall(function()
			character:SetAttribute(WALK_ATTRIBUTE, nil)
			character:SetAttribute(RUN_ATTRIBUTE, nil)
		end)
	end
end

local function refresh(player)
	local record = ledger[player]
	local character = player and player.Parent and player.Character
	if not record then
		return
	end
	-- el personaje se reemplazo: toda bonificacion murio con el anterior
	if not character or character ~= record.character or not character.Parent then
		ledger[player] = nil
		return
	end
	local t = os.clock()
	local walk, run = 1, 1
	local any = false
	for id, entry in pairs(record.entries) do
		if entry.expiresAt <= t then
			record.entries[id] = nil
		else
			any = true
			walk *= entry.walk
			run *= entry.run
		end
	end
	if not any then
		ledger[player] = nil
		clearScale(character)
		return
	end
	if character:GetAttribute(WALK_ATTRIBUTE) ~= walk then
		character:SetAttribute(WALK_ATTRIBUTE, walk)
	end
	if character:GetAttribute(RUN_ATTRIBUTE) ~= run then
		character:SetAttribute(RUN_ATTRIBUTE, run)
	end
end

-- Registra (o renueva) un aumento. config = { walk = number?, run = number?, duration = number }
function speedEffects.apply(player, id, config)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or not player.Parent then
		return false
	end
	if type(id) ~= "string" or id == "" then
		return false
	end
	local character = player.Character
	if not character or not character.Parent then
		return false
	end
	config = type(config) == "table" and config or {}
	local walk = tonumber(config.walk)
	local run = tonumber(config.run)
	local duration = tonumber(config.duration)
	if walk == nil or walk <= 0 or walk > 10 then walk = 1 end
	if run == nil or run <= 0 or run > 10 then run = 1 end
	if duration == nil or duration <= 0 then
		return false
	end
	local record = ledger[player]
	if not record or record.character ~= character then
		record = { character = character, entries = {} }
		ledger[player] = record
	end
	record.entries[id] = { walk = walk, run = run, expiresAt = os.clock() + duration }
	refresh(player)
	return true
end

-- Quita un aumento antes de que caduque (cancelaciones de habilidad)
function speedEffects.remove(player, id)
	local record = player and ledger[player]
	if not record then return end
	record.entries[id] = nil
	refresh(player)
end

-- Quita todos los aumentos del jugador (muerte, fin de ronda, morph)
function speedEffects.clear(player)
	local record = player and ledger[player]
	if not record then return end
	record.entries = {}
	refresh(player)
end

-- Copia de los aumentos activos (para el panel de depuracion / pruebas)
function speedEffects.get(player)
	local record = player and ledger[player]
	local out = {}
	if not record then return out end
	for id, entry in pairs(record.entries) do
		out[id] = { walk = entry.walk, run = entry.run, expiresAt = entry.expiresAt }
	end
	return out
end

task.spawn(function()
	while true do
		task.wait(TICK)
		local list = {}
		for player in pairs(ledger) do
			table.insert(list, player)
		end
		for _, player in ipairs(list) do
			pcall(refresh, player)
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	ledger[player] = nil
end)

return speedEffects
