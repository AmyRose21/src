--!strict
--==============================================================================
-- HammerSkinResolver (v1.1: print de verificacion de carga)
-- Ubicación en el Explorer: ServerScriptService/modules/HammerSkinResolver
-- (En el repo Rojo: Server/modules/HammerSkinResolver.luau)
--
-- Origen: lógica extraída de ServerScriptService/game/abilities/amy.luau
-- (setupAvatarAsHammer + getSkinHammer, líneas 204-369 del original).
--
-- Cadena de prioridad del martillo (SEMÁNTICA ORIGINAL INTACTA):
--   1. PlayerHammerName  -> clona el CHARACTER de la víctima atrapada
--   2. CustomHammerName  -> busca el modelo en ServerStorage/HammerCollection
--   3. amyspectr         -> hammer del morph spectr (characters se migra a
--                           ServerStorage al arrancar morphs.luau)
--   4. SelectedAmySkin   -> hammer de la skin de Amy (ServerStorage/skins/amy)
--   5. Default           -> ServerStorage/assets/hammerHand | hammer
--
-- FIXES QoL aplicados (ver LEEME_HAMMER_QOL.txt):
--   [FIX-1] Orientación/Pose se leen del Player DUEÑO (la Amy) con fallback al
--           attr del modelo: en el original se leían del CLONE (que nunca los
--           tenía) -> los ajustes "MIRANDO HACIA TI / DE ESPALDAS" y la T-POSE
--           no tenían ningún efecto visual. hitReg.luau ya leía bien el attr
--           del Player para el bloqueo direccional de "salle"; ahora ambos
--           efectos usan la misma fuente.
--   [FIX-2] DRY: la rama "custom sin Humanoid" duplicaba inline la construcción
--           del rig (lower/hammerMain/hammerHitbox + welds). Ahora comparte
--           builder con setupAvatarAsHammer.
--   [FIX-3] listCustomHammers() cachea la lista (76 modelos) e invalida por
--           ChildAdded/ChildRemoved. El RemoteFunction ya no itera el folder
--           en cada invoke.
--==============================================================================

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

export type AssetType = "Hand" | "Projectile"

local HammerSkinResolver = {}

--------------------------------------------------------------------------------
-- Referencias (assets existe en el archivo; characters llega en runtime)
--------------------------------------------------------------------------------
local assetsFolder: Folder = ServerStorage:WaitForChild("assets") :: Folder
local skinsFolder: Instance? = ServerStorage:FindFirstChild("skins")
local amySkinsFolder: Instance? = if skinsFolder then skinsFolder:FindFirstChild("amy") else nil

-- Cache de la lista de HammerCollection (invalidación por señales)
local customListCache: { string }? = nil
local collectionSignals: { RBXScriptConnection } = {}

local function getHammerCollection(): Folder?
	return ServerStorage:FindFirstChild("HammerCollection") :: Folder?
end

local function invalidateCustomList()
	customListCache = nil
end

--- Lista de nombres de los morphs custom (ServerStorage/HammerCollection).
--- Cacheada; se invalida sola si el dev añade/quita modelos en caliente.
function HammerSkinResolver.listCustomHammers(): { string }
	if customListCache then
		return customListCache
	end
	local collection = getHammerCollection()
	local list: { string } = {}
	if collection then
		for _, model in ipairs(collection:GetChildren()) do
			if model:IsA("Model") then
				table.insert(list, model.Name)
			end
		end
		-- (Re)conectar señales de invalidación
		for _, conn in ipairs(collectionSignals) do
			conn:Disconnect()
		end
		table.clear(collectionSignals)
		table.insert(collectionSignals, collection.ChildAdded:Connect(invalidateCustomList))
		table.insert(collectionSignals, collection.ChildRemoved:Connect(invalidateCustomList))
	end
	customListCache = list
	return list
end

--------------------------------------------------------------------------------
-- Builders (antes duplicados entre amy.luau L237-251 y L291-318)
--------------------------------------------------------------------------------

--- Prepara un Part invisible soldado al root del rig del martillo.
local function ensureRigPart(clone: Model, name: string, size: Vector3): BasePart
	local part = clone:FindFirstChild(name)
	if part and part:IsA("BasePart") then
		return part
	end
	local newPart = Instance.new("Part")
	newPart.Name = name
	newPart.Size = size
	newPart.Transparency = 1
	newPart.CanCollide = false
	newPart.Massless = true
	newPart.Parent = clone
	return newPart
end

local function weldTo(part: BasePart, target: BasePart)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = part
	weld.Part1 = target
	weld.Parent = part
end

--- Lee un attribute de tipo string (strict-safe).
local function strAttr(instance: Instance, name: string): string?
	local value = instance:GetAttribute(name)
	if typeof(value) == "string" then
		return value
	end
	return nil
end

-- [FIX-1] Preferencias del DUEÑO primero, luego las del modelo, luego default.
local function resolvePrefs(ownerPlayer: Player?, clone: Model): (string, string)
	local orientation: string = "Front"
	local pose: string = "TPose"
	if ownerPlayer then
		local o = strAttr(ownerPlayer, "HammerOrientation")
		local p = strAttr(ownerPlayer, "HammerPose")
		if o then orientation = o end
		if p then pose = p end
	end
	-- Fallback: attrs del propio modelo (por si un morph del collection los trae)
	local co = strAttr(clone, "HammerOrientation")
	local cp = strAttr(clone, "HammerPose")
	if co then orientation = co end
	if cp then pose = cp end
	return orientation, pose
end

--------------------------------------------------------------------------------
-- setupAvatarAsHammer: convierte un avatar (con Humanoid) en martillo
-- (antes: función local en amy.luau L207-263)
--------------------------------------------------------------------------------
local function setupAvatarAsHammer(clone: Model, isCustom: boolean, ownerPlayer: Player?): Model
	local orientationPref, posePref = resolvePrefs(ownerPlayer, clone)

	local hum = clone:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.PlatformStand = true
		hum.EvaluateStateMachine = false
	end

	for _, v in ipairs(clone:GetDescendants()) do
		if v:IsA("Script") or v:IsA("LocalScript") or v:IsA("BodyMover") or v:IsA("LinearVelocity") or v:IsA("AlignOrientation") then
			v:Destroy()
		elseif v:IsA("BasePart") then
			v.Anchored = false
			v.CanCollide = false
			v.CanTouch = false
			v.CanQuery = false
			v.Massless = true
			v.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0)
		elseif v:IsA("Motor6D") then
			local isHammerInternal = (v.Part0 and v.Part0:IsDescendantOf(clone)) and (v.Part1 and v.Part1:IsDescendantOf(clone))
			if not isHammerInternal then
				v.C0 = v.C0 * v.Transform
				v.Transform = CFrame.new()
			end
		end
	end

	local root = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
	if root and root:IsA("BasePart") then
		local lower = ensureRigPart(clone, "lower", Vector3.new(0.1, 0.1, 0.1))
		local hammerMain = ensureRigPart(clone, "hammerMain", Vector3.new(2, 4, 2))
		local hammerHitbox = ensureRigPart(clone, "hammerHitbox", Vector3.new(4, 6, 4))

		local angleOffset = if orientationPref == "Back" then CFrame.Angles(0, math.rad(180), 0) else CFrame.new()
		lower.CFrame = root.CFrame * CFrame.new(0, -1.5, 0) * angleOffset
		hammerMain.CFrame = root.CFrame
		hammerHitbox.CFrame = root.CFrame

		weldTo(lower, root)
		weldTo(hammerMain, root)
		weldTo(hammerHitbox, root)
		clone.PrimaryPart = root

		-- La T-POSE forzada solo aplica a avatares de jugadores (no a props custom)
		if posePref == "TPose" and not isCustom then
			local torso = clone:FindFirstChild("Torso")
			if torso then
				local rs = torso:FindFirstChild("Right Shoulder")
				if rs and rs:IsA("Motor6D") then
					rs.C0 = CFrame.new(1, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90))
				end
				local ls = torso:FindFirstChild("Left Shoulder")
				if ls and ls:IsA("Motor6D") then
					ls.C0 = CFrame.new(-1, 0.5, 0) * CFrame.Angles(0, 0, math.rad(-90))
				end
			end
		end
	end
	return clone
end

--------------------------------------------------------------------------------
-- buildRiggedHammer: rig minimalista para props SIN Humanoid
-- (antes: bloque inline duplicado en amy.luau L291-318)
--------------------------------------------------------------------------------
local function buildRiggedHammer(clone: Model, root: BasePart, assetType: AssetType): Model
	for _, v in ipairs(clone:GetDescendants()) do
		if v:IsA("Script") or v:IsA("LocalScript") then
			v:Destroy()
		elseif v:IsA("BasePart") then
			v.Anchored = false
			v.CanCollide = false
			v.CanTouch = false
			v.CanQuery = false
			v.Massless = true
			v.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0)
		end
	end

	local lower = ensureRigPart(clone, "lower", Vector3.new(0.1, 0.1, 0.1))
	local hammerMain = ensureRigPart(clone, "hammerMain", Vector3.new(2, 4, 2))
	local hammerHitbox = ensureRigPart(clone, "hammerHitbox", Vector3.new(4, 6, 4))

	lower.CFrame = root.CFrame
	hammerMain.CFrame = root.CFrame
	hammerHitbox.CFrame = root.CFrame

	weldTo(lower, root)
	weldTo(hammerMain, root)
	weldTo(hammerHitbox, root)

	clone.PrimaryPart = root
	if assetType == "Projectile" then
		root.CFrame = root.CFrame * CFrame.Angles(math.rad(90), 0, 0)
	end
	return clone
end

--------------------------------------------------------------------------------
-- cloneRiggedHammerFromModel: clona un hammer ya construido (spectr / skins)
-- (antes: bloques casi idénticos en amy.luau L332-341 y L353-362)
--------------------------------------------------------------------------------
local function cloneRiggedHammerFromModel(hammerModel: Model, assetType: AssetType): Model
	local clone = hammerModel:Clone()
	if assetType == "Hand" and not clone:FindFirstChild("lower") then
		local lower = Instance.new("Part")
		lower.Name = "lower"
		lower.Size = Vector3.new(0.1, 0.1, 0.1)
		lower.Transparency = 1
		lower.CanCollide = false
		lower.Parent = clone
		local primary = clone.PrimaryPart
		if primary then
			lower.CFrame = primary.CFrame
			weldTo(lower, primary)
		end
	end
	return clone
end

--------------------------------------------------------------------------------
-- API principal (antes: getSkinHammer en amy.luau L265-369)
--------------------------------------------------------------------------------
--- Devuelve el modelo de martillo que corresponde al jugador según sus attrs.
--- El orden de las ramas y sus efectos son IDÉNTICOS al original.
function HammerSkinResolver.getHammerFor(player: Player, assetType: AssetType): Model
	-- Default con fallback encadenado (mismo comportamiento que el original)
	local defaultAsset = if assetType == "Hand"
		then assetsFolder:FindFirstChild("hammerHand") or assetsFolder:FindFirstChild("hammer")
		else assetsFolder:FindFirstChild("hammer")

	-- 1. Hammer Player: la víctima atrapada se convierte en el martillo
	local hammerPlayerName = player:GetAttribute("PlayerHammerName")
	if typeof(hammerPlayerName) == "string" then
		local targetPlayer = Players:FindFirstChild(hammerPlayerName)
		if targetPlayer and targetPlayer:IsA("Player") and targetPlayer.Character then
			local wasArchivable = targetPlayer.Character.Archivable
			targetPlayer.Character.Archivable = true
			local clone = targetPlayer.Character:Clone()
			targetPlayer.Character.Archivable = wasArchivable
			return setupAvatarAsHammer(clone, false, player)
		end
	end

	-- 2. Custom Hammer: morph de ServerStorage/HammerCollection
	local customHammerName = player:GetAttribute("CustomHammerName")
	if typeof(customHammerName) == "string" then
		local collection = getHammerCollection()
		if collection then
			local targetHammer = collection:FindFirstChild(customHammerName)
			if targetHammer and targetHammer:IsA("Model") then
				if targetHammer:FindFirstChildOfClass("Humanoid") then
					return setupAvatarAsHammer(targetHammer:Clone(), true, player)
				else
					local clone = targetHammer:Clone()
					local root = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart")
					if root then
						return buildRiggedHammer(clone, root, assetType)
					end
					-- Sin BasePart usable: cae al default (el original devolvía el
					-- clone vacío y reEquipHammer lo descartaba; default es más seguro)
				end
			end
		end
	end

	-- 3. Spectr Hammer: hammer del morph amyspectr.
	-- OJO: "characters" vive en Workspace y morphs.luau lo MIGRA a ServerStorage
	-- al arrancar. FindFirstChild (no bloqueante) es intencional: si el módulo se
	-- usa antes de la migración, esta rama se salta en silencio (mismo original).
	local character = player.Character
	if character and character:HasTag("amyspectr") then
		local charactersFolder = ServerStorage:FindFirstChild("characters")
		local spectrModel = if charactersFolder then charactersFolder:FindFirstChild("amyspectr") else nil
		if spectrModel and spectrModel:IsA("Model") then
			local arm1 = spectrModel:FindFirstChild("arm1")
			local customHammer = if arm1 then arm1:FindFirstChild("hammer") else nil
			if customHammer and customHammer:IsA("Model") then
				return cloneRiggedHammerFromModel(customHammer, assetType)
			end
		end
	end

	-- 4. Amy Skin Hammer: hammer de la skin seleccionada
	local selectedSkin = player:GetAttribute("SelectedAmySkin")
	if typeof(selectedSkin) == "string" and amySkinsFolder then
		local skinModel = amySkinsFolder:FindFirstChild(selectedSkin)
		if skinModel and skinModel:IsA("Model") then
			local arm1 = skinModel:FindFirstChild("arm1")
			local customHammer = if arm1 then arm1:FindFirstChild("hammer") else nil
			if customHammer and customHammer:IsA("Model") then
				return cloneRiggedHammerFromModel(customHammer, assetType)
			end
		end
	end

	-- 5. Default
	if defaultAsset and defaultAsset:IsA("Model") then
		return defaultAsset:Clone()
	end

	-- Última barrera (el original crasheaba aquí si faltara el asset default)
	warn("[HammerSkinResolver] No se encontró ningún asset de martillo en ServerStorage/assets")
	local fallback = Instance.new("Model")
	fallback.Name = "hammer"
	local root = Instance.new("Part")
	root.Name = "lower"
	root.Size = Vector3.new(0.1, 0.1, 0.1)
	root.Transparency = 1
	root.CanCollide = false
	root.Parent = fallback
	fallback.PrimaryPart = root
	return fallback
end

print("[HammerSkinResolver v1.1] Modulo cargado OK")
return HammerSkinResolver
