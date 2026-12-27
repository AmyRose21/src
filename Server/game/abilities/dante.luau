--!strict
-- [SESION 38 · DANTE NATIVO TD] Server/game/abilities/dante.luau ============
-- PURSUITCORE FUERA: Dante ya es un personaje nativo del TD. Sus 2 moves se
-- re-implementan con los SISTEMAS PROPIOS del TD (stunning/soundEffects/
-- cooldowns/movementGuard), igual que knuckles.luau. Fuente de valores:
-- dump original nucleo.rar, Users/Dante/Quick Swing (90 l) + Wingbeat
-- (352 l) — misma logica, rutas TD.
--
-- QUICK SWING (E) — golpe frontal con la HEROSBLADE:
--   * windup 0.1 s: sonidos "Swing1/Swing2" alternados del rig + trail.
--   * rango 15 (original), hitbox 4x5x6 @ (0,0,-2) -> radius TD 15.
--   * IFrames 0.8 (mini-invulnerabilidad: tag "invincibility" del TD, la
--     usa knuckles.punch igual) + cooldown 22.
--   * stun escalado por stacks: 1 - 0.1*(stacks-1); 2 si vas SOLO (LMS
--     real del TD: un unico superviviente vivo); el original era
--     "#Teams.Users:GetPlayers() <= 1" y "2 si vas solo contra terminator".
--   * knockback 25 (vector dir*25 del original; duracion/potencia de
--     knuckles.punch: el motor ApplyStun del TD los necesita).
--   * mitad de cooldown si la victima es del bando enemigo de apoyo
--     (original: cooldown /= 2 al golpear Zombie; equivalente TD: tag
--     "minion" o "exe").
--   * XP: AwardPointsAndXP del original -> stub no-op (no hay ProfileFolder
--     con XP de PursuitCore en el TD; si algun dia se quiere, va aqui).
--
-- WINGBEAT (Q) — el vuelo por peticion del cliente:
--   * "wingbeatStart": tag "flying" del TD (el vuelo fisico lo maneja el
--     CLIENTE con su RenderStepped, mismo patron que tailsdoll/fly.luau),
--     WingbeatReady=true, cooldown 30, invulnerable mientras vuela
--     (tag "invincibility" refrescado mientras dure el vuelo).
--   * "wingbeatEnd": tag fuera, WingbeatReady=false, cooldown 10 (cancelo
--     como el original).
--   * GOLPE AEREO: el cliente reporta la victima -> "wingbeatHit": stun
--     1.5 escalado (3 solo), cooldown 20 (10 si enemigo de apoyo), gira al
--     cliente hacia la victima (FireClient del original: replicado por el
--     abilitiesRemote de vuelta al cliente).
-- ============================================================================

local dante = {}

-- // SERVICIOS //
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

-- // REFERENCIAS //
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local modules = ServerScriptService:FindFirstChild("modules")
local isStudio = game:GetService("RunService"):IsStudio()

-- // MÓDULOS TD //
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local cooldowns = require(modules:FindFirstChild("cooldowns"))
local remotesFolder = ReplicatedStorage:FindFirstChild("remotes")
local abilitiesRemote = remotesFolder and remotesFolder:FindFirstChild("abilities")

-- // CONSTANTES (fieles al original) //
local COOLDOWNS = {
	QUICK_SWING = 22,
	QUICK_SWING_ENEMY = 11, -- 22/2 (original: cooldown /= 2 al golpear Zombie)
	WINGBEAT_START = 30,
	WINGBEAT_CANCEL = 10,
	WINGBEAT_HIT = 20,
	WINGBEAT_HIT_ENEMY = 10, -- 20/2
}

local QUICK_SWING = {
	DELAY = 0.1, -- windup original (task.delay(0.1))
	RANGE = 15, -- rango original del hitbox
	KNOCKBACK = 25, -- knockback original
	DURATION = 0.5, -- duracion knockback (patron knuckles)
	POWER = Vector3.new(15000, 0, 15000), -- potencia knockback (patron knuckles)
	IFRAMES = 0.8, -- mini-invulnerabilidad original
}

local WINGBEAT = {
	HIT_STUN = 1.5,
	HIT_KNOCKBACK = 25,
	HIT_DURATION = 0.5,
	HIT_POWER = Vector3.new(15000, 0, 15000),
}

-- // HELPERS //

-- ¿Queda UN unico superviviente vivo? (equivalente TD del "#Teams.Users
-- :GetPlayers() <= 1" del original: LMS real = stun doble / triple)
local function soloSurvivor(ignoreChar: Model): boolean
	local alive = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		local c = plr.Character
		if c and c ~= ignoreChar and c.Parent
			and not c:HasTag("dead") and not c:HasTag("downed")
			and (c:HasTag("survivor") or c:HasTag("alive")) then
			alive += 1
		end
	end
	return alive <= 1
end

-- ¿Victima del bando enemigo de apoyo? (original: workspace.Players.Zombies
-- -> cooldown a la MITAD; equivalente TD: tag "minion" o "exe")
local function isEnemySide(targetChar: Model): boolean
	return targetChar:HasTag("minion") or targetChar:HasTag("exe")
end

-- Validación comun: jugador vivo, con personaje dante, fuera de cooldown.
local function validate(player: Player, cdName: string)
	if not player or not player.Parent then return nil end
	local character = player.Character
	if not character or not character.Parent then return nil end
	-- [SESION 38] Dante es nativo ya: el gate es el TAG del morph del TD,
	-- como knuckles ("knuckles"). En Studio se permite probar siempre.
	if not isStudio and not character:HasTag("dante") then return nil end
	if cooldowns.isOnCooldown(player, cdName) then return nil end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then return nil end
	return character, hrp
end

-- Sonidos "Swing1/Swing2"/"Hit" del rig (los trae el modelo de Dante).
local function playRigSound(character: Model, name: string, volume: number?)
	local weapon = character:FindFirstChild("Weapon")
	if not weapon then return end
	local sfx = weapon:FindFirstChild(name)
	if sfx and sfx:IsA("Sound") then
		sfx.Volume = volume or sfx.Volume
		sfx:Play()
	end
end

local function addInvincibility(character: Model, seconds: number)
	if not character:HasTag("invincibility") then
		character:AddTag("invincibility")
	end
	task.delay(seconds + 0.2, function()
		if character and character.Parent and character:HasTag("invincibility")
			and not character:HasTag("flying") then
			character:RemoveTag("invincibility")
		end
	end)
end

-- // QUICK SWING (E) ===========================================================

local swingState = {} -- [player] = 1|2 (alterna Swing1/Swing2 del original)

function dante.quickSwing(player: Player): ()
	local character, hrp = validate(player, "danteQuickSwingCooldown")
	if not character or not hrp then return end

	-- alterna el swing (original: swing 1 <-> 2)
	if swingState[player] == 1 then
		swingState[player] = 2
	else
		swingState[player] = 1
	end
	local swingN = tostring(swingState[player])

	-- Quick Swing no ejecuta en pleno vuelo del Wingbeat (original:
	-- "WingbeatReady == false"). El tag "flying" del TD ES ese estado.
	if character:HasTag("flying") then
		cooldowns.createCooldown(player, "danteQuickSwingCooldown", COOLDOWNS.QUICK_SWING)
		return
	end

	-- IFrames 0.8 (mini-invulnerabilidad del original)
	addInvincibility(character, QUICK_SWING.IFRAMES)

	-- cooldown 22 (el enemigo golpeado lo rebaja a la mitad)
	cooldowns.createCooldown(player, "danteQuickSwingCooldown", COOLDOWNS.QUICK_SWING)

	task.delay(QUICK_SWING.DELAY, function()
		if not character or not character.Parent then return end

		playRigSound(character, "Swing" .. swingN, 2)

		-- Detección con el motor del TD (getTargetsInRadius de knuckles):
		local origin = hrp.Position
		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Exclude
		overlapParams.FilterDescendantsInstances = {character}
		overlapParams.MaxParts = 10
		local parts = Workspace:GetPartBoundsInRadius(origin, QUICK_SWING.RANGE, overlapParams)
		local processedChars = {}

		for _, part in ipairs(parts) do
			local targetChar = part.Parent
			if targetChar and targetChar:IsA("Model") and not processedChars[targetChar] then
				local targetHrp = targetChar:FindFirstChild("HumanoidRootPart")
				local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
				if targetHrp and targetHum and targetHum.Health > 0
					and (targetChar:HasTag("exe") or targetChar:HasTag("decoy")) then
					processedChars[targetChar] = true
					local targetPlayer = Players:GetPlayerFromCharacter(targetChar)
					local targetEntity: any = targetPlayer or targetChar

					-- stun escalado por stacks (original) o doble en LMS real.
					-- Los stacks del PursuitCore no existen en el TD: stack=1
					-- base (stun 1), soloSurvivor() duplica (stun 2) — la
					-- formula entera vive aqui por si vuelve el sistema.
					local stacks = 1
					local stunTime = 1 - 0.1 * (stacks - 1)
					if soloSurvivor(character) then
						stunTime = 2
					end

					local dir = (targetHrp.Position - origin).Unit
					if dir.Magnitude < 0.01 then dir = hrp.CFrame.LookVector end
					stunning.ApplyStun(targetEntity, stunTime, character, {
						vector = dir * QUICK_SWING.KNOCKBACK,
						duration = QUICK_SWING.DURATION,
						power = QUICK_SWING.POWER
					}, "DanteQuickSwing")

					-- golpe a enemigo de apoyo -> cooldown a la MITAD (original)
					if isEnemySide(targetChar) then
						cooldowns.createCooldown(player, "danteQuickSwingCooldown", COOLDOWNS.QUICK_SWING_ENEMY)
					end
					break
				end
			end
		end
	end)
end

-- // WINGBEAT (Q) ==============================================================

function dante.wingbeatStart(player: Player): ()
	local character, hrp = validate(player, "danteWingbeatCooldown")
	if not character or not hrp then return end
	if character:HasTag("flying") then return end

	character:AddTag("flying")
	-- invulnerable mientras vuela (original: IFrames refrescado por el
	-- servidor durante el vuelo; aqui: tag "invincibility" sostenido)
	if not character:HasTag("invincibility") then
		character:AddTag("invincibility")
	end
	playRigSound(character, "Wingbeat", 2)
	cooldowns.createCooldown(player, "danteWingbeatCooldown", COOLDOWNS.WINGBEAT_START)
end

function dante.wingbeatEnd(player: Player): ()
	local character = player and player.Character
	if not character or not character.Parent then return end
	if character:HasTag("flying") then
		character:RemoveTag("flying")
	end
	if character:HasTag("invincibility") then
		character:RemoveTag("invincibility")
	end
	-- cancelo: cooldown 10 (original: "baja el cooldown a 10 al cancelar")
	if cooldowns.isOnCooldown(player, "danteWingbeatCooldown") then
		cooldowns.createCooldown(player, "danteWingbeatCooldown", COOLDOWNS.WINGBEAT_CANCEL)
	end
end

function dante.wingbeatHit(player: Player, victimChar: Model?): ()
	local character, hrp = validate(player, "danteWingbeatCooldown")
	if not character or not hrp then return end
	if not character:HasTag("flying") then return end
	local targetChar = victimChar
	if not targetChar or not targetChar.Parent then return end
	if not (targetChar:HasTag("exe") or targetChar:HasTag("decoy")) then return end

	-- stun 1.5 escalado (3 solo — original)
	local stunTime = WINGBEAT.HIT_STUN
	if soloSurvivor(character) then
		stunTime = 3
	end

	local targetPlayer = Players:GetPlayerFromCharacter(targetChar)
	local targetEntity: any = targetPlayer or targetChar
	local targetHrp = targetChar:FindFirstChild("HumanoidRootPart")
	if not targetHrp then return end
	local dir = (targetHrp.Position - hrp.Position).Unit
	if dir.Magnitude < 0.01 then dir = hrp.CFrame.LookVector end

	stunning.ApplyStun(targetEntity, stunTime, character, {
		vector = dir * WINGBEAT.HIT_KNOCKBACK,
		duration = WINGBEAT.HIT_DURATION,
		power = WINGBEAT.HIT_POWER
	}, "DanteWingbeat")

	-- gira al cliente hacia la victima (original: FireClient(victima)) y
	-- termina el vuelo (cooldown 20 / 10 si enemigo de apoyo)
	if abilitiesRemote then
		abilitiesRemote:FireClient(player, "wingbeatFace", targetHrp.Position)
	end
	character:RemoveTag("flying")
	if character:HasTag("invincibility") then
		character:RemoveTag("invincibility")
	end
	cooldowns.createCooldown(player, "danteWingbeatCooldown",
		isEnemySide(targetChar) and COOLDOWNS.WINGBEAT_HIT_ENEMY or COOLDOWNS.WINGBEAT_HIT)
end

Players.PlayerRemoving:Connect(function(player)
	swingState[player] = nil
end)

return dante
