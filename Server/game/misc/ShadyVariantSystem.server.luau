--!strict
-- ShadyVariantSystem.server.luau
-- Sistema de Preferencias de Skin para Shadow
-- Exclusivo para SophiaTH_Dm0.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")

-- Configuración de Usuario Autorizado
local AUTHORIZED_USER = "SophiaTH_Dm0" 
local REMOTE_NAME = "ShadyVariantChange"
local GET_VARIANTS_FUNC_NAME = "GetShadyVariants"

-- Setup de infraestructura
local remotes = ReplicatedStorage:WaitForChild("remotes")
local variantRemote = remotes:FindFirstChild(REMOTE_NAME)
if not variantRemote then
	variantRemote = Instance.new("RemoteEvent")
	variantRemote.Name = REMOTE_NAME
	variantRemote.Parent = remotes
end

-- Estructura de carpetas: ServerStorage -> skins -> shadow
local variantsFolder = ServerStorage:WaitForChild("skins"):WaitForChild("shadow")
if not variantsFolder then
	warn("[ShadyVariants] ¡ERROR! No se encontró la carpeta 'ServerStorage/skins/shadow'.")
end

-- Helper visual
local function spawnParticles(root: BasePart, color: Color3)
	local p = Instance.new("ParticleEmitter")
	p.Texture = "rbxassetid://243098098"
	p.Color = ColorSequence.new(color)
	p.Size = NumberSequence.new(0.5, 0)
	p.Rate = 50
	p.Lifetime = NumberRange.new(0.5)
	p.Speed = NumberRange.new(5)
	p.Parent = root
	task.delay(0.5, function() p:Destroy() end)
end

-- Handler: Guarda la preferencia del jugador
variantRemote.OnServerEvent:Connect(function(player, variantName)
	if player.Name ~= AUTHORIZED_USER then return end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")

	-- 1. Lógica para restaurar skin por defecto
	if variantName == "Default" then
		player:SetAttribute("SelectedShadySkin", nil)
		print("[ShadyVariants] Skin de Shadow restaurada a Default.")
		if root and root:IsA("BasePart") then spawnParticles(root, Color3.fromRGB(255, 255, 255)) end
		return
	end

	-- 2. Validar que la skin existe
	if not variantsFolder then return end
	local variantModel = variantsFolder:FindFirstChild(variantName)
	if not variantModel then return end

	-- 3. Guardar Preferencia
	player:SetAttribute("SelectedShadySkin", variantName)
	print("[ShadyVariants] Preferencia guardada para " .. player.Name .. ": " .. variantName)

	if root and root:IsA("BasePart") then spawnParticles(root, Color3.fromRGB(255, 0, 0)) end
end)

-- Enviar lista al cliente (GUI)
local getVariantsFunc = remotes:FindFirstChild(GET_VARIANTS_FUNC_NAME)
if not getVariantsFunc then
	getVariantsFunc = Instance.new("RemoteFunction")
	getVariantsFunc.Name = GET_VARIANTS_FUNC_NAME
	getVariantsFunc.Parent = remotes
end

function getVariantsFunc.OnServerInvoke(player)
	-- [SEGURIDAD] Solo el usuario autorizado puede ver la lista
	if player.Name ~= AUTHORIZED_USER then 
		warn("[SECURITY] El usuario " .. player.Name .. " intentó acceder a la lista de skins de Shady.")
		return nil 
	end

	if not variantsFolder then return {} end

	local list = {}
	for _, v in ipairs(variantsFolder:GetChildren()) do
		table.insert(list, v.Name)
	end
	return list
end