--!strict
-- Server/game/mapMechanics/hazardWatchdog.server.luau
-- [PELIGROS DEL MAPA V1] Ojo del SERVIDOR sobre los peligros del mapa.
--
-- POR QUÉ EXISTE: hasta ahora todo el daño de la sierra y de las puertas
-- laser dependia de que el CLIENTE del jugador detectara el contacto y
-- disparara el remote ("buzzsawHit" / "laserHit"). Si el cliente no lo
-- hacía (referencia de personaje obsoleta tras respawn, tags de iframes,
-- lag, hitbox que no reporta Touched), el peligro no hacia NADA: ni
-- dañaba ni quitaba la evasion. Este script escanea las propias hitbox
-- de los peligros DESDE EL SERVIDOR cada 0.25s y aplica el golpe con
-- hazardChain.
--
-- ANTIDOBLE GOLPE: hazardChain comparte los cooldowns por jugador entre
-- este escaner y los remotes del cliente; si ambos detectan el mismo
-- contacto, solo cuenta una vez.
--
-- REGLA DE LADOS DEL LASER (misma que el cliente): una puerta con tag
-- "survivorSide" solo actua contra el exe; una con tag "exeSide" solo
-- actua contra supervivientes. La sierra actua contra todos (exe = stun).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local gameFolder = ServerScriptService:FindFirstChild("game")
local mapMechanicsFolder = gameFolder:FindFirstChild("mapMechanics")
local hazardChain = require(mapMechanicsFolder:FindFirstChild("hazardChain"))

local SCAN_INTERVAL = 0.25

local overlapParams = OverlapParams.new()

-- La instancia tagueada puede ser un Model con hijo "hitbox" (sierra) o
-- una BasePart directa (puerta laser). Devolvemos la parte consultable.
local function resolveHitbox(instance: Instance): BasePart?
	if instance:IsA("BasePart") then
		return instance
	end
	if instance:IsA("Model") then
		local hitbox = instance:FindFirstChild("hitbox")
		if hitbox and hitbox:IsA("BasePart") then
			return hitbox
		end
	end
	return nil
end

-- Parte -> jugador dueño del personaje (sube por Models anidados; los
-- morfs sueldan sus partes DENTRO del personaje, asi que el ancestro
-- Model correcto siempre termina en player.Character).
local function playerFromPart(part: BasePart): Player?
	local model = part:FindFirstAncestorOfClass("Model")
	while model do
		local player = Players:GetPlayerFromCharacter(model)
		if player then
			return player
		end
		model = model:FindFirstAncestorOfClass("Model")
	end
	return nil
end

-- Jugadores unicos con alguna parte del personaje dentro de la hitbox
local function playersInHitbox(hitbox: BasePart): { Player }
	local found: { Player } = {}
	local seen: { [Player]: boolean } = {}
	for _, part in ipairs(workspace:GetPartsInPart(hitbox, overlapParams)) do
		local player = playerFromPart(part)
		if player and not seen[player] then
			seen[player] = true
			table.insert(found, player)
		end
	end
	return found
end

-- ¿Esta puerta laser aplica contra este jugador? (regla de lados)
local function laserAppliesTo(player: Player, laserInstance: Instance): boolean
	local character = player.Character
	if not character then return false end
	local isExe = character:HasTag("exe")
	if isExe and laserInstance:HasTag("survivorSide") then return true end
	if not isExe and laserInstance:HasTag("exeSide") then return true end
	return false
end

-- // BUCLE PRINCIPAL //
task.spawn(function()
	while true do
		task.wait(SCAN_INTERVAL)

		-- SIERRAS (exe = stun, superviviente = daño con cadena)
		local saws = CollectionService:GetTagged("buzzsaw")
		if #saws > 0 then
			for _, sawInstance in ipairs(saws) do
				local hitbox = resolveHitbox(sawInstance)
				if hitbox then
					for _, player in ipairs(playersInHitbox(hitbox)) do
						hazardChain.trySaw(player)
					end
				end
			end
		end

		-- PUERTAS LASER (solo el bando equivocado en el lado equivocado)
		local lasers = CollectionService:GetTagged("laserDoorPart")
		if #lasers > 0 then
			for _, laserInstance in ipairs(lasers) do
				local hitbox = resolveHitbox(laserInstance)
				if hitbox then
					for _, player in ipairs(playersInHitbox(hitbox)) do
						if laserAppliesTo(player, laserInstance) then
							hazardChain.tryLaser(player)
						end
					end
				end
			end
		end
	end
end)
