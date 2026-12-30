-- ============================================================================
-- StandPowers.luau — [S60 · rework del sistema de STANDS (pedido de la duena)]
-- Motor compartido de los stands (The World / King Crimson / GER) para los dos
-- caminos del juego: el stand PRESTADO (StandShareSystem) y el poder propio de
-- Amy Prime (TheWorldSystem / KingCrimsonServer / RequiemSystem).
--
--   1. DUENA + OPCIONES: solo AmyRose_Dm0 controla los stands; sus opciones
--      viven en atributos de ReplicatedStorage (StandOpt_<nombre>) para que el
--      panel las lea sin remotes y todas las servidores coincidan.
--   2. THE WORLD = detencion TOTAL: personajes, fisicas, proyectiles (los que
--      mueven scripts quedan clavados), animaciones, SONIDOS (menos la musica),
--      particulas, stuns y el tiempo de la partida. La duena elige si quiere
--      ser congelada cuando es EXE.
--   3. KING CRIMSON "nota falsa": durante el tiempo borrado Amy es un FANTASMA
--      (tag KCPhantom): nada real entra; los golpes se registran y se muestran
--      como ilusion (particulas + barra que baja hasta 0 + fantasma caido) y al
--      terminar todo vuelve a como estaba.
--   4. GER: el contraataque (Return to Zero) rebobina al EXE, lo aturde y le
--      devuelve el dano que iba a hacer (ignora anti-aturdimiento e i-frames);
--      el GER completo rebobina la partida (posiciones, barras, cooldowns,
--      stuns, proyectiles) los segundos que la duena elija.
-- Modulo nuevo: ServerScriptService > game > misc > StandPowers (ModuleScript).
-- ============================================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")
local DataStoreService = game:GetService("DataStoreService")

local gameFolder = ServerScriptService:WaitForChild("game")
local stunning = require(gameFolder:WaitForChild("stunning"))

local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local ingameTimer = settingsDisplay:WaitForChild("ingameTimer")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local remotes = ReplicatedStorage:WaitForChild("remotes")

local StandPowers = {}

local phantoms: { [Player]: any } = {} -- seccion 3 (declarado aqui: PlayerRemoving lo usa)

-- ===========================================================================
-- 1 · DUENA Y OPCIONES
-- ===========================================================================
local DUENA_USER_ID = 9052988857
local DUENA_NAME = "AmyRose_Dm0"

function StandPowers.isOwner(player: Player?): boolean
	return player ~= nil and (player.UserId == DUENA_USER_ID or player.Name == DUENA_NAME)
end

-- nombre -> { default, kind = "bool" | "number" | "choice", choices?, min?, max? }
local OPTION_META = {
	-- The World
	FreezeOwnerAsExe = { default = true, kind = "bool" },     -- congelar a la duena cuando es EXE
	StopMatchTimer = { default = true, kind = "bool" },       -- detener el tiempo de la partida
	StopSounds = { default = true, kind = "bool" },          -- detener los sonidos (no la musica)
	StopMusic = { default = false, kind = "bool" },          -- detener tambien la musica
	StopParticles = { default = true, kind = "bool" },       -- detener las particulas
	StopProjectiles = { default = true, kind = "bool" },     -- clavar los proyectiles
	-- GER completo (retroceso)
	RewindPositions = { default = true, kind = "bool" },
	RewindHealth = { default = true, kind = "bool" },
	RewindCooldowns = { default = true, kind = "bool" },
	RewindStuns = { default = true, kind = "bool" },
	RewindObjects = { default = true, kind = "bool" },
	RewindSeconds = { default = 5, kind = "number", min = 1, max = 10 },
	GerCounterMode = { default = "reflect", kind = "choice", choices = { reflect = true, fixed = true } },
	GerCounterFixed = { default = 25, kind = "number", min = 1, max = 100 },
	GerFullOnCounter = { default = true, kind = "bool" },    -- [S61] el Return to Zero rebobina la partida
	GerFullManual = { default = true, kind = "bool" },       -- el disparo manual hace el retroceso completo
}

local optionValues: { [string]: any } = {}
local optionDs = nil
pcall(function() optionDs = DataStoreService:GetDataStore("GlobalStandsRegistry_V2") end)

local function normalizeOption(name: string, value: any): any
	local meta = OPTION_META[name]
	if not meta then return nil end
	if meta.kind == "bool" then
		return value == true
	elseif meta.kind == "number" then
		if type(value) ~= "number" or value ~= value then return meta.default end
		return math.clamp(value, meta.min, meta.max)
	elseif meta.kind == "choice" then
		if type(value) == "string" and meta.choices[value] then return value end
		return meta.default
	end
	return meta.default
end

local function writeOption(name: string, value: any)
	optionValues[name] = value
	ReplicatedStorage:SetAttribute("StandOpt_" .. name, value)
end

for name, meta in pairs(OPTION_META) do
	writeOption(name, meta.default)
end

do
	-- opciones guardadas (la nube del registro de stands, clave propia)
	local ok, saved = pcall(function() return optionDs and optionDs:GetAsync("_Options") or nil end)
	if ok and type(saved) == "table" then
		for name in pairs(OPTION_META) do
			if saved[name] ~= nil then
				writeOption(name, normalizeOption(name, saved[name]))
			end
		end
	end
end

function StandPowers.getOption(name: string): any
	local value = optionValues[name]
	if value == nil then value = normalizeOption(name, nil) end
	return value
end

function StandPowers.setOption(name: string, value: any): boolean
	local meta = OPTION_META[name]
	if not meta then return false end
	local normalized = normalizeOption(name, value)
	if normalized == nil then return false end
	writeOption(name, normalized)
	pcall(function()
		if optionDs then optionDs:UpdateAsync("_Options", function(old)
			local data = type(old) == "table" and old or {}
			data[name] = normalized
			return data
		end) end
	end)
	return true
end

function StandPowers.allOptions(): { [string]: any }
	local copy = {}
	for name in pairs(OPTION_META) do copy[name] = StandPowers.getOption(name) end
	return copy
end

-- ===========================================================================
-- 2 · THE WORLD — detencion total del tiempo
-- ===========================================================================
local TW_SOUND_NAMES = {
	ZaWarudoStop = true, ZaWarudoTick = true, ZaWarudoResume = true,
	ZaWarudoPrimeA = true, ZaWarudoPrimeB = true,
}

local function isMusic(sound: Sound): boolean
	if sound.Name == "Super_Amy_Theme" then return true end
	local parent = sound.Parent
	return parent ~= nil and parent.Name == "mainSounds" and parent.Parent == SoundService
end

local function getCharacterFromDescendant(descendant: Instance): Model?
	local current = descendant
	while current and current ~= workspace do
		if current:IsA("Model") and current:FindFirstChildOfClass("Humanoid") then
			return current
		end
		current = current.Parent
	end
	return nil
end

local function isCharacterPart(part: BasePart): boolean
	return getCharacterFromDescendant(part) ~= nil
end

-- ¿Quien NO se congela? (misma lista de siempre + la eleccion de la duena)
function StandPowers.isImmuneToTimeStop(model: Model?, casterChar: Model?): boolean
	if not model then return false end
	if casterChar and model == casterChar then return true end
	if model:GetAttribute("SharedStand") == "TheWorld" then return true end
	local plr = Players:GetPlayerFromCharacter(model)
	if plr then
		if plr:GetAttribute("HasStand") == "TheWorld" then return true end
		if StandPowers.isOwner(plr) then
			-- [S60] Antes la duena era inmune SIEMPRE (incluso de EXE). Ahora
			-- decide en el panel; por defecto se congela cuando es EXE/minion.
			if model:HasTag("exe") or model:HasTag("minion") then
				return not StandPowers.getOption("FreezeOwnerAsExe")
			end
			return true
		end
	end
	if model:GetAttribute("IsAmyPrime") then return true end
	return model:HasTag("peelingOut") or model:HasTag("CarryingAmy") or model:HasTag("CarriedBySonic")
end

local tw: {
	active: boolean,
	casterPlayer: Player?,
	casterChar: Model?,
	startedAt: number,
	frozenAt: number?,
	parts: { [BasePart]: boolean },
	velocities: { [Instance]: boolean },
	animators: { [Animator]: { [AnimationTrack]: number } },
	assemblyVelocities: { [BasePart]: Vector3 },
	pinned: { [BasePart]: CFrame },
	pausedSounds: { [Sound]: boolean },
	disabledEmitters: { [ParticleEmitter]: boolean },
	connections: { RBXScriptConnection },
	sampling: { [BasePart]: CFrame }?,
	looper: RBXScriptConnection?,
	lastSweep: number?,
	frozenCharacters: { Model },
	gen: number,
} = {
	active = false, casterPlayer = nil, casterChar = nil, startedAt = 0, frozenAt = nil,
	parts = {}, velocities = {}, animators = {}, assemblyVelocities = {}, pinned = {},
	pausedSounds = {}, disabledEmitters = {}, connections = {}, sampling = nil, looper = nil,
	lastSweep = nil, frozenCharacters = {}, gen = 0,
}

local function exemptFromFreeze(inst: Instance): boolean
	if tw.casterChar and tw.casterChar:IsAncestorOf(inst) then return true end
	if StandPowers.isImmuneToTimeStop(getCharacterFromDescendant(inst), tw.casterChar) then return true end
	return false
end

local function pauseSound(sound: Sound)
	if not sound.IsPlaying and not sound.Playing then return end
	if TW_SOUND_NAMES[sound.Name] then return end
	if isMusic(sound) and not StandPowers.getOption("StopMusic") then return end
	if exemptFromFreeze(sound) then return end
	if tw.pausedSounds[sound] then return end
	tw.pausedSounds[sound] = true
	sound:Pause()
end

local function disableEmitter(emitter: ParticleEmitter)
	if not emitter.Enabled then return end
	if exemptFromFreeze(emitter) then return end
	if tw.disabledEmitters[emitter] then return end
	tw.disabledEmitters[emitter] = true
	emitter.Enabled = false
end

local function pinMovers()
	for part, cf in pairs(tw.pinned) do
		if part.Parent then
			if part.CFrame ~= cf then part.CFrame = cf end
		else
			tw.pinned[part] = nil
		end
	end
end

local function freezeWorld(gen: number)
	if not tw.active or tw.gen ~= gen then return end
	tw.frozenAt = os.clock()

	-- 1) Que partes ancladas se mueven solas (proyectiles movidos por scripts):
	--    las que cambiaron de sitio durante el segundo de casteo quedan clavadas.
	if StandPowers.getOption("StopProjectiles") then
		for part, cf in pairs(tw.sampling or {}) do
			if part.Parent and part:IsA("BasePart") and part.CFrame ~= cf then
				tw.pinned[part] = cf
			end
		end
	end
	tw.sampling = nil

	-- 2) Personajes, fisicas, animaciones y velocidades (como siempre).
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and obj ~= tw.casterChar then
			if not StandPowers.isImmuneToTimeStop(obj, tw.casterChar) then
				-- [S60] marca: un personaje congelado tampoco puede aturdir ni
				-- dañar (el motor de combate lee este atributo)
				obj:SetAttribute("TimeStopFrozen", true)
				table.insert(tw.frozenCharacters, obj)
				local root = obj:FindFirstChild("HumanoidRootPart")
				if root then
					tw.parts[root] = root.Anchored
					tw.assemblyVelocities[root] = root.AssemblyLinearVelocity
					root.Anchored = true
				end
				local animator = obj:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
				if animator then
					tw.animators[animator] = {}
					for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
						tw.animators[animator][track] = track.Speed
						track:AdjustSpeed(0)
					end
				end
			end
		elseif obj:IsA("LinearVelocity") or obj:IsA("BodyVelocity") then
			if not exemptFromFreeze(obj) then
				tw.velocities[obj] = obj.Enabled
				obj.Enabled = false
			end
		elseif obj:IsA("BasePart") and not obj.Anchored and obj.Name ~= "HumanoidRootPart" and not isCharacterPart(obj) then
			tw.parts[obj] = obj.Anchored
			tw.assemblyVelocities[obj] = obj.AssemblyLinearVelocity
			obj.Anchored = true
		elseif obj:IsA("Sound") then
			if StandPowers.getOption("StopSounds") then pauseSound(obj) end
		elseif obj:IsA("ParticleEmitter") then
			if StandPowers.getOption("StopParticles") then disableEmitter(obj) end
		end
	end
	for _, desc in ipairs(SoundService:GetDescendants()) do
		if desc:IsA("Sound") and StandPowers.getOption("StopSounds") then pauseSound(desc) end
	end

	-- 2b) Los stuns que estaban vivos se sostienen (no corre su tiempo)
	stunning.FreezeStunTimers()

	-- 3) Lo que nazca durante la parada tambien se detiene.
	table.insert(tw.connections, workspace.DescendantAdded:Connect(function(desc)
		task.defer(function()
			if not tw.active or not desc.Parent then return end
			if desc:IsA("Sound") then
				if StandPowers.getOption("StopSounds") then pauseSound(desc) end
			elseif desc:IsA("ParticleEmitter") then
				if StandPowers.getOption("StopParticles") then disableEmitter(desc) end
			elseif desc:IsA("BasePart") and desc.Anchored and not isCharacterPart(desc) and not exemptFromFreeze(desc) then
				if StandPowers.getOption("StopProjectiles") and tw.pinned[desc] == nil then
					tw.pinned[desc] = desc.CFrame
				end
			elseif (desc:IsA("LinearVelocity") or desc:IsA("BodyVelocity")) and not exemptFromFreeze(desc) then
				tw.velocities[desc] = desc.Enabled
				desc.Enabled = false
			end
		end)
	end))

	-- 4) Sonidos y particulas nuevos, y proyectiles clavados: barrido por frame.
	tw.looper = RunService.Heartbeat:Connect(function()
		if not tw.active then return end
		pinMovers()
		local now = os.clock()
		if now - (tw.lastSweep or 0) < 0.1 then return end
		tw.lastSweep = now
		if StandPowers.getOption("StopSounds") then
			for _, desc in ipairs(workspace:GetDescendants()) do
				if desc:IsA("Sound") then pauseSound(desc) end
			end
			for _, desc in ipairs(SoundService:GetDescendants()) do
				if desc:IsA("Sound") then pauseSound(desc) end
			end
		end
		if StandPowers.getOption("StopParticles") then
			for _, desc in ipairs(workspace:GetDescendants()) do
				if desc:IsA("ParticleEmitter") then disableEmitter(desc) end
			end
		end
	end)
end

local function resumeTime()
	if not tw.active then return end
	tw.gen += 1 -- anula los temporizadores de esta parada
	tw.active = false

	for _, conn in ipairs(tw.connections) do conn:Disconnect() end
	tw.connections = {}
	if tw.looper then
		tw.looper:Disconnect()
		tw.looper = nil
	end

	for animator, tracks in pairs(tw.animators) do
		if animator and animator.Parent then
			for track, speed in pairs(tracks) do
				if track then track:AdjustSpeed(speed or 1) end
			end
		end
	end
	for velObj, state in pairs(tw.velocities) do
		if velObj and velObj.Parent then velObj.Enabled = state end
	end
	for part, anchoredState in pairs(tw.parts) do
		if part and part.Parent then
			part.Anchored = anchoredState
			if tw.assemblyVelocities[part] then
				part.AssemblyLinearVelocity = tw.assemblyVelocities[part]
			end
		end
	end
	for sound in pairs(tw.pausedSounds) do
		if sound and sound.Parent then pcall(function() sound:Play() end) end
	end
	for emitter in pairs(tw.disabledEmitters) do
		if emitter and emitter.Parent then emitter.Enabled = true end
	end

	for _, model in ipairs(tw.frozenCharacters) do
		if model and model.Parent then model:SetAttribute("TimeStopFrozen", nil) end
	end
	tw.parts, tw.velocities, tw.animators, tw.assemblyVelocities = {}, {}, {}, {}
	tw.pausedSounds, tw.disabledEmitters, tw.pinned, tw.sampling = {}, {}, {}, nil
	tw.frozenCharacters = {}
	tw.casterPlayer, tw.casterChar, tw.frozenAt, tw.lastSweep = nil, nil, nil, nil

	ReplicatedStorage:SetAttribute("TimeStopped", nil)
	if ingameTimer:GetAttribute("StandTimeStopped") then
		ingameTimer:SetAttribute("StandTimeStopped", nil)
	end
	-- los stuns vivos vuelven a correr desde el tiempo que les quedaba
	stunning.ReleaseStunTimers()
end

-- Detiene el tiempo. El llamador sigue enviando los eventos de cliente
-- ("Stop" / "Resume" de TheWorldRemote) para los efectos visuales y sonoros.
function StandPowers.timeStop(casterPlayer: Player, casterChar: Model, duration: number): boolean
	if tw.active then return false end
	tw.active = true
	tw.casterPlayer = casterPlayer
	tw.casterChar = casterChar
	tw.startedAt = os.clock()
	tw.frozenAt = nil

	ReplicatedStorage:SetAttribute("TimeStopped", true)
	if StandPowers.getOption("StopMatchTimer") then
		ingameTimer:SetAttribute("StandTimeStopped", true)
	end

	-- muestreo durante el segundo de casteo: quien se mueve solo se clava
	tw.sampling = {}
	if StandPowers.getOption("StopProjectiles") then
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("BasePart") and obj.Anchored and not isCharacterPart(obj) and not exemptFromFreeze(obj) then
				tw.sampling[obj] = obj.CFrame
			end
		end
	end

	-- los temporizadores solo valen para ESTA parada (una reanudacion temprana
	-- seguida de otra parada no debe dejar que el temporizador viejo la corte)
	tw.gen += 1
	local gen = tw.gen
	task.delay(1, function() freezeWorld(gen) end)
	task.delay(duration, function()
		if tw.active and tw.gen == gen then resumeTime() end
	end)
	return true
end

function StandPowers.isTimeStopped(): boolean
	return tw.active
end

-- Reanudar antes de tiempo (el caster pulsa de nuevo).
function StandPowers.resumeTimeNow()
	resumeTime()
end

Players.PlayerRemoving:Connect(function(player)
	if tw.active and tw.casterPlayer == player then
		resumeTime()
	end
end)

-- ===========================================================================
-- 3 · KING CRIMSON — "nota falsa" (fantasma)
-- ===========================================================================
local PHANTOM_HIT_DAMAGE = 35      -- [S61] dano que MUESTRA cada golpe (3 golpes = barra a 0)
local PHANTOM_PROBE_RANGE = 6.5    -- studs entre el ataque del EXE y el fantasma
local PHANTOM_PROBE_INTERVAL = 0.6 -- segundos entre golpes fantasma por EXE
-- [S61] "iframe como la jugadora normal, aunque un poco mas corta": una
-- superviviente real golpeada gana ~7 s de iframes; el fantasma respeta una
-- ventana igual pero mas corta. Mientras dura, no entra otro golpe.
local PHANTOM_HIT_IFRAME = 4
local AGGRESSIVE_TAGS = {
	"canHit", "charging", "spindash", "slashing", "flying", "pushing", "grabbing",
	"canGrab", "canGrabPunch", "ChargeChokeActive", "chokeGrabbing",
}

-- (la tabla phantoms se declaro al inicio del modulo)

local function replication()
	local ok, mod = pcall(function() return require(gameFolder:WaitForChild("replication")) end)
	if ok then return mod end
	return nil
end

local function ghostRoot(decoy: Model): BasePart?
	return decoy:FindFirstChild("HumanoidRootPart") or decoy:FindFirstChild("torso") or decoy:FindFirstChild("Torso")
		or decoy:FindFirstChildWhichIsA("BasePart")
end

-- [S61] El golpe fantasma se VE y SUENA como uno de verdad: la sangre del TD
-- (bloodyHitParticles, la que usa el melee sobre los supervivientes) y el
-- "hit" del propio rig clonado del fantasma.
local function phantomHitEffects(data, heavy: boolean)
	if not (data.decoy and data.decoy.Parent) then return end
	local repl = replication()
	if repl then
		pcall(function() repl.handleReplication(nil, "bloodyHitParticles", data.decoy) end)
	end
	if heavy then
		pcall(function() repl.handleReplication(nil, "bloodyHitParticles", data.decoy) end)
	end
	pcall(function()
		local torsoFolder = data.decoy:FindFirstChild("torso")
		local torsoMesh = torsoFolder and torsoFolder:FindFirstChild("torso") or data.decoy:FindFirstChild("HumanoidRootPart")
		if not torsoMesh then return end
		local hit = torsoMesh:FindFirstChild("hit")
		if hit and hit:IsA("Sound") then
			local sfx = Instance.new("Sound", torsoMesh)
			sfx.SoundId = hit.SoundId
			sfx.Volume = heavy and 3 or 2
			sfx.PlaybackSpeed = heavy and 0.65 or (0.9 + math.random() * 0.2)
			sfx:Play()
			Debris:AddItem(sfx, 3)
		end
	end)
end

local function fallPhantom(data)
	if data.fallen then return end
	data.fallen = true
	local decoy = data.decoy
	if not decoy or not decoy.Parent then return end
	local root = ghostRoot(decoy)
	if not root then return end
	-- el fantasma cae donde estaba y ahi se queda (PivotTo rota todas sus
	-- partes ancladas como un bloque)
	pcall(function()
		decoy:PivotTo(CFrame.new(root.Position) * CFrame.Angles(math.rad(90), 0, 0))
	end)
	-- [S61] ruido y sangre "como si hubiera muerto": doble sangrado del TD y el
	-- grito del rig, grave y fuerte.
	phantomHitEffects(data, true)
	pcall(function()
		phantomHitEffects(data, true)
		task.delay(0.35, function()
			if data.decoy and data.decoy.Parent then phantomHitEffects(data, true) end
		end)
	end)
end

-- Registra un golpe fantasma y muestra la ilusion. Devuelve true.
local function registerHit(player: Player, amount: number, sourceChar: Model?)
	local data = phantoms[player]
	if not data then return false end
	-- [S61] ventana de iframes del fantasma: un golpe y nada mas hasta que pase
	if os.clock() - (data.lastHitAt or 0) < PHANTOM_HIT_IFRAME then
		return false
	end
	data.lastHitAt = os.clock()
	local hp = data.health
	if not (hp and hp.Parent) then return false end
	local shown = math.max(0, hp.Value - math.max(0, amount))
	data.fake += hp.Value - shown -- solo cuenta lo que la barra bajo de verdad
	hp.Value = shown
	phantomHitEffects(data, false)
	if shown <= 0 then fallPhantom(data) end
	return true
end

-- [S61 · FIX "el clon va lageado"] ESPEJO DEL FANTASMA (manejado por el
-- servidor, como pide la duena). El bucle antiguo de los dos King Crimson
-- capturaba TODAS las partes del personaje cada Heartbeat y reescribia el
-- CFrame de todas: eso replica 60 escrituras/seg por parte y se ve lageado.
-- Este espejo:
--   · corre a 30 Hz (suficiente para un clon, mitad de trabajo y de trafico),
--   · la primera vuelta pinta la pose COMPLETA y las siguientes solo las
--     partes que se MOVIERON (un personaje parado no replica nada),
--   · la ruta original->clon se resuelve UNA vez y queda cacheada.
local GHOST_MIRROR_RATE = 1 / 30
local GHOST_MIRROR_EPSILON = 0.02 -- studs de cambio para considerar que una parte se movio

local function ghostMirrorPairs(sourceChar: Model, decoy: Model): { { src: BasePart, dst: BasePart } }
	local pairsList = {}
	for _, part in ipairs(sourceChar:GetDescendants()) do
		if part:IsA("BasePart") then
			local path = {}
			local current: Instance? = part
			while current and current ~= sourceChar do
				table.insert(path, 1, current.Name)
				current = current.Parent
			end
			local target: Instance? = decoy
			for _, name in ipairs(path) do
				if target then target = target:FindFirstChild(name) else break end
			end
			if target and target:IsA("BasePart") then
				table.insert(pairsList, { src = part, dst = target })
			end
		end
	end
	return pairsList
end

local function ghostMirrorCF(sourceChar: Model, part: BasePart): CFrame
	-- la cabeza de los rigs con Motor6D necesita el C0 guardado (como hacia el
	-- bucle original de King Crimson)
	local headC0 = sourceChar:GetAttribute("HeadC0")
	local cf = part.CFrame
	if (part.Name == "head" or part.Name == "Head") and headC0 then
		local torso = sourceChar:FindFirstChild("torso") or sourceChar:FindFirstChild("Torso")
		local main = torso and torso:FindFirstChild("main")
		local neck = main and main:FindFirstChild("head")
		if neck and neck:IsA("Motor6D") then
			cf = neck.Part0.CFrame * headC0 * neck.C1:Inverse()
		end
	end
	return cf
end

local function ghostMirrorTrans(part: BasePart): number
	local trans = part.Transparency
	local saved = part:GetAttribute("KCTrans")
	if saved ~= nil then
		trans = saved
	elseif trans == 0.999 then
		trans = 0 -- el original se vuelve invisible: el clon no
	end
	return trans
end

local function startGhostMirror(sourceChar: Model, decoy: Model, delay: number, isHeld: () -> boolean)
	local controller = { stop = nil, conn = nil, lastT = os.clock(), lastCF = {}, queue = {} }
	local pairsList = ghostMirrorPairs(sourceChar, decoy)

	controller.stop = function()
		if controller.conn then
			controller.conn:Disconnect()
			controller.conn = nil
		end
	end

	controller.conn = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now - controller.lastT < GHOST_MIRROR_RATE then return end
		controller.lastT = now

		-- 1) capturar solo lo que cambio desde la ultima vuelta
		local changes = nil
		for _, pair in ipairs(pairsList) do
			local cf = ghostMirrorCF(sourceChar, pair.src)
			local last = controller.lastCF[pair.src]
			if last == nil or (cf.Position - last.Position).Magnitude > GHOST_MIRROR_EPSILON then
				controller.lastCF[pair.src] = cf
				if not changes then changes = {} end
				table.insert(changes, { dst = pair.dst, cf = cf, trans = ghostMirrorTrans(pair.src) })
			end
		end
		table.insert(controller.queue, { t = now, changes = changes })
		-- no dejar crecer la cola si el espejo se pausa (fantasma caido)
		while #controller.queue > 0 and now - controller.queue[1].t > delay + 1 do
			table.remove(controller.queue, 1)
		end

		-- 2) aplicar, con el retraso de siempre, en orden y solo si no hay que
		--    mantener la pose (el fantasma caido se queda quieto donde cayo)
		if isHeld and isHeld() then return end
		local target = now - delay
		while #controller.queue > 0 and controller.queue[1].t <= target do
			local entry = table.remove(controller.queue, 1)
			if entry.changes then
				for _, change in ipairs(entry.changes) do
					if change.dst.Parent then
						change.dst.CFrame = change.cf
						change.dst.Transparency = change.trans
					end
				end
			end
		end
	end)
	return controller
end

-- Gancho del motor de combate (ApplyStun / ApplyDamage sobre el fantasma)
stunning.PhantomHit = function(player: Player, amount: number, sourceChar, attackKey: string?): boolean
	local data = phantoms[player]
	if not data then return false end
	return registerHit(player, amount, sourceChar)
end

local function probePhantoms()
	local now = os.clock()
	for owner, data in pairs(phantoms) do
		if data.fallen then continue end
		local root = data.decoy and ghostRoot(data.decoy)
		if root then
			for _, model in ipairs(CollectionService:GetTagged("exe")) do
				if model:HasTag("dead") then continue end
				local last = data.last[model] or 0
				if now - last < PHANTOM_PROBE_INTERVAL then continue end
				local aggressive = false
				for _, tag in ipairs(AGGRESSIVE_TAGS) do
					if model:HasTag(tag) then
						aggressive = true
						break
					end
				end
				if aggressive then
					local attackPart = model:FindFirstChild("collision") or model:FindFirstChild("HumanoidRootPart")
					if attackPart and (attackPart.Position - root.Position).Magnitude <= PHANTOM_PROBE_RANGE then
						data.last[model] = now
						registerHit(owner, PHANTOM_HIT_DAMAGE, model)
					end
				end
			end
		end
	end
end

RunService.Heartbeat:Connect(probePhantoms)

-- Ahora el fantasma incluye su ESPEJO: el clon repite las poses del personaje
-- con el retraso de siempre (el King Crimson compartido usa 1.5 s y el Prime
-- 2.5 s), manejado por el servidor y optimizado (ver startGhostMirror).
function StandPowers.startPhantom(player: Player, decoy: Model, delaySeconds: number?)
	local char = player.Character
	if not char then return end
	char:AddTag("KCPhantom")
	local display = displayPlayers:FindFirstChild(player.Name)
	local health = display and display:FindFirstChild("health")
	health = health and health:IsA("NumberValue") and health or nil
	local data = { decoy = decoy, health = health, fake = 0, fallen = false, last = {}, mirror = nil, display = display }
	phantoms[player] = data
	-- [S62 · FIX CRITICO] La marca tambien va en la CARPETA del marcador
	-- (displayPlayers.<jugadora>): el sistema de derribo del CLIENTE
	-- (downed.luau) lee esa vida y al llegar a 0 pone a la jugadora en estado
	-- downed EN SU PROPIA PANTALLA — por eso "cayó" aunque el servidor no la
	-- hubiera derribado. Con esta marca el cliente sabe que esa barra es una
	-- ILUSION de King Crimson y no derriba a nadie.
	if display then
		display:SetAttribute("KCPhantom", true)
	end
	data.mirror = startGhostMirror(char, decoy, delaySeconds or 1.5, function()
		return data.fallen
	end)
end

function StandPowers.isPhantomFallen(player: Player): boolean
	local data = phantoms[player]
	return data ~= nil and data.fallen
end

function StandPowers.stopPhantom(player: Player)
	local data = phantoms[player]
	if not data then return end
	phantoms[player] = nil
	if data.mirror then data.mirror.stop() end
	local char = player.Character
	if char then char:RemoveTag("KCPhantom") end
	-- [S62] primero se quita la marca de la ilusion y DESPUES se restaura la
	-- barra: el cambio de valor llega a los clientes ya sin la marca y todo
	-- vuelve a su normalidad de una vez (si estuviera downed, se recupera).
	if data.display then
		data.display:SetAttribute("KCPhantom", nil)
	end
	local hp = data.health
	if hp and hp.Parent and data.fake > 0 then
		hp.Value = math.max(0, hp.Value + data.fake)
	end
end

-- un jugador fantasma que se va: su barra no queda pintada
Players.PlayerRemoving:Connect(function(player)
	if phantoms[player] then
		StandPowers.stopPhantom(player)
	end
end)

-- ===========================================================================
-- 4 · GER — contraataque (Return to Zero) y retroceso completo
-- ===========================================================================
function StandPowers.getCounterDamage(wouldBeDamage: number?): number
	if StandPowers.getOption("GerCounterMode") == "fixed" then
		return StandPowers.getOption("GerCounterFixed")
	end
	return math.max(15, wouldBeDamage or 0)
end

-- Dano "que iba a infligir" el ataque en curso del EXE (para el reflejo).
-- [S64] "spindash" es el tag servidor que others.spindash pone ahora (antes el
-- unico rastro del spindash, "spindashBoost", lo creaba el cliente y el
-- servidor nunca lo veia).
local EXE_ATTACK_DAMAGE = {
	spindash = 20, spindashBoost = 20, chargeBoost = 20, slashBoost = 20, pushBoost = 20, attackBoost = 20,
	grabbing = 25, canGrab = 25, canGrabPunch = 25, chokeGrabbing = 25, ChargeChokeActive = 25,
}
function StandPowers.exeAttackDamage(exeChar: Model?): number
	if not exeChar then return 15 end
	for name, value in pairs(EXE_ATTACK_DAMAGE) do
		if exeChar:HasTag(name) then return value end
	end
	local hrp = exeChar:FindFirstChild("HumanoidRootPart")
	if hrp then
		for name, value in pairs(EXE_ATTACK_DAMAGE) do
			if hrp:FindFirstChild(name) then return value end
		end
	end
	return 15
end

-- El EXE queda aturdido por el rebobinado: atraviesa anti-aturdimiento e
-- i-frames reales (clave "Requiem") y recibe el dano reflejado.
function StandPowers.requiemStun(exePlayer: Player, sourceChar: Model?, damage: number, duration: number?): (boolean, string?)
	local key = { key = "Requiem", value = damage }
	return stunning.ApplyStun(exePlayer, duration or 3, sourceChar, nil, key)
end

-- Contraataque completo de GER: dano reflejado (minimo 15 o valor fijo del
-- panel) + stun que ignora anti-aturdimiento e i-frames + (opcional) retroceso.
function StandPowers.counterDamage(exeChar: Model?): number
	return StandPowers.getCounterDamage(StandPowers.exeAttackDamage(exeChar))
end

-- ===========================================================================
-- 4b · GER — ESCUDO DE INMUNIDAD [S64 · "hay ataques que ignoran el estado
--      inmune de GER y le hacen dano a Amy"]
-- ===========================================================================
-- ANTES: GER ponía los tags "iframes" + "invincibility" UNA vez sobre el
-- personaje y nada más. Esos tags son compartidos por ~15 sistemas del TD que
-- los QUITAN sin condición cuando termina su propia ventana (amyBoost a los
-- 20 s, el giro del martillo, la ventana de golpe de hitReg a los 7 s,
-- downed, revives, King Crimson, la limpieza del propio stand...). Cualquiera
-- de ellos dejaba a Amy sin protección mientras el servidor seguía creyendo
-- que GER estaba activo. Además el motor de daño (stunning.ApplyStun) solo
-- respetaba esos tags en los EXEs, nunca en supervivientes.
-- AHORA:
--   · Atributo `GERShield` = true sobre el personaje (marca propia de GER,
--     nada más la toca) + los dos tags de siempre (para que las hitboxes de
--     los clientes sigan filtrando a Amy).
--   · Guardián: mientras el escudo está activo, si OTRO sistema quita uno de
--     los tags, GER lo vuelve a poner en el mismo instante.
--   · El motor de daño (stunning) lee el atributo y no deja entrar daño, stun
--     ni derribo de nadie (salvo stuns de sistema/admin y lo que Amy se haga
--     a sí misma); hitReg y los golpes directos de others.luau también lo leen.
--   · Al quitar el escudo solo se retiran los tags que GER puso (si otra
--     habilidad los tenía antes, se respetan).
StandPowers.GER_SHIELD_ATTRIBUTE = "GERShield"

local gerShields = setmetatable({}, { __mode = "k" }) -- [Model] = { ownedIf, ownedInv, conns }

local function gerCharacterOf(entity: any): Model?
	if typeof(entity) == "Instance" then
		if entity:IsA("Player") then
			return entity.Character
		elseif entity:IsA("Model") then
			return entity
		end
	end
	return nil
end

-- ¿Este personaje (o el de este jugador) tiene el escudo de GER activo?
function StandPowers.isGerShielded(entity: any): boolean
	local character = gerCharacterOf(entity)
	return character ~= nil and character.Parent ~= nil and character:GetAttribute(StandPowers.GER_SHIELD_ATTRIBUTE) == true
end

local function disconnectShield(shield)
	for _, c in ipairs(shield.conns) do
		if c.Connected then c:Disconnect() end
	end
	table.clear(shield.conns)
end

local function watchTag(character: Model, shield, tagName: string, ownsTag: () -> boolean)
	local conn = CollectionService:GetInstanceRemovedSignal(tagName):Connect(function(inst)
		if inst ~= character or gerShields[character] ~= shield then return end
		if not ownsTag() then return end
		-- Otro sistema quitó el tag de GER: vuelve a estar en el mismo instante.
		if character.Parent and not character:HasTag(tagName) then
			character:AddTag(tagName)
		end
	end)
	table.insert(shield.conns, conn)
end

-- Activa el escudo de GER sobre un personaje (o el personaje de un jugador).
-- Llamarlo de nuevo sobre el mismo personaje no crea guardas duplicadas.
-- Devuelve el personaje protegido (nil si no hay personaje).
function StandPowers.applyGerShield(entity: any): Model?
	local character = gerCharacterOf(entity)
	if not character or not character.Parent then return nil end
	local shield = gerShields[character]
	if not shield then
		shield = {
			ownedIf = not character:HasTag("iframes"),
			ownedInv = not character:HasTag("invincibility"),
			conns = {},
		}
		gerShields[character] = shield
		watchTag(character, shield, "iframes", function() return shield.ownedIf end)
		watchTag(character, shield, "invincibility", function() return shield.ownedInv end)
		table.insert(shield.conns, character.AncestryChanged:Connect(function(_, parent)
			if parent == nil and gerShields[character] == shield then
				disconnectShield(shield)
				gerShields[character] = nil
			end
		end))
	end
	character:SetAttribute(StandPowers.GER_SHIELD_ATTRIBUTE, true)
	if shield.ownedIf and not character:HasTag("iframes") then character:AddTag("iframes") end
	if shield.ownedInv and not character:HasTag("invincibility") then character:AddTag("invincibility") end
	return character
end

-- Quita el escudo de GER: apaga el guardián, borra la marca y retira SOLO los
-- tags que GER puso. Si otro sistema los tenía antes de activar GER, se quedan.
function StandPowers.clearGerShield(entity: any)
	local character = gerCharacterOf(entity)
	if not character then return end
	local shield = gerShields[character]
	if shield then
		disconnectShield(shield)
		gerShields[character] = nil
	end
	if character.Parent then
		character:SetAttribute(StandPowers.GER_SHIELD_ATTRIBUTE, nil)
		if shield then
			if shield.ownedIf and character:HasTag("iframes") then character:RemoveTag("iframes") end
			if shield.ownedInv and character:HasTag("invincibility") then character:RemoveTag("invincibility") end
		end
	end
end

-- Historial de la partida para el retroceso completo -------------------------
local HISTORY_TICK = 0.1
local history: { { t: number, players: { [Player]: any }, objects: { [BasePart]: { cf: CFrame, vel: Vector3 } } } } = {}
local objectFirstSeen = setmetatable({}, { __mode = "k" }) -- [BasePart] = os.clock() de su primera aparicion
local historyMax = math.ceil(10 / HISTORY_TICK)

local cooldownModuleCache = nil
local function cooldownModule()
	-- [S61 · FIX] La ruta REAL del juego es ServerScriptService.modules (asi lo
	-- requiren dante/amy/blaze); el WaitForChild anterior se quedaba colgado
	-- para siempre y el rebobinado se paraba en seco. Aqui nunca se bloquea.
	if cooldownModuleCache ~= nil then return cooldownModuleCache end
	local inst = ServerScriptService:FindFirstChild("modules")
	if not inst then
		local serverFolder = ServerScriptService:FindFirstChild("Server")
		inst = serverFolder and serverFolder:FindFirstChild("modules") or nil
	end
	local mod = inst and inst:FindFirstChild("cooldowns") or nil
	if not mod then return nil end
	local ok, result = pcall(function() return require(mod) end)
	cooldownModuleCache = ok and result or nil
	return cooldownModuleCache
end

local function snapshotCooldowns(player: Player): { [string]: number }
	-- [S69] el modulo de cooldowns guarda el tiempo EXACTO y solo replica el
	-- Value cuando cambia el numero entero que ve el jugador (hasta 1 s de
	-- diferencia). Para rebobinar hace falta el exacto: se pide al modulo y el
	-- recorrido del Value queda solo como respaldo.
	local mod = cooldownModule()
	if mod then
		local ok, exact = pcall(function() return mod.getPlrCooldowns(player) end)
		if ok and type(exact) == "table" then return exact end
	end
	local out = {}
	local display = displayPlayers:FindFirstChild(player.Name)
	local folder = display and display:FindFirstChild("cooldowns")
	if folder then
		for _, v in ipairs(folder:GetChildren()) do
			if v:IsA("NumberValue") then out[v.Name] = v.Value end
		end
	end
	return out
end

local function snapshotHealth(player: Player): number?
	local display = displayPlayers:FindFirstChild(player.Name)
	local hp = display and display:FindFirstChild("health")
	if hp and hp:IsA("NumberValue") then
		-- un fantasma (KC) muestra una barra ilusoria: se guarda la real
		local data = phantoms[player]
		return hp.Value + (data and data.fake or 0)
	end
	return nil
end

local function recordHistory()
	local now = os.clock()
	local snap = { t = now, players = {}, objects = {} }
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if char and hrp then
			snap.players[player] = {
				cf = hrp.CFrame,
				health = snapshotHealth(player),
				stun = stunning.GetStunTimeLeft(player),
				cooldowns = snapshotCooldowns(player),
			}
		end
	end
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and not obj.Anchored and not isCharacterPart(obj) then
			if not objectFirstSeen[obj] then objectFirstSeen[obj] = now end
			snap.objects[obj] = { cf = obj.CFrame, vel = obj.AssemblyLinearVelocity }
		end
	end
	table.insert(history, 1, snap)
	while #history > historyMax do
		table.remove(history, #history)
	end
end

-- [S69 · RENDIMIENTO] El historial solo se graba si en el servidor hay alguien
-- que pueda disparar el retroceso completo: la dueña, Amy Prime (atributo
-- GlobalAmyPrime del jugador o IsAmyPrime del personaje) o un stand GER
-- prestado. Antes se recorria TODO el Workspace 10 veces por segundo en todos
-- los servidores (mapas de 20-47 mil instancias) aunque nadie pudiera
-- rebobinar. Cuando no hay nadie con GER el historial se descarta para que un
-- retroceso posterior no salte a una foto antigua; el peor caso es entrar con
-- la dueña y rebobinar en los 10 s siguientes (menos historial disponible).
local function gerCapablePresent(): boolean
	for _, player in ipairs(Players:GetPlayers()) do
		if StandPowers.isOwner(player) then return true end
		if player:GetAttribute("GlobalAmyPrime") == true then return true end
		if player:GetAttribute("HasStand") == "GER" then return true end
		local char = player.Character
		if char and char:GetAttribute("IsAmyPrime") == true then return true end
	end
	return false
end

local lastRecordAt = 0
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	if now - lastRecordAt < HISTORY_TICK then return end
	lastRecordAt = now
	if not gerCapablePresent() then
		if #history > 0 then
			table.clear(history)
			objectFirstSeen = setmetatable({}, { __mode = "k" })
		end
		return
	end
	recordHistory()
end)

local function restoreCooldowns(player: Player, wanted: { [string]: number })
	local mod = cooldownModule()
	if not mod then return end
	local display = displayPlayers:FindFirstChild(player.Name)
	local folder = display and display:FindFirstChild("cooldowns")
	if not folder then return end
	local current = {}
	for _, v in ipairs(folder:GetChildren()) do
		if v:IsA("NumberValue") then current[v.Name] = v end
	end
	for name, value in pairs(wanted) do
		local existing = current[name]
		if existing then
			-- [S69] setCooldown fija el tiempo exacto Y el Value replicado; la
			-- escritura directa queda solo de respaldo (modulo sin setCooldown)
			local didSet = mod.setCooldown and pcall(function() mod.setCooldown(player, name, value) end)
			if not didSet then
				existing.Value = value
			end
		elseif value > 0 then
			pcall(function() mod.createCooldown(player, name, value) end)
		end
	end
	for name in pairs(current) do
		if wanted[name] == nil then
			-- el cooldown nacio despues del punto de retroceso: esa habilidad
			-- todavia no se habia usado
			pcall(function() mod.forceEndCooldown(player, name) end)
		end
	end
end

-- Rebobina la partida los segundos indicados (config: tabla con las claves
-- Rewind*; nil = usar las opciones del panel).
function StandPowers.rewind(seconds: number, config: { [string]: boolean }?): number
	seconds = math.clamp(type(seconds) == "number" and seconds or 5, 1, 10)
	local cfg = config or {}
	local function on(key: string): boolean
		if cfg[key] ~= nil then return cfg[key] == true end
		return StandPowers.getOption(key) == true
	end
	if #history == 0 then return 0 end
	local target = os.clock() - seconds
	local snap = history[#history]
	for i = 1, #history do
		if history[i].t <= target then
			snap = history[i]
			break
		end
	end
	local rewound = math.max(0, os.clock() - snap.t)

	-- 1) posiciones, barras, stuns y cooldowns de los jugadores
	for player, data in pairs(snap.players) do
		if player.Parent then
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if char and hrp and not char:HasTag("dead") then
				if on("RewindPositions") then
					pcall(function()
						char:PivotTo(data.cf)
						hrp.AssemblyLinearVelocity = Vector3.zero
						hrp.AssemblyAngularVelocity = Vector3.zero
					end)
					char:AddTag("acTpGrace")
					task.delay(2.5, function()
						if char and char.Parent then char:RemoveTag("acTpGrace") end
					end)
				end
				if on("RewindHealth") and data.health ~= nil and not char:HasTag("downed") then
					local hp = snapshotHealth(player)
					if hp ~= nil then
						local display = displayPlayers:FindFirstChild(player.Name)
						local value = display and display:FindFirstChild("health")
						if value and value:IsA("NumberValue") then value.Value = math.max(1, data.health) end
					end
				end
				if on("RewindStuns") then
					pcall(function() stunning.RestoreStun(player, data.stun) end)
				end
				if on("RewindCooldowns") then
					pcall(function() restoreCooldowns(player, data.cooldowns) end)
				end
				if char:HasTag("exe") then
					pcall(function()
						local requiemRemote = remotes:FindFirstChild("RequiemAction")
						if requiemRemote then requiemRemote:FireAllClients("PlayRewind", player) end
					end)
				end
			end
		end
	end

	-- 2) proyectiles y objetos movibles
	if on("RewindObjects") then
		for part, data in pairs(snap.objects) do
			if part.Parent then
				pcall(function()
					part.CFrame = data.cf
					part.AssemblyLinearVelocity = data.vel
				end)
			end
		end
		for part in pairs(objectFirstSeen) do
			if part.Parent and (objectFirstSeen[part] or 0) > snap.t then
				pcall(function() part:Destroy() end)
			end
		end
	end

	-- 3) efecto en los clientes
	pcall(function()
		local requiemRemote = remotes:FindFirstChild("RequiemAction")
		if requiemRemote then requiemRemote:FireAllClients("FullRewind", rewound) end
	end)
	return rewound
end

function StandPowers.historyLength(): number
	return #history
end

return StandPowers
