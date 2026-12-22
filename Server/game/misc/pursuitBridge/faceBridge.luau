--!native
--!strict
-- ============================================================
-- [NUEVO: PUENTE PURSUITCORE] faceBridge.luau
-- Traduce el sistema de expresiones de PursuitCore (FacialExpressionsModule)
-- al estado de vida del TD. Reconstruido desde el decompilado:
--
--   PursuitCore: Character.Face.Face (Decal) .Texture = tabla[key];
--   tabla = FacialExpressions del PERSONAJE (la que el usuario paso):
--     Neutral    = rbxassetid://137540087908659
--     Hurt       = rbxassetid://128334068133310
--     LastLife   = rbxassetid://85872897193123
--     Dead       = rbxassetid://77979373176987
--   Al recibir dano pone "Hurt" 3s y luego revierte segun atributo Downs.
--
--   TD no tiene sistema de caras (setHurtFrame es solo flash de pantalla),
--   asi que este puente LO AÑADE sin tocar nada del TD: escucha
--   displayPlayers.<jugador>.health (el amo) y mapea:
--     health > 35%            -> Neutral
--     0 < health <= 35%       -> LastLife  (equivalente a " Downs > 0 ")
--     health == 0 (tag dead)  -> Dead
--     golpe recibido          -> Hurt por 3s y revert
--
-- Instalacion: Server/game/misc/pursuitBridge/faceBridge.luau
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")

local faceBridge = {}

-- Umbral de "ultima vida" en fraccion del max (PursuitCore usa Downs,
-- el TD no tiene downs: usamos el 35% del max como equivalente visual).
local LAST_LIFE_RATIO = 0.35
local HURT_REVERT_DELAY = 3 -- mismo delay que ChangeExpression

local bridges: { [number]: { conns: { RBXScriptConnection } } } = {}

-- Encuentra el Decal de la cara con la misma resiliencia del modulo
-- original: Character.Face.Face (Dante anida el rig, se busca recursivo).
local function findFaceDecal(char: Model): Decal?
	local faceModel = char:FindFirstChild("Face", true)
	if not faceModel then
		return nil
	end
	local decal = faceModel:FindFirstChild("Face")
	if decal and decal:IsA("Decal") then
		return decal
	end
	return faceModel:FindFirstChildOfClass("Decal", true)
end

-- Resuelve la tabla de expresiones del personaje: FacialExpressions del
-- modelo (ModuleScript), como en el dump (require(FacialExpressions)).
local function getFaces(char: Model): { [string]: string }?
	local fexp = char:FindFirstChild("FacialExpressions", true)
	if fexp and fexp:IsA("ModuleScript") then
		local ok, faces = pcall(require, fexp)
		if ok and type(faces) == "table" then
			return faces
		end
	end
	return nil
end

local function setTexture(char: Model, faces: { [string]: string }, key: string): boolean
	local tex = faces[key]
	local face = findFaceDecal(char)
	if not (tex and face) then
		return false
	end
	if face.Texture ~= tex then
		face.Texture = tex
	end
	return true
end

-- Estado estable segun la vida real del TD (aqui NO hay delay: es el
-- estado permanente del personaje, no una expresion transitoria).
local function applyStableState(char: Model, faces: { [string]: string }, hp: NumberValue)
	if char:HasTag("dead") or hp.Value <= 0 then
		setTexture(char, faces, "Dead")
		return
	end
	local maxHealth = hp:GetAttribute("maxHealth") or 100
	if hp.Value <= maxHealth * LAST_LIFE_RATIO then
		setTexture(char, faces, "LastLife")
	else
		setTexture(char, faces, "Neutral")
	end
end

function faceBridge.attach(player: Player)
	local char = player.Character
	local disp = displayPlayers:FindFirstChild(player.Name)
	local hp = disp and disp:FindFirstChild("health") :: NumberValue?
	local faces = char and getFaces(char)
	if not (char and hp and faces) then
		return -- personaje sin FacialExpressions: TD puro, no hacer nada
	end

	faceBridge.detach(player)
	applyStableState(char, faces, hp)

	local conns: { RBXScriptConnection } = {}

	-- Cada caida de vida = expresion Hurt 3s (comportamiento
	-- ChangeExpression del DamageModule: lineas 266 + delay p3=3)
	local lastHealth = hp.Value
	table.insert(conns, hp.Changed:Connect(function()
		local charNow = player.Character
		if not charNow then return end
		local facesNow = getFaces(charNow)
		if not facesNow then return end

		if hp.Value < lastHealth then
			-- dano: Hurt transitorio y revert al estado estable
			setTexture(charNow, facesNow, "Hurt")
			task.delay(HURT_REVERT_DELAY, function()
				local c = player.Character
				if c and c.Parent then
					applyStableState(c, facesNow, hp)
				end
			end)
		end
		lastHealth = hp.Value
		applyStableState(charNow, facesNow, hp)
	end))

	-- Muerte real del TD (tag dead, no Humanoid.Died)
	table.insert(conns, CollectionService:GetInstanceAddedSignal("dead"):Connect(function(tagged: Instance)
		if tagged ~= char then return end
		local facesNow = getFaces(char)
		if facesNow then
			setTexture(char, facesNow, "Dead")
		end
	end))

	-- Revives del TD (revives.server.luau quita el tag): estado estable
	table.insert(conns, CollectionService:GetInstanceRemovedSignal("dead"):Connect(function(untagged: Instance)
		if untagged ~= char then return end
		local facesNow = getFaces(char)
		if facesNow then
			applyStableState(char, facesNow, hp)
		end
	end))

	bridges[player.UserId] = { conns = conns }
end

function faceBridge.detach(player: Player)
	local bridge = bridges[player.UserId]
	if not bridge then return end
	for _, conn in ipairs(bridge.conns) do
		conn:Disconnect()
	end
	bridges[player.UserId] = nil
end

function faceBridge.isAttached(player: Player): boolean
	return bridges[player.UserId] ~= nil
end

-- [FIX MEMORIA]
Players.PlayerRemoving:Connect(function(player)
	faceBridge.detach(player)
end)

return faceBridge
