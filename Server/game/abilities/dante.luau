--!nonstrict
-- [SESION 54 · DANTE PARTE 2 · S55 LMS] Server/game/abilities/dante.luau ==
-- Port de los 2 movimientos de Dante (PursuitCore, dump nucleo.rar:
-- StarterGui/CharacterMovesets/Users/Dante/Quick Swing.luau + Wingbeat/init.luau)
-- sobre los SISTEMAS PROPIOS del TD. Misma logica y valores que el original;
--
-- [S55 · PASIVA LMS (BUFF)] La ficha original de Dante dice: "LMS Ability ·
-- Passive · During Last Man Standing, all stuns Dante inflicts last twice as
-- long". En el TD "Last Man Standing" es el modo LMS del juego (queda UN
-- superviviente vivo y el LMS esta activado). Buff pedido por la duena:
-- durante el LMS los stuns de Dante duran mas -> Golpe Rapido 2.5 s y
-- Golpe de Alas 4.5 s (tabla LMS_STUN de abajo: edita ahi los valores).
-- Fuera del LMS los stuns duran lo del original (1 s / 1.5 s).
-- rutas traducidas: Stats/Cooldowns del rig -> cooldowns del TD,
-- DamageModule.Stun -> stunning.ApplyStun, MightAswellJump -> remote
-- "abilities", LocalHitbox -> deteccion del cliente validada aqui (patron hitReg).
--
-- ESQUEMA DE MENSAJES (remote "abilities", dispatcher abilities/init.luau):
--   CLIENTE -> SERVIDOR
--     danteQuickSwing       (swingNumber)             pulsar E (1|2)
--     danteQuickSwingHit    (targetModel, clientDist) caja 4x5x6 @(0,0,-2)
--     danteWingbeatStart    ()                        pulsar Q (empieza la punteria)
--     danteWingbeatJump     (confirmed, reason)       fin de la punteria (false,"Cancel")
--     danteWingbeatHit      (targetModel, clientDist) caja 7.5x7x7.5 @(0,-0.5,0)
--     danteWingbeatLand     ()                        el vuelo termino (aterrizo)
--   SERVIDOR -> CLIENTE (abilitiesRemote:FireClient)
--     danteWingbeatHit      (victimPos)  golpe validado -> rebote + giro a la victima
--                                       (se envia al ATACANTE, como el original)
--     danteWingbeatEnd      ()           el servidor corto la rafaga (stun/muerte/limite)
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
--   DamageModule.Stun(v,d,kb,pos)   -> stunning.ApplyStun(v, d, char, kb, "DanteStun")
--                                     (clave registrada a 0 daño en
--                                     stunning.DAMAGE_VALUES: el stun original no
--                                     quita vida, ni al EXE ni a su senuelo)
--   AddStatusEffectIndicator        -> el TD no tiene UI de estados: el icono de la
--                                     habilidad se marca "active" mientras dura
--   AwardPointsAndXP                -> no existe en el TD (omitido)
-- ============================================================================

local dante = {}

-- // SERVICIOS //
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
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
local guiModule = require(serverGameFolder:FindFirstChild("gui"))
local abilitiesRemote = ReplicatedStorage:WaitForChild("remotes"):WaitForChild("abilities")

local BUILD = "S55"

-- // CONSTANTES (fieles al dump) //
local QS_CD = "danteQuickSwingCooldown"
local WB_CD = "danteWingbeatCooldown"

local COOLDOWNS = {
	QUICK_SWING = 22,          -- original: 22 al usar
	QUICK_SWING_SUPPORT = 11,  -- original: cooldown /= 2 al golpear la faccion secundaria
	QUICK_SWING_LOCK = 4,      -- original: durante el vuelo, cd de Quick Swing >= 4
	WINGBEAT_START = 30,       -- original: 30 al pulsar
	WINGBEAT_CANCEL = 10,       -- original: 10 si la punteria se cancela
	WINGBEAT_JUMP = 30,         -- original: 30 otra vez al saltar
	WINGBEAT_HIT = 20,          -- original: 20 al golpear
	WINGBEAT_HIT_SUPPORT = 10,  -- original: 20 / 2
}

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
}

local WINGBEAT = {
	JUMP_DELAY = 0.2,     -- original: task.wait(0.2) antes de los hitbox
	STUN = 1.5,           -- original: 1.5 - 0.1 * (stacks - 1) -> stacks = 1
	IFRAME_REFRESH = 0.5, -- original: IFrames = 0.5 refrescado en cada vuelta
	IFRAME_TICK = 0.1,
	MAX_FLIGHT = 5,       -- red de seguridad: el salto del original dura ~1 s
	AIM_TIMEOUT = 3.5,     -- original: 666 frames de punteria (~2.8 s) + margen
	HIT_RANGE = 20,        -- validacion servidor (HRP a HRP) de la caja 7.5x7x7.5
}

local KNOCKBACK = 25           -- original: 25 en ambos golpes
-- Duracion/potencia del knockback = LinearVelocity "StunVelocity" del original
-- (MaxAxesForce 150000 por eje, tween a 0 en 1 s). El motor del TD ya gira a la
-- victima hacia el atacante antes de aplicar el empujon (PivotTo del ApplyStun).
local KNOCK_POWER = Vector3.new(150000, 0, 150000)
local KNOCK_DURATION = 1

local DAMAGE_KEY = "DanteStun" -- clave con la que el motor de stuns del TD registra estos golpes
-- [original] el stun de Dante NO hace daño al terminator. Con el EXE jugador el
-- motor ya le da 0 a una clave sin daño; para el SENUELO usa floor(duracion) si
-- la clave no esta en DAMAGE_VALUES (1-3 de vida). Se registra a 0 para que sea
-- igual en ambos casos. (Si algun dia quieres que golpear a un senuelo con
-- Dante quite vida, cambia este 0 por el valor que quieras.)
if type(stunning.DAMAGE_VALUES) == "table" and stunning.DAMAGE_VALUES[DAMAGE_KEY] == nil then
	stunning.DAMAGE_VALUES[DAMAGE_KEY] = 0
end

-- // ESTADO //
local wingbeatState = {}   -- [Player] = { phase = "aim" | "jump", hitDone, startedAt }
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

-- Aturde a la victima con el motor del TD. Devuelve true si el stun entro.
local function stunTarget(character, targetModel, targetHrp, stunTime, origin)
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
	local applied = stunning.ApplyStun(targetPlayer or targetModel, stunTime, character, knockbackInfo, DAMAGE_KEY)
	return applied == true
end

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
	end)
end

-- Reporte del cliente (caja 4x5x6 delante). Valida y aturde.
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
	local applied = stunTarget(character, targetChar, targetHrp, stunTime, hrp.Position)
	if not applied then return end -- iframe del EXE / counter: el golpe pasa de largo

	playRigSound(character, "Hit")
	if isSupportUnit(targetChar) then
		cooldowns.createCooldown(player, QS_CD, COOLDOWNS.QUICK_SWING_SUPPORT)
	end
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

	local state = { phase = "aim", hitDone = false, startedAt = os.clock() }
	wingbeatState[player] = state

	playRigSound(character, "Indicator")
	magentaHighlight(character)
	cooldowns.createCooldown(player, WB_CD, COOLDOWNS.WINGBEAT_START)
	-- Sprinting=false + CanSprintToggle=false (servidor; se replica al cliente)
	guiModule.changePlayerStats(player, { canRun = false })

	-- vigilancia de la punteria: stun/muerte o cliente mudo -> cancelar (cd 10)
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
	local character = getDanteCharacter(player)

	if not character or confirmed ~= true or reason == "Cancel" or isFrozen(character) then
		cooldowns.createCooldown(player, WB_CD, COOLDOWNS.WINGBEAT_CANCEL)
		finishWingbeat(player, "cancel")
		return
	end

	state.phase = "jump"
	state.startedAt = os.clock()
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

-- Reporte del cliente (caja 7.5x7x7.5 sobre Dante) durante el vuelo.
function dante.wingbeatHit(player, targetModel)
	local state = wingbeatState[player]
	if not state or state.phase ~= "jump" or state.hitDone then return end
	local character, hrp = getDanteCharacter(player)
	if not character or isFrozen(character) then return end
	local targetChar, targetHrp = getTargetInfo(targetModel)
	if not targetChar or targetChar == character then return end
	if (targetHrp.Position - hrp.Position).Magnitude > WINGBEAT.HIT_RANGE then return end

	local stunTime = isLastManStanding() and LMS_STUN.WINGBEAT or WINGBEAT.STUN -- [S55] LMS
	-- [original] la victima mira al punto hacia donde va Dante (pos + velocidad)
	local origin = hrp.Position + hrp.AssemblyLinearVelocity
	local applied = stunTarget(character, targetChar, targetHrp, stunTime, origin)
	if not applied then return end -- iframe del EXE: Dante sigue volando

	state.hitDone = true
	playRigSound(character, "Hit")
	playRigSound(character, "shriek")
	pulseWeaponFx(character, 0.1)
	cooldowns.createCooldown(player, WB_CD,
		(isSupportUnit(targetChar) and COOLDOWNS.WINGBEAT_HIT_SUPPORT or COOLDOWNS.WINGBEAT_HIT))

	-- [original] MightAswellJump:FireClient(atacante, modeloVictima): rebote +
	-- giro hacia la victima en el cliente del ATACANTE
	abilitiesRemote:FireClient(player, "danteWingbeatHit", targetHrp.Position)
	-- cierra el vuelo (Quick Swing a 0 por golpe conectado)
	finishWingbeat(player, "hit")
end

-- El cliente aterrizo: el vuelo termino sin mas (el cooldown sigue contando).
function dante.wingbeatLand(player)
	local state = wingbeatState[player]
	if not state or state.phase ~= "jump" then return end
	finishWingbeat(player, "land")
end

-- // LIMPIEZA //
Players.PlayerRemoving:Connect(function(player)
	wingbeatState[player] = nil
	swingOpenUntil[player] = nil
	if player.Character then
		releaseIframes(player.Character)
	end
end)

print("[DANTE-ABILITIES-SV] " .. BUILD .. " Modulo de habilidades de Dante (Quick Swing + Wingbeat + pasiva LMS: stuns " .. tostring(LMS_STUN.QUICK_SWING) .. " s / " .. tostring(LMS_STUN.WINGBEAT) .. " s en Last Man Standing) cargado en ServerScriptService > game > abilities > dante.")
return dante
