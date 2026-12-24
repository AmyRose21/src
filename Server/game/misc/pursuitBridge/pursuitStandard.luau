--!strict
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

-- [SESION 20 — MUNDO B] Delegacion al registro central pursuitWorld =========
-- "Dos mundos, un server": TODO lo que pregunta "¿este personaje es del
-- mundo B (PursuitCore)?" debe terminar aca. pursuitWorld.REGISTRY es la
-- fuente de verdad; este modulo sigue exponiendo la misma superficie que
-- siempre (isPursuitName/isPursuitCharacter/getConfig) para no romper a
-- los consumidores existentes (RigConverter, morphs, healthBridge...).
-- Nueva regla: si el mundo B dice "si", este modulo TAMBIEN dice "si"
-- (union de registros), asi agregar un personaje en pursuitWorld basta.
local ok, world = pcall(function()
	-- [SESION 20b] Orden: hermano directo (carpeta del puente) y, si no,
	-- la copia de ReplicatedStorage (el host la publica ahi).
	local sibling = script.Parent:FindFirstChild("pursuitWorld")
	if sibling and sibling:IsA("ModuleScript") then
		return require(sibling)
	end
	local rs = game:GetService("ReplicatedStorage")
	local w = rs:FindFirstChild("pursuitWorld")
	if w and w:IsA("ModuleScript") then
		return require(w)
	end
	return nil
end)
if ok and world then
	local superIsName = standard.isPursuitName
	standard.isPursuitName = function(name: string?): boolean
		if superIsName(name) then return true end
		return world.isWorldMember(name)
	end
	local superGetConfig = standard.getConfig
	standard.getConfig = function(name: string?): {[string]: any}?
		local own = superGetConfig(name)
		if own ~= nil then return own end
		local w = world.getConfig(name)
		if w ~= nil then
			-- merge superficial: la entrada del mundo B entra como config
			-- PursuitCore (displayName, containerChild por defecto, etc.)
			return {
				displayName = w.displayName,
				containerChild = "StarterCharacter",
				hipHeight = 1.75,
				rigYOffset = 0,
				health = w.health,
				walkSpeed = w.walkSpeed,
				runSpeed = w.runSpeed,
				faces = nil, -- sin FacialExpressions propias del juego de origen
				worldMember = true,
			}
		end
		return nil
	end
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
