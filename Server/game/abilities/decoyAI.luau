-- [CLON V30.1] ================================================================
-- CEREBRO DEL CLON DE SONIC.EXE — PEDIDOS TEXTUALES DE LA DUEÑA:
--   1. "Quítale la posibilidad de saltar en lo absoluto": CERO saltos.
--      JumpPower=0 + estado Jumping desactivado + rutas sin salto + ni un
--      tryJump. Se acabó el "salta como un idiota". (Los trampolines y las
--      escaleras NO son saltos suyos: se quedan.)
--   2. "El truco de dios lo usará cuando pase más de 4s sin objetivo o sin
--      poder alcanzarlo (sin reproches). Esa habilidad ya no tendrá CD":
--      sin cooldown y sin límite de usos. Dispara a los 4s de no acercarse
--      de verdad a ninguna presa (o de atasco) y aparece DETRÁS de una
--      presa al azar, igual que el teleport real del EXE (others.teleport).
--      Al llegar, el spindash queda listo (el teleport real también fuerza
--      el fin de su cooldown). En patrulla también rescata a los 4s.
--   3. "No usa el spindash, no hace nada... que respete cómo se usan
--      realmente las habilidades": spindash calcado del EXE real: carga
--      de 1.5s con machacones (+12 cada 0.2s desde 20, tope 130), embestida
--      de hasta 4s con decaimiento x0.97 cada 0.2s, rebote de -90 contra
--      paredes con su sonido de colisión, daño 5 por golpe (re-golpe a los
--      0.6s) y CD de 21s (cooldownNames[9] del exe real) contado DESDE EL
--      FIN de la embestida. El melee pasa al CD real del exe (0.7s).
--   4. "El clon no puede moverse en modo libre albedrío... debería poder
--      usar el pathfinding": PATH SERVICE ESPECIAL hecho para ESTE juego
--      (bloque completo abajo): rutas PARCIALES aceptadas (antes un NoPath
--      lo dejaba dando pasitos para siempre), meta anclada a suelo real,
--      suavizado de waypoints con línea de visión + piso continuo, re-ruta
--      cuando la presa se mueve, trampolines marcados para que las rutas
--      los RODEEN (coste 60) salvo búsqueda deliberada, puntos de patrulla
--      validados con doble sonda y rescate del truco de dios si no avanza.
--
-- SE CONSERVA (probado en QA): sentidos+memoria+rutas aprendidas (V23),
-- emboscada con invisibilidad real (V23), escaleras/truss con motor de
-- ascenso propio (V28), CC total congelado (V25), sangre prestada 35% +
-- espejo 1:1 (V24, vive en stunning), bloqueo con contraataque (V22),
-- retirada tras golpe grande, esquiva con memoria de windups, omnisciencia
-- (V27), invisibilidad de viaje (V27), muerte ligera sin lag (V22).
--
-- CONTRATO EXTERNO INTACTO: tags "decoy"/"exe"/"<dueño>'s decoy", atributos
-- OwnerUserId/DecoyPoolMax/IsStunned/LastHitAt/LastHitDamage, cooldown
-- "sonicExeDecoyCooldown" 25s, BreakJointsOnDeath=false. others.luau NO
-- se toca (DecoyAI.run le baja el JumpPower a 0 él solo al arrancar).
--
-- [V30] PEDIDOS NUEVOS DE LA DUEÑA:
--   5. "El spindash ahora será un impulso": CARGA de 2s girando en el
--      sitio y embestida RECTA de exactamente 2s a velocidad constante
--      (el decaimiento se eliminó: no es un movimiento que se controle,
--      es técnicamente un impulso hacia adelante). Daño 5, re-golpe
--      0.6s, rebote de pared -90 y CD 21s desde el fin, como siempre.
--   6. "Que aumente más su rango de visión (el más cercano puede
--      perseguirlo)": SIGHT_RANGE 130 -> 300. El truco de dios aparece
--      sobre la presa MÁS CERCANA (la que está cazando) con búsqueda de
--      aterrizaje multi-punto (detrás, más atrás, costados o su propio
--      punto) para que aparezca CORRECTAMENTE en el jugador. Y ya no
--      espera a des-cloaquearse: a los 4s sin alcanzarla dispara aunque
--      esté invisible de viaje.
--   7. "Que el clon sea controlado por el servidor, no por el cliente
--      (se ve lagoso)": SetNetworkOwner(nil) reclamado al arrancar, al
--      soltar CADA anclaje (subir escaleras ancla la raíz y eso RESETEA
--      la propiedad de red a Auto: el cliente más cercano se quedaba la
--      física del clon) y cada 5s de vida. Nunca más en manos de cliente.
--
-- [V30.1] FIX TECHO (bug de la dueña): "cuando usa el truco de dios
--      aparece en el techo del mapa, p. ej. con el jugador en una parte
--      alta". Causa: TODAS las sondas de suelo nacían por ENCIMA del
--      punto de referencia (+60/+30/+12); con la presa en una zona alta
--      el origen quedaba fuera del habitáculo (encima de la losa/techo
--      que la cubre) y el primer impacto era la cara SUPERIOR de esa
--      losa — normal hacia arriba = la tomaba por suelo — y el clon
--      aterrizaba EN el techo o caminaba hacia metas imposibles. Cure:
--      la banda de sonda se valida con la vertical DESPEJADA (losa en
--      medio = techo = rechazado) y de respaldo la sonda RASANTE
--      (+1.5), que nace a la altura del pecho y no puede salir del
--      habitáculo de la presa. Aplicado a findLandingAt (truco de dios y
--      red de emergencia), standableNear (metas de ruta/patrulla/rescate),
--      caza aérea (esperar DEBAJO del punto de caída) y meta de acecho.
--
-- [V30.2] SIN PARPADEO (pedido de la dueña): «cuando el clon haga el
--      truco de dios ya no parpadeará la pantalla, lo hace constantemente
--      y puede ser molesto tanto parpadeo». El efecto de pantalla viajaba
--      con el MISMO nombre que el ritual del EXE real; ahora el del clon
--      usa "godsTrickeryEffectClon" (el cliente lo ignora en silencio) y
--      el EXE real conserva su flash intacto (others.luau sin cambios).
-- ==============================================================================

local DecoyAI = {}

-- Services
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SoundService = game:GetService("SoundService")
local PathfindingService = game:GetService("PathfindingService")

-- References
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local modulesFolder = ServerScriptService:FindFirstChild("modules")

-- Modules
local guiModule = require(serverGameFolder:FindFirstChild("gui"))
local stunning = require(serverGameFolder:FindFirstChild("stunning")) -- [FIX 4] nombre real: los ApplyStun del clon por fin funcionan
local replication = require(serverGameFolder:FindFirstChild("replication"))
local soundEffects = require(serverGameFolder:FindFirstChild("soundEffects"))
local cooldowns = require(modulesFolder.cooldowns)

-- ============================================================
-- CONFIG (constantes ajustables)
-- ============================================================
local TICK = 0.1              -- frecuencia del cerebro (10 Hz)
local MAX_LIFETIME = 45       -- segundos de vida del clon
local WALK_SPEED = 45         -- velocidad del EXE real

-- Sentidos + memoria (V23)
local SIGHT_RANGE = 300       -- [V30] "aumenta más su rango de visión" (era 130): el más cercano SIEMPRE cuenta
local HEAR_RANGE = 45         -- oye correr cerca
local CLOSE_SENSE = 14        -- presencia cercana sin verlo
local MEMORY_TIME = 14        -- recuerda la última pos vista (s)
local HEAT_CELL = 12          -- tamaño de celda del mapa de rutas

-- Combate
local MELEE_RANGE = 14
local MELEE_CD = 0.7          -- [V29] CD real del ataque del exe (cooldownNames[5]); antes 1.0
local SPINDASH_CD = 21        -- CD real del exe (cooldownNames[9]). Se aplica AL TERMINAR la embestida
local SPINDASH_MIN = 12       -- rango franco para que SÍ spindee
local SPINDASH_MAX = 70
local SPINDASH_WINDUP = 2.0   -- [V30] "y cargará por 2 seg": carga fija de 2s girando en el sitio
local SPINDASH_BASE_SPEED = 20    -- la carga real arranca a 20
local SPINDASH_CHARGE_STEP = 12   -- +12 por "machacón" de espacio, como el real
local SPINDASH_CHARGE_EVERY = 0.2 -- ritmo de los machacones (10 en los 2s de carga)
local SPINDASH_MAX_SPEED = 130    -- tope real de la carga (2s de machacones = 140 -> 130)
local SPINDASH_DASH_TIME = 2      -- [V30] "hacia adelante por 2 seg": la embestida es un IMPULSO RECTO de 2s exactos
local SPINDASH_DAMAGE = 5         -- daño real del spindash del exe
local SPINDASH_REHIT = 0.6        -- ventana real de re-golpe
local SPINDASH_WALL_KB = 90       -- rebote real contra pared (-90)
-- [V30] SPINDASH_DECAY eliminado por orden de la dueña: "no es un movimiento
-- que controle, es técnicamente un impulso hacia adelante por 2 seg" ->
-- velocidad CONSTANTE durante los 2s, sin decaimiento ni ajuste de rumbo.
local DODGE_CD = 2.5
local RETREAT_CD = 4.5
local RETREAT_THRESHOLD = 14  -- golpe grande (V24: umbral 1:1)
local STUN_ON_HIT_PERCENT = 15 -- 15% de aturdir a quien golpee (dueña)

-- [V29] PROHIBIDO SALTAR (orden de la dueña: "quítale la posibilidad de
-- saltar en lo absoluto"). Ni un salto propio: cero tryJump, cero saltos
-- de atasco, cero saltos de waypoint, JumpPower 0 y estado Jumping OFF.
-- Lo vertical es cosa de escaleras (motor V28), trampolines (rebote) o
-- el truco de dios. Las constantes de salto del V28 se eliminaron.

-- Truco de dios [V29]: SIN cooldown y SIN límite de usos ("sin reproches")
local GOD_TRICK_DELAY = 4     -- s sin poder alcanzar la presa (o atasco) -> dispara
local ENGAGE_RANGE = 26       -- "alcanzada" = haber llegado a esta distancia de una presa
local STALL_WINDOW = 1.2      -- ventana de muestreo del progreso de caza
local STALL_MIN_PROGRESS = 3  -- studs que debe cerrar en la ventana para contar progreso

-- Movimiento
local LANDING_GRACE = 1.0     -- tras aterrizar: sin atascos (caídas de trampolín)
local AIR_HOLD_DY = 12        -- el target vuela si está esto por encima
local SPRING_SEEK_RADIUS = 30 -- trampolín a esta distancia para seguirlo

-- [V28] Escaleras: el clon las TOMA como el exe. En el servidor son
-- CanCollide=false (el cliente del exe las solidifica solo en su pantalla),
-- así que sube por CFrame propio, pegado a la escalera, a ritmo de cazador.
local LADDER_CLIMB_SPEED = 15  -- studs/s de subida
local LADDER_REACH = 5.5       -- a esta distancia de la base se agarra
local LADDER_COMMIT_RANGE = 85 -- hasta dónde acepta una escalera al elegirla
local LADDER_TRIGGER_DY = 5    -- la presa esto por arriba -> pensar en escalera
local LADDER_STALL = 1.2       -- s sin ganar altura antes de comprometerla
local LADDER_REST = 4          -- tras subirla, espera antes de repetir la misma

-- Habilidades del EXE
local MAX_INVIS_CD = 16
local INVIS_DURATION = 8      -- la de viaje necesita más aire
local INVIS_SPEED = 78        -- turbo de la invisibilidad de viaje
local INVIS_TRAVEL_DIST = 65  -- más lejos que esto -> viajar invisible
local INVIS_TRAVEL_REVEAL = 26 -- revelarse al acercarse a la presa
-- [V29] MAX_TELEPORT_CD / MAX_TELEPORT_USES ELIMINADOS: el truco de dios
-- ya no tiene cooldown ni tope de usos (pedido de la dueña).

-- [V29] PATH SERVICE ESPECIAL: costes a medida del juego.
-- Spring = 60: las rutas NORMALES rodean los trampolines (que no lo lancen
-- en mitad de un camino), pero si NO hay alternativa la ruta los cruza
-- (60 es caro, no infinito). Water=20 y Danger=infinito, como el EXE.
local NAV_SPRING_COST = 60

-- Libre albedrío: sin presas vivas -> patrullar el mapa entero
local ROAM_MIN = 60           -- radio mínimo del punto de patrulla
local ROAM_MAX = 140          -- radio máximo del punto de patrulla
local ROAM_STALL_WINDOW = 1.5 -- [V29] ventana de muestreo del avance en patrulla

-- Memoria de windups: los esquiva como un veterano (V22)
local WINDUP_THREATS = {
	hammerSpinning = 13, rolling = 13, spinning = 13, thiefSpinning = 14,
	slashing = 12, pushing = 15, spindash = 20, thiefHoming = 18, gliding = 8,
}

-- ============================================================
-- HELPERS COMPARTIDOS
-- ============================================================
local R6_STANDARD_PART_NAMES = {
	["Head"] = true,
	["Torso"] = true,
	["Left Arm"] = true,
	["Right Arm"] = true,
	["Left Leg"] = true,
	["Right Leg"] = true,
	["HumanoidRootPart"] = true,
	["iris1"] = true,
	["iris2"] = true,
	["pupil1"] = true,
	["pupil2"] = true,
}

-- Copia de la del others.luau (fade del EXE real, respetando hitboxes y sangre)
local function setCharacterPartsTransparency(character: Model, transparencyValue: number, originalTransparencyCondition: number?)
	if not character then
		return
	end
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("UnionOperation") or descendant:IsA("MeshPart") then
			local name = descendant.Name
			local parentName = descendant.Parent and descendant.Parent.Name
			local isStandardR6Part = R6_STANDARD_PART_NAMES[name] == true

			if name == "collision" or
				name == "main" or
				name == "hitbox" or
				name == "grabPart" or
				name == "spindashHitbox" or
				name == "spindash" or
				parentName == "spindashChargeFrames" then
				continue
			end

			if isStandardR6Part then
				descendant.Transparency = 1
			else
				local isMatch = false
				if originalTransparencyCondition == nil then
					isMatch = true
				elseif originalTransparencyCondition >= 0.9 and descendant.Transparency >= 0.9 then
					isMatch = true
				elseif descendant.Transparency == originalTransparencyCondition then
					isMatch = true
				end
				if isMatch then
					descendant.Transparency = transparencyValue
				end
			end

		elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
			local lowName = string.lower(descendant.Name)
			if string.find(lowName, "blood") or string.find(lowName, "wound") then
				if transparencyValue >= 0.5 then
					descendant.Transparency = 1
				else
					descendant.Transparency = 0
				end
			end
		end
	end
end

-- [V21] resolvedor real de GetFullName (para el compromiso con el truss)
local function findByFullName(root: Instance, fullName: string): Instance?
	local segs = string.split(fullName, ".")
	local cur = root
	for _, seg in ipairs(segs) do
		if not cur then return nil end
		if cur == root and seg == root.Name then continue end
		cur = cur:FindFirstChild(seg)
		if not cur then return nil end
	end
	return cur
end

-- [V23] mapa de calor (rutas aprendidas de los supervivientes)
local function recordHeat(routeHeat: {[string]: any}, p: Vector3)
	local ix = math.floor(p.X / HEAT_CELL + 0.5)
	local iz = math.floor(p.Z / HEAT_CELL + 0.5)
	local key = ix .. "_" .. iz
	local cell = routeHeat[key]
	if not cell then
		cell = {x = p.X, y = p.Y, z = p.Z, score = 0}
		routeHeat[key] = cell
	end
	cell.x = (cell.x * 0.7) + (p.X * 0.3)
	cell.y = (cell.y * 0.7) + (p.Y * 0.3)
	cell.z = (cell.z * 0.7) + (p.Z * 0.3)
	cell.score = math.min(9, cell.score + 1)
end

local function decayHeat(routeHeat: {[string]: any})
	for key, cell in pairs(routeHeat) do
		cell.score *= 0.985
		if cell.score < 0.05 then
			routeHeat[key] = nil
		end
	end
end

local function pickHotCell(routeHeat: {[string]: any}, fromPos: Vector3)
	local best, bestScore = nil, 0
	for _, cell in pairs(routeHeat) do
		local d = (Vector3.new(cell.x, 0, cell.z) - Vector3.new(fromPos.X, 0, fromPos.Z)).Magnitude
		if d > 10 and d < 110 then
			local s = cell.score - (d / 25)
			if s > bestScore then
				bestScore = s
				best = cell
			end
		end
	end
	return best
end

-- ============================================================
-- DecoyAI.run(decoyClone, ownerPlayer, ownerHealthRef)
-- Instala el cerebro completo en el clon recién creado por others.decoy.
-- El "cuerpo" (tags, pool V24, WalkSpeed, states) ya viene configurado.
-- ============================================================
function DecoyAI.run(decoyClone: Model, ownerPlayer: Player, ownerHealthRef: NumberValue?)
	local decoyHum = decoyClone:FindFirstChildOfClass("Humanoid")
	local decoyRoot = decoyClone:FindFirstChild("HumanoidRootPart")
	if not decoyHum or not decoyRoot or not decoyRoot:IsA("BasePart") then
		return
	end

	-- ---------- [V29] PROHIBIDO SALTAR (orden de la dueña) ----------
	-- others.decoy le puso JumpPower 60 al crearlo: aquí se lo quitamos
	-- TODO. Doble seguro: JumpPower 0 + estado Jumping desactivado. Los
	-- trampolines lo lanzan igual (eso es Freefall por impulso, no salto).
	decoyHum.UseJumpPower = true
	decoyHum.JumpPower = 0
	decoyHum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)

	-- ---------- [V30] PROPIEDAD DE RED: EL SERVIDOR MANDA ----------
	-- others.decoy pone SetNetworkOwner(nil) al nacer, pero ANCLAR una
	-- parte (las escaleras del V28 anclan la raíz para treparla) RESETEA
	-- la propiedad a Auto: sin que se note, el cliente más cercano (¡el
	-- propio exe o su presa!) se quedaba con la física del clon y el resto
	-- de la sala lo veía LAGOSO. El servidor la reclama al arrancar, al
	-- soltar cada anclaje y cada 5s de vida: jamás en manos de un cliente.
	local function claimServerPhysics()
		if not decoyClone or not decoyClone.Parent or decoyHum.Health <= 0 then return end
		for _, part in ipairs(decoyClone:GetDescendants()) do
			if part:IsA("BasePart") then
				local canSet = part:CanSetNetworkOwnership()
				if canSet then
					part:SetNetworkOwner(nil)
				end
			end
		end
	end
	task.defer(claimServerPhysics)

	-- ---------- Animaciones (mismas del EXE) ----------
	local animator = decoyHum:FindFirstChildOfClass("Animator") or Instance.new("Animator", decoyHum)

	local idleAnim = Instance.new("Animation"); idleAnim.AnimationId = "rbxassetid://85980732166306"
	local runAnim = Instance.new("Animation"); runAnim.AnimationId = "rbxassetid://81711487756050"
	local jumpAnim = Instance.new("Animation"); jumpAnim.AnimationId = "rbxassetid://97746915978877"
	local fallAnim = Instance.new("Animation"); fallAnim.AnimationId = "rbxassetid://122287469023726"
	local atkAnim = Instance.new("Animation"); atkAnim.AnimationId = "rbxassetid://90539283267631"
	local stunAnim = Instance.new("Animation"); stunAnim.AnimationId = "rbxassetid://80350488309660"
	local spindashAnim = Instance.new("Animation"); spindashAnim.AnimationId = "rbxassetid://79108798189399"

	local idleTrack = animator:LoadAnimation(idleAnim); idleTrack.Priority = Enum.AnimationPriority.Idle
	local runTrack = animator:LoadAnimation(runAnim); runTrack.Priority = Enum.AnimationPriority.Movement
	local jumpTrack = animator:LoadAnimation(jumpAnim); jumpTrack.Priority = Enum.AnimationPriority.Action
	local fallTrack = animator:LoadAnimation(fallAnim); fallTrack.Priority = Enum.AnimationPriority.Action
	local atkTrack = animator:LoadAnimation(atkAnim); atkTrack.Priority = Enum.AnimationPriority.Action3
	local stunTrack = animator:LoadAnimation(stunAnim); stunTrack.Priority = Enum.AnimationPriority.Action4
	local spindashTrack = animator:LoadAnimation(spindashAnim); spindashTrack.Priority = Enum.AnimationPriority.Action3

	-- ---------- Detección unificada de CC (V25, probado) ----------
	local function isCCedNow()
		return decoyClone:GetAttribute("IsStunned") == true
			or decoyHum.PlatformStand
			or decoyClone:HasTag("stunned")
			or decoyClone:HasTag("ragdolled")
			or decoyRoot:FindFirstChild("knockback") ~= nil
	end

	-- Mata el impulso PROPIO (no el knockback del golpe recibido)
	local function killSelfMomentum()
		for _, v in ipairs(decoyRoot:GetChildren()) do
			if v.Name == "nextbotDodge" or v.Name == "nextbotSpindash"
				or v.Name == "nextbotLunge" or v.Name == "clonRetreat" then
				v:Destroy()
			end
		end
	end

	-- ---------- ¿Está en el aire? (caídas de trampolín/salto ajeno) ----------
	-- [V29] el propio ya no salta jamás; en el aire no se toca NADA (V26):
	-- la gravedad lo baja y al pisar hay gracia de aterrizaje.
	local function isAirborneNow()
		local st = decoyHum:GetState()
		if st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping then
			return true
		end
		if st == Enum.HumanoidStateType.Climbing
			or st == Enum.HumanoidStateType.Swimming
			or st == Enum.HumanoidStateType.Seated then
			return false
		end
		return decoyHum.FloorMaterial == Enum.Material.Air
	end

	-- ---------- Invisibilidad real del EXE (emboscada, V23) ----------
	local function cloakClon(duration: number, state: any, travel: boolean?)
		state.isCloaked = true
		state.cloakTravel = travel == true
		state.invisibilityCooldown = MAX_INVIS_CD
		state.invisUntil = tick() + duration
		decoyClone:AddTag("invisible")
		decoyClone:AddTag("canIndicate")
		setCharacterPartsTransparency(decoyClone, 0.999, nil)
		-- invisibilidad de viaje: turbo para cruzar el mapa rápido
		if state.cloakTravel and decoyHum.Health > 0 then
			decoyHum.WalkSpeed = INVIS_SPEED
		end
	end

	local function revealClon(state: any)
		if decoyClone:HasTag("invisible") then decoyClone:RemoveTag("invisible") end
		if decoyClone:HasTag("canIndicate") then decoyClone:RemoveTag("canIndicate") end
		setCharacterPartsTransparency(decoyClone, 0, 1)
		soundEffects.playSound(decoyClone, "teleport")
		state.isCloaked = false
		state.cloakTravel = false
		-- al revelarse se quita el turbo (si no está aturdido: la
		-- estatua del CC mantiene WalkSpeed 0 y el recuperado la restaura)
		if decoyHum.Health > 0 and not isCCedNow() then
			decoyHum.WalkSpeed = WALK_SPEED
		end
	end

	-- ---------- TRUCO DE DIOS (teleport ritual del EXE real) ----------
	-- CFrame.lookAt JAMÁS degenerado (apuntar a su propio punto = NaN = clon
	-- eliminado). Mira hacia la pista; si no hay dirección útil, hacia el dueño.
	local function safeArriveCFrame(landPos: Vector3, faceGoalPos: Vector3?): CFrame
		local flat = nil
		if faceGoalPos then
			local g = Vector3.new(faceGoalPos.X - landPos.X, 0, faceGoalPos.Z - landPos.Z)
			if g.Magnitude >= 1 then
				flat = g.Unit
			end
		end
		if not flat then
			local ownerChar = ownerPlayer and ownerPlayer.Character
			local ownerRoot = ownerChar and ownerChar:FindFirstChild("HumanoidRootPart")
			if ownerRoot then
				local toOwner = Vector3.new(ownerRoot.Position.X - landPos.X, 0, ownerRoot.Position.Z - landPos.Z)
				if toOwner.Magnitude >= 1 then
					flat = toOwner.Unit
				end
			end
		end
		if not flat then
			flat = Vector3.new(0, 0, -1)
		end
		return CFrame.lookAt(landPos, landPos + flat)
	end

	-- Suelo de verdad bajo un punto (rechaza paredes/techos laterales).
	-- [V30.1 FIX TECHO] antes la sonda nacía +60 por ENCIMA del punto: con
	-- la presa en una parte alta del mapa ese origen quedaba fuera del
	-- habitáculo (encima de la losa que la cubre) y el primer impacto
	-- era la cara SUPERIOR del techo (normal hacia arriba = la tomaba
	-- por suelo) -> el clon aparecía EN el techo del mapa. Ahora la
	-- banda (+8: suelo del punto o escalón/repisa embebido junto a él)
	-- se valida con la VERTICAL punto->superficie: losa en medio =
	-- TECHO (rechazado) -> sonda rasante de respaldo (+1.5, a la altura
	-- del pecho: no puede salir del habitáculo de la presa).
	local function findLandingAt(destPos: Vector3): Vector3?
		local landParams = RaycastParams.new()
		landParams.FilterType = Enum.RaycastFilterType.Exclude
		landParams.FilterDescendantsInstances = {decoyClone}
		local snugOrigin = destPos + Vector3.new(0, 1.5, 0)
		local hit = workspace:Raycast(destPos + Vector3.new(0, 8, 0), Vector3.new(0, -220, 0), landParams)
		if hit and hit.Normal.Y > 0.5 then
			local rise = hit.Position.Y - snugOrigin.Y
			if rise <= 0.1 or not workspace:Raycast(snugOrigin, Vector3.new(0, rise - 0.1, 0), landParams) then
				return hit.Position
			end
		end
		local snug = workspace:Raycast(snugOrigin, Vector3.new(0, -220, 0), landParams)
		if snug and snug.Normal.Y > 0.5 then
			return snug.Position
		end
		return nil
	end

	-- Ritual completo del others.teleport real: efecto global, fade de 1.6s
	-- congelado y aparición con su sonido de llegada. Aborta (revelándose) si
	-- lo aturden o muere. [V29] SIN cooldown y SIN límite de usos; watchdog
	-- de 5s para que NUNCA quede congelado si un hilo se muriera a medias.
	--   destRoot  -> aparecer 4.5 studs DETRÁS del objetivo (con suelo validado)
	--   destPos   -> reposicionamiento: aterrizar de pie en el suelo validado,
	--                mirando hacia faceGoal (la pista). [V26: nunca más NaN]
	local function startTeleportRitual(state: any, destRoot: BasePart?, destPos: Vector3?, faceGoal: Vector3?)
		state.isTeleporting = true
		state.teleportUses += 1
		state.teleportDeadline = tick() + 5
		-- [V30.2] FLASH FUERA (pedido de la dueña): el clon hace el truco
		-- de dios CONSTANTEMENTE (sin CD) y el parpadeo de pantalla en cada
		-- uso mareaba a los supervivientes. Ahora el del clon viaja con otro
		-- nombre que el cliente ignora: cero parpadeo. El EXE REAL conserva
		-- su flash (others.luau manda el "godsTrickeryEffect" original).
		replication.handleReplication(nil, "godsTrickeryEffectClon")
		task.spawn(function()
			for i = 1, 16 do
				if not decoyClone or not decoyClone.Parent or decoyHum.Health <= 0 then
					state.isTeleporting = false
					return
				end
				if isCCedNow() then
					revealClon(state)
					state.isTeleporting = false
					return
				end
				setCharacterPartsTransparency(decoyClone, (i / 16) * 0.999, nil)
				task.wait(0.1)
			end
			task.wait(0.2)

			local arriveCFrame = nil
			if destRoot and destRoot.Parent then
				-- [V30] aparición CORRECTA en el jugador: se prueban varios puntos
				-- alrededor de la presa (detrás como el ritual real, un poco más
				-- atrás, ambos costados y su propio punto) y gana el PRIMERO con
				-- suelo validado. Antes solo probaba "4.5 detrás": si la presa
				-- corría por un borde o volaba, el ritual se abortaba en silencio
				-- y "el truco no aparecía". Ahora aparece casi SIEMPRE.
				local backDir = -(destRoot.CFrame.LookVector)
				local flatBack = Vector3.new(backDir.X, 0, backDir.Z)
				flatBack = flatBack.Magnitude > 0.05 and flatBack.Unit or Vector3.new(0, 0, 1)
				local sideDir = destRoot.CFrame.RightVector
				local flatSide = Vector3.new(sideDir.X, 0, sideDir.Z)
				flatSide = flatSide.Magnitude > 0.05 and flatSide.Unit or Vector3.new(1, 0, 0)
				local candidates = {
					destRoot.Position + flatBack * 4.5, -- detrás (el ritual real)
					destRoot.Position + flatBack * 8,   -- un poco más atrás
					destRoot.Position + flatSide * 4,   -- costado derecho
					destRoot.Position - flatSide * 4,   -- costado izquierdo
					destRoot.Position,                  -- su propio punto
				}
				for _, cand in ipairs(candidates) do
					local land = findLandingAt(cand)
					if land then
						arriveCFrame = safeArriveCFrame(land + Vector3.new(0, 3.5, 0), destRoot.Position)
						break
					end
				end
				if not arriveCFrame then
					-- sin suelo alrededor de la presa: quedarse en el sitio (ya validado)
					local myLand = findLandingAt(decoyRoot.Position)
					if myLand then
						arriveCFrame = safeArriveCFrame(myLand + Vector3.new(0, 3.5, 0), destRoot.Position)
					end
				end
			elseif destPos then
				local land = findLandingAt(destPos)
				if land then
					arriveCFrame = safeArriveCFrame(land + Vector3.new(0, 3.5, 0), faceGoal or destPos)
				end
			end

			if not decoyClone or not decoyClone.Parent or decoyHum.Health <= 0 or not arriveCFrame then
				-- sin destino válido: revelarse donde está y seguir cazando
				setCharacterPartsTransparency(decoyClone, 0, 1)
				state.isTeleporting = false
				return
			end

			decoyRoot.CFrame = arriveCFrame
			setCharacterPartsTransparency(decoyClone, 0, 1)
			claimServerPhysics() -- [V30] tras el teletransporte: servidor al mando

			local torsoPart = decoyClone:FindFirstChild("torso") and decoyClone.torso:FindFirstChild("torso")
				or decoyClone:FindFirstChild("Torso")
				or decoyRoot
			local arrivalSound = Instance.new("Sound")
			arrivalSound.Name = "TrickeryArrival"
			arrivalSound.SoundId = "rbxassetid://96576003503177"
			arrivalSound.Volume = 3
			arrivalSound.RollOffMinDistance = 15
			arrivalSound.RollOffMaxDistance = 150
			arrivalSound.RollOffMode = Enum.RollOffMode.Linear
			local sfxGroup = SoundService:FindFirstChild("soundEffects")
			if sfxGroup then arrivalSound.SoundGroup = sfxGroup end
			arrivalSound.Parent = torsoPart
			arrivalSound:Play()
			Debris:AddItem(arrivalSound, 4.5)

			-- reset del cerebro tras llegar
			state.stuckTimer = 0
			state.lastPathTime = 0
			state.waypoints = nil
			state.spindashCooldown = 0 -- paridad con el forceEndCooldown del teleport real
			state.lostSince = 0
			state.landingGraceUntil = tick() + LANDING_GRACE
			state.isTeleporting = false

			-- [FIX 1b] verificación del aterrizaje: si 0.6s después se está
			-- cayendo (suelo falso/ borde), red de emergencia junto al dueño.
			task.delay(0.6, function()
				if decoyClone and decoyClone.Parent and decoyHum.Health > 0
					and decoyHum.FloorMaterial == Enum.Material.Air
					and decoyRoot.Position.Y < arriveCFrame.Position.Y - 6 then
					local ownerChar = ownerPlayer and ownerPlayer.Character
					local ownerRoot = ownerChar and ownerChar:FindFirstChild("HumanoidRootPart")
					if ownerRoot and (not ownerHealthRef or ownerHealthRef.Value > 0) then
						local ownerLand = findLandingAt(ownerRoot.Position)
						if ownerLand then
							decoyRoot.CFrame = safeArriveCFrame(ownerLand + Vector3.new(0, 3.5, 0), ownerRoot.Position)
						end
					end
				end
			end)
		end)
	end

	-- ============================================================
	-- [V29] PATH SERVICE ESPECIAL — análisis hecho para ESTE juego
	-- ============================================================
	-- Qué se analizó del place para diseñarlo:
	--   * Mapas ROTATIVOS (Server/game/maps.luau clona de ServerStorage/maps
	--     a workspace.game.currentMap): las cachés se refrescan solas cada 6s
	--     y aguantan el cambio de mapa a mitad de vida del clon.
	--   * TRAMPOLINES (springHandler_HILLTOP: familia flower_spring* de HILL
	--     TOP + familia hitbox+pad): solo lanzan jugadores reales, el clon
	--     rebota solo (V27). Se marcan con PathfindingModifier "Spring" para
	--     que las rutas NORMALES los rodeen (coste 60) — antes una ruta podía
	--     cruzar un pad y lanzarlo en mitad del camino. La búsqueda
	--     DELIBERADA de trampolines (presa volando) no usa el path y sigue
	--     igual.
	--   * ESCALERAS fantasma (CanCollide=false en el servidor: las solidifica
	--     el cliente del exe en secondary/ladders.luau): el navmesh no las
	--     ve, así que el path NUNCA pasa por ellas — subirlas es cosa del
	--     motor manual V28 (indexación + ascenso propio), intacto.
	--   * AGUA y zonas PELIGROSAS: costes Water=20 / Danger=infinito igual
	--     que el EXE (mapMechanics/hillFlooding inunda HILL TOP).
	--   * SIN SALTOS (orden de la dueña): AgentCanJump=false. El navmesh solo
	--     ofrece conexiones caminables; lo vertical son escaleras, trampolines
	--     o el truco de dios.
	--   * RUTAS PARCIALES: Status ClosestNoPath/ClosestOutOfRange se ACEPTAN.
	--     Este era el bicho del "no puede moverse": si la presa estaba en una
	--     repisa sin ruta caminable, ComputeAsync daba NoPath y el clon se
	--     quedaba lateral-para-siempre. Ahora avanza hasta lo más cerca que
	--     el mapa permita... y a los 4s el truco de dios remata (sin CD).
	--   * METAS ANCLADAS: la meta se "snapea" a suelo real antes de computar
	--     (raycast +60/-200 con normal.Y>0.5) para no pedir rutas a puntos
	--     flotantes que el navmesh rechaza de entrada.
	-- (El objeto del path y su función de cómputo viven más abajo, justo
	-- después de las variables del bucle: navCompute necesita capturar
	-- "state" y "currentWaypointIndex" como upvalues YA declarados.)

	-- Suelo de verdad cerca de un punto, con DOBLE sonda (V29): la sonda
	-- única (+60) fallaba bajo techos/cuestas y descartaba puntos válidos.
	-- [V30.1 FIX TECHO] además la sonda alta (+60) iba PRIMERA: bajo una
	-- techada ganaba la cara superior del TECHO y las metas de ruta y
	-- patrulla se iban arriba del mapa (el clon empujaba paredes sin
	-- llegar jamás -> truco de dios constante en las zonas altas).
	-- Mismo orden seguro que findLandingAt: banda (+8) validada con la
	-- vertical punto->superficie (losa en medio = techo = rechazado) y
	-- sonda rasante (+1.5) de respaldo, que no sale del habitáculo.
	local navStandParams = RaycastParams.new()
	navStandParams.FilterType = Enum.RaycastFilterType.Exclude
	navStandParams.FilterDescendantsInstances = {decoyClone}
	local function standableNear(p: Vector3): Vector3?
		local snugOrigin = p + Vector3.new(0, 1.5, 0)
		local hit = workspace:Raycast(p + Vector3.new(0, 8, 0), Vector3.new(0, -220, 0), navStandParams)
		if hit and hit.Normal.Y > 0.5 then
			local rise = hit.Position.Y - snugOrigin.Y
			if rise <= 0.1 or not workspace:Raycast(snugOrigin, Vector3.new(0, rise - 0.1, 0), navStandParams) then
				return hit.Position
			end
		end
		local snug = workspace:Raycast(snugOrigin, Vector3.new(0, -220, 0), navStandParams)
		if snug and snug.Normal.Y > 0.5 then
			return snug.Position
		end
		return nil
	end

	-- ---------- [V27] Caché de trampolines (para SEGUIR a la presa) ----------
	-- [V29] además MARCA cada trampolín con PathfindingModifier "Spring"
	-- para que las rutas normales lo rodeen (Costs.Spring=60). El modificador
	-- es invisible, no toca física ni el handler del mapa, y muere solo con
	-- el mapa al rotar (limpieza natural del ManualCleaner).
	local SPRING_MODELS = { -- mismas cifras que springHandler_HILLTOP
		["flower_spring"] = { height = 80, dir = Vector3.new(0, 1, 0) },
		["flower_spring_powerful"] = { height = 120, dir = Vector3.new(0, 1, 0) },
		["flower_spring_sideways"] = { height = 80, dir = Vector3.new(1, 0.5, 0) },
		["flower_spring_sideways_stronger"] = { height = 100, dir = Vector3.new(1, 0.5, 0) },
	}
	local springCache, springCacheTime = {}, 0

	local function markSpringForNav(springModel: Instance)
		if not springModel or not springModel.Parent then return end
		for _, d in ipairs(springModel:GetDescendants()) do
			if d:IsA("BasePart") and not d:FindFirstChild("ClonSpringNavMark") then
				local mod = Instance.new("PathfindingModifier")
				mod.Name = "ClonSpringNavMark"
				mod.Label = "Spring"
				mod.Parent = d
			end
		end
	end

	local function refreshSpringCache()
		if tick() - springCacheTime <= 6 then return end
		springCacheTime = tick()
		table.clear(springCache)
		local gameFolder = workspace:FindFirstChild("game")
		local currentMap = gameFolder and gameFolder:FindFirstChild("currentMap")
		local actualMap = currentMap and currentMap:GetChildren()[1]
		if not actualMap then return end
		for _, obj in ipairs(actualMap:GetDescendants()) do
			if obj:IsA("Model") then
				if SPRING_MODELS[obj.Name] then
					-- flower_spring*: el hitbox vive en Spring_Thin.Circle o
					-- Pad_Polished.Cylinder (igual que el handler del mapa)
					local hb = nil
					local thin = obj:FindFirstChild("Spring_Thin")
					if thin then hb = thin:FindFirstChild("Circle") end
					if not hb then
						local padPolished = obj:FindFirstChild("Pad_Polished")
						if padPolished then hb = padPolished:FindFirstChild("Cylinder") end
					end
					if not hb then
						for _, d in ipairs(obj:GetDescendants()) do
							if d:IsA("BasePart") then hb = d break end
						end
					end
					if hb and hb:IsA("BasePart") then
						table.insert(springCache, hb)
						markSpringForNav(obj) -- [V29] ruta lo rodea salvo búsqueda
					end
				elseif obj:FindFirstChild("hitbox") and obj:FindFirstChild("pad") then
					-- familia hitbox+pad (trampolines custom)
					local hb = obj:FindFirstChild("hitbox")
					if hb:IsA("BasePart") then
						table.insert(springCache, hb)
						markSpringForNav(obj) -- [V29]
					end
				end
			end
		end
	end

	-- trampolín cercano para seguir a la presa (en su dirección si se pide)
	local function pickSpringNear(fromPos: Vector3, maxDist: number, towardDir: Vector3?): Vector3?
		refreshSpringCache()
		local best, bestDist = nil, maxDist
		for _, sp in ipairs(springCache) do
			if sp.Parent then
				local d = (sp.Position - fromPos).Magnitude
				if d > 2 and d < bestDist then
					if not towardDir or (sp.Position - fromPos).Unit:Dot(towardDir) > 0 then
						bestDist = d
						best = sp
					end
				end
			end
		end
		if best then return best.Position end
		return nil
	end

	-- ---------- [V28] Caché de escaleras: truss + modelos de la carpeta ladders ----------
	-- El exe las toma porque SU cliente (secondary/ladders.luau) las vuelve
	-- sólidas y activa su Climbing; en el SERVIDOR son fantasma (CanCollide=false)
	-- y el clon las ATRAVESABA sin poder subir jamás. Indexamos cada escalera con
	-- su línea de subida (base -> coronación) para el ascenso manual del V28.
	local ladderRecords, ladderRecordsTime = {}, 0
	local function insideLaddersFolder(inst: Instance): boolean
		local p = inst.Parent
		while p and p ~= workspace do
			if p:IsA("Folder") and p.Name == "ladders" then
				return true
			end
			p = p.Parent
		end
		return false
	end
	local function refreshLadderRecords()
		if tick() - ladderRecordsTime <= 6 then return end
		ladderRecordsTime = tick()
		table.clear(ladderRecords)
		local gameFolder = workspace:FindFirstChild("game")
		local currentMap = gameFolder and gameFolder:FindFirstChild("currentMap")
		local actualMap = currentMap and currentMap:GetChildren()[1]
		if not actualMap then return end
		-- 1) truss sueltos del mapa (fuera de la carpeta ladders, van aparte)
		for _, lad in ipairs(actualMap:GetDescendants()) do
			if lad:IsA("TrussPart") and not insideLaddersFolder(lad) then
				local half = lad.Size.Y / 2
				table.insert(ladderRecords, {
					inst = lad,
					basePos = lad.Position - Vector3.new(0, half, 0),
					topPos = lad.Position + Vector3.new(0, half, 0),
				})
			end
		end
		-- 2) la carpeta "ladders" del mapa (ruta real del juego: default.ladders):
		--    cada Model es una escalera; su geometría completa es la línea de subida
		for _, obj in ipairs(actualMap:GetDescendants()) do
			if obj:IsA("Folder") and obj.Name == "ladders" then
				for _, ladModel in ipairs(obj:GetChildren()) do
					if ladModel:IsA("Model") then
						local cf = ladModel:GetPivot()
						local half = ladModel:GetExtentsSize().Y / 2
						table.insert(ladderRecords, {
							inst = ladModel,
							basePos = cf.Position - Vector3.new(0, half, 0),
							topPos = cf.Position + Vector3.new(0, half, 0),
						})
					end
				end
			end
		end
	end
	-- La mejor escalera para SUBIR hacia targetPos (o hacia arriba sin objetivo)
	local function pickLadderRecord(pos: Vector3, targetPos: Vector3?)
		refreshLadderRecords()
		local best, bestScore = nil, math.huge
		for _, rec in ipairs(ladderRecords) do
			if rec.inst.Parent then
				local topOK
				if targetPos then
					topOK = rec.topPos.Y >= targetPos.Y - 4
				else
					topOK = rec.topPos.Y > pos.Y + 3
				end
				if topOK and rec.topPos.Y > pos.Y + 2 then
					local dBase = (Vector3.new(rec.basePos.X - pos.X, 0, rec.basePos.Z - pos.Z)).Magnitude
					if dBase <= LADDER_COMMIT_RANGE then
						local score = dBase
						if targetPos then
							score += (Vector3.new(rec.topPos.X - targetPos.X, 0, rec.topPos.Z - targetPos.Z)).Magnitude * 0.5
						end
						if score < bestScore then
							bestScore = score
							best = rec
						end
					end
				end
			end
		end
		return best
	end

	-- ---------- Estado compartido con el ritual ----------
	local state = {
		isTeleporting = false,
		teleportUses = 0,     -- [V29] solo estadística: SIN límite de usos
		teleportDeadline = 0, -- [V29] watchdog: jamás congelado por un ritual roto
		isCloaked = false,
		cloakTravel = false,
		invisibilityCooldown = 0,
		invisUntil = 0,
		stuckTimer = 0,
		lastPathTime = 0,
		waypoints = nil,
		spindashCooldown = 0,
		lostSince = 0,
		landingGraceUntil = 0,
		isLadderClimbing = false,
	}

	-- ---------- EL BUCLE DEL CAZADOR ----------
	local isAttacking = false
	local isSpindashing = false
	local attackCooldown = 0
	local dodgeCooldown = 0
	local dodgeUntil = 0
	local retreatCooldown = 0
	local retreatUntil = 0
	local recoverUntil = 0
	local wasCCed = false
	local wasAirborne = false
	local currentWaypointIndex = 1
	local routeHeat = {}
	local memory = {}
	local sensedNow = {}
	local heatPulse = 0
	local heatDecayPulse = 0
	local roamGoal = nil
	local roamPulse = 0
	local roamStall = 0             -- [V29] s sin avanzar de verdad en patrulla
	local roamSampleDist = math.huge
	local roamSampleT = 0
	local springSeekUntil = 0
	local springSeekPos = nil
	local springSeekRetry = 0
	local ladderPulse = 0
	local ladderCommitUntil = 0
	local committedLadderRec = nil -- [V28] escalera comprometida (con su geometría)
	local ladderRestPath, ladderRestUntil = nil, 0 -- [V28] anti-bucle tras coronar
	local bestHeightY = -math.huge
	local heightStall = 0
	-- [V29] reloj de caza estancada: alimenta el truco de dios SIN CD.
	-- huntStall sube cuando no está en rango de caza Y no cierra distancia
	-- real con la presa; se resetea al acercarse o al GOLPEAR.
	local huntStall = 0
	local huntSampleDist = math.huge
	local huntSampleT = 0
	local lastPhysicsClaim = 0   -- [V30] re-clamo periódico de la propiedad de red

	-- [V29] El path del servicio especial (AgentCanJump=false, Springs a 60,
	-- rutas parciales aceptadas). AQUÍ, después de state/currentWaypointIndex,
	-- para que navCompute los capture como upvalues de verdad.
	local navPath = PathfindingService:CreatePath({
		AgentRadius = 1.75, AgentHeight = 5, AgentCanJump = false, AgentCanClimb = true,
		WaypointSpacing = 2,
		Costs = { Water = 20, Danger = math.huge, Spring = NAV_SPRING_COST },
	})

	local navConsecutiveFails = 0
	local function navCompute(fromPos: Vector3, goalPos: Vector3): string
		local ok = pcall(function() navPath:ComputeAsync(fromPos, goalPos) end)
		if ok and navPath.Status == Enum.PathStatus.Success then
			state.waypoints = navPath:GetWaypoints()
			currentWaypointIndex = 2
			state.lastPathTime = tick()
			navConsecutiveFails = 0
			return "ok"
		elseif ok and (navPath.Status == Enum.PathStatus.ClosestNoPath
			or navPath.Status == Enum.PathStatus.ClosestOutOfRange) then
			-- [V29] la clave del "literalmente no puede moverse": la ruta
			-- parcial lo ACERCA todo lo que el mapa permita caminando.
			state.waypoints = navPath:GetWaypoints()
			currentWaypointIndex = 2
			state.lastPathTime = tick()
			navConsecutiveFails = 0
			return "partial"
		end
		navConsecutiveFails += 1
		state.waypoints = nil
		state.lastPathTime = tick()
		return "fail"
	end

	-- ============================================================
	-- [V29] EJECUTOR DE RUTAS UNIFICADO (caza Y patrulla)
	-- ============================================================
	-- Antes había DOS copias del seguidor de waypoints (una para caza y otra
	-- para patrulla) con bugs distintos cada una. Ahora un solo motor con:
	--   * SUAVIZADO: adelanta el índice al waypoint más lejano con línea de
	--     visión despejada Y piso continuo en el tramo (recorta esquinas y
	--     se ve natural en vez de robotito waypoint a waypoint).
	--   * RE-RUTA: cuando la meta se movió >12 studs, la ruta se agotó, o
	--     lleva 1s sin recomputar (presa corriendo).
	--   * PLAN B: si el cómputo falla y hay que SUBIR, la escalera V28; si
	--     no, lateral para desencajar (igual que siempre, pero LIMPIO: el
	--     bloque del V28 tenía la indentación rota).
	local smoothParams = RaycastParams.new()
	smoothParams.FilterType = Enum.RaycastFilterType.Exclude
	smoothParams.FilterDescendantsInstances = {decoyClone}

	local function floorAlongSegment(fromPos: Vector3, toPos: Vector3): boolean
		-- ¿hay piso continuo en el tramo? (2 sondas: evita "cortar" por un hueco)
		for _, t in ipairs({0.35, 0.7}) do
			local p = fromPos:Lerp(toPos, t) + Vector3.new(0, 2.5, 0)
			if not workspace:Raycast(p, Vector3.new(0, -10, 0), smoothParams) then
				return false
			end
		end
		return true
	end

	local function smoothSkipWaypoints(pos: Vector3)
		local wps = state.waypoints
		if not wps or currentWaypointIndex > #wps then return end
		local top = math.min(currentWaypointIndex + 6, #wps)
		for i = top, currentWaypointIndex + 1, -1 do
			local wp = wps[i]
			local flat = Vector3.new(wp.Position.X - pos.X, 0, wp.Position.Z - pos.Z)
			if flat.Magnitude > 3 then
				local origin = pos + Vector3.new(0, 1.6, 0)
				local aim = Vector3.new(wp.Position.X, origin.Y, wp.Position.Z)
				if not workspace:Raycast(origin, aim - origin, smoothParams)
					and floorAlongSegment(pos, wp.Position) then
					currentWaypointIndex = i
					return
				end
			end
		end
	end

	local navLastGoalPos: Vector3? = nil
	local function navigateTowards(pos: Vector3, goal: Vector3, targetPos: Vector3?, dy: number?)
		local tNow = tick()
		local goalMoved = navLastGoalPos == nil
			or (Vector3.new(goal.X - navLastGoalPos.X, 0, goal.Z - navLastGoalPos.Z)).Magnitude > 12
		local exhausted = state.waypoints == nil or currentWaypointIndex > #state.waypoints
		if (exhausted or goalMoved or tNow - state.lastPathTime > 1.0) and tNow - state.lastPathTime > 0.6 then
			navLastGoalPos = goal
			-- [V29] meta anclada a suelo real: el navmesh rechaza puntos flotantes
			local snapped = standableNear(goal) or goal
			local res = navCompute(pos, snapped)
			if res == "fail" then
				-- PLAN B: escalera para subir; si no, lateral
				if targetPos and dy and dy > LADDER_TRIGGER_DY then
					local rec = pickLadderRecord(pos, targetPos)
					if rec and not (ladderRestPath == rec.inst:GetFullName() and tNow < ladderRestUntil) then
						committedLadderRec = rec
						ladderCommitUntil = tNow + 6
						decoyHum:MoveTo(rec.basePos)
						state.lastPathTime = tNow + 0.5
						return
					end
				end
				local side = math.random() > 0.5 and 1 or -1
				decoyHum:MoveTo(pos + (decoyRoot.CFrame.RightVector * (15 * side)))
				state.lastPathTime = tNow + 0.5
				return
			end
		end
		if state.waypoints and currentWaypointIndex <= #state.waypoints then
			smoothSkipWaypoints(pos)
			local wp = state.waypoints[currentWaypointIndex]
			-- [V29] SIN SALTOS: un waypoint de salto se IGNORA (no se ejecuta);
			-- con AgentCanJump=false no deberían existir, esto es defensa extra.
			while wp and wp.Action == Enum.PathWaypointAction.Jump and currentWaypointIndex < #state.waypoints do
				currentWaypointIndex += 1
				wp = state.waypoints[currentWaypointIndex]
			end
			if wp then
				decoyHum:MoveTo(wp.Position)
				local xzDiff = Vector3.new(wp.Position.X - pos.X, 0, wp.Position.Z - pos.Z).Magnitude
				if (pos - wp.Position).Magnitude < 4 or (wp.Position.Y - pos.Y < 2 and xzDiff < 3) then
					currentWaypointIndex += 1
				end
			end
		else
			decoyHum:MoveTo(goal) -- path agotado: seguir directo
		end
	end

	-- [V29] presa al azar para el truco de dios (igual que others.teleport:
	-- el teleport del EXE real elige un superviviente vivo AL AZAR, "sin
	-- reproches" — puede soltar la presa actual y aparecerle a OTRA).
	local function pickRandomPreyRoot(): BasePart?
		local valid = {}
		for _, survivor in ipairs(CollectionService:GetTagged("alive")) do
			-- [S77 · NERF DEL CLON] The Kit queda exento de la persecucion del señuelo de
			-- Sonic.exe: no es presa ni para este sorteo (pedido de la dueña)
			if not survivor:HasTag("exe") and not survivor:HasTag("dead") and not survivor:HasTag("thekit") then
				local sRoot = survivor:FindFirstChild("HumanoidRootPart")
				if sRoot and sRoot:IsA("BasePart") then
					table.insert(valid, sRoot)
				end
			end
		end
		if #valid == 0 then return nil end
		return valid[math.random(1, #valid)]
	end

	-- ---------- [V28] ASCENSO MANUAL DE ESCALERAS (el clon las TOMA) ----------
	-- El servidor las tiene CanCollide=false (el cliente del exe las solidifica
	-- solo en su pantalla), así que el estado Climbing del humanoide NUNCA se
	-- activa para el clon. Subida determinista: anclar la raíz y elevarla por
	-- CFrame pegado a la escalera, con vaivén para que se vea trepar. Aborta
	-- por CC, muerte, escalera destruida o timeout: NUNCA queda anclado ni
	-- congelado (regla de oro: el exe jamás se deja de mover).
	local climbThread = nil

	local function stopManualClimb(interrupted: boolean)
		local selfThread = climbThread
		climbThread = nil
		state.isLadderClimbing = false
		if decoyClone and decoyClone.Parent then
			decoyClone:SetAttribute("TargetLadder", nil)
		end
		if decoyRoot and decoyRoot.Parent then
			decoyRoot.Anchored = false
			-- [V30] desanclar RESETEA la propiedad de red a Auto: el
			-- servidor la reclama YA o un cliente se queda el clon (lag)
			task.defer(claimServerPhysics)
			if interrupted and decoyHum.Health > 0 then
				decoyRoot.AssemblyLinearVelocity = Vector3.new(0, -6, 0)
			end
		end
		if decoyHum and decoyHum.Parent and decoyHum.Health > 0 and not isCCedNow() then
			decoyHum.WalkSpeed = WALK_SPEED
		end
		state.stuckTimer = 0
		state.lastPathTime = 0
		if selfThread and selfThread ~= coroutine.running() then
			if coroutine.status(selfThread) == "suspended" then
				pcall(task.cancel, selfThread)
			end
		end
	end

	local function startManualClimb(rec: any)
		if rec == nil or rec.inst == nil or rec.inst.Parent == nil then return end
		if state.isLadderClimbing or state.isTeleporting or isCCedNow() then return end
		if isAttacking or isSpindashing or isAirborneNow() then return end
		if not decoyClone.Parent or decoyHum.Health <= 0 then return end
		state.isLadderClimbing = true
		killSelfMomentum()
		decoyHum:MoveTo(decoyRoot.Position)
		decoyHum.WalkSpeed = 0

		-- cara de la escalera por donde llegó: sube pegado a su lado de abordaje
		local toLad = Vector3.new(rec.basePos.X - decoyRoot.Position.X, 0, rec.basePos.Z - decoyRoot.Position.Z)
		if toLad.Magnitude < 0.1 then
			toLad = Vector3.new(0, 0, -1)
		end
		local faceDir = toLad.Unit
		local baseXZ = Vector3.new(rec.basePos.X, 0, rec.basePos.Z)
		local startXZ = baseXZ - faceDir * 1.6

		runTrack:Stop(0.1); jumpTrack:Stop(0.1); fallTrack:Stop(0.1)
		if not idleTrack.IsPlaying then idleTrack:Play(0.1) end

		climbThread = task.spawn(function()
			local ok, err = pcall(function()
				local startY = math.max(decoyRoot.Position.Y, rec.basePos.Y - 0.5)
				local endY = rec.topPos.Y + 2.2
				local climbH = endY - startY
				if climbH < 2 then
					stopManualClimb(false)
					return
				end
				local duration = climbH / LADDER_CLIMB_SPEED
				local t0 = tick()
				local sideDir = Vector3.new(-faceDir.Z, 0, faceDir.X)
				decoyRoot.Anchored = true
				while true do
					local el = tick() - t0
					if el >= duration then break end
					if not decoyClone.Parent or decoyHum.Health <= 0
						or isCCedNow() or not rec.inst.Parent then
						stopManualClimb(true)
						return
					end
					local y = startY + climbH * (el / duration)
					local sway = math.sin(el * 9) * 0.14
					local climbPos = Vector3.new(startXZ.X, y, startXZ.Z) + sideDir * sway
					decoyRoot.CFrame = CFrame.lookAt(climbPos, climbPos + faceDir)
					task.wait()
				end
				-- coronación: la escalera misma es fantasma (no se para encima):
				-- sondear piso REAL al nivel del borde -> centro, lado de llegada y
				-- lado lejano; el primero con suelo gana.
				local topParams = RaycastParams.new()
				topParams.FilterType = Enum.RaycastFilterType.Exclude
				topParams.FilterDescendantsInstances = {decoyClone}
				local function floorNear(x: number, z: number): Vector3?
					local hit = workspace:Raycast(Vector3.new(x, endY + 5, z), Vector3.new(0, -9, 0), topParams)
					if hit and hit.Normal.Y > 0.5 and hit.Position.Y >= rec.topPos.Y - 3 then
						return hit.Position
					end
					return nil
				end
				local landFloor = floorNear(baseXZ.X, baseXZ.Z)
					or floorNear(baseXZ.X - faceDir.X * 2.4, baseXZ.Z - faceDir.Z * 2.4)
					or floorNear(baseXZ.X + faceDir.X * 2.4, baseXZ.Z + faceDir.Z * 2.4)
				local landPos
				if landFloor then
					landPos = landFloor + Vector3.new(0, 3.5, 0)
				else
					landPos = Vector3.new(startXZ.X, endY, startXZ.Z)
				end
				decoyRoot.CFrame = CFrame.lookAt(landPos, landPos - faceDir)
				stopManualClimb(false)
			end)
			if not ok then
				warn("[CLON V29] Fallo subiendo escalera: " .. tostring(err))
				stopManualClimb(true)
			end
		end)
	end

	-- ---------- [V27] TRAMPOLINES: rebote propio del clon ----------
	-- Los springs del juego SOLO lanzan a jugadores reales (el handler hace
	-- GetPlayerFromCharacter y descarta NPCs): por eso el clon "no tomaba
	-- los trampolines". Aquí se lanza él solo con el mismo impulso real.
	-- (NO es un salto suyo: es el trampolín del mapa lanzándolo, como a
	-- cualquier jugador. Se queda aunque el clon tiene prohibido saltar.)
	local function bounceFromSpring(hit: BasePart): boolean
		if not decoyClone or not decoyClone.Parent or decoyHum.Health <= 0 then
			return false
		end
		if isCCedNow() or isAttacking or isSpindashing or state.isTeleporting or state.isLadderClimbing then
			return false
		end
		if decoyHum:GetState() == Enum.HumanoidStateType.Climbing then
			return false
		end
		if decoyClone:GetAttribute("SpringCooldown") then
			return false
		end

		local springCfg = nil
		if hit.Name == "hitbox" and hit.Parent and hit.Parent:FindFirstChild("pad") then
			-- familia 1: hitbox + pad (rebote vertical)
			springCfg = { height = 80, dir = Vector3.new(0, 1, 0) }
		else
			-- familia 2: flower_spring* (HILL TOP), igual que springHandler
			local anc = hit.Parent
			while anc and anc ~= workspace do
				if anc:IsA("Model") and SPRING_MODELS[anc.Name] then
					springCfg = SPRING_MODELS[anc.Name]
					break
				end
				anc = anc.Parent
			end
			if not springCfg then
				return false
			end
		end

		-- solo si el spring está a la altura de los pies (lo pisa de verdad)
		if hit.Position.Y - decoyRoot.Position.Y > 2.5 then
			return false
		end

		decoyClone:SetAttribute("SpringCooldown", true)
		task.delay(1, function()
			if decoyClone and decoyClone.Parent then
				decoyClone:SetAttribute("SpringCooldown", nil)
			end
		end)

		-- impulso idéntico al de un jugador (dirección rotada por el spring)
		local rotated = hit.CFrame:VectorToWorldSpace(springCfg.dir)
		decoyRoot.AssemblyLinearVelocity = rotated * springCfg.height
		if spindashTrack.IsPlaying then spindashTrack:Stop(0.1) end

		-- sonido del spring (busca "SonicSpring" como el handler real)
		local springSound = hit:FindFirstChild("SonicSpring")
		if not springSound then
			local parent = hit.Parent
			while parent do
				springSound = parent:FindFirstChild("SonicSpring")
				if springSound then break end
				parent = parent.Parent
			end
		end
		if springSound and springSound:IsA("Sound") then
			springSound:Play()
		else
			local sfx = Instance.new("Sound", decoyRoot)
			sfx.SoundId = "rbxassetid://134566795784027"
			sfx.Volume = 3
			sfx:Play()
			Debris:AddItem(sfx, 2)
		end
		return true
	end

	decoyRoot.Touched:Connect(function(hit)
		if hit and hit:IsA("BasePart") then
			bounceFromSpring(hit)
		end
	end)

	local aiThread = task.spawn(function()
		task.wait(0.2)
		if not decoyClone or not decoyClone.Parent then return end

		local lifeTime = 0

		while lifeTime < MAX_LIFETIME and decoyClone.Parent and decoyHum.Health > 0 do
			local dt = task.wait(TICK)
			lifeTime += dt
			if attackCooldown > 0 then attackCooldown -= dt end
			if dodgeCooldown > 0 then dodgeCooldown -= dt end
			if retreatCooldown > 0 then retreatCooldown -= dt end
			if state.spindashCooldown > 0 then state.spindashCooldown -= dt end
			if state.invisibilityCooldown > 0 then state.invisibilityCooldown -= dt end
			-- [V30] re-clamo de la propiedad de red cada 5s (defensa total:
			-- el clon SIEMPRE es del servidor, nunca de un cliente)
			if tick() - lastPhysicsClaim > 5 then
				lastPhysicsClaim = tick()
				claimServerPhysics()
			end
			-- [V29] fuera: jumpCooldown (PROHIBIDO SALTAR) y teleportCooldown
			-- (el truco de dios ya no tiene cooldown, pedido de la dueña).

			local pos = decoyRoot.Position
			local now = tick()

			-- [V22/V24] extensión del EXE: si su dueño murió, cae con él
			if ownerHealthRef and ownerHealthRef.Value <= 0 then
				decoyHum.Health = 0
				break
			end

			-- ============ CC TOTAL: ESTATUA (V25, probado) ============
			local ccActive = isCCedNow()
			if ccActive then
				if isSpindashing then
					isSpindashing = false
					if spindashTrack.IsPlaying then spindashTrack:Stop(0.1) end
				end
				if isAttacking then
					isAttacking = false
					if atkTrack.IsPlaying then atkTrack:Stop(0.1) end
					attackCooldown = math.max(attackCooldown, 0.6)
				end
				killSelfMomentum()
				if state.isLadderClimbing then
					stopManualClimb(true) -- [V28] aturdido en la escalera: se suelta YA
				end
				decoyHum.WalkSpeed = 0
				decoyHum:MoveTo(decoyRoot.Position)
				if not decoyHum.PlatformStand then
					if not stunTrack.IsPlaying then
						runTrack:Stop(0.1); idleTrack:Stop(0.1); jumpTrack:Stop(0.1); fallTrack:Stop(0.1); spindashTrack:Stop(0.1)
						stunTrack:Play(0.1)
					end
				else
					if stunTrack.IsPlaying then stunTrack:Stop(0.1) end
					runTrack:Stop(0.1); idleTrack:Stop(0.1)
				end
				wasCCed = true
				continue
			end
			if wasCCed then
				decoyHum.WalkSpeed = WALK_SPEED
				wasCCed = false
				if stunTrack.IsPlaying then stunTrack:Stop(0.2) end
				recoverUntil = now + 0.35
			end
			if now < recoverUntil then
				decoyHum:MoveTo(decoyRoot.Position)
				if not idleTrack.IsPlaying then idleTrack:Play(0.1) end
				continue
			end

			-- ritual del truco de dios en curso: congelado como el EXE real.
			-- [V29] watchdog: si un ritual se quedara colgado (error inesperado),
			-- a los 5s se libera solo — jamás un clon congelado para siempre.
			if state.isTeleporting then
				if now > (state.teleportDeadline or 0) then
					state.isTeleporting = false
					setCharacterPartsTransparency(decoyClone, 0, 1)
				else
					decoyHum:MoveTo(decoyRoot.Position)
					if not idleTrack.IsPlaying then idleTrack:Play(0.1) end
					continue
				end
			end

			-- [V28] ESCALERA EN CURSO: el ascenso manual manda (anclado, subiendo
			-- pegado a la escalera como el exe). Al coronar o abortar sigue solo.
			if state.isLadderClimbing then
				continue
			end

			-- el acecho caduca solo (timer del EXE real)
			if state.isCloaked and now > state.invisUntil then
				revealClon(state)
			end

			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Exclude
			rayParams.FilterDescendantsInstances = {decoyClone}

			-- ============ SENTIDOS + MEMORIA (V23) ============
			local nearestTarget = nil
			local minDist = math.huge
			local lastKnownGoal = nil
			local lastKnownAge = math.huge
			local targetNoticed = true
			local targetSeenNow = false
			table.clear(sensedNow)
			for _, survivor in ipairs(CollectionService:GetTagged("alive")) do
				-- [S77 · NERF DEL CLON] The Kit no es perseguido por el señuelo de Sonic.exe:
				-- el clon persigue a todos los demas y a el lo ignora del todo
				if not survivor:HasTag("exe") and not survivor:HasTag("dead") and not survivor:HasTag("thekit") then
					local sRoot = survivor:FindFirstChild("HumanoidRootPart")
					if sRoot then
						local sPos = sRoot.Position
						local dist = (sPos - pos).Magnitude
						local mem = memory[survivor]
						local sensed = false
						local seen = false
						if dist < SIGHT_RANGE then
							local senseParams = RaycastParams.new()
							senseParams.FilterType = Enum.RaycastFilterType.Exclude
							senseParams.FilterDescendantsInstances = {decoyClone, survivor}
							seen = not workspace:Raycast(pos, sPos - pos, senseParams)
							local sVel = sRoot.AssemblyLinearVelocity
							local flatSpeed = Vector3.new(sVel.X, 0, sVel.Z).Magnitude
							local heard = dist < HEAR_RANGE and flatSpeed > 18
							local close = dist < CLOSE_SENSE
							sensed = seen or heard or close
						end
						-- [V27 OMNISCIENCIA] pedido de la dueña: "que siempre sepa
						-- dónde está el objetivo". Ya no existe perder la presa por
						-- distancia o paredes: TODO superviviente vivo es presa
						-- SIEMPRE; la vista (seen) solo decide la emboscada.
						sensed = true
						if sensed then
							local sVel2 = sRoot.AssemblyLinearVelocity
							memory[survivor] = {pos = sPos, vel = Vector3.new(sVel2.X, 0, sVel2.Z), t = now}
							sensedNow[survivor] = dist
							if now - heatPulse > 0.3 then
								heatPulse = now
								recordHeat(routeHeat, sPos)
							end
							local effDist = dist + (survivor:HasTag("blocking") and 35 or 0)
							if effDist < minDist then
								minDist = effDist
								nearestTarget = sRoot
								targetSeenNow = seen
								local toMe = Vector3.new(pos.X - sPos.X, 0, pos.Z - sPos.Z)
								if toMe.Magnitude > 1 then
									targetNoticed = sRoot.CFrame.LookVector:Dot(toMe.Unit) > 0.35
								end
							end
						elseif mem and now - mem.t < lastKnownAge then
							lastKnownAge = now - mem.t
							lastKnownGoal = mem.pos
						end
					end
				end
			end
			if now - heatDecayPulse > 1 then
				heatDecayPulse = now
				decayHeat(routeHeat)
				for mchar, mem in pairs(memory) do
					if not mchar.Parent or mchar:HasTag("dead") or now - mem.t > MEMORY_TIME then
						memory[mchar] = nil
					end
				end
			end

			local nearestChar = nearestTarget and nearestTarget.Parent or nil
			local distToTarget = nearestTarget and (nearestTarget.Position - pos).Magnitude or math.huge

			-- reloj de pérdida + progreso vertical (V25)
			if nearestTarget then
				state.lostSince = 0
			else
				state.lostSince += dt
			end
			if nearestTarget and nearestTarget.Position.Y - pos.Y > LADDER_TRIGGER_DY then
				if pos.Y > bestHeightY + 1.5 then
					bestHeightY = pos.Y
					heightStall = 0
				else
					heightStall += dt
				end
			else
				bestHeightY = pos.Y
				heightStall = 0
			end

			-- ============ [V29] RELOJ DE CAZA ESTANCADA ============
			-- ¿está acercándose DE VERDAD a la presa? Muestreo cada 1.2s: si no
			-- cerró 3+ studs ni llegó al rango de caza, el reloj sube. A los 4s
			-- -> truco de dios SIN CD (pedido: "cuando pase más de 4 seg sin
			-- objetivo o sin poder alcanzarlo, sin reproches").
			if nearestTarget then
				if distToTarget <= ENGAGE_RANGE then
					huntStall = 0
					huntSampleDist = distToTarget
				elseif now - huntSampleT >= STALL_WINDOW then
					local window = huntSampleT > 0 and (now - huntSampleT) or STALL_WINDOW
					if distToTarget < huntSampleDist - STALL_MIN_PROGRESS then
						huntStall = 0 -- sí está cerrando distancia: va bien
					else
						huntStall += window
					end
					huntSampleDist = distToTarget
					huntSampleT = now
				end
			end

			-- ============ POLÍTICA AÉREA (anti-trampolín, V26) ============
			local airborne = isAirborneNow()
			if wasAirborne and not airborne then
				state.landingGraceUntil = now + LANDING_GRACE
			end
			wasAirborne = airborne
			local inLandingGrace = now < state.landingGraceUntil

			if not isAttacking and not isSpindashing then
				-- control de animaciones
				local humState = decoyHum:GetState()
				local vel = Vector3.new(decoyRoot.AssemblyLinearVelocity.X, 0, decoyRoot.AssemblyLinearVelocity.Z)
				if humState == Enum.HumanoidStateType.Freefall then
					if not fallTrack.IsPlaying then fallTrack:Play(0.1) end
					jumpTrack:Stop(0.1); runTrack:Stop(0.1); idleTrack:Stop(0.1)
				elseif humState == Enum.HumanoidStateType.Jumping then
					-- [V29] no debería pasar jamás (Jumping desactivado), defensa
					if not jumpTrack.IsPlaying then jumpTrack:Play(0.1) end
					fallTrack:Stop(0.1); runTrack:Stop(0.1); idleTrack:Stop(0.1)
				else
					jumpTrack:Stop(0.1); fallTrack:Stop(0.1)
					if vel.Magnitude > 2 then
						if not runTrack.IsPlaying then runTrack:Play(0.1) end
						idleTrack:Stop(0.1)
						runTrack:AdjustSpeed(3.125)
					else
						if not idleTrack.IsPlaying then idleTrack:Play(0.1) end
						runTrack:Stop(0.1)
					end
				end

				-- atasco (SOLO en el suelo, fuera de la gracia de aterrizaje).
				-- [V29] SIN SALTOS DE MURO (orden de la dueña): se fuerza re-ruta
				-- YA y el lateral desencaja; si a los 4s sigue sin poder moverse,
				-- el truco de dios lo rescata (sin CD, sin reproches).
				if vel.Magnitude < 2 and decoyHum.MoveDirection.Magnitude > 0
					and not airborne and not inLandingGrace
					and humState ~= Enum.HumanoidStateType.Climbing then
					state.stuckTimer += dt
					if state.stuckTimer > 0.4 then
						state.lastPathTime = 0 -- fuerza recomputar la ruta YA
						navLastGoalPos = nil
					end
					if state.stuckTimer > 1.4 then
						-- lateral para salir de la esquina
						local side = math.random() > 0.5 and 1 or -1
						decoyHum:MoveTo(pos + (decoyRoot.CFrame.LookVector * -12) + (decoyRoot.CFrame.RightVector * (12 * side)))
						state.lastPathTime = 0
					end
				else
					state.stuckTimer = 0
				end
			end

			if isAttacking or isSpindashing then continue end

			-- ============ ESCALANDO TRUSS NATIVO: dejar que el motor termine ============
			-- [V28] en el servidor los truss del mapa son fantasma (CanCollide=false),
			-- esto solo pasa si alguno es sólido de verdad: no interferir.
			if decoyHum:GetState() == Enum.HumanoidStateType.Climbing then
				if runTrack.IsPlaying then runTrack:Stop(0.1) end
				if jumpTrack.IsPlaying then jumpTrack:Stop(0.1) end
				if fallTrack.IsPlaying then fallTrack:Stop(0.1) end
				continue
			end

			-- ============ EN EL AIRE: CERO INPUT (V26) ============
			-- Ni MoveTo ni saltos. La gravedad lo baja; al tocar suelo hay 1s
			-- de gracia y sigue. (Caídas de trampolín: el único "aire" que le
			-- queda ahora que no puede saltar.)
			if airborne then
				continue
			end

			-- [V27 TRAMPOLINES] sondeo de spring pisado: el Touched del root
			-- puede fallar (los pies tocan antes que la raíz). Radio corto para
			-- que solo rebote cuando lo pisa de verdad, no al pasar de largo.
			do
				local nearby = workspace:GetPartBoundsInRadius(pos, 4.5)
				for _, p in ipairs(nearby) do
					if p ~= decoyRoot and p:IsA("BasePart") and not p:IsDescendantOf(decoyClone) then
						if bounceFromSpring(p) then break end
					end
				end
			end

			-- ============ RETIRADA tras golpe grande (V24) ============
			if retreatCooldown <= 0 and nearestTarget and distToTarget < 34 and not state.isCloaked then
				local lastHitAt = decoyClone:GetAttribute("LastHitAt")
				local lastHitDamage = decoyClone:GetAttribute("LastHitDamage") or 0
				if lastHitAt and lastHitDamage >= RETREAT_THRESHOLD and (os.clock() - lastHitAt) < 1 then
					retreatCooldown = RETREAT_CD
					retreatUntil = now + 0.45
					local awayDir = Vector3.new(pos.X - nearestTarget.Position.X, 0, pos.Z - nearestTarget.Position.Z)
					if awayDir.Magnitude > 0.5 then awayDir = awayDir.Unit end
					local retreatVel = Instance.new("LinearVelocity")
					retreatVel.Name = "clonRetreat"
					retreatVel.Attachment0 = decoyRoot:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", decoyRoot)
					retreatVel.MaxAxesForce = Vector3.new(20000, 0, 20000)
					retreatVel.VectorVelocity = awayDir * 52
					retreatVel.Parent = decoyRoot
					Debris:AddItem(retreatVel, 0.4)
				end
			end
			if now < retreatUntil then continue end

			-- ============ ESQUIVA con memoria de windups (V22) ============
			local dodging = now < dodgeUntil
			if not dodging and dodgeCooldown <= 0 then
				local threatDir = nil
				for _, survivor in ipairs(CollectionService:GetTagged("alive")) do
					if not survivor:HasTag("exe") and not survivor:HasTag("dead") then
						local sRoot = survivor:FindFirstChild("HumanoidRootPart")
						if sRoot then
							if not sensedNow[survivor] then continue end
							local toMe = pos - sRoot.Position
							local flat = Vector3.new(toMe.X, 0, toMe.Z)
							local d = flat.Magnitude
							if d > 0.5 and d < 22 then
								local sVel = sRoot.AssemblyLinearVelocity
								local flatVel = Vector3.new(sVel.X, 0, sVel.Z)
								local closing = flatVel.Magnitude > 24 and flatVel:Dot(flat.Unit) > flatVel.Magnitude * 0.72
								local inMyFace = d < 8 and not survivor:HasTag("blocking")
								local windingUp = false
								for windupTag, windupRange in pairs(WINDUP_THREATS) do
									if d <= windupRange and survivor:HasTag(windupTag) then
										windingUp = true
										break
									end
								end
								if closing or inMyFace or windingUp then
									threatDir = flat.Unit
									break
								end
							end
						end
					end
				end
				if threatDir then
					local perp = Vector3.new(-threatDir.Z, 0, threatDir.X)
					local side = 1
					if workspace:Raycast(pos, perp * 9, rayParams) then side = -1 end
					local dodgeVel = Instance.new("LinearVelocity")
					dodgeVel.Name = "nextbotDodge"
					dodgeVel.Attachment0 = decoyRoot:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", decoyRoot)
					dodgeVel.MaxAxesForce = Vector3.new(20000, 0, 20000)
					dodgeVel.VectorVelocity = perp * (side * 58)
					dodgeVel.Parent = decoyRoot
					Debris:AddItem(dodgeVel, 0.28)
					local dodgeSfx = Instance.new("Sound", decoyRoot)
					dodgeSfx.SoundId = "rbxassetid://75419277489043"
					dodgeSfx.Volume = 0.8
					dodgeSfx:Play()
					Debris:AddItem(dodgeSfx, 1)
					dodgeCooldown = DODGE_CD
					dodgeUntil = now + 0.3
					dodging = true
				end
			end
			if dodging then continue end

			if nearestTarget then
				if nearestChar then
					table.insert(rayParams.FilterDescendantsInstances, nearestChar)
				end
				local canSee = not workspace:Raycast(pos, nearestTarget.Position - pos, rayParams)
				-- LOS de combate: en mapas con colinas el rayo raíz-a-raíz se
				-- cortaba con las lomas y el clon NUNCA golpeaba ni spindeaba.
				-- Tolerancia: rayo elevado + corredor corto.
				local liftedOrigin = pos + Vector3.new(0, 1.6, 0)
				local liftedClear = not workspace:Raycast(liftedOrigin, nearestTarget.Position + Vector3.new(0, 1.6, 0) - liftedOrigin, rayParams)
				local combatLOS = canSee or liftedClear or distToTarget <= 30

				local tVel = nearestTarget.AssemblyLinearVelocity
				local lastTargetVel = Vector3.new(tVel.X, 0, tVel.Z)

				local isGuarding = nearestChar and (nearestChar:HasTag("blocking") or nearestChar:HasTag("SlashCounterReady") or nearestChar:HasTag("thiefCounter"))
				local targetProtected = nearestChar and (nearestChar:HasTag("invincibility") or nearestChar:HasTag("iframes"))
				local targetHealing = nearestChar and nearestChar:HasTag("spellThiefHealing")

				local dy = nearestTarget.Position.Y - pos.Y

				-- ¿el target vuela? (trampolín/salto en el aire)
				local targetAir = false
				if nearestChar then
					local targetHum = nearestChar:FindFirstChildOfClass("Humanoid")
					if targetHum then
						local tst = targetHum:GetState()
						if tst == Enum.HumanoidStateType.Freefall or tst == Enum.HumanoidStateType.Jumping
							or targetHum.FloorMaterial == Enum.Material.Air then
							targetAir = true
						end
					end
				end
				-- la presa dejó de volar: cancelar la búsqueda de trampolín
				if not targetAir then
					springSeekUntil = 0
					springSeekPos = nil
				end

				-- [V26 CAZA AÉREA]: el target vuela alto -> NO perseguir el cielo
				-- ni spamear saltos: colocarse bajo su punto de aterrizaje y
				-- esperar armado. Cuando cae, el flujo normal lo recibe.
				if targetAir and dy > AIR_HOLD_DY then
					-- la presa rebotó: seguirla por el MISMO trampolín
					if now < springSeekUntil and springSeekPos then
						decoyHum:MoveTo(springSeekPos)
						continue
					end
					local dirToTarget = Vector3.new(nearestTarget.Position.X - pos.X, 0, nearestTarget.Position.Z - pos.Z)
					if dirToTarget.Magnitude > 1 and now > springSeekRetry then
						springSeekRetry = now + 1.2
						local sp = pickSpringNear(pos, SPRING_SEEK_RADIUS, dirToTarget.Unit)
						if sp then
							springSeekPos = sp
							springSeekUntil = now + 2.5
							decoyHum:MoveTo(springSeekPos)
							continue
						end
					end
					local predicted = nearestTarget.Position + tVel * 0.45
					local holdParams = RaycastParams.new()
					holdParams.FilterType = Enum.RaycastFilterType.Exclude
					holdParams.FilterDescendantsInstances = {decoyClone, nearestChar}
					-- [V30.1 FIX TECHO] la sonda nacía +30 por encima del punto
					-- predicho: con la presa volando en una parte alta nacía sobre
					-- el techo/losa del mapa y el clon caminaba hacia un punto
					-- IMPOSIBLE encima de todo. Sonda rasante: colocar al clon
					-- DEBAJO del punto de aterrizaje, como manda el diseño
					-- ("colocarse bajo su punto de aterrizaje y esperar armado");
					-- cualquier superficie por encima del punto es techo, no meta.
					local ground = workspace:Raycast(predicted + Vector3.new(0, 1.5, 0), Vector3.new(0, -231.5, 0), holdParams)
					if ground then
						local holdPos = ground.Position
						local flatHold = Vector3.new(holdPos.X - pos.X, 0, holdPos.Z - pos.Z)
						if flatHold.Magnitude > 5 then
							decoyHum:MoveTo(holdPos)
						else
							decoyHum:MoveTo(pos)
							decoyRoot.CFrame = CFrame.lookAt(pos, Vector3.new(nearestTarget.Position.X, pos.Y, nearestTarget.Position.Z))
						end
					end
					continue
				end

				-- ============ [V29] TRUCO DE DIOS: SIN CD, SIN LÍMITE ============
				-- Pedido textual: "lo del truco de dios lo usará cuando pase más
				-- de 4 seg sin objetivo o sin poder alcanzarlo (sin reproches).
				-- Esa habilidad ya no tendrá CD". Dispara si:
				--   * 4s sin poder acercarse a ninguna presa (fuera del rango de
				--     caza y sin progreso real de distancia), o
				--   * 4s clavado sin poder moverse.
				-- Aparece DETRÁS de una presa AL AZAR — igual que el teleport
				-- del EXE real (others.teleport elige superviviente random). Al
				-- llegar, el spindash queda LISTO (forceEndCooldown del real).
				-- [V30] cambios de la dueña: (a) aparece sobre la presa MÁS
				-- CERCANA, la que está cazando ("el más cercano puede
				-- perseguirlo"), no una al azar; (b) ya NO espera a
				-- revelarse: si lleva 4s sin alcanzarla dispara aunque esté
				-- invisible de viaje (antes el cloak le comía el disparo y
				-- "el truco no aparecía").
				if not state.isTeleporting
					and (huntStall >= GOD_TRICK_DELAY or state.stuckTimer >= GOD_TRICK_DELAY) then
					local preyRoot = nearestTarget or pickRandomPreyRoot()
					huntStall = 0
					state.stuckTimer = 0
					if preyRoot then
						if state.isCloaked then revealClon(state) end
						startTeleportRitual(state, preyRoot, nil, nil)
						continue
					end
				end

				-- revelado: la presa lo nota, caduca el acecho o se acercó
				-- de más (en modo VIAJE se revela antes, al entrar en rango)
				if state.isCloaked and (targetNoticed or now > state.invisUntil
					or distToTarget <= (state.cloakTravel and INVIS_TRAVEL_REVEAL or 14)) then
					revealClon(state)
				end

				-- INVISIBILIDAD DE VIAJE: lejos de la presa -> invisible con
				-- turbo para cruzar el mapa rápido. Se revela al acercarse.
				if not state.isCloaked and state.invisibilityCooldown <= 0
					and distToTarget > INVIS_TRAVEL_DIST and not state.isTeleporting then
					cloakClon(INVIS_DURATION, state, true)
				end
				local ambushActive = canSee and not targetNoticed and not targetProtected and not isGuarding and distToTarget <= 60
				if ambushActive and distToTarget > 14 then
					if not state.isCloaked and state.invisibilityCooldown <= 0 and distToTarget > 30 then
						cloakClon(INVIS_DURATION, state, false)
					end
				end

				-- predicción de interceptación (recorta esquinas)
				local goal = nearestTarget.Position
				if lastTargetVel.Magnitude > 4 then
					local lead = math.clamp(distToTarget / 55, 0.15, 1.1)
					local predictedGoal = nearestTarget.Position + lastTargetVel * lead
					local floorOK = workspace:Raycast(predictedGoal + Vector3.new(0, 10, 0), Vector3.new(0, -35, 0), rayParams)
					if floorOK then goal = predictedGoal end
				end
				if ambushActive and distToTarget > 14 then
					local lead = math.clamp(distToTarget / 40, 0.3, 1.5)
					local stalkGoal = nearestTarget.Position + lastTargetVel * lead - (nearestTarget.CFrame.LookVector * 7)
					-- [V30.1 FIX TECHO] la sonda +12 podía clavar la meta en la cara
					-- superior de un techo/losa baja (el clon empujaba la pared sin
					-- llegar nunca). Sonda rasante: la meta de acecho queda al nivel
					-- de la presa o debajo, jamás encima de una losa. Mismo alcance
					-- inferior que la sonda vieja (-23 bajo el punto).
					local stalkFloor = workspace:Raycast(stalkGoal + Vector3.new(0, 1.5, 0), Vector3.new(0, -24.5, 0), rayParams)
					if stalkFloor then
						goal = stalkFloor.Position + Vector3.new(0, 1, 0)
					end
				end

				-- rango del spindash (con la cura interrumpida y la guardia)
				local spinMin, spinMax = SPINDASH_MIN, SPINDASH_MAX
				if targetHealing then spinMax = 90 end
				if isGuarding then spinMin, spinMax = 8, 45 end
				local spinInRange = distToTarget >= spinMin and distToTarget <= spinMax

				-- A) MELEE (V22/V25) — [V29] CD real del exe: 0.7s (era 1.0)
				if distToTarget <= MELEE_RANGE and dy < 6 and attackCooldown <= 0 and not isGuarding
					and not targetProtected and not state.isCloaked and combatLOS then
					isAttacking = true
					decoyHum:MoveTo(decoyRoot.Position)
					decoyRoot.CFrame = CFrame.lookAt(decoyRoot.Position, Vector3.new(nearestTarget.Position.X, decoyRoot.Position.Y, nearestTarget.Position.Z))

					runTrack:Stop(0.1); idleTrack:Stop(0.1)
					atkTrack:Play(0.1, nil, 2)

					local meleeTarget = nearestTarget
					local hitConnection
					hitConnection = atkTrack:GetMarkerReachedSignal("charged"):Connect(function()
						hitConnection:Disconnect()
						if not decoyClone or not decoyClone.Parent or decoyHum.Health <= 0 or isCCedNow() then return end
						if not meleeTarget or not meleeTarget.Parent then return end

						local swingSfx = Instance.new("Sound", decoyRoot); swingSfx.SoundId = "rbxassetid://9113225979"; swingSfx.Volume = 2; swingSfx:Play(); Debris:AddItem(swingSfx, 1)

						local lungeVel = Instance.new("LinearVelocity", decoyRoot)
						lungeVel.Name = "nextbotLunge"
						lungeVel.Attachment0 = decoyRoot:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", decoyRoot)
						lungeVel.MaxAxesForce = Vector3.new(20000, 0, 20000)
						lungeVel.VectorVelocity = decoyRoot.CFrame.LookVector * 45
						Debris:AddItem(lungeVel, 0.2)

						local hitDist = (meleeTarget.Position - decoyRoot.Position).Magnitude
						if hitDist <= 15 then
							local targetChar = meleeTarget.Parent
							local targetPlayer = Players:GetPlayerFromCharacter(targetChar)

							if targetChar and targetChar:HasTag("blocking") then
								-- [V22] fiel al EXE real: el bloqueo lo contrarresta
								targetChar:RemoveTag("blocking")
								if targetPlayer then
									soundEffects.playSound(targetPlayer, "blocked")
									soundEffects.playSound(targetPlayer, "secondaryBlocked")
									replication.handleReplication(targetPlayer, "hardBlock")
									local awayFromMe = (meleeTarget.Position - decoyRoot.Position).Unit
									stunning.ApplyStun(targetPlayer, 1.5, decoyClone, { vector = awayFromMe * 45, duration = 1.5, power = Vector3.new(30000, 0, 30000) })
								end
								decoyClone:SetAttribute("IsStunned", true)
								task.delay(2.55, function()
									if decoyClone and decoyClone.Parent then
										decoyClone:SetAttribute("IsStunned", nil)
									end
								end)
								local counterDir = decoyRoot.Position - meleeTarget.Position
								if counterDir.Magnitude > 0.1 then counterDir = counterDir.Unit end
								local counterVel = Instance.new("LinearVelocity", decoyRoot)
								counterVel.Name = "knockback"
								counterVel.Attachment0 = decoyRoot:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", decoyRoot)
								counterVel.MaxAxesForce = Vector3.new(30000, 0, 30000)
								counterVel.VectorVelocity = counterDir * 45 + Vector3.new(0, 10, 0)
								Debris:AddItem(counterVel, 1.5)
								soundEffects.playSound(decoyClone, "stun")
							elseif targetPlayer and not targetChar:HasTag("invincibility") then
								local displayPlayer = displayPlayers:FindFirstChild(targetPlayer.Name)
								if displayPlayer then
									local remainingDamage = 5
									local healthValue = displayPlayer:FindFirstChild("health")
									local evasionMeter = displayPlayer:FindFirstChild("evasionMeter")

									if evasionMeter and evasionMeter.Value > 0 then
										local absorb = math.min(evasionMeter.Value, remainingDamage)
										evasionMeter.Value -= absorb; remainingDamage -= absorb
									end

									if remainingDamage > 0 and healthValue then
										local temp = healthValue:GetAttribute("temporalHealth") or 0
										if temp > 0 then
											local absorb2 = math.min(temp, remainingDamage)
											healthValue:SetAttribute("temporalHealth", temp - absorb2); remainingDamage -= absorb2
										end
										if remainingDamage > 0 then
											replication.handleReplication(targetPlayer, "setHurtFrame")
											replication.handleReplication(nil, "bloodyHitParticles", meleeTarget.Parent)
											healthValue.Value = math.max(0, healthValue.Value - remainingDamage)
										end
									end
								end

								local targetGui = targetPlayer:FindFirstChild("PlayerGui")
								local statsConfig = targetGui and targetGui:FindFirstChild("stats")
								if statsConfig then
									local baseWalk = statsConfig:GetAttribute("walkingSpeed") or 16
									local baseRun = statsConfig:GetAttribute("runningSpeed") or 30
									guiModule.changePlayerStats(targetPlayer, { walkingSpeed = baseWalk + 6, runningSpeed = baseRun + 15 })
									task.delay(1.5, function()
										if targetPlayer and targetPlayer.Parent then
											local liveStats = targetPlayer:FindFirstChild("PlayerGui") and targetPlayer.PlayerGui:FindFirstChild("stats")
											if liveStats then
												local currentWalk = liveStats:GetAttribute("walkingSpeed") or 22
												local currentRun = liveStats:GetAttribute("runningSpeed") or 45
												guiModule.changePlayerStats(targetPlayer, {
													walkingSpeed = math.max(16, currentWalk - 6),
													runningSpeed = math.max(30, currentRun - 15)
												})
											end
										end
									end)
								end

								local dir = (meleeTarget.Position - decoyRoot.Position).Unit
								soundEffects.playSound(targetPlayer, "hit")
								-- [V29] contacto de caza logrado: el reloj del truco
								-- de dios se resetea (SÍ está alcanzando a la presa)
								huntStall = 0
								huntSampleDist = (meleeTarget.Position - decoyRoot.Position).Magnitude
								if math.random(1, 100) <= STUN_ON_HIT_PERCENT then
									-- 15% de aturdir a quien golpee (pedido de la dueña)
									stunning.ApplyStun(targetPlayer, 1.5, decoyClone, { vector = dir * 30 + Vector3.new(0, 10, 0), duration = 0.35 })
									soundEffects.playSound(targetPlayer, "stun")
								else
									-- 85%: solo empujón suave, sin aturdir
									local pushVel = Instance.new("LinearVelocity", meleeTarget)
									pushVel.Name = "knockback"
									pushVel.Attachment0 = meleeTarget:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", meleeTarget)
									pushVel.ForceLimitMode = Enum.ForceLimitMode.PerAxis
									pushVel.MaxAxesForce = Vector3.new(20000, 0, 20000)
									pushVel.VectorVelocity = dir * 24 + Vector3.new(0, 8, 0)
									Debris:AddItem(pushVel, 0.25)
								end
							end
						end
					end)

					local endConn
					endConn = atkTrack.Stopped:Connect(function()
						endConn:Disconnect()
						isAttacking = false; attackCooldown = MELEE_CD
					end)

				-- B) SPINDASH [V30]: IMPULSO (redefinido por la dueña)
				--    * "y cargará por 2 seg": 2s girando en el sitio con sus
				--      machacones (arranca a 20, +12 por uno, tope 130)
				--    * "hacia adelante por 2 seg": embestida RECTA de 2s
				--      exactos a velocidad CONSTANTE (sin decaimiento: no es
				--      un movimiento que se controle, es un impulso)
				--    * choque de pared: rebote a -90 + sonido de colisión (real)
				--    * daño 5 por golpe y re-golpe cada 0.6s
				--    * CD de 21s (cooldownNames[9] del exe real) contado DESDE
				--      EL FIN de la embestida, y el truco de dios se lo resetea
				--      (igual que el forceEndCooldown del teleport real)
				elseif not isAirborneNow() and combatLOS and state.spindashCooldown <= 0
					and not targetProtected
					and not (ambushActive and distToTarget > 45) and spinInRange then
					isSpindashing = true
					state.spindashCooldown = math.huge -- bloqueado hasta que TERMINE (abajo va el CD real)
					if state.isCloaked then revealClon(state) end -- apertura desde la nada
					decoyHum:MoveTo(decoyRoot.Position)
					decoyRoot.CFrame = CFrame.lookAt(decoyRoot.Position, Vector3.new(nearestTarget.Position.X, decoyRoot.Position.Y, nearestTarget.Position.Z))

					runTrack:Stop(0.1); idleTrack:Stop(0.1)
					spindashTrack:Play(0.1, nil, 1)

					local spinTarget = nearestTarget
					local spinChargePulses = math.floor(SPINDASH_WINDUP / SPINDASH_CHARGE_EVERY)

					-- "machacar espacio": pulsos de carga con su sonido, como el jugador real
					task.spawn(function()
						for _ = 1, spinChargePulses do
							task.wait(SPINDASH_CHARGE_EVERY)
							if not isSpindashing or not decoyClone.Parent or decoyHum.Health <= 0 then return end
							local pulseSfx = Instance.new("Sound", decoyRoot)
							pulseSfx.SoundId = "rbxassetid://75419277489043"
							pulseSfx.Volume = 1
							pulseSfx:Play()
							Debris:AddItem(pulseSfx, 1)
						end
					end)

					task.delay(SPINDASH_WINDUP, function()
						-- liberar SIEMPRE el estado si CC/muerte/aire (fix V25) o si
						-- la carga ya fue cancelada por otro motivo (embestida fantasma).
						-- El cancel real también pone el CD: aquí igual.
						if not isSpindashing or not decoyClone or not decoyClone.Parent
							or decoyHum.Health <= 0 or isCCedNow() or isAirborneNow() then
							isSpindashing = false
							if spindashTrack.IsPlaying then spindashTrack:Stop(0.2) end
							state.spindashCooldown = SPINDASH_CD
							return
						end
						local dropSfx = Instance.new("Sound", decoyRoot); dropSfx.SoundId = "rbxassetid://75419277489043"; dropSfx.Volume = 1.5; dropSfx:Play(); Debris:AddItem(dropSfx, 2)

						local spinVel = Instance.new("LinearVelocity", decoyRoot)
						if spinTarget and spinTarget.Parent then
							decoyRoot.CFrame = CFrame.lookAt(decoyRoot.Position, Vector3.new(spinTarget.Position.X, decoyRoot.Position.Y, spinTarget.Position.Z))
						end
						spinVel.Name = "nextbotSpindash"
						spinVel.Attachment0 = decoyRoot:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", decoyRoot)
						spinVel.MaxAxesForce = Vector3.new(20000, 0, 20000)

						-- velocidad de carga: 20 + 12 por machacón (tope 130), como el real
						local spinSpeed = math.min(SPINDASH_BASE_SPEED + SPINDASH_CHARGE_STEP * spinChargePulses, SPINDASH_MAX_SPEED)
						spinVel.VectorVelocity = decoyRoot.CFrame.LookVector * spinSpeed
						spindashTrack:AdjustSpeed(math.max(0.3, spinSpeed / 40))

						-- filtro de pared igual al cliente real: propio + morphed + turret
						local wallParams = RaycastParams.new()
						wallParams.FilterType = Enum.RaycastFilterType.Exclude
						local wallFilter = {decoyClone}
						for _, m in ipairs(CollectionService:GetTagged("morphed")) do table.insert(wallFilter, m) end
						for _, t in ipairs(CollectionService:GetTagged("turret")) do table.insert(wallFilter, t) end
						wallParams.FilterDescendantsInstances = wallFilter

						local spinActive = true
						local hitPlayers = {}
						local spinLoop = nil

						local function endSpin()
							if not spinActive then return end
							spinActive = false
							if spinVel.Parent then spinVel:Destroy() end
							if spinLoop then spinLoop:Disconnect(); spinLoop = nil end
							isSpindashing = false
							if spindashTrack.IsPlaying then spindashTrack:Stop(0.2) end
							-- [V29] CD real: 21s DESDE EL FIN de la embestida
							state.spindashCooldown = SPINDASH_CD
						end

						local spinT0 = tick()
						spinLoop = RunService.Heartbeat:Connect(function()
							if not spinVel.Parent or isCCedNow() or not decoyClone.Parent or decoyHum.Health <= 0 then
								endSpin()
								return
							end

							local tNow = tick()
							-- [V30] IMPULSO: velocidad CONSTANTE durante los 2s (el
							-- decaimiento se eliminó: "es técnicamente un impulso
							-- hacia adelante por 2 seg", no un movimiento controlado).
							-- Solo cortan el muro, el CC o el propio tiempo.
							if tNow - spinT0 >= SPINDASH_DASH_TIME then
								endSpin()
								return
							end
							-- choque de pared (rayo 1.5 al frente, como el cliente real):
							-- rebote a -90 + sonido de colisión + fin (el NPC re-ruta limpio)
							local wallHit = workspace:Raycast(decoyRoot.Position, decoyRoot.CFrame.LookVector * 1.5, wallParams)
							if wallHit and wallHit.Instance and wallHit.Instance.Transparency ~= 1 then
								local knockVel = Instance.new("LinearVelocity", decoyRoot)
								knockVel.Name = "knockback"
								knockVel.Attachment0 = decoyRoot:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", decoyRoot)
								knockVel.MaxAxesForce = Vector3.new(20000, 0, 20000)
								knockVel.VectorVelocity = -decoyRoot.CFrame.LookVector * SPINDASH_WALL_KB
								Debris:AddItem(knockVel, 0.2)
								local colSfx = Instance.new("Sound", decoyRoot) -- mismo id y volumen del spindashCollision real
								colSfx.SoundId = "rbxassetid://75419277489043"
								colSfx.Volume = 0.65
								colSfx:Play()
								Debris:AddItem(colSfx, 2)
								endSpin()
								return
							end

							-- golpes (daño 5 real, re-golpe 0.6s real)
							local parts = workspace:GetPartBoundsInRadius(decoyRoot.Position, 6)
							for _, p in ipairs(parts) do
								local hitChar = p.Parent
								if hitChar and hitChar:IsA("Model") and not hitChar:HasTag("exe") then
									local targetPlayer = Players:GetPlayerFromCharacter(hitChar)
									if targetPlayer and not hitChar:HasTag("invincibility") then
										if not hitPlayers[targetPlayer] or (tick() - hitPlayers[targetPlayer] >= SPINDASH_REHIT) then
											hitPlayers[targetPlayer] = tick()
											if hitChar:HasTag("blocking") then
												-- el bloqueo contrarresta el spin (como al EXE real)
												hitChar:RemoveTag("blocking")
												soundEffects.playSound(targetPlayer, "blocked")
												soundEffects.playSound(targetPlayer, "secondaryBlocked")
												replication.handleReplication(targetPlayer, "hardBlock")
												local blastDir = hitChar:GetPivot().Position - decoyRoot.Position
												if blastDir.Magnitude > 0.1 then blastDir = blastDir.Unit end
												stunning.ApplyStun(targetPlayer, 1.5, decoyClone, { vector = blastDir * 45, duration = 1.5, power = Vector3.new(30000, 0, 30000) })
												decoyClone:SetAttribute("IsStunned", true)
												task.delay(2.55, function()
													if decoyClone and decoyClone.Parent then
														decoyClone:SetAttribute("IsStunned", nil)
													end
												end)
												local recoilDir = decoyRoot.Position - hitChar:GetPivot().Position
												if recoilDir.Magnitude > 0.1 then recoilDir = recoilDir.Unit end
												local recoilVel = Instance.new("LinearVelocity", decoyRoot)
												recoilVel.Name = "knockback"
												recoilVel.Attachment0 = decoyRoot:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", decoyRoot)
												recoilVel.MaxAxesForce = Vector3.new(30000, 0, 30000)
												recoilVel.VectorVelocity = recoilDir * 45 + Vector3.new(0, 10, 0)
												Debris:AddItem(recoilVel, 1.5)
												soundEffects.playSound(decoyClone, "stun")
												endSpin()
												return
											end

											local displayPlayer = displayPlayers:FindFirstChild(targetPlayer.Name)
											if displayPlayer then
												local remainingDamage = SPINDASH_DAMAGE
												local hp = displayPlayer:FindFirstChild("health")
												local eva = displayPlayer:FindFirstChild("evasionMeter")

												if eva and eva.Value > 0 then
													local absorb3 = math.min(eva.Value, remainingDamage)
													eva.Value -= absorb3; remainingDamage -= absorb3
												end

												if remainingDamage > 0 and hp then
													local temp = hp:GetAttribute("temporalHealth") or 0
													if temp > 0 then
														local absorb4 = math.min(temp, remainingDamage)
														hp:SetAttribute("temporalHealth", temp - absorb4); remainingDamage -= absorb4
													end
													if remainingDamage > 0 then
														hp.Value = math.max(0, hp.Value - remainingDamage)
														replication.handleReplication(targetPlayer, "setHurtFrame")
														replication.handleReplication(nil, "bloodyHitParticles", hitChar)
													end
												end
											end

											local kbDir = (hitChar:GetPivot().Position - decoyRoot.Position).Unit
											soundEffects.playSound(targetPlayer, "hit")
											-- [V29] contacto de caza logrado: reloj del truco de dios a 0
											huntStall = 0
											if math.random(1, 100) <= STUN_ON_HIT_PERCENT then
												-- 15% de aturdir a quien golpee (pedido de la dueña)
												stunning.ApplyStun(targetPlayer, 1.5, decoyClone, { vector = kbDir * 40 + Vector3.new(0, 15, 0), duration = 0.5 })
												soundEffects.playSound(targetPlayer, "stun")
											else
												-- 85%: solo empujón suave, sin aturdir
												local spinRoot = hitChar:FindFirstChild("HumanoidRootPart")
												if spinRoot and spinRoot:IsA("BasePart") then
													local pushVel = Instance.new("LinearVelocity", spinRoot)
													pushVel.Name = "knockback"
													pushVel.Attachment0 = spinRoot:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", spinRoot)
													pushVel.ForceLimitMode = Enum.ForceLimitMode.PerAxis
													pushVel.MaxAxesForce = Vector3.new(20000, 0, 20000)
													pushVel.VectorVelocity = kbDir * 26 + Vector3.new(0, 12, 0)
													Debris:AddItem(pushVel, 0.3)
												end
											end
										end
									end
								end
							end
						end)
					end)

				-- A2) ORBIT táctico: guardia arriba o melee en CD (V22)
				elseif (distToTarget <= 18 or targetProtected) and dy < LADDER_TRIGGER_DY and not (ambushActive and distToTarget > 14) then
					local toT = nearestTarget.Position - pos
					local flatT = Vector3.new(toT.X, 0, toT.Z)
					if flatT.Magnitude > 0.5 then
						local tangent = Vector3.new(-flatT.Unit.Z, 0, flatT.Unit.X) * (math.random() > 0.5 and 1 or -1)
						decoyHum:MoveTo(nearestTarget.Position - (nearestTarget.CFrame.LookVector * 7) + tangent * 5)
					end

				-- C) NAVEGACIÓN: truss comprometido -> directa -> PATH SERVICE
				else
					-- escalera comprometida (V25->V28): caminar a la base y SUBIR de verdad
					if committedLadderRec and (not committedLadderRec.inst.Parent or dy < 1) then
						committedLadderRec = nil -- la presa bajó o la escalera se fue
					end
					if committedLadderRec and now > ladderCommitUntil then
						committedLadderRec = nil -- no llegó a tiempo: seguir con la caza
					end
					if committedLadderRec then
						local flatToBase = Vector3.new(committedLadderRec.basePos.X - pos.X, 0, committedLadderRec.basePos.Z - pos.Z)
						if flatToBase.Magnitude <= LADDER_REACH and pos.Y < committedLadderRec.topPos.Y - 2 then
							-- llegó a la base: AGARRARSE y subir (motor de ascenso V28)
							local climbingNow = committedLadderRec
							committedLadderRec = nil
							ladderRestPath = climbingNow.inst:GetFullName()
							ladderRestUntil = now + LADDER_REST
							startManualClimb(climbingNow)
						else
							decoyHum:MoveTo(committedLadderRec.basePos)
						end
					else
						local ladderCommitted = false
						-- escaleras proactivas (V28): la presa subió y el clon no gana
						-- altura -> tomar la escalera que llega a su nivel, como el exe
						if dy > LADDER_TRIGGER_DY and now - ladderPulse > 1.2 and heightStall > LADDER_STALL then
							local rec = pickLadderRecord(pos, nearestTarget.Position)
							if rec and not (ladderRestPath == rec.inst:GetFullName() and now < ladderRestUntil) then
								ladderPulse = now
								committedLadderRec = rec
								ladderCommitUntil = now + 6
								decoyHum:MoveTo(rec.basePos)
								ladderCommitted = true
							end
						end
						if not ladderCommitted then
							if canSee and math.abs(dy) < 5 then
								-- persecución directa con interceptación
								-- [V29] sin salto de obstáculos (PROHIBIDO SALTAR): si el
								-- directo se topo con un muro, el atasco re-ruta al instante
								decoyHum:MoveTo(goal)
							else
								-- [V29] PATH SERVICE ESPECIAL (rutas parciales + suavizado
								-- + re-ruta + PLAN B escaleras, todo en un solo motor)
								navigateTowards(pos, goal, nearestTarget.Position, dy)
							end
						end
					end
				end
			else
				-- ============ [V29] LIBRE ALBEDRÍO CON PATHFINDING DE VERDAD ============
				-- Sin presas vivas: patrulla el mapa entero. El viejo fallaba en
				-- silencio (meta descartada + pasitos al azar = "no puede moverse");
				-- ahora: puntos validados con doble sonda, el mismo motor de rutas
				-- de la caza, re-ruta al estancarse y rescate del truco de dios a
				-- los 4s si no puede avanzar. NUNCA quieto (regla de oro).
				if not roamGoal or (Vector3.new(roamGoal.X - pos.X, 0, roamGoal.Z - pos.Z).Magnitude < 10) then
					roamGoal = nil
					if now - roamPulse > 0.8 then
						roamPulse = now
						local hot = pickHotCell(routeHeat, pos)
						if hot and math.random() < 0.5 then
							roamGoal = Vector3.new(hot.x, hot.y, hot.z)
							roamStall = 0
							roamSampleDist = math.huge
						else
							for _ = 1, 10 do
								local ang = math.random() * math.pi * 2
								local radius = math.random(ROAM_MIN, ROAM_MAX)
								local cand = pos + Vector3.new(math.cos(ang) * radius, 0, math.sin(ang) * radius)
								-- [V29] doble sonda de suelo: antes la sonda única fallaba
								-- bajo techos/cuestas y el punto se descartaba sin motivo
								local land = standableNear(cand)
								if land then
									roamGoal = land
									roamStall = 0
									roamSampleDist = math.huge
									break
								end
							end
						end
					end
				end
				if roamGoal then
					-- ¿avanza de verdad hacia la meta? (muestreo cada 1.5s)
					local flatRoam = Vector3.new(roamGoal.X - pos.X, 0, roamGoal.Z - pos.Z).Magnitude
					if now - roamSampleT >= ROAM_STALL_WINDOW then
						local window = roamSampleT > 0 and (now - roamSampleT) or ROAM_STALL_WINDOW
						if flatRoam < roamSampleDist - 4 then
							roamStall = 0 -- sí avanza
						else
							roamStall += window
						end
						roamSampleDist = flatRoam
						roamSampleT = now
					end
					-- [V29] rescate sin reproches: 4s sin avanzar o atascado ->
					-- truco de dios a un punto fresco y válido (sin CD)
					if roamStall >= GOD_TRICK_DELAY or state.stuckTimer >= GOD_TRICK_DELAY then
						roamStall = 0
						state.stuckTimer = 0
						roamGoal = nil
						state.waypoints = nil
						local rescue = nil
						for _ = 1, 12 do
							local ang = math.random() * math.pi * 2
							local radius = math.random(40, 90)
							rescue = standableNear(pos + Vector3.new(math.cos(ang) * radius, 0, math.sin(ang) * radius))
							if rescue then break end
						end
						if rescue then
							startTeleportRitual(state, nil, rescue, nil)
							continue
						end
					end
					-- atasco corto: soltar la meta y re-ruta (sin llegar al rescate)
					if state.stuckTimer > 1.5 then
						roamGoal = nil
						state.stuckTimer = 0
						state.lastPathTime = 0
					end
					if roamGoal then
						navigateTowards(pos, roamGoal, nil, nil)
					end
				else
					-- sin meta posible todavía: caminar hacia delante (nunca quieto)
					decoyHum:MoveTo(pos + decoyRoot.CFrame.LookVector * 12)
				end
			end
		end
		decoyHum.Health = 0
	end)

	-- ---------- MUERTE LIGERA (V22: cero lag) + limpieza ----------
	local healthConnection
	healthConnection = decoyHum.HealthChanged:Connect(function(newHealth)
		if newHealth <= 0 then
			if healthConnection then healthConnection:Disconnect() end
			stopManualClimb(true) -- [V28] jamás un cadáver anclado en la escalera
			if coroutine.status(aiThread) == "suspended" then
				task.cancel(aiThread)
			end
			idleTrack:Stop(); runTrack:Stop(); atkTrack:Stop(); jumpTrack:Stop(); spindashTrack:Stop(); fallTrack:Stop()

			-- el cadáver no puede quedar invisible ni con tags del EXE
			if decoyClone:HasTag("invisible") then decoyClone:RemoveTag("invisible") end
			if decoyClone:HasTag("canIndicate") then decoyClone:RemoveTag("canIndicate") end
			setCharacterPartsTransparency(decoyClone, 0, 1)

			decoyRoot.CanTouch = false
			decoyHum.AutoRotate = false

			local stunVel = Instance.new("LinearVelocity", decoyRoot)
			stunVel.Attachment0 = decoyRoot:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", decoyRoot)
			stunVel.MaxAxesForce = Vector3.new(30000, 0, 30000)
			stunVel.VectorVelocity = -decoyRoot.CFrame.LookVector * 40 + Vector3.new(0, 10, 0)
			Debris:AddItem(stunVel, 0.4)

			stunTrack:Play(0.1)
			replication.handleReplication(nil, "bloodyHitParticles", decoyClone)
			soundEffects.playSound(decoyClone, "stun")

			cooldowns.createCooldown(ownerPlayer, "sonicExeDecoyCooldown", 25)

			Debris:AddItem(decoyClone, 1.0)
		end
	end)

	decoyClone.Destroying:Connect(function()
		if healthConnection and healthConnection.Connected then healthConnection:Disconnect() end
		stopManualClimb(true) -- [V28] limpieza total al destruirse
		if coroutine.status(aiThread) == "suspended" then task.cancel(aiThread) end
	end)
end

return DecoyAI
