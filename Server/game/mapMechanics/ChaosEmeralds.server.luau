--!strict
-- Server/game/mapMechanics/ChaosEmeralds.server.luau
-- Sistema de Spawneo, Colección y Transformación (Super Forma)
-- ACTUALIZADO: Recolección optimizada (Cliente detecta -> Servidor valida).

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local globalFolder = ServerScriptService:FindFirstChild("global")
local signalsFolder = globalFolder:FindFirstChild("signals")
local roundStarted = signalsFolder:FindFirstChild("roundStarted")
local roundEnded = signalsFolder:FindFirstChild("roundEnded")

local gameFolder = ServerScriptService:FindFirstChild("game")
local maps = require(gameFolder:FindFirstChild("maps"))
local soundEffects = require(gameFolder:FindFirstChild("soundEffects"))
local replication = require(gameFolder:FindFirstChild("replication"))
local rounds = require(gameFolder:FindFirstChild("rounds"))

-- [NUEVO] Referencia a remotes para el sistema de recolección rápida
local remotes = game:GetService("ReplicatedStorage"):WaitForChild("remotes")
local actionsRemote = remotes:WaitForChild("actions")

-- ============================================================================
-- CONFIGURACIÓN DE SISTEMA DE ESMERALDAS
-- ============================================================================
local TEST_MODE = false             -- Si es true: Siempre salen y no hay mensajes
local ENABLE_ROOM_MECHANIC = false   
local SPAWN_CHANCE = 1            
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
			elseif CollectionService:HasTag(character, "tails") then charType = "tails" applySuperTailsVisuals(character)
			elseif CollectionService:HasTag(character, "cream") then charType = "cream" applySuperCreamVisuals(character)
			elseif CollectionService:HasTag(character, "blaze") then charType = "blaze" applySuperBlazeVisuals(character)
			elseif CollectionService:HasTag(character, "knuckles") then charType = "knuckles" applySuperKnucklesVisuals(character)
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
				
				for _, emerald in ipairs(emeralds) do
					if emerald and emerald.Parent then
						emerald.Parent = workspace
						local p = emerald.PrimaryPart or emerald:FindFirstChildWhichIsA("BasePart")
						
						-- [FIX HITBOX] Restaurar CanTouch al volver al mundo
						for _, desc in ipairs(emerald:GetDescendants()) do
							if desc:IsA("BasePart") then
								desc.CanTouch = true
								desc.CanQuery = true
							end
						end
						
						if p then
							local weld = p:FindFirstChild("OrbitWeld")
							if weld then weld:Destroy() end
							
							p.Anchored = false
							p.CanCollide = true
							p.Velocity = Vector3.new(math.random(-50, 50), math.random(50, 90), math.random(-50, 50))
							
							emerald:SetAttribute("Collected", nil)
							
							local proxSound = Instance.new("Sound")
							proxSound.Name = "ProximitySound"
							proxSound.SoundId = EMERALD_PROXIMITY_SOUND
							proxSound.Volume = 1
							proxSound.Looped = true
							proxSound.RollOffMode = Enum.RollOffMode.Linear
							proxSound.RollOffMinDistance = 5
							proxSound.RollOffMaxDistance = 25
							local soundEffectsGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
							if soundEffectsGroup then proxSound.SoundGroup = soundEffectsGroup end
							proxSound.Parent = p
							proxSound:Play()
						end
					end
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
	
	if not _G.globalEmeraldsCollected then _G.globalEmeraldsCollected = 0 end
	_G.globalEmeraldsCollected += 1
	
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
		end
	end
end

-- ============================================================================
-- SPAWN DE ESMERALDAS
-- ============================================================================

local function spawnEmerald()
	if #unspawnedEmeralds == 0 then return end
	
	local currentMap = maps.get(true)
	if not currentMap then return end
	
	local default = currentMap:FindFirstChild("default")
	if not default then return end
	
	local spawnFolder = default:FindFirstChild("emeraldSpawns") or (default:FindFirstChild("rings") and default.rings:FindFirstChild("randomized"))
	if not spawnFolder then return end
	
	local spawns = spawnFolder:GetChildren()
	if #spawns == 0 then return end
	
	local emeraldIndex = math.random(1, #unspawnedEmeralds)
	local emeraldName = unspawnedEmeralds[emeraldIndex]
	local spawnPoint = spawns[math.random(1, #spawns)]
	
	local asset = getEmeraldAsset(emeraldName)
	if not asset then return end
	
	table.remove(unspawnedEmeralds, emeraldIndex)
	
	local emeraldClone = asset:Clone()
	emeraldClone:PivotTo(CFrame.new(spawnPoint.Position + Vector3.new(0, 3, 0)))
	emeraldClone.Parent = workspace
	table.insert(activeSpawns, emeraldClone)
	
	currentSpawnedEmerald = emeraldClone 
	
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
end

-- ============================================================================
-- LISTENER REMOTO (VALIDACIÓN SERVIDOR)
-- ============================================================================

actionsRemote.OnServerEvent:Connect(function(player, action, emeraldInstance)
    if action == "emeraldCollected" and emeraldInstance and emeraldInstance.Parent then
        local char = player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        
        -- Validaciones de estado
        if char:HasTag("exe") or char:HasTag("minion") or char:HasTag("dead") or char:HasTag("downed") then return end
        if not CollectionService:HasTag(char, "alive") then return end
        
        -- Validar si la esmeralda ya fue recogida
        if emeraldInstance:GetAttribute("Collected") then return end
        
        -- CHECK DE SEGURIDAD (Distancia)
        local root = char.HumanoidRootPart
        local emeraldPos = emeraldInstance.PrimaryPart and emeraldInstance.PrimaryPart.Position or emeraldInstance:GetPivot().Position
        
        local distance = (root.Position - emeraldPos).Magnitude
        
        -- Permitimos 20 studs de margen por lag
        if distance <= 20 then
            collectEmerald(player, char, emeraldInstance)
        else
            warn("[ANTICHEAT] " .. player.Name .. " intentó recoger una esmeralda desde lejos (" .. math.floor(distance) .. " studs).")
        end
    end
end)

roundStarted.Event:Connect(function()
	if spawnerThread then task.cancel(spawnerThread) spawnerThread = nil end
	if orbitThread then orbitThread:Disconnect() orbitThread = nil end
	
	for _, obj in ipairs(workspace:GetChildren()) do
		if table.find(EMERALD_NAMES, obj.Name) then
			obj:Destroy()
		end
	end

	unspawnedEmeralds = table.clone(EMERALD_NAMES)
	activeSpawns = {}
	currentSpawnedEmerald = nil
	globalEmeraldsCollected = 0 
	
	local willSpawn = false
	
	if TEST_MODE then
		willSpawn = true
	elseif ENABLE_ROOM_MECHANIC then
		local roll = math.random(1, 100)
		if roll <= SPAWN_CHANCE then
			willSpawn = true
		end
		
		task.delay(25, function()
			if rounds.inProgress() then
				if willSpawn then
					replication.handleReplication(nil, "gamemodeMessage", "THE CHAOS EMERALDS HAVE APPEARED!")
				else
					replication.handleReplication(nil, "gamemodeMessage", "THE EMERALDS REMAIN DORMANT...")
				end
			end
		end)
	end
	
	if not willSpawn then return end
	
	spawnerThread = task.spawn(function()
		task.wait(5) 
		
		while #unspawnedEmeralds > 0 do
			spawnEmerald()
			
			while currentSpawnedEmerald and currentSpawnedEmerald.Parent and not currentSpawnedEmerald:GetAttribute("Collected") do
				task.wait(0.5)
			end
			
			task.wait(SPAWN_DELAY)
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
end)

roundEnded.Event:Connect(function()
	if spawnerThread then task.cancel(spawnerThread) spawnerThread = nil end
	if orbitThread then orbitThread:Disconnect() orbitThread = nil end
	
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
end)