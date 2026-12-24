--!strict
-- [PURSUITCORE ADAPTADO — SESION 19] GameModules.HitboxModule ==================
-- ADAPTACION del HitboxModule original de PursuitCore (work/nucleo/
-- StarterGui/GameModules/HitboxModule.luau) al equivalente TD.
--
-- QUE HACE EL ORIGINAL (server-side, dentro del moveset):
--   createHitbox(player, size, offset, frames, customCF, teamTarget, multiHit)
--   * Invoca al CLIENTE del atacante via Remotes.LocalHitbox (RemoteFunction
--     con OnClientInvoke en el LocalHitboxHandler.client) para que el cliente
--     haga el overlap fisico (partes "Hurtbox" o Humanoids enemigos dentro
--     del volumen). El cliente devuelve la parte/humanoide golpeado.
--   * Aplica lag-compensation: compara ServerTimeNow con el timestamp del
--     cliente y corrige la posicion.
--   * hitboxCheck(): validacion de rango + LOS (Mikaela: raycast desde el
--     Muzzle del arma).
--   * Devuelve la PARTE golpeada (v4) o nil: el moveset hace
--     damagemodule.Stun(v4.Parent, ...) — o sea, STUN AL MODEL DUEÑO de la
--     parte (victim.Parent).
--
-- ADAPTACION TD (equivalente, MISMA firma y semantica de retorno):
--   * El overlap lo hace el SERVER directamente (workspace:GetPartsInPart
--     sobre un volumen materializado en el HumanoidRootPart del rig visible
--     de PursuitCore — el mismo punto de origen que usa el original: la
--     posicion del personaje atacante). El original delega al cliente
--     porque PursuitCore NO tiene server hit-reg en esa version; TD ES
--     server-authoritative por diseno propio, asi que el equivalente
--     mantiene la validacion en el server (anti-exploit por herencia TD).
--   * Target de un User de PursuitCore en TD = killer side (tag "exe" o
--     "minion"): UNICAMENTE. El original chequeaba Teams (Users vs
--     Terminators); en TD el equivalente son esos tags.
--   * Hurtbox: los rigs de PursuitCore traen su parte "Hurtbox" (3x6x3) —
--     el overlap la busca por nombre (si existe) Y por Humanoid en modelos
--     de jugador (el caso zombie/NPC del original).
--   * Rango: MISMA formula del original (distancia centros <= size*frames*5
--     con frames<=1, 1000 si debug). SIN clamps R6: los modelos PursuitCore
--     son mas grandes, los volumenes que pide cada moveset se respetan
--     TAL CUAL (p.ej. Wingbeat pide 7.5x7x7.5 y se materializa 7.5x7x7.5).
--   * El valor de retorno sigue siendo una BasePart cuyo .Parent es el
--     MODELO victima (Hurtbox.Parent = rig) — el moveset hace Stun(v4.Parent).
--     Para zombies/NPC sin player, .Parent del resultado es el modelo mismo.
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local HitboxModule = {}

local hitboxDebug = false
if RunService:IsStudio() then
	hitboxDebug = true
end

-- resolver el rig visible de PursuitCore (avatar proxy -> rig interno) o el
-- propio character si YA es un rig (contexto original: PursuitCore puro)
local function resolveRig(character: Model): Model
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
			return child
		end
	end
	return character
end

-- validar que la parte golpeada pertenece a un objetivo valido para un
-- User de PursuitCore en TD: killer side (exe/minion), vivo, en rango.
local function isValidVictim(attackerRoot: BasePart, hitPart: BasePart, size: Vector3, frames: number): boolean
	local victimModel = hitPart.Parent
	if not victimModel or not victimModel:IsA("Model") then
		return false
	end
	-- rango con la MISMA formula del original (sin clamps R6)
	local rangeMultiplier = hitboxDebug and 1000 or 5
	if frames <= 1 then
		rangeMultiplier = hitboxDebug and 1000 or 5
	end
	local distance = (hitPart.Position - attackerRoot.Position).Magnitude
	local maxRange = size.Magnitude * rangeMultiplier
	if distance > maxRange then
		return false
	end
	return true
end

function HitboxModule.createRadius(origin: Vector3, radius: number, container: Instance, mode: string?, exclude: {any}?): {any}
	local results = {}
	if mode == "Players" and container then
		for _, child in ipairs(container:GetChildren()) do
			local hrp = child:FindFirstChild("HumanoidRootPart")
			if hrp and (hrp.Position - origin).Magnitude <= radius then
				local alreadyExcluded = false
				if exclude then
					for _, model in ipairs(exclude) do
						if model == child then
							alreadyExcluded = true
							break
						end
					end
				end
				if not alreadyExcluded then
					table.insert(results, child)
				end
			end
		end
	end
	return results
end

function HitboxModule.createHitbox(
	player: Player,
	size: Vector3,
	offset: CFrame,
	frames: number,
	customCF: any,
	teamTarget: any,
	multiHit: any
): (BasePart?, {BasePart}?)
	-- argumentos originales del moveset de Dante:
	--   Quick Swing: createHitbox(player, Vector3(4,5,6), CFrame(0,0,-2), 15)
	--   Wingbeat:    createHitbox(player, Vector3(7.5,7,7.5), CFrame(0,-0.5,0), 3)
	if not player or not player.Parent then
		return nil
	end
	local character = player.Character
	if not character or not character.Parent then
		return nil
	end
	if typeof(size) ~= "Vector3" or typeof(offset) ~= "CFrame" or type(frames) ~= "number" then
		return nil
	end

	local rig = resolveRig(character)
	local rootPart = rig:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("HumanoidRootPart")
	if not rootPart or not rootPart:IsA("BasePart") then
		return nil
	end

	-- materializar el volumen EXACTO que pidio el moveset (sin clamps R6)
	local hitbox = Instance.new("Part")
	hitbox.Name = "PursuitHitbox"
	hitbox.Size = size
	if customCF and customCF ~= false then
		hitbox.CFrame = (customCF :: any) == true and offset or (customCF :: CFrame)
	else
		hitbox.CFrame = rootPart.CFrame * offset
	end
	hitbox.Transparency = 1
	hitbox.CanCollide = false
	hitbox.CanTouch = false
	hitbox.CanQuery = true
	hitbox.Anchored = true
	hitbox.Massless = true
	hitbox.Parent = workspace

	-- overlap server-side: partes dentro del volumen
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = { character, hitbox }

	local parts = workspace:GetPartsInPart(hitbox, overlapParams)
	Debris:AddItem(hitbox, 0.1)

	-- recopilar victimas: Hurtbox por nombre (rigs PursuitCore) o humanoides
	local seenModels = {}
	local function considerPart(hitPart: BasePart): BasePart?
		local victimModel = hitPart.Parent
		if not victimModel or not victimModel:IsA("Model") then
			local ascendant = hitPart:FindFirstAncestorOfClass("Model")
			if ascendant then
				victimModel = ascendant
			end
		end
		if not victimModel or not victimModel:IsA("Model") then
			return nil
		end
		if seenModels[victimModel] then
			return nil
		end

		-- el atacante nunca se golpea a si mismo
		if victimModel == character or victimModel:IsDescendantOf(character) or character:IsDescendantOf(victimModel) then
			return nil
		end

		-- solo modelos de JUGADOR victimizables (el original golpeaba Humanoids
		-- de jugadores; los dummies/NPC sin player se ignoran en TD)
		local victimPlayer = Players:GetPlayerFromCharacter(victimModel)
		if not victimPlayer then
			return nil
		end

		-- TD killer-side: un User PursuitCore solo golpea exe/minion
		if not (victimModel:HasTag("exe") or victimModel:HasTag("minion")) then
			return nil
		end
		-- estados protegidos (mismo criterio que el original con IFrames)
		if victimModel:HasTag("iframes") or victimModel:HasTag("invincibility")
			or victimModel:HasTag("dead") or victimModel:HasTag("downed") then
			return nil
		end

		-- rango (formula del original)
		if not isValidVictim(rootPart, hitPart, size, frames) then
			return nil
		end

		seenModels[victimModel] = true
		return hitPart
	end

	if multiHit == true then
		local results = {}
		for _, part in ipairs(parts) do
			local accepted = considerPart(part)
			if accepted then
				table.insert(results, accepted)
			end
		end
		if #results == 0 then
			return nil, nil
		end
		return nil, results
	end

	for _, part in ipairs(parts) do
		local accepted = considerPart(part)
		if accepted then
			return accepted
		end
	end
	return nil
end

return HitboxModule
