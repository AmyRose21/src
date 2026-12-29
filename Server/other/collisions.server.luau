--!strict
-- [S56 · LOBBY SIN COLISIÓN ENTRE PERSONAJES] Dueña: "en el lobby los personajes
-- ya no podrán colisionarse entre sí".
-- Antes este script solo metía en el grupo a los rigs R6 y SOLO UNA vez, al
-- aparecer el personaje: los avatares R15 (la dueña es R15) y cualquier pieza
-- añadida después (morph, accesorios que cargan tarde, rigs de PursuitCore)
-- seguían chocando. Ahora:
--   · grupo «PlayersNoCollide» para TODOS los personajes, sin mirar el rig;
--   · se aplica en el LOBBY y se vigila cada pieza que aparezca después;
--   · en ronda no se toca nada: morphs.server.luau pone el grupo 'Player' a
--     las piezas del morph (fricción 2.0 del TD) y ese grupo manda.
-- El grupo viejo «R6PlayersNoCollide» se sigue registrando por si algo lo usa.

local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")

local GROUP = "PlayersNoCollide"
local LEGACY_GROUP = "R6PlayersNoCollide"

local okLegacy = pcall(function()
	PhysicsService:RegisterCollisionGroup(LEGACY_GROUP)
end)
local okGroup = pcall(function()
	PhysicsService:RegisterCollisionGroup(GROUP)
end)
if not okGroup then
	warn("[COLISIONES] No se pudo registrar el grupo " .. GROUP)
	return
end
-- los personajes del lobby no chocan entre sí (ni con los del grupo viejo)
pcall(function()
	PhysicsService:CollisionGroupSetCollidable(GROUP, GROUP, false)
end)
if okLegacy then
	pcall(function()
		PhysicsService:CollisionGroupSetCollidable(GROUP, LEGACY_GROUP, false)
	end)
end

-- ¿Está el personaje en el lobby? = sin las etiquetas de ronda/selección/morph
-- (mismo criterio que el sistema de trofeos: «in-game» = ya hay ronda).
local function isInLobby(character: Instance): boolean
	return not character:HasTag("in-game")
		and not character:HasTag("morphed")
		and not character:HasTag("selecting")
end

local function applyToPart(part: Instance)
	if part:IsA("BasePart") then
		pcall(function()
			(part :: BasePart).CollisionGroup = GROUP
		end)
	end
end

local function applyToCharacter(character: Instance)
	if not isInLobby(character) then return end
	for _, descendant in ipairs(character:GetDescendants()) do
		applyToPart(descendant)
	end
end

local function setupCharacter(character: Instance)
	-- el Humanoid puede replicar un instante después
	if not character:FindFirstChildOfClass("Humanoid") then
		task.wait(0.5)
	end
	if not character.Parent then return end
	applyToCharacter(character)
	-- piezas añadidas después (morph de prueba en el lobby, accesorios tardíos,
	-- rigs de PursuitCore): entran al grupo si sigue en el lobby
	character.DescendantAdded:Connect(function(descendant)
		if isInLobby(character) then
			applyToPart(descendant)
		end
	end)
end

local function onPlayerAdded(player: Player)
	player.CharacterAdded:Connect(function(character)
		task.spawn(setupCharacter, character)
	end)
	if player.Character then
		task.spawn(setupCharacter, player.Character)
	end
end

for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player) -- [S56] también los que ya están: conecta su CharacterAdded
end

Players.PlayerAdded:Connect(onPlayerAdded)
print("[COLISIONES] S56: en el lobby los personajes no colisionan entre sí (grupo " .. GROUP .. ", todos los rigs).")
