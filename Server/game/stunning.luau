--!strict
-- Top
local stun = {}
local stunnedPlayers = {}

-- Services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")

-- Reference
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local gameFolder = ServerScriptService:FindFirstChild("game")
local gamemodeValue = settingsDisplay:FindFirstChild("gamemode")

-- Modules
local replication = require(gameFolder:FindFirstChild("replication"))
local soundEffects = require(gameFolder:FindFirstChild("soundEffects"))
local tortureState = require(gameFolder:FindFirstChild("tortureState")) -- [TD-TORTURA] vida sombra del subconsciente

-- Variables
local STUN_TAG = "stunned"
local STUN_ATTRIBUTE = "isStunned"
local DEFAULT_KNOCKBACK_MAX_FORCE_AXES = Vector3.new(20000, 0, 20000) 
local PROXIMITY_RADIUS_FOR_SAVE_EVENT = 35

-- TABLA CENTRALIZADA DE DAÑO A LOS EXE
stun.DAMAGE_VALUES = {
	AmyHammer = 16,             -- (10 * 1.6)
	AmySpin = 3.2,              -- (2 * 1.6) por tick
	AmyThrow = 24,              -- (15 * 1.6)
	AmyCounter = 19.2,          -- (12 * 1.6)
	TailsLaser = 32,            -- (20 * 1.6)
	EggmanTurret = 1.8,         -- (3 * 1.6) por disparo
	EggmanZapper = 1.6,         -- (1 * 1.6) por tick
	KnucklesPunch = 19.2,       -- (12 * 1.6)
	KnucklesCounter = 19.2,     -- (12 * 1.6)
	ShadowHoming = 12.8,        -- (8 * 1.6)
	ShadowBoost = 9.6,          -- (6 * 1.6)
	RougeC4 = 48,               -- (30 * 1.6)
	SilverOrb = 12.8,           -- (8 * 1.6)
	BlazeTornado = 3.2,         -- (2 * 1.6) por tick
	BlazeHeatWave = 16,         -- (10 * 1.6)
	SonicDropDash = 9.6,        -- (6 * 1.6)
	VanillaPunch = 4.8,         -- (3 * 1.6) por golpe de agarre

	MetalSonicSelfDestruct = 120, -- El sacrificio definitivo de Metal Sonic
	MetalSonicPush = 8,          -- Empuje de Metal Sonic
	DarkFlash = 40,              -- Técnica prohibida de Sonic (Frontier / Dark)
	AdminChaos = 10              -- [EXE-IFRAME V2] arma admin Sticky Chaos (atraviesa iframes)
}

-- [NUEVO] Filtro para evitar emitir destellos físicos en ataques elementales, de energía o explosivos
local NO_HIT_PARTICLES = {
	["EggmanZapper"] = true,           -- Electricidad
	["EggmanTurret"] = true,           -- Balas/Láser
	["BlazeTornado"] = true,           -- Fuego
	["BlazeHeatWave"] = true,          -- Fuego
	["RougeC4"] = true,                -- Explosión
	["MetalSonicSelfDestruct"] = true, -- Explosión
	["MetalSonicPush"] = true,         -- Embestida con propulsores (Propio FX)
	["ShadowBoost"] = true,            -- Impacto de aura de energía (Propio FX)
	["TailsLaser"] = true,             -- Rayo de energía pura
	["SilverOrb"] = true,              -- Energía Psicoquinética (Ya tiene FX de impacto)
	["DarkFlash"] = true               -- Destello oscuro/mágico
}

-- Lista de Tags de habilidades que deben cancelarse al recibir Stun
local ABILITY_TAGS_TO_CANCEL = {
	"flying",           -- Tails Doll
	"charging",         -- Kolossos
	"spindash",         -- Sonic.exe
	"gliding",          -- Tails
	"canHit",           -- Ataque básico / Slash
	"slashing",         -- Tails Doll Slash
	"pushing",          -- Metal Sonic
	"hammerSpinning",   -- Amy
	"rolling",          -- Amy Roll
	"spinning",         -- Blaze Tornado
	"thiefSpinning"     -- Ladrona Tornado
}

-- Lista de Nombres de Físicas (LinearVelocity/BodyVelocity) a destruir
local PHYSICS_TO_DESTROY = {
	"fly", "flightForce",       -- Vuelo
	"chargeBoost",              -- Carga
	"spindashBoost",            -- Spindash
	"glideBoost",               -- Planeo
	"slashBoost",               -- Slash
	"pushBoost",                -- Push
	"rollBoost",                -- Roll
	"linearVelocity"            -- Genérico
}

-- [EXE-IFRAME V2] ============================================================
-- Sistema de Iframe ANTI-TOQUE para EXEs (corrección de la dueña sobre la
-- V1): al ser aturdido, el EXE gana DOS ventanas donde las habilidades NO
-- LO TOCAN — ni daño, ni stun, ni knockback, ni sonidos de impacto; los
-- golpes pasan de largo (solo suena el "miss" del cue, como la evasión):
--   1) DE RODILLAS: mientras dure el stun actual. Casi nada lo toca,
--      SALVO: el homing attack de Shadow, y el martillo de Amy Prime o
--      Specter (golpe / lanzamiento / giro). Cualquier OTRA Amy solo lo
--      atraviesa con el GIRO de martillo.
--   2) DE PIE: 2 s tras recuperarse. Nada lo toca SALVO ataques que
--      vengan de Amy Frontier o de Specter.
-- Notas: el espejo del señuelo (decoy) SIGUE funcionando (por el clon se
-- puede sangrar la barra del dueño: contrajuego al iframe); el arma admin
-- ("AdminChaos") y los stuns de sistema (panel) siempre atraviesan.
-- ===========================================================================
local EXE_IFRAME_STATE_ATTRIBUTE = "ExeIframeState" -- "kneeling" | "standing"
local EXE_STANDING_IFRAME_SECONDS = 2 -- ventana de gracia al ponerse de pie

-- ¿Es un EXE de verdad (no minion/señuelo) vivo y presente?
local function isExeWithIframe(character: Model?): boolean
	if not character or not character.Parent then
		return false
	end
	if not character:HasTag("exe") then
		return false
	end
	if character:HasTag("minion") or character:HasTag("decoy") then
		return false
	end
	return true
end

-- Amy Prime = estatus Prime (o Super Form, mismo criterio que amy.luau).
local function sourceIsAmyPrime(sourceChar: Model?): boolean
	if not sourceChar then
		return false
	end
	return sourceChar:GetAttribute("IsAmyPrime") == true or sourceChar:GetAttribute("IsSuperForm") == true
end

local function sourceIsSpecter(sourceChar: Model?): boolean
	return sourceChar ~= nil and sourceChar:HasTag("amyspectr")
end

local function sourceIsFrontier(sourceChar: Model?): boolean
	return sourceChar ~= nil and sourceChar:HasTag("amyrosefrontier")
end

-- Cualquier versión de Amy (normal, legacy, frontier, spectr o prime).
local function sourceIsAnyAmy(sourceChar: Model?): boolean
	if not sourceChar then
		return false
	end
	return sourceChar:HasTag("amy") or sourceChar:HasTag("amylegacy")
		or sourceIsFrontier(sourceChar) or sourceIsSpecter(sourceChar)
		or sourceChar:GetAttribute("IsAmyPrime") == true
end

-- ¿Este stun concreto debe quedar BLOQUEADO por el iframe del EXE?
-- (true = bloqueado: el daño ya entró antes de llegar aquí, pero no habrá
-- stun nuevo, ni knockback, ni encaramiento hacia el atacante).
local function exeIframeBlocksStun(character: Model, sourceChar: Model?, attackKey: string?): boolean
	if not isExeWithIframe(character) then
		return false
	end

	local iframeState = character:GetAttribute(EXE_IFRAME_STATE_ATTRIBUTE)
	if iframeState ~= "kneeling" and iframeState ~= "standing" then
		return false
	end

	-- Stuns de sistema/admin (sin atacante y sin clave de daño, p. ej. el
	-- toggle de 9999 s del panel): SIEMPRE pasan, el iframe no es para ellos.
	if not sourceChar and attackKey == nil then
		return false
	end

	-- [EXE-IFRAME V2] Herramienta admin (Sticky Chaos): siempre atraviesa —
	-- los admins tienen que poder probar y punir aunque el iframe esté activo.
	if attackKey == "AdminChaos" then
		return false
	end

	if iframeState == "kneeling" then
		-- Homing attack de Shadow: siempre atraviesa el iframe de rodillas.
		if attackKey == "ShadowHoming" then
			return false
		end

		-- Martillo (golpe / lanzamiento / giro): solo de Amy Prime o Specter.
		if attackKey == "AmyHammer" or attackKey == "AmyThrow" or attackKey == "AmySpin" then
			if sourceIsAmyPrime(sourceChar) or sourceIsSpecter(sourceChar) then
				return false
			end
			-- El resto de Amys conserva SOLO el giro de martillo.
			if attackKey == "AmySpin" and sourceIsAnyAmy(sourceChar) then
				return false
			end
		end

		return true
	end

	-- DE PIE: solo atraviesan ataques de Amy Frontier o Specter.
	if sourceIsFrontier(sourceChar) or sourceIsSpecter(sourceChar) then
		return false
	end
	return true
end

-- De rodillas -> de pie: arranca la ventana de gracia tras recuperarse.
local function beginExeStandingIframe(character: Model?)
	if not isExeWithIframe(character) then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end

	character:SetAttribute(EXE_IFRAME_STATE_ATTRIBUTE, "standing")
	task.delay(EXE_STANDING_IFRAME_SECONDS, function()
		if character and character.Parent and character:GetAttribute(EXE_IFRAME_STATE_ATTRIBUTE) == "standing" then
			character:SetAttribute(EXE_IFRAME_STATE_ATTRIBUTE, nil)
		end
	end)
end

-- [EXE-IFRAME V2] Resuelve el atacante para las puertas del anti-toque:
-- acepta Player o Model y devuelve su Character (o nil para strings/nil).
local function resolveSourceCharacter(source: any): Model?
	if source and typeof(source) == "Instance" then
		if source:IsA("Player") then
			return source.Character
		elseif source:IsA("Model") then
			return source
		end
	end
	return nil
end

-- [EXE-IFRAME V2] Cue de "no conectó" (mismo lenguaje sonoro que la
-- evasión): un "miss" en la posición del EXE, con anti-spam de 0.75 s
-- para golpes multi-tick (zapper, giro de martillo, láser). Sin animación
-- de esquiva: un EXE de rodillas no esquiva, los golpes simplemente
-- pasan a través de él. (Silencio total preferido: borrar las 2 líneas
-- del sonido.)
local EXE_IFRAME_WHIFF_COOLDOWN = 0.75
local function playExeWhiffCue(character: Model)
	local lastCue = character:GetAttribute("ExeIframeWhiffAt")
	local now = os.clock()
	if type(lastCue) == "number" and now - lastCue < EXE_IFRAME_WHIFF_COOLDOWN then
		return
	end
	character:SetAttribute("ExeIframeWhiffAt", now)
	local whiffSound = soundEffects.createSound(character, "miss", { soundId = "rbxassetid://4612375233" })
	if whiffSound then whiffSound:Play() end
end

-- [EXE-IFRAME V2] Puerta PÚBLICA de anti-toque para las habilidades y
-- el melee (hitReg): ¿este golpe debe pasar de largo sobre un EXE en
-- iframe? true = el llamador se salta TODO su intercambio (sin daño,
-- sin stun, sin bloqueo consumido, sin sonidos de impacto). Acepta
-- Player o Model como objetivo y como atacante; señuelos y no-exes
-- devuelven false. Reproduce el cue de "miss" al bloquear (la puerta
-- interna de ApplyStun también lo hace; jamás se duplica: si esto
-- bloquea, ApplyStun ya no se llama, y si esto deja pasar, la
-- interna también deja pasar).
function stun.ExeIframeBlocks(targetEntity: Player | Model, sourceChar: any, attackKey: string?): boolean
	local character: Model? = nil
	if typeof(targetEntity) == "Instance" then
		if targetEntity:IsA("Player") then
			character = targetEntity.Character
		elseif targetEntity:IsA("Model") then
			character = targetEntity
		end
	end
	if not character then
		return false
	end
	if exeIframeBlocksStun(character, resolveSourceCharacter(sourceChar), attackKey) then
		playExeWhiffCue(character)
		return true
	end
	return false
end

-- [DOLL-FLY IFRAME] =====================================================
-- Ventana de anti-toque para el DESPEGUE del vuelo del Tails Doll (pedido
-- de la dueña): 1.5 s desde que arranca el vuelo para que nadie le corte el
-- arranque con un stun en el primer segundo (perdería el vuelo + su cooldown
-- en vano). Reusa la ventana "de pie" del iframe: solo Amy Frontier o
-- Specter la atraviesan (el contrajuego del iframe queda intacto). Si ya hay
-- una ventana activa (de rodillas o de pie en curso) NO se pisa: jamás se
-- acorta una protección en marcha.
function stun.GrantTakeoffIframe(target: Player | Model, seconds: number)
	local character: Model? = nil
	if typeof(target) == "Instance" then
		if target:IsA("Player") then
			character = target.Character
		elseif target:IsA("Model") then
			character = target
		end
	end
	if not isExeWithIframe(character) then
		return
	end
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	local currentState = character:GetAttribute(EXE_IFRAME_STATE_ATTRIBUTE)
	if currentState == "standing" or currentState == "kneeling" then
		return -- ya protegido: no se pisa ni se acorta la ventana en curso
	end
	character:SetAttribute(EXE_IFRAME_STATE_ATTRIBUTE, "standing")
	task.delay(math.max(0.1, seconds), function()
		if character and character.Parent and character:GetAttribute(EXE_IFRAME_STATE_ATTRIBUTE) == "standing" then
			character:SetAttribute(EXE_IFRAME_STATE_ATTRIBUTE, nil)
		end
	end)
end

-- [V22 CLON] ESPEJO DE VIDA DEL SEÑUELO (decoy) DE SONIC.EXE:
-- Cada punto de daño que recibe el clon se refleja en la barra REAL del EXE
-- dueño (la misma que ven todos los jugadores). Así el clon no se delata:
-- la barra baja exactamente igual que si el EXE hubiera recibido el golpe
-- él mismo.
--
-- [V24 SANGRE PRESTADA] (rediseño de balance pedido por la dueña): el x3
-- de la V23 convertía al clon en una CARGA (focusearlo derretía la barra
-- del dueño 3 veces más rápido y nadie sacaría nunca un clon así). Nuevo
-- reparto, sin segunda barra y sin delación:
--   * El clon tiene CUERPO PROPIO: 35% de la barra máxima del EXE (297 de
--     850). Recibe el daño 1:1 (MISMO ritmo que el EXE real = cero tells)
--     y cae cuando SU cuerpo se agota: ya no es un segundo tanque de 850.
--   * El daño al clon baja la barra del dueño 1:1 (neutro: ni escudo
--     gratis ni carga). El EXE solo paga lo que pagaría recibiendo esos
--     golpes él mismo, mientras el clon distrae, embosca y golpea:
--     un estratega, no una carga.
--   * Sigue cayendo con su dueño si la barra del EXE llega a 0.
-- Ajustes: DECOY_DAMAGE_TAKEN_MULT (ritmo del espejo; 1.0 = idéntico al
-- EXE) y DECOY_POOL_PCT (tamaño del cuerpo prestado del clon).
local DECOY_DAMAGE_TAKEN_MULT = 1.0 -- [V24] 1:1 = mismo ritmo que golpear al EXE real
local DECOY_POOL_PCT = 0.35 -- [V24] cuerpo propio del clon: 35% de la barra máxima del dueño

function stun.MirrorDecoyDamage(decoyModel: Model, damageAmount: number): number
	if typeof(decoyModel) ~= "Instance" or not decoyModel:IsA("Model") then return -1 end
	if type(damageAmount) ~= "number" or damageAmount < 0 then damageAmount = 0 end
	-- [V24] registrar el golpe para que el cerebro del clon reaccione
	-- (retirada tras un golpe grande) y aplicar el ritmo del espejo (1:1)
	damageAmount = damageAmount * DECOY_DAMAGE_TAKEN_MULT
	if damageAmount > 0 then
		decoyModel:SetAttribute("LastHitDamage", damageAmount)
		decoyModel:SetAttribute("LastHitAt", os.clock())
	end
	local decoyHum = decoyModel:FindFirstChildOfClass("Humanoid")
	if not decoyHum then return -1 end

	-- 1. Resolver al dueño (el EXE que lo invocó)
	local owner: Player? = nil
	local ownerUserId = decoyModel:GetAttribute("OwnerUserId")
	if type(ownerUserId) == "number" then
		local candidate = Players:GetPlayerByUserId(ownerUserId)
		if candidate then owner = candidate end
	end
	if not owner then
		for _, tag in ipairs(CollectionService:GetTags(decoyModel)) do
			local ownerName = string.match(tag, "^(.+)'s decoy$")
			if ownerName then
				local candidate = Players:FindFirstChild(ownerName)
				if candidate and candidate:IsA("Player") then
					owner = candidate
					break
				end
			end
		end
	end

	-- 2. Reflejar el daño en la barra real del EXE y sincronizar la vida del clon
	local ownerHealth: NumberValue? = nil
	if owner and owner.Parent then
		local ownerDisplay = displayPlayers:FindFirstChild(owner.Name)
		if ownerDisplay then
			local hp = ownerDisplay:FindFirstChild("health")
			if hp and hp:IsA("NumberValue") then
				ownerHealth = hp
			end
		end
	end
	if ownerHealth then
		-- Idéntico a las ramas de jugador de ApplyStun/ApplyDamage (sin absorción
		-- de evasion/escudos) para que la barra baje EXACTAMENTE igual que si el
		-- golpe hubiera caído sobre el EXE real.
		ownerHealth.Value = math.max(0, ownerHealth.Value - damageAmount)
		-- [V24 SANGRE PRESTADA] el clon ya NO se sincroniza con la barra del
		-- dueño: gasta su PROPIO cuerpo (35% de la barra máxima). Si el cuerpo
		-- no está inicializado (spawn con un others.luau viejo), se auto-inicia
		-- aquí (el sistema se cura solo). Al llegar a 0, Roblox dispara la
		-- secuencia de muerte limpia del clon (HealthChanged <= 0 en el cerebro).
		local poolMax = decoyModel:GetAttribute("DecoyPoolMax")
		if type(poolMax) ~= "number" or poolMax <= 0 then
			poolMax = math.floor((ownerHealth:GetAttribute("maxHealth") or 850) * DECOY_POOL_PCT)
			decoyModel:SetAttribute("DecoyPoolMax", poolMax)
		end
		if decoyHum.MaxHealth ~= poolMax then decoyHum.MaxHealth = poolMax end
		decoyHum.Health = math.max(0, decoyHum.Health - damageAmount)
		return decoyHum.Health
	end

	-- 3. Sin dueño disponible (se fue / fin de ronda): decremento directo
	decoyHum.Health = math.max(0, decoyHum.Health - damageAmount)
	return decoyHum.Health
end

-- Internal helpers
local function cancelActiveAbilities(character: Model)
	for _, tag in ipairs(ABILITY_TAGS_TO_CANCEL) do
		if character:HasTag(tag) then
			character:RemoveTag(tag)
		end
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	local torsoFolder = character:FindFirstChild("torso")
	local torso = torsoFolder and torsoFolder:FindFirstChild("torso")

	local partsToCheck = {root, torso}

	for _, part in ipairs(partsToCheck) do
		if part then
			for _, child in ipairs(part:GetChildren()) do
				if child:IsA("LinearVelocity") or child:IsA("BodyVelocity") or child:IsA("BodyGyro") or child:IsA("AlignOrientation") then
					if child.Name ~= "knockback" and child.Name ~= "knockbackOrientation" then
						for _, badName in ipairs(PHYSICS_TO_DESTROY) do
							if string.find(string.lower(child.Name), string.lower(badName)) then
								child:Destroy()
								break
							end
						end
					end
				end
			end
		end
	end
end

local function applyStunEffectsToCharacter(character: Model, playerInstance: Player): ()
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then 
		return 
	end

	cancelActiveAbilities(character)

	local isStunnedBool: any = character:FindFirstChild("stunned")
	if not isStunnedBool then
		isStunnedBool = Instance.new("BoolValue")
		isStunnedBool.Name = "stunned"
		isStunnedBool.Parent = character
	end

	isStunnedBool.Value = true

	if not character:HasTag(STUN_TAG) then
		character:AddTag(STUN_TAG)
	end

	playerInstance:SetAttribute(STUN_ATTRIBUTE, true)

	humanoid.AutoRotate = false
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0

	local hrp = character:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
	end
end

local function removeStunEffectsFromCharacter(character: Model, playerInstance: Player): ()
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then 
		return 
	end

	if character:HasTag(STUN_TAG) then
		character:RemoveTag(STUN_TAG)
	end

	local stunValue = character:FindFirstChild("stunned")
	if stunValue then
		stunValue:Destroy()
	end

	playerInstance:SetAttribute(STUN_ATTRIBUTE, false)
	humanoid.AutoRotate = true
end

local function applyServerSideKnockback(targetCharacter: Model, knockbackVector: Vector3, knockBackPower: Vector3?, knockbackDuration: number, bypassTween: boolean?)
	local humanoidRootPart = targetCharacter:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart or not humanoidRootPart:IsA("BasePart") then
		return
	end
	local attachment: any = humanoidRootPart:FindFirstChildOfClass("Attachment")
	if not attachment then
		attachment = Instance.new("Attachment")
		attachment.Parent = humanoidRootPart
	end
	for _, child in ipairs(humanoidRootPart:GetChildren()) do
		if child.Name == "knockback" or child.Name == "knockbackOrientation" then
			child:Destroy()
		end
	end
	local linearVelocity = Instance.new("LinearVelocity")
	linearVelocity.Name = "knockback"
	linearVelocity.Attachment0 = attachment
	linearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	linearVelocity.MaxAxesForce = knockBackPower or DEFAULT_KNOCKBACK_MAX_FORCE_AXES
	linearVelocity.VectorVelocity = knockbackVector
	linearVelocity.Parent = humanoidRootPart

	local alignOrientation = Instance.new("AlignOrientation")
	alignOrientation.Name = "knockbackOrientation"
	alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
	alignOrientation.RigidityEnabled = true
	attachment.Orientation = Vector3.new(0, 0, 0)
	alignOrientation.CFrame = humanoidRootPart.CFrame.Rotation
	alignOrientation.Attachment0 = attachment
	alignOrientation.Parent = humanoidRootPart
	alignOrientation.MaxTorque = math.huge
	alignOrientation.MaxAngularVelocity = math.huge

	Debris:AddItem(linearVelocity, knockbackDuration)
	Debris:AddItem(alignOrientation, knockbackDuration)

	-- [RESTAURADO]: Comportamiento viejo (frenado suave en seco) por defecto.
	-- Sólamente se salta si "bypassTween" es activado desde el counter de Amy.
	if not bypassTween then
		local tweenInfo = TweenInfo.new(knockbackDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(linearVelocity, tweenInfo, { VectorVelocity = Vector3.new(0, 0, 0) })
		tween:Play()
	end
end

-- Internal

function stun.ApplyStun(
	playerToStun: Player | Model,
	duration: number,
	source: Instance | string | nil,
	knockbackInfo: {vector: Vector3, duration: number, power: Vector3?}?,
	damageKeyOrValue: any
) : (boolean, string?) -- [EXE-IFRAME V2] 2do valor "iframe" = bloqueado por anti-toque

	-- [NUEVO: INTERCEPTAR IMPULSOS RESIDUALES DEL COUNTER]
	local charToStun = nil
	if typeof(playerToStun) == "Instance" and playerToStun:IsA("Player") then
		charToStun = playerToStun.Character
	elseif typeof(playerToStun) == "Instance" and playerToStun:IsA("Model") then
		charToStun = playerToStun
	end

	local sourceChar = nil
	if source and typeof(source) == "Instance" then
		if source:IsA("Player") then
			sourceChar = source.Character
		elseif source:IsA("Model") then
			sourceChar = source
		end
	end

	-- Si tú o el EXE están en la fase de preparación del counter, anulamos el stun/knockback base
	if (charToStun and charToStun:HasTag("SlashCounterReady")) or (sourceChar and sourceChar:HasTag("SlashCounterReady")) then
		return false
	end
	-- [/NUEVO]



	if typeof(playerToStun) == "Instance" and playerToStun:IsA("Model") and playerToStun:HasTag("decoy") then
		local decoyHum = playerToStun:FindFirstChildOfClass("Humanoid")
		if decoyHum and decoyHum.Health > 0 then
			-- [V22 CLON] Daño REAL (el mismo que recibiría el EXE dueño, según
			-- DAMAGE_VALUES) + espejo en su barra real (stunning.MirrorDecoyDamage).
			local damage = math.max(1, math.floor(duration))
			if damageKeyOrValue then
				if type(damageKeyOrValue) == "number" then
					damage = damageKeyOrValue
				elseif type(damageKeyOrValue) == "string" then
					damage = stun.DAMAGE_VALUES[damageKeyOrValue] or damage
				end
			end
			stun.MirrorDecoyDamage(playerToStun, damage)
			playerToStun:SetAttribute("IsStunned", true)
			task.delay(duration, function()
				if playerToStun and playerToStun.Parent then
					playerToStun:SetAttribute("IsStunned", nil)
				end
			end)
			if knockbackInfo and knockbackInfo.vector then
				local decoyRoot = playerToStun:FindFirstChild("HumanoidRootPart")
				if decoyRoot then
					for _, oldVel in ipairs(decoyRoot:GetChildren()) do
						if oldVel.Name == "knockback" then oldVel:Destroy() end
					end
					local kbVel = Instance.new("LinearVelocity")
					kbVel.Name = "knockback"
					kbVel.Attachment0 = decoyRoot:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", decoyRoot)
					kbVel.MaxAxesForce = knockbackInfo.power or Vector3.new(30000, 0, 30000)
					kbVel.VectorVelocity = knockbackInfo.vector
					kbVel.Parent = decoyRoot
					Debris:AddItem(kbVel, knockbackInfo.duration or 0.3)
				end
			end
			-- [AÑADIDO] Partículas físicas en Señuelo (Decoy)
			if damageKeyOrValue and type(damageKeyOrValue) == "string" and not NO_HIT_PARTICLES[damageKeyOrValue] then
				replication.handleReplication(nil, "regularHitParticles", playerToStun)
			end
		end
		return true
	end

	if typeof(playerToStun) ~= "Instance" or not playerToStun:IsA("Player") then return false end
	if not playerToStun.Parent then return false end
	if not (type(duration) == "number" and duration > 0) then return false end

	local character = playerToStun.Character
	if not character then return false end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return false end

	-- [EXE-IFRAME V2] ANTI-TOQUE (corrección de la dueña sobre la V1): en
	-- iframe (de rodillas por el stun vivo, o de pie los 2 s tras
	-- recuperarse) las habilidades NO TOCAN al EXE: ni daño, ni stun, ni
	-- knockback, ni sonidos de impacto; el golpe pasa de largo (solo suena
	-- el "miss" del cue, como en la evasión). Atraviesan y golpean normal:
	-- homing de Shadow, martillo de Prime/Specter (golpe/lanzamiento/giro),
	-- giro de cualquier otra Amy (de rodillas); de pie, cualquier ataque de
	-- Frontier o Specter. Sistema (panel, sin atacante ni clave) y arma
	-- admin ("AdminChaos") siempre pasan. La evasión ya no se gasta en
	-- golpes que ni llegan: esta puerta va ANTES del bloque de daño.
	local iframeAttackKey = type(damageKeyOrValue) == "string" and damageKeyOrValue or nil
	if exeIframeBlocksStun(character, resolveSourceCharacter(source), iframeAttackKey) then
		playExeWhiffCue(character)
		return false, "iframe"
	end

	-- [LÓGICA DEL DAÑO USANDO EL DICCIONARIO]
	if damageKeyOrValue then
		local damageAmount = 0
		if type(damageKeyOrValue) == "number" then
			damageAmount = damageKeyOrValue
		elseif type(damageKeyOrValue) == "string" then
			damageAmount = stun.DAMAGE_VALUES[damageKeyOrValue] or 0
		end

		if damageAmount > 0 then
			-- [TD-TORTURA MENTAL] Arrastrado al subconsciente: el daño va a su
			-- vida sombra (la barra de los de afuera no se mueve hasta el final).
			if tortureState.hasShadow(playerToStun) then
				tortureState.damageShadow(playerToStun, damageAmount)
			else
			local targetDisplayer = displayPlayers:FindFirstChild(playerToStun.Name)
			-- [FIX EVASIÓN V1] Las habilidades con daño ya NO se saltan la
			-- evasión: si el objetivo tiene evasión disponible, esquiva el golpe
			-- completo (daño + stun + knockback), igual que el melee del hitReg
			-- (coste = daño del ataque). Los self-stuns de endlag no pasan por
			-- aquí (no llevan clave de daño) y siguen funcionando igual.
			local evasionMeter = targetDisplayer and targetDisplayer:FindFirstChild("evasionMeter")
			if evasionMeter and evasionMeter.Value > 0 then
				evasionMeter.Value = math.max(0, evasionMeter.Value - damageAmount)
				local dodgeSound = soundEffects.createSound(character, "miss", { soundId = "rbxassetid://4612375233" })
				if dodgeSound then dodgeSound:Play() end
				replication.handleReplication(nil, "evadeAnimation", character)
				return false
			end
			if targetDisplayer then
				local hp = targetDisplayer:FindFirstChild("health")
				if hp then
					-- [FIX EVASIÓN V1] Cadena defensiva completa: escudo -> vida
					-- temporal -> vida (antes restaba la vida directamente).
					local remainingDamage = damageAmount
					local shieldHealth = targetDisplayer:FindFirstChild("shieldHealth")
					if shieldHealth and shieldHealth.Value > 0 then
						local absorbedByShield = math.min(shieldHealth.Value, remainingDamage)
						shieldHealth.Value -= absorbedByShield
						remainingDamage -= absorbedByShield
						if shieldHealth.Value <= 0 then shieldHealth:Destroy() end
					end
					if remainingDamage > 0 then
						local temporalHealth = hp:GetAttribute("temporalHealth") or 0
						if temporalHealth > 0 then
							local absorbedByTemp = math.min(temporalHealth, remainingDamage)
							hp:SetAttribute("temporalHealth", temporalHealth - absorbedByTemp)
							remainingDamage -= absorbedByTemp
						end
					end
					if remainingDamage > 0 then
						hp.Value = math.max(0, hp.Value - remainingDamage)
					end
				end
			end
			end
			-- [AÑADIDO] Partículas físicas en Jugador
			if damageKeyOrValue and type(damageKeyOrValue) == "string" and not NO_HIT_PARTICLES[damageKeyOrValue] then
				replication.handleReplication(nil, "regularHitParticles", character)
			end
		end
	end


	if gamemodeValue.Value == "teamVsTeam" and source then
		if source:HasTag('team1') and character:HasTag('team1') then return
		elseif source:HasTag('team2') and character:HasTag('team2') then return end
	end

	if character:GetAttribute("VulnerableStun") then duration = duration * 1.5 end
	if character:GetAttribute("GrievousWound") then duration = duration * 1.25 end
	if character:HasTag("minion") then duration = duration * 2 end

	local now = tick()
	local newUnStunTime = now + duration
	local currentPlayerData = stunnedPlayers[playerToStun]

	if currentPlayerData then
		if newUnStunTime > currentPlayerData.unStunTime then
			currentPlayerData.unStunTime = newUnStunTime
		end
		applyStunEffectsToCharacter(character, playerToStun)
		if knockbackInfo and knockbackInfo.vector and knockbackInfo.duration and knockbackInfo.duration > 0 then
			applyServerSideKnockback(character, knockbackInfo.vector, knockbackInfo.power, knockbackInfo.duration)
		end
		return true
	end

	stunnedPlayers[playerToStun] = { unStunTime = newUnStunTime, source = source }

	-- [EXE-IFRAME V1] El EXE cae de rodillas: mientras el stun siga vivo, casi
	-- ningún aturdimiento nuevo lo va a re-stunear (ver exeIframeBlocksStun).
	if isExeWithIframe(character) then
		character:SetAttribute(EXE_IFRAME_STATE_ATTRIBUTE, "kneeling")
	end
	applyStunEffectsToCharacter(character, playerToStun)

	if source and typeof(source) == "Instance" then
		local playerToStunHRP = character:FindFirstChild("HumanoidRootPart")
		if playerToStunHRP then
			local sourceCharacter: Model? = nil
			if source:IsA("Player") then sourceCharacter = source.Character
			elseif source:IsA("Model") and source:FindFirstChildOfClass("Humanoid") then sourceCharacter = source end

			if sourceCharacter and sourceCharacter ~= character then 
				local sourceHRP = sourceCharacter:FindFirstChild("HumanoidRootPart")
				if sourceHRP and (playerToStunHRP.Position - sourceHRP.Position).Magnitude <= 35 then
					local lookAtCFrame = CFrame.lookAt(playerToStunHRP.Position, sourceHRP.Position)
					local _, yRotation, _ = lookAtCFrame:ToEulerAnglesYXZ()
					character:PivotTo(CFrame.new(playerToStunHRP.Position) * CFrame.Angles(0, yRotation, 0))
				-- [AC-V1] Gracia para el guardián de movimiento (reposicionamiento del sistema de stuns).
				do local g = character; if g then g:AddTag("acTpGrace"); task.delay(2.5, function() if g and g.Parent then g:RemoveTag("acTpGrace") end end) end end
				end
			end
		end
	end

	if knockbackInfo and knockbackInfo.vector and knockbackInfo.duration and knockbackInfo.duration > 0 then
		applyServerSideKnockback(character, knockbackInfo.vector, knockbackInfo.power, knockbackInfo.duration, knockbackInfo.bypassTween)
	end

	local stunnedCharacter = playerToStun.Character
	if stunnedCharacter and CollectionService:HasTag(stunnedCharacter, "exe") then
		if not knockbackInfo then pcall(function() soundEffects.playSound(playerToStun, 'stunned') end) end

		local stunnerPlayer: any? = nil
		local stunnerCharacter: Model? = nil
		if source then
			if typeof(source) == "Instance" then
				if source:IsA("Player") then
					stunnerPlayer = source
					stunnerCharacter = stunnerPlayer.Character
				elseif source:IsA("Model") then 
					local playerFromModel = Players:GetPlayerFromCharacter(source)
					if playerFromModel then
						stunnerCharacter = source
						stunnerPlayer = playerFromModel
					end
				end
			end
		end

		if stunnerPlayer and stunnerCharacter then
			local nearby = {}
			local stunnedHRP = stunnedCharacter:FindFirstChild("HumanoidRootPart")
			if stunnedHRP then
				for _, otherPlayer in ipairs(Players:GetPlayers()) do
					if otherPlayer ~= playerToStun and otherPlayer.Character and CollectionService:HasTag(otherPlayer.Character, "alive") and CollectionService:HasTag(otherPlayer.Character, "in-game") then
						local otherHRP = otherPlayer.Character:FindFirstChild("HumanoidRootPart")
						if otherHRP and (stunnedHRP.Position - otherHRP.Position).Magnitude <= PROXIMITY_RADIUS_FOR_SAVE_EVENT then
							table.insert(nearby, otherPlayer)
						end
					end
				end
			end

			local isStunnerQualified = false
			if stunnerCharacter and CollectionService:HasTag(stunnerCharacter, "alive") and CollectionService:HasTag(stunnerCharacter, "in-game") then
				isStunnerQualified = true
			end

			if isStunnerQualified then
				local count = 0
				for _, nearbyPlayer in ipairs(nearby) do
					if nearbyPlayer ~= stunnerPlayer then
						replication.handleReplication(nearbyPlayer, "savedBy", stunnerCharacter)
						count += 1
					end
				end
				if count > 0 then replication.handleReplication(stunnerPlayer, "savedSomeone", nil) end
			end
		end
	end

	task.spawn(function()
		while true do
			local data = stunnedPlayers[playerToStun]
			if not data then break end 
			if (data.unStunTime - tick()) <= 0 then
				local charStillExists = playerToStun.Character
				if charStillExists then
					local hum = charStillExists:FindFirstChildOfClass("Humanoid")
					if hum then removeStunEffectsFromCharacter(charStillExists, playerToStun) end
					-- [EXE-IFRAME V1] Se recuperó: arranca su ventana de gracia de pie.
					beginExeStandingIframe(charStillExists)
				end
				stunnedPlayers[playerToStun] = nil
				break
			end
			if playerToStun.Character then
				local hum = playerToStun.Character:FindFirstChildOfClass("Humanoid")
				if hum and (hum.WalkSpeed > 0 or hum.AutoRotate == true) then
					applyStunEffectsToCharacter(playerToStun.Character, playerToStun)
				end
			end
			task.wait(0.1)
		end
	end)
	return true
end

-- APPLY DAMAGE: Hace daño conectando con la tabla pero sin stunear
function stun.ApplyDamage(
	targetEntity: Player | Model,
	damageKeyOrValue: any,
	knockbackInfo: {vector: Vector3, duration: number, power: Vector3?}?
) : (boolean, string?) -- [EXE-IFRAME V2] 2do valor "iframe" = bloqueado por anti-toque

	-- 1. Calcular la cantidad de daño
	local damageAmount = 0
	if type(damageKeyOrValue) == "number" then
		damageAmount = damageKeyOrValue
	elseif type(damageKeyOrValue) == "string" then
		damageAmount = stun.DAMAGE_VALUES[damageKeyOrValue] or 0
	end

	-- 2. Si el objetivo es un señuelo (decoy)
	if typeof(targetEntity) == "Instance" and targetEntity:IsA("Model") and targetEntity:HasTag("decoy") then
		local decoyHum = targetEntity:FindFirstChildOfClass("Humanoid")
		if decoyHum and decoyHum.Health > 0 then
			stun.MirrorDecoyDamage(targetEntity, damageAmount)

			-- Aplicar Knockback físico al señuelo si es necesario
			if knockbackInfo and knockbackInfo.vector then
				local decoyRoot = targetEntity:FindFirstChild("HumanoidRootPart")
				if decoyRoot then
					for _, oldVel in ipairs(decoyRoot:GetChildren()) do
						if oldVel.Name == "knockback" then oldVel:Destroy() end
					end
					local kbVel = Instance.new("LinearVelocity")
					kbVel.Name = "knockback"
					kbVel.Attachment0 = decoyRoot:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", decoyRoot)
					kbVel.MaxAxesForce = knockbackInfo.power or Vector3.new(30000, 0, 30000)
					kbVel.VectorVelocity = knockbackInfo.vector
					kbVel.Parent = decoyRoot
					Debris:AddItem(kbVel, knockbackInfo.duration or 0.3)
				end
			end

			-- [AÑADIDO] Partículas de daño en Señuelo
			if type(damageKeyOrValue) == "string" and not NO_HIT_PARTICLES[damageKeyOrValue] then
				replication.handleReplication(nil, "regularHitParticles", targetEntity)
			end
		end
		return true
	end

	-- 3. Si el objetivo es un Jugador (Exe o Superviviente)
	if typeof(targetEntity) ~= "Instance" or not targetEntity:IsA("Player") then return false end
	local character = targetEntity.Character
	if not character then return false end

	-- [EXE-IFRAME V2] ANTI-TOQUE también en el daño puro (torretas, zapper,
	-- embestida de Metal): mientras el EXE esté en iframe, el daño puro
	-- pasa de largo, igual que en ApplyStun. Ninguna fuente actual de
	-- daño puro está en la lista de excepciones, así que en la práctica
	-- todo resbala durante la ventana; sourceChar queda listo para cuando
	-- alguna fuente de daño puro necesite excepción propia.
	-- Clave interna para daño sin clave string (números crudos): NUNCA nil,
	-- para que la excepción de sistema (panel) no aplique al daño puro.
	local exePureKey = type(damageKeyOrValue) == "string" and damageKeyOrValue or "__PureDamage__"
	if exeIframeBlocksStun(character, resolveSourceCharacter(sourceChar), exePureKey) then
		playExeWhiffCue(character)
		return false, "iframe"
	end

	-- Aplicar el daño real restando vida de su display
	if damageAmount > 0 then
		-- [TD-TORTURA MENTAL] Arrastrado al subconsciente: el daño va a su
		-- vida sombra (la barra de los de afuera no se mueve hasta el final).
		if tortureState.hasShadow(targetEntity) then
			tortureState.damageShadow(targetEntity, damageAmount)
		else
		local targetDisplayer = displayPlayers:FindFirstChild(targetEntity.Name)
		-- [FIX EVASIÓN V1] Daño puro de habilidades (sin stun): misma regla
		-- que ApplyStun: con evasión disponible el golpe se esquiva completo
		-- (coste = daño) y el resto respeta escudo -> vida temporal -> vida.
		local evasionMeter = targetDisplayer and targetDisplayer:FindFirstChild("evasionMeter")
		if evasionMeter and evasionMeter.Value > 0 then
			evasionMeter.Value = math.max(0, evasionMeter.Value - damageAmount)
			local dodgeSound = soundEffects.createSound(character, "miss", { soundId = "rbxassetid://4612375233" })
			if dodgeSound then dodgeSound:Play() end
			replication.handleReplication(nil, "evadeAnimation", character)
			return false
		end
		if targetDisplayer then
			local hp = targetDisplayer:FindFirstChild("health")
			if hp then
				-- [FIX EVASIÓN V1] Cadena defensiva completa: escudo -> vida
				-- temporal -> vida (antes restaba la vida directamente).
				local remainingDamage = damageAmount
				local shieldHealth = targetDisplayer:FindFirstChild("shieldHealth")
				if shieldHealth and shieldHealth.Value > 0 then
					local absorbedByShield = math.min(shieldHealth.Value, remainingDamage)
					shieldHealth.Value -= absorbedByShield
					remainingDamage -= absorbedByShield
					if shieldHealth.Value <= 0 then shieldHealth:Destroy() end
				end
				if remainingDamage > 0 then
					local temporalHealth = hp:GetAttribute("temporalHealth") or 0
					if temporalHealth > 0 then
						local absorbedByTemp = math.min(temporalHealth, remainingDamage)
						hp:SetAttribute("temporalHealth", temporalHealth - absorbedByTemp)
						remainingDamage -= absorbedByTemp
					end
				end
				if remainingDamage > 0 then
					hp.Value = math.max(0, hp.Value - remainingDamage)
				end
			end
		end
		end


		-- [AÑADIDO] Partículas de daño puro en Jugador
		if type(damageKeyOrValue) == "string" and not NO_HIT_PARTICLES[damageKeyOrValue] then
			replication.handleReplication(nil, "regularHitParticles", character)
		end
	end

	-- 4. Aplicar el Knockback sin aplicar Stun
	if knockbackInfo and knockbackInfo.vector and knockbackInfo.duration and knockbackInfo.duration > 0 then
		applyServerSideKnockback(character, knockbackInfo.vector, knockbackInfo.power, knockbackInfo.duration)
	end

	return true
end

function stun.IsStunned(playerToCheck: Player): boolean
	if not playerToCheck or not playerToCheck.Parent then 
		return false
	end

	local currentPlayerData = stunnedPlayers[playerToCheck]
	if currentPlayerData and currentPlayerData.unStunTime > tick() then
		return true
	end

	if playerToCheck:GetAttribute(STUN_ATTRIBUTE) == true then
		return true
	end

	local character: any = playerToCheck.Character
	if character and character:HasTag(STUN_TAG) then
		return true
	end

	if character and character:FindFirstChild("stunned") and character.stunned.Value == true then
		return true
	end

	return false
end


function stun.forceRemoveStun(playerToUnstun: Player): ()
	if not playerToUnstun or not playerToUnstun.Parent then
		return
	end

	local currentPlayerData = stunnedPlayers[playerToUnstun]
	local characterIsPresent: any = playerToUnstun.Character

	if characterIsPresent then
		local hum = characterIsPresent:FindFirstChildOfClass("Humanoid")
		if hum then
			removeStunEffectsFromCharacter(characterIsPresent, playerToUnstun)
		end
		-- [EXE-IFRAME V1] Unstun manual (panel/admin) también da la ventana de
		-- gracia de pie; si murió (Died pasa por aquí) la vida 0 la anula sola.
		beginExeStandingIframe(characterIsPresent)

		local hrp = characterIsPresent:FindFirstChild("HumanoidRootPart")
		if hrp then
			local existingKnockback = hrp:FindFirstChild("knockback") 
			if existingKnockback then
				existingKnockback:Destroy()
			end

			local existingOrientation = hrp:FindFirstChild("knockbackOrientation")
			if existingOrientation then
				existingOrientation:Destroy()
			end
		end
	end

	if currentPlayerData then
		currentPlayerData.unStunTime = 0 
	end

	stunnedPlayers[playerToUnstun] = nil
	playerToUnstun:SetAttribute(STUN_ATTRIBUTE, false)
end

-- External
Players.PlayerRemoving:Connect(function(player: Player): ()
	if stunnedPlayers[player] then
		stunnedPlayers[player] = nil
	end

	if player:GetAttribute(STUN_ATTRIBUTE) == true then
		player:SetAttribute(STUN_ATTRIBUTE, nil)
	end
end)


Players.PlayerAdded:Connect(function(player: Player): ()
	if player:GetAttribute(STUN_ATTRIBUTE) == true then
		player:SetAttribute(STUN_ATTRIBUTE, false) 
	end

	player.CharacterAdded:Connect(function(character: Model): ()
		if player:GetAttribute(STUN_ATTRIBUTE) == true then
			player:SetAttribute(STUN_ATTRIBUTE, false) 
		end

		if character:HasTag(STUN_TAG) then
			character:RemoveTag(STUN_TAG)
		end

		local stunValue = character:FindFirstChild("stunned")
		if stunValue then
			stunValue:Destroy()
		end

		if stunnedPlayers[player] then
			stunnedPlayers[player] = nil
		end

		local humanoid: any? = character:WaitForChild("Humanoid", 10) 
		if humanoid then
			humanoid.Died:Connect(function(): ()
				stun.forceRemoveStun(player)
			end)
		end
	end)
end)









-- [NUEVO] Sistema de Ragdoll Rígido (Knockdown con animación activa)
function stun.Ragdoll(targetEntity: Player | Model, duration: number)
	local character = typeof(targetEntity) == "Instance" and targetEntity:IsA("Player") and targetEntity.Character or targetEntity
	if not character or not character:IsA("Model") then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not hrp then return end
	-- [EXE-IFRAME V1] El ragdoll en la práctica es un derribo (viene pegado a
	-- los stuns de contraataque): si el EXE está en iframe, tampoco se lo lleva.
	if isExeWithIframe(character) and character:GetAttribute(EXE_IFRAME_STATE_ATTRIBUTE) then
		return
	end
	if character:HasTag("ragdolled") then return end
	character:AddTag("ragdolled")
	humanoid.PlatformStand = true
	humanoid.AutoRotate = false
	for _, child in ipairs(hrp:GetChildren()) do
		if child:IsA("AlignOrientation") or child:IsA("BodyGyro") then
			child:Destroy()
		end
	end
	hrp.AssemblyAngularVelocity = Vector3.new(math.random(-15, 15), 0, math.random(-15, 15))

	task.delay(duration, function()
		if character and character.Parent then
			character:RemoveTag("ragdolled")
			if humanoid then
				humanoid.PlatformStand = false
				humanoid.AutoRotate = true
				humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
			if hrp then
				hrp.AssemblyAngularVelocity = Vector3.zero

				-- ¡SOLUCIÓN ANTI-RUBBERBANDING!
				-- Enderezar la rotación del personaje mediante físicas sin sobrescribir su posición XYZ espacial.
				local _, yRot, _ = hrp.CFrame:ToEulerAnglesYXZ()
				local att = Instance.new("Attachment")
				att.Name = "UnragdollAtt"
				att.Parent = hrp

				local ao = Instance.new("AlignOrientation")
				ao.Name = "UnragdollAO"
				ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
				ao.Attachment0 = att
				ao.CFrame = CFrame.Angles(0, yRot, 0) -- Rotación plana recta
				ao.RigidityEnabled = true
				ao.Parent = hrp

				Debris:AddItem(att, 0.25)
				Debris:AddItem(ao, 0.25)
			end
		end
	end)
end




return stun