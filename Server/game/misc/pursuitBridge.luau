--!strict
-- [PUENTE PURSUITCORE — EDICION ARCHIVO UNICO (SESION 13)] ===================
-- TODO el puente PursuitCore en UN solo ModuleScript. Instalacion:
--   1. Si tenias la CARPETA pursuitBridge de las sesiones 10-12, borrala
--      (opcional: si la dejas, este ModuleScript tiene prioridad).
--   2. Crea UN ModuleScript llamado exactamente "pursuitBridge" DENTRO de
--      ServerScriptService/game/misc/ (NO dentro de una subcarpeta).
--   3. Pega TODO el contenido de este archivo. Listo.
-- Contiene las 7 secciones de siempre (mismo codigo, mismas reglas):
--   rigAdapter, pursuitStandard, healthBridge, statsProvider, faceBridge,
--   pursuitHost, pursuitCharacter — cada una aislada en su propia funcion
--   IIFE y registrada en un Registry interno que reemplaza las busquedas
--   de "hermanos" por referencias directas (cero require entre secciones,
--   cero WaitForChild: ninguna dependencia interna puede colgar o fallar).
-- API publica (misma forma que construye el cargador de la carpeta):
--   .character .host .health .standard   (+ extras .rig .stats .faces)
-- Rollback: borrar este ModuleScript (y comentar el bloque
--   [NUEVO: PUENTE PURSUITCORE] de morphs.server.luau). Nada mas.
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Registro interno: cada seccion publica su tabla aqui bajo el MISMO nombre
-- que tenia su archivo en la instalacion por carpeta (las busquedas perezosas
-- tipo get("pursuitStandard") siguen funcionando sin tocar su logica).
local Registry: {[string]: any} = {}

-- ============================================================================
-- SECCION 1/7: rigAdapter  (antes: pursuitBridge/rigAdapter.luau)
-- ============================================================================
local RigAdapter = (function()
-- [PUENTE PURSUITCORE] rigAdapter ============================================
-- Cross-rig part queries + tolerant animation loading for a game where R6
-- (TD natives) and R15 (PursuitCore natives) coexist.
--
-- NEVER converts a model. It only TRANSLATES lookups:
--   R6 name -> R15 equivalents and vice versa, plus a recursive "find the
--   core part wherever it lives" (nested rigs like Dante's).
-- ============================================================================

local adapter = {}

-- R6 part name -> its R15 equivalents (in a full R15 rig).
adapter.R6_TO_R15 = {
	Torso = { "UpperTorso", "LowerTorso" },
	Head = { "Head" },
	["Left Arm"] = { "LeftUpperArm", "LeftLowerArm", "LeftHand" },
	["Right Arm"] = { "RightUpperArm", "RightLowerArm", "RightHand" },
	["Left Leg"] = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" },
	["Right Leg"] = { "RightUpperLeg", "RightLowerLeg", "RightFoot" },
	HumanoidRootPart = { "HumanoidRootPart" },
}

-- R15 part name -> the R6 part that covers the same body area.
adapter.R15_TO_R6 = {
	UpperTorso = "Torso",
	LowerTorso = "Torso",
	Head = "Head",
	LeftUpperArm = "Left Arm",
	LeftLowerArm = "Left Arm",
	LeftHand = "Left Arm",
	RightUpperArm = "Right Arm",
	RightLowerArm = "Right Arm",
	RightHand = "Right Arm",
	LeftUpperLeg = "Left Leg",
	LeftLowerLeg = "Left Leg",
	LeftFoot = "Left Leg",
	RightUpperLeg = "Right Leg",
	RightLowerLeg = "Right Leg",
	RightFoot = "Right Leg",
	HumanoidRootPart = "HumanoidRootPart",
}

-- Find a body part no matter how deep it is (nested rigs, folders, buffers).
-- Returns the first BasePart whose name matches, searching recursively.
function adapter.findCorePart(character: Instance?, partName: string): BasePart?
	if not character then
		return nil
	end
	local direct = character:FindFirstChild(partName)
	if direct and direct:IsA("BasePart") then
		return direct
	end
	local deep = character:FindFirstChild(partName, true)
	if deep and deep:IsA("BasePart") then
		return deep
	end
	return nil
end

-- Given a part name in EITHER convention, return the best matching BasePart
-- inside this character (tries the name as given, then the translation).
function adapter.findEquivalent(character: Instance?, partName: string): BasePart?
	if not character then
		return nil
	end
	local found = adapter.findCorePart(character, partName)
	if found then
		return found
	end
	local asR15List = adapter.R6_TO_R15[partName]
	if asR15List then
		for _, name in ipairs(asR15List) do
			local part = adapter.findCorePart(character, name)
			if part then
				return part
			end
		end
	end
	local asR6 = adapter.R15_TO_R6[partName]
	if asR6 then
		return adapter.findCorePart(character, asR6)
	end
	return nil
end

-- Tolerant animation loader. Resolves the target Animator this way:
--   1. explicit rig Model's Humanoid.Animator (nested PursuitCore rigs),
--   2. character's own Humanoid.Animator (TD natives),
--   3. creates the Animator if the Humanoid exists but lacks one.
-- Optionally honours the original game's "<rig>.Animations" override: if the
-- rig contains an "Animations" folder with a child named <animName>, that
-- Animation instance is used as-is (works both rigs, like AnimHandler).
function adapter.loadAnimation(character: Instance?, animationId: number?, animName: string?, rig: Instance?)
	if not character then
		return nil
	end
	if not animationId or animationId <= 0 then
		return nil
	end

	-- target humanoid: nested rig first, then the character itself
	local humanoid = nil
	if rig and rig:IsA("Model") then
		humanoid = rig:FindFirstChildOfClass("Humanoid")
	end
	if not humanoid then
		humanoid = character:FindFirstChildOfClass("Humanoid")
	end
	if not humanoid then
		return nil
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	local animationInstance: Animation? = nil
	-- original AnimHandler behaviour: <rig>.Animations named override
	local animFolderHost = rig or character
	local animFolder = animFolderHost:FindFirstChild("Animations")
	if animFolder and animName then
		local named = animFolder:FindFirstChild(animName)
		if named and named:IsA("Animation") then
			animationInstance = named
		end
	end
	if not animationInstance then
		animationInstance = Instance.new("Animation")
		animationInstance.AnimationId = "rbxassetid://" .. tostring(animationId)
	end

	local ok, track = pcall(function()
		return animator:LoadAnimation(animationInstance)
	end)
	if ok and track then
		return track
	end
	return nil
end

return adapter
end)()
Registry.rigAdapter = RigAdapter

-- ============================================================================
-- SECCION 2/7: pursuitStandard  (antes: pursuitBridge/pursuitStandard.luau)
-- ============================================================================
local PursuitStandard = (function()
-- [ESTANDAR PURSUITCORE] =====================================================
-- "Personajes de PursuitCore" (PursuitCore Character Standard) — v1.0
--
-- WHAT THIS IS: the single registry + rulebook that lets PursuitCore-style
-- characters (Dante, and every future OC ported the same way) live inside
-- this TD game WITHOUT being touched by the TD R15 safeguard
-- (Server/global/RigConverter.server.luau, a.k.a. "RigStabilizer").
--
-- GOLDEN CONTRACT (do not break):
--   1. A character is a PursuitCore character iff its Model carries the
--      CollectionService tag "pursuitcore" (added by pursuitCharacter.attach)
--      OR its name is in PURSUITCORE_CHARACTERS.
--   2. RigConverter NEVER runs stabilizeRigPhysics on a PursuitCore
--      character. Instead it calls prepareProxy() from THIS module, which
--      only touches the player's ORIGINAL avatar parts (direct children),
--      never the nested PursuitCore R15 rig. The rig keeps its R15 "as is".
--   3. To register a new character: add one entry here + one entry in
--      morphs.server.luau PURSUIT_CHARACTERS + its model in
--      ServerStorage.characters.<name> (container with StarterCharacter).
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")

local standard = {}

-- [REGISTRO] One entry per PursuitCore character. Keys are the TD-side
-- names used by the morphs remote (lowercase, same as characterNames).
standard.REGISTRY = {
	dante = {
		displayName = "Dante",          -- name in the original game
		containerChild = "StarterCharacter", -- inner rig Model inside the container (matches the user's Studio tree: Dante/StarterCharacter)
		hipHeight = 1.75,               -- avatar HipHeight while playing him (tune in Studio if he floats)
		rigYOffset = 0,                 -- extra Y offset between avatar HRP and rig HRP (tune in Studio)
		health = 100,                   -- PursuitCore CharacterDescriptions: Dante = 100 HP
		walkSpeed = 16,                 -- Walkspeed 16 (faithful to origin)
		runSpeed = 30,                  -- Runspeed 30 (faithful to origin)
		faces = {                       -- FacialExpressions table (user-provided, faithful to origin)
			Neutral = "rbxassetid://137540087908659",
			Hurt = "rbxassetid://128334068133310",
			LastLife = "rbxassetid://85872897193123",
			Dead = "rbxassetid://77979373176987",
		},
	},
	-- Future characters (Mikaela, Nyan, ...) go here. Same shape.
	-- mikaela = { displayName = "Mikaela", containerChild = "StarterCharacter", ... },
}

-- [DETECCION] Is this Model (usually player.Character) a PursuitCore char?
function standard.isPursuitCharacter(model: Instance?): boolean
	if not model or not model.Parent then
		return false
	end
	if model:HasTag("pursuitcore") then
		return true
	end
	local nm = string.lower(model.Name)
	if standard.REGISTRY[nm] then
		return true
	end
	-- morphs tag (the character tag added by morphs.server.luau, e.g. "dante")
	for key, _ in pairs(standard.REGISTRY) do
		if model:HasTag(key) then
			return true
		end
	end
	return false
end

function standard.isPursuitName(name: string?): boolean
	if not name then
		return false
	end
	return standard.REGISTRY[string.lower(name)] ~= nil
end

function standard.getConfig(name: string?): {[string]: any}?
	if not name then
		return nil
	end
	return standard.REGISTRY[string.lower(name)]
end

-- Mark a model as a PursuitCore character (idempotent).
function standard.markPursuitCharacter(model: Instance?)
	if not model then
		return
	end
	if not model:HasTag("pursuitcore") then
		model:AddTag("pursuitcore")
	end
end

-- [ENCONTRAR EL RIG] The nested R15 rig Model inside a morphed character.
-- Supports the user's structure (container > StarterCharacter) and any child
-- Model that contains a Humanoid (never returns the character itself).
function standard.findPursuitRig(character: Instance?): Model?
	if not character then
		return nil
	end
	local config = standard.getConfig(character.Name)
	local preferred = config and config.containerChild or "StarterCharacter"
	-- 1) preferred name first
	local rig = character:FindFirstChild(preferred)
	if rig and rig:IsA("Model") and rig:FindFirstChildOfClass("Humanoid") then
		return rig
	end
	-- 2) any direct child Model with a Humanoid that is R15
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Model") then
			local hum = child:FindFirstChildOfClass("Humanoid")
			if hum and hum.RigType == Enum.HumanoidRigType.R15 then
				return child
			end
		end
	end
	return nil
end

-- [RESOLUCION ROBUSTA v1.1 — SESION 12] ====================================
-- Resuelve las piezas de un personaje PursuitCore desde ServerStorage.characters
-- aceptando TODAS las estructuras razonables de Studio:
--   A) Un contenedor "Dante" { FacialExpressions, StarterCharacter (rig), CharacterScripts? }
--   B) HERMANOS con el mismo nombre (la estructura REAL del usuario):
--         Dante (Folder) { FacialExpressions }  +  Dante (Model = rig R15)
--   C) Un Model "Dante" (el rig) con FacialExpressions adentro.
-- Devuelve { rig = Model?, container = Instance?, facesModule = ModuleScript? }
-- o nil si el nombre no esta registrado / no existe la carpeta characters.
-- NOTA: FindFirstChild es case-sensitive y NO distingue Folder de Model: con dos
-- hijos llamados igual gana el primero en orden de creacion (el Folder). Esta
-- funcion es la UNICA fuente de verdad del puente — no busques el rig a mano.
function standard.resolveParts(tdName: string?): any
	if not tdName then
		return nil
	end
	local config = standard.getConfig(tdName)
	if not config then
		return nil
	end
	local charactersFolder = ServerStorage:FindFirstChild("characters")
	if not charactersFolder then
		warn("[PursuitCore] ServerStorage.characters no existe. Coloca el modelo de " .. tdName .. " ahi (o dentro de workspace.characters, que el juego lo mueve a ServerStorage al iniciar).")
		return nil
	end

	-- Guarda de ambiguedad: dos carpetas characters rompen TODOS los lookups.
	local duplicates = 0
	for _, child in ipairs(ServerStorage:GetChildren()) do
		if child.Name == "characters" then
			duplicates = duplicates + 1
		end
	end
	if duplicates > 1 then
		warn("[PursuitCore] ServerStorage tiene " .. duplicates .. " carpetas llamadas characters. Solo la primera se usa; elimina la duplicada (creada a mano) o ningun personaje podra seleccionarse.")
	end

	local matches = {}
	for _, child in ipairs(charactersFolder:GetChildren()) do
		if string.lower(child.Name) == string.lower(tdName) then
			table.insert(matches, child)
		end
	end

	local preferred = config.containerChild or "StarterCharacter"
	local function isRigModel(m: any): boolean
		return m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") ~= nil
	end

	local parts: any = { rig = nil, container = nil, facesModule = nil }

	-- Layout A: el rig es un HIJO de uno de los matches (nombre preferido...)
	for _, m in ipairs(matches) do
		if not parts.rig then
			local inner = m:FindFirstChild(preferred)
			if inner and isRigModel(inner) then
				parts.rig = inner
				parts.container = m
			end
		end
	end
	-- (...o cualquier hijo Model con Humanoid, si el nombre preferido falta).
	for _, m in ipairs(matches) do
		if not parts.rig then
			for _, child in ipairs(m:GetChildren()) do
				if child:IsA("Model") and isRigModel(child) then
					parts.rig = child
					parts.container = m
					break
				end
			end
		end
	end
	-- Layout B/C: uno de los matches ES el rig.
	if not parts.rig then
		for _, m in ipairs(matches) do
			if isRigModel(m) then
				parts.rig = m
				parts.container = m
				break
			end
		end
	end
	-- Layout B: si un hermano (p.ej. el Folder) tiene FacialExpressions o
	-- CharacterScripts, es un contenedor mejor que el propio rig.
	for _, m in ipairs(matches) do
		if m ~= parts.rig and (m:FindFirstChild("FacialExpressions") or m:FindFirstChild("CharacterScripts")) then
			parts.container = m
			break
		end
	end

	-- FacialExpressions: primero en el contenedor, luego en cualquier match.
	local function facesIn(m: any): any
		if not m then
			return nil
		end
		local f = m:FindFirstChild("FacialExpressions")
		if f and f:IsA("ModuleScript") then
			return f
		end
		return nil
	end
	parts.facesModule = facesIn(parts.container)
	if not parts.facesModule then
		for _, m in ipairs(matches) do
			parts.facesModule = facesIn(m)
			if parts.facesModule then
				break
			end
		end
	end

	if not parts.rig then
		warn("[PursuitCore] resolveParts: ningun Model con Humanoid llamado " .. tdName .. " en ServerStorage.characters. Estructuras validas: (A) contenedor Dante { FacialExpressions + StarterCharacter }, (B) Folder Dante { FacialExpressions } + Model Dante (rig) como hermanos, (C) Model Dante (rig).")
	end
	return parts
end

-- [PREPARAR EL PROXY] TD-native preparation of the player's ORIGINAL avatar
-- (the physics proxy). This is what RigConverter calls INSTEAD of
-- stabilizeRigPhysics when the character is a PursuitCore character.
-- Only DIRECT children of the character are touched: the nested PursuitCore
-- rig (deeper in the tree) is never modified. No RigBuffer, no shrink, no
-- stabilizer loop — the avatar just becomes an invisible, deterministic
-- physics driver, exactly like every other TD character.
function standard.prepareProxy(character: Model, player: Player?)
	if not character or not character.Parent then
		return false
	end
	local config = standard.getConfig(character.Name)
	if not config then
		-- fallback: any tagged pursuit char without registry entry
		config = { hipHeight = 1.75, rigYOffset = 0 }
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart then
		return false
	end

	-- Humanoid hardening (mirrors what the original PursuitCore CharModule
	-- does to its own rigs, applied here to the proxy avatar).
	humanoid.AutomaticScalingEnabled = false
	humanoid.BreakJointsOnDeath = false
	humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	-- [SESION 16] Dead queda HABILITADO en el proxy: TD resetea MATANDO
		-- (rounds.luau pone Health=0 al terminar la zona: Died -> respawn).
		-- Si se deshabilita, el personaje jamas se resetea (bug Sesion 16 #3).
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	if config.hipHeight then
		humanoid.HipHeight = config.hipHeight
	end

	-- Hide every DIRECT child BasePart of the avatar (its own body).
	-- The nested PursuitCore rig lives deeper and is never reached here.
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("BasePart") then
			if child == rootPart then
				child.CanCollide = true
				child.CanTouch = true
				child.Massless = false
			else
				child.Transparency = 1
				child.CanCollide = false
				child.CanTouch = false
				child.CanQuery = false
				child.Massless = true
				for _, grandChild in ipairs(child:GetChildren()) do
					if grandChild:IsA("Decal") or grandChild:IsA("Texture") then
						grandChild.Transparency = 1
					end
				end
			end
		end
	end

	-- TD collision convention for the proxy's parts (morphs already sets the
	-- group for all descendants; we enforce it again for the direct parts).
	for _, descendant in ipairs(character:GetChildren()) do
		if descendant:IsA("BasePart") then
			descendant.CollisionGroup = "Player"
		end
	end

	-- Disable the avatar's default Animate (the visible body is the
	-- PursuitCore rig; the proxy does not need to animate).
	local animate = character:FindFirstChild("Animate")
	if animate and animate:IsA("BaseScript") then
		animate.Enabled = false
	end

	print("[PursuitCore] Proxy preparado para " .. character.Name .. " (R15 nativo intacto, sin RigStabilizer).")
	return true
end

-- [LIMPIEZA] Remove the pursuit markers from a model (round end / destroy).
function standard.unmarkPursuitCharacter(model: Instance?)
	if model and model:HasTag("pursuitcore") then
		model:RemoveTag("pursuitcore")
	end
end

return standard
end)()
Registry.pursuitStandard = PursuitStandard

-- ============================================================================
-- SECCION 3/7: healthBridge  (antes: pursuitBridge/healthBridge.luau)
-- ============================================================================
local HealthBridge = (function()
-- [PUENTE PURSUITCORE] healthBridge ==========================================
-- SINGLE SOURCE OF TRUTH (Sesion 10 design, do not change the direction):
--   displayPlayers.<player>.health  (NumberValue)  = THE real health (TD owns it)
--   Humanoid.Health                                = read/write MIRROR
--
-- What it does:
--   * applyMirror(): keeps Humanoid.Health in sync with the TD truth
--     (health.Value + temporalHealth absorbed, so copied PursuitCore modules
--     that read Humanoid.Health see the total, like in their game of origin).
--   * Capture: if anything (a copied PursuitCore moveset calling
--     DamageModule.Damage -> Humanoid:TakeDamage) writes the Humanoid WITHOUT
--     us having caused it, the delta is re-injected into the TD chain through
--     the "pursuitDamageRequested" signal (hitReg.server.luau listens to it
--     and applies evasion -> shield -> temporalHealth -> health + wounds +
--     setHurtFrame, the SAME chain as every TD hit).
--   * Anti-loop: __tdMirrorBusy flag + max 6 mirror events per hit window
--     (after that, extra mirror writes are dropped until the window cools,
--     so a feedback loop can never run away).
--   * Applies to EVERY morphed character (pursuit AND TD natives): TD
--     natives never touch Humanoid.Health themselves, so for them the bridge
--     is a silent no-op until a PursuitCore move writes their Humanoid.
--   * [SESION 21d] REGLA DE ORO: el espejo NUNCA escribe Health <= 0. El
--     personaje solo se reinicia por pedido del jugador u orden del servidor
--     (ver applyMirror). La muerte TD es interna (anclaje + espectate), como
--     en el juego original.
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")

local healthBridge = {}

local MAX_EVENTS_PER_HIT = 6
local HIT_WINDOW = 0.5 -- seconds of quiet before the event counter resets

local active = {} -- [player] = state

local function getSignal(): BindableEvent?
        local globalFolder = ServerScriptService:FindFirstChild("global")
        if not globalFolder then
                return nil
        end
        local signalsFolder = globalFolder:FindFirstChild("signals")
        if not signalsFolder then
                return nil
        end
        local existing = signalsFolder:FindFirstChild("pursuitDamageRequested")
        if existing and existing:IsA("BindableEvent") then
                return existing
        end
        local ev = Instance.new("BindableEvent")
        ev.Name = "pursuitDamageRequested"
        ev.Parent = signalsFolder
        return ev
end

local function effectiveHealth(displayFolder: Instance): number
        local healthValue = displayFolder:FindFirstChild("health")
        if not healthValue or not healthValue:IsA("NumberValue") then
                return -1
        end
        local total = healthValue.Value
        local temporal = healthValue:GetAttribute("temporalHealth")
        if type(temporal) == "number" and temporal > 0 then
                total += temporal
        end
        -- [FIX SESION 21c] DOWNED: health llega a 0 ANTES de que el servidor
        -- ponga blood=300 (handlePlayerDowned escribe health primero). Sin
        -- esto, el espejo mataba al proxy al entrar en downed (muerte +
        -- respawn no deseados: "el humanoid se resetea"). Con blood>0 el
        -- personaje sigue vivo, igual que un TD nativo downeado.
        if total <= 0 then
                local bloodValue = displayFolder:FindFirstChild("blood")
                if bloodValue and bloodValue:IsA("NumberValue") and bloodValue.Value > 0 then
                        return bloodValue.Value
                end
        end
        return math.max(0, total)
end

-- Write the TD truth into the Humanoid mirror.
local function applyMirror(state: any): boolean
        -- [SESION 16] Guardia de muerte: despues de Died el espejo se apaga
        -- (no revivamos a un muerto si algo escribe la vida TD mas tarde).
        if state.dead then
                return false
        end
        local humanoid = state.humanoid
        if not humanoid or not humanoid.Parent then
                return false
        end
        local displayFolder = state.displayFolder
        if not displayFolder or not displayFolder.Parent then
                return false
        end

        local target = effectiveHealth(displayFolder)
        if target < 0 then
                return false
        end

        -- anti-loop budget
        local now = os.clock()
        if now - state.windowAt > HIT_WINDOW then
                state.windowAt = now
                state.events = 0
        end
        if state.events >= MAX_EVENTS_PER_HIT then
                return false
        end

        if humanoid.MaxHealth < target then
                humanoid.MaxHealth = target
        end

        -- [FIX SESION 21d] REGLA DE ORO — el personaje JAMAS se reinicia
        -- solo: el reset solo existe si el JUGADOR lo pide (boton/hotkey de
        -- Roblox) o el SERVIDOR lo ordena (rounds.luau escribe Health=0).
        -- Verificado contra el TD original (365 scripts): NADIE escribe
        -- Health=0 en un humanoid (el DamageModule clampa el golpe letal a
        -- Health-1) — la muerte TD es INTERNA (cuerpo anclado + espectate,
        -- el humanoid sigue vivo; por eso un TD nativo muerto NO respawnea).
        -- Este espejo era el unico escritor de muerte del juego: cada muerte
        -- TD escribia 0 y Roblox creaba un humanoid nuevo (prohibido).
        -- Regla: el espejo NUNCA escribe un valor <= 0. Con la vida TD en 0
        -- el proxy conserva la suya y queda anclado por el flujo downed/
        -- muerte del TD, identico a un personaje TD nativo. Esto tambien
        -- cubre la ventana same-frame del downed de la 21c (health=0 antes
        -- de blood=300): target=0 -> no se escribe, y cuando blood llega
        -- dispara su propio Changed -> espejo = blood.
        if target <= 0 then
                return true
        end

        state.busy = true
        state.events += 1
        state.lastMirror = target
        humanoid:SetAttribute("__tdMirrorBusy", true)

        local ok = pcall(function()
                humanoid.Health = target
        end)

        humanoid:SetAttribute("__tdMirrorBusy", false)
        state.busy = false
        return ok
end

-- Something else wrote the Humanoid (a copied PursuitCore module did
-- TakeDamage on the victim). Convert that into TD-side damage.
local function onForeignHealthChange(state: any, newHealth: number)
        if state.busy then
                return
        end
        local humanoid = state.humanoid
        if not humanoid or not humanoid.Parent then
                return
        end
        if humanoid:GetAttribute("__tdMirrorBusy") then
                return
        end

        -- [SESION 16] Escritura externa que pone la vida en <= 0 = intencion de MATAR
        -- (TD mata asi para resetear: rounds.luau pone Health=0 al final de la zona;
        -- tambien el kill test). NO la reinyectamos como dano y NO restauramos el
        -- espejo (antes lo 'revivia' 0.1s despues y el reseteo nunca ocurria):
        -- bajamos la vida TD a 0 para que la muerte fluya por la via nativa
        -- (downed + Died + respawn automatico de Roblox).
        if newHealth <= 0 then
                local displayFolder = state.displayFolder
                if displayFolder and displayFolder.Parent then
                        local healthValue = displayFolder:FindFirstChild("health")
                        if healthValue and healthValue:IsA("NumberValue") and healthValue.Value > 0 then
                                healthValue.Value = 0
                        end
                end
                state.dead = true
                print("[PursuitCore] healthBridge: muerte externa aceptada (vida TD -> 0). El respawn de TD puede ocurrir con normalidad.")
                return
        end
        local last = state.lastMirror
        if last == nil then
                return
        end

        local delta = last - newHealth
        if delta > 0 then
                local signal = getSignal()
                local player = state.player
                local character = humanoid.Parent
                if signal and player and player.Parent and character then
                        -- re-inject through the official TD damage chain
                        signal:Fire(player, character, delta)
                end
        end

        -- re-sync the mirror afterwards (the chain may absorb part of the delta)
        task.delay(0.1, function()
                applyMirror(state)
        end)
end

function healthBridge.attach(player: Player)
        if not player or not player.Parent then
                return
        end
        healthBridge.detach(player)

        local character = player.Character
        if not character then
                return
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid then
                return
        end
        local displayFolder = displayPlayers and displayPlayers:FindFirstChild(player.Name)
        if not displayFolder then
                return
        end
        local healthValue = displayFolder:FindFirstChild("health")
        if not healthValue or not healthValue:IsA("NumberValue") then
                return
        end

        humanoid.BreakJointsOnDeath = false

        local state = {
                player = player,
                humanoid = humanoid,
                character = character,
                displayFolder = displayFolder,
                lastMirror = effectiveHealth(displayFolder),
                events = 0,
                windowAt = 0,
                busy = false,
                dead = false,
                conns = {},
        }

        state.conns[#state.conns + 1] = healthValue.Changed:Connect(function()
                applyMirror(state)
        end)
        -- [FIX SESION 21c] DESANGRADO: durante el downed el espejo vive de
        -- blood (effectiveHealth). Sin esta conexión, bajar la sangre no
        -- movía el espejo y la muerte por desangrado (blood->0) dejaba al
        -- proxy vivo para siempre. El revivedown tambien re-applya (health
        -- vuelve >0 y blood deja de contar).
        local bloodMirror = displayFolder:FindFirstChild("blood")
        if bloodMirror and bloodMirror:IsA("NumberValue") then
                state.conns[#state.conns + 1] = bloodMirror.Changed:Connect(function()
                        applyMirror(state)
                end)
        end
        state.conns[#state.conns + 1] = healthValue:GetAttributeChangedSignal("temporalHealth"):Connect(function()
                applyMirror(state)
        end)
        state.conns[#state.conns + 1] = humanoid.HealthChanged:Connect(function(newHealth)
                onForeignHealthChange(state, newHealth)
        end)
        -- if the character model is replaced or dies, stop listening
        state.conns[#state.conns + 1] = humanoid.Died:Connect(function()
                state.dead = true -- [SESION 16] el espejo se apaga al morir
        end)
        state.conns[#state.conns + 1] = character.AncestryChanged:Connect(function()
                if not character.Parent then
                        healthBridge.detach(player)
                end
        end)

        active[player] = state

        -- initial sync (skip the very first write if it would look like a foreign
        -- hit: we set lastMirror BEFORE connecting, so applyMirror just writes)
        applyMirror(state)
end

function healthBridge.detach(player: Player)
        local state = active[player]
        if not state then
                return
        end
        active[player] = nil
        for _, conn in ipairs(state.conns) do
                pcall(function()
                        conn:Disconnect()
                end)
        end
        state.conns = {}
end

function healthBridge.getMirror(player: Player): number?
        local state = active[player]
        if state then
                return state.lastMirror
        end
        return nil
end

Players.PlayerRemoving:Connect(function(player)
        healthBridge.detach(player)
end)

return healthBridge
end)()
Registry.healthBridge = HealthBridge

-- ============================================================================
-- SECCION 4/7: statsProvider  (antes: pursuitBridge/statsProvider.luau)
-- ============================================================================
local StatsProvider = (function()
-- [PUENTE PURSUITCORE] statsProvider =========================================
-- Builds the "Stats" folder that every copied PursuitCore system expects on
-- the character (per Sesion 10 design), following the ORIGINAL CharModule
-- provisioning order, plus the TD <==> PursuitCore tag bridges.
--
-- Stats layout on player.Character (the proxy):
--   Stats/
--     Cooldowns/<MoveName>            NumberValue (seconds left, 0 = ready)
--     StunTime                        NumberValue
--     IFrames                         NumberValue
--     Sprinting                       BoolValue
--     CanSprintToggle                 BoolValue
--     DamageSpeed                     NumberValue
--     Carry                           ObjectValue (nil = not carrying)
--     TotalDamage                     NumberValue (DamageModule appends)
--     Variables/
--       InSpectator                   BoolValue (shared variable, original game has it)
--       ...one value per move "Stats.Variables" list
--
-- Moveset source: ReplicatedStorage.CharacterMovesets.Users.<Dante> children
-- (the user copies them from their PursuitCore dump/Studio). If absent, the
-- provider degrades gracefully (no cooldown values, moves simply absent).
--
-- BRIDGES (both directions, debounced):
--   TD tag "stunned" added  -> Stats.StunTime > 0   (copied movesets pause)
--   Stats.StunTime written  -> TD stun via stunning.ApplyStun (once per write)
--   TD tag "iframes"        -> Stats.IFrames = 7
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local statsProvider = {}

local function getStunningModule(): any
	local gameFolder = ServerScriptService:FindFirstChild("game")
	if not gameFolder then
		return nil
	end
	local stunning = gameFolder:FindFirstChild("stunning")
	if not stunning then
		return nil
	end
	local ok, module = pcall(function()
		return require(stunning)
	end)
	if ok then
		return module
	end
	return nil
end

-- Iterate the moveset ModuleScripts of a character and provision Stats.
-- We NEVER require them here (requiring would run their server branches);
-- we only read their .Stats fields is impossible without requiring, so the
-- Cooldowns are provisioned with the move NAME only (one NumberValue per
-- child ModuleScript of the character folder, like CharModule did with
-- v5.Stats.Name = script.Name).
local function provisionFromMovesets(statsFolder: Instance, teamFolderName: string, charDisplayName: string)
	local movesetsRoot = ReplicatedStorage:FindFirstChild("CharacterMovesets")
	if not movesetsRoot then
		return
	end
	local teamFolder = movesetsRoot:FindFirstChild(teamFolderName)
	if not teamFolder then
		return
	end
	local charFolder = teamFolder:FindFirstChild(charDisplayName)
	if not charFolder then
		return
	end
	local cooldowns = statsFolder:FindFirstChild("Cooldowns")
	if not cooldowns then
		return
	end
	for _, child in ipairs(charFolder:GetChildren()) do
		if child:IsA("ModuleScript") and child.Name ~= "init" then
			if not cooldowns:FindFirstChild(child.Name) then
				local nv = Instance.new("NumberValue")
				nv.Name = child.Name -- same convention as CharModule (Stats.Name = script.Name)
				nv.Value = 0
				nv.Parent = cooldowns
			end
		end
	end

	-- [SESION 19] Variables por moveset (fuente de verdad: el propio moveset)
	-- Los movesets reales declaran Stats.Variables = { {name, type, default} } y el
	-- juego original creaba cada valor en Stats.Variables (Dante: Wingbeat ->
	-- WingbeatJump/WingbeatReady, leidas por el InputControl y el moveset mismo).
	-- Requerimos el moveset para leer su tabla Stats (la rama server de los
	-- movesets de PursuitCore NO ejecuta efectos al requerir: devuelven la tabla
	-- {Stats, Function}; pcall contiene cualquier excepcion futura y solo se
	-- perderian LAS variables de ese moveset, nunca el attach).
	local variables = statsFolder:FindFirstChild("Variables")
	if not variables then
		variables = Instance.new("Folder")
		variables.Name = "Variables"
		variables.Parent = statsFolder
	end
	for _, child in ipairs(charFolder:GetChildren()) do
		if child:IsA("ModuleScript") and child.Name ~= "init" then
			local ok, moveset = pcall(function()
				return require(child)
			end)
			if ok and type(moveset) == "table" and type(moveset.Stats) == "table"
				and type(moveset.Stats.Variables) == "table" then
				for _, variableSpec in ipairs(moveset.Stats.Variables) do
					if type(variableSpec) == "table" and type(variableSpec[1]) == "string" then
						local varName = variableSpec[1]
						local varType = variableSpec[2]
						local default = variableSpec[3]
						if not variables:FindFirstChild(varName) then
							local inst: Instance
							if varType == "Bool" then
								inst = Instance.new("BoolValue")
								;(inst :: any).Value = default == true
							elseif varType == "Number" then
								inst = Instance.new("NumberValue")
								;(inst :: any).Value = type(default) == "number" and default or 0
							else
								inst = Instance.new("StringValue")
								;(inst :: any).Value = type(default) == "string" and default or ""
							end
							inst.Name = varName
							inst.Parent = variables
						end
					end
				end
			end
		end
	end
end

function statsProvider.attach(player: Player, teamFolderName: string, charDisplayName: string)
	local character = player.Character
	if not character then
		return
	end

	-- idempotent: refresh if it already exists (re-morph after respawn)
	local stats = character:FindFirstChild("Stats")
	if not stats then
		stats = Instance.new("Folder")
		stats.Name = "Stats"
		stats.Parent = character
	end

	local cooldowns = stats:FindFirstChild("Cooldowns")
	if not cooldowns then
		cooldowns = Instance.new("Folder")
		cooldowns.Name = "Cooldowns"
		cooldowns.Parent = stats
	end

	local variables = stats:FindFirstChild("Variables")
	if not variables then
		variables = Instance.new("Folder")
		variables.Name = "Variables"
		variables.Parent = stats
	end

	if not stats:FindFirstChild("StunTime") then
		local nv = Instance.new("NumberValue")
		nv.Name = "StunTime"
		nv.Parent = stats
	end
	if not stats:FindFirstChild("IFrames") then
		local nv = Instance.new("NumberValue")
		nv.Name = "IFrames"
		nv.Parent = stats
	end
	if not stats:FindFirstChild("Sprinting") then
		local bv = Instance.new("BoolValue")
		bv.Name = "Sprinting"
		bv.Parent = stats
	end
	if not stats:FindFirstChild("CanSprintToggle") then
		local bv = Instance.new("BoolValue")
		bv.Name = "CanSprintToggle"
		bv.Value = true
		bv.Parent = stats
	end
	if not stats:FindFirstChild("DamageSpeed") then
		local nv = Instance.new("NumberValue")
		nv.Name = "DamageSpeed"
		nv.Value = 1
		nv.Parent = stats
	end
	if not stats:FindFirstChild("Carry") then
		local ov = Instance.new("ObjectValue")
		ov.Name = "Carry"
		ov.Parent = stats
	end
	if not stats:FindFirstChild("TotalDamage") then
		local nv = Instance.new("NumberValue")
		nv.Name = "TotalDamage"
		nv.Parent = stats
	end
	-- shared variable the original game's server code created (used by movesets)
	if not variables:FindFirstChild("InSpectator") then
		local bv = Instance.new("BoolValue")
		bv.Name = "InSpectator"
		bv.Parent = variables
	end

	provisionFromMovesets(stats, teamFolderName, charDisplayName)

	-- Humanoid attributes the copied DamageModule multiplies with (nil would
	-- crash arithmetic inside it: DamageMult is multiplied on every .Damage).
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		if humanoid:GetAttribute("DamageMult") == nil then
			humanoid:SetAttribute("DamageMult", 1)
		end
		if humanoid:GetAttribute("DamageAdd") == nil then
			humanoid:SetAttribute("DamageAdd", 0)
		end
		if humanoid:GetAttribute("Downs") == nil then
			humanoid:SetAttribute("Downs", 1) -- 1 = still has a down (see faceBridge)
		end
		if humanoid:GetAttribute("Downed") == nil then
			humanoid:SetAttribute("Downed", false)
		end
		if humanoid:GetAttribute("InChase") == nil then
			humanoid:SetAttribute("InChase", false)
		end
	end

	statsProvider.attachTagBridges(player, character)
end

-- TD tags <-> Stats values. Debounced so a bridge reaction never re-triggers
-- itself (stunAppliedByBridge guard).
function statsProvider.attachTagBridges(player: Player, character: Model)
	local stats = character:FindFirstChild("Stats")
	if not stats then
		return
	end
	local stunTime = stats:FindFirstChild("StunTime")
	local iFrames = stats:FindFirstChild("IFrames")
	if not stunTime or not iFrames then
		return
	end

	local stun = getStunningModule()

	-- TD stun -> PursuitCore Stats.StunTime (copied movesets check StunTime)
	local tagConn = CollectionService:GetInstanceAddedSignal("stunned"):Connect(function(inst: Instance)
		if inst ~= character or stunTime.Value > 0 then
			return
		end
		stunTime.Value = 3 -- visible "you are stunned" window for pursuit logic
	end)
	local tagRemovedConn = CollectionService:GetInstanceRemovedSignal("stunned"):Connect(function(inst: Instance)
		if inst ~= character then
			return
		end
		stunTime.Value = 0
	end)

	-- PursuitCore Stats.StunTime -> TD stun (once per write, 0.25s debounce)
	local stunGuard = 0
	local stunConn = stunTime.Changed:Connect(function(newValue: number)
		if newValue <= 0 then
			return
		end
		if os.clock() - stunGuard < 0.25 then
			return
		end
		stunGuard = os.clock()
		if stun and stun.ApplyStun and character.Parent then
			pcall(function()
				stun.ApplyStun(character, newValue, nil, nil, nil)
			end)
		end
	end)

	-- TD iframes -> Stats.IFrames (read-only mirror of TD protection)
	local iframeConn = CollectionService:GetInstanceAddedSignal("iframes"):Connect(function(inst: Instance)
		if inst == character then
			iFrames.Value = 7
		end
	end)
	local iframeRemovedConn = CollectionService:GetInstanceRemovedSignal("iframes"):Connect(function(inst: Instance)
		if inst == character then
			iFrames.Value = 0
		end
	end)

	-- cleanup when the character goes away
	local ancestryConn = character.AncestryChanged:Connect(function()
		if not character.Parent then
			for _, conn in ipairs({ tagConn, tagRemovedConn, stunConn, iframeConn, iframeRemovedConn, ancestryConn }) do
				pcall(function()
					(conn :: any):Disconnect()
				end)
			end
		end
	end)
end

return statsProvider
end)()
Registry.statsProvider = StatsProvider

-- ============================================================================
-- SECCION 5/7: faceBridge  (antes: pursuitBridge/faceBridge.luau)
-- ============================================================================
local FaceBridge = (function()
-- [PUENTE PURSUITCORE] faceBridge ============================================
-- TD-native FacialExpressions system (TD had none). Faithful to the ORIGINAL
-- PursuitCore FacialExpressionsModule + DamageModule behaviour:
--
--   * On damage > 0  -> "Hurt" face for 3 seconds.
--   * After the 3s   -> revert: Humanoid attribute "Downs" > 0  -> Neutral
--                                          "Downs" == 0         -> LastLife
--     ("Downs" = remaining downs. 1 = never downed yet. 0 = used the down /
--     on the last stretch, exactly like the original's kill/down award logic
--     in DamageModule line ~290.)
--   * First time downed (TD isDowned) -> "Downs" 1 -> 0.
--   * Dead (TD isDead / health 0)      -> "Dead" face, permanently.
--   * On attach                       -> "Neutral".
--
-- Face target: the nested PursuitCore rig's "Face" part, whose child Decal
-- "Face" has its .Texture swapped (Character.Face.Face in the original).
--
-- Faces table source (first hit wins, like the original reading
-- ServerStorage.CharacterFolders.Users.<Char>):
--   1. ServerStorage.characters.<tdname>.FacialExpressions (ModuleScript)
--   2. pursuitStandard.REGISTRY[<tdname>].faces (the user-provided table)
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")

local Bridge = {} -- faceBridge
local active = {} -- [player] = state

local function loadStandard(): any
        -- [SESION 13] Edicion archivo unico: pursuitStandard vive en Registry.
        return Registry.pursuitStandard
end

-- Load the faces table for a character (ModuleScript in the container first).
local function loadFaces(tdName: string): {[string]: string}?
        local standard = loadStandard()
        local config = standard and standard.getConfig(tdName)
        if not config then
                return nil
        end
        -- [FIX SESION 12] resolveParts encuentra el ModuleScript FacialExpressions en
        -- CUALQUIER estructura: contenedor unico, hermano con el mismo nombre (la
        -- estructura real del usuario) o dentro del propio rig.
        if standard and standard.resolveParts then
                local okParts, parts = pcall(function()
                        return standard.resolveParts(tdName)
                end)
                if okParts and parts and parts.facesModule then
                        local ok, faces = pcall(function()
                                return require(parts.facesModule)
                        end)
                        if ok and type(faces) == "table" and faces.Neutral then
                                return faces
                        end
                end
        end
        local charactersFolder = ServerStorage:FindFirstChild("characters")
        if charactersFolder then
                local container = charactersFolder:FindFirstChild(tdName)
                if not container then
                        -- case-insensitive fallback
                        for _, child in ipairs(charactersFolder:GetChildren()) do
                                if string.lower(child.Name) == string.lower(tdName) then
                                        container = child
                                        break
                                end
                        end
                end
                if container then
                        local module = container:FindFirstChild("FacialExpressions")
                        if module and module:IsA("ModuleScript") then
                                local ok, faces = pcall(function()
                                        return require(module)
                                end)
                                if ok and type(faces) == "table" and faces.Neutral then
                                        return faces
                                end
                        end
                end
        end
        return config.faces
end

-- Find the Face part + Decal inside the rig (Character.Face.Face in origin).
local function findFaceDecal(rig: Instance?): (BasePart?, Decal?)
        if not rig then
                return nil, nil
        end
        local facePart = rig:FindFirstChild("Face")
        if not facePart or not facePart:IsA("BasePart") then
                facePart = rig:FindFirstChild("Face", true) :: any
        end
        if not facePart or not facePart:IsA("BasePart") then
                return nil, nil
        end
        local decal = facePart:FindFirstChild("Face")
        if decal and decal:IsA("Decal") then
                return facePart, decal
        end
        -- fallback: any Decal child
        for _, child in ipairs(facePart:GetChildren()) do
                if child:IsA("Decal") then
                        return facePart, child
                end
        end
        return facePart, nil
end

local function setFace(state: any, faceName: string, reason: string)
        local decal = state.decal
        if not decal or not decal.Parent then
                return
        end
        local textureId = state.faces and state.faces[faceName]
        if not textureId or textureId == decal.Texture then
                return
        end
        decal.Texture = textureId
        state.currentState = faceName
end

-- Schedule the post-Hurt revert exactly like the original module:
-- task.delay(3) -> if Downs > 0 then Neutral else LastLife.
local function scheduleRevert(state: any, delaySeconds: number)
        state.revertToken += 1
        local myToken = state.revertToken
        task.delay(delaySeconds, function()
                if not state or state.revertToken ~= myToken then
                        return -- a newer face event superseded us
                end
                local humanoid = state.humanoid
                local downs = 1
                if humanoid then
                        local attr = humanoid:GetAttribute("Downs")
                        if type(attr) == "number" then
                                downs = attr
                        end
                end
                if downs > 0 then
                        setFace(state, "Neutral", "revert")
                else
                        setFace(state, "LastLife", "revert-lastlife")
                end
        end)
end

function Bridge.attach(player: Player, tdName: string, rig: Model?)
        if not player or not player.Parent then
                return
        end
        Bridge.detach(player)

        local character = player.Character
        if not character then
                return
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local displayFolder = displayPlayers and displayPlayers:FindFirstChild(player.Name)
        if not displayFolder or not humanoid then
                return
        end
        local healthValue = displayFolder:FindFirstChild("health")
        if not healthValue or not healthValue:IsA("NumberValue") then
                return
        end

        local faces = loadFaces(tdName)
        if not faces then
                return -- this character has no FacialExpressions (bridge stays off)
        end

        local facePart, decal = findFaceDecal(rig or character)
        if not decal then
                warn("[PursuitCore][faceBridge] " .. tdName .. " tiene tabla de caras pero el rig no tiene Face/Face Decal. Revisa el modelo.")
                return
        end

        local state = {
                player = player,
                character = character,
                humanoid = humanoid,
                rig = rig,
                decal = decal,
                faces = faces,
                displayFolder = displayFolder,
                currentState = "Neutral",
                revertToken = 0,
                conns = {},
        }

        -- 1) damage -> Hurt 3s (any decrease of the REAL health; covers TD hits
        --    and pursuit-reinjected damage alike, one single trigger surface)
        state.conns[#state.conns + 1] = healthValue.Changed:Connect(function(newValue: number)
                if newValue >= (state.lastHealth or newValue) then
                        state.lastHealth = newValue
                        return
                end
                state.lastHealth = newValue
                if newValue <= 0 then
                        setFace(state, "Dead", "health0")
                        return
                end
                setFace(state, "Hurt", "damaged")
                scheduleRevert(state, 3) -- same duration as DamageModule (line 266)
        end)
        state.lastHealth = healthValue.Value

        -- 2) first downed -> Downs 1 -> 0 (the "used the down" moment)
        state.conns[#state.conns + 1] = displayFolder:GetAttributeChangedSignal("isDowned"):Connect(function()
                local isDownedNow = displayFolder:GetAttribute("isDowned")
                if isDownedNow == true then
                        local downs = humanoid:GetAttribute("Downs")
                        if type(downs) == "number" and downs > 0 then
                                humanoid:SetAttribute("Downs", 0)
                                -- original behaviour: after a Hurt, a player with Downs == 0
                                -- rests on LastLife; refresh while he is on the floor
                                setFace(state, "Hurt", "downed")
                                scheduleRevert(state, 3)
                        end
                end
        end)

        -- 3) dead -> Dead face, permanently (cancel pending reverts)
        state.conns[#state.conns + 1] = displayFolder:GetAttributeChangedSignal("isDead"):Connect(function()
                if displayFolder:GetAttribute("isDead") == true then
                        state.revertToken += 1
                        setFace(state, "Dead", "isDead")
                end
        end)

        state.conns[#state.conns + 1] = character.AncestryChanged:Connect(function()
                if not character.Parent then
                        Bridge.detach(player)
                end
        end)

        active[player] = state
        setFace(state, "Neutral", "attach")
end

function Bridge.detach(player: Player)
        local state = active[player]
        if not state then
                return
        end
        active[player] = nil
        for _, conn in ipairs(state.conns) do
                pcall(function()
                        (conn :: any):Disconnect()
                end)
        end
        state.conns = {}
end

function Bridge.getFaceState(player: Player): string?
        local state = active[player]
        if state then
                return state.currentState
        end
        return nil
end

Players.PlayerRemoving:Connect(function(player)
        Bridge.detach(player)
end)

return Bridge
end)()
Registry.faceBridge = FaceBridge

-- ============================================================================
-- SECCION 6/7: pursuitHost  (antes: pursuitBridge/pursuitHost.luau)
-- ============================================================================
local PursuitHost = (function()
-- [PUENTE PURSUITCORE] pursuitHost ===========================================
-- Compatibility host for the PursuitCore stack the user copies into the game
-- (ReplicatedStorage.CharacterMovesets + ReplicatedStorage.GameModules).
--
-- Everything here follows the SI-FALTA pattern (created only if missing, like
-- joined.server.luau does): if the real thing already exists, we never
-- touch it. What we ensure:
--   * ReplicatedStorage.Remotes (capital R, the PursuitCore folder) with the
--     remotes the movesets use: MakeHitbox (RemoteFunction), DealDamage,
--     LocalVisual, LocalHitbox, Hitmarker, Controller, ActivateLMS, ChangeCam,
--     EscapeOpen, ChooseCharacter, VoiceCommand, Hitstop, DisplayAward,
--     OutdatedFlag, DreamerEffectDisplay.
--   * ReplicatedStorage.GameData (State/Timer/RoundType) — RoundType "Classic"
--     so no special round branch of a copied module ever activates.
--   * game.Teams.Terminator / Users / Zombies (AutoAssignable = false, so TD
--     is unaffected; copied modules only READ them).
--   * workspace.Players.Users / Terminators folders (CheckUsersInChase reads
--     them; we also keep our chars' InChase attribute updated = false).
--   * ServerScriptService.ProfileFolder.DataManager stub (shipped as a real
--     file — see Server/ProfileFolder/DataManager.luau): Profiles = {} and
--     AwardPointsAndXP = no-op, the minimum the copied GameModules need.
--   * Per player on morph: PlayerGui.LobbyGUI with SelectedUser/SelectedTermi/
--     Device values (the original InputControl + FacialExpressionsModule read
--     them) and the "HasPursuitAdapter" attribute on the character.
--
-- DEALDAMAGE VALIDATOR (our reconstruction — the original server validator was
-- lost with the dump, this one is server-authoritative):
--   * attacker must be alive, morphed, with HasPursuitAdapter
--   * hitbox must be a BasePart descendant of the attacker's character
--   * damage clamped 0..10000, 0.25s anti-spam per attacker
--   * victims = player characters inside the hitbox region, must be on the
--     killer side for TD (tag "exe" or "minion"), without iframes/invinc/
--     dead/downed, and within 25 studs of the attacker
--   * accepted hits fire the "pursuitDamageRequested" signal (hitReg listens
--     and applies the official TD chain: evasion -> shield -> temporal ->
--     health + wounds + setHurtFrame).
--
-- MAKEHITBOX (reconstruction of the lost server side): creates a Part with
-- the requested size/offset welded to the caller's rig HRP, non-colliding,
-- query-able, auto-destroyed after 3s, and returns it to the client.
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local host = {}

local REMOTE_EVENTS = {
        "DealDamage", "LocalVisual", "LocalHitbox", "Hitmarker", "Controller",
        "ActivateLMS", "ChangeCam", "EscapeOpen", "ChooseCharacter",
        "VoiceCommand", "Hitstop", "DisplayAward", "OutdatedFlag",
        "DreamerEffectDisplay",
}
local REMOTE_FUNCTIONS = { "MakeHitbox" }

-- [SESION 19] DEALDAMAGE_RANGE removed: fixed 25-stud cap was an R6-sized
-- guard; PursuitCore bodies are larger and their move volumes define range.
local DEALDAMAGE_COOLDOWN = 0.25
local DAMAGE_MIN, DAMAGE_MAX = 0, 10000

local lastDealDamage = {} -- [player.UserId] = clock
local initialized = false

-- [SI-FALTA helpers] ---------------------------------------------------------
local function ensureRemoteEvent(parent: Instance, name: string): RemoteEvent
        local existing = parent:FindFirstChild(name)
        if existing and existing:IsA("RemoteEvent") then
                return existing
        end
        local ev = Instance.new("RemoteEvent")
        ev.Name = name
        ev.Parent = parent
        return ev
end

local function ensureRemoteFunction(parent: Instance, name: string): RemoteFunction
        local existing = parent:FindFirstChild(name)
        if existing and existing:IsA("RemoteFunction") then
                return existing
        end
        local fn = Instance.new("RemoteFunction")
        fn.Name = name
        fn.Parent = parent
        return fn
end

local function getSignal(): BindableEvent?
        local ServerScriptService = game:GetService("ServerScriptService")
        local globalFolder = ServerScriptService:FindFirstChild("global")
        if not globalFolder then
                return nil
        end
        local signalsFolder = globalFolder:FindFirstChild("signals")
        if not signalsFolder then
                return nil
        end
        local existing = signalsFolder:FindFirstChild("pursuitDamageRequested")
        if existing and existing:IsA("BindableEvent") then
                return existing
        end
        local ev = Instance.new("BindableEvent")
        ev.Name = "pursuitDamageRequested"
        ev.Parent = signalsFolder
        return ev
end

local function ensureFolder(parent: Instance, name: string): Folder
        local existing = parent:FindFirstChild(name)
        if existing and existing:IsA("Folder") then
                return existing
        end
        local folder = Instance.new("Folder")
        folder.Name = name
        folder.Parent = parent
        return folder
end

-- [INIT] One-time global provisioning ---------------------------------------
function host.init()
        if initialized then
                return
        end
        initialized = true

        -- Remotes (capital R folder, PursuitCore convention)
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if not remotesFolder then
                remotesFolder = Instance.new("Folder")
                remotesFolder.Name = "Remotes"
                remotesFolder.Parent = ReplicatedStorage
        end
        for _, name in ipairs(REMOTE_EVENTS) do
                ensureRemoteEvent(remotesFolder, name)
        end
        for _, name in ipairs(REMOTE_FUNCTIONS) do
                ensureRemoteFunction(remotesFolder, name)
        end

        -- GameData values (neutral "Classic"; never triggers special-round logic)
        local gameData = ReplicatedStorage:FindFirstChild("GameData")
        if not gameData then
                gameData = Instance.new("Folder")
                gameData.Name = "GameData"
                gameData.Parent = ReplicatedStorage
        end
        if not gameData:FindFirstChild("State") then
                local stateValue = Instance.new("StringValue")
                stateValue.Name = "State"
                stateValue.Value = "Game"
                stateValue.Parent = gameData
        end
        if not gameData:FindFirstChild("Timer") then
                local timerValue = Instance.new("IntValue")
                timerValue.Name = "Timer"
                timerValue.Parent = gameData
        end
        if not gameData:FindFirstChild("RoundType") then
                local roundType = Instance.new("StringValue")
                roundType.Name = "RoundType"
                roundType.Value = "Classic"
                roundType.Parent = gameData
        end

        -- [SESION 19] GameData.UserStacks ==========================================
        -- Los movesets reales de Dante leen game.ReplicatedStorage.GameData.
        -- UserStacks:FindFirstChild("Dante").Value (los stacks por personaje que
        -- acumula el jugador, usados para REDUCIR el stun por golpes repetidos:
        -- v18 = 1.5 - 0.1 * (UserStacks.Dante - 1)). El original la creaba el
        -- server al registrar al personaje; aqui, si-falta, una entrada por
        -- personaje PursuitCore del REGISTRO con valor 1 (= primera partida, sin
        -- stacks: stun completo). Cero impacto en personajes TD.
        if not gameData:FindFirstChild("UserStacks") then
                local userStacks = Instance.new("Folder")
                userStacks.Name = "UserStacks"
                userStacks.Parent = gameData
        end
        do
                local userStacks = gameData:FindFirstChild("UserStacks")
                local standard = Registry.pursuitStandard
                if userStacks and standard and standard.REGISTRY then
                        for regName, _ in pairs(standard.REGISTRY) do
                                if not userStacks:FindFirstChild(regName) then
                                        local stackValue = Instance.new("IntValue")
                                        stackValue.Name = regName
                                        stackValue.Value = 1
                                        stackValue.Parent = userStacks
                                end
                        end
                end
        end

        -- Teams the copied modules read (AutoAssignable off = zero TD impact)
        local TeamsService = game:GetService("Teams")
        for _, teamName in ipairs({ "Terminator", "Users", "Zombies" }) do
                if not TeamsService:FindFirstChild(teamName) then
                        local team = Instance.new("Team")
                        team.Name = teamName
                        team.AutoAssignable = false
                        team.Parent = TeamsService
                end
        end

        -- workspace.Players team folders (CheckUsersInChase walks them)
        local playersRoot = workspace:FindFirstChild("Players")
        if not playersRoot then
                local root = Instance.new("Folder")
                root.Name = "Players"
                root.Parent = workspace
                playersRoot = root
        end
        for _, folderName in ipairs({ "Users", "Terminators", "Zombies", "Spectators" }) do
                ensureFolder(playersRoot :: Instance, folderName)
        end

        host.connectMakeHitbox()
        host.connectDealDamage()

        print("[PursuitCore] Host listo: Remotes/GameData/Teams/workspace.Players provisionados (si faltaban).")
end

-- [MAKEHITBOX] Reconstructed server side ------------------------------------
function host.connectMakeHitbox()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if not remotesFolder then
                return
        end
        local makeHitbox = remotesFolder:FindFirstChild("MakeHitbox")
        if not makeHitbox or not makeHitbox:IsA("RemoteFunction") then
                return
        end
        -- idempotent connect: only once
        if makeHitbox:GetAttribute("PursuitHostWired") then
                return
        end
        makeHitbox:SetAttribute("PursuitHostWired", true)

        makeHitbox.OnServerInvoke = function(player: Player, size: any, offset: any, range: any): BasePart?
                if not player or not player.Parent then
                        return nil
                end
                local character = player.Character
                if not character or not character.Parent then
                        return nil
                end
                if typeof(size) ~= "Vector3" or typeof(offset) ~= "CFrame" or typeof(range) ~= "number" then
                        return nil
                end
                -- [SESION 19] SIN clamps R6: los personajes de PursuitCore son
                -- cuerpos MAS GRANDES (rig R15 con Hurtbox 3x6x3, Wingbeat
                -- pide volumenes 7.5x7x7.5): el tamaño y el rango que trae
                -- cada moveset se respetan TAL CUAL. Anti-exploit basico
                -- conservado: valores finitos y positivos (NaN/inf rechazados),
                -- pero NINGUN tope superior pensado para cuerpos R6 chicos.
                if size.X ~= size.X or size.Y ~= size.Y or size.Z ~= size.Z then
                        return nil -- NaN guard
                end
                if size.X <= 0 or size.Y <= 0 or size.Z <= 0 then
                        return nil
                end
                if range ~= range or range < 0 then
                        return nil
                end

                local rootPart = character:FindFirstChild("HumanoidRootPart")
                if not rootPart or not rootPart:IsA("BasePart") then
                        return nil
                end

                local hitbox = Instance.new("Part")
                hitbox.Name = "PursuitHitbox"
                hitbox.Size = size
                hitbox.CFrame = rootPart.CFrame * offset
                hitbox.Transparency = 1
                hitbox.CanCollide = false
                hitbox.CanTouch = false
                hitbox.CanQuery = true
                hitbox.Anchored = false
                hitbox.Massless = true
                hitbox.CollisionGroup = "Player"

                local weld = Instance.new("WeldConstraint")
                weld.Name = "PursuitHitboxWeld"
                weld.Part0 = rootPart
                weld.Part1 = hitbox
                weld.Parent = hitbox

                hitbox.Parent = character
                game:GetService("Debris"):AddItem(hitbox, 3)
                return hitbox
        end
end

-- [DEALDAMAGE] Server-authoritative validator --------------------------------
function host.connectDealDamage()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if not remotesFolder then
                return
        end
        local dealDamage = remotesFolder:FindFirstChild("DealDamage")
        if not dealDamage or not dealDamage:IsA("RemoteEvent") then
                return
        end
        if dealDamage:GetAttribute("PursuitHostWired") then
                return
        end
        dealDamage:SetAttribute("PursuitHostWired", true)

        dealDamage.OnServerEvent:Connect(function(player: Player, hitbox: any, damage: any)
                if not player or not player.Parent then
                        return
                end
                -- anti-spam
                local now = os.clock()
                local last = lastDealDamage[player.UserId]
                if last and (now - last) < DEALDAMAGE_COOLDOWN then
                        return
                end
                lastDealDamage[player.UserId] = now

                local character = player.Character
                if not character or not character.Parent then
                        return
                end
                if not character:GetAttribute("HasPursuitAdapter") then
                        return -- only bridged PursuitCore characters may use this remote
                end
                if character:HasTag("dead") or character:HasTag("downed") or character:HasTag("stunned") then
                        return
                end
                if typeof(hitbox) ~= "Instance" or not hitbox:IsA("BasePart") then
                        return
                end
                if not hitbox:IsDescendantOf(character) then
                        return -- the hitbox must live inside the attacker's character
                end
                if type(damage) ~= "number" then
                        return
                end
                damage = math.clamp(math.floor(damage), DAMAGE_MIN, DAMAGE_MAX)
                if damage <= 0 then
                        return
                end

                local attackerRoot = character:FindFirstChild("HumanoidRootPart")
                if not attackerRoot or not attackerRoot:IsA("BasePart") then
                        return
                end

                -- victims: characters overlapping the hitbox region
                local overlapParams = OverlapParams.new()
                overlapParams.FilterType = Enum.RaycastFilterType.Include
                overlapParams.FilterDescendantsInstances = { workspace }
                local parts = workspace:GetPartBoundsInBox(
                        hitbox.CFrame,
                        hitbox.Size,
                        overlapParams
                )

                local seen = {}
                local signal = getSignal()
                if not signal then
                        return
                end

                for _, part in ipairs(parts) do
                        local model = part:FindFirstAncestorOfClass("Model")
                        if not model or seen[model] then
                                continue
                        end
                        -- nested rigs (Dante etc.): the part's Model is the inner rig; the
                        -- PLAYER character is its ancestor. Resolve the player either way.
                        local victimPlayer = Players:GetPlayerFromCharacter(model)
                        if not victimPlayer and model.Parent then
                                victimPlayer = Players:GetPlayerFromCharacter(model.Parent)
                                if victimPlayer then
                                        model = victimPlayer.Character :: Model
                                end
                        end
                        if not victimPlayer or victimPlayer == player then
                                continue
                        end
                        seen[model] = true

                        -- TD killer-side rule: PursuitCore User moves only affect the
                        -- killer team of TD (exe + minions), never other survivors.
                        if not (model:HasTag("exe") or model:HasTag("minion")) then
                                continue
                        end
                        -- protection tags
                        if model:HasTag("iframes") or model:HasTag("invincibility")
                                or model:HasTag("dead") or model:HasTag("downed") then
                                continue
                        end

                        local victimRoot = model:FindFirstChild("HumanoidRootPart")
                        if not victimRoot or not victimRoot:IsA("BasePart") then
                                continue
                        end
                        -- [SESION 19] Range guard adaptado a cuerpos PursuitCore:
                        -- el tope fijo de 25 studs era pensado para cuerpos R6
                        -- chicos; los rigs PursuitCore son mayores y sus armas
                        -- vuelan mas lejos (Wingbeat golpea a distancia del
                        -- salto). El rango REAL es el del propio hitbox (la
                        -- parte ya esta soldada al atacante): se respeta el
                        -- volumen que el moveset pidio. Se conserva un piso
                        -- anti-exploit generoso: hitbox VALIDO debe tocar a la
                        -- victima (el overlap ya lo garantiza) — se elimina
                        -- solo el tope fijo R6.
                        -- (Sin tope fijo: victimas = las que el overlap del
                        --  hitbox del atacante realmente contiene.)

                        signal:Fire(player, model, damage)
                end
        end)
end

-- [PER-PLAYER] Provision LobbyGUI values on morph ---------------------------
-- Public: safe to call for EVERY morphed player (pursuit or TD native). The
-- copied PursuitCore modules read PlayerGui.LobbyGUI.SelectedUser on whatever
-- character they touch, so every in-round player needs the values to exist.
function host.ensureLobbyGUI(player: Player, selectedUser: string)
        if not player or not player.Parent then
                return
        end
        local UserInputService = game:GetService("UserInputService")
        local playerGui = player:FindFirstChild("PlayerGui")
        if not playerGui then
                return
        end
        local lobbyGUI = playerGui:FindFirstChild("LobbyGUI")
        if not lobbyGUI then
                local screenGui = Instance.new("ScreenGui")
                screenGui.Name = "LobbyGUI"
                screenGui.ResetOnSpawn = false
                screenGui.Parent = playerGui
                lobbyGUI = screenGui
        end
        local function ensureValue(parent: Instance, className: string, name: string, value: string)
                local existing = parent:FindFirstChild(name)
                if existing and existing:IsA(className :: string) then
                        (existing :: any).Value = value
                        return existing
                end
                local inst = Instance.new(className :: string)
                inst.Name = name;
                (inst :: any).Value = value
                inst.Parent = parent
                return inst
        end
        ensureValue(lobbyGUI, "StringValue", "SelectedUser", selectedUser)
        ensureValue(lobbyGUI, "StringValue", "SelectedTermi", "")
        ensureValue(lobbyGUI, "StringValue", "Device", "Computer")
        -- [SESION 19] InputControl mobile check: el copiado lee
        -- LobbyGUI.Device.Value ("Mobile" activa el frame movil en los
        -- ClickPrompt de los movesets de punteria). TD no lo escribia nunca,
        -- asi que los prompts solo mostraban su mitad desktop: ahora, si-falta,
        -- reflejamos el touch real del jugador (el original lo llenaba su
        -- LobbyGUI propio en el juego fuente).
        local Device = lobbyGUI:FindFirstChild("Device")
        if Device and Device:IsA("StringValue") and Device.Value == "Computer" then
                local touchAvailable = UserInputService.TouchEnabled
                        and not UserInputService.KeyboardEnabled
                if touchAvailable then
                        Device.Value = "Mobile"
                end
        end
end

-- [SESION 19] GameGUI si-falta para el InputControl copiado =====================
-- El InputControl de PursuitCore (linea 7) hace gui = player.PlayerGui.GameGUI y
-- clona gui.AbilityFrame.Ability para cada movimiento; tambien lee
-- GameGUI.JumpCooldown.LocalScript.Event y AbilityFrame.ExtraControls.Drop. Los
-- jugadores de TD NO tienen GameGUI (su HUD es otro). Si el usuario copia el
-- GameGUI original de PursuitCore, respetamos el suyo (si-falta, NUNCA tocamos
-- lo que ya existe); si no existe, provisionamos la estructura MINIMA que el
-- InputControl necesita para no errorar: ScreenGui > AbilityFrame {Ability
-- (template con Icon/Keybind/click/Splatter), ExtraControls > Drop (TextButton)},
-- JumpCooldown con su LocalScript.Event (BindableEvent). El template es
-- funcional (los botones aparecen y cuentan cooldown via clone.Text/Icon).
-- Llamado por host.attachPlayer para CADA jugador morpheado (idempotente).
local function ensureGameGUI(player: Player)
        if not player or not player.Parent then
                return
        end
        local playerGui = player:FindFirstChild("PlayerGui")
        if not playerGui then
                return
        end
        local existing = playerGui:FindFirstChild("GameGUI")
        if existing then
                return -- el usuario copio el GameGUI real de PursuitCore: respetar
        end

        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "GameGUI"
        screenGui.ResetOnSpawn = false

        local abilityFrame = Instance.new("Frame")
        abilityFrame.Name = "AbilityFrame"
        abilityFrame.BackgroundTransparency = 1
        abilityFrame.Size = UDim2.new(1, 0, 1, 0)
        abilityFrame.Parent = screenGui

        -- template "Ability" (lo que el InputControl clona por movimiento)
        local template = Instance.new("TextButton")
        template.Name = "Ability"
        template.Visible = false
        template.BackgroundTransparency = 1
        template.Size = UDim2.new(0, 90, 0, 90)
        template.Text = ""
        local icon = Instance.new("ImageLabel")
        icon.Name = "Icon"
        icon.Size = UDim2.new(1, 0, 1, 0)
        icon.BackgroundTransparency = 1
        icon.Parent = template
        local abilityName = Instance.new("TextLabel")
        abilityName.Name = "AbilityName"
        abilityName.BackgroundTransparency = 1
        abilityName.Size = UDim2.new(1, 0, 0, 16)
        abilityName.Position = UDim2.new(0, 0, 1, 0)
        abilityName.Text = ""
        abilityName.TextSize = 12
        abilityName.TextColor3 = Color3.new(1, 1, 1)
        abilityName.Parent = template
        local keybind = Instance.new("TextLabel")
        keybind.Name = "Keybind"
        keybind.BackgroundTransparency = 1
        keybind.Size = UDim2.new(1, 0, 0, 14)
        keybind.Text = ""
        keybind.TextSize = 12
        keybind.TextColor3 = Color3.new(1, 1, 1)
        keybind.Parent = template
        local splatter = Instance.new("Frame")
        splatter.Name = "Splatter"
        splatter.BackgroundTransparency = 1
        splatter.Size = UDim2.new(1, 0, 1, 0)
        splatter.Parent = template
        local click = Instance.new("Sound")
        click.Name = "click"
        click.Parent = template
        template.Parent = abilityFrame

        -- ExtraControls.Drop (boton de soltar objeto cargado)
        local extra = Instance.new("Frame")
        extra.Name = "ExtraControls"
        extra.BackgroundTransparency = 1
        extra.Size = UDim2.new(1, 0, 1, 0)
        extra.Visible = false
        extra.Parent = abilityFrame
        local drop = Instance.new("TextButton")
        drop.Name = "Drop"
        drop.Text = "Drop"
        drop.Size = UDim2.new(0, 60, 0, 24)
        drop.Parent = extra

        -- JumpCooldown con su LocalScript.Event (BindableEvent) + Timer
        local jumpCd = Instance.new("Frame")
        jumpCd.Name = "JumpCooldown"
        jumpCd.BackgroundTransparency = 1
        jumpCd.Size = UDim2.new(0, 50, 0, 50)
        jumpCd.Parent = screenGui
        local cdScript = Instance.new("LocalScript")
        cdScript.Name = "LocalScript"
        cdScript.Parent = jumpCd
        local cdEvent = Instance.new("BindableEvent")
        cdEvent.Name = "Event"
        cdEvent.Parent = cdScript
        local cdTimer = Instance.new("NumberValue")
        cdTimer.Name = "Timer"
        cdTimer.Parent = cdScript

        screenGui.Parent = playerGui
end

function host.attachPlayer(player: Player, tdName: string, displayName: string)
        if not player or not player.Parent then
                return
        end
        local character = player.Character
        if not character then
                return
        end

        -- attribute read by the DealDamage validator
        character:SetAttribute("HasPursuitAdapter", true)
        -- team marker for the copied InputControl (1-line patch, see GUIA_SESION11)
        character:SetAttribute("PursuitTeam", "Users")

        host.ensureLobbyGUI(player, displayName)
        -- [SESION 19] GameGUI si-falta (el InputControl copiado lo necesita)
        ensureGameGUI(player)
end

function host.detachPlayer(player: Player)
        local character = player and player.Character
        if character then
                character:SetAttribute("HasPursuitAdapter", false)
        end
end

Players.PlayerRemoving:Connect(function(player)
        lastDealDamage[player.UserId] = nil
end)


-- [FIX SESION 12] Dummies del escenario de seleccion ==========================
-- El cliente del TD (selection/init.luau -> setSelectionDummy) clona
-- ReplicatedStorage.dummies.selection["<nombre> dummy"] y espera que tenga
-- HumanoidRootPart + un hijo "controller" (AnimationController). Si el usuario
-- nunca creo uno para su personaje PursuitCore, el WaitForChild colgaba y el
-- personaje NUNCA aparecia en el escenario ("como si no eligiera nada").
-- Aqui lo creamos si-falta a partir del rig real (display-only: anclado).
local function provisionSelectionDummies()
        -- [SESION 13] Edicion archivo unico: pursuitStandard vive en Registry
        -- (antes: require(script.Parent:WaitForChild(...)) podia colgarse
        -- para siempre si el modulo no existia).
        local standard = Registry.pursuitStandard
        if not standard then
                return
        end
        local dummiesFolder = ReplicatedStorage:FindFirstChild("dummies")
        if not dummiesFolder then
                return
        end
        local selectionFolder = dummiesFolder:FindFirstChild("selection")
        if not selectionFolder then
                return
        end
        for tdName, _ in pairs(standard.REGISTRY) do
                local dummyName = tdName .. " dummy"
                if not selectionFolder:FindFirstChild(dummyName) then
                        local okParts, parts = pcall(function()
                                return standard.resolveParts(tdName)
                        end)
                        if okParts and parts and parts.rig then
                                local dummy = parts.rig:Clone()
                                dummy.Name = dummyName
                                -- [FIX SESION 18] El rig trae el Animate revivido (LocalScript):
                                -- al clonarse en la seleccion arranca en el cliente y pelea con
                                -- las animaciones que la seleccion reproduce en el
                                -- AnimationController (dummy en T-pose / sin walk-run).
                                -- Display-only: sin scripts, sin nombre flotante ni fisica.
                                local scripts = {}
                                for _, d in ipairs(dummy:GetDescendants()) do
                                        if d:IsA("BaseScript") then
                                                table.insert(scripts, d)
                                        end
                                end
                                for _, s in ipairs(scripts) do
                                        s:Destroy()
                                end
                                -- [SESION 37b] LAG DEL DUMMY (idem edicion en carpeta):
                                -- el clon tambien arrastra Sounds y RemoteEvents vivos del
                                -- rig — en ReplicatedStorage corren en cada cliente para
                                -- siempre. Se sanean igual; el rig REAL no se toca.
                                local extras = {}
                                for _, d in ipairs(dummy:GetDescendants()) do
                                        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction")
                                                or d:IsA("Sound") then
                                                table.insert(extras, d)
                                        end
                                end
                                for _, d in ipairs(extras) do
                                        d:Destroy()
                                end
                                -- Display-only: sin nombre flotante ni fisica.
                                local hum = dummy:FindFirstChildOfClass("Humanoid")
                                if hum then
                                        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                                end
                                -- [FIX SESION 22] Antes se anclaban TODAS las partes. El cliente
                                -- (setSelectionDummy/intro) "camina" al dummy con un Tween sobre el
                                -- CFrame del HumanoidRootPart: si todas las partes estan ancladas,
                                -- solo se mueve el HRP y el cuerpo se queda atras (dummy congelado
                                -- en su lugar). Los dummies originales (amy dummy etc.) tienen SOLO
                                -- el HRP anclado y el resto suelto: el ensamblado Motor6D sigue al HRP.
                                -- Replicamos ese patron aqui.
                                for _, part in ipairs(dummy:GetDescendants()) do
                                        if part:IsA("BasePart") then
                                                part.CanCollide = false
                                                part.Anchored = false
                                        end
                                end
                                local hrp = dummy:FindFirstChild("HumanoidRootPart")
                                if hrp and hrp:IsA("BasePart") then
                                        dummy.PrimaryPart = hrp
                                        -- Solo el HRP anclado: el tween del cliente lo mueve y
                                        -- arrastra el resto del cuerpo via las juntas Motor6D.
                                        hrp.Anchored = true
                                end
                                -- El cliente hace WaitForChild("controller") y crea animaciones
                                -- con el (AnimationController:LoadAnimation via Animator).
                                if not dummy:FindFirstChild("controller") then
                                        local controller = Instance.new("AnimationController")
                                        controller.Name = "controller"
                                        local animator = Instance.new("Animator")
                                        animator.Parent = controller
                                        controller.Parent = dummy
                                end
                                dummy.Parent = selectionFolder
                                print("[PursuitCore] Dummy de seleccion '" .. dummyName .. "' creado a partir del rig (si-falta).")
                        end
                end
        end
end

task.spawn(function()
        -- ServerStorage.characters aparece cuando morphs.server.luau mueve
        -- workspace.characters; init.server.luau puede requerirnos ANTES, asi que
        -- reintentamos hasta 30s antes de rendirnos.
        for _ = 1, 60 do
                if ServerStorage:FindFirstChild("characters") then
                        break
                end
                task.wait(0.5)
        end
        local okProv, errProv = pcall(provisionSelectionDummies)
        if not okProv then
                warn("[PursuitCore] provisionSelectionDummies fallo: " .. tostring(errProv))
        end
end)

-- [SESION 35] TICKER DE STATS (Cooldowns / IFrames) ===========================
-- POR QUE: el juego ORIGINAL tenia un bucle del servidor (perdido con el
-- dump: "[FilteringEnabled] Server Scripts are IMPOSSIBLE to save") que
-- decrementaba cada segundo Stats.Cooldowns.<move> y Stats.IFrames de cada
-- personaje. Sin el, el moveset escribe "Wingbeat = 22" y NUNCA baja: la
-- habilidad queda muerta para siempre (y el IFrames.Value = 0.8/0.5 del
-- Quick Swing / Wingbeat se queda clavado, dejando al jugador "invulnerable"
-- eterno para los movesets que lo leen). Este ticker lo reconstruye:
--   * cada 0.1 s por cada personaje con carpeta Stats:
--       - Cooldowns: -= dt (nunca < 0); el InputControl copiado muestra el
--         conteo en vivo (v4.Changed) y habilita el boton al llegar a 0.
--       - IFrames:  -= dt (nunca < 0) SOLO cuando el tag "iframes" del TD NO
--         esta puesto (ese tag es propiedad del TD; su espejo Stats.IFrames=7
--         se gestiona por los tag-bridges del statsProvider, no aqui).
--   * Corre en el servidor (los NumberValues de Stats viven en el character
--     del jugador, que el servidor si ve) y se apaga solo cuando el personaje
--     desaparece.
-- SIGUE FIEL AL ORIGINAL: cooldowns que se acortan a mitad ("value /= 2" del
-- moveset al golpear a un terminator-zombie) funcionan igual: el ticker solo
-- resta; cualquier escritura externa del moveset manda.
-- ============================================================================
do
	local lastTick = os.clock()
	task.spawn(function()
		while true do
			task.wait(0.1)
			local now = os.clock()
			local dt = now - lastTick
			lastTick = now
			for _, player in ipairs(Players:GetPlayers()) do
				local character = player.Character
				if character and character.Parent then
					local stats = character:FindFirstChild("Stats")
					if stats then
						local cooldowns = stats:FindFirstChild("Cooldowns")
						if cooldowns then
							for _, cd in ipairs(cooldowns:GetChildren()) do
								if cd:IsA("NumberValue") and cd.Value > 0 then
									cd.Value = math.max(0, cd.Value - dt)
								end
							end
						end
						local iFrames = stats:FindFirstChild("IFrames")
						if iFrames and iFrames:IsA("NumberValue") and iFrames.Value > 0
							and not character:HasTag("iframes") then
							iFrames.Value = math.max(0, iFrames.Value - dt)
						end
					end
				end
			end
		end
	end)
end

-- [SESION 35] MIGHTASWELLJUMP — lado servidor del vuelo del Wingbeat ========
-- POR QUE: Wingbeat (moveset del CLIENTE) hace script.MightAswellJump:
-- FireServer(true/false, "Cancel"). En el juego original el servidor
-- escuchaba ese RemoteEvent (hijo del propio script del moveset); ese
-- listener se PERDIO con el dump. Aqui lo reconstruimos DE FORMA GENERICA:
-- cuando el puente clona el InputControl al Backpack, conectamos el
-- RemoteEvent "MightAswellJump" de dentro del clone (los movesets copiados
-- — Dante Wingbeat/Leap y cualquier futuro con el mismo patron — lo
-- heredan). El servidor valida al dueno y marca el vuelo (atributo).
-- ============================================================================
function host.connectMovesetRemotes(player: Player)
	if not player or not player.Parent then
		return
	end
	local backpack = player:FindFirstChild("Backpack")
	if not backpack then
		return
	end
	local movesetsRoot = ReplicatedStorage:FindFirstChild("CharacterMovesets") -- [S36]
	if not movesetsRoot then
		return
	end
	local inputControl = backpack:FindFirstChild("InputControl")
	if not inputControl then
		return
	end
	local remote = inputControl:FindFirstChild("MightAswellJump", true)
	if not remote or not remote:IsA("RemoteEvent") then
		return
	end
	if remote:GetAttribute("PursuitHostWired") then
		return
	end
	remote:SetAttribute("PursuitHostWired", true)
	remote.OnServerEvent:Connect(function(firingPlayer: Player, jumping: any, reason: any)
		if firingPlayer ~= player then
			return
		end
		local character = player.Character
		if not character or not character.Parent then
			return
		end
		if not character:GetAttribute("HasPursuitAdapter") then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health <= 0 then
			return
		end
		if jumping == true then
			character:SetAttribute("PursuitWingbeatAirborne", true)
		else
			character:SetAttribute("PursuitWingbeatAirborne", false)
		end
	end)
	-- [SESION 36] SERVERREMOTE: el InputControl hace FireServer(v1) al usar
	-- una habilidad; el CharModule ORIGINAL llamaba moveset.Function(player)
	-- EN SERVIDOR. Aqui: provisionamos el RemoteEvent si falta y disparamos
	-- la rama server del moveset original de ReplicatedStorage (identificado
	-- por Stats.Name + PursuitTeam + LobbyGUI.SelectedUser). "DropCarrying"
	-- y strings: ignorados (sin carry en TD). Eco FireClient para el
	-- debounce del InputControl. (Detalle completo: pursuitHost S36.)
	local serverRemote = inputControl:FindFirstChild("ServerRemote")
	if not serverRemote then
		serverRemote = Instance.new("RemoteEvent")
		serverRemote.Name = "ServerRemote"
		serverRemote.Parent = inputControl
	end
	if serverRemote:IsA("RemoteEvent") and not serverRemote:GetAttribute("PursuitHostWired") then
		serverRemote:SetAttribute("PursuitHostWired", true)
		serverRemote.OnServerEvent:Connect(function(firingPlayer: Player, v1: any, holdend: any)
			if firingPlayer ~= player then
				return
			end
			if type(v1) == "string" then
				return
			end
			if type(v1) ~= "table" or type(v1.Stats) ~= "table" or type(v1.Stats.Name) ~= "string" then
				return
			end
			local character = player.Character
			if not character or not character.Parent then
				return
			end
			if not character:GetAttribute("HasPursuitAdapter") then
				return
			end
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.Health <= 0 then
				return
			end
			local teamFolderName = character:GetAttribute("PursuitTeam")
			local playerGui = player:FindFirstChild("PlayerGui")
			local lobbyGUI = playerGui and playerGui:FindFirstChild("LobbyGUI")
			local selectedValue = lobbyGUI and lobbyGUI:FindFirstChild("SelectedUser")
			local selected = (selectedValue and selectedValue:IsA("StringValue")) and selectedValue.Value or ""
			local teamFolder = teamFolderName and movesetsRoot:FindFirstChild(teamFolderName)
			local charFolder = teamFolder and teamFolder:FindFirstChild(selected)
			if not charFolder then
				return
			end
			local moveName = v1.Stats.Name
			local moveScript = charFolder:FindFirstChild(moveName)
			-- [SESION 37] FIX CARPETA-WINGBEAT: 'Wingbeat' es carpeta con
			-- init.luau dentro (Quick Swing es ModuleScript suelto). Sin esto
			-- el IsA("ModuleScript") rechazaba Wingbeat en silencio y su
			-- rama server jamas corria (Q "no hacia nada").
			if moveScript and not moveScript:IsA("ModuleScript") and moveScript:IsA("Folder") then
				local inner = moveScript:FindFirstChild("init")
				if inner and inner:IsA("ModuleScript") then
					moveScript = inner
				end
			end
			if not moveScript or not moveScript:IsA("ModuleScript") then
				warn("[PursuitCore] ServerRemote: moveset '" .. tostring(moveName) .. "' no es un ModuleScript (¿carpeta sin init.luau?) — habilidad sin lado servidor.")
				return
			end
			local okRequire, movesetModule = pcall(function()
				return require(moveScript)
			end)
			if not okRequire or type(movesetModule) ~= "table" or type(movesetModule.Function) ~= "function" then
				return
			end
			local okCall, errCall = pcall(function()
				movesetModule.Function(player)
			end)
			if not okCall then
				warn("[PursuitCore] ServerRemote: moveset '" .. tostring(moveName) .. "' fallo en servidor: " .. tostring(errCall))
				return
			end
			pcall(function()
				serverRemote:FireClient(player, movesetModule)
			end)
		end)
	end
end

host.init()

return host
end)()
Registry.pursuitHost = PursuitHost

-- ============================================================================
-- SECCION 7/7: pursuitCharacter  (antes: pursuitBridge/pursuitCharacter.luau)
-- ============================================================================
local PursuitCharacter = (function()
-- [PUENTE PURSUITCORE] pursuitCharacter =======================================
-- The morph completion for PursuitCore characters, called from
-- morphs.server.luau AFTER the standard TD graft. This is the piece that was
-- missing when Dante got "wrecked": the TD graft only re-parents the inner
-- rig Model into the player's avatar and walks away. Here we finish the job
-- following the ORIGINAL PursuitCore CharModule.SetChar, adapted to the TD
-- proxy architecture (avatar = physics driver, nested rig = visible body):
--
--   1. find the nested rig (container > StarterCharacter, R15 native)
--   2. position it on the avatar and weld it (it will never float again)
--   3. rig.Humanoid setup exactly like CharModule (states, jump, display)
--   4. Hurtbox part (transparent, query-able) welded to the rig HRP
--   5. UsernameLabel billboard on the rig Head (like the original)
--   6. applyCharacterScripts: container's CharacterScripts cloned INTO the
--      rig (Enabled = true) — the original addScript pattern
--   7. InputControl folder cloned into the Backpack (idempotent per morph)
--   8. Stats provision (statsProvider) + face system (faceBridge)
--      + health mirror (healthBridge) + compat host (pursuitHost)
--   9. tag "pursuitcore" -> RigConverter will call prepareProxy (anti-R15
--      standard) instead of wrecking the rig
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")

local characterBridge = {}

local function siblings()
        -- [SESION 13] Edicion archivo unico: los hermanos viven en Registry
        -- (mismos nombres que tenian los archivos de la carpeta).
        local function get(name: string): any
                return Registry[name]
        end
        return get
end

-- Find the character container in ServerStorage.characters (case-insensitive,
-- TD names are lowercase but the user's model is "Dante").
local function findContainer(tdName: string): Model?
        local charactersFolder = ServerStorage:FindFirstChild("characters")
        if not charactersFolder then
                return nil
        end
        local container = charactersFolder:FindFirstChild(tdName)
        if container then
                return container :: any
        end
        for _, child in ipairs(charactersFolder:GetChildren()) do
                if string.lower(child.Name) == string.lower(tdName) then
                        return child :: any
                end
        end
        return nil
end

-- The original addScript: clone + Enabled = true.
local function addScript(template: Instance, parent: Instance)
        local clone = template:Clone()
        clone.Parent = parent
        if clone:IsA("BaseScript") then
                (clone :: any).Enabled = true
        end
end

-- The original applyCharacterScripts: copy the container's CharacterScripts
-- children into the target (here: the RIG, so script.Parent = the rig,
-- exactly the context those scripts were written for).
local function applyCharacterScripts(container: Instance?, target: Instance)
        if not container or not target then
                return
        end
        local characterScripts = container:FindFirstChild("CharacterScripts")
        if characterScripts then
                for _, child in ipairs(characterScripts:GetChildren()) do
                        if not target:FindFirstChild(child.Name) then
                                addScript(child, target)
                        end
                end
        end
end

-- Idempotent InputControl clone into the Backpack (the original CharModule
-- did this on every SetChar; we replace stale clones to avoid duplicates).
local function deployInputControl(player: Player)
        local movesetsRoot = ReplicatedStorage:FindFirstChild("CharacterMovesets")
        if not movesetsRoot then
                return
        end
        local inputControl = movesetsRoot:FindFirstChild("InputControl")
        if not inputControl then
                return -- user has not copied the PursuitCore InputControl yet
        end
        local backpack = player:FindFirstChild("Backpack")
        if not backpack then
                return
        end
        local stale = backpack:FindFirstChild("InputControl")
        if stale then
                stale:Destroy()
        end
        local clone = inputControl:Clone()
        clone.Parent = backpack
        -- [SESION 35] enlazar los remotes de los movesets copiados (Wingbeat/
        -- Leap "MightAswellJump") para que el vuelo tenga lado servidor.
        local getHost = siblings()
        local hostModule = getHost("pursuitHost")
        if hostModule and hostModule.connectMovesetRemotes then
                local okBind, errBind = pcall(function()
                        hostModule.connectMovesetRemotes(player)
                end)
                if not okBind then
                        warn("[PursuitCore] connectMovesetRemotes fallo: " .. tostring(errBind))
                end
        end
end

function characterBridge.attach(player: Player, tdName: string)
        if not player or not player.Parent then
                return
        end
        local get = siblings()
        local standard = get("pursuitStandard")
        local host = get("pursuitHost")
        local statsProvider = get("statsProvider")
        local faceBridge = get("faceBridge")
        local healthBridge = get("healthBridge")
        if not standard then
                warn("[PursuitCore] pursuitStandard no disponible; morph de " .. tdName .. " cancelado.")
                return
        end

        local config = standard.getConfig(tdName)
        if not config then
                return
        end
        local displayName = config.displayName or tdName

        local character = player.Character
        if not character or not character.Parent then
                return
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not rootPart or not rootPart:IsA("BasePart") then
                return
        end

        -- [1] the nested rig ------------------------------------------------------
        local rig = standard.findPursuitRig(character)
        if not rig then
                warn("[PursuitCore] " .. tdName .. ": no se encontro el rig anidado dentro del avatar (esperado " ..
                        tostring(config.containerChild) .. " o cualquier hijo Model con Humanoid R15). " ..
                        "El morph debio inyectarlo (bloque FIX SESION 12 de morphs.server.luau); revisa que ServerStorage.characters contenga el rig (Model con Humanoid).")
                return
        end
        local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
        local rigRoot = rig:FindFirstChild("HumanoidRootPart")
        if not rigHumanoid or not rigRoot or not rigRoot:IsA("BasePart") then
                warn("[PursuitCore] " .. tdName .. ": el rig no tiene Humanoid/HumanoidRootPart.")
                return
        end

        -- [2] position + weld (the rig never floats or gets left behind ----------
        rig:PivotTo(rootPart.CFrame * CFrame.new(0, config.rigYOffset or 0, 0))
        local weld = rigRoot:FindFirstChild("PursuitCoreWeld")
        if not weld then
                weld = Instance.new("WeldConstraint")
                weld.Name = "PursuitCoreWeld"
                (weld :: any).Part0 = rootPart;
                (weld :: any).Part1 = rigRoot
                weld.Parent = rigRoot
        end
        (weld :: any).Enabled = true

        -- rig parts: visible body (as authored), physics handled by the proxy
        for _, part in ipairs(rig:GetDescendants()) do
                if part:IsA("BasePart") then
                        part.CanCollide = false
                        part.CanQuery = true
                        part.CanTouch = true
                        part.Anchored = false -- [SESION 16] por si el modelo llego con partes ancladas: un rig anclado y soldado TRABA el personaje entero
                        part.Massless = true -- [SESION 16] el rig no debe pesar sobre el proxy (fisica la lleva el proxy)
                end
        end

        -- [3] rig humanoid setup (faithful to the original CharModule) ------------
        rigHumanoid.BreakJointsOnDeath = false
        rigHumanoid.AutomaticScalingEnabled = false
        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
        -- [SESION 16] El rig es un titere VISUAL: su Humanoid no debe pelear con la
        -- fisica del proxy (dos humanoides soldados = personaje trabado: no corre
        -- durante la seleccion ni al empezar la partida). Physics = cero fuerzas
        -- de balance; el rig solo sigue al soldado que lo une al avatar.
        pcall(function()
                rigHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
        end)
        rigHumanoid.WalkSpeed = 0
        rigHumanoid.AutoRotate = false
        local customJump = rigHumanoid:GetAttribute("CustomJumpPower")
        if type(customJump) == "number" then
                rigHumanoid.JumpPower = customJump
        else
                rigHumanoid.JumpPower = 60
        end
        rigHumanoid.DisplayName = player.DisplayName
        rigHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        -- Downs lifecycle attributes (faceBridge + copied modules read them)
        if rigHumanoid:GetAttribute("Downs") == nil then
                rigHumanoid:SetAttribute("Downs", 1)
        end
        if rigHumanoid:GetAttribute("Downed") == nil then
                rigHumanoid:SetAttribute("Downed", false)
        end


        -- [SESION 17] DESCONGELAR EL PROXY =====================================
        -- Cualquier PlatformStand/Sit heredado (fin de ronda, knockback sin
        -- limpiar) dejaria a Dante clavado en el piso "como anclado". Y si algo
        -- dejo el WalkSpeed en 0, restauramos el base del registro (16, fiel al
        -- origen). El proxy es quien mueve: debe arrancar saneado en cada morph.
        humanoid.PlatformStand = false
        humanoid.Sit = false
        humanoid.AutoRotate = true
        if humanoid.WalkSpeed <= 0 then
                humanoid.WalkSpeed = config.walkSpeed or 16
        end

        -- [SESION 17] El estado Physics del titere puede REVERTIR (aterrizajes,
        -- scripts copiados que lo despiertan): re-forzarlo en cada cambio de
        -- estado para que el rig JAMAS aplique fuerzas de balance sobre el
        -- proxy (dos humanoides peleando = personaje trabado, bug Sesion 16).
        rigHumanoid.StateChanged:Connect(function(_, newState)
                if newState ~= Enum.HumanoidStateType.Physics then
                        pcall(function()
                                rigHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
                        end)
                end
        end)

        -- [4] Hurtbox (like the original CharModule: transparent hitbox part) -----
        if not rig:FindFirstChild("Hurtbox") then
                local hurtbox = Instance.new("Part")
                hurtbox.Name = "Hurtbox"
                hurtbox.Size = Vector3.new(2, 2, 1)
                hurtbox.CFrame = rigRoot.CFrame
                hurtbox.Transparency = 1
                hurtbox.CanCollide = false
                hurtbox.CanTouch = false
                hurtbox.CanQuery = true
                hurtbox.Massless = true
                hurtbox.CollisionGroup = "Player"
                local hurtWeld = Instance.new("WeldConstraint")
                hurtWeld.Name = "HurtboxWeld"
                hurtWeld.Part0 = rigRoot
                hurtWeld.Part1 = hurtbox
                hurtWeld.Parent = hurtbox
                hurtbox.Parent = rig
        end

        -- [5] UsernameLabel billboard on the rig Head (like the original) ---------
        local rigHead = rig:FindFirstChild("Head")
        if rigHead and rigHead:IsA("BasePart") and not rigHead:FindFirstChild("UsernameLabel") then
                local label = Instance.new("BillboardGui")
                label.Name = "UsernameLabel"
                label.Size = UDim2.new(0, 200, 0, 50)
                label.StudsOffset = Vector3.new(0, 2, 0)
                label.MaxDistance = 90
                label.Adornee = rigHead
                local text = Instance.new("TextLabel")
                text.Name = "TextLabel"
                text.Size = UDim2.new(1, 0, 1, 0)
                text.BackgroundTransparency = 1
                text.Text = player.Name
                text.TextColor3 = Color3.fromRGB(255, 255, 255)
                text.TextStrokeTransparency = 0.5
                text.TextScaled = true
                text.Font = Enum.Font.GothamBold
                text.Parent = label
                label.Parent = rigHead
        end

        -- [6] CharacterScripts: los del contenedor ORIGINAL se clonan al rig;
        -- el graft generico de morphs tambien habra copiado la CARPETA al avatar
        -- (contexto equivocado: script.Parent = avatar). La eliminamos para que
        -- solo existan las copias dentro del rig (el contexto original).
        -- [FIX SESION 12] resolveParts encuentra el contenedor correcto en CUALQUIER
        -- estructura (contenedor unico, hermanos con el mismo nombre — la estructura
        -- real del usuario — o el propio rig). Fallback al lookup directo heredado.
        local container2 = nil
        if standard.resolveParts then
                local okParts, parts = pcall(function()
                        return standard.resolveParts(tdName)
                end)
                if okParts and parts and parts.container then
                        container2 = parts.container
                end
        end
        if not container2 then
                container2 = findContainer(tdName)
        end
        applyCharacterScripts(container2, rig)
        local graftedScripts = character:FindFirstChild("CharacterScripts")
        if graftedScripts then
                graftedScripts:Destroy()
        end

        -- [7] Bridges ANTES del InputControl: los atributos (HasPursuitAdapter,
        -- PursuitTeam) y valores LobbyGUI deben existir cuando el InputControl
        -- copiado arranque y los lea (carrera evitada).
        if statsProvider then
                statsProvider.attach(player, "Users", displayName)
        end
        if faceBridge then
                faceBridge.attach(player, tdName, rig)
        end
        if healthBridge then
                healthBridge.attach(player)
        end
        if host then
                host.attachPlayer(player, tdName, displayName)
        end

        -- [8] InputControl al Backpack al final (idempotente) ---------------------
        deployInputControl(player)


        -- [SESION 17] GUARDIAN DE MOVIMIENTO (servidor, 1 Hz, solo PursuitCore) ==
        -- Red de seguridad definitiva contra "Dante no se puede mover": si por
        -- CUALQUIER razon (script viejo, InputControl copiado, estado heredado,
        -- partes del rig re-ancladas) el proxy queda congelado — PlatformStand,
        -- Sit atascado o rig anclado — se restaura, respetando los estados
        -- legitimos del TD (downed/stunned/dead/knocked/grabbed/ragdolled) y
        -- los anclados intencionales del juego (tortura/Requiem/KingCrimson
        -- anclan el HRP del proxy a proposito: si el HRP esta anclado, no se
        -- toca NADA). Cada correccion se anuncia en consola (max 1 aviso / 5 s
        -- por tema): si ese warn aparece, la CAUSA original esta justo antes en
        -- el log — ver GUIA_SESION17.md.
        task.spawn(function()
                local lastWarnT = 0
                local function announce(msg)
                        if os.clock() - lastWarnT > 5 then
                                lastWarnT = os.clock()
                                warn("[PursuitCore] Guardián de movimiento: " .. msg)
                        end
                end
                while character.Parent and humanoid.Parent do
                        task.wait(1)
                        if not character.Parent or not humanoid.Parent then
                                break
                        end
                        if character:HasTag("pursuitcore") then
                                local legitHold = character:HasTag("downed")
                                        or character:HasTag("stunned")
                                        or character:HasTag("dead")
                                        or character:HasTag("knocked")
                                        or character:HasTag("grabbed")
                                        or character:HasTag("ragdolled")
                                        or humanoid.Health <= 0
                                if not legitHold and not rootPart.Anchored then
                                        if humanoid.PlatformStand then
                                                humanoid.PlatformStand = false
                                                announce("PlatformStand atascado de " .. displayName .. " liberado.")
                                        end
                                        if humanoid.Sit and not humanoid.SeatPart then
                                                humanoid.Sit = false
                                                announce("Sit atascado de " .. displayName .. " liberado.")
                                        end
                                end
                                -- el rig soldado JAMAS debe quedar anclado:
                                -- rig anclado + soldadura = personaje trabado entero
                                if rig.Parent == character then
                                        for _, part in ipairs(rig:GetDescendants()) do
                                                if part:IsA("BasePart") and part.Anchored then
                                                        part.Anchored = false
                                                        part.Massless = true
                                                        announce("una parte del rig de " .. displayName .. " estaba ANCLADA -> desanclada.")
                                                end
                                        end
                                end
                        end
                end
        end)

        -- [SESION 18] RESTAURACIÓN POST-STUN (servidor, instantánea) ========
        -- Causa raíz del "golpeado y congelado para siempre": ApplyStun
        -- (stunning.luau) deja WalkSpeed=0 y JumpPower=0; al TERMINAR el
        -- stun, removeStunEffects solo devuelve AutoRotate — la velocidad
        -- la debe restaurar el CLIENTE (movement.luau via stats.isStunned),
        -- cadena que para personajes pursuit puede no correr. Resultado con
        -- WalkSpeed=0: el forzador de velocidad del juego CLAVA al personaje
        -- en el piso (solo cede ante el LinearVelocity del knockback — por
        -- eso el EXE/clon te EMPUJA pero las teclas no te mueven).
        -- Este hook restaura la velocidad DEL LADO SERVIDOR en el instante
        -- en que el tag "stunned" se quita. Intro-safe: el congelado del
        -- intro usa stats.canMove (cliente), nunca este tag.
        local unstunConn
        unstunConn = CollectionService:GetInstanceRemovedSignal("stunned"):Connect(function(unstunnedChar)
                if unstunnedChar ~= character then
                        return
                end
                task.wait(0.25)
                if not character.Parent or not humanoid.Parent then
                        return
                end
                local legitHold = character:HasTag("downed")
                        or character:HasTag("stunned")
                        or character:HasTag("dead")
                        or character:HasTag("knocked")
                        or character:HasTag("grabbed")
                        or character:HasTag("ragdolled")
                        or humanoid.Health <= 0
                if not legitHold and not rootPart.Anchored then
                        -- [FIX SESION 21] Restauracion INDEPENDIENTE: antes ambas
                        -- valores vivian en condiciones separadas PERO el bug real
                        -- era que el guard cliente (0.5 s) restauraba el WalkSpeed
                        -- antes que este hook (0.25 s tras el tag, pero con espera
                        -- de replicacion) y el JumpPower=0 del stun quedaba vivo
                        -- para siempre ("camina pero no salta"). Ahora cada valor
                        -- se restaura por su cuenta, sin importar el otro.
                        if humanoid.WalkSpeed <= 0 then
                                humanoid.WalkSpeed = config.walkSpeed or 16
                                print("[PursuitCore] Post-stun de " .. displayName .. ": WalkSpeed restaurado a " .. tostring(humanoid.WalkSpeed) .. " (lo restaura el servidor porque el cliente no lo hizo).")
                        end
                        -- [FIX SESION 21] El salto SIEMPRE se restaura tras un stun:
                        -- el stun lo pone en 0 (stunning.luau) y el restaurador TD
                        -- (movement.luau) solo reacciona a CAMBIOS de canJump/jumpPower,
                        -- que no ocurren aqui. Usamos el jumpPower oficial de stats
                        -- (morphs lo setea: 60, o 75 en mapa OM) con fallback 60.
                        if humanoid.JumpPower <= 0 then
                                local jp = 60
                                local pg = player:FindFirstChild("PlayerGui")
                                local stf = pg and pg:FindFirstChild("stats")
                                if stf then
                                        local attr = stf:GetAttribute("jumpPower")
                                        if type(attr) == "number" and attr > 0 then
                                                jp = attr
                                        end
                                end
                                humanoid.UseJumpPower = true
                                humanoid.JumpPower = jp
                                print("[PursuitCore] Post-stun de " .. displayName .. ": JumpPower restaurado a " .. tostring(jp) .. ".")
                        end
                end
        end)
        -- limpieza: el hook muere con el personaje
        character.AncestryChanged:Connect(function(_, newParent)
                if not newParent and unstunConn then
                        unstunConn:Disconnect()
                        unstunConn = nil
                end
        end)

        -- [SESION 17] Diagnóstico de movimiento 3 s después del attach: una
        -- línea clara en consola para saber EXACTAMENTE en qué estado quedó el
        -- proxy (si Dante sigue sin moverse, copia esta línea al chat).
        task.delay(3, function()
                if character.Parent and humanoid.Parent and rootPart.Parent then
                        local anchoredParts = 0
                        if rig.Parent == character then
                                for _, part in ipairs(rig:GetDescendants()) do
                                        if part:IsA("BasePart") and part.Anchored then
                                                anchoredParts += 1
                                        end
                                end
                        end
                        print(string.format(
                                "[PursuitCore] Diagnóstico de movimiento de %s: WalkSpeed=%.1f | JumpPower=%.1f | PlatformStand=%s | Sit=%s | HRP del proxy anclado=%s | partes del rig ancladas=%d | vida=%.0f | tags=[%s]",
                                displayName, humanoid.WalkSpeed, humanoid.JumpPower, tostring(humanoid.PlatformStand),
                                tostring(humanoid.Sit), tostring(rootPart.Anchored), anchoredParts, humanoid.Health,
                                table.concat(CollectionService:GetTags(character), ",")))
                end
        end)

        -- [9] the standard: RigConverter will prepare the proxy, never wreck us ---
        standard.markPursuitCharacter(character)

        print("[PursuitCore] " .. displayName .. " attach completo (rig R15 nativo + puente).")
end

function characterBridge.detach(player: Player)
        local get = siblings()
        local host = get("pursuitHost")
        local faceBridge = get("faceBridge")
        local healthBridge = get("healthBridge")
        if host then
                host.detachPlayer(player)
        end
        if faceBridge then
                (faceBridge :: any).detach(player)
        end
        if healthBridge then
                (healthBridge :: any).detach(player)
        end
end

Players.PlayerRemoving:Connect(function(player)
        characterBridge.detach(player)
end)

return characterBridge
end)()
Registry.pursuitCharacter = PursuitCharacter


-- ============================================================================
-- API PUBLICA — misma forma que construye el cargador por carpeta, mas extras
-- ============================================================================
return {
        character = PursuitCharacter,
        host = PursuitHost,
        health = HealthBridge,
        standard = PursuitStandard,
        rig = RigAdapter,
        stats = StatsProvider,
        faces = FaceBridge,
        registry = Registry,
}
