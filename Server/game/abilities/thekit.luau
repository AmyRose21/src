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
--   fastcast + CosmeticBullet (workspace.Hitboxes) -> [S76] la bala la simula y dibuja el CLIENTE
--                                               desde el arma del rig que ve (pistol.luau +
--                                               TheKitPellet); el servidor solo valida el aviso
--                                               de impacto (thekit.hit: ventana del disparo,
--                                               hitbox, linea de vision, direccion)
--   hitboxmodule.createRadius(pos, 5, Terminators) -> GetPartBoundsInRadius(pos, 5) sobre partes
--                                               "collision"/"blockHitbox" de modelos exe/decoy
--   "cooldowns del Terminator a 0.5"         -> delayExeCooldowns(): los que corren y les quedan
--                                               <= 0.5 s se fijan en 0.5 (cooldowns.setCooldown)
--                                               y las habilidades LISTAS se crean con 0.5 s
--                                               (cooldowns.createCooldown) — en el TD un cooldown
--                                               listo NO tiene instancia (se destruye al llegar a 0)
--   DamageModule.Stun(v, 2, 25, pos, plr)    -> stunning.ApplyStun(v, 2, char, {vector=dir*25,
--                                               duration=1, power=(150000,0,150000)}, dano)
--                                               [S76] el disparo cargado hace 25-45 segun la
--                                               distancia recorrida ({key, value} de stunning)
--   (nuevo en S76, pedido de la duena)       -> la bala NORMAL tambien hace dano:
--                                               stunning.ApplyDamage(victima, "TheKitPistol") = 1.6
--   Beta Save & Load (habilidad beta)        -> [S76/S77] thekit.save / thekit.load de este modulo:
--                                               E guarda un punto (marca amarilla en el mapa; dura
--                                               hasta morir, moverlo cuesta 1 s de cd y 5 s de
--                                               espera); al morir (siempre explota) la pantalla
--                                               pide ESPACIO 10 s: vuelve al punto con la vida al
--                                               maximo, i-frames y +30 % de velocidad 2.5 s, 4 s
--                                               sin ser rastreado y empujon al asesino campeador;
--                                               solo en LMS hay 3 cargas y luego la X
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
--     thekitFire       (direction)   un disparo (el cliente lo manda cada 0.2 s con F mantenido);
--                                    [S76] direction = hacia donde mira la camara (unitario)
--     thekitHit        (target, position)  [S76] la bala del cliente toco la hitbox de ese modelo
--     thekitChargeUp   ()            pulsar Q (carga, o cancela si ya estaba cargado)
--     thekitJumpSound  ("Jump"|"DoubleJump")  sonido de salto de la pasiva (cosmetico, replicado)
--     thekitSave       ()            [S76] guardar el punto (E)
--     thekitLoad       ()            [S76] ESPACIO en la pantalla de muerte con save
--   SERVIDOR -> CLIENTE (abilitiesRemote:FireClient)
--     thekitChargeState ("charging" | "charged" | "none")  eco del estado de la carga (al dueno:
--                                                          animacion del rig + icono de la habilidad)
--     thekitShotVisual (personaje, origen, direccion, cargado)  [S76] a los DEMAS jugadores:
--                                                          dibujar la bala desde el arma del rig
--     atributos del personaje: TheKitLoadPending / TheKitLoadUntil (muerte con save: la GUI del
--                                    cliente cambia a "presiona ESPACIO") y TheKitSaveReady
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
local guiModule = require(serverGameFolder:FindFirstChild("gui")) -- [S77] velocidad base tras el revive
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects")) -- [S77] sonido del empujon anti-campeo
local speedEffects = require(modules:FindFirstChild("speedEffects")) -- [S77] +30 % de velocidad al revivir
local abilitiesRemote = ReplicatedStorage:WaitForChild("remotes"):WaitForChild("abilities")

local BUILD = "S77"

-- // CONSTANTES (del dump; edita aqui para ajustar) //
local PISTOL_CD = "thekitPistolCooldown"
local CHARGE_CD = "thekitChargeUpCooldown"
local DAMAGE_KEY = "TheKitStun"
local DAMAGE_NORMAL_KEY = "TheKitPistol" -- clave de la bala normal en stunning.DAMAGE_VALUES
local DAMAGE_CHARGED_KEY = "TheKitChargedShot" -- clave de la cargada (lleva su valor por distancia)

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
local HIT_RADIUS = 7.5           -- original: hitboxmodule.createRadius(p11.Position, 5, ...); [S77] +50 % de area
local MAX_RANGE = 400            -- alcance maximo del disparo (studs)
-- [S76 · BALAS DESDE EL CUERPO DEL CLIENTE] La bala la dibuja y la sigue el CLIENTE
-- (pistol.luau): nace del arma del rig que el jugador ve y, al pisar una hitbox de EXE,
-- avisa al servidor con thekitHit. El servidor ya no simula el proyectil: solo valida
-- (ritmo, estado, ventana del disparo, distancia, hitbox y linea de vision) y aplica el efecto.
local HIT_WINDOW = 3             -- s: tiempo maximo entre el disparo y su impacto
local HIT_SLACK = 6              -- studs de tolerancia entre el punto de impacto y la hitbox
local HIT_MIN_COS = 0.5          -- coseno minimo entre la direccion del disparo y la del impacto (60 grados)
local HIT_MIN_GAP = 0.05         -- s minimo entre dos avisos de impacto del mismo jugador
local LOS_GRACE = 8              -- studs iniciales de la linea de vision sin comprobar (el servidor ve al personaje un poco atras)
-- [S76 · DAÑO] Las balas de The Kit ahora hacen dano al asesino. La normal: 1.6 por bala
-- (1 x 1.6, la convencion de stunning.DAMAGE_VALUES). La cargada: 25 a 45 segun la
-- distancia recorrida (45 de cerca, 25 de lejos; entre medias, lineal).
local DAMAGE_NORMAL = 1.6
local DAMAGE_CHARGED_NEAR = 45
local DAMAGE_CHARGED_FAR = 25
local DAMAGE_CHARGED_NEAR_DIST = 20 -- studs: hasta aqui, dano maximo
local DAMAGE_CHARGED_FAR_DIST = 150 -- studs: desde aqui, dano minimo
stunning.DAMAGE_VALUES[DAMAGE_KEY] = 0 -- clave del aturdimiento (el original no hace dano); desde
                                       -- S76 el disparo cargado lleva su dano por distancia ({key, value})
stunning.DAMAGE_VALUES[DAMAGE_NORMAL_KEY] = DAMAGE_NORMAL
local STUN_DURATION = 2          -- original: damagemodule.Stun(v12, 2, 25, ...)
local KNOCKBACK = 25             -- original: 25
local KNOCK_POWER = Vector3.new(150000, 0, 150000) -- LinearVelocity "StunVelocity" del original
local KNOCK_DURATION = 1
local COOLDOWN_DELAY = 0.5       -- original: todo cooldown del Terminator <= 0.5 pasa a 0.5
local FLASH_TIME = 0.175         -- original: Highlight blanco
-- [S76 · SAVE & LOAD (habilidad beta)] E: guarda un punto. Si The Kit muere con un save,
-- la pantalla de muerte pide ESPACIO: vuelve al punto guardado con la vida al maximo y
-- el save se consume. Sin save: muerte normal.
-- [S77 · reglas nuevas de la duena] El save dura indefinidamente hasta morir. Lanzar la
-- habilidad cuesta 1 s de enfriamiento; volver a MOVER el save exige esperar 5 s desde el
-- ultimo guardado. Al cargar ya no hay enfriamiento de 30 s. Cuando The Kit queda solo
-- (LMS) solo puede cargar 3 veces: agotadas, la habilidad queda bloqueada (X en el icono).
local SAVE_CD = "thekitSaveCooldown"
local SAVE_COOLDOWN = 1          -- s de enfriamiento del icono tras cada guardado
local SAVE_MOVE_GAP = 5          -- s minimo entre dos guardados (mover el save)
local LMS_MAX_LOADS = 3          -- cargas permitidas mientras The Kit este solo (LMS)
local EXHAUSTED_ATTR = "TheKitSaveExhausted" -- atributo del JUGADOR: habilidad agotada (X)
-- [S77] 10 s para pulsar ESPACIO. El espectador del TD sale a los 6 s: mientras dure la
-- espera se mantiene oculto (abajo) y se muestra si la muerte acaba siendo real.
local LOAD_WINDOW = 10           -- s tras morir con save para pulsar ESPACIO (despues: muerte real)
local DEATH_FREEZE_WINDOW = 7.5  -- s: hasta cuando la muerte del TD puede anclar todavia la raiz
local KIT_MAX_HEALTH = 15        -- ficha de PursuitCore (Health = 15), respaldo si la barra no trae maxHealth
local SAVE_MARKER_NAME = "TheKitSavePoint"
local SAVE_PENDING_ATTR = "TheKitLoadPending"
local SAVE_DEADLINE_ATTR = "TheKitLoadUntil" -- workspace:GetServerTimeNow() en el que caduca la espera
local SAVE_READY_ATTR = "TheKitSaveReady"
-- [S77 · AL REVIVIR] i-frames y +30 % de velocidad durante 2.5 s (sustituye al bonus de
-- revive del TD, que da 10 s y otra velocidad). Ademas, anti-campeo: 4 s sin poder ser
-- rastreado por el asesino (el indicador de Kolossos / Tails Doll no lo marca) y, si un
-- asesino esta campeando la estrella, sale despedido: aturdimiento y empuje hacia atras
-- como la autodestruccion de Metal Sonic (6 s, empuje 65, radio 50) pero mas corto.
local REVIVE_SPEED_ID = "thekitRevive"
local REVIVE_SPEED_MULT = 1.3    -- +30 %
local REVIVE_SPEED_TIME = 2.5    -- s
local REVIVE_IFRAME_TIME = 2.5   -- s (tag "iframes" del TD)
local UNTRACKABLE_TAG = "KitUntrackable"
local UNTRACKABLE_TIME = 4       -- s
local CAMP_RADIUS = 30           -- studs desde el punto guardado: un asesino mas cerca esta campeando
local CAMP_STUN = 2              -- s de aturdimiento al asesino campeador (Metal: 6)
local CAMP_KNOCKBACK = 45        -- empuje hacia atras (Metal: 65)
local CAMP_KNOCK_DURATION = 1    -- s
local CAMP_KNOCK_POWER = Vector3.new(25000, 0, 25000)
-- [S77 · BLOQUEO DE KOLOSSOS] La bala CARGADA se puede bloquear (las de la pistola no):
-- Kolossos pierde su bloqueo y The Kit rebota aturdido (el patron del drop dash de Sonic).
local BLOCK_STUN = 1.5           -- s
local BLOCK_KNOCKBACK = 55
-- [S75 · MUERTE] En PursuitCore, al morir, el cuerpo de The Kit sale despedido en
-- pedazos. Aqui: copias sueltas de las piezas visibles del rig salen volando, rebotan
-- en el suelo y desaparecen solas. [S77] Pasa SIEMPRE al llegar a 0 de vida.
local EXPLODE_LIFETIME = 6            -- segundos antes de que los restos (el cadaver) desaparezcan
-- Numeros de referencia: LocalEffectsModule/DebrisThrower del dump (x/z entre -f y f,
-- y entre 0.8f y 1.3f, giro +-10 rad/s). f = 26: se nota, sin salir disparadas.
local EXPLODE_OUTWARD = { 18, 36 }    -- velocidad hacia fuera (studs/s, min / max)
local EXPLODE_UP = { 22, 42 }         -- velocidad hacia arriba (studs/s, min / max)
local EXPLODE_SPIN = 10               -- velocidad angular (rad/s, +- este valor) en cada eje
local EXPLODE_DEBRIS_NAME = "TheKitDebris"
-- piezas del rig que nunca entran en la explosion (invisibles o con malla a escala 0)
local DEBRIS_SKIP = { ChargeShot = true, collision = true, blockHitbox = true, Hurtbox = true }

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
		-- -inf = nunca (el primer disparo pasa). shot = disparo abierto a UN impacto del cliente
		s = { charging = false, charged = false, token = 0, lastShotAt = -math.huge, shot = nil }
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
local function stunTarget(character, targetModel, pelletPosition, damageValue)
	local targetHrp = targetModel:FindFirstChild("HumanoidRootPart")
	local targetHum = targetModel:FindFirstChildOfClass("Humanoid")
	if not targetHrp or not targetHrp:IsA("BasePart") or not targetHum or targetHum.Health <= 0 then
		return false
	end
	-- [S77 · BLOQUEO DE KOLOSSOS] La bala CARGADA si se bloquea (las de la pistola no):
	-- Kolossos pierde su bloqueo y The Kit rebota: 1.5 s aturdido (con la nueva regla de
	-- PursuitCore, al suelo) y empujado hacia atras (el patron del drop dash de Sonic).
	if targetModel:HasTag("blocking") then
		targetModel:RemoveTag("blocking")
		local away = flatUnit(targetHrp.Position, character:GetPivot().Position)
		if away.Magnitude < 0.01 then
			away = Vector3.zAxis
		end
		local kitPlayer = Players:GetPlayerFromCharacter(character)
		pcall(function()
			soundEffects.playSound(kitPlayer or character, "blocked")
		end)
		if kitPlayer then
			stunning.ApplyStun(kitPlayer, BLOCK_STUN, targetModel, {
				vector = away * BLOCK_KNOCKBACK + Vector3.new(0, 15, 0),
				duration = 0.5,
				power = Vector3.new(20000, 20000, 20000),
			})
		end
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
	local damage = damageValue
	if type(damage) == "number" and damage > 0 then
		damage = { key = DAMAGE_CHARGED_KEY, value = damage } -- [S60] dano numerico con clave
	else
		damage = DAMAGE_KEY
	end
	local applied = stunning.ApplyStun(targetPlayer or targetModel, STUN_DURATION, character, knockbackInfo, damage)
	return applied == true
end

-- Boca del arma del rig (donde nace la bala para los demas jugadores). Si el rig no
-- trae Weapon, la raiz del personaje.
local function getWeaponMuzzle(character)
	local rig = getRig(character)
	local weapon = rig and rig:FindFirstChild("Weapon")
	if weapon and weapon:IsA("BasePart") then
		return weapon.Position
	end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	return hrp and hrp.Position or character:GetPivot().Position
end

-- Daño de la bala cargada segun la distancia recorrida (45 cerca -> 25 lejos)
local function chargedDamageFor(distance)
	if distance <= DAMAGE_CHARGED_NEAR_DIST then
		return DAMAGE_CHARGED_NEAR
	end
	if distance >= DAMAGE_CHARGED_FAR_DIST then
		return DAMAGE_CHARGED_FAR
	end
	local t = (distance - DAMAGE_CHARGED_NEAR_DIST) / (DAMAGE_CHARGED_FAR_DIST - DAMAGE_CHARGED_NEAR_DIST)
	return DAMAGE_CHARGED_NEAR + (DAMAGE_CHARGED_FAR - DAMAGE_CHARGED_NEAR) * t
end

-- Linea de vision del tirador (servidor) al punto de impacto. Los primeros LOS_GRACE
-- studs no se comprueban: el servidor ve al personaje un poco detras de donde lo ve su
-- dueno (latencia x velocidad). El resto del trayecto tiene que estar libre de paredes.
local function hasLineOfSight(fromPosition, toPosition, character, target)
	local exclude = { character, target }
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character then
			table.insert(exclude, plr.Character)
		end
	end
	for _, model in ipairs(CollectionService:GetTagged("decoy")) do
		table.insert(exclude, model)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.RespectCanCollide = true
	params.IgnoreWater = true
	local delta = toPosition - fromPosition
	local distance = delta.Magnitude
	if distance <= LOS_GRACE then
		return true
	end
	local unit = delta / distance
	local result = workspace:Raycast(fromPosition + unit * LOS_GRACE, unit * (distance - LOS_GRACE), params)
	return result == nil
end

-- Aplica el efecto de un impacto VALIDADO (una sola vez por disparo).
local function applyHit(player, character, charged, target, position, distance)
	if charged then
		-- original: solo si la victima no tiene i-frames (ApplyStun ya lo decide). [S76] daño 25-45
		stunTarget(character, target, position, chargedDamageFor(distance))
	else
		delayExeCooldowns(target)
		flashVictim(target)
		local targetPlayer = Players:GetPlayerFromCharacter(target)
		stunning.ApplyDamage(targetPlayer or target, DAMAGE_NORMAL_KEY)
	end
end

-- // HABILIDADES //

-- CLIENTE -> thekitFire(direction): un disparo de la Pistola. [S76] El servidor NO
-- simula la bala: valida (vivo, sin carga en curso, ritmo) y deja el disparo abierto a
-- un impacto del cliente. La bala la dibuja el cliente desde el arma de The Kit.
function thekit.fire(player, direction)
	if typeof(direction) ~= "Vector3" then
		return
	end
	local magnitude = direction.Magnitude
	if magnitude < 0.5 or magnitude > 200 or direction ~= direction then
		return
	end
	local character = getKitCharacter(player)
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
	s.shot = { charged = charged, at = now, used = false, unit = unit }

	-- dibujo para los DEMAS jugadores: desde el arma del rig que el servidor ve
	local origin = getWeaponMuzzle(character)
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player then
			abilitiesRemote:FireClient(other, "thekitShotVisual", character, origin, unit, charged)
		end
	end
end

-- CLIENTE -> thekitHit(target, position): la bala del cliente piso una hitbox. El
-- servidor valida el aviso y aplica el efecto UNA vez por disparo.
function thekit.hit(player, target, position)
	local character, hrp = getKitCharacter(player)
	if not character or not hrp then
		return
	end
	local s = stateOf(player)
	local shot = s.shot
	if not shot or shot.used or os.clock() - shot.at > HIT_WINDOW then
		return -- sin disparo reciente, o ya uso su impacto
	end
	if typeof(target) ~= "Instance" or not target:IsA("Model") or not target.Parent then
		return
	end
	if not (target:HasTag("exe") or target:HasTag("decoy")) then
		return
	end
	if target == character or typeof(position) ~= "Vector3" or position ~= position then
		return
	end
	-- limite de ritmo propio (este mensaje no pasa por el throttle del remote): por encima de
	-- las comprobaciones baratas, antes de recorrer el objetivo y lanzar el rayo de vision
	local hitNow = os.clock()
	if s.lastHitAt and hitNow - s.lastHitAt < HIT_MIN_GAP then
		return
	end
	s.lastHitAt = hitNow
	-- distancia del tirador al punto de impacto y cercania a la hitbox del objetivo
	local distance = (position - hrp.Position).Magnitude
	if distance > MAX_RANGE + 20 then
		return
	end
	-- la hitbox puede ser hija directa del modelo (rigs del morph) o vivir dentro del torso /
	-- la raiz (dummies del TD): se busca a cualquier profundidad y se toma la mas cercana
	local hitbox, hitboxDistance = nil, math.huge
	for _, part in ipairs(target:GetDescendants()) do
		if part:IsA("BasePart") and (part.Name == "collision" or part.Name == "blockHitbox") then
			local partDistance = (part.Position - position).Magnitude
			if partDistance < hitboxDistance then
				hitbox, hitboxDistance = part, partDistance
			end
		end
	end
	if not hitbox or hitboxDistance > HIT_RADIUS + HIT_SLACK then
		return
	end
	-- el impacto tiene que estar hacia donde se disparo (el aviso del cliente no puede
	-- inventar un blanco en otra direccion); muy de cerca no se mide (la bala nace en el arma)
	local toImpact = position - hrp.Position
	if toImpact.Magnitude > HIT_SLACK and toImpact.Unit:Dot(shot.unit) < HIT_MIN_COS then
		return
	end
	if not hasLineOfSight(hrp.Position, position, character, target) then
		return
	end
	shot.used = true
	applyHit(player, character, shot.charged, target, position, distance)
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

-- [S75 · MUERTE] En PursuitCore, al morir, el cuerpo de The Kit sale despedido en
-- pedazos (pasiva FRAGILE: 15 HP, muere de un golpe).
-- [S77] La explosion sale SIEMPRE que la vida llega a 0 (con save incluido: la muerte
-- tiene que verse convincente). Lo que cambia con un save es lo que pasa despues: el
-- cuerpo REAL queda oculto a la espera de ESPACIO (vuelve a verse al cargar), mientras
-- los restos de la explosion (el "cadaver") siguen en el suelo hasta desaparecer.
-- Reparto aleatorio en un rango { min, max }
local function randomBetween(range)
	return range[1] + math.random() * (range[2] - range[1])
end

-- La explosion: una copia suelta de cada pieza VISIBLE del rig. El rig en si no se toca
-- (devuelve el modelo de restos y cuantas piezas son).
local function spawnDebris(character)
	local rig = getRig(character)
	if not rig then
		return nil, 0
	end
	character:SetAttribute("TheKitExploded", true)
	local rigRoot = rig:FindFirstChild("HumanoidRootPart")
	local center = rigRoot and rigRoot:IsA("BasePart") and rigRoot.Position or character:GetPivot().Position

	local debris = Instance.new("Model")
	debris.Name = EXPLODE_DEBRIS_NAME
	local pieces = {}
	for _, part in ipairs(rig:GetDescendants()) do
		if part:IsA("BasePart") and part.Transparency < 0.9 and not DEBRIS_SKIP[part.Name] then
			local wasArchivable = part.Archivable
			part.Archivable = true
			local clone = part:Clone()
			part.Archivable = wasArchivable
			if clone then
				-- dentro de la copia no queda ni scripts, ni piezas que no deben verse, ni
				-- juntas: una junta clonada apuntaria a las piezas ORIGINALES del cuerpo y
				-- arrastraria los restos con el cuerpo real (que sigue oculto si hay save)
				for _, child in ipairs(clone:GetDescendants()) do
					if child:IsA("LuaSourceContainer") or child:IsA("JointInstance") or child:IsA("Constraint")
						or child:IsA("WeldConstraint") or DEBRIS_SKIP[child.Name] then
						child:Destroy()
					end
				end
				clone.Anchored = false
				clone.CanCollide = true -- las piezas visibles rebotan y ruedan
				clone.CanQuery = false
				clone.CanTouch = false
				clone.Massless = false
				pcall(function()
					clone.CollisionGroup = "Default" -- el grupo fantasma del cuerpo no choca con nada
				end)
				clone.Parent = debris
				table.insert(pieces, clone)
			end
		end
	end
	if #pieces == 0 then
		debris:Destroy()
		return nil, 0
	end
	-- el sonido Die vive en la raiz del rig (invisible): una copia en los restos para que
	-- suene aunque el cuerpo real se retire en el mismo instante
	local die = rig:FindFirstChild("Die", true)
	if die and die:IsA("Sound") then
		local dieCopy = die:Clone()
		dieCopy.Parent = pieces[1]
		dieCopy:Play()
		Debris:AddItem(dieCopy, 4)
	end
	debris.Parent = workspace

	-- fisica: cada pieza sale despedida desde el centro del cuerpo. [S76 · FIX] Las piezas
	-- que rodean a un jugador las simula SU cliente: la velocidad que les escribia el
	-- servidor se pisaba al instante. Cada pieza pasa a ser del servidor ANTES del impulso.
	for _, part in ipairs(pieces) do
		pcall(function()
			part:SetNetworkOwner(nil)
		end)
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
		part.AssemblyAngularVelocity = Vector3.new(
			(math.random() * 2 - 1) * EXPLODE_SPIN,
			(math.random() * 2 - 1) * EXPLODE_SPIN,
			(math.random() * 2 - 1) * EXPLODE_SPIN
		)
	end
	Debris:AddItem(debris, EXPLODE_LIFETIME)
	return debris, #pieces
end

-- // SAVE & LOAD (habilidad beta, S76 / S77) //
-- Un save por jugador y como maximo uno por vida: { cframe, marker, pending, pendingAt, token }.
-- El "archivo" es la marca amarilla que queda en el mapa (TheKitSavePoint).
local saves = {} -- [Player] = save
local lastSaveAt = {} -- [Player] = os.clock()
local saveExhausted = {} -- [Player] = true: LMS agotado (3 cargas), la habilidad queda bloqueada
local lmsLoads = {} -- [Player] = cargas hechas estando solo
local hiddenBodies = {} -- [Player] = { [instancia del rig] = transparencia original }
local globalFolder = ServerScriptService:FindFirstChild("global")
local signalsFolder = globalFolder and globalFolder:FindFirstChild("signals")
local roundStarted = signalsFolder and signalsFolder:FindFirstChild("roundStarted")

local function serverNow()
	if type(workspace.GetServerTimeNow) == "function" then
		local ok, value = pcall(function()
			return workspace:GetServerTimeNow()
		end)
		if ok and type(value) == "number" then
			return value
		end
	end
	return os.clock() -- respaldo (solo fuera de Roblox: banco de pruebas)
end

local function isLastManStanding()
	return ReplicatedStorage:GetAttribute("LMSActive") == true
end

local function setSpectateVisible(player, visible)
	local playerGui = player.PlayerGui
	local mainGui = playerGui and playerGui:FindFirstChild("gui")
	local hud = mainGui and mainGui:FindFirstChild("hud")
	local spectate = hud and hud:FindFirstChild("spectate")
	if spectate then
		spectate.Visible = visible
	end
end

-- El "archivo de guardado": una esfera amarilla neon con luz y el rótulo SAVE.
local function createSaveMarker(cframe)
	local marker = Instance.new("Part")
	marker.Name = SAVE_MARKER_NAME
	marker.Shape = Enum.PartType.Ball
	marker.Size = Vector3.new(1, 1, 1)
	marker.Color = Color3.fromRGB(255, 225, 70)
	marker.Material = Enum.Material.Neon
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanQuery = false
	marker.CanTouch = false
	marker.CFrame = cframe
	local light = Instance.new("PointLight")
	light.Color = marker.Color
	light.Range = 10
	light.Brightness = 1.5
	light.Parent = marker
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Label"
	billboard.Size = UDim2.fromOffset(90, 24)
	billboard.StudsOffset = Vector3.new(0, 1.6, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = marker
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = "SAVE"
	label.TextColor3 = marker.Color
	label.TextStrokeTransparency = 0.2
	label.Parent = billboard
	marker.Parent = workspace
	return marker
end

-- Quita el save de un jugador (marca incluida) y anula cualquier espera de ESPACIO.
local function clearSave(player)
	local save = saves[player]
	if not save then
		return
	end
	save.token += 1
	save.pending = false
	if save.marker then
		if save.marker.Parent then
			save.marker:Destroy()
		end
		save.marker = nil
	end
	saves[player] = nil
	local character = player.Character
	if character then
		character:SetAttribute(SAVE_READY_ATTR, nil)
		character:SetAttribute(SAVE_PENDING_ATTR, nil)
		character:SetAttribute(SAVE_DEADLINE_ATTR, nil)
	end
end

-- Habilidad agotada (LMS): la bloquea en el servidor y avisa al cliente (la X del icono)
local function setSaveExhausted(player, exhausted)
	saveExhausted[player] = exhausted and true or nil
	player:SetAttribute(EXHAUSTED_ATTR, exhausted and true or nil)
	if exhausted then
		clearSave(player) -- sin mas cargas, el save que tuviera ya no sirve
	end
end

-- [S77] Cuerpo real oculto mientras espera ESPACIO (la explosion fue de sus copias)
local function hideRig(player, character)
	local rig = getRig(character)
	if not rig then
		return
	end
	local saved = {}
	for _, instance in ipairs(rig:GetDescendants()) do
		if instance:IsA("BasePart") or instance:IsA("Decal") then
			saved[instance] = instance.Transparency
			instance.Transparency = 1
		end
	end
	hiddenBodies[player] = saved
end

local function showRig(player)
	local saved = hiddenBodies[player]
	hiddenBodies[player] = nil
	if not saved then
		return
	end
	for instance, transparency in pairs(saved) do
		if instance.Parent then
			instance.Transparency = transparency
		end
	end
end

-- Muerte con save: el cuerpo real espera ESPACIO oculto; el espectador del TD (sale a los
-- 6 s) se mantiene escondido mientras dure la espera. Al agotarse el plazo la muerte es
-- real: el cuerpo se retira, el espectador sale y los restos siguen hasta desaparecer.
local function beginLoadWait(player, character, save)
	save.pending = true
	save.pendingAt = os.clock()
	save.token += 1
	local token = save.token
	character:SetAttribute(SAVE_DEADLINE_ATTR, serverNow() + LOAD_WINDOW)
	character:SetAttribute(SAVE_PENDING_ATTR, true)
	hideRig(player, character)
	task.spawn(function()
		while saves[player] == save and save.pending do
			setSpectateVisible(player, false)
			task.wait(0.25)
		end
	end)
	task.delay(LOAD_WINDOW, function()
		if saves[player] ~= save or not save.pending or save.token ~= token then
			return -- cargo, o el save ya no existe (nueva ronda, salida...)
		end
		save.pending = false
		character:SetAttribute(SAVE_PENDING_ATTR, nil)
		character:SetAttribute(SAVE_DEADLINE_ATTR, nil)
		print(string.format("[THEKIT-ABILITIES-SV] %s %s no pulso ESPACIO: la muerte de The Kit pasa a ser real.", BUILD, player.Name))
		clearSave(player) -- el save se pierde
		hiddenBodies[player] = nil
		local rig = character.Parent and getRig(character)
		if rig then
			rig:Destroy() -- el cuerpo real se retira; los restos (el cadaver) siguen su vida
		end
		if character.Parent and character:HasTag("dead") then
			setSpectateVisible(player, true) -- el espectador, como en cualquier muerte
		end
	end)
end

-- Muerte de The Kit: suelta la carga (el original la suelta al llegar a 0 de vida),
-- suena "Die" y el cuerpo explota SIEMPRE. La vigilancia cuelga de la barra del jugador
-- (displayPlayers.<nombre>.health, creada por el morph en su primera seleccion y
-- reutilizada en las rondas siguientes), asi cubre todas las rondas sin depender de
-- respawns; el tag "thekit" se comprueba en el momento de la muerte.
-- [S76 · SAVE & LOAD / S77] Si muere CON save (dentro de la partida), espera ESPACIO
-- durante LOAD_WINDOW segundos (atributo TheKitLoadPending, TheKitLoadUntil = fecha
-- limite en el reloj del servidor). Si no pulsa, muerte real.
local function onKitDeath(player, character)
	if character:GetAttribute("TheKitDeathHandled") then
		return
	end
	character:SetAttribute("TheKitDeathHandled", true)
	releaseCharge(player, character)
	-- el "Die" suena desde una copia dentro de los restos (el cuerpo real se retira o se
	-- oculta en este mismo instante); si no hubo restos, desde el propio rig
	local debris, pieces = spawnDebris(character)
	if not debris then
		playRigSound(character, "Die")
	end
	local save = saves[player]
	if save and not save.pending and (character:HasTag("in-game") or isStudio) then
		print(string.format("[THEKIT-ABILITIES-SV] %s %s The Kit ha muerto con un save (%d piezas): espera ESPACIO durante %d s (despues, muerte real).",
			BUILD, player.Name, pieces, LOAD_WINDOW))
		beginLoadWait(player, character, save)
		return
	end
	-- muerte real: el cuerpo se retira (los restos siguen hasta desaparecer)
	hiddenBodies[player] = nil
	local rig = character.Parent and getRig(character)
	if rig then
		rig:Destroy()
	end
	print(string.format("[THEKIT-ABILITIES-SV] %s %s The Kit ha muerto: carga soltada, sonido Die%s.", BUILD,
		player.Name, debris and string.format(", cuerpo explotado en %d pedazos", pieces) or ""))
end

-- CLIENTE -> thekitSave(): guardar el punto (E). Vivo, sin bloqueo, dentro de la partida y
-- con la habilidad sin agotar. Volver a guardar MUEVE el save (solo hay uno): cuesta 1 s
-- de enfriamiento y solo se puede cada 5 s.
function thekit.save(player)
	local character, hrp = getKitCharacter(player)
	if not character or not hrp or isFrozen(character) then
		return false
	end
	if not (character:HasTag("in-game") or isStudio) then
		return false
	end
	if saveExhausted[player] or player:GetAttribute(EXHAUSTED_ATTR) == true then
		return false -- LMS agotado
	end
	if cooldowns.isOnCooldown(player, SAVE_CD) then
		return false -- los 1 s del icono
	end
	local now = os.clock()
	if lastSaveAt[player] and now - lastSaveAt[player] < SAVE_MOVE_GAP then
		return false -- para mover el save hay que esperar 5 s desde el ultimo guardado
	end
	lastSaveAt[player] = now
	clearSave(player)
	local cframe = hrp.CFrame
	saves[player] = {
		cframe = cframe,
		marker = createSaveMarker(cframe),
		pending = false,
		pendingAt = 0,
		token = 0,
	}
	cooldowns.createCooldown(player, SAVE_CD, SAVE_COOLDOWN)
	character:SetAttribute(SAVE_READY_ATTR, true)
	print(string.format("[THEKIT-ABILITIES-SV] %s %s ha guardado su punto de carga (SAVE).", BUILD, player.Name))
	return true
end

-- [S77 · ANTI-CAMPEO] Un asesino campeando la estrella (a CAMP_RADIUS o menos del punto)
-- sale despedido al cargar: aturdimiento corto y empuje hacia atras.
local function repelCampers(player, character, position)
	local repelled = 0
	for _, other in ipairs(Players:GetPlayers()) do
		local otherCharacter = other.Character
		if otherCharacter and otherCharacter.Parent and otherCharacter:HasTag("exe") then
			local otherHrp = otherCharacter:FindFirstChild("HumanoidRootPart")
			if otherHrp and otherHrp:IsA("BasePart") and (otherHrp.Position - position).Magnitude <= CAMP_RADIUS then
				local away = flatUnit(position, otherHrp.Position)
				if away.Magnitude < 0.01 then
					away = Vector3.zAxis
				end
				local applied = stunning.ApplyStun(other, CAMP_STUN, character, {
					vector = away * CAMP_KNOCKBACK,
					duration = CAMP_KNOCK_DURATION,
					power = CAMP_KNOCK_POWER,
				})
				if applied == true then
					repelled += 1
				end
			end
		end
	end
	if repelled > 0 then
		pcall(function()
			soundEffects.playSound(player, "explosion")
		end)
	end
	return repelled
end

-- CLIENTE -> thekitLoad(): ESPACIO en la pantalla de muerte con save. Solo entra si hay
-- una espera en curso. Devuelve true si The Kit volvio al punto guardado.
function thekit.load(player)
	local save = saves[player]
	if not save or not save.pending then
		return false
	end
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not character.Parent or not character:HasTag("thekit") then
		return false
	end
	if not hrp or not hrp:IsA("BasePart") or not humanoid then
		return false
	end
	-- [S77] solo en LMS hay limite: 3 cargas, y la habilidad queda bloqueada
	local loadsLeft = nil
	if isLastManStanding() then
		lmsLoads[player] = (lmsLoads[player] or 0) + 1
		loadsLeft = LMS_MAX_LOADS - lmsLoads[player]
		if loadsLeft <= 0 then
			setSaveExhausted(player, true)
		end
	end
	save.pending = false
	save.token += 1 -- la espera programada ya no dispara la muerte real
	local pendingAt = save.pendingAt
	local position = save.cframe.Position

	-- 0) la velocidad base del jugador ANTES del revive (el bonus del TD la cambia)
	local stats = player.PlayerGui and player.PlayerGui:FindFirstChild("stats")
	local baseWalk = stats and stats:GetAttribute("walkingSpeed")
	local baseRun = stats and stats:GetAttribute("runningSpeed")

	-- 1) de vuelta al punto guardado (misma pose: altura y giro con los que se guardo)
	hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
	hrp.CFrame = save.cframe

	-- 2) vida al maximo en la barra del TD: downed.server ve salud > 0 con estado
	--    "dead" y lo revive el solo (handlePlayerRevived: tag alive, raiz desanclada...)
	local playerDisplay = displayPlayers:FindFirstChild(player.Name)
	local health = playerDisplay and playerDisplay:FindFirstChild("health")
	if health and health:IsA("NumberValue") then
		local maxHealth = health:GetAttribute("maxHealth")
		if type(maxHealth) ~= "number" or maxHealth <= 0 then
			maxHealth = KIT_MAX_HEALTH
			health:SetAttribute("maxHealth", maxHealth)
		end
		health.Value = maxHealth
	end
	-- el Humanoid del proxy solo murio si algo bajo su propia vida (caida al vacio, fin de
	-- ronda): se le devuelve para que vuelva a poder moverse
	if humanoid.Health <= 0 then
		humanoid.RequiresNeck = false
		humanoid.Health = humanoid.MaxHealth
	end

	-- 3) el cuerpo real vuelve a verse (estaba oculto tras la explosion) y las marcas de
	--    muerte se retiran: puede volver a morir (y a cargar) en esta ronda
	showRig(player)
	character:SetAttribute("TheKitDeathHandled", nil)
	character:SetAttribute(SAVE_PENDING_ATTR, nil)
	character:SetAttribute(SAVE_DEADLINE_ATTR, nil)

	-- 4) [S77] AL REVIVIR: el bonus de revive del TD (10 s de i-frames y otra velocidad) se
	--    sustituye por el de The Kit: i-frames y +30 % de velocidad durante 2.5 s. La
	--    velocidad base se devuelve ya; el temporizador del TD la repondra igual dentro de 10 s.
	if stats and type(baseWalk) == "number" and type(baseRun) == "number" then
		pcall(function()
			guiModule.changePlayerStats(player, { walkingSpeed = baseWalk, runningSpeed = baseRun })
		end)
	end
	speedEffects.apply(player, REVIVE_SPEED_ID, { walk = REVIVE_SPEED_MULT, run = REVIVE_SPEED_MULT, duration = REVIVE_SPEED_TIME })
	task.delay(REVIVE_IFRAME_TIME, function()
		if character.Parent then
			character:RemoveTag("iframes")
		end
	end)

	-- 5) [S77] ANTI-CAMPEO: 4 s sin poder ser rastreado y empujon al asesino que este
	--    esperando junto a la estrella
	character:AddTag(UNTRACKABLE_TAG)
	task.delay(UNTRACKABLE_TIME, function()
		if character.Parent then
			character:RemoveTag(UNTRACKABLE_TAG)
		end
	end)
	local repelled = repelCampers(player, character, position)

	-- 6) la pantalla de espectador, si ya habia salido, se quita
	setSpectateVisible(player, false)

	-- 7) la muerte del TD (downed.server) sigue unos segundos intentando dejar el cuerpo en el
	--    suelo y ANCLADO (forceGroundAndFreeze: hasta 7 s tras la muerte). Mientras dure esa
	--    ventana, cualquier anclaje tardio sobre la raiz se deshace.
	local guardUntil = pendingAt + DEATH_FREEZE_WINDOW
	task.spawn(function()
		while character.Parent and hrp.Parent and os.clock() < guardUntil do
			if hrp.Anchored then
				hrp.Anchored = false
			end
			task.wait(0.05)
		end
	end)

	-- 8) el save se consume (sin enfriamiento: el siguiente punto se puede guardar enseguida)
	clearSave(player)
	print(string.format("[THEKIT-ABILITIES-SV] %s %s ha cargado su save: vuelve al punto guardado con la vida al maximo (i-frames y +30 %% de velocidad %s s%s%s).",
		BUILD, player.Name, REVIVE_SPEED_TIME,
		loadsLeft and string.format("; cargas restantes en LMS %d", math.max(0, loadsLeft)) or "",
		repelled > 0 and string.format("; %d asesino(s) campeando la estrella rechazado(s)", repelled) or ""))
	return true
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
		if health.Value > 0 then
			-- vida nueva en el MISMO cuerpo (carga del save, o un revive por otra via): la muerte
			-- ya gestionada no cuenta para la siguiente
			local current = player.Character
			if current and current:GetAttribute("TheKitDeathHandled") then
				current:SetAttribute("TheKitDeathHandled", nil)
			end
			return
		end
		if not player.Parent then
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

-- Un save nunca cruza de ronda ni de cuerpo: nueva ronda o personaje nuevo, se borra (y
-- con el se reinician el limite de cargas del LMS y la X de la habilidad)
local function resetSaveState(player)
	clearSave(player)
	hiddenBodies[player] = nil
	lastSaveAt[player] = nil
	lmsLoads[player] = nil
	if player.Parent then
		setSaveExhausted(player, false)
	end
end
if roundStarted then
	roundStarted.Event:Connect(function()
		for _, player in ipairs(Players:GetPlayers()) do
			resetSaveState(player)
		end
	end)
end
local function watchNewBody(player)
	player.CharacterAdded:Connect(function()
		resetSaveState(player) -- cuerpo nuevo = la vida del save ya termino
	end)
end
Players.PlayerAdded:Connect(watchNewBody)
for _, player in ipairs(Players:GetPlayers()) do
	watchNewBody(player)
end

-- // LIMPIEZA //
Players.PlayerRemoving:Connect(function(player)
	resetSaveState(player)
	state[player] = nil
	lastJumpSound[player] = nil
end)

print("[THEKIT-ABILITIES-SV] " .. BUILD .. " Modulo de habilidades de The Kit (Pistol [F] " .. FIRE_INTERVAL .. " s entre disparos, velocidad " .. SPEED_NORMAL .. " / " .. SPEED_CHARGED .. " cargado, bala del cliente con dano " .. DAMAGE_NORMAL .. " / cargada " .. DAMAGE_CHARGED_NEAR .. "-" .. DAMAGE_CHARGED_FAR .. " y radio " .. HIT_RADIUS .. "; Charge Up [Q] " .. CHARGE_TIME .. " s, cd " .. COOLDOWNS.CHARGE_FIRED .. " / cancel " .. COOLDOWNS.CHARGE_CANCEL .. ", stun " .. STUN_DURATION .. " s; cooldowns del EXE a " .. COOLDOWN_DELAY .. " s por impacto; Save & Load [E]: " .. LOAD_WINDOW .. " s para pulsar ESPACIO, cd " .. SAVE_COOLDOWN .. " s por guardado, " .. LMS_MAX_LOADS .. " cargas en LMS) cargado en ServerScriptService > game > abilities > thekit.")
return thekit
