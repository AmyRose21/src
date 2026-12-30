local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("remotes")
local kcRemote = remotes:FindFirstChild("KingCrimsonAction") or Instance.new("RemoteEvent", remotes)
kcRemote.Name = "KingCrimsonAction"

local PREDICTION_DELAY = 2.5
local TE_MAX_DUR = 12.0       
local TIME_ERASE_COOLDOWN = 40

local isEpitaphActive = false
local isTimeErasing = false
local currentTimeEraseId = 0
local historyBuffer = {}
local activeClones = {}

local sfxGroup = SoundService:FindFirstChild("soundEffects")

local ccEpitaph = Lighting:FindFirstChild("EpitaphCC") or Instance.new("ColorCorrectionEffect")
ccEpitaph.Name = "EpitaphCC"
ccEpitaph.TintColor = Color3.fromRGB(255, 150, 150)
ccEpitaph.Saturation = 0.5
ccEpitaph.Enabled = false
ccEpitaph.Parent = Lighting

local ccTimeErase = Lighting:FindFirstChild("TimeEraseCC") or Instance.new("ColorCorrectionEffect")
ccTimeErase.Name = "TimeEraseCC"
ccTimeErase.TintColor = Color3.fromRGB(50, 0, 50)
ccTimeErase.Contrast = 0
ccTimeErase.Enabled = false
ccTimeErase.Parent = Lighting

local localKCAura = Instance.new("Highlight")
localKCAura.Name = "LocalKCAura"
localKCAura.FillTransparency = 1
localKCAura.OutlineColor = Color3.fromRGB(255, 50, 100)
localKCAura.OutlineTransparency = 0

local function capturePoseClient(character: Model)
	local pose = {}
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			local path = {}
			local current = part
			while current and current ~= character do
				table.insert(path, 1, current.Name)
				current = current.Parent
			end
			pose[table.concat(path, "/")] = part.CFrame
		end
	end
	return pose
end

local function applyPoseToCloneClient(decoy: Model, pose: table)
	for pathStr, cf in pairs(pose) do
		local path = string.split(pathStr, "/")
		local target = decoy
		for _, name in ipairs(path) do
			if target then
				target = target:FindFirstChild(name)
			else
				break
			end
		end
		if target and target:IsA("BasePart") then
			target.CFrame = cf
		end
	end
end

local function setGhostState(character: Model, isGhost: boolean)
	for _, desc in ipairs(character:GetDescendants()) do
		if desc:IsA("BasePart") then
			local lName = string.lower(desc.Name)
			if string.find(lName, "hitbox") or string.find(lName, "collision") or lName == "main" or lName == "pad" or lName == "humanoidrootpart" then
				continue
			end
			if isGhost then
				if desc.Transparency < 1 then
					if not desc:GetAttribute("OrigTrans") then desc:SetAttribute("OrigTrans", desc.Transparency) end
					if not desc:GetAttribute("OrigColor") then desc:SetAttribute("OrigColor", desc.Color) end
					if not desc:GetAttribute("OrigMat") then desc:SetAttribute("OrigMat", desc.Material.Name) end
					desc.Transparency = 0.85
					desc.Material = Enum.Material.ForceField
					desc.Color = Color3.fromRGB(255, 0, 50)
				end
			else
				if desc:GetAttribute("OrigTrans") then
					desc.Transparency = desc:GetAttribute("OrigTrans")
					desc.Color = desc:GetAttribute("OrigColor") or Color3.new(1,1,1)
					local matStr = desc:GetAttribute("OrigMat")
					desc.Material = matStr and Enum.Material[matStr] or Enum.Material.SmoothPlastic
					desc:SetAttribute("OrigTrans", nil)
					desc:SetAttribute("OrigColor", nil)
					desc:SetAttribute("OrigMat", nil)
				end
			end
		elseif desc:IsA("Decal") or desc:IsA("Texture") then
			if isGhost then
				if desc.Transparency < 1 then
					if not desc:GetAttribute("OrigTrans") then desc:SetAttribute("OrigTrans", desc.Transparency) end
					desc.Transparency = 1
				end
			else
				if desc:GetAttribute("OrigTrans") then
					desc.Transparency = desc:GetAttribute("OrigTrans")
					desc:SetAttribute("OrigTrans", nil)
				end
			end
		end
	end
end

local function createSolidClone(character: Model)
	local wasArchivable = character.Archivable
	character.Archivable = true
	local clone = character:Clone()
	character.Archivable = wasArchivable
	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("Script") or desc:IsA("LocalScript") then
			desc:Destroy()
		elseif desc:IsA("JointInstance") or desc:IsA("WeldConstraint") then
			desc:Destroy() 
		elseif desc:IsA("BasePart") then
			local lName = string.lower(desc.Name)
			if string.find(lName, "hitbox") or string.find(lName, "collision") or lName == "main" or lName == "pad" or lName == "humanoidrootpart" then
				desc:Destroy()
			else
				desc.Anchored = true
				desc.CanCollide = false
				desc.CanQuery = false
			end
		end
	end
	clone.Parent = workspace.CurrentCamera
	return clone
end

-- [S69 · RENDIMIENTO] La predicción (Epitaph / Borrado de tiempo) solo la usa
-- Amy Prime (toggleEpitaph / toggleTimeErasure lo exigen). Antes TODOS los
-- clientes capturaban la pose completa (CFrame + ruta de texto de cada parte)
-- de TODOS los jugadores en CADA frame: decenas de miles de tablas por segundo
-- y basura para el recolector en equipos que jamás iban a usar esa predicción.
-- Ahora solo capturan los clientes que pueden usarla (Amy Prime o su dueña).
-- Mientras Epitaph o el borrado estén activos, o queden clones vivos, el bucle
-- sigue corriendo para actualizarlos y limpiarlos.
local function puedePredecir(): boolean
	if isEpitaphActive or isTimeErasing or next(activeClones) ~= nil then
		return true
	end
	if LocalPlayer:GetAttribute("GlobalAmyPrime") == true then
		return true
	end
	local char = LocalPlayer.Character
	return char ~= nil and char:GetAttribute("IsAmyPrime") == true
end

RunService.RenderStepped:Connect(function()
	if not puedePredecir() then return end
	local currentTime = tick()
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			local char = player.Character
			if not historyBuffer[player] then historyBuffer[player] = {} end
			table.insert(historyBuffer[player], {time = currentTime, pose = capturePoseClient(char)})
			while #historyBuffer[player] > 0 and (currentTime - historyBuffer[player][1].time) > (PREDICTION_DELAY + 0.5) do
				table.remove(historyBuffer[player], 1)
			end
			if isEpitaphActive or isTimeErasing then
				if not activeClones[player] then
					activeClones[player] = createSolidClone(char)
					setGhostState(char, true)
				end
				local targetTime = currentTime - PREDICTION_DELAY
				local bestPose = nil
				for i = #historyBuffer[player], 1, -1 do
					if historyBuffer[player][i].time <= targetTime then
						bestPose = historyBuffer[player][i].pose
						break
					end
				end
				if not bestPose and #historyBuffer[player] > 0 then
					bestPose = historyBuffer[player][1].pose
				end
				if bestPose and activeClones[player] then
					applyPoseToCloneClient(activeClones[player], bestPose)
				end
			else
				if activeClones[player] then
					activeClones[player]:Destroy()
					activeClones[player] = nil
					if char then setGhostState(char, false) end
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	historyBuffer[player] = nil
	if activeClones[player] then
		activeClones[player]:Destroy()
		activeClones[player] = nil
	end
end)

local function stopEpitaph()
		if not isEpitaphActive then return end
		isEpitaphActive = false
		ccEpitaph.Enabled = false
		kcRemote:FireServer("EpitaphEnd")
	end

	local sharedAura = nil
	kcRemote.OnClientEvent:Connect(function(action)
		if action == "ForceCancel" then
			if isTimeErasing then stopTimeErasure() end
			if isEpitaphActive then stopEpitaph() end
		elseif action == "SharedEpitaphStart" then
			ccEpitaph.Enabled = true
			if not sharedAura then
				sharedAura = Instance.new("Highlight")
				sharedAura.Name = "SharedKCAura"
				sharedAura.FillTransparency = 1
				sharedAura.OutlineColor = Color3.fromRGB(255, 50, 100)
				sharedAura.OutlineTransparency = 0
				sharedAura.Parent = LocalPlayer.Character
			end
		elseif action == "SharedEpitaphEnd" then
			ccEpitaph.Enabled = false
			if sharedAura then sharedAura:Destroy() sharedAura = nil end
		elseif action == "SharedTimeEraseStart" then
			ccTimeErase.Enabled = true
			TweenService:Create(ccTimeErase, TweenInfo.new(0.3), {
				Contrast = 0.5, Saturation = -0.8, TintColor = Color3.fromRGB(255, 100, 100)
			}):Play()
			if not sharedAura then
				sharedAura = Instance.new("Highlight")
				sharedAura.Name = "SharedKCAura"
				sharedAura.FillTransparency = 1
				sharedAura.OutlineColor = Color3.fromRGB(255, 50, 100)
				sharedAura.OutlineTransparency = 0
				sharedAura.Parent = LocalPlayer.Character
			end
		elseif action == "SharedTimeEraseEnd" then
			TweenService:Create(ccTimeErase, TweenInfo.new(0.3), {
				Contrast = 0, Saturation = 0, TintColor = Color3.fromRGB(255, 255, 255)
			}):Play()
			task.delay(0.3, function() ccTimeErase.Enabled = false end)
			if sharedAura then sharedAura:Destroy() sharedAura = nil end
		end
	end)

	local function startEpitaph(isPassive: boolean)
	if isEpitaphActive then return end
	isEpitaphActive = true
	ccEpitaph.Enabled = true
	kcRemote:FireServer("EpitaphStart")
	if not isPassive then
		local char = LocalPlayer.Character
		if char and char.PrimaryPart then
			local sfx = Instance.new("Sound", char.PrimaryPart)
			sfx.SoundId = "rbxassetid://9064077163"
			sfx.Volume = 2
			if sfxGroup then sfx.SoundGroup = sfxGroup end
			sfx:Play()
			game.Debris:AddItem(sfx, 3)
		end
	end
end

local function toggleEpitaph()
	local char = LocalPlayer.Character
	if not char or not char:GetAttribute("IsAmyPrime") or char:HasTag("dead") then return end
	if isEpitaphActive then
		stopEpitaph()
	else
		startEpitaph(false)
	end
end

local function stopTimeErasure()
	if not isTimeErasing then return end
	isTimeErasing = false
	kcRemote:FireServer("TimeEraseEnd")
	localKCAura.Parent = nil
	TweenService:Create(ccTimeErase, TweenInfo.new(0.3), {
		Contrast = 0,
		Saturation = 0,
		TintColor = Color3.fromRGB(255, 255, 255)
	}):Play()
	task.delay(0.3, function() ccTimeErase.Enabled = false end)
	local char = LocalPlayer.Character
	if char and char.PrimaryPart then
		-- [NUEVO] Sonido de salida con SoundGroup
		local endSfx = Instance.new("Sound", char.PrimaryPart)
		endSfx.SoundId = "rbxassetid://110793499789230"
		endSfx.Volume = 2.5
		if sfxGroup then endSfx.SoundGroup = sfxGroup end
		endSfx:Play()
		game.Debris:AddItem(endSfx, 2)
	end
	stopEpitaph()
end

local function toggleTimeErasure()
	local char = LocalPlayer.Character
	if not char or not char:GetAttribute("IsAmyPrime") or char:HasTag("dead") then return end
	if isTimeErasing then
		stopTimeErasure()
		return
	end
	if LocalPlayer:GetAttribute("TimeEraseCooldown") and tick() < LocalPlayer:GetAttribute("TimeEraseCooldown") then return end
	currentTimeEraseId += 1
	local thisId = currentTimeEraseId
	LocalPlayer:SetAttribute("TimeEraseCooldown", tick() + TE_MAX_DUR + TIME_ERASE_COOLDOWN)
	isTimeErasing = true
	localKCAura.Parent = char
	ccTimeErase.Enabled = true
	TweenService:Create(ccTimeErase, TweenInfo.new(0.3), {
		Contrast = 0.5,
		Saturation = -0.8,
		TintColor = Color3.fromRGB(255, 100, 100)
	}):Play()
	kcRemote:FireServer("TimeEraseStart")

	if char.PrimaryPart then
		-- [NUEVO] Sonido de inicio con SoundGroup
		local sfx = Instance.new("Sound", char.PrimaryPart)
		sfx.SoundId = "rbxassetid://122243052057357"
		sfx.Volume = 3
		if sfxGroup then sfx.SoundGroup = sfxGroup end
		sfx:Play()
		game.Debris:AddItem(sfx, 5)
	end

	startEpitaph(true)
	task.delay(TE_MAX_DUR, function()
		if isTimeErasing and currentTimeEraseId == thisId then
			stopTimeErasure()
		end
	end)
end

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.T then toggleEpitaph()
	elseif input.KeyCode == Enum.KeyCode.Y then toggleTimeErasure() end
end)