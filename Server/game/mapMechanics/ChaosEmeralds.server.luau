--!strict
-- Server/game/mapMechanics/ChaosEmeralds.server.luau
-- Sistema de Spawneo, Colección y Transformación (Super Forma)
-- V5: arranque blindado + recolección SERVER-SIDE (Touched) + ring-slots
--     + TURBO en mapas de prueba + diagnóstico completo en el Output.

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

-- [V5] ARRANQUE BLINDADO: si falta alguna pieza del place, avisamos
-- exactamente qué falta y el script queda dormante SIN romper el juego.
local function waitFor(parent, name, timeout)
	if not parent then
		warn("[ChaosEmeralds] ARRANQUE: contenedor nulo buscando '" .. name .. "'")
		return nil
	end
	local found = parent:FindFirstChild(name)
	if found then return found end
	found = parent:WaitForChild(name, timeout)
	if not found then
		warn("[ChaosEmeralds] ARRANQUE: falta '" .. name .. "' dentro de " .. parent:GetFullName())
	end
	return found
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local globalFolder = waitFor(ServerScriptService, "global", 10)
local signalsFolder = globalFolder and waitFor(globalFolder, "signals", 10)
local roundStarted = signalsFolder and waitFor(signalsFolder, "roundStarted", 10)
local roundEnded = signalsFolder and waitFor(signalsFolder, "roundEnded", 10)
local gameFolder = waitFor(ServerScriptService, "game", 10)

if not (globalFolder and signalsFolder and roundStarted and roundEnded and gameFolder) then
	warn("[ChaosEmeralds] ARRANQUE INCOMPLETO — el script queda DORMANTE. El juego sigue funcionando con normalidad.")
	return
end

local function safeRequire(parent, name)
	local child = waitFor(parent, name, 10)
	if not child then return nil end
	local ok, result = pcall(require, child)
	if not ok then
		warn("[ChaosEmeralds] ARRANQUE: error al require('" .. name .. "'): " .. tostring(result))
		return nil
	end
	return result
end

local maps = safeRequire(gameFolder, "maps")
local soundEffects = safeRequire(gameFolder, "soundEffects")
local replication = safeRequire(gameFolder, "replication")
local rounds = safeRequire(gameFolder, "rounds")

-- [NUEVO] Referencia a remotes para el sistema de recolección rápida
local remotes = waitFor(ReplicatedStorage, "remotes", 30)
local actionsRemote = remotes and waitFor(remotes, "actions", 10)

if not (maps and soundEffects and replication and rounds and actionsRemote) then
	warn("[ChaosEmeralds] ARRANQUE INCOMPLETO — el script queda DORMANTE. El juego sigue funcionando con normalidad.")
	return
end

-- ============================================================================
-- CONFIGURACIÓN DE SISTEMA DE ESMERALDAS
-- ============================================================================
local TEST_MODE = false             -- Si es true: Siempre salen y no hay mensajes
local ENABLE_ROOM_MECHANIC = true   -- [V5] ACTIVADO (false = apagado total de emergencia)
local SPAWN_CHANCE = 100            -- [V5][FIX CLAVE] PORCENTAJE de rondas (roll 1-100 <= SPAWN_CHANCE). El valor 1 de la V3/V4 significaba ¡¡1%!! (salian 1 de cada 100 rondas). 100 = siempre.
local TEST_ZONE_TURBO = true        -- [V5] Mapas "test": esmeraldas SIEMPRE, rápidas y todas a la vez
local DEBUG_SPAWNS = true           -- [V5] Prints de diagnóstico en el Output (dejar true mientras pruebas)
local EMERALD_COLLECT_SOUND = "rbxassetid://850177790" 
local EMERALD_PROXIMITY_SOUND = "rbxassetid://106659650063895"

-- ============================================================================
-- MÚSICA LMS PARA SUPER FORMAS
-- ============================================================================
local SUPER_LMS_MUSIC = {
	["amy"] = {
		{ id = "rbxassetid://129769059732788", volume = 1.2, speed = 1 }, 
		{ id = "rbxassetid://81345238673947", volume = 2, speed = 1 }
	},
	["cream"] = {
		{ id = "rbxassetid://79184013191062", volume = 2, speed = 1 }
	},
	["shadow"] = {
		{ id = "rbxassetid://94385000996942", volume = 1.5, speed = 1 } 
	},
	["metalsonic"] = {
		{ id = "rbxassetid://71309663985913", volume = 2, speed = 1 } 
	},
	["eggman"] = {
		{ id = "rbxassetid://111583944298145", volume = 2, speed = 1 } 
	},
	["tails"] = {
		{ id = "rbxassetid://85725669235829", volume = 2, speed = 1 } 
	},
	["sally"] = {
		{ id = "rbxassetid://107736428480238", volume = 2, speed = 1 } 
	},
	["silver"] = {
		{ id = "rbxassetid://78464412165424", volume = 1, speed = 1 } 
	},
	["rouge"] = {
		{ id = "rbxassetid://122756540676651", volume = 1.5, speed = 1 } 
	},
	["blaze"] = {
		{ id = "rbxassetid://124914914179446", volume = 2, speed = 1 } 
	},
	["knuckles"] = {
		{ id = "rbxassetid://85541079446520", volume = 1, speed = 1 } 
	},
	["sonic"] = { 
		{ id = "rbxassetid://107521640597029", volume = 2, speed = 0.5 } 
	},["vanilla"] = { 
		{ id = "rbxassetid://79184013191062", volume = 2, speed = 1 } 
	},
	["fiona"] = { 
		{ id = "rbxassetid://122756540676651", volume = 1.5, speed = 1 } 
	},
	["whisper"] = { 
		{ id = "rbxassetid://124914914179446", volume = 2, speed = 1 } -- Usa música de Blaze (placeholder)
	},
	["tangle"] = { 
		{ id = "rbxassetid://124914914179446", volume = 2, speed = 1 } -- Usa música de Blaze (placeholder)
	}
}

local EMERALD_NAMES = {
	"blue_emerald", "cyan_emerald", "green_emerald", "purple_emerald",
	"red_emerald", "silver_emerald", "yellow_emerald"
}

local ORBIT_RADIUS = 4.5
local ORBIT_SPEED = 2.5
local SPAWN_DELAY = 5

-- ANIMACIÓN
local TRANSFORM_ANIM_ID = "rbxassetid://89611855781597"
local SOUND_TRANSFORM_START = "rbxassetid://78482169223608"
local SOUND_NO_MUSIC = "rbxassetid://116656719670647"

-- ============================================================================
-- CONFIGURACIONES DE PERSONAJES (PART LISTS & COLORS)
-- ============================================================================

-- SUPER SONIC
local SONIC_SUPER_COLOR = Color3.fromRGB(255, 230, 0) -- Dorado Brillante
local SONIC_EYE_COLOR = Color3.fromRGB(255, 0, 0) -- Rojo Neón

local SONIC_FUR_PART_NAMES = {
	"head", "ears", "spines", "spine1", "spine2", "hair1", "hair2",
	"torso", "back",
	"arm1", "arm2", "upperArm", "lowerArm", 
	"leg1", "leg2", "upperLeg", "lowerLeg" 
}

-- SUPER SHADOW
local SHADOW_SUPER_COLOR = Color3.fromRGB(255, 255, 0) -- Amarillo
local SHADOW_FUR_PART_NAMES = {
	"head", "hair1", "hair2", "hair3", "ear1", "ear2", "ears", "spines",
	"spine1", "spine2", "spine3", "spine4", "spine5", "spine6", 
	"headDeco1", "headDeco2", "headDeco3", 
	"upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
	"upperLeg", "middleLeg", "lowerLeg", "upperLeg2", "middleLeg2", "lowerLeg2", 
	"torso", "tail", "back"
}

-- SUPER ROUGE
local ROUGE_BODY_COLOR_1 = Color3.fromRGB(110, 0, 155)
local ROUGE_BODY_COLOR_2 = Color3.fromRGB(160, 90, 210)
local ROUGE_HEART_COLOR_1 = Color3.fromRGB(255, 0, 128)
local ROUGE_HEART_COLOR_2 = Color3.fromRGB(255, 150, 200)
local ROUGE_FUR_PART_NAMES = {
	"head", "hair1", "hair2", "hair3", "hair4", "ears", "ear1", "ear2",
	"upperArm", "upperArm2", "upperLeg", "tail", "wing1", "wing2",
	"heart", "heartBorder" 
}

-- SUPER TAILS
local TAILS_SUPER_COLOR = Color3.fromRGB(255, 230, 80)
local TAILS_FUR_PART_NAMES = {
	"head", "hair1", "hair2", "hair3", "ears", "ear1", "ear2", "torso", 
	"upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
	"upperLeg", "middleLeg", "upperLeg2", "middleLeg2", "lowerTail", "lowerTail2"
}

-- SUPER CREAM
local CREAM_SUPER_COLOR = Color3.fromRGB(255, 230, 100)
local CREAM_FUR_PART_NAMES = {
	"head", "ears", "ear1", "ear2", "torso", "torsoFur", 
	"upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
	"upperLeg", "middleLeg", "upperLeg2", "middleLeg2", "tail"
}

-- SUPER BLAZE
local BLAZE_SUPER_COLOR = Color3.fromRGB(255, 100, 130)
local BLAZE_COAT_COLOR = Color3.fromRGB(255, 0, 0)
local BLAZE_TRIM_COLOR = Color3.fromRGB(255, 255, 0)
local BLAZE_FUR_PART_NAMES = {
	"head", "ears", "ear1", "ear2", "hair1", "hair2", "hair3", "torso", "torsoFur",
	"upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
	"upperLeg", "middleLeg", "upperLeg2", "middleLeg2", "tail", "upperTail"
}

-- SUPER KNUCKLES
local KNUCKLES_SUPER_COLOR = Color3.fromRGB(255, 105, 180)
local KNUCKLES_FUR_PART_NAMES = {
	"head", "hair1", "hair2", "hair3", "hair4", "hair5", "hair6", "hair7", "hair8", "hair9",
	"ears", "ear1", "ear2", "torso", "torsoFur", 
	"upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
	"upperLeg", "middleLeg", "upperLeg2", "middleLeg2", "tail"
}

-- SUPER SILVER
local SILVER_SUPER_COLOR = Color3.fromRGB(255, 240, 120)
local SILVER_FUR_PART_NAMES = {
	"head", "hair1", "hair2", "hair3", "spine1", "spine2", "ears", "ear1", "ear2",
	"torso", "upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
	"upperLeg", "middleLeg", "upperLeg2", "middleLeg2", "tail"
}

-- SUPER METAL SONIC
local METALSONIC_SUPER_COLOR = Color3.fromRGB(255, 230, 0)
local METALSONIC_FUR_PART_NAMES = {
	"head", "hair1", "hair2", "hair3", "spine1", "spines2", "torso", 
	"upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
	"upperLeg", "middleLeg", "lowerLeg", "upperLeg2", "middleLeg2", "lowerLeg2"
}

-- ESTADO
local unspawnedEmeralds = {}
local activeSpawns = {}
local spawnerThread = nil
local orbitThread = nil
local currentSpawnedEmerald = nil 
local globalEmeraldsCollected = 0 
-- ============================================================================
-- [V5] ESTADO RING-SLOTS + HELPERS DE RECOLECCIÓN SERVER-SIDE
-- ============================================================================
local occupiedSlots = {}       -- slot -> true mientras aloja una esmeralda
local emeraldSlotOf = {}       -- esmeralda (modelo) -> slot que ocupa
local slotKindOf = {}          -- slot -> "secured" | "randomized" | "emeraldSpawns"
local activeWorldEmeralds = {} -- [FIX E1] registro de esmeraldas reales spawneadas
local recentSlots = {}         -- anti-repetición de slots
local isTestZoneMap = false    -- [TURBO] ¿el mapa actual es una zona de pruebas?
local warnedAllOccupied = false
local proximityThread = nil    -- [V5] bucle de recolección por cercanía (respaldo)

local SLOT_MEMORY_SIZE = 3     -- no repetir los últimos N slots usados
local RING_RESPAWN_DELAY = 10  -- segundos hasta devolver el anillo a su slot
local PROXIMITY_DISTANCE = 6   -- [V5] respaldo: recoger al acercarse a esta distancia

local tryCollect              -- forward: se define tras collectEmerald (uso circular)
local spawnThrownEmeralds     -- forward: se define tras spawnEmerald (uso circular)

-- Colores del placeholder de Test Zone (SOLO si falta el asset real)
local EMERALD_PLACEHOLDER_COLORS = {
	blue_emerald = Color3.fromRGB(60, 120, 255),
	cyan_emerald = Color3.fromRGB(0, 255, 255),
	green_emerald = Color3.fromRGB(60, 255, 90),
	purple_emerald = Color3.fromRGB(170, 80, 255),
	red_emerald = Color3.fromRGB(255, 60, 60),
	silver_emerald = Color3.fromRGB(220, 220, 230),
	yellow_emerald = Color3.fromRGB(255, 230, 60),
}

-- [V5] Placeholder de neón (SOLO Test Zone): si ves estos ladrillos es que
-- falta el asset real con ese nombre exacto en ServerStorage.
local function makePlaceholderEmerald(name)
	local model = Instance.new("Model")
	model.Name = name
	local part = Instance.new("Part")
	part.Name = "PlaceholderEmerald"
	part.Size = Vector3.new(2, 2, 3)
	part.Color = EMERALD_PLACEHOLDER_COLORS[name] or Color3.fromRGB(0, 255, 140)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = true
	part.CanQuery = false
	part.Parent = model
	model.PrimaryPart = part
	local light = Instance.new("PointLight")
	light.Color = part.Color
	light.Range = 14
	light.Brightness = 2
	light.Parent = part
	return model
end

local function isTestZoneName(name)
	return string.lower(tostring(name)):find("test", 1, true) ~= nil
end

-- [V5] Endurece la física de una esmeralda del mundo:
-- · CanQuery=false en TODAS las partes -> jamás interfiere con raycasts/queries
--   de otros sistemas (fix histórico de la "hitbox de red")
-- · CanTouch solo en primario + PulsingAura -> el Touched server-side funciona
-- · ancla el primario (spawn) o lo suelta con colisión (lanzadas)
local function hardenWorldEmerald(emerald, anchored, collide)
	local primary = emerald.PrimaryPart or emerald:FindFirstChildWhichIsA("BasePart")
	for _, desc in ipairs(emerald:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.CanQuery = false
			desc.CanCollide = collide and (desc == primary) or false
			-- [V5] TODAS las partes tocables: cualquier contacto del cuerpo dispara la
			-- recoleccion (si solo tocaba una parte decorativa, antes no pasaba nada)
			desc.CanTouch = true
			if desc == primary then
				desc.Anchored = anchored or false
			elseif not anchored then
				desc.Anchored = false
			end
			if primary and desc ~= primary then
				local w = Instance.new("WeldConstraint")
				w.Name = "EmeraldBodyWeld"
				w.Part0 = primary
				w.Part1 = desc
				w.Parent = desc
			end
		end
	end
	return primary
end

-- [V5] Resuelve el jugador desde la parte que tocó la esmeralda (sube por
-- padres hasta el Character — necesario por los morphs anidados)
local function getPlayerFromInstance(inst)
	local node = inst
	while node and node ~= workspace do
		local plr = Players:GetPlayerFromCharacter(node)
		if plr then return plr end
		node = node.Parent
	end
	return nil
end

-- [V5] Arma el Touched SERVER-SIDE (recolección principal, ya sin cliente)
local function armEmeraldTouch(emerald)
	local primary = emerald.PrimaryPart or emerald:FindFirstChildWhichIsA("BasePart")
	if not primary then return end

	local function onTouch(hit)
		local ok, err = pcall(function()
			if not emerald or not emerald.Parent then return end
			if emerald:GetAttribute("Collected") then return end
			local player = getPlayerFromInstance(hit)
			if not player then return end
			local char = player.Character
			if not char or not char:FindFirstChild("HumanoidRootPart") then return end
			tryCollect(player, char, emerald)
		end)
		if not ok then
			warn("[ChaosEmeralds] ERROR en Touched de esmeralda (ignorado): " .. tostring(err))
		end
	end

	-- [V5] Armamos el Touched en TODAS las partes del modelo (no solo el
	-- primario): toques cualquiera de la esmeralda cuentan como contacto.
	local armed = 0
	for _, part in ipairs(emerald:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Touched:Connect(onTouch)
			armed += 1
		end
	end
	if armed == 0 and primary then
		primary.Touched:Connect(onTouch)
	end
end

-- [V5] Libera el slot del anillo y programa la devolución del anillo
local function releaseSlot(slot)
	if not slot then return end
	occupiedSlots[slot] = nil
	CollectionService:RemoveTag(slot, "EmeraldSlotOccupied")

	task.delay(RING_RESPAWN_DELAY, function()
		local ok, err = pcall(function()
			if not rounds.inProgress() then return end
			if not slot.Parent or occupiedSlots[slot] then return end
			if slot:FindFirstChild("red ring") then return end
			local assets = ServerStorage:FindFirstChild("assets")
			local ringAsset = assets and assets:FindFirstChild("red ring")
			if not ringAsset then
				warn("[ChaosEmeralds] No pude devolver el anillo: falta ServerStorage.assets['red ring']")
				return
			end
			local ring = ringAsset:Clone()
			ring.Parent = slot
			local offsetY = (slotKindOf[slot] == "randomized") and 5 or 1
			ring:PivotTo(CFrame.new(slot.Position + Vector3.new(0, offsetY, 0)))
		end)
		if not ok then
			warn("[ChaosEmeralds] ERROR devolviendo el anillo (ignorado): " .. tostring(err))
		end
	end)
end

-- [V5] Resetea todo el estado de slots (inicio/fin de ronda)
local function resetSlotState()
	for slot in pairs(occupiedSlots) do
		CollectionService:RemoveTag(slot, "EmeraldSlotOccupied")
	end
	occupiedSlots = {}
	emeraldSlotOf = {}
	slotKindOf = {}
	recentSlots = {}
	warnedAllOccupied = false
end

-- [V5] El que toma la 7ª y NO puede transformarse: las esmeraldas vuelven
-- al mundo para los demás (antes se quedaban orbitando para siempre).
local function scatterAllOrbitEmeralds(character)
	local pos = character.PrimaryPart and character.PrimaryPart.Position or character:GetPivot().Position

	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		if c then
			for _, child in ipairs(c:GetChildren()) do
				if table.find(EMERALD_NAMES, child.Name) then
					child:Destroy()
				end
			end
			local oc = c:FindFirstChild("OrbitCenter")
			if oc then oc:Destroy() end
		end
	end

	if not _G.globalEmeraldsCollected then _G.globalEmeraldsCollected = 0 end
	_G.globalEmeraldsCollected = 0

	if spawnThrownEmeralds then
		spawnThrownEmeralds(pos)
	end
	if DEBUG_SPAWNS then
		print("[ChaosEmeralds] El 7º colector no era elegible → esmeraldas dispersadas de nuevo")
	end
end

local function getEmeraldAsset(name)
	local assets = ServerStorage:FindFirstChild("assets")
	if assets and assets:FindFirstChild(name) then return assets[name] end
	return ServerStorage:FindFirstChild(name)
end

local function arrangeEmeralds(character)
	local orbitCenter = character:FindFirstChild("OrbitCenter")
	if not orbitCenter then return end
	
	local emeralds = {}
	for _, child in ipairs(character:GetChildren()) do
		if table.find(EMERALD_NAMES, child.Name) then
			table.insert(emeralds, child)
		end
	end
	
	local count = #emeralds
	if count == 0 then return end
	
	for i, emerald in ipairs(emeralds) do
		local primary = emerald.PrimaryPart or emerald:FindFirstChildWhichIsA("BasePart")
		if primary then
			local weld = primary:FindFirstChild("OrbitWeld")
			if weld then
				local angle = (i / count) * math.pi * 2
				local x = math.cos(angle) * ORBIT_RADIUS
				local z = math.sin(angle) * ORBIT_RADIUS
				weld.C0 = CFrame.new(x, 0, z) * CFrame.Angles(0, -angle, 0)
			end
		end
	end
end

-- ============================================================================
-- FUNCIONES DE TRANSFORMACIÓN VISUAL
-- ============================================================================

local function processColorChange(part: BasePart, targetColor: Color3, targetMaterial: Enum.Material?)
	local mat = targetMaterial or Enum.Material.Neon
	if not part:GetAttribute("OriginalColor") then
		part:SetAttribute("OriginalColor", part.Color)
	end
	if not part:GetAttribute("OriginalMaterial") then
		part:SetAttribute("OriginalMaterial", part.Material.Name)
	end
	part.Color = targetColor
	part.Material = mat
end

local function applySuperSonicVisuals(character: Model)
	character:SetAttribute("IsSuperForm", true)
	if not character:HasTag("Super") then character:AddTag("Super") end
	local rootPart = character:FindFirstChild("HumanoidRootPart")

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
			if table.find(SONIC_FUR_PART_NAMES, descendant.Name) then
				processColorChange(descendant, SONIC_SUPER_COLOR, Enum.Material.SmoothPlastic)
			elseif string.find(descendant.Name, "iris") or descendant.Name == "pupil" or descendant.Name == "eyes" then
				processColorChange(descendant, SONIC_EYE_COLOR, Enum.Material.Neon)
			end
		end
	end

	if rootPart then
		local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
		highlight.Name = "SuperGlow"
		highlight.FillColor = SONIC_SUPER_COLOR
		highlight.OutlineColor = Color3.new(1, 1, 1)
		highlight.FillTransparency = 0.5
		highlight.OutlineTransparency = 0
		highlight.Parent = character

		local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
		emitter.Name = "SuperSparkles"
		emitter.Texture = "rbxassetid://243666070"
		emitter.Color = ColorSequence.new(SONIC_SUPER_COLOR)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.5), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		emitter.Lifetime = NumberRange.new(1, 1.5)
		emitter.Rate = 25
		emitter.Speed = NumberRange.new(5, 8)
		emitter.SpreadAngle = Vector2.new(360, 0)
		emitter.Acceleration = Vector3.new(0, 10, 0)
		emitter.LightEmission = 0.8
		emitter.Parent = rootPart

		local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
		light.Name = "SuperLight"
		light.Color = SONIC_SUPER_COLOR
		light.Range = 15
		light.Brightness = 2
		light.Parent = rootPart
	end
end

local function applySuperShadowVisuals(character: Model)
	character:SetAttribute("IsSuperForm", true)
	if not character:HasTag("Super") then character:AddTag("Super") end
	local rootPart = character:FindFirstChild("HumanoidRootPart")

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
			if table.find(SHADOW_FUR_PART_NAMES, descendant.Name) then
				processColorChange(descendant, SHADOW_SUPER_COLOR, Enum.Material.SmoothPlastic)
			end
		end
	end

	if rootPart then
		local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
		highlight.Name = "SuperGlow"
		highlight.FillColor = SHADOW_SUPER_COLOR
		highlight.OutlineColor = Color3.new(1, 1, 1)
		highlight.FillTransparency = 0.5
		highlight.OutlineTransparency = 0
		highlight.Parent = character

		local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
		emitter.Name = "SuperSparkles"
		emitter.Texture = "rbxassetid://243666070"
		emitter.Color = ColorSequence.new(SHADOW_SUPER_COLOR)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.5), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		emitter.Lifetime = NumberRange.new(1, 1.5)
		emitter.Rate = 25
		emitter.Speed = NumberRange.new(5, 8)
		emitter.SpreadAngle = Vector2.new(360, 0)
		emitter.Acceleration = Vector3.new(0, 10, 0)
		emitter.LightEmission = 0.8
		emitter.Parent = rootPart

		local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
		light.Name = "SuperLight"
		light.Color = SHADOW_SUPER_COLOR
		light.Range = 15
		light.Brightness = 2
		light.Parent = rootPart
	end
end

local function applySuperRougeVisuals(character: Model)
	character:SetAttribute("IsSuperForm", true)
	if not character:HasTag("Super") then character:AddTag("Super") end
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	
	local pulseTweenInfo = TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local heartTweenInfo = TweenInfo.new(1.2, Enum.EasingStyle.Circular, Enum.EasingDirection.Out, -1, true)

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
			if table.find(ROUGE_FUR_PART_NAMES, descendant.Name) then
				if not descendant:GetAttribute("OriginalColor") then
					descendant:SetAttribute("OriginalColor", descendant.Color)
					descendant:SetAttribute("OriginalMaterial", descendant.Material.Name)
				end
				
				descendant.Material = Enum.Material.Neon
				
				if descendant.Name == "heart" or descendant.Name == "heartBorder" then
					descendant.Color = ROUGE_HEART_COLOR_1
					TweenService:Create(descendant, heartTweenInfo, {Color = ROUGE_HEART_COLOR_2}):Play()
				else
					descendant.Color = ROUGE_BODY_COLOR_1
					TweenService:Create(descendant, pulseTweenInfo, {Color = ROUGE_BODY_COLOR_2}):Play()
				end
			end
		end
	end

	if rootPart then
		local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
		emitter.Name = "SuperSparkles"
		emitter.Texture = "rbxassetid://7336968051"
		emitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), 
			ColorSequenceKeypoint.new(0.5, ROUGE_BODY_COLOR_1), 
			ColorSequenceKeypoint.new(1, ROUGE_HEART_COLOR_1)
		})
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 2.5), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		emitter.Lifetime = NumberRange.new(1.5, 3)
		emitter.Rate = 35
		emitter.Speed = NumberRange.new(4, 9)
		emitter.SpreadAngle = Vector2.new(360, 360)
		emitter.Acceleration = Vector3.new(0, 6, 0)
		emitter.LightEmission = 1
		emitter.Parent = rootPart

		local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
		light.Name = "SuperLight"
		light.Color = ROUGE_BODY_COLOR_1
		light.Range = 18
		light.Brightness = 3
		light.Parent = rootPart
		
		TweenService:Create(light, pulseTweenInfo, {Color = ROUGE_BODY_COLOR_2}):Play()
	end
end

local function applySuperTailsVisuals(character: Model)
	character:SetAttribute("IsSuperForm", true)
	if not character:HasTag("Super") then character:AddTag("Super") end
	local rootPart = character:FindFirstChild("HumanoidRootPart")

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
			if table.find(TAILS_FUR_PART_NAMES, descendant.Name) then
				if not descendant:GetAttribute("OriginalColor") then
					descendant:SetAttribute("OriginalColor", descendant.Color)
					descendant:SetAttribute("OriginalMaterial", descendant.Material.Name)
					descendant:SetAttribute("OriginalReflectance", descendant.Reflectance)
				end
				
				descendant.Material = Enum.Material.SmoothPlastic
				descendant.Color = TAILS_SUPER_COLOR
				descendant.Reflectance = 0.4
			end
		end
	end

	if rootPart then
		local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
		highlight.Name = "SuperGlow"
		highlight.FillColor = TAILS_SUPER_COLOR
		highlight.OutlineColor = Color3.new(1, 1, 1)
		highlight.FillTransparency = 1 
		highlight.OutlineTransparency = 0
		highlight.Parent = character

		local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
		emitter.Name = "SuperSparkles"
		emitter.Texture = "rbxassetid://243666070" 
		emitter.Color = ColorSequence.new(TAILS_SUPER_COLOR)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.2), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		emitter.Lifetime = NumberRange.new(1, 1.5)
		emitter.Rate = 30
		emitter.Speed = NumberRange.new(5, 8)
		emitter.SpreadAngle = Vector2.new(360, 0)
		emitter.Acceleration = Vector3.new(0, 10, 0)
		emitter.LightEmission = 0.8
		emitter.Parent = rootPart

		local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
		light.Name = "SuperLight"
		light.Color = TAILS_SUPER_COLOR
		light.Range = 16
		light.Brightness = 2
		light.Parent = rootPart
	end
end

local function applySuperCreamVisuals(character: Model)
	character:SetAttribute("IsSuperForm", true)
	if not character:HasTag("Super") then character:AddTag("Super") end
	local rootPart = character:FindFirstChild("HumanoidRootPart")

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
			if table.find(CREAM_FUR_PART_NAMES, descendant.Name) then
				processColorChange(descendant, CREAM_SUPER_COLOR, Enum.Material.SmoothPlastic)
			end
		end
	end

	if rootPart then
		local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
		highlight.Name = "SuperGlow"
		highlight.FillColor = CREAM_SUPER_COLOR
		highlight.OutlineColor = Color3.new(1, 1, 1)
		highlight.FillTransparency = 0.5 
		highlight.OutlineTransparency = 0
		highlight.Parent = character

		local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
		emitter.Name = "SuperSparkles"
		emitter.Texture = "rbxassetid://243666070" 
		emitter.Color = ColorSequence.new(CREAM_SUPER_COLOR)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.2), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		emitter.Lifetime = NumberRange.new(1, 1.5)
		emitter.Rate = 30
		emitter.Speed = NumberRange.new(5, 8)
		emitter.SpreadAngle = Vector2.new(360, 0)
		emitter.Acceleration = Vector3.new(0, 10, 0)
		emitter.LightEmission = 0.8
		emitter.Parent = rootPart

		local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
		light.Name = "SuperLight"
		light.Color = CREAM_SUPER_COLOR
		light.Range = 16
		light.Brightness = 2
		light.Parent = rootPart
	end
end

local function applySuperBlazeVisuals(character: Model)
	character:SetAttribute("IsSuperForm", true)
	if not character:HasTag("Super") then character:AddTag("Super") end
	local rootPart = character:FindFirstChild("HumanoidRootPart")

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
			if table.find(BLAZE_FUR_PART_NAMES, descendant.Name) then
				processColorChange(descendant, BLAZE_SUPER_COLOR, Enum.Material.SmoothPlastic)
			elseif descendant.Name == "coat" then
				processColorChange(descendant, BLAZE_COAT_COLOR, Enum.Material.SmoothPlastic)
			elseif descendant.Name == "lowerCoat" or descendant.Name == "coatNeck" then
				processColorChange(descendant, BLAZE_TRIM_COLOR, Enum.Material.SmoothPlastic)
			end
		end
	end

	if rootPart then
		local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
		highlight.Name = "SuperGlow"
		highlight.FillColor = BLAZE_SUPER_COLOR
		highlight.OutlineColor = Color3.fromRGB(255, 50, 50) 
		highlight.FillTransparency = 0.5 
		highlight.OutlineTransparency = 0
		highlight.Parent = character

		local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
		emitter.Name = "SuperSparkles"
		emitter.Texture = "rbxassetid://243666070" 
		emitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), 
			ColorSequenceKeypoint.new(0.5, BLAZE_SUPER_COLOR), 
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
		})
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.5), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		emitter.Lifetime = NumberRange.new(1, 1.5)
		emitter.Rate = 35
		emitter.Speed = NumberRange.new(6, 10)
		emitter.SpreadAngle = Vector2.new(360, 0)
		emitter.Acceleration = Vector3.new(0, 15, 0) 
		emitter.LightEmission = 0.9
		emitter.Parent = rootPart

		local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
		light.Name = "SuperLight"
		light.Color = BLAZE_SUPER_COLOR
		light.Range = 18
		light.Brightness = 3
		light.Parent = rootPart
	end
end

local function applySuperKnucklesVisuals(character: Model)
	character:SetAttribute("IsSuperForm", true)
	if not character:HasTag("Super") then character:AddTag("Super") end
	local rootPart = character:FindFirstChild("HumanoidRootPart")

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
			if table.find(KNUCKLES_FUR_PART_NAMES, descendant.Name) then
				processColorChange(descendant, KNUCKLES_SUPER_COLOR, Enum.Material.SmoothPlastic)
			end
		end
	end

	if rootPart then
		local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
		highlight.Name = "SuperGlow"
		highlight.FillColor = KNUCKLES_SUPER_COLOR
		highlight.OutlineColor = Color3.new(1, 1, 1) 
		highlight.FillTransparency = 0.5 
		highlight.OutlineTransparency = 0
		highlight.Parent = character

		local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
		emitter.Name = "SuperSparkles"
		emitter.Texture = "rbxassetid://243666070" 
		emitter.Color = ColorSequence.new(KNUCKLES_SUPER_COLOR)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.5), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		emitter.Lifetime = NumberRange.new(1, 1.5)
		emitter.Rate = 30
		emitter.Speed = NumberRange.new(5, 8)
		emitter.SpreadAngle = Vector2.new(360, 0)
		emitter.Acceleration = Vector3.new(0, 10, 0) 
		emitter.LightEmission = 0.8
		emitter.Parent = rootPart

		local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
		light.Name = "SuperLight"
		light.Color = KNUCKLES_SUPER_COLOR
		light.Range = 16
		light.Brightness = 2
		light.Parent = rootPart
	end
end

local function applySuperSilverVisuals(character: Model)
	character:SetAttribute("IsSuperForm", true)
	if not character:HasTag("Super") then character:AddTag("Super") end
	local rootPart = character:FindFirstChild("HumanoidRootPart")

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
			if table.find(SILVER_FUR_PART_NAMES, descendant.Name) then
				processColorChange(descendant, SILVER_SUPER_COLOR, Enum.Material.SmoothPlastic)
			end
		end
	end

	if rootPart then
		local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
		highlight.Name = "SuperGlow"
		highlight.FillColor = SILVER_SUPER_COLOR
		highlight.OutlineColor = Color3.new(1, 1, 1) 
		highlight.FillTransparency = 0.5 
		highlight.OutlineTransparency = 0
		highlight.Parent = character

		local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
		emitter.Name = "SuperSparkles"
		emitter.Texture = "rbxassetid://243666070" 
		emitter.Color = ColorSequence.new(SILVER_SUPER_COLOR)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.5), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		emitter.Lifetime = NumberRange.new(1, 1.5)
		emitter.Rate = 30
		emitter.Speed = NumberRange.new(5, 8)
		emitter.SpreadAngle = Vector2.new(360, 0)
		emitter.Acceleration = Vector3.new(0, 10, 0) 
		emitter.LightEmission = 0.8
		emitter.Parent = rootPart

		local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
		light.Name = "SuperLight"
		light.Color = SILVER_SUPER_COLOR
		light.Range = 16
		light.Brightness = 2
		light.Parent = rootPart
	end
end

local function applySuperMetalSonicVisuals(character: Model)
	character:SetAttribute("IsSuperForm", true)
	if not character:HasTag("Super") then character:AddTag("Super") end
	local rootPart = character:FindFirstChild("HumanoidRootPart")

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
			if table.find(METALSONIC_FUR_PART_NAMES, descendant.Name) then
				processColorChange(descendant, METALSONIC_SUPER_COLOR, Enum.Material.SmoothPlastic)
			end
		end
	end

	if rootPart then
		local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
		highlight.Name = "SuperGlow"
		highlight.FillColor = METALSONIC_SUPER_COLOR
		highlight.OutlineColor = Color3.fromRGB(255, 255, 255) 
		highlight.FillTransparency = 0.4 
		highlight.OutlineTransparency = 0
		highlight.Parent = character

		local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
		emitter.Name = "SuperSparkles"
		emitter.Texture = "rbxassetid://243666070" 
		emitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), 
			ColorSequenceKeypoint.new(0.5, METALSONIC_SUPER_COLOR), 
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 0))
		})
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 2.0), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		emitter.Lifetime = NumberRange.new(0.8, 1.5)
		emitter.Rate = 40
		emitter.Speed = NumberRange.new(8, 12)
		emitter.SpreadAngle = Vector2.new(360, 360)
		emitter.Acceleration = Vector3.new(0, 5, 0) 
		emitter.LightEmission = 1
		emitter.Parent = rootPart

		local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
		light.Name = "SuperLight"
		light.Color = METALSONIC_SUPER_COLOR
		light.Range = 20
		light.Brightness = 3
		light.Parent = rootPart
	end
end

-- ============================================================================

local function triggerSuperForm(player: Player, character: Model, emeralds: {Instance})
	if _G.LogGameEvent then
		_G.LogGameEvent("SuperForm", player, "Activada con las 7 esmeraldas")
	end

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not rootPart or not humanoid or not animator then return end

	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0

	local orbitCenter = character:FindFirstChild("OrbitCenter")
	if orbitCenter then
		local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		for _, emerald in ipairs(emeralds) do
			local primary = emerald.PrimaryPart or emerald:FindFirstChildWhichIsA("BasePart")
			if primary then
				local weld = primary:FindFirstChild("OrbitWeld")
				if weld then
					TweenService:Create(weld, tweenInfo, {C0 = CFrame.new(0,0,0)}):Play()
				end
			end
			for _, p in ipairs(emerald:GetDescendants()) do
				if p:IsA("BasePart") or p:IsA("Decal") then
					TweenService:Create(p, tweenInfo, {Transparency = 1}):Play()
				end
			end
		end
	end

	local startSfx = Instance.new("Sound")
	startSfx.Name = "TransformStart"
	startSfx.SoundId = SOUND_TRANSFORM_START
	startSfx.Volume = 2
	startSfx.Parent = rootPart
	startSfx:Play()
	Debris:AddItem(startSfx, 5)

	local anim = Instance.new("Animation")
	anim.AnimationId = TRANSFORM_ANIM_ID
	local track = animator:LoadAnimation(anim)
	track.Priority = Enum.AnimationPriority.Action4
	track:Play()

	local transformed = false

	track:GetMarkerReachedSignal("No music"):Connect(function()
		local mainSounds = game:GetService("SoundService"):FindFirstChild("mainSounds")
		if mainSounds then
			for _, s in ipairs(mainSounds:GetChildren()) do
				if s:IsA("Sound") then s.Volume = 0 end
			end
		end
		local silenceSfx = Instance.new("Sound")
		silenceSfx.Name = "SilenceSfx"
		silenceSfx.SoundId = SOUND_NO_MUSIC
		silenceSfx.Volume = 2.5
		silenceSfx.Parent = rootPart
		silenceSfx:Play()
		Debris:AddItem(silenceSfx, 6)
	end)

	track:GetMarkerReachedSignal("Super"):Connect(function()
		if not transformed then
			transformed = true
			
			local charType = "amy"
			
			if CollectionService:HasTag(character, "shadow") then charType = "shadow" applySuperShadowVisuals(character)
			elseif CollectionService:HasTag(character, "rouge") then charType = "rouge" applySuperRougeVisuals(character)
			elseif CollectionService:HasTag(character, "fiona") then charType = "fiona"
			elseif CollectionService:HasTag(character, "tails") then charType = "tails" applySuperTailsVisuals(character)
			elseif CollectionService:HasTag(character, "cream") then charType = "cream" applySuperCreamVisuals(character)
			elseif CollectionService:HasTag(character, "blaze") then charType = "blaze" applySuperBlazeVisuals(character)
			elseif CollectionService:HasTag(character, "knuckles") then charType = "knuckles" applySuperKnucklesVisuals(character)
			elseif CollectionService:HasTag(character, "whisper") then charType = "silver" applySuperSilverVisuals(character) -- Whisper usa super visuals de Silver
			elseif CollectionService:HasTag(character, "tangle") then charType = "silver" applySuperSilverVisuals(character) -- Tangle usa super visuals de Silver
			elseif CollectionService:HasTag(character, "silver") then charType = "silver" applySuperSilverVisuals(character)
			elseif CollectionService:HasTag(character, "metalsonic") then charType = "metalsonic" applySuperMetalSonicVisuals(character)
			elseif CollectionService:HasTag(character, "sally") or CollectionService:HasTag(character, "sallytrue") or CollectionService:HasTag(character, "sallyspect") then charType = "sally"
			elseif CollectionService:HasTag(character, "eggman") then charType = "eggman"
			elseif CollectionService:HasTag(character, "sonic") then charType = "sonic" applySuperSonicVisuals(character)
			end

			local AmyMusicManager = require(ServerScriptService.modules:FindFirstChild("AmyMusicManager"))
			if AmyMusicManager then
				AmyMusicManager.triggerSuperMode(player, character)
				
				local mainSounds = game:GetService("SoundService"):FindFirstChild("mainSounds")
				local soundService = game:GetService("SoundService")
				local superTheme = (mainSounds and mainSounds:FindFirstChild("Super_Amy_Theme")) or soundService:FindFirstChild("Super_Amy_Theme")
				
				if superTheme then
					local choices = SUPER_LMS_MUSIC[charType] or SUPER_LMS_MUSIC["amy"]
					local selectedMusic = choices[math.random(1, #choices)]
					
					superTheme:Stop()
					superTheme.SoundId = selectedMusic.id
					superTheme.Volume = selectedMusic.volume
					superTheme.PlaybackSpeed = selectedMusic.speed or 1
					superTheme:Play()
				end
			end
		end
	end)

	track.Stopped:Connect(function()
		if not transformed then
			transformed = true
			local charType = "amy"
			
			if CollectionService:HasTag(character, "shadow") then charType = "shadow" applySuperShadowVisuals(character)
			elseif CollectionService:HasTag(character, "rouge") then charType = "rouge" applySuperRougeVisuals(character)
			elseif CollectionService:HasTag(character, "fiona") then charType = "fiona"
			elseif CollectionService:HasTag(character, "tails") then charType = "tails" applySuperTailsVisuals(character)
			elseif CollectionService:HasTag(character, "cream") then charType = "cream" applySuperCreamVisuals(character)
			elseif CollectionService:HasTag(character, "blaze") then charType = "blaze" applySuperBlazeVisuals(character)
			elseif CollectionService:HasTag(character, "knuckles") then charType = "knuckles" applySuperKnucklesVisuals(character)
			elseif CollectionService:HasTag(character, "whisper") then charType = "silver" applySuperSilverVisuals(character) -- Whisper usa super visuals de Silver
			elseif CollectionService:HasTag(character, "tangle") then charType = "silver" applySuperSilverVisuals(character) -- Tangle usa super visuals de Silver
			elseif CollectionService:HasTag(character, "silver") then charType = "silver" applySuperSilverVisuals(character)
			elseif CollectionService:HasTag(character, "metalsonic") then charType = "metalsonic" applySuperMetalSonicVisuals(character)
			elseif CollectionService:HasTag(character, "sally") or CollectionService:HasTag(character, "sallytrue") or CollectionService:HasTag(character, "sallyspect") then charType = "sally"
			elseif CollectionService:HasTag(character, "eggman") then charType = "eggman"
			elseif CollectionService:HasTag(character, "sonic") then charType = "sonic" applySuperSonicVisuals(character) 
			end
			
			local AmyMusicManager = require(ServerScriptService.modules:FindFirstChild("AmyMusicManager"))
			if AmyMusicManager then 
				AmyMusicManager.triggerSuperMode(player, character) 
				
				local mainSounds = game:GetService("SoundService"):FindFirstChild("mainSounds")
				local soundService = game:GetService("SoundService")
				local superTheme = (mainSounds and mainSounds:FindFirstChild("Super_Amy_Theme")) or soundService:FindFirstChild("Super_Amy_Theme")
				
				if superTheme then
					local choices = SUPER_LMS_MUSIC[charType] or SUPER_LMS_MUSIC["amy"]
					local selectedMusic = choices[math.random(1, #choices)]
					
					superTheme:Stop()
					superTheme.SoundId = selectedMusic.id
					superTheme.Volume = selectedMusic.volume
					superTheme.PlaybackSpeed = selectedMusic.speed or 1
					superTheme:Play()
				end
			end
		end
		
		if anim then anim:Destroy() end

		humanoid.WalkSpeed = 36
		humanoid.JumpPower = 75
		
		task.spawn(function()
			while character and character.Parent and humanoid and humanoid.Health > 0 and not character:HasTag("dead") do
				task.wait(0.5)
			end
			
			if character and character:HasTag("Super") then
				character:RemoveTag("Super")
				character:SetAttribute("IsSuperForm", nil)
				
				local glow = character:FindFirstChild("SuperGlow")
				if glow then glow:Destroy() end
				if rootPart then
					local sparkles = rootPart:FindFirstChild("SuperSparkles")
					local light = rootPart:FindFirstChild("SuperLight")
					if sparkles then sparkles:Destroy() end
					if light then light:Destroy() end
				end
				
				local AmyMusicManager = require(ServerScriptService.modules:FindFirstChild("AmyMusicManager"))
				if AmyMusicManager then
					AmyMusicManager.deactivateSuperMode()
				end
				
				if not _G.globalEmeraldsCollected then _G.globalEmeraldsCollected = 0 end
				_G.globalEmeraldsCollected = 0
				
				-- [V5][FIX E9] El código antiguo re-parentaba los clones de órbita al
				-- workspace... pero más abajo ya se destruyen: NUNCA quedaba nada.
				-- Ahora lanzamos 7 esmeraldas NUEVAS con física segura y Touched
				-- re-armado desde la posición donde termina la Super Forma.
				if rootPart and spawnThrownEmeralds then
					spawnThrownEmeralds(rootPart.Position)
				end
			end
		end)
		
		for _, emerald in ipairs(emeralds) do
			emerald:Destroy()
		end
		if orbitCenter then orbitCenter:Destroy() end
	end)
end

local function collectEmerald(player, character, emerald)
	if not emerald or not emerald.Parent then return end
	if emerald:GetAttribute("Collected") then return end
	
	if character:GetAttribute("IsAmyPrime") then return end
	
	emerald:SetAttribute("Collected", true)
	
	--[FIX ANTI-CHEAT & HITBOX DESYNC]
	-- Guardamos el nombre y destruimos la esmeralda real de Workspace INMEDIATAMENTE.
	-- Esto evita que el servidor congele tu posición física al intentar soldar un objeto externo a ti.
	local emeraldName = emerald.Name
	emerald:Destroy()
	-- [V5] Limpiar registro + liberar el slot del anillo (vuelve tras 10s)
	activeWorldEmeralds[emerald] = nil
	local slot = emeraldSlotOf[emerald]
	if slot then
		emeraldSlotOf[emerald] = nil
		releaseSlot(slot)
	end
	
	if not _G.globalEmeraldsCollected then _G.globalEmeraldsCollected = 0 end
	_G.globalEmeraldsCollected += 1
	if DEBUG_SPAWNS then
		print(("[ChaosEmeralds] %s recogida por %s (%d/7)"):format(emeraldName, player.Name, _G.globalEmeraldsCollected))
	end

	
	if _G.LogGameEvent then
		_G.LogGameEvent("Emerald", player, emeraldName .. " (" .. _G.globalEmeraldsCollected .. "/7)")
	end
	
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end
	
	local emSound = Instance.new("Sound")
	emSound.SoundId = EMERALD_COLLECT_SOUND
	emSound.Volume = 2
	local soundEffectsGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
	if soundEffectsGroup then
		emSound.SoundGroup = soundEffectsGroup
	end
	emSound.Parent = rootPart
	emSound:Play()
	Debris:AddItem(emSound, 4)
	
	local orbitCenter = character:FindFirstChild("OrbitCenter")
	if not orbitCenter then
		orbitCenter = Instance.new("Part")
		orbitCenter.Name = "OrbitCenter"
		orbitCenter.Size = Vector3.new(0.1, 0.1, 0.1)
		orbitCenter.Transparency = 1
		orbitCenter.CanCollide = false
		orbitCenter.Massless = true
		orbitCenter.Parent = character
		
		local centerWeld = Instance.new("Motor6D")
		centerWeld.Name = "CenterWeld"
		centerWeld.Part0 = rootPart
		centerWeld.Part1 = orbitCenter
		centerWeld.Parent = orbitCenter
	end
	
	-- [CLON VISUAL]: Creamos una copia inofensiva desde los Assets para que orbite
	local asset = getEmeraldAsset(emeraldName)
	if asset then
		local fakeEmerald = asset:Clone()
		fakeEmerald.Parent = character
		
		local emeraldPrimary = fakeEmerald.PrimaryPart or fakeEmerald:FindFirstChildWhichIsA("BasePart")
		
		-- Limpiamos scripts de sonido en el clon visual
		if emeraldPrimary then
			local proxSound = emeraldPrimary:FindFirstChild("ProximitySound")
			if proxSound then proxSound:Destroy() end
		end
		
		for _, part in ipairs(fakeEmerald:GetDescendants()) do
			if part:IsA("BasePart") then
				if emeraldPrimary and part ~= emeraldPrimary then
					local w = Instance.new("WeldConstraint")
					w.Part0 = emeraldPrimary
					w.Part1 = part
					w.Parent = part
				end
				
				-- Forzamos propiedades inofensivas a todas las partes de la copia
				part.Anchored = false
				part.CanCollide = false
				part.Massless = true
				part.CanTouch = false 
				part.CanQuery = false
			end
		end
		
		if emeraldPrimary then
			local emeraldWeld = Instance.new("Weld")
			emeraldWeld.Name = "OrbitWeld"
			emeraldWeld.Part0 = orbitCenter
			emeraldWeld.Part1 = emeraldPrimary
			emeraldWeld.Parent = emeraldPrimary
		end
		
		arrangeEmeralds(character)
	end

	if _G.globalEmeraldsCollected >= 7 then
		local canTransform = CollectionService:HasTag(character, "shadow") or 
		   CollectionService:HasTag(character, "rouge") or 
		   CollectionService:HasTag(character, "tails") or
		   CollectionService:HasTag(character, "cream") or
		   CollectionService:HasTag(character, "blaze") or
		   CollectionService:HasTag(character, "knuckles") or
		   CollectionService:HasTag(character, "whisper") or -- [FIX E10] whisper puede
		   CollectionService:HasTag(character, "tangle") or -- [FIX E10] tangle puede
		   CollectionService:HasTag(character, "silver") or
		   CollectionService:HasTag(character, "metalsonic") or
		   CollectionService:HasTag(character, "eggman") or
		   CollectionService:HasTag(character, "sonic")
		
		if canTransform then
			for _, p in ipairs(Players:GetPlayers()) do
				local c = p.Character
				if c then
					for _, child in ipairs(c:GetChildren()) do
						if table.find(EMERALD_NAMES, child.Name) then
							child:Destroy()
						end
					end
				end
			end
			
			local fakeEmeraldsToAbsorb = {}
			for i, emName in ipairs(EMERALD_NAMES) do
				local fAsset = getEmeraldAsset(emName)
				if fAsset then
					local fakeEm = fAsset:Clone()
					local fakePrimary = fakeEm.PrimaryPart or fakeEm:FindFirstChildWhichIsA("BasePart")
					
					for _, p in ipairs(fakeEm:GetDescendants()) do
						if p:IsA("BasePart") then
							if fakePrimary and p ~= fakePrimary then
								local w = Instance.new("WeldConstraint")
								w.Part0 = fakePrimary
								w.Part1 = p
								w.Parent = p
							end
							p.Anchored = false
							p.CanCollide = false
							p.Massless = true
							p.CanTouch = false
						end
					end
					
					fakeEm.Parent = character
					if fakePrimary then
						local weld = Instance.new("Weld")
						weld.Name = "OrbitWeld"
						weld.Part0 = orbitCenter
						weld.Part1 = fakePrimary
						
						local angle = (i / 7) * math.pi * 2
						local x = math.cos(angle) * ORBIT_RADIUS
						local z = math.sin(angle) * ORBIT_RADIUS
						weld.C0 = CFrame.new(x, 0, z) * CFrame.Angles(0, -angle, 0)
						weld.Parent = fakePrimary
					end
					table.insert(fakeEmeraldsToAbsorb, fakeEm)
				end
			end
			
			triggerSuperForm(player, character, fakeEmeraldsToAbsorb)
		else
			-- [V5] El colector de la 7ª no es elegible para Super Forma:
			-- las esmeraldas vuelven al mundo para los demás.
			scatterAllOrbitEmeralds(character)
		end
	end
end

-- ============================================================================
-- [V5] VALIDADOR + RING SLOTS + SPAWN
-- ============================================================================

-- Valida y recolecta: lo usan el Touched de la esmeralda (ruta principal)
-- y el remote "emeraldCollected" (ruta de respaldo, endurecida).
tryCollect = function(player, character, emerald)
	if not emerald or not emerald.Parent then return end
	if emerald:GetAttribute("Collected") then return end

	-- [FIX E1] SOLO esmeraldas registradas por este sistema
	if not activeWorldEmeralds[emerald] then
		warn("[ANTICHEAT] " .. player.Name .. " intentó recoger una instancia no registrada: " .. emerald:GetFullName())
		return
	end
	if not table.find(EMERALD_NAMES, emerald.Name) then return end

	-- Estado del jugador
	if character:HasTag("exe") or character:HasTag("minion") or character:HasTag("dead") or character:HasTag("downed") then return end
	if not CollectionService:HasTag(character, "alive") then return end

	-- Distancia (margen de 20 studs por lag)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local emeraldPos = emerald.PrimaryPart and emerald.PrimaryPart.Position or emerald:GetPivot().Position
	local distance = (root.Position - emeraldPos).Magnitude
	if distance > 20 then
		warn("[ANTICHEAT] " .. player.Name .. " intentó recoger una esmeralda desde lejos (" .. math.floor(distance) .. " studs).")
		return
	end

	collectEmerald(player, character, emerald)
end

-- [V5] Slots de anillo disponibles (secured + randomized + emeraldSpawns)
local function getRingSlots()
	local slots = {}
	local currentMap = maps.get(true)
	if not currentMap then return slots end
	local default = currentMap:FindFirstChild("default")
	if not default then return slots end

	local ringSpawns = default:FindFirstChild("rings")
	if ringSpawns then
		local secured = ringSpawns:FindFirstChild("secured")
		if secured then
			for _, sp in ipairs(secured:GetChildren()) do
				if sp:IsA("BasePart") and not occupiedSlots[sp] then
					table.insert(slots, sp)
					slotKindOf[sp] = "secured"
				end
			end
		end
		local randomized = ringSpawns:FindFirstChild("randomized")
		if randomized then
			for _, sp in ipairs(randomized:GetChildren()) do
				if sp:IsA("BasePart") and not occupiedSlots[sp] then
					table.insert(slots, sp)
					slotKindOf[sp] = "randomized"
				end
			end
		end
	end

	local emeraldSpawns = default:FindFirstChild("emeraldSpawns")
	if emeraldSpawns then
		for _, sp in ipairs(emeraldSpawns:GetChildren()) do
			if sp:IsA("BasePart") and not occupiedSlots[sp] then
				table.insert(slots, sp)
				slotKindOf[sp] = "emeraldSpawns"
			end
		end
	end
	return slots
end

-- [V5] Elige slot evitando repetir los últimos SLOT_MEMORY_SIZE
-- (la Test Zone queda exenta: puede repetir para verlas salir rápido)
local function pickSlot(slots)
	if isTestZoneMap then
		return slots[math.random(1, #slots)]
	end
	local pool = {}
	for _, s in ipairs(slots) do
		if not table.find(recentSlots, s) then
			table.insert(pool, s)
		end
	end
	if #pool == 0 then pool = slots end
	local chosen = pool[math.random(1, #pool)]
	table.insert(recentSlots, chosen)
	while #recentSlots > SLOT_MEMORY_SIZE do
		table.remove(recentSlots, 1)
	end
	return chosen
end

-- [V5] Fallback: mapa sin slots -> posición dispersa por el área del mapa
local function randomMapScatterCFrame(currentMap)
	local pivot = currentMap:GetPivot()
	local half = 60
	local ok, size = pcall(function()
		return currentMap:GetExtentsSize()
	end)
	if ok and size and size.X > 40 and size.Z > 40 then
		half = math.clamp(math.min(size.X, size.Z) / 2, 20, 120)
	end
	local base = pivot.Position + Vector3.new(math.random(-half, half), 0, math.random(-half, half))
	local origin = base + Vector3.new(0, 100, 0)
	local hit = workspace:Raycast(origin, Vector3.new(0, -250, 0))
	if hit then
		return CFrame.new(hit.Position + Vector3.new(0, 3, 0))
	end
	return CFrame.new(base + Vector3.new(0, 3, 0))
end

-- ============================================================================
-- SPAWN DE ESMERALDAS
-- ============================================================================

local function spawnEmerald()
	if #unspawnedEmeralds == 0 then return end

	local currentMap = maps.get(true)
	if not currentMap then
		if DEBUG_SPAWNS then warn("[ChaosEmeralds] spawnEmerald: no hay mapa activo (maps.get = nil) — no se puede spawnear") end
		return
	end

	local slots = getRingSlots()
	local slot
	if #slots > 0 then
		slot = pickSlot(slots)
		warnedAllOccupied = false
	else
		-- [V5] Antes aquí había un return SILENCIOSO: si el mapa no tenía
		-- default.rings ni emeraldSpawns, JAMÁS aparecía nada. Ahora avisamos
		-- y usamos posiciones dispersas por el mapa.
		if not warnedAllOccupied then
			warnedAllOccupied = true
			warn("[ChaosEmeralds] Mapa '" .. currentMap.Name .. "' sin slots libres de anillos → esmeraldas dispersas por el mapa (revisa que el mapa tenga default/rings/secured|randomized)")
		end
	end

	local emeraldIndex = math.random(1, #unspawnedEmeralds)
	local emeraldName = unspawnedEmeralds[emeraldIndex]

	local asset = getEmeraldAsset(emeraldName)
	local emeraldClone
	if asset then
		emeraldClone = asset:Clone()
	else
		-- [V5] Asset perdido: en Test Zone generamos placeholder visible
		-- para poder seguir probando; en mapa normal avisamos y saltamos.
		if isTestZoneMap and TEST_ZONE_TURBO then
			warn("[ChaosEmeralds] ASSET NO ENCONTRADO: '" .. emeraldName .. "' (buscado en ServerStorage.assets y en ServerStorage). En Test Zone se spawnea un placeholder de neón: AÑADE el asset con ese nombre exacto.")
			emeraldClone = makePlaceholderEmerald(emeraldName)
		else
			warn("[ChaosEmeralds] ASSET NO ENCONTRADO: '" .. emeraldName .. "' (buscado en ServerStorage.assets y en ServerStorage). Esa esmeralda no spawnea.")
			-- [V6] La sacamos de la cola para que las DEMÁS sí salgan (antes el
			-- hilo quedaba reintentándola para siempre y el resto no salía)
			table.remove(unspawnedEmeralds, emeraldIndex)
			return
		end
	end
	if not emeraldClone then return end

	-- [V6][FIX RAÍZ] Los assets reales de ServerStorage suelen NO tener
	-- PrimaryPart definido. Lo asignamos aquí para que el PivotTo coloque
	-- el modelo con exactitud y TODO el sistema (anclaje, Touched,
	-- proximidad, recolección y órbita) funcione igual que con placeholders.
	if emeraldClone:IsA("Model") and not emeraldClone.PrimaryPart then
		emeraldClone.PrimaryPart = emeraldClone:FindFirstChildWhichIsA("BasePart")
	end

	table.remove(unspawnedEmeralds, emeraldIndex)

	local pivot
	if slot then
		pivot = CFrame.new(slot.Position + Vector3.new(0, 3, 0))
	else
		pivot = randomMapScatterCFrame(currentMap)
	end
	emeraldClone:PivotTo(pivot)
	hardenWorldEmerald(emeraldClone, true, false)
	emeraldClone.Parent = workspace
	table.insert(activeSpawns, emeraldClone)
	activeWorldEmeralds[emeraldClone] = true
	currentSpawnedEmerald = emeraldClone

	if slot then
		emeraldSlotOf[emeraldClone] = slot
		occupiedSlots[slot] = true
		CollectionService:AddTag(slot, "EmeraldSlotOccupied")
		-- La esmeralda ocupa el lugar del anillo: lo quitamos (vuelve solo)
		local ring = slot:FindFirstChild("red ring")
		if ring then ring:Destroy() end
	end

	armEmeraldTouch(emeraldClone)

	-- Sonido de proximidad (loop)
	-- [V6][FIX RAÍZ — bug "solo sale 1 esmeralda"] Esta línea decía
	-- 'emerald:...' (variable INEXISTENTE en este scope; la local es
	-- 'emeraldClone'). Con assets sin PrimaryPart, el error "attempt to
	-- index nil" mataba el hilo spawner justo DESPUÉS de spawnear la
	-- primera esmeralda → nunca salían las demás.
	local primary = emeraldClone.PrimaryPart or emeraldClone:FindFirstChildWhichIsA("BasePart")
	if primary then
		local proxSound = Instance.new("Sound")
		proxSound.Name = "ProximitySound"
		proxSound.SoundId = EMERALD_PROXIMITY_SOUND
		proxSound.Volume = 1
		proxSound.Looped = true
		proxSound.RollOffMode = Enum.RollOffMode.Linear
		proxSound.RollOffMinDistance = 5
		proxSound.RollOffMaxDistance = 25

		local soundEffectsGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
		if soundEffectsGroup then
			proxSound.SoundGroup = soundEffectsGroup
		end

		proxSound.Parent = primary
		proxSound:Play()
	end

	if DEBUG_SPAWNS then
		local pos = pivot.Position
		local donde = slot and slot:GetFullName() or "dispersa"
		print(("[ChaosEmeralds] %s spawneada en %s (%.0f, %.0f, %.0f) · activas: %d · por salir: %d"):format(emeraldName, donde, pos.X, pos.Y, pos.Z, #activeSpawns, #unspawnedEmeralds))
	end
end

-- [V5][FIX E9] Relanza 7 esmeraldas NUEVAS al mundo (el código antiguo
-- re-parentaba clones de órbita que ya habían sido destruidos: nunca salía nada)
spawnThrownEmeralds = function(centerPos)
	local thrown = 0
	for _, emName in ipairs(EMERALD_NAMES) do
		local asset = getEmeraldAsset(emName)
		local clone
		if asset then
			clone = asset:Clone()
		elseif isTestZoneMap and TEST_ZONE_TURBO then
			clone = makePlaceholderEmerald(emName)
		else
			warn("[ChaosEmeralds] ASSET NO ENCONTRADO al relanzar: " .. emName)
		end
		if clone then
			-- [V6] PrimaryPart garantizado también en las esmeraldas relanzadas
			if clone:IsA("Model") and not clone.PrimaryPart then
				clone.PrimaryPart = clone:FindFirstChildWhichIsA("BasePart")
			end
			clone:PivotTo(CFrame.new(centerPos + Vector3.new(0, 3, 0)))
			hardenWorldEmerald(clone, false, true)
			clone.Parent = workspace
			clone:SetAttribute("Collected", nil)
			table.insert(activeSpawns, clone)
			activeWorldEmeralds[clone] = true
			armEmeraldTouch(clone)
			local p = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart")
			if p then
				p.AssemblyLinearVelocity = Vector3.new(math.random(-50, 50), math.random(50, 90), math.random(-50, 50))
			end
			thrown += 1
		end
	end
	if DEBUG_SPAWNS then
		print("[ChaosEmeralds] " .. thrown .. "/7 esmeraldas relanzadas al mundo")
	end
end

-- ============================================================================
-- LISTENER REMOTO (RUTA DE RESPALDO — la principal es el Touched server-side)
-- ============================================================================

actionsRemote.OnServerEvent:Connect(function(player, action, emeraldInstance)
	local ok, err = pcall(function()
		if action ~= "emeraldCollected" then return end
		if typeof(emeraldInstance) ~= "Instance" or not emeraldInstance.Parent then return end

		local char = player.Character
		if not char or not char:FindFirstChild("HumanoidRootPart") then return end

		-- [FIX E1] Validación dura: nombre + registro. Nada de destruir
		-- instancias arbitrarias del mapa.
		if not table.find(EMERALD_NAMES, emeraldInstance.Name) then
			warn("[ANTICHEAT] " .. player.Name .. " envió 'emeraldCollected' con nombre inválido: " .. tostring(emeraldInstance.Name))
			return
		end
		if not activeWorldEmeralds[emeraldInstance] then
			warn("[ANTICHEAT] " .. player.Name .. " intentó recoger una esmeralda no registrada: " .. emeraldInstance:GetFullName())
			return
		end

		tryCollect(player, char, emeraldInstance)
	end)
	if not ok then
		warn("[ChaosEmeralds] ERROR en remote actions (ignorado): " .. tostring(err))
	end
end)

-- ============================================================================
-- ROUND START / ROUND END
-- ============================================================================

local function onRoundStarted()
	if spawnerThread then task.cancel(spawnerThread) spawnerThread = nil end
	if orbitThread then orbitThread:Disconnect() orbitThread = nil end
	if proximityThread then task.cancel(proximityThread) proximityThread = nil end

	for _, obj in ipairs(workspace:GetChildren()) do
		if table.find(EMERALD_NAMES, obj.Name) then
			obj:Destroy()
		end
	end

	unspawnedEmeralds = table.clone(EMERALD_NAMES)
	activeSpawns = {}
	currentSpawnedEmerald = nil
	globalEmeraldsCollected = 0
	-- [FIX E2] El contador real es _G.globalEmeraldsCollected: resetearlo aquí
	-- evita que la cuenta se fugue entre rondas (antes heredabas 1-6 de la ronda pasada)
	_G.globalEmeraldsCollected = 0
	activeWorldEmeralds = {}
	resetSlotState()

	-- [V5] Detección de mapa + Test Zone
	local currentMap = maps.get(true)
	local mapName = (currentMap and currentMap.Name ~= "" and currentMap.Name) or maps.getName()
	isTestZoneMap = isTestZoneName(mapName)

	local willSpawn = false

	if TEST_ZONE_TURBO and isTestZoneMap then
		willSpawn = true
		if DEBUG_SPAWNS then print("[ChaosEmeralds] TURBO de Test Zone activo (mapa: " .. mapName .. ") — esmeraldas SIEMPRE, rápidas y sin esperar recolección") end
	elseif TEST_MODE then
		willSpawn = true
	elseif ENABLE_ROOM_MECHANIC then
		local roll = math.random(1, 100)
		if roll <= SPAWN_CHANCE then
			willSpawn = true
		end

		task.delay(25, function()
			local ok, err = pcall(function()
				if rounds.inProgress() then
					if willSpawn then
						replication.handleReplication(nil, "gamemodeMessage", "THE CHAOS EMERALDS HAVE APPEARED!")
					else
						replication.handleReplication(nil, "gamemodeMessage", "THE EMERALDS REMAIN DORMANT...")
					end
				end
			end)
			if not ok then warn("[ChaosEmeralds] ERROR en anuncio 25s (ignorado): " .. tostring(err)) end
		end)
	end

	if not willSpawn then
		if DEBUG_SPAWNS then
			print("[ChaosEmeralds] Ronda sin esmeraldas (ENABLE_ROOM_MECHANIC=" .. tostring(ENABLE_ROOM_MECHANIC) .. ", SPAWN_CHANCE=" .. tostring(SPAWN_CHANCE) .. ")")
		end
		return
	end

	if DEBUG_SPAWNS then
		local slots = getRingSlots()
		local assetCount = 0
		for _, n in ipairs(EMERALD_NAMES) do
			if getEmeraldAsset(n) then assetCount += 1 end
		end
		print(("[ChaosEmeralds] roundStarted — mapa '%s' · slots de anillo libres: %d · assets de esmeralda: %d/7 · testZone=%s"):format(mapName, #slots, assetCount, tostring(isTestZoneMap)))
	end

	-- [V5] COLECTOR DE PROXIMIDAD (respaldo anti "no se pueden agarrar"):
	-- cada 0.3s revisa las esmeraldas activas y recoge si un jugador vivo
	-- está a menos de PROXIMITY_DISTANCE. Si el Touched falla por física,
	-- geometría o partes con CanTouch raro, esta ruta SIEMPRE recoge.
	proximityThread = task.spawn(function()
		local ok, err = pcall(function()
			while true do
				task.wait(0.3)
				local snapshot = {}
				for em in pairs(activeWorldEmeralds) do
					snapshot[#snapshot + 1] = em
				end
				for _, emerald in ipairs(snapshot) do
					if emerald and emerald.Parent and not emerald:GetAttribute("Collected") then
						local pos = emerald.PrimaryPart and emerald.PrimaryPart.Position or emerald:GetPivot().Position
						for _, plr in ipairs(Players:GetPlayers()) do
							local c = plr.Character
							local hrp = c and c:FindFirstChild("HumanoidRootPart")
							if hrp and (hrp.Position - pos).Magnitude <= PROXIMITY_DISTANCE then
								tryCollect(plr, c, emerald)
								break
							end
						end
					end
				end
			end
		end)
		if not ok then
			warn("[ChaosEmeralds] ERROR en el colector de proximidad (ignorado): " .. tostring(err))
		end
	end)

	spawnerThread = task.spawn(function()
		local ok, err = pcall(function()
			-- [V5] Test Zone: sale a los 1s y cada 2s SIN esperar recolección
			-- (así ves las 7 spameando y puedes probar la Super Forma de una)
			local initialDelay = (TEST_ZONE_TURBO and isTestZoneMap) and 1 or 5
			task.wait(initialDelay)

			-- [V6][BLINDAJE] Cada spawnEmerald() va en SU PROPIO pcall con
			-- contador de fallos consecutivos: un error puntual ya NO puede
			-- matar el hilo entero y dejar la ronda con una sola esmeralda.
			local consecutiveFailures = 0
			while #unspawnedEmeralds > 0 do
				local spawnOk, spawnErr = pcall(spawnEmerald)
				if not spawnOk then
					consecutiveFailures += 1
					warn("[ChaosEmeralds] ERROR en spawnEmerald (fallo " .. consecutiveFailures .. "/10, el spam continúa): " .. tostring(spawnErr))
					if consecutiveFailures >= 10 then
						warn("[ChaosEmeralds] 10 fallos consecutivos de spawn — se detiene el hilo por seguridad")
						break
					end
				else
					consecutiveFailures = 0
				end

				if TEST_ZONE_TURBO and isTestZoneMap then
					task.wait(2)
				else
					-- Comportamiento original: una a la vez, espera a que la recojan
					while currentSpawnedEmerald and currentSpawnedEmerald.Parent and not currentSpawnedEmerald:GetAttribute("Collected") do
						task.wait(0.5)
					end
					task.wait(SPAWN_DELAY)
				end
			end
		end)
		if not ok then
			warn("[ChaosEmeralds] ERROR en el spawner (ignorado): " .. tostring(err))
		end
	end)

	orbitThread = RunService.Heartbeat:Connect(function()
		for _, player in ipairs(Players:GetPlayers()) do
			local char = player.Character
			if char then
				local orbitCenter = char:FindFirstChild("OrbitCenter")
				if orbitCenter then
					local centerWeld = orbitCenter:FindFirstChild("CenterWeld")
					if centerWeld and centerWeld:IsA("Motor6D") then
						local currentAngle = tick() * ORBIT_SPEED
						local bobbing = math.sin(tick() * 3) * 0.6
						centerWeld.C0 = CFrame.new(0, 1.5 + bobbing, 0) * CFrame.Angles(0, currentAngle, 0)
					end
				end
			end
		end
	end)
end

local function onRoundEnded()
	if spawnerThread then task.cancel(spawnerThread) spawnerThread = nil end
	if orbitThread then orbitThread:Disconnect() orbitThread = nil end
	if proximityThread then task.cancel(proximityThread) proximityThread = nil end

	for _, emerald in ipairs(activeSpawns) do
		if emerald and emerald.Parent then
			emerald:Destroy()
		end
	end

	for _, obj in ipairs(workspace:GetChildren()) do
		if table.find(EMERALD_NAMES, obj.Name) then
			obj:Destroy()
		end
	end

	activeSpawns = {}
	currentSpawnedEmerald = nil
	globalEmeraldsCollected = 0
	-- [FIX E2] reset también al terminar la ronda
	_G.globalEmeraldsCollected = 0
	activeWorldEmeralds = {}
	resetSlotState()
	isTestZoneMap = false
end

roundStarted.Event:Connect(function()
	local ok, err = pcall(onRoundStarted)
	if not ok then
		warn("[ChaosEmeralds] ERROR en roundStarted (ignorado): " .. tostring(err))
	end
end)

roundEnded.Event:Connect(function()
	local ok, err = pcall(onRoundEnded)
	if not ok then
		warn("[ChaosEmeralds] ERROR en roundEnded (ignorado): " .. tostring(err))
	end
end)

-- [V5] Print de arranque: si NO ves esta línea en el Output tras dar Play,
-- el script ni siquiera cargó (revisa clase/ubicación en Studio).
print("[ChaosEmeralds] V6 listo — handlers conectados, esperando roundStarted. FIX 'solo 1 esmeralda' aplicado. ENABLE_ROOM_MECHANIC=" .. tostring(ENABLE_ROOM_MECHANIC) .. " | TEST_ZONE_TURBO=" .. tostring(TEST_ZONE_TURBO) .. " | DEBUG_SPAWNS=" .. tostring(DEBUG_SPAWNS))
