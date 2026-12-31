--!nonstrict
-- [SESION 74 · THE KIT] Server/game/abilities/thekit.luau ==================
-- Port de los 2 movimientos de The Kit (PursuitCore, dump nucleo.rar:
-- StarterGui/CharacterMovesets/Users/The Kit/Pistol/init.luau + Charge Up/init.luau
-- + su ficha en GameModules/CharacterDescriptions.luau) sobre los SISTEMAS
-- PROPIOS del TD. Misma arquitectura que dante.luau (S54-S58).
--
-- QUE HACE THE KIT EN EL JUEGO DE ORIGEN (verificado en el dump):
--   * PISTOL [F, mantener] (Stats: Held = true, cd 0): mientras se mantiene,
--     cada 0.2 s dispara una bala (FastCast, velocidad 300) en la direccion
--     del HRP (LookVector * 50). No dispara mientras carga. Al golpear a un
--     Terminator: TODOS sus cooldowns pasan a 0.5 s (los que tenian <= 0.5,
--     incluidos los listos = 0), flash blanco de 0.175 s y contador de tiros
--     (puntos cada 5). Soltar F pone el cd de la Pistola en 0.2.
--   * CHARGE UP [Q] (cd 0.1): al pulsar Q con el cd listo -> cd 1.1, Pistola
--     bloqueada 1.1 s, animacion Shoot a velocidad 0 (primer fotograma), la
--     esfera amarilla ChargeShot del arma crece de 0 a 1 en 1 s (lineal),
--     sonido Charge y a los 0.9 s ChargeLoop; a los 1.0 s queda CARGADO.
--     Mientras esta cargado: Q lo CANCELA (cd 3). El proximo disparo de la
--     Pistola sale "grande" (BigPellet, velocidad 150, sonido BigFire): aturde
--     2 s con empuje 25 desde la posicion de la bala (si la victima no tiene
--     i-frames) y pone el cd de Charge Up en 20. Morir suelta la carga.
--
-- DICCIONARIO PursuitCore -> TD:
--   Stats.Variables.Charging / Charged      -> state[player].charging / charged (tabla del modulo)
--   Stats.Cooldowns["Charge Up"]             -> cooldowns "thekitChargeUpCooldown" (1.1 / 20 / 3)
--   Stats.Cooldowns["Pistol"] (bloqueo 1.1)  -> "thekitPistolCooldown" (solo durante la carga: la
--                                               cadencia real la lleva el bucle del cliente + el
--                                               limite de ritmo del servidor)
--   fastcast + CosmeticBullet (workspace.Hitboxes) -> simulacion de proyectil del servidor con una
--                                               bala cosmética (misma velocidad, mismo radio)
--   hitboxmodule.createRadius(pos, 5, Terminators) -> GetPartBoundsInRadius(pos, 5) sobre partes
--                                               "collision"/"blockHitbox" de modelos exe/decoy
--   "cooldowns del Terminator a 0.5"         -> delayExeCooldowns(): los que corren y les quedan
--                                               <= 0.5 s se fijan en 0.5 (cooldowns.setCooldown)
--                                               y las habilidades LISTAS se crean con 0.5 s
--                                               (cooldowns.createCooldown) — en el TD un cooldown
--                                               listo NO tiene instancia (se destruye al llegar a 0)
--   DamageModule.Stun(v, 2, 25, pos, plr)    -> stunning.ApplyStun(v, 2, char, {vector=dir*25,
--                                               duration=1, power=(150000,0,150000)}, "TheKitStun")
--                                               con DAMAGE_VALUES.TheKitStun = 0 (el original no
--                                               hace daño: solo aturde)
--   Highlight blanco de 0.175 s              -> igual, PERO solo si la victima no lleva ya un
--                                               Highlight (el dorado/rojo de i-frames del EXE,
--                                               S59, es informacion de juego y manda)
--   AbilityCancelFlag (auto-punteria)        -> no existe en el TD (omitido)
--   Kit_<jugador> (contador cada 5 tiros)    -> premia puntos; el TD no tiene puntos (omitido)
--   AwardPointsAndXP                         -> no existe en el TD (omitido)
--   Humanoid.HitEvent del zombie             -> sin equivalente (ApplyStun trata a todos igual)
--
-- ESQUEMA DE MENSAJES (remote "abilities", dispatcher abilities/init.luau):
--   CLIENTE -> SERVIDOR
--     thekitFire       (direction)   un disparo (el cliente lo manda cada 0.2 s con F mantenido)
--     thekitChargeUp   ()            pulsar Q (carga, o cancela si ya estaba cargado)
--     thekitJumpSound  ("Jump"|"DoubleJump")  sonido de salto de la pasiva (cosmetico, replicado)
--   SERVIDOR -> CLIENTE (abilitiesRemote:FireClient al dueno)
--     thekitChargeState ("charging" | "charged" | "none")  eco del estado de la carga (animacion
--                                                          del rig + icono de la habilidad)
-- ============================================================================

local thekit = {}

-- // SERVICIOS //
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local modules = ServerScriptService:FindFirstChild("modules")
local isStudio = RunService:IsStudio()
local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")

-- // MODULOS TD //
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local cooldowns = require(modules:FindFirstChild("cooldowns"))
local abilitiesRemote = ReplicatedStorage:WaitForChild("remotes"):WaitForChild("abilities")

local BUILD = "S75"

-- // CONSTANTES (del dump; edita aqui para ajustar) //
local PISTOL_CD = "thekitPistolCooldown"
local CHARGE_CD = "thekitChargeUpCooldown"
local DAMAGE_KEY = "TheKitStun"
stunning.DAMAGE_VALUES[DAMAGE_KEY] = 0 -- el disparo cargado del original aturde sin daño

local COOLDOWNS = {
	CHARGE_START = 1.1,    -- original: cd 1.1 al pulsar Q (y Pistola bloqueada 1.1)
	CHARGE_FIRED = 20,     -- original: 20 al soltar el disparo cargado
	CHARGE_CANCEL = 3,     -- original: 3 si se cancela con Q
	PISTOL_RELEASE = 0.2,  -- original: FunctionEnd pone la Pistola en 0.2 (cosmetico)
}
local CHARGE_TIME = 1.0          -- original: task.wait(0.9) + task.wait(0.1)
local FIRE_INTERVAL = 0.2        -- original: task.wait(0.2) entre disparos
local FIRE_MIN_GAP = 0.17        -- limite del servidor (0.2 - margen de red)
local SPEED_NORMAL = 300         -- original: v4 = 300
local SPEED_CHARGED = 150        -- original: v4 = 150 con la carga
local HIT_RADIUS = 5             -- original: hitboxmodule.createRadius(p11.Position, 5, ...)
local MAX_RANGE = 400            -- red de seguridad (el FastCast original para en una pared)
local SIM_HZ = 30                -- pasos de la simulacion por segundo
local STUN_DURATION = 2          -- original: damagemodule.Stun(v12, 2, 25, ...)
local KNOCKBACK = 25             -- original: 25
local KNOCK_POWER = Vector3.new(150000, 0, 150000) -- LinearVelocity "StunVelocity" del original
local KNOCK_DURATION = 1
local COOLDOWN_DELAY = 0.5       -- original: todo cooldown del Terminator <= 0.5 pasa a 0.5
local FLASH_TIME = 0.175         -- original: Highlight blanco
local PELLET_COLOR = Color3.fromRGB(255, 255, 0)   -- el ChargeShot del rig es Neon amarillo
local PELLET_SIZE = 0.35
local BIG_PELLET_SIZE = 1.2
-- [S75 · MUERTE] En PursuitCore, al morir, el cuerpo de The Kit sale despedido en
-- pedazos. Aqui: se sueltan las juntas del rig, los restos salen volando, rebotan
-- en el suelo y desaparecen solos.
local EXPLODE_LIFETIME = 6            -- segundos antes de que los restos desaparezcan
local EXPLODE_OUTWARD = { 14, 30 }    -- velocidad hacia fuera (studs/s, min / max)
local EXPLODE_UP = { 20, 38 }         -- velocidad hacia arriba (studs/s, min / max)
local EXPLODE_SPIN = 40               -- impulso angular (girando)
local EXPLODE_DEBRIS_NAME = "TheKitDebris"

-- Cooldowns de los EXE del TD (Server/game/abilities/others.luau). En PursuitCore
-- TODOS los cooldowns del Terminator son NumberValues persistentes (0 = listo) y
-- el disparo los pone en 0.5; en el TD un cooldown listo no tiene instancia, asi
-- que para las habilidades LISTAS se crea uno de 0.5 s con su nombre.
local EXE_ABILITY_COOLDOWNS = {
	sonicexe = { "sonicExeAttackCooldown", "sonicExeChargeChokeCooldown", "sonicExeDecoyCooldown",
		"sonicExeInvisibilityCooldown", "sonicExeLaughCooldown", "sonicExeSpindashCooldown", "sonicExeTeleportCooldown" },
	kolossos = { "kolossosAttackCooldown", "kolossosBlockCooldown", "kolossosChargeCooldown",
		"kolossosGrabCooldown", "kolossosIndicatorCooldown", "kolossosLaughCooldown" },
	tailsdoll = { "tailsdollAttackCooldown", "tailsdollFlyCooldown", "tailsdollIndicatorCooldown",
		"tailsdollLaughCooldown", "tailsdollSlashCooldown", "tailsdollTortureCooldown", "tailsdollTrapCooldown" },
}

-- // ESTADO //
local state = {} -- [Player] = { charging, charged, token, lastShotAt }

local function stateOf(player)
	local s = state[player]
	if not s then
		s = { charging = false, charged = false, token = 0, lastShotAt = -math.huge } -- -inf = nunca (el primer disparo pasa)
		state[player] = s
	end
	return s
end

-- // HELPERS //

local function getRig(character)
	local rig = character:FindFirstChild("TheKitRig")
	return rig and rig:IsA("Model") and rig or nil
end

local function getKitCharacter(player)
	if not player or not player.Parent then return nil end
	local character = player.Character
	if not character or not character.Parent then return nil end
	-- en Studio se permite probar sin el tag (patron knuckles)
	if not isStudio and not character:HasTag("thekit") then return nil end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not hrp or not hrp:IsA("BasePart") or not humanoid then return nil end
	if character:HasTag("dead") or character:HasTag("downed") then return nil end
	return character, hrp, humanoid
end

local function isFrozen(character)
	return character:HasTag("stunned") or character:HasTag("downed")
		or character:HasTag("dead") or character:HasTag("grabbed")
end

-- Sonido del rig (HRP.Fire / BigFire / Charge / ChargeLoop / Die).
local function playRigSound(character, name)
	local rig = getRig(character)
	if not rig then return end
	local sound = rig:FindFirstChild(name, true)
	if sound and sound:IsA("Sound") then
		sound:Stop()
		sound:Play()
	end
end

local function stopRigSound(character, name)
	local rig = getRig(character)
	if not rig then return end
	local sound = rig:FindFirstChild(name, true)
	if sound and sound:IsA("Sound") then
		sound:Stop()
	end
end

-- Esfera amarilla ChargeShot del arma (SpecialMesh escala 0 -> 1 en 1 s).
local function setChargeShotScale(character, scale, tweenTime)
	local rig = getRig(character)
	local weapon = rig and rig:FindFirstChild("Weapon")
	local shot = weapon and weapon:FindFirstChild("ChargeShot")
	local mesh = shot and shot:FindFirstChildOfClass("SpecialMesh")
	if not mesh then return end
	if tweenTime and tweenTime > 0 then
		TweenService:Create(mesh, TweenInfo.new(tweenTime, Enum.EasingStyle.Linear), { Scale = Vector3.new(scale, scale, scale) }):Play()
	else
		mesh.Scale = Vector3.new(scale, scale, scale)
	end
end

local function echoChargeState(player, value)
	if player and player.Parent then
		abilitiesRemote:FireClient(player, "thekitChargeState", value)
	end
end

-- Suelta la carga (disparada o cancelada): para el ChargeLoop, recoge la esfera
-- y avisa al cliente (que suelta la pose de carga y reproduce el disparo).
local function releaseCharge(player, character)
	local s = stateOf(player)
	s.charged = false
	s.charging = false
	s.token += 1
	stopRigSound(character, "ChargeLoop")
	setChargeShotScale(character, 0, 0)
	echoChargeState(player, "none")
end

-- Victima valida para la Pistola: EXE / señuelo del TD por su parte "collision"
-- (o "blockHitbox"), la misma convencion que usa el resto del juego.
local function validVictim(part, excludeCharacter)
	if part.Name ~= "collision" and part.Name ~= "blockHitbox" then
		return nil
	end
	local model = part.Parent and part.Parent.Parent
	if model and model ~= excludeCharacter and model:IsA("Model") and model.Parent
		and (model:HasTag("exe") or model:HasTag("decoy")) then
		return model
	end
	return nil
end

local function findVictimsAt(position, excludeCharacter)
	local found, seen = {}, {}
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { excludeCharacter }
	local parts = workspace:GetPartBoundsInRadius(position, HIT_RADIUS, params)
	for _, part in ipairs(parts or {}) do
		local model = validVictim(part, excludeCharacter)
		if model and not seen[model] then
			seen[model] = true
			table.insert(found, model)
		end
	end
	return found
end

-- "sets terminator cooldowns to 0.5 when hit" (traduccion al TD, ver cabecera).
local function delayExeCooldowns(victimModel)
	local victimPlayer = Players:GetPlayerFromCharacter(victimModel)
	if not victimPlayer then
		return 0 -- señuelo / minions: no tienen cooldowns
	end
	local displayPlr = displayPlayers and displayPlayers:FindFirstChild(victimPlayer.Name)
	local folder = displayPlr and displayPlr:FindFirstChild("cooldowns")
	if not folder then
		return 0
	end
	local changed = 0
	-- (1) los que estan corriendo con <= 0.5 s restantes -> 0.5
	local exact = cooldowns.getPlrCooldowns(victimPlayer) or {}
	for name, value in pairs(exact) do
		if value <= COOLDOWN_DELAY then
			cooldowns.setCooldown(victimPlayer, name, COOLDOWN_DELAY)
			changed += 1
		end
	end
	-- (2) las habilidades LISTAS (sin instancia) -> 0.5 s nuevos
	for charName, names in pairs(EXE_ABILITY_COOLDOWNS) do
		if victimModel:HasTag(charName) then
			for _, name in ipairs(names) do
				if not folder:FindFirstChild(name) then
					cooldowns.createCooldown(victimPlayer, name, COOLDOWN_DELAY)
					changed += 1
				end
			end
		end
	end
	return changed
end

-- Flash blanco de 0.175 s sobre la victima (solo si no lleva ya un Highlight:
-- el dorado/rojo de i-frames del EXE es informacion de juego y manda).
local function flashVictim(victimModel)
	if victimModel:FindFirstChildOfClass("Highlight") then
		return false
	end
	local highlight = Instance.new("Highlight")
	highlight.Name = "TheKitHitFlash"
	highlight.FillTransparency = 0.65
	highlight.FillColor = Color3.new(1, 1, 1)
	highlight.OutlineTransparency = 1
	highlight.Adornee = victimModel
	highlight.Parent = victimModel
	TweenService:Create(highlight, TweenInfo.new(FLASH_TIME), { FillTransparency = 1 }):Play()
	Debris:AddItem(highlight, FLASH_TIME + 0.005)
	return true
end

local function flatUnit(from: Vector3, to: Vector3): Vector3
	local flat = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	if flat.Magnitude < 0.05 then
		return Vector3.new(0, 0, 0)
	end
	return flat.Unit
end

-- Aturde a la victima desde la posicion de la bala (DamageModule.Stun del original).
local function stunTarget(character, targetModel, pelletPosition)
	local targetHrp = targetModel:FindFirstChild("HumanoidRootPart")
	local targetHum = targetModel:FindFirstChildOfClass("Humanoid")
	if not targetHrp or not targetHrp:IsA("BasePart") or not targetHum or targetHum.Health <= 0 then
		return false
	end
	local dir = flatUnit(pelletPosition, targetHrp.Position)
	if dir.Magnitude < 0.01 then
		dir = flatUnit(character:GetPivot().Position, targetHrp.Position)
	end
	local knockbackInfo = {
		vector = dir * KNOCKBACK,
		duration = KNOCK_DURATION,
		power = KNOCK_POWER,
	}
	local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
	local applied = stunning.ApplyStun(targetPlayer or targetModel, STUN_DURATION, character, knockbackInfo, DAMAGE_KEY)
	return applied == true
end

-- Bala cosmética (el CosmeticBullet del FastCast original): un Neon pequeño
-- anclado que viaja con la simulacion y se destruye al terminar.
local function newPellet(position, charged)
	local pellet = Instance.new("Part")
	pellet.Name = charged and "TheKitBigPellet" or "TheKitPellet"
	local size = charged and BIG_PELLET_SIZE or PELLET_SIZE
	pellet.Size = Vector3.new(size, size, size)
	pellet.Shape = Enum.PartType.Ball
	pellet.Material = Enum.Material.Neon
	pellet.Color = PELLET_COLOR
	pellet.Anchored = true
	pellet.CanCollide = false
	pellet.CanQuery = false
	pellet.CanTouch = false
	pellet.CastShadow = false
	pellet.CFrame = CFrame.new(position)
	pellet.Parent = workspace
	return pellet
end

local function onPelletHit(player, character, charged, pelletPosition)
	local victims = findVictimsAt(pelletPosition, character)
	if #victims == 0 then
		return false
	end
	for _, victim in ipairs(victims) do
		if charged then
			-- original: solo si la victima no tiene i-frames (ApplyStun ya lo decide)
			stunTarget(character, victim, pelletPosition)
		else
			delayExeCooldowns(victim)
			flashVictim(victim)
		end
	end
	return true
end

-- Proyectil del servidor (FastCast del original): avanza a la velocidad del
-- disparo hasta chocar con el MUNDO (paredes, suelo) o hasta que su radio de
-- 5 studs pise una hitbox valida; la bala atraviesa personajes (el original
-- excluye Players.Zombies / Players.Users del raycast del mundo).
local function fireProjectile(player, character, hrp, direction, charged)
	local speed = charged and SPEED_CHARGED or SPEED_NORMAL
	local position = hrp.Position
	local pellet = newPellet(position, charged)
	local exclude = { character }
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			table.insert(exclude, plr.Character)
		end
	end
	for _, model in ipairs(CollectionService:GetTagged("decoy")) do
		table.insert(exclude, model)
	end
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = exclude

	local step = speed / SIM_HZ
	local subSteps = 4 -- sub-pasos de <= 2.5 studs: el radio de 5 nunca salta una hitbox
	local sub = step / subSteps
	local travelled = 0
	while travelled < MAX_RANGE do
		if not player.Parent or not character.Parent then
			break
		end
		task.wait(1 / SIM_HZ)
		local stop = false
		for _ = 1, subSteps do
			local result = workspace:Raycast(position, direction * sub, rayParams)
			if result then
				position = result.Position
				stop = true
				break
			end
			position += direction * sub
			travelled += sub
			if onPelletHit(player, character, charged, position) then
				stop = true -- la bala desaparece en el primer impacto (original)
				break
			end
		end
		pellet.CFrame = CFrame.new(position)
		if stop then
			break
		end
	end
	pellet:Destroy()
end

-- // HABILIDADES //

-- CLIENTE -> thekitFire(direction): un disparo de la Pistola.
function thekit.fire(player, direction)
	if typeof(direction) ~= "Vector3" then
		return
	end
	local magnitude = direction.Magnitude
	if magnitude < 0.5 or magnitude > 200 or magnitude ~= magnitude then
		return
	end
	local character, hrp = getKitCharacter(player)
	if not character or isFrozen(character) then
		return
	end
	local s = stateOf(player)
	if s.charging then
		return -- original: no dispara mientras carga
	end
	local now = os.clock()
	if now - s.lastShotAt < FIRE_MIN_GAP then
		return -- limite de ritmo del servidor (el cliente dispara cada 0.2 s)
	end
	s.lastShotAt = now
	local unit = direction / magnitude

	local charged = s.charged
	if charged then
		cooldowns.createCooldown(player, CHARGE_CD, COOLDOWNS.CHARGE_FIRED)
		releaseCharge(player, character)
	end
	playRigSound(character, charged and "BigFire" or "Fire")
	fireProjectile(player, character, hrp, unit, charged)
end

-- CLIENTE -> thekitJumpSound(kind): la pasiva de doble salto del original
-- (KitPassivesClient) pedia al servidor el sonido Jump / DoubleJump del rig
-- (HRP) por su propio RemoteEvent para que lo oyera todo el mundo. Cosmetico:
-- solo acepta "Jump" | "DoubleJump", con ritmo maximo de 5 por segundo.
local lastJumpSound = {} -- [Player] = os.clock()
function thekit.jumpSound(player, kind)
	if kind ~= "Jump" and kind ~= "DoubleJump" then
		return
	end
	local now = os.clock()
	if lastJumpSound[player] and now - lastJumpSound[player] < 0.2 then
		return
	end
	lastJumpSound[player] = now
	local character = getKitCharacter(player)
	if character then
		playRigSound(character, kind)
	end
end

-- CLIENTE -> thekitChargeUp(): pulsar Q.
function thekit.chargeUp(player)
	local character = getKitCharacter(player)
	if not character or isFrozen(character) then
		return
	end
	local s = stateOf(player)
	-- original: Q con la carga hecha = cancelar (cd 3)
	if s.charged then
		cooldowns.createCooldown(player, CHARGE_CD, COOLDOWNS.CHARGE_CANCEL)
		releaseCharge(player, character)
		return
	end
	if s.charging then
		return
	end
	-- original: solo empieza si el cd esta listo
	if cooldowns.isOnCooldown(player, CHARGE_CD) then
		return
	end
	s.charging = true
	cooldowns.createCooldown(player, CHARGE_CD, COOLDOWNS.CHARGE_START)
	cooldowns.createCooldown(player, PISTOL_CD, COOLDOWNS.CHARGE_START) -- Pistola bloqueada durante la carga
	echoChargeState(player, "charging")
	setChargeShotScale(character, 1, CHARGE_TIME)
	playRigSound(character, "Charge")
	s.token += 1
	local token = s.token
	task.delay(0.9, function()
		if state[player] ~= s or s.token ~= token or not s.charging then
			return
		end
		playRigSound(character, "ChargeLoop")
	end)
	task.delay(CHARGE_TIME, function()
		if state[player] ~= s or s.token ~= token or not s.charging then
			return
		end
		s.charging = false
		s.charged = true
		echoChargeState(player, "charged")
	end)
end

-- Muerte: suelta la carga (el original la suelta al llegar a 0 de vida) y
-- reproduce el sonido Die del rig (pasiva FRAGILE: 15 HP, muere de un golpe).
-- La vigilancia cuelga de la barra del jugador (displayPlayers.<nombre>.health,
-- creada por el morph en su primera seleccion y reutilizada en las rondas
-- siguientes), asi cubre todas las rondas sin depender de respawns; el tag
-- "thekit" se comprueba en el momento de la muerte.
-- Reparto aleatorio en un rango { min, max }
local function randomBetween(range)
	return range[1] + math.random() * (range[2] - range[1])
end

-- [S75] Explota el rig de The Kit: una sola vez por personaje. Devuelve true si exploto.
local function explodeKitRig(character)
	if character:GetAttribute("TheKitExploded") then
		return false
	end
	local rig = getRig(character)
	if not rig then
		return false
	end
	character:SetAttribute("TheKitExploded", true)
	local rigRoot = rig:FindFirstChild("HumanoidRootPart")
	local center = rigRoot and rigRoot:IsA("BasePart") and rigRoot.Position or nil

	-- 1) piezas sueltas: fuera las juntas del rig y la soldadura al avatar invisible
	for _, descendant in ipairs(rig:GetDescendants()) do
		if descendant:IsA("Motor6D") or descendant:IsA("Weld") or descendant:IsA("WeldConstraint") or descendant:IsA("Snap") then
			descendant:Destroy()
		end
	end
	-- la hitbox del personaje ya no sirve y seria un bloque invisible volando
	local hitbox = rig:FindFirstChild("collision")
	if hitbox then
		hitbox:Destroy()
	end
	-- el Humanoid del rig ya no debe mandar sobre nada (fuerza colisiones y estados cada frame)
	local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
	if rigHumanoid then
		rigHumanoid:Destroy()
	end

	-- 2) los restos viven sueltos en el Workspace: no desaparecen cuando el juego
	--    recoge el personaje muerto
	rig.Name = EXPLODE_DEBRIS_NAME
	rig.Parent = workspace

	-- 3) fisica: cada pieza sale despedida desde el centro del cuerpo
	for _, part in ipairs(rig:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = false
			local visible = part.Transparency < 0.9
			part.CanCollide = visible -- las piezas invisibles atraviesan todo
			if visible then
				pcall(function()
					part.CollisionGroup = "Default" -- rebotan en el suelo (el grupo fantasma no choca con nada)
				end)
			end
			if center then
				local offset = part.Position - center
				local flat = Vector3.new(offset.X, 0, offset.Z)
				if flat.Magnitude < 0.1 then
					flat = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5)
				end
				if flat.Magnitude < 0.01 then
					flat = Vector3.xAxis
				end
				local velocity = flat.Unit * randomBetween(EXPLODE_OUTWARD) + Vector3.new(0, randomBetween(EXPLODE_UP), 0)
				part.AssemblyLinearVelocity = velocity
				pcall(function()
					part:ApplyAngularImpulse(Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * EXPLODE_SPIN)
				end)
			end
		end
	end
	Debris:AddItem(rig, EXPLODE_LIFETIME)
	return true
end

-- Muerte de The Kit: suelta la carga, suena "Die" y el cuerpo explota (una sola vez)
local function onKitDeath(player, character)
	if character:GetAttribute("TheKitDeathHandled") then
		return
	end
	character:SetAttribute("TheKitDeathHandled", true)
	releaseCharge(player, character)
	playRigSound(character, "Die") -- antes de soltar el rig: el sonido vive en su raiz
	local exploded = explodeKitRig(character)
	print(string.format("[THEKIT-ABILITIES-SV] %s The Kit ha muerto: carga soltada, sonido Die%s.", BUILD, exploded and ", cuerpo explotado en pedazos" or ""))
end

-- El tag "dead" del TD tambien dispara la muerte (cobertura cuando la salud del
-- panel todavia no ha llegado a 0: muertes por ejecucion, etc.)
local function watchDeadTag(instance)
	if not instance:IsA("Model") or not instance:HasTag("thekit") then
		return
	end
	local player = Players:GetPlayerFromCharacter(instance)
	if not player then
		return
	end
	task.spawn(function()
		onKitDeath(player, instance)
	end)
end
CollectionService:GetInstanceAddedSignal("dead"):Connect(watchDeadTag)

local function watchHealth(player, health)
	health:GetPropertyChangedSignal("Value"):Connect(function()
		if health.Value > 0 or not player.Parent then
			return
		end
		local character = player.Character
		if character and character:HasTag("thekit") then
			onKitDeath(player, character)
		end
	end)
end

local function watchDisplayFolder(child)
	if not child:IsA("Folder") then
		return
	end
	local player = Players:FindFirstChild(child.Name)
	if not player then
		return
	end
	-- morphs (createDisplayFolder) parenta la carpeta ANTES de crear "health":
	-- en el instante del ChildAdded todavia no existe -> se espera (bench S74:
	-- sin esto la muerte de The Kit nunca se vigilaba)
	local health = child:FindFirstChild("health")
	if not health then
		task.spawn(function()
			local waited = child:WaitForChild("health", 30)
			if waited and waited:IsA("NumberValue") and child.Parent then
				watchHealth(player, waited)
			end
		end)
		return
	end
	if not health:IsA("NumberValue") then
		return
	end
	watchHealth(player, health)
end


displayPlayers.ChildAdded:Connect(watchDisplayFolder)
for _, child in ipairs(displayPlayers:GetChildren()) do
	watchDisplayFolder(child)
end

-- // LIMPIEZA //
Players.PlayerRemoving:Connect(function(player)
	state[player] = nil
	lastJumpSound[player] = nil
end)

print("[THEKIT-ABILITIES-SV] " .. BUILD .. " Modulo de habilidades de The Kit (Pistol [F] " .. FIRE_INTERVAL .. " s entre disparos, velocidad " .. SPEED_NORMAL .. " / " .. SPEED_CHARGED .. " cargado; Charge Up [Q] " .. CHARGE_TIME .. " s, cd " .. COOLDOWNS.CHARGE_FIRED .. " / cancel " .. COOLDOWNS.CHARGE_CANCEL .. ", stun " .. STUN_DURATION .. " s; cooldowns del EXE a " .. COOLDOWN_DELAY .. " s por impacto) cargado en ServerScriptService > game > abilities > thekit.")
return thekit
