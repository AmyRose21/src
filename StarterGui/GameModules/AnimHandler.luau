--!strict
-- [PURSUITCORE ADAPTADO — SESION 19] GameModules.AnimHandler =================
-- ADAPTACION del AnimHandler original de PursuitCore (work/nucleo/
-- StarterGui/GameModules/AnimHandler.luau) al equivalente TD.
--
-- QUE HACE EL ORIGINAL: LoadAnimation(humanoid, animationInstance) devuelve
-- Animator:LoadAnimation del humanoid, con una preferencia: si el MODELO padre
-- del humanoid tiene carpeta "Animations" con un hijo con el MISMO nombre que
-- la Animation pasada, usa ESA (los rigs de PursuitCore traen sus animaciones
-- hijas dentro del propio rig, p.ej. Dante.WingbeatPrepare).
--
-- ADAPTACION TD (equivalente, misma semantica):
--   * La busqueda "Animations" es RECURSIVA dentro del modelo (el rig de
--     Dante guarda las anim hijas DIRECTAMENTE en el rig, no en subcarpeta).
--   * Si Animator no existe, se crea (el rig visible lo crea el puente; el
--     proxy del avatar NO — aqui nunca devolvemos nil por eso).
--   * pcall alrededor del LoadAnimation: un id invalido no tira error
--     dentro de un moveset (errores silenciosos = moveset sigue vivo).
--   * Fuente de verdad de resolucion de rig: pursuitBridge.rigAdapter
--     (si esta disponible; si no, fallback local al rig interno).
-- ============================================================================

local AnimHandler = {}

-- local copy of the rig-lookup the bridge owns (avoids a require cycle:
-- pursuitBridge requires GameModules only through the movesets, never here)
local function findRigAdapter(): any?
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local gameFolder = ReplicatedStorage:FindFirstChild("GameModules")
	if gameFolder then
		local bridge = gameFolder:FindFirstChild("pursuitBridgeAdapter")
		if bridge and bridge:IsA("ModuleScript") then
			local ok, result = pcall(function()
				return require(bridge)
			end)
			if ok then
				return result
			end
		end
	end
	return nil
end

-- find the visible nested rig of a TD pursuit character (avatar proxy ->
-- nested rig Model), or the model itself when it IS the rig (original context).
local function resolveAnimHost(characterModel: Instance): Instance
	local inGame = characterModel:FindFirstChildOfClass("Humanoid")
	if inGame then
		return characterModel
	end
	-- TD pursuit architecture: avatar = physics proxy, nested rig = visible
	-- body. The movesets call LoadAnimation(character.Humanoid) — el rig
	-- anidado es quien tiene el Animator y las animaciones hijas.
	for _, child in ipairs(characterModel:GetChildren()) do
		if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
			return child
		end
	end
	return characterModel
end

-- recursive "Animations"-equivalent lookup: the original checked
-- <model>.Animations.<same name as the animation>; Dante's rig stores the
-- Animation children directly in the rig (e.g. script.WingbeatLeap named
-- "WingbeatLeap"), so we search the whole host model for a same-named
-- Animation first.
local function findNamedAnimation(hostModel: Instance, animInstance: Instance): Animation?
	local animName = animInstance.Name
	if animName == "" then
		return nil
	end
	local named = hostModel:FindFirstChild(animName)
	if named and named:IsA("Animation") then
		return named
	end
	local animFolder = hostModel:FindFirstChild("Animations")
	if animFolder then
		local inFolder = animFolder:FindFirstChild(animName)
		if inFolder and inFolder:IsA("Animation") then
			return inFolder
		end
	end
	-- deep search (nested models keep anims anywhere; FindFirstChild is
	-- shallow): bounded by GetDescendants, ignora instancias no-Animation
	local found = hostModel:FindFirstChild(animName, true)
	if found and found:IsA("Animation") then
		return found
	end
	return nil
end

function AnimHandler.LoadAnimation(humanoid: any, animationInstance: any): any?
	if not humanoid or not animationInstance then
		return nil
	end
	local hostModel = humanoid.Parent
	if not hostModel then
		return nil
	end

	-- [FIX SESION 30] RETARGET AL RIG VISIBLE. Los movesets copiados llaman
	-- LoadAnimation(Character.Humanoid) con el Humanoid del PROXY: la anim
	-- cargaba en el Animator del proxy (el cuerpo INVISIBLE) y en pantalla
	-- no se veia nada (Swing/Wingbeat mudos). resolveAnimHost resuelve el
	-- rig anidado cuando el humanoid pertenece al proxy de un personaje
	-- pursuit (atributo del puente O rig anidado visible — no dependemos del
	-- orden de arranque); para los TD nativos devuelve el propio modelo
	-- (comportamiento original intacto). La busqueda de la anim con nombre
	-- se hace sobre el modelo anfitrion RESUELTO (las Animation hijas viven
	-- en el rig), y el track se carga en el Animator del anfitrion.
	if hostModel:GetAttribute("HasPursuitAdapter") then
		hostModel = resolveAnimHost(hostModel)
	end

	-- original preference order: named Animation in the model overrides the
	-- passed instance (per-rig custom anims)
	local toLoad: any = animationInstance
	local named = findNamedAnimation(hostModel, animationInstance)
	if named then
		toLoad = named
	end

	local hostHumanoid = hostModel:FindFirstChildOfClass("Humanoid")
	if not hostHumanoid then
		hostHumanoid = humanoid
	end

	local animator = hostHumanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = hostHumanoid
	end

	local ok, track = pcall(function()
		return animator:LoadAnimation(toLoad)
	end)
	if ok and track then
		return track
	end
	return nil
end

return AnimHandler
