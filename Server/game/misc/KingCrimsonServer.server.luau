-- [FILE: KingCrimsonServer.server.luau]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")

local remotes = ReplicatedStorage:WaitForChild("remotes")
local kcRemote = remotes:FindFirstChild("KingCrimsonAction") or Instance.new("RemoteEvent", remotes)
kcRemote.Name = "KingCrimsonAction"

local gameFolder = ServerScriptService:WaitForChild("game")
local guiModule = require(gameFolder:WaitForChild("gui"))
-- [S60] motor compartido de los stands (fantasma de King Crimson)
local StandPowers = require(gameFolder:WaitForChild("misc"):WaitForChild("StandPowers"))

local activeTimeErasures = {}
local DELAY_TIME = 2.5

-- === FUNCIÓN PARA ENCONTRAR QUIEN CARGA A AMY ===
local function getCarrier(amyChar)
	if not amyChar:HasTag("CarriedBySonic") then return nil end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character and p.Character:HasTag("CarryingAmy") then
			local weld = p.Character:FindFirstChild("PeelOutCarryWeld", true)
			if weld and weld.Part1 and weld.Part1.Parent == amyChar then
				return p.Character
			end
		end
	end
	return nil
end

local function capturePoseServer(character: Model)
	local pose = {}
	local headC0 = character:GetAttribute("HeadC0")
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			local path = {}
			local current = part
			while current and current ~= character do
				table.insert(path, 1, current.Name)
				current = current.Parent
			end
			local trans = part.Transparency
			local savedTrans = part:GetAttribute("KCTrans")
			if savedTrans ~= nil then
				trans = savedTrans
			elseif trans == 0.999 then
				trans = 0
			end

			local cf = part.CFrame
			if (part.Name == "head" or part.Name == "Head") and headC0 then
				local torso = character:FindFirstChild("torso") or character:FindFirstChild("Torso")
				local main = torso and torso:FindFirstChild("main")
				local neck = main and main:FindFirstChild("head")
				if neck and neck:IsA("Motor6D") then
					cf = neck.Part0.CFrame * headC0 * neck.C1:Inverse()
				end
			end

			pose[table.concat(path, "/")] = { cf = cf, trans = trans }
		end
	end
	return pose
end

local function applyPoseServer(decoy: Model, pose: table)
	for pathStr, data in pairs(pose) do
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
			target.CFrame = data.cf
			target.Transparency = data.trans
		end
	end
end

local function endTimeEraseServer(player: Player)
	local data = activeTimeErasures[player]
	if not data then return end
	StandPowers.stopPhantom(player) -- [S60] la barra vuelve a su valor real
	if data.connection then data.connection:Disconnect() end
	if data.detachConn then data.detachConn:Disconnect() end
	if data.decoy then data.decoy:Destroy() end
	if data.fallbackTimer then task.cancel(data.fallbackTimer) end
	if data.transConns then
		for _, conn in ipairs(data.transConns) do
			conn:Disconnect()
		end
	end

	local char = player.Character

	local function restoreChar(tChar)
		if not tChar or not tChar.Parent then return end
		tChar:SetAttribute("EpitaphActive", nil)
		tChar:RemoveTag("invincibility")
		tChar:RemoveTag("iframes")
		tChar:RemoveTag("TimeEraseActive")

		local hl = tChar:FindFirstChildOfClass("Highlight")
		if hl and tChar:GetAttribute("KCHLEnabled") ~= nil then
			hl.Enabled = tChar:GetAttribute("KCHLEnabled")
			tChar:SetAttribute("KCHLEnabled", nil)
		end
		local tagUI = tChar:FindFirstChild("tag")
		if tagUI and tagUI:IsA("BillboardGui") and tChar:GetAttribute("KCTagEnabled") ~= nil then
			tagUI.Enabled = tChar:GetAttribute("KCTagEnabled")
			tChar:SetAttribute("KCTagEnabled", nil)
		end

		for _, part in ipairs(tChar:GetDescendants()) do
			local savedTrans = part:GetAttribute("KCTrans")
			if savedTrans ~= nil then
				part.Transparency = savedTrans
				part:SetAttribute("KCTrans", nil)
			end
		end
	end

	restoreChar(char)
	restoreChar(data.carrier)

	if data.carrier then
		local cPlayer = Players:GetPlayerFromCharacter(data.carrier)
		if cPlayer then kcRemote:FireClient(cPlayer, "SharedTimeEraseEnd") end
	end

	if data.savedSpeeds then
		guiModule.changePlayerStats(player, {
			walkingSpeed = data.savedSpeeds.walk,
			runningSpeed = data.savedSpeeds.run
		})
	end

	if char and char.Parent then
		local root = char:FindFirstChild("HumanoidRootPart")
		if root then
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://110793499789230"
			sfx.Volume = 2.5
			local sfxGroup = SoundService:FindFirstChild("soundEffects")
			if sfxGroup then sfx.SoundGroup = sfxGroup end
			sfx.Parent = root
			sfx:Play()
			Debris:AddItem(sfx, 4)

			local pop = Instance.new("ParticleEmitter")
			pop.Texture = "rbxassetid://243098098"
			pop.Color = ColorSequence.new(Color3.fromRGB(255, 0, 50))
			pop.Size = NumberSequence.new(2, 0)
			pop.Speed = NumberRange.new(25, 35)
			pop.Parent = root
			pop:Emit(50)
			Debris:AddItem(pop, 1)
		end
	end

	kcRemote:FireClient(player, "ForceCancel")
	activeTimeErasures[player] = nil
end

kcRemote.OnServerEvent:Connect(function(player, action)
	local char = player.Character
	if not char or not char:GetAttribute("IsAmyPrime") then return end

	if action == "EpitaphStart" then
		char:SetAttribute("EpitaphActive", true)
		local carrier = getCarrier(char)
		if carrier then
			carrier:SetAttribute("EpitaphActive", true)
			char:SetAttribute("EpitaphCarrier", carrier.Name)

			local cPlayer = Players:GetPlayerFromCharacter(carrier)
			if cPlayer then kcRemote:FireClient(cPlayer, "SharedEpitaphStart") end
		end
	elseif action == "EpitaphEnd" then
		char:SetAttribute("EpitaphActive", nil)
		local cName = char:GetAttribute("EpitaphCarrier")
		if cName then
			local c = workspace:FindFirstChild(cName)
			if c then 
				c:SetAttribute("EpitaphActive", nil) 
				local cPlayer = Players:GetPlayerFromCharacter(c)
				if cPlayer then kcRemote:FireClient(cPlayer, "SharedEpitaphEnd") end
			end
			char:SetAttribute("EpitaphCarrier", nil)
		end

	elseif action == "TimeEraseStart" then
		if activeTimeErasures[player] then endTimeEraseServer(player) end

		char:SetAttribute("EpitaphActive", true)
		char:AddTag("invincibility")
		char:AddTag("iframes")
		char:AddTag("TimeEraseActive")
		if char:HasTag("indicated") then char:RemoveTag("indicated") end

		local carrier = getCarrier(char)
		if carrier then
			carrier:SetAttribute("EpitaphActive", true)
			carrier:AddTag("invincibility")
			carrier:AddTag("iframes")
			carrier:AddTag("TimeEraseActive")

			local cPlayer = Players:GetPlayerFromCharacter(carrier)
			if cPlayer then kcRemote:FireClient(cPlayer, "SharedTimeEraseStart") end
		end

		local hl = char:FindFirstChildOfClass("Highlight")
		if hl then
			char:SetAttribute("KCHLEnabled", hl.Enabled)
			hl.Enabled = false
		end

		local tagUI = char:FindFirstChild("tag")
		if tagUI and tagUI:IsA("BillboardGui") then
			char:SetAttribute("KCTagEnabled", tagUI.Enabled)
			tagUI.Enabled = false
		end

		char.Archivable = true
		local decoy = char:Clone()
		char.Archivable = false
		decoy.Name = player.Name .. "_TimeEraseDecoy"
		for _, tag in ipairs(decoy:GetTags()) do decoy:RemoveTag(tag) end
		decoy:AddTag("TimeEraseDecoy")

		for _, desc in ipairs(decoy:GetDescendants()) do
			if desc:IsA("Script") or desc:IsA("LocalScript") then
				desc:Destroy()
			elseif desc:IsA("JointInstance") or desc:IsA("WeldConstraint") then
				desc:Destroy()
			elseif desc:IsA("BasePart") then
				local lName = string.lower(desc.Name)
				if string.find(lName, "hitbox") or string.find(lName, "collision") or lName == "main" or lName == "pad" then
					desc:Destroy() 
				else
					desc.Anchored = true
					desc.CanCollide = false
					desc.CanQuery = false
				end
			end
		end

		decoy.Parent = workspace
		local root = char:FindFirstChild("HumanoidRootPart")
		if root then
			decoy:PivotTo(root.CFrame)
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://122243052057357"
			sfx.Volume = 3
			local sfxGroup = SoundService:FindFirstChild("soundEffects")
			if sfxGroup then sfx.SoundGroup = sfxGroup end
			sfx.Parent = root
			sfx:Play()
			Debris:AddItem(sfx, 5)
		end

		-- [S60 · "nota falsa"] A partir de aqui Amy es un fantasma: nada real
		-- entra, los golpes se registran como ilusion (barra que baja, fantasma
		-- caido) y al terminar todo vuelve a como estaba.
		StandPowers.startPhantom(player, decoy)

		local transConns = {}

		local function hideCharacter(tChar)
			if not tChar then return end
			for _, part in ipairs(tChar:GetDescendants()) do
				if part:IsA("BasePart") or part:IsA("Decal") or part:IsA("Texture") then
					local lName = string.lower(part.Name)
					if string.find(lName, "hitbox") or string.find(lName, "collision") or lName == "main" or lName == "humanoidrootpart" or lName == "pad" then
						continue
					end

					if part.Transparency < 1 then
						part:SetAttribute("KCTrans", part.Transparency)
						part.Transparency = 0.999
					end

					local conn = part:GetPropertyChangedSignal("Transparency"):Connect(function()
						local currentTrans = part.Transparency
						if currentTrans ~= 0.999 then
							if currentTrans == 1 then
								part:SetAttribute("KCTrans", 1) 
							else
								part:SetAttribute("KCTrans", currentTrans)
								part.Transparency = 0.999
							end
						end
					end)
					table.insert(transConns, conn)
				end
			end
		end

		hideCharacter(char)
		hideCharacter(carrier)

		local stats = player.PlayerGui:FindFirstChild("stats")
		local currentWalk = stats and stats:GetAttribute("walkingSpeed") or 16
		local currentRun = stats and stats:GetAttribute("runningSpeed") or 30
		guiModule.changePlayerStats(player, { walkingSpeed = currentWalk + 12, runningSpeed = currentRun + 25 })

		local history = {}
		local conn = RunService.Heartbeat:Connect(function()
			if not char or not char.Parent or not decoy or not decoy.Parent then return end
			if StandPowers.isPhantomFallen(player) then return end -- [S60] el fantasma caido no se mueve
			table.insert(history, {time = tick(), pose = capturePoseServer(char)})

			local targetTime = tick() - DELAY_TIME
			local pastData = nil
			for i = #history, 1, -1 do
				if history[i].time <= targetTime then
					pastData = history[i]
					break
				end
			end
			if pastData then applyPoseServer(decoy, pastData.pose) end
		end)

		-- SI CARRIER SE DESCONECTA O DEJA CAER, ROMPEMOS EL TIME ERASE
		local dConn = RunService.Heartbeat:Connect(function()
			if carrier and (not char:HasTag("CarriedBySonic") or not carrier:HasTag("CarryingAmy")) then
				endTimeEraseServer(player)
			end
		end)

		local fallback = task.delay(13, function()
			if activeTimeErasures[player] then
				endTimeEraseServer(player)
			end
		end)

		activeTimeErasures[player] = {
			decoy = decoy,
			connection = conn,
			detachConn = dConn,
			carrier = carrier,
			savedSpeeds = {walk = currentWalk, run = currentRun},
			fallbackTimer = fallback,
			transConns = transConns
		}

	elseif action == "TimeEraseEnd" then
		endTimeEraseServer(player)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	if activeTimeErasures[player] then
		endTimeEraseServer(player)
	end
end)