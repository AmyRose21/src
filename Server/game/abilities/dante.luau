--!native
--!strict
-- ============================================================
-- [NUEVO: PURSUIT EN TD] Server/game/abilities/dante.luau
-- Habilidades de Dante (PursuitCore) porteadas al pipeline nativo
-- del TD: cooldowns reales (modules/cooldowns), stun via stunning.
-- ApplyStun, dano via signal pursuitDamageRequested (hitReg).
--
-- Porteadas desde el dump CharacterMovesets/Users/Dante:
--   QUICK SWING (E): swing rapido, hitbox frontal 4x5x6, 15 frames.
--     Stun 1s (25 knockback). Cooldown 22s (no baja a 11: en el TD
--     no existe workspace.Players.Zombies).
--   WINGBEAT (Q): vuelo de hasta ~2.8s hacia la camara (anim prepare
--     + salto), al conectar con alguien: stun 1.5s + iframes 0.5/frame
--     durante el vuelo (los concede el servidor). Cooldown 30s
--     (cancel = 10s).
--
-- Del dump NO se portean (no existen en el TD y son ajenos):
--   - datamanager.AwardPointsAndXP (sistema de puntos PursuitCore)
--   - UserStacks (multiplier de stun por stacks: valor fijo 1)
--   - statusmodule AddStatusEffectIndicator (GUI PursuitCore): en su
--     lugar el icono queda "gris" via el cooldown del TD (HUD).
--
-- Convenciones del original que se respetan:
--   - swing alterna 1/2 para el sonido (Swing1/Swing2 del Weapon).
--   - WingbeatReady/WingbeatJump en Stats.Variables (el servidor lee
--     Stats.Variables; statsProvider ya la provisiona).
--   - sonidos en el rig: Weapon.Swing1/Swing2/Hit/shriek,
--     HRP.Indicator, HRP.Leap (el modelo Dante los trae).
--   - UpperFire/UpperTrail (Particulas del Weapon) on/off.
--
-- Instalacion: ServerScriptService/game/abilities/dante.luau
--              (ModuleScript; el init.luau de abilities lo requiere)
-- ============================================================

local dante = {}
dante.internal = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local remotesFolder = ReplicatedStorage:WaitForChild("remotes")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local signalsFolder = ServerScriptService:WaitForChild("global"):WaitForChild("signals")

local cooldowns = require(ServerScriptService.modules.cooldowns)
local stunning = require(serverGameFolder:FindFirstChild("stunning"))
local replication = require(serverGameFolder:FindFirstChild("replication"))

-- signal de hitReg: evasion -> escudo -> temporal -> health (sesion 10)
local pursuitDamageSignal = signalsFolder:FindFirstChild("pursuitDamageRequested")

local CONSTANTS = {
	COOLDOWN_QUICK_SWING = 22,
	COOLDOWN_WINGBEAT = 30,
	COOLDOWN_WINGBEAT_CANCEL = 10,
	SWING_STUN = 1,
	SWING_KNOCKBACK = 25,
	SWING_RANGE_STUDS = 8, -- hitbox frontal 4x5x6 a offset -2
	WINGBEAT_STUN = 1.5,
	WINGBEAT_KNOCKBACK = 25,
	WINGBEAT_MAX_FLIGHT = 3,
	WINGBEAT_IFRAMES_PER_TICK = 0.5,
}

local COOLDOWN_NAMES = {
	QUICK_SWING = "danteQuickSwingCooldown",
	WINGBEAT = "danteWingbeatCooldown",
}

-- ============ helpers ============

local function getDanteStats(player: Player): Folder?
	local char = player.Character
	if not char then return nil end
	return char:FindFirstChild("Stats") :: Folder?
end

local function playWeaponSound(char: Model, soundName: string)
	local weapon = char:FindFirstChild("Weapon", true)
	if not weapon then return end
	for _, child in ipairs(weapon:GetChildren()) do
		if child:IsA("Sound") and child.Name == soundName then
			child:Play()
		end
	end
end

local function setWeaponParticles(char: Model, on: boolean, duration: number?)
	local weapon = char:FindFirstChild("Weapon", true)
	if not weapon then return end
	local fire = weapon:FindFirstChild("UpperFire", true)
	local trail = weapon:FindFirstChild("UpperTrail", true)
	if fire then (fire :: any).Enabled = on end
	if trail then (trail :: any).Enabled = on end
	if on and duration then
		task.delay(duration, function()
			if fire then (fire :: any).Enabled = false end
			if trail then (trail :: any).Enabled = false end
		end)
	end
end

local function playHrpSound(char: Model, soundName: string)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local snd = hrp:FindFirstChild(soundName)
	if snd and snd:IsA("Sound") then
		snd:Play()
	end
end

-- Hitbox server: misma geometria que el dump (createHitboxOld):
-- parte invisible en el character durante N frames, GetPartsInPart.
local function sweepHitbox(player: Player, size: Vector3, offset: CFrame, frames: number): Model?
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return nil end

	local part = Instance.new("Part")
	part.Name = "DanteHitbox"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Transparency = 1
	part.Size = size
	part.Parent = char

	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = { char }

	for _ = 1, frames do
		part.CFrame = hrp.CFrame * offset
		for _, touched in ipairs(workspace:GetPartsInPart(part, overlap)) do
			local model = touched:FindFirstAncestorOfClass("Model")
			if model and model ~= char and model:FindFirstChildOfClass("Humanoid") then
				-- reglas de invulnerabilidad/equipo del TD
				if not (model:HasTag("iframes") or model:HasTag("invincibility")
					or model:HasTag("dead") or model:HasTag("downed")) then
					local victimPlayer = Players:GetPlayerFromCharacter(model)
					if victimPlayer then
						local settingsDisplay = ReplicatedStorage:FindFirstChild("settingsDisplay")
						local gamemode = settingsDisplay and settingsDisplay:FindFirstChild("gamemode")
						local sameTeam = false
						if gamemode and (gamemode :: StringValue).Value == "teamVsTeam" then
							sameTeam = (char:HasTag("team1") and model:HasTag("team1"))
								or (char:HasTag("team2") and model:HasTag("team2"))
						end
						if not sameTeam then
							part:Destroy()
							return model
						end
					end
				end
			end
		end
		task.wait()
	end
	part:Destroy()
	return nil
end

local function stunVictim(victimChar: Model, duration: number, knockback: number, attacker: Player)
	local attackerChar = attacker.Character
	local fromPos = attackerChar and attackerChar:FindFirstChild("HumanoidRootPart")
		and (attackerChar.HumanoidRootPart :: BasePart).Position
	stunning.ApplyStun(victimChar, duration, attacker, {
		vector = if fromPos then (Vector3.new(0, 0, 0) - Vector3.new(fromPos.X, 0, fromPos.Z)) else nil,
		duration = 0.5,
		power = Vector3.new(knockback, knockback / 2, knockback),
	}, "dante")
end

-- ============ QUICK SWING (E) ============
-- Dump: alterna swing 1/2, 0.1s de delay, hitbox 4x5x6 offset -2 Z,
-- 15 frames, sonido Swing{1,2}+Hit, UpperFire/UpperTrail 0.2s,
-- stun ~1s/25 knockback. Cooldown 22s.
dante.internal.swingState = {} -- [playerId] = 1|2

function dante.quickSwing(player: Player)
	if cooldowns.isOnCooldown(player, COOLDOWN_NAMES.QUICK_SWING) then return end

	local char = player.Character
	local stats = getDanteStats(player)
	if not (char and stats) then return end
	if char:HasTag("stunned") then return end

	-- Stats.Variables.WingbeatReady == false: el original solo swingea
	-- cuando NO esta volando (dump line: "WingbeatReady == false").
	local vars = stats:FindFirstChild("Variables")
	local wingbeatReady = vars and vars:FindFirstChild("WingbeatReady") :: BoolValue?
	if wingbeatReady and wingbeatReady.Value == true then return end

	cooldowns.createCooldown(player, COOLDOWN_NAMES.QUICK_SWING, CONSTANTS.COOLDOWN_QUICK_SWING)

	local swing = dante.internal.swingState[player.UserId] == 2 and 1 or (dante.internal.swingState[player.UserId] == 1 and 2 or 1)
	dante.internal.swingState[player.UserId] = swing

	task.delay(0.1, function()
		local charNow = player.Character
		if not charNow then return end

		playWeaponSound(charNow, "Swing" .. swing)
		setWeaponParticles(charNow, true, 0.2)

		local victim = sweepHitbox(player, Vector3.new(4, 5, 6), CFrame.new(0, 0, -2), 15)

		if not victim then return end

		playWeaponSound(charNow, "Hit")

		stunVictim(victim, CONSTANTS.SWING_STUN, CONSTANTS.SWING_KNOCKBACK, player)

		-- animacion de golpe del arma en la victima (via canonica TD)
		local victimPlayer = Players:GetPlayerFromCharacter(victim)
		if victimPlayer then
			replication.handleReplication(victimPlayer, "hitAnimation")
		end
	end)
end

-- ============ WINGBEAT (Q) ============
-- Dump: prepare (cliente controla vuelo), salto con BodyVelocity,
-- al conectar: stun 1.5s, iframes 0.5 por tick, cooldown 30/20/10.
-- AQUI: el servidor recibe "danteWingbeatLaunch" con la DIRECCION
-- validada (vector unit), mueve el character con LinearVelocity y
-- revisa colision con victima real; el cliente solo pide el launch.
function dante.wingbeatLaunch(player: Player, direction: any)
	if typeof(direction) ~= "Vector3" then return end
	if direction.Magnitude < 0.5 or direction.Magnitude > 1.5 then return end -- debe ser unit
	if cooldowns.isOnCooldown(player, COOLDOWN_NAMES.WINGBEAT) then return end

	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local stats = getDanteStats(player)
	if not (char and hrp and humanoid and stats) then return end
	if char:HasTag("stunned") then return end

	cooldowns.createCooldown(player, COOLDOWN_NAMES.WINGBEAT, CONSTANTS.COOLDOWN_WINGBEAT)

	-- marca de vuelo activo (Stats.Variables.WingbeatReady, como el dump)
	local vars = stats:FindFirstChild("Variables")
	if vars then
		local ready = vars:FindFirstChild("WingbeatReady") :: BoolValue?
		if ready then ready.Value = true end
	end

	char:AddTag("iframes") -- vuelo invulnerable (dump: IFrames 0.5 en loop)
	playHrpSound(char, "Indicator")
	setWeaponParticles(char, true, CONSTANTS.WINGBEAT_MAX_FLIGHT)

	-- impulso: misma formula del dump (Direction * 80 + (0,20,0))
	local velocity = Instance.new("LinearVelocity")
	velocity.Name = "DanteWingbeatVelocity"
	velocity.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
	velocity.MaxAxesForce = Vector3.new(50000, 50000, 50000)
	velocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	velocity.VectorVelocity = direction * 80 + Vector3.new(0, 20, 0)
	velocity.Parent = hrp

	-- aterrizaje: decrecer Y hasta tocar suelo (dump: -15 Y por tick)
	local flightConn
	local elapsed = 0
	local hitDone = false

	flightConn = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if not (char.Parent and hrp.Parent) then
			flightConn:Disconnect()
			return
		end
		velocity.VectorVelocity -= Vector3.new(0, 15 * dt * 2, 0)

		-- colision con victima durante el vuelo (hitbox 7.5^3 como el dump)
		if not hitDone then
			local victim = sweepHitbox(player, Vector3.new(7.5, 7, 7.5), CFrame.new(0, -0.5, 0), 1)
			if victim then
				hitDone = true
				playWeaponSound(char, "Hit")
				playHrpSound(char, "Leap")
				stunVictim(victim, CONSTANTS.WINGBEAT_STUN, CONSTANTS.WINGBEAT_KNOCKBACK, player)
				local victimPlayer = Players:GetPlayerFromCharacter(victim)
				if victimPlayer then
					replication.handleReplication(victimPlayer, "hitAnimation")
				end
				-- el dump resetea el cooldown a 20 al conectar:
				cooldowns.createCooldown(player, COOLDOWN_NAMES.WINGBEAT, 20)
			end
		end

		-- suelo o tiempo agotado: terminar vuelo
		if humanoid.FloorMaterial ~= Enum.Material.Air or elapsed >= CONSTANTS.WINGBEAT_MAX_FLIGHT then
			flightConn:Disconnect()
			char:RemoveTag("iframes")
			if velocity.Parent then velocity:Destroy() end
			if vars then
				local ready = vars:FindFirstChild("WingbeatReady") :: BoolValue?
				if ready then ready.Value = false end
			end
			setWeaponParticles(char, false)
		end
	end)
end

function dante.wingbeatCancel(player: Player)
	-- dump: cancelar durante prepare deja el cooldown en 10
	local char = player.Character
	local stats = getDanteStats(player)
	if not (char and stats) then return end
	local vars = stats:FindFirstChild("Variables")
	local ready = vars and vars:FindFirstChild("WingbeatReady") :: BoolValue?
	if ready and ready.Value == false then
		-- estaba en prepare (no volando): cooldown de cancel
		if not cooldowns.isOnCooldown(player, COOLDOWN_NAMES.WINGBEAT) then
			cooldowns.createCooldown(player, COOLDOWN_NAMES.WINGBEAT, CONSTANTS.COOLDOWN_WINGBEAT_CANCEL)
		end
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local vel = hrp and hrp:FindFirstChild("DanteWingbeatVelocity")
	if vel then vel:Destroy() end
end

-- ============ limpieza ============
Players.PlayerRemoving:Connect(function(player)
	dante.internal.swingState[player.UserId] = nil
end)

return dante
