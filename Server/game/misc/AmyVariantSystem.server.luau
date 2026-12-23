local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")

local AUTHORIZED_USER = "AmyRose_Dm0"
local REMOTE_NAME = "AmyVariantChange"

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

local variantsFolder = ServerStorage:WaitForChild("skins"):WaitForChild("amy")
if not variantsFolder then
	warn("[AmyVariants] ¡ERROR! No se encontró la carpeta 'ServerStorage/skins/amy'.")
end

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
	local RunService = game:GetService("RunService")
	if player.Name ~= AUTHORIZED_USER and not RunService:IsStudio() then
		return
	end

	if string.sub(variantName, 1, 10) == "ACT_CLEAR:" then
		local themeId = string.sub(variantName, 11)
		ReplicatedStorage:SetAttribute("AmyPrimeActClear", themeId)
		print("[Amy_Prime_Core] Música de Victoria Global actualizada a: " .. themeId)
		return
	end

	-- [LMS-TOGGLE-V1] Interruptor del Last Man Standing (solo duena: este remote
	-- ya esta gated a AmyRose_Dm0 mas arriba). Voltea el atributo global
	-- DisableLMS: true = ronda normal como antes del LMS (sin musica, sin bonus
	-- de vida, sin pausa del timer); false/nil = LMS activo como siempre. El
	-- monitor de AmyMusicManager lo respeta en vivo (corta la musica al instante
	-- si estaba sonando) y el boton del menu de skins se sincroniza solo por
	-- replicacion de atributos.
	if variantName == "LMS_TOGGLE" then
		local lmsOff = workspace:GetAttribute("DisableLMS") == true
		workspace:SetAttribute("DisableLMS", not lmsOff)
		print("[AmyVariants] LMS " .. (lmsOff and "ACTIVADO" or "DESACTIVADO (ronda normal)") .. " - orden de " .. player.Name)
		return
	end

	local char = player.Character

	if variantName == "DEBUG_DETERMINATION" and char then
		char:SetAttribute("DeterminationMeter", 100)
		print("🌟[CORE] Amy ha rellenado su Determinación por orden GUI Debug!!")
		return
	end

	if variantName == "DEBUG_KILLEXES" then
		local CollectionService = game:GetService("CollectionService")
		local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")
		for _, exeChar in ipairs(CollectionService:GetTagged("exe")) do
			if not exeChar:HasTag("minion") and not exeChar:HasTag("decoy") then
				local exePlayer = Players:GetPlayerFromCharacter(exeChar)
				if not exePlayer and exeChar:HasTag("Dummy") and RunService:IsStudio() then
					exePlayer = _G.GetPlayerProxy(exeChar)
				end
				if exePlayer then
					local display = displayPlayers:FindFirstChild(exePlayer.Name)
					if display then
						local hp = display:FindFirstChild("health")
						if hp then hp.Value = 0 end
						local blood = display:FindFirstChild("blood")
						if blood then blood.Value = 0 end
					end
				end
			end
		end
		print("⚡ [DEBUG] Vida de los EXEs reducida a 0. Procesando muerte personalizada...")
		return
	end

	local root = char and char:FindFirstChild("HumanoidRootPart")
	if variantName == "Default" then
		player:SetAttribute("SelectedAmySkin", nil)
		print("[AmyVariants] Skin restaurada a Default.")
		if root and root:IsA("BasePart") then
			spawnParticles(root, Color3.fromRGB(255, 255, 255))
		end
		return
	end

	if not variantsFolder then return end
	local variantModel = variantsFolder:FindFirstChild(variantName)
	if not variantModel then
		warn("[AmyVariants] Skin no encontrada: " .. tostring(variantName))
		return
	end

	-- [BLOQUEO] amyspectr es ahora un personaje independiente, no una skin
	if variantName == "amyspectr" then
		warn("[AmyVariants] amyspectr es un personaje independiente, no se puede seleccionar como skin.")
		return
	end

	player:SetAttribute("SelectedAmySkin", variantName)
	print("[AmyVariants] Preferencia guardada para " .. player.Name .. ": " .. variantName)

	if root and root:IsA("BasePart") then
		spawnParticles(root, Color3.fromRGB(255, 105, 180))
	end
end)

local getVariantsFunc = remotes:FindFirstChild("GetAmyVariants")
if not getVariantsFunc then
	getVariantsFunc = Instance.new("RemoteFunction")
	getVariantsFunc.Name = "GetAmyVariants"
	getVariantsFunc.Parent = remotes
end

function getVariantsFunc.OnServerInvoke(player)
	if player.Name ~= AUTHORIZED_USER then
		warn("[SECURITY] El usuario " .. player.Name .. " intentó acceder a la lista de skins restringidas.")
		return nil
	end
	if not variantsFolder then return {} end
	local list = {}
	for _, v in ipairs(variantsFolder:GetChildren()) do
		table.insert(list, v.Name)
	end
	return list
end