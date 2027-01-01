--!nonstrict
-- [SESION 58 · DANTE · S58] Server/game/abilities/dante.luau ==================
-- Port de los 2 movimientos de Dante (PursuitCore, dump nucleo.rar:
-- StarterGui/CharacterMovesets/Users/Dante/Quick Swing.luau + Wingbeat/init.luau)
-- sobre los SISTEMAS PROPIOS del TD.
--
-- [S58 · CAMBIOS PEDIDOS POR LA DUENA] (edita las tablas de abajo para ajustar)
--   1. DANO: los ataques de Dante ahora si hacen dano al EXE.
--        Golpe Rapido [E]  : 13..35 segun la distancia (pegado = 35, a 8 studs
--                            o mas = 13). En LMS: 40 fijo.
--        Golpe de Alas [Q] : 21..47 segun la distancia recorrida en el vuelo
--                            (60 studs = maximo) y la altura sobre la victima
--                            (8 studs = maximo; ambos valen el 50%). En LMS:
--                            40..85 con la misma cuenta.
--      El dano entra por stunning.ApplyStun con un NUMERO (misma cadena que el
--      resto del juego: evasion -> escudo -> vida temporal -> vida, y el
--      espejo en el senuelo). El iframe del EXE lo bloquea igual que antes.
--   2. PASIVA DE VELOCIDAD: +5% al correr (31.5) y +10% en LMS (33) usando el
--      sistema speedsBoosts del TD (tags "dantePassive" / "dantePassiveLMS";
--      las entradas estan en StarterGui > client > dataStorage y el tag esta
--      registrado en animator/movement.luau). El WalkSpeed no se toca a mano.
--   3. COOLDOWNS: Golpe Rapido -30% (22 -> 15.4), Golpe de Alas -25%
--      (30 -> 22.5; golpe 20 -> 15). Si el Golpe de Alas acierta devuelve el
--      25% del cooldown (15 -> 11.25) con el mismo metodo que la cancelacion.
--   4. PUNTERIA: dura 3 s mas antes de cancelarse sola (3.5 -> 6.5 s).
--   5. REBOTE: el cliente rebota al instante al tocar a una victima (antes
--      esperaba la respuesta del servidor y ya habia aterrizado). El servidor
--      valida el golpe; si lo rechaza manda "danteWingbeatMiss".
--
-- Historial: S54 port inicial; S55 pasiva LMS (stuns 2.5 s / 4.5 s).
-- rutas traducidas: Stats/Cooldowns del rig -> cooldowns del TD,
-- DamageModule.Stun -> stunning.ApplyStun, MightAswellJump -> remote
-- "abilities", LocalHitbox -> deteccion del cliente validada aqui (patron hitReg).
--
-- ESQUEMA DE MENSAJES (remote "abilities", dispatcher abilities/init.luau):
--   CLIENTE -> SERVIDOR
--     danteQuickSwing       (swingNumber)             pulsar E (1|2)
--     danteQuickSwingHit    (targetModel, clientDist) caja 4x5x6 @(0,0,-2) o arma ("weapon")
--     danteWingbeatStart    ()                        pulsar Q (empieza la punteria)
--     danteWingbeatJump     (confirmed, reason)       fin de la punteria (false,"Cancel")
--     danteWingbeatHit      (targetModel, clientDist) caja 11.25x10.5x11.25 @(0,-0.5,0)
--     danteWingbeatLand     ()                        el vuelo termino (aterrizo)
--   SERVIDOR -> CLIENTE (abilitiesRemote:FireClient)
--     danteWingbeatHit      (victimPos)  golpe validado (eco: el cliente ya reboto)
--     danteWingbeatMiss     ()           [S58] golpe rechazado: se puede volver a reportar
--     danteWingbeatEnd      (how)        el servidor corto la rafaga (stun/muerte/limite)
--
-- DICCIONARIO PursuitCore -> TD (por si hay que tocar esto otra vez):
--   Stats.IFrames.Value = X        -> tags "iframes"+"invincibility" (lo que leen
--                                     hitReg, setHitbox, hazardChain y otros.luau)
--   Stats.Variables.WingbeatReady  -> wingbeatState[player] (tabla de estado)
--   Stats.Cooldowns["Quick Swing"]  -> cooldowns "danteQuickSwingCooldown"
--   Stats.Cooldowns.Wingbeat        -> "danteWingbeatCooldown"
--   workspace.Players.Zombies       -> unidades de apoyo del bando EXE (decoy/minion):
--                                     el original rebaja el cooldown a la mitad al
--                                     golpear a esa faccion secundaria
--   #Teams.Users:GetPlayers() <= 1  -> isLastManStanding(): modo LMS del TD
--                                     (atributo LMSActive) o un unico "alive"
--                                     vivo con el LMS activado (S55)
--   Sprinting / CanSprintToggle    -> stats.canRun (servidor + cliente)
--   Humanoid.JumpPower = 0 (puneria)-> lo hace el CLIENTE con stats.canJump=false
--   DamageModule.Stun(v,d,kb,pos)   -> stunning.ApplyStun(v, d, char, kb, DANO numerico)
--   AddStatusEffectIndicator        -> el TD no tiene UI de estados: el icono de la
--                                     habilidad se marca "active" mientras dura
--   AwardPointsAndXP                -> no existe en el TD (omitido)
-- ============================================================================

local dante = {}

-- // SERVICIOS //
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

-- (solo espera: garantiza que las carpetas del TD existen ANTES de cargar el
-- modulo cooldowns, que lee displayPlayers con FindFirstChild al requerirse)
ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local modules = ServerScriptService:FindFirstChild("modules")
local isStudio = RunService:IsStudio()

-- // MODULOS TD //
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local cooldowns = require(modules:FindFirstChild("cooldowns"))
local speedEffects = require(modules:FindFirstChild("speedEffects")) -- [S72] aumentos de velocidad blindados
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects")) -- [S73] sonido "hit" + "stun" al acertar
local guiModule = require(serverGameFolder:FindFirstChild("gui"))
local replication = require(serverGameFolder:FindFirstChild("replication"))
local abilitiesRemote = ReplicatedStorage:WaitForChild("remotes"):WaitForChild("abilities")

local BUILD = "S58"

-- // CONSTANTES //
local QS_CD = "danteQuickSwingCooldown"
local WB_CD = "danteWingbeatCooldown"

-- [S58] Reduccion de cooldowns pedida por la duena: -30% Golpe Rapido, -25% Golpe de Alas.
local QS_CD_SCALE = 0.70
local WB_CD_SCALE = 0.75

local COOLDOWNS = {
	QUICK_SWING = 22 * QS_CD_SCALE,          -- 15.4 (original: 22 al usar)
	QUICK_SWING_SUPPORT = 11 * QS_CD_SCALE, -- 7.7 (original: 22 / 2 al golpear a la faccion secundaria)
	QUICK_SWING_LOCK = 4,                    -- original: durante el vuelo, cd de Quick Swing >= 4
	WINGBEAT_START = 30 * WB_CD_SCALE,       -- 22.5 (original: 30 al pulsar)
	WINGBEAT_CANCEL = 10 * WB_CD_SCALE,      -- 7.5 (original: 10 si la punteria se cancela)
	WINGBEAT_JUMP = 30 * WB_CD_SCALE,        -- 22.5 (original: 30 otra vez al saltar)
	WINGBEAT_HIT = 20 * WB_CD_SCALE,         -- 15 (original: 20 al golpear)
	WINGBEAT_HIT_SUPPORT = 10 * WB_CD_SCALE, -- 7.5 (original: 20 / 2)
}
-- [S58] Devolucion al acertar el Golpe de Alas: 25% del cooldown de golpe.
local WINGBEAT_HIT_REFUND = 0.25

-- [S55] STUNS EN LAST MAN STANDING (buff de la pasiva LMS de Dante).
-- Se aplican cuando isLastManStanding() es true; fuera del LMS mandan
-- QUICK_SWING.STUN / WINGBEAT.STUN. Cambia aqui los valores si quieres otro buff.
local LMS_STUN = {
	QUICK_SWING = 2.5, -- Golpe Rapido [E] en LMS (original: 2)
	WINGBEAT = 4.5,    -- Golpe de Alas [Q] en LMS (original: 3)
}

local QUICK_SWING = {
	DELAY = 0.1,      -- original: task.delay(0.1) antes del hitbox
	IFRAMES = 0.8,    -- original: IFrames 0.8 al golpear (hiper-armadura)
	STUN = 1,         -- original: 1 - 0.1 * (stacks - 1) -> stacks = 1 en el TD
	RANGE = 15,       -- validacion servidor (HRP a HRP): la caja llega ~5 al frente + margen
	CONE_DOT = -0.35, -- validacion servidor: victima delante (cono <= ~110 grados)
	HIT_WINDOW = 0.4, -- tiempo en el que el cliente puede reportar el golpe
	-- [S73 · FILO LUMINOSO] tiempo que el filo del arma brilla durante el tajo
	GLOW_TIME = 0.45,
	-- [S58] DANO: 35 pegado a Dante, 13 a DAMAGE_FAR studs o mas (lineal entre medias)
	DAMAGE_MIN = 13,
	DAMAGE_MAX = 35,
	DAMAGE_FAR = 8,
}
local LMS_QUICK_SWING_DAMAGE = 40 -- [S58] en LMS el Golpe Rapido hace 40 fijo

local WINGBEAT = {
	JUMP_DELAY = 0.2,     -- original: task.wait(0.2) antes de los hitbox
	STUN = 1.5,           -- original: 1.5 - 0.1 * (stacks - 1) -> stacks = 1
	IFRAME_REFRESH = 0.5, -- original: IFrames = 0.5 refrescado en cada vuelta
	IFRAME_TICK = 0.1,
	MAX_FLIGHT = 5,       -- red de seguridad: el salto del original dura ~1 s
	AIM_TIMEOUT = 6.5,     -- [S58] original 666 frames (~2.8 s) + margen; la duena pidio +3 s
	HIT_RANGE = 20,        -- validacion servidor (HRP a HRP) de la caja 11.25x10.5x11.25
	-- [S58] DANO: 21..47. La mitad sube con la distancia recorrida en el vuelo
	-- (DIST_FULL studs = maximo) y la otra mitad con la altura de Dante sobre la
	-- victima al golpear (HEIGHT_FULL studs = maximo).
	DAMAGE_MIN = 21,
	DAMAGE_MAX = 47,
	DIST_FULL = 60,
	HEIGHT_FULL = 8,
}
local LMS_WINGBEAT_DAMAGE = { MIN = 40, MAX = 85 } -- [S58] en LMS: 40..85 (misma cuenta)

-- [S58] PASIVA DE VELOCIDAD (sistema speedsBoosts del TD; no se toca el WalkSpeed).
-- Las entradas {velocidad, tag} viven en StarterGui > client > dataStorage
-- (speedsBoosts.dantePassiveRunningSpeed = 31.5 / dantePassiveLMSRunningSpeed = 33).
local PASSIVE_TAG = "dantePassive"       -- +5% al correr, siempre que sea Dante
local PASSIVE_LMS_TAG = "dantePassiveLMS" -- +10% al correr en Last Man Standing
local PASSIVE_TICK = 0.5

-- [S72 · RECOMPENSAS PEDIDAS POR LA DUENA]
--   * Aterrizar tras el vuelo del Golpe de Alas: 1.5 s de i-frames de superviviente
--     (los de toda la vida: invisibles, sin silueta).
--   * Si el vuelo ACERTO: al aterrizar 2.5 s de i-frames y +20 % de velocidad por 3.5 s.
--   * Golpe Rapido que acierta: +15 % de velocidad por 2 s.
-- La velocidad va por el SPEED LEDGER (multiplicador con caducidad); la base no se toca.
local LANDING_IFRAMES = 1.5
local LANDING_HIT_IFRAMES = 2.5
local LANDING_HIT_SPEED = { scale = 1.20, duration = 3.5 }
local QUICK_SWING_SPEED = { scale = 1.15, duration = 2 }
local LANDING_REWARD_WINDOW = 6 -- s que espera el servidor el aviso de aterrizaje tras un golpe
local landingRewards = {}  -- [Player] = os.clock() hasta el que vale el premio de aterrizaje

local KNOCKBACK = 25           -- original: 25 en ambos golpes
-- Duracion/potencia del knockback = LinearVelocity "StunVelocity" del original
-- (MaxAxesForce 150000 por eje, tween a 0 en 1 s). El motor del TD ya gira a la
-- victima hacia el atacante antes de aplicar el empujon (PivotTo del ApplyStun).
local KNOCK_POWER = Vector3.new(150000, 0, 150000)
local KNOCK_DURATION = 1

-- // ESTADO //
local wingbeatState = {}   -- [Player] = { phase = "aim" | "jump", hitDone, startedAt, launchPos }
local swingOpenUntil = {}  -- [Player] = os.clock() hasta el que acepta danteQuickSwingHit
local iframeWindows = {}   -- [Model]  = { ownedIf, ownedInv, expiresAt }

-- // HELPERS //

local function getDanteCharacter(player)
	if not player or not player.Parent then return nil end
	local character = player.Character
	if not character or not character.Parent then return nil end
	-- en Studio se permite probar sin el tag (patron knuckles)
	if not isStudio and not character:HasTag("dante") then return nil end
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

-- Unidad de apoyo del bando EXE (equivalente TD de workspace.Players.Zombies).
local function isSupportUnit(targetModel)
	return targetModel:HasTag("decoy") or targetModel:HasTag("minion")
end

-- ¿Queda UN unico superviviente vivo? (cuenta real, sin depender de la musica)
local function soloSurvivor()
	local alive = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		local c = plr.Character
		if c and c.Parent and c:HasTag("alive") and not c:HasTag("downed") and not c:HasTag("dead") then
			alive += 1
		end
	end
	return alive == 1
end

-- [S55] ¿Esta Dante en "Last Man Standing"? Es el modo LMS del TD (la misma
-- señal que usan las habilidades LMS de Sonic y la reducción de daño de
-- otros.luau): el atributo LMSActive de ReplicatedStorage lo enciende
-- AmyMusicManager cuando queda un superviviente. Como respaldo inmediato
-- (el atributo puede tardar un instante en encenderse) tambien cuenta si
-- queda UN unico "alive" vivo, siempre que el modo LMS no este apagado
-- (workspace.DisableLMS = el interruptor del menu de skins de Amy).
local function isLastManStanding()
	if ReplicatedStorage:GetAttribute("LMSActive") == true then
		return true
	end
	if workspace:GetAttribute("DisableLMS") == true then
		return false
	end
	return soloSurvivor()
end

-- [S58] Dano del Golpe Rapido: 35 pegado, 13 a DAMAGE_FAR studs (lineal).
-- En LMS: 40 fijo.
local function quickSwingDamage(offset: Vector3): number
	if isLastManStanding() then
		return LMS_QUICK_SWING_DAMAGE
	end
	local flatDistance = Vector3.new(offset.X, 0, offset.Z).Magnitude
	local t = math.clamp(flatDistance / QUICK_SWING.DAMAGE_FAR, 0, 1)
	return math.floor(QUICK_SWING.DAMAGE_MAX - (QUICK_SWING.DAMAGE_MAX - QUICK_SWING.DAMAGE_MIN) * t + 0.5)
end

-- [S58] Dano del Golpe de Alas: 21..47 (40..85 en LMS). 50% por la distancia
-- horizontal recorrida desde el despegue hasta el golpe y 50% por la altura de
-- Dante sobre la victima al golpear.
local function wingbeatDamage(hrpPosition: Vector3, launchPosition: Vector3?, targetPosition: Vector3): number
	local flown = 0
	if launchPosition then
		flown = Vector3.new(hrpPosition.X - launchPosition.X, 0, hrpPosition.Z - launchPosition.Z).Magnitude
	end
	local distanceT = math.clamp(flown / WINGBEAT.DIST_FULL, 0, 1)
	local heightT = math.clamp((hrpPosition.Y - targetPosition.Y) / WINGBEAT.HEIGHT_FULL, 0, 1)
	local t = (distanceT + heightT) * 0.5
	local minDamage, maxDamage = WINGBEAT.DAMAGE_MIN, WINGBEAT.DAMAGE_MAX
	if isLastManStanding() then
		minDamage, maxDamage = LMS_WINGBEAT_DAMAGE.MIN, LMS_WINGBEAT_DAMAGE.MAX
	end
	return math.floor(minDamage + (maxDamage - minDamage) * t + 0.5)
end

local function flatUnit(from: Vector3, to: Vector3): Vector3
	local flat = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	if flat.Magnitude < 0.05 then
		return Vector3.new(0, 0, 0)
	end
	return flat.Unit
end

-- Victima valida para las habilidades de Dante: EXE o señuelo vivo del TD.
local function getTargetInfo(targetModel)
	if typeof(targetModel) ~= "Instance" or not targetModel:IsA("Model") or not targetModel.Parent then
		return nil
	end
	if not (targetModel:HasTag("exe") or targetModel:HasTag("decoy")) then return nil end
	local targetHum = targetModel:FindFirstChildOfClass("Humanoid")
	if not targetHum or targetHum.Health <= 0 then return nil end
	local targetHrp = targetModel:FindFirstChild("HumanoidRootPart")
	if not targetHrp or not targetHrp:IsA("BasePart") then return nil end
	return targetModel, targetHrp
end

-- Sonido del rig de Dante (Weapon.Swing1/Swing2/Hit/shriek, HRP.Indicator/Leap).
local function playRigSound(character, name)
	local rig = character:FindFirstChild("DanteRig")
	if not rig then return end
	local sound = rig:FindFirstChild(name, true)
	if sound and sound:IsA("Sound") then
		sound:Stop()
		sound:Play()
	end
end

-- UpperFire / UpperTrail del arma (ParticleEmitters del rig original).
local function setWeaponFx(character, enabled)
	local rig = character:FindFirstChild("DanteRig")
	if not rig then return end
	local weapon = rig:FindFirstChild("Weapon")
	if not weapon then return end
	for _, name in ipairs({ "UpperFire", "UpperTrail" }) do
		local fx = weapon:FindFirstChild(name, true)
		if fx and fx:IsA("ParticleEmitter") then
			fx.Enabled = enabled
		end
	end
end

local function pulseWeaponFx(character, duration)
	setWeaponFx(character, true)
	task.delay(duration, function()
		if character and character.Parent then
			setWeaponFx(character, false)
		end
	end)
end

-- [S73 · FILO LUMINOSO] Durante el Golpe Rapido el filo del arma (DanteRig.Weapon -> ... ->
-- Blade) suelta un destello tipo laser: una luz, un haz brillante a lo largo del filo y el
-- material Neon mientras dura el tajo; al terminar, todo desaparece y el filo recupera su
-- aspecto original. Lo hace el servidor (como el fuego UpperFire de siempre): son cuatro
-- objetos y dos propiedades, nada que pese en la red.
local BLADE_GLOW_NAME = "DanteBladeGlow"
local BLADE_GLOW_COLOR = Color3.fromRGB(255, 130, 255)
local BLADE_GLOW_LIGHT = 4    -- brillo de la luz
local BLADE_GLOW_RANGE = 10   -- alcance de la luz (studs)
local BLADE_GLOW_WIDTH = 0.35 -- grosor del haz sobre el filo
local bladeOriginal = setmetatable({}, { __mode = "k" }) -- [BasePart] = { material, color }

local function setBladeGlow(character, enabled)
	local rig = character:FindFirstChild("DanteRig")
	local weapon = rig and rig:FindFirstChild("Weapon")
	local blade = weapon and weapon:FindFirstChild("Blade", true)
	if not blade or not blade:IsA("BasePart") then
		return -- el rig no trae filo: no hay nada que iluminar
	end
	if enabled then
		if blade:FindFirstChild(BLADE_GLOW_NAME) then
			return -- ya esta encendido
		end
		if bladeOriginal[blade] == nil then
			bladeOriginal[blade] = { material = blade.Material, color = blade.Color }
		end
		local light = Instance.new("PointLight")
		light.Name = BLADE_GLOW_NAME
		light.Color = BLADE_GLOW_COLOR
		light.Brightness = BLADE_GLOW_LIGHT
		light.Range = BLADE_GLOW_RANGE
		light.Shadows = false
		light.Parent = blade
		local half = blade.Size.Y * 0.5
		local a0 = Instance.new("Attachment")
		a0.Name = BLADE_GLOW_NAME .. "0"
		a0.Position = Vector3.new(0, -half, 0)
		a0.Parent = blade
		local a1 = Instance.new("Attachment")
		a1.Name = BLADE_GLOW_NAME .. "1"
		a1.Position = Vector3.new(0, half, 0)
		a1.Parent = blade
		local beam = Instance.new("Beam")
		beam.Name = BLADE_GLOW_NAME .. "Beam"
		beam.Attachment0 = a0
		beam.Attachment1 = a1
		beam.FaceCamera = true
		beam.Width0 = BLADE_GLOW_WIDTH
		beam.Width1 = BLADE_GLOW_WIDTH * 0.5
		beam.Color = ColorSequence.new(BLADE_GLOW_COLOR)
		beam.LightEmission = 1
		beam.Transparency = NumberSequence.new(0.25)
		beam.Parent = blade
		if blade.Transparency < 1 then
			blade.Material = Enum.Material.Neon
			blade.Color = BLADE_GLOW_COLOR
		end
	else
		for _, name in ipairs({ BLADE_GLOW_NAME, BLADE_GLOW_NAME .. "0", BLADE_GLOW_NAME .. "1", BLADE_GLOW_NAME .. "Beam" }) do
			local object = blade:FindFirstChild(name)
			if object then
				object:Destroy()
			end
		end
		local original = bladeOriginal[blade]
		if original then
			blade.Material = original.material
			blade.Color = original.color
			bladeOriginal[blade] = nil
		end
	end
end

local function pulseBladeGlow(character, duration)
	setBladeGlow(character, true)
	task.delay(duration, function()
		if character and character.Parent then
			setBladeGlow(character, false)
		end
	end)
end

-- Ventana de invulnerabilidad. Solo se quitan los tags que ESTE modulo puso:
-- si ya existian (p. ej. los 7 s post-golpe del hitReg) se respetan al caducar.
local function grantIframes(character, seconds)
	local win = iframeWindows[character]
	if not win then
		local ownedIf = not character:HasTag("iframes")
		local ownedInv = not character:HasTag("invincibility")
		win = { ownedIf = ownedIf, ownedInv = ownedInv, expiresAt = 0 }
		if ownedIf then character:AddTag("iframes") end
		if ownedInv then character:AddTag("invincibility") end
		iframeWindows[character] = win
		task.spawn(function()
			while true do
				task.wait(0.05)
				if not character.Parent or iframeWindows[character] ~= win or win.expiresAt <= os.clock() then
					break
				end
			end
			if character.Parent then
				if win.ownedIf and character:HasTag("iframes") then character:RemoveTag("iframes") end
				if win.ownedInv and character:HasTag("invincibility") then character:RemoveTag("invincibility") end
			end
			if iframeWindows[character] == win then
				iframeWindows[character] = nil
			end
		end)
	end
	win.expiresAt = math.max(win.expiresAt, os.clock() + seconds)
end

local function releaseIframes(character)
	local win = character and iframeWindows[character]
	if win then win.expiresAt = 0 end
end

-- Destello magenta del original al empezar la punteria.
local function magentaHighlight(character)
	local highlight = Instance.new("Highlight")
	highlight.Name = "DanteWingbeatHighlight"
	highlight.OutlineTransparency = 0
	highlight.FillTransparency = 0.35
	highlight.FillColor = Color3.fromRGB(255, 0, 255)
	highlight.Parent = character
	Debris:AddItem(highlight, 0.5)
	task.delay(0.1, function()
		if highlight and highlight.Parent then
			TweenService:Create(highlight, TweenInfo.new(0.25), {
				FillTransparency = 1,
				OutlineTransparency = 1,
			}):Play()
		end
	end)
end

-- Aturde (y ahora tambien DANa) a la victima con el motor del TD. El dano va
-- como NUMERO en el 5o argumento de ApplyStun: la cadena evasion -> escudo ->
-- vida temporal -> vida es la del juego. Devuelve true si el golpe entro.
local function stunTarget(character, targetModel, targetHrp, stunTime, origin, damage)
	-- [S77 · BLOQUEO DE KOLOSSOS] Los movimientos de Dante SI se pueden bloquear: Kolossos
	-- pierde su bloqueo y Dante rebota: 1.5 s aturdido (con la regla de PursuitCore, al suelo)
	-- y empujado hacia atras (el mismo patron del drop dash de Sonic sobre el atacante).
	if targetModel:HasTag("blocking") then
		targetModel:RemoveTag("blocking")
		local away = flatUnit(targetHrp.Position, origin)
		if away.Magnitude < 0.01 then
			away = Vector3.zAxis
		end
		local attacker = Players:GetPlayerFromCharacter(character)
		if attacker then
			soundEffects.playSound(attacker, "blocked")
			stunning.ApplyStun(attacker, 1.5, targetModel, {
				vector = away * 55 + Vector3.new(0, 15, 0),
				duration = 0.5,
				power = Vector3.new(20000, 20000, 20000),
			})
		end
		return false
	end
	local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
	local dir = flatUnit(origin, targetHrp.Position)
	if dir.Magnitude < 0.01 then
		local hrp = character:FindFirstChild("HumanoidRootPart")
		local back = hrp and hrp.CFrame.LookVector * -1 or Vector3.new(0, 0, 1)
		dir = Vector3.new(back.X, 0, back.Z)
	end
	local knockbackInfo = {
		vector = dir * KNOCKBACK,
		duration = KNOCK_DURATION,
		power = KNOCK_POWER,
	}
	local applied = stunning.ApplyStun(targetPlayer or targetModel, stunTime, character, knockbackInfo, damage)
	if applied ~= true then
		return false -- iframe del EXE / evasion / counter: el golpe pasa de largo
	end
	if damage and damage > 0 then
		-- particulas de impacto (ApplyStun solo las lanza con una CLAVE de texto)
		pcall(function()
			replication.handleReplication(nil, "regularHitParticles", targetModel)
		end)
	end
	-- [S73] El sonido de impacto de siempre del TD (el mismo par del puñetazo de Knuckles:
	-- "hit" + "stun" sobre el ATACANTE, que es quien los reproduce para todos)
	local attacker = Players:GetPlayerFromCharacter(character)
	if attacker then
		soundEffects.playSound(attacker, "hit")
		soundEffects.playSound(attacker, "stun")
	end
	return true
end

-- [S58] PASIVA DE VELOCIDAD ---------------------------------------------------
-- Los tags los pone el SERVIDOR (se replican al cliente, donde el guardia de
-- speedBoosts los lee y sube runningSpeed a 31.5 / 33).
local function clearPassiveTags(character)
	if character:HasTag(PASSIVE_TAG) then character:RemoveTag(PASSIVE_TAG) end
	if character:HasTag(PASSIVE_LMS_TAG) then character:RemoveTag(PASSIVE_LMS_TAG) end
end

local function refreshPassiveLmsTag()
	local lms = isLastManStanding()
	for _, character in ipairs(CollectionService:GetTagged(PASSIVE_TAG)) do
		if character:IsA("Model") and character.Parent then
			if lms then
				if not character:HasTag(PASSIVE_LMS_TAG) then character:AddTag(PASSIVE_LMS_TAG) end
			elseif character:HasTag(PASSIVE_LMS_TAG) then
				character:RemoveTag(PASSIVE_LMS_TAG)
			end
		end
	end
end

local function grantPassiveTag(character)
	if character:IsA("Model") and not character:HasTag(PASSIVE_TAG) then
		character:AddTag(PASSIVE_TAG)
	end
end

CollectionService:GetInstanceAddedSignal("dante"):Connect(grantPassiveTag)
CollectionService:GetInstanceRemovedSignal("dante"):Connect(function(character)
	-- ya no es Dante (re-morph, muerte que limpia tags): la pasiva se va con el
	clearPassiveTags(character)
end)
for _, character in ipairs(CollectionService:GetTagged("dante")) do
	grantPassiveTag(character) -- personajes que ya eran Dante al cargar el modulo
end
refreshPassiveLmsTag()
task.spawn(function()
	while true do
		task.wait(PASSIVE_TICK)
		refreshPassiveLmsTag()
	end
end)

-- // FIN DE WINGBEAT //
local function finishWingbeat(player, how)
	local state = wingbeatState[player]
	if not state then return end
	wingbeatState[player] = nil
	local character = player.Character
	if character then
		releaseIframes(character)
		if character:HasTag("flying") then character:RemoveTag("flying") end
	end
	-- [original] tras un vuelo CON golpe, Quick Swing queda a 0 (cd <= 4 -> 0)
	if state.hitDone and how ~= "cancel" then
		cooldowns.forceEndCooldown(player, QS_CD)
	end
	-- [S72] aterrizaje normal (el cliente avisa "danteWingbeatLand"): 1.5 s de i-frames
	if how == "land" and character then
		grantIframes(character, LANDING_IFRAMES)
	end
	-- [S72] el vuelo cerro con un golpe: el premio de aterrizaje se paga cuando el
	-- cliente avise que toco suelo (rebote incluido)
	if state.hitDone and how == "hit" then
		landingRewards[player] = os.clock() + LANDING_REWARD_WINDOW
	end
	-- [original] Sprinting / CanSprintToggle a true al terminar
	guiModule.changePlayerStats(player, { canRun = true })
end

-- El servidor es quien corta (stun/muerte/limite/punteria mudosa): cierra y
-- avisa al cliente para que suelte el vuelo.
local function endWingbeatFromServer(player, how)
	if not wingbeatState[player] then return end
	finishWingbeat(player, how)
	if player.Parent then
		abilitiesRemote:FireClient(player, "danteWingbeatEnd", how)
	end
end

-- // QUICK SWING =============================================================

-- Pulsacion (E). El servidor pone iframes + cooldown ya (como el original) y
-- reproduce el sonido del tajo 0.1 s despues; el golpe lo reporta el cliente.
function dante.quickSwing(player, swingNumber)
	local character = getDanteCharacter(player)
	if not character then return end
	if wingbeatState[player] then return end -- original: WingbeatReady == false
	if isFrozen(character) then return end
	if cooldowns.isOnCooldown(player, QS_CD) then return end
	if type(swingNumber) ~= "number" then swingNumber = 1 end
	swingNumber = (swingNumber == 2) and 2 or 1

	grantIframes(character, QUICK_SWING.IFRAMES)
	cooldowns.createCooldown(player, QS_CD, COOLDOWNS.QUICK_SWING)
	swingOpenUntil[player] = os.clock() + QUICK_SWING.DELAY + QUICK_SWING.HIT_WINDOW

	task.delay(QUICK_SWING.DELAY, function()
		if not character.Parent then return end
		playRigSound(character, "Swing" .. swingNumber)
		pulseWeaponFx(character, 0.2)
		pulseBladeGlow(character, QUICK_SWING.GLOW_TIME) -- [S73] filo luminoso durante el tajo
	end)
end

-- Reporte del cliente (caja 4x5x6 delante). Valida, aturde y dana.
-- [S55 · compatible con ARMA-HITBOX] El cliente del otro chat (FIX 5) puede
-- informar un golpe con el ARMA (quickSwingHit(target, "weapon")): ese
-- informe se libera del CONO del cuerpo (la hoja barre mas de 110 grados y
-- la solape con el arma ES la validacion) pero conserva el ALCANCE HRP->HRP
-- como limite antitrampas. Sin el 3er argumento se comporta como siempre.
function dante.quickSwingHit(player, targetModel, source)
	local deadline = swingOpenUntil[player]
	if not deadline or os.clock() > deadline then return end
	local character, hrp = getDanteCharacter(player)
	if not character then return end
	if isFrozen(character) then return end
	local targetChar, targetHrp = getTargetInfo(targetModel)
	if not targetChar or targetChar == character then return end

	local offset = targetHrp.Position - hrp.Position
	if offset.Magnitude > QUICK_SWING.RANGE then return end
	-- la victima delante de Dante (cono amplio: la caja llega 5 studs al
	-- frente); un golpe con el ARMA ("weapon") queda exento del cono
	local flat = Vector3.new(offset.X, 0, offset.Z)
	if source ~= "weapon" and flat.Magnitude > 0.05 then
		local look = hrp.CFrame.LookVector
		look = Vector3.new(look.X, 0, look.Z)
		if look.Magnitude > 0.01 and look.Unit:Dot(flat.Unit) < QUICK_SWING.CONE_DOT then
			return
		end
	end

	swingOpenUntil[player] = nil

	local stunTime = isLastManStanding() and LMS_STUN.QUICK_SWING or QUICK_SWING.STUN -- [S55] LMS
	local damage = quickSwingDamage(offset) -- [S58]
	local applied = stunTarget(character, targetChar, targetHrp, stunTime, hrp.Position, damage)
	if not applied then return end -- iframe del EXE / counter: el golpe pasa de largo

	playRigSound(character, "Hit")
	if isSupportUnit(targetChar) then
		cooldowns.createCooldown(player, QS_CD, COOLDOWNS.QUICK_SWING_SUPPORT)
	end
	-- [S72] Golpe Rapido que acierta: +15 % de velocidad por 2 s
	speedEffects.apply(player, "danteQuickSwingHit", {
		walk = QUICK_SWING_SPEED.scale, run = QUICK_SWING_SPEED.scale, duration = QUICK_SWING_SPEED.duration,
	})
end

-- // WINGBEAT ================================================================

-- Pulsacion (Q): empieza la punteria. El original deja el estado en
-- WingbeatReady=true, sonido Indicator, destello, cd 30 y sprint bloqueado.
function dante.wingbeatStart(player)
	local character = getDanteCharacter(player)
	if not character then return end
	if wingbeatState[player] then return end
	if isFrozen(character) then return end
	if cooldowns.isOnCooldown(player, WB_CD) then return end

	local state = { phase = "aim", hitDone = false, startedAt = os.clock(), launchPos = nil }
	wingbeatState[player] = state

	playRigSound(character, "Indicator")
	magentaHighlight(character)
	cooldowns.createCooldown(player, WB_CD, COOLDOWNS.WINGBEAT_START)
	-- Sprinting=false + CanSprintToggle=false (servidor; se replica al cliente)
	guiModule.changePlayerStats(player, { canRun = false })

	-- vigilancia de la punteria: stun/muerte o cliente mudo -> cancelar (cd 7.5)
	task.spawn(function()
		while wingbeatState[player] == state and state.phase == "aim" do
			task.wait(0.1)
			if not character.Parent or isFrozen(character) then break end
			if os.clock() - state.startedAt > WINGBEAT.AIM_TIMEOUT then break end
		end
		if wingbeatState[player] == state and state.phase == "aim" then
			cooldowns.createCooldown(player, WB_CD, COOLDOWNS.WINGBEAT_CANCEL)
			endWingbeatFromServer(player, "cancel")
		end
	end)
end

-- Fin de la punteria: confirmado (salto) o cancelado.
function dante.wingbeatJump(player, confirmed, reason)
	local state = wingbeatState[player]
	if not state or state.phase ~= "aim" then return end
	local character, hrp = getDanteCharacter(player)

	if not character or confirmed ~= true or reason == "Cancel" or isFrozen(character) then
		cooldowns.createCooldown(player, WB_CD, COOLDOWNS.WINGBEAT_CANCEL)
		finishWingbeat(player, "cancel")
		return
	end

	state.phase = "jump"
	state.startedAt = os.clock()
	state.launchPos = hrp.Position -- [S58] desde donde despega (para el dano por distancia)
	cooldowns.createCooldown(player, WB_CD, COOLDOWNS.WINGBEAT_JUMP)
	-- TD: whitelist del anticheat de movimiento + lista de cancelacion del stun
	if not character:HasTag("flying") then character:AddTag("flying") end
	playRigSound(character, "Leap")

	-- [original] bucle: invulnerable mientras vuela (IFrames refrescado) y
	-- Quick Swing bloqueado (cd >= 4) hasta que termine el salto.
	task.spawn(function()
		task.wait(WINGBEAT.JUMP_DELAY)
		local interrupted = false
		while true do
			local current = wingbeatState[player]
			if not current or current ~= state or state.phase ~= "jump" then
				-- termino por Land/Hit del cliente (o cancel del servidor): nada que hacer
				return
			end
			if not character.Parent or isFrozen(character) then
				interrupted = true
				break
			end
			if os.clock() - state.startedAt > WINGBEAT.MAX_FLIGHT then break end

			grantIframes(character, WINGBEAT.IFRAME_REFRESH)
			local cds = cooldowns.getPlrCooldowns(player)
			if not cds or (cds[QS_CD] or 0) < COOLDOWNS.QUICK_SWING_LOCK then
				cooldowns.createCooldown(player, QS_CD, COOLDOWNS.QUICK_SWING_LOCK)
			end
			task.wait(WINGBEAT.IFRAME_TICK)
		end
		if wingbeatState[player] == state then
			if interrupted then
				endWingbeatFromServer(player, "interrupted")
			else
				-- limite de vuelo: el cliente debio avisar Land; cerrar igual
				finishWingbeat(player, "flight-end")
				abilitiesRemote:FireClient(player, "danteWingbeatEnd", "flight-limit")
			end
		end
	end)
end

-- Reporte del cliente (caja 11.25x10.5x11.25 sobre Dante) durante el vuelo.
function dante.wingbeatHit(player, targetModel)
	local state = wingbeatState[player]
	if not state or state.phase ~= "jump" or state.hitDone then return end
	local character, hrp = getDanteCharacter(player)
	if not character or isFrozen(character) then return end
	local targetChar, targetHrp = getTargetInfo(targetModel)
	if not targetChar or targetChar == character then
		-- [S58] objetivo no valido (murio, perdio el tag): el cliente ya reboto,
		-- que sepa que puede volver a intentarlo
		abilitiesRemote:FireClient(player, "danteWingbeatMiss")
		return
	end
	if (targetHrp.Position - hrp.Position).Magnitude > WINGBEAT.HIT_RANGE then
		-- [S58] el cliente ya reboto al detectar la victima: avisar del rechazo
		abilitiesRemote:FireClient(player, "danteWingbeatMiss")
		return
	end

	local stunTime = isLastManStanding() and LMS_STUN.WINGBEAT or WINGBEAT.STUN -- [S55] LMS
	-- [original] la victima mira al punto hacia donde va Dante (pos + velocidad)
	local origin = hrp.Position + hrp.AssemblyLinearVelocity
	local damage = wingbeatDamage(hrp.Position, state.launchPos, targetHrp.Position) -- [S58]
	local applied = stunTarget(character, targetChar, targetHrp, stunTime, origin, damage)
	if not applied then
		-- iframe del EXE / evasion: Dante sigue volando y puede volver a reportar
		abilitiesRemote:FireClient(player, "danteWingbeatMiss")
		return
	end

	state.hitDone = true
	playRigSound(character, "Hit")
	playRigSound(character, "shriek")
	pulseWeaponFx(character, 0.1)
	-- [S58] cooldown de golpe con la devolucion del 25% (mismo metodo que la
	-- cancelacion: createCooldown reescribe el valor que ya esta contando)
	local hitCooldown = (isSupportUnit(targetChar) and COOLDOWNS.WINGBEAT_HIT_SUPPORT or COOLDOWNS.WINGBEAT_HIT)
	cooldowns.createCooldown(player, WB_CD, hitCooldown * (1 - WINGBEAT_HIT_REFUND))

	-- [original] MightAswellJump:FireClient(atacante, modeloVictima): rebote +
	-- giro hacia la victima en el cliente del ATACANTE ([S58] el cliente ya
	-- reboto; este eco solo confirma)
	abilitiesRemote:FireClient(player, "danteWingbeatHit", targetHrp.Position)
	-- cierra el vuelo (Quick Swing a 0 por golpe conectado)
	finishWingbeat(player, "hit")
end

-- El cliente aterrizo: el vuelo termino sin mas (el cooldown sigue contando).
-- [S72] Aterrizar da 1.5 s de i-frames; si el vuelo habia acertado (el vuelo ya
-- cerro con "hit" y Dante reboto) da 2.5 s y +20 % de velocidad por 3.5 s.
function dante.wingbeatLand(player)
	local state = wingbeatState[player]
	if state and state.phase == "jump" then
		finishWingbeat(player, "land") -- concede los 1.5 s dentro
		return
	end
	local reward = landingRewards[player]
	if not reward or reward < os.clock() then
		return
	end
	landingRewards[player] = nil
	local character = getDanteCharacter(player)
	if not character then
		return -- aturdido / abatido / muerto al tocar suelo: sin premio
	end
	grantIframes(character, LANDING_HIT_IFRAMES)
	speedEffects.apply(player, "danteWingbeatHit", {
		walk = LANDING_HIT_SPEED.scale, run = LANDING_HIT_SPEED.scale, duration = LANDING_HIT_SPEED.duration,
	})
end

-- // LIMPIEZA //
Players.PlayerRemoving:Connect(function(player)
	wingbeatState[player] = nil
	swingOpenUntil[player] = nil
	landingRewards[player] = nil -- [S72]
	if player.Character then
		releaseIframes(player.Character)
		clearPassiveTags(player.Character)
	end
end)

print("[DANTE-ABILITIES-SV] " .. BUILD .. " Modulo de habilidades de Dante (Quick Swing + Wingbeat; dano " .. QUICK_SWING.DAMAGE_MIN .. "-" .. QUICK_SWING.DAMAGE_MAX .. " / " .. WINGBEAT.DAMAGE_MIN .. "-" .. WINGBEAT.DAMAGE_MAX .. ", LMS " .. LMS_QUICK_SWING_DAMAGE .. " / " .. LMS_WINGBEAT_DAMAGE.MIN .. "-" .. LMS_WINGBEAT_DAMAGE.MAX .. "; pasiva de velocidad; stuns LMS " .. tostring(LMS_STUN.QUICK_SWING) .. " s / " .. tostring(LMS_STUN.WINGBEAT) .. " s) cargado en ServerScriptService > game > abilities > dante.")
return dante
