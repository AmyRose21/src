local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")

local AUTHORIZED_USER = "AmyRose_Dm0" -- ¡CAMBIA ESTO POR TU USUARIO!
local REMOTE_NAME = "TailsDollVariantChange"
local GET_VARIANTS_FUNC_NAME = "GetTailsDollVariants"
local TARGET_CHARACTER = "tailsdoll"

local remotes = ReplicatedStorage:FindFirstChild("remotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "remotes"
	remotes.Parent = ReplicatedStorage
end

local variantRemote = remotes:FindFirstChild(REMOTE_NAME)
if not variantRemote then
	variantRemote = Instance.new("RemoteEvent")
	variantRemote.Name = REMOTE_NAME
	variantRemote.Parent = remotes
end

local skinsBaseFolder = ServerStorage:WaitForChild("skins")
local variantsFolder = skinsBaseFolder:FindFirstChild(TARGET_CHARACTER)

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

variantRemote.OnServerEvent:Connect(function(player, variantName)
	if player.Name ~= AUTHORIZED_USER then return end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if variantName == "Default" then
		player:SetAttribute("SelectedTailsDollSkin", nil)
		if root and root:IsA("BasePart") then spawnParticles(root, Color3.fromRGB(255, 255, 255)) end
		return
	end
	if not variantsFolder then return end
	local variantModel = variantsFolder:FindFirstChild(variantName)
	if not variantModel then return end
	player:SetAttribute("SelectedTailsDollSkin", variantName)
	if root and root:IsA("BasePart") then spawnParticles(root, Color3.fromRGB(255, 0, 0)) end -- Brillo rojo tétrico
end)

local getVariantsFunc = remotes:FindFirstChild(GET_VARIANTS_FUNC_NAME)
if not getVariantsFunc then
	getVariantsFunc = Instance.new("RemoteFunction")
	getVariantsFunc.Name = GET_VARIANTS_FUNC_NAME
	getVariantsFunc.Parent = remotes
end

function getVariantsFunc.OnServerInvoke(player)
	if player.Name ~= AUTHORIZED_USER then return nil end
	if not variantsFolder then return {} end
	local list = {}
	for _, v in ipairs(variantsFolder:GetChildren()) do
		table.insert(list, v.Name)
	end
	return list
end