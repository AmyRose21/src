--!native
--!strict
-- ============================================================
-- [NUEVO: PUENTE PURSUITCORE] rigAdapter.luau
-- Adaptador de rig: cada personaje se mantiene en su rig NATIVO
-- (Dante = R15 anidado, Amy = R6 con carpetas de meshes) y este modulo
-- solo traduce CONSULTAS cuando una misma herramienta necesita una
-- parte del rig contrario. NUNCA modifica ni convierte el modelo.
--
-- Verificado en el dump:
--   - AnimHandler.LoadAnimation usa el Animator del Humanoid y una
--     carpeta opcional < rig >.Animations: funciona igual en R6 y R15.
--   - Las animaciones son rbxassetid:// y cargan solas sobre el rig
--     correcto; el adaptador no toca la carga.
--   - El TD lista R6_STANDARD_PART_NAMES (Head, Torso, brazos, piernas):
--     este mappeo resuelve esas consultas sobre un R15 y viceversa.
--
-- Instalacion: Server/game/misc/pursuitBridge/rigAdapter.luau
-- ============================================================

local rigAdapter = {}

-- Equivalencia R6 -> R15 (solo consultas). Orden de preferencia:
-- torso R6 -> UpperTorso primero (hitboxes/attach de la parte alta).
local R6_TO_R15: { [string]: { string } } = {
	["Torso"] = { "UpperTorso", "LowerTorso" },
	["Head"] = { "Head" },
	["Left Arm"] = { "LeftUpperArm", "LeftLowerArm", "LeftHand" },
	["Right Arm"] = { "RightUpperArm", "RightLowerArm", "RightHand" },
	["Left Leg"] = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" },
	["Right Leg"] = { "RightUpperLeg", "RightLowerLeg", "RightFoot" },
	["HumanoidRootPart"] = { "HumanoidRootPart" },
}

-- Equivalencia inversa R15 -> R6 (para herramientas PursuitCore que
-- busquen partes R15 sobre un personaje TD R6).
local R15_TO_R6: { [string]: string } = {
	UpperTorso = "Torso", LowerTorso = "Torso",
	LeftUpperArm = "Left Arm", LeftLowerArm = "Left Arm", LeftHand = "Left Arm",
	RightUpperArm = "Right Arm", RightLowerArm = "Right Arm", RightHand = "Right Arm",
	LeftUpperLeg = "Left Leg", LeftLowerLeg = "Left Leg", LeftFoot = "Left Leg",
	RightUpperLeg = "Right Leg", RightLowerLeg = "Right Leg", RightFoot = "Right Leg",
	Head = "Head", HumanoidRootPart = "HumanoidRootPart",
}

function rigAdapter.getRigType(character: Model): string?
	local hum = character:FindFirstChildOfClass("Humanoid")
	if not hum then
		return nil
	end
	return if hum.RigType == Enum.HumanoidRigType.R15 then "R15" else "R6"
end

-- Busca una parte por nombre canonico; si el personaje es del rig
-- contrario, traduce. Dante anida el rig (Model raiz -> Model interno),
-- por eso se usa busqueda recursiva con filtro de partes.
function rigAdapter.findCorePart(character: Model, name: string): BasePart?
	local direct = character:FindFirstChild(name, true)
	if direct and direct:IsA("BasePart") then
		return direct
	end

	local mapped = R6_TO_R15[name]
	if mapped then
		for _, r15Name in ipairs(mapped) do
			local part = character:FindFirstChild(r15Name, true)
			if part and part:IsA("BasePart") then
				return part
			end
		end
	end

	local inverse = R15_TO_R6[name]
	if inverse then
		local part = character:FindFirstChild(inverse, true)
		if part and part:IsA("BasePart") then
			return part
		end
	end
	return nil
end

-- Lista de "partes estandar" del personaje en el vocabulario del rig
-- que PIDA la consulta: una herramienta del TD sobre Dante recibe
-- nombres R6; un moveset PursuitCore sobre Amy recibe nombres R15.
function rigAdapter.listStandardParts(character: Model, asRig: string?): { BasePart }
	local parts: { BasePart } = {}
	local sourceRig = asRig or rigAdapter.getRigType(character) or "R6"
	local names = if sourceRig == "R15"
		then { "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftUpperLeg", "RightUpperLeg" }
		else { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }

	for _, n in ipairs(names) do
		local part = rigAdapter.findCorePart(character, n)
		if part then
			table.insert(parts, part)
		end
	end
	return parts
end

-- Carga de animaciones tolerante a ambos rigs (envoltorio del
-- AnimHandler de PursuitCore). Devuelve el AnimationTrack o nil,
-- NUNCA lanza: quien llama decide si silenciar.
function rigAdapter.loadAnimation(character: Model, anim: Animation): AnimationTrack?
	local hum = character:FindFirstChildOfClass("Humanoid")
	if not hum then
		return nil
	end
	local animator = hum:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = hum
	end

	-- carpeta opcional <rig>.Animations con override (patron AnimHandler)
	local container = hum.Parent
	if container then
		local anims = container:FindFirstChild("Animations")
		local override = anims and anims:FindFirstChild(anim.Name)
		if override and override:IsA("Animation") then
			return animator:LoadAnimation(override)
		end
	end
	return animator:LoadAnimation(anim)
end

return rigAdapter
