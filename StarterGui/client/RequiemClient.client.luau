local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer

local remotes = ReplicatedStorage:WaitForChild("remotes")
local requiemRemote = remotes:WaitForChild("RequiemAction")
if not requiemRemote then
	requiemRemote = Instance.new("RemoteEvent")
	requiemRemote.Name = "RequiemAction"
	requiemRemote.Parent = remotes
end

local saveConfigEvent = remotes:WaitForChild("SaveGUIConfig")
local getConfigFunc = remotes:WaitForChild("GetGUIConfigs")

local dataModuleScript = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("client"):WaitForChild("dataStorage")
local dataStorage = require(dataModuleScript)

local KEY_TOGGLE_PASSIVE = Enum.KeyCode.G
local KEY_MANUAL_RTZ = Enum.KeyCode.H
local KEY_MENU = Enum.KeyCode.J

local isAutoActive = false
local currentProtected = nil
local myHighlight = nil

local exeVisualHistory = {}
local SNAPSHOT_RATE = 0.08
local MAX_CLIENT_SNAPSHOTS = math.floor(4.5 / SNAPSHOT_RATE)

local function getPath(part: Instance, root: Instance)
	local path = {}
	local current = part
	while current and current ~= root do
		table.insert(path, 1, current.Name)
		current = current.Parent
	end
	return table.concat(path, "/")
end

RunService.RenderStepped:Connect(function()
	local now = tick()
	if not _G.LastClientRtzTick then _G.LastClientRtzTick = 0 end
	if now - _G.LastClientRtzTick >= SNAPSHOT_RATE then
		_G.LastClientRtzTick = now
		for _, player in ipairs(Players:GetPlayers()) do
			local char = player.Character
			if char and (char:HasTag("exe") or char:HasTag("minion")) then
				local hrp = char:FindFirstChild("HumanoidRootPart")
				if not hrp then continue end
				if not exeVisualHistory[player] then exeVisualHistory[player] = {} end
				local snapshot = { _pos = hrp.Position }
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") or part:IsA("Decal") or part:IsA("Texture") then
						if string.find(string.lower(part.Name), "hitbox") or part.Name == "collision" or part.Name == "HumanoidRootPart" then continue end
						local pathStr = getPath(part, char)
						if part:IsA("BasePart") then
							snapshot[pathStr] = {cf = part.CFrame, trans = part.Transparency}
						else
							snapshot[pathStr] = {trans = part.Transparency}
						end
					end
				end
				table.insert(exeVisualHistory[player], 1, snapshot)
				if #exeVisualHistory[player] > MAX_CLIENT_SNAPSHOTS then
					table.remove(exeVisualHistory[player], #exeVisualHistory[player])
				end
			end
		end
	end
end)

local cloudData = getConfigFunc:InvokeServer() or {}
local savedX = cloudData["GERMenu_PosX"]
local savedY = cloudData["GERMenu_PosY"]
local isMinimized = cloudData["GERMenu_Minimized"] or false
local startPosition = UDim2.new(0.5, -125, 0.5, -150)
if savedX and savedY then
	startPosition = UDim2.new(savedX, 0, savedY, 0)
end

local gui = Instance.new("ScreenGui")
gui.Name = "GERMenu"
gui.ResetOnSpawn = false
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local menuFrame = Instance.new("Frame")
menuFrame.Size = isMinimized and UDim2.new(0, 250, 0, 35) or UDim2.new(0, 250, 0, 300)
menuFrame.Position = startPosition
menuFrame.BackgroundColor3 = Color3.fromRGB(20, 10, 30)
menuFrame.Visible = false
menuFrame.ClipsDescendants = true
menuFrame.Parent = gui

Instance.new("UICorner", menuFrame).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", menuFrame).Color = Color3.fromRGB(255, 215, 0)

local titleBar = Instance.new("TextLabel")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(40, 30, 50)
titleBar.Text = "  GER: OBJETIVO"
titleBar.TextColor3 = Color3.fromRGB(255, 215, 0)
titleBar.Font = Enum.Font.FredokaOne
titleBar.TextSize = 16
titleBar.TextXAlignment = Enum.TextXAlignment.Left
titleBar.Active = true
titleBar.Parent = menuFrame

Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 8)

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 35, 0, 35)
toggleBtn.Position = UDim2.new(1, -35, 0, 0)
toggleBtn.BackgroundTransparency = 1
toggleBtn.Text = isMinimized and "+" or "-"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.FredokaOne
toggleBtn.TextSize = 22
toggleBtn.Parent = titleBar

local scrollList = Instance.new("ScrollingFrame")
scrollList.Size = UDim2.new(1, -10, 1, -85)
scrollList.Position = UDim2.new(0, 5, 0, 40)
scrollList.BackgroundTransparency = 1
scrollList.ScrollBarThickness = 4
scrollList.Visible = not isMinimized
scrollList.Parent = menuFrame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.Parent = scrollList

local revokeBtn = Instance.new("TextButton")
revokeBtn.Size = UDim2.new(0.9, 0, 0, 35)
revokeBtn.Position = UDim2.new(0.05, 0, 1, -40)
revokeBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
revokeBtn.Text = "QUITAR PROTECCIÓN"
revokeBtn.TextColor3 = Color3.new(1,1,1)
revokeBtn.Font = Enum.Font.FredokaOne
revokeBtn.TextSize = 14
revokeBtn.Visible = not isMinimized
revokeBtn.Parent = menuFrame

Instance.new("UICorner", revokeBtn).CornerRadius = UDim.new(0, 6)

local dragging, dragInput, dragStart, startPos
titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = menuFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				saveConfigEvent:FireServer("GERMenu_PosX", menuFrame.Position.X.Scale)
				saveConfigEvent:FireServer("GERMenu_PosY", menuFrame.Position.Y.Scale)
			end
		end)
	end
end)

titleBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		menuFrame.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

toggleBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	saveConfigEvent:FireServer("GERMenu_Minimized", isMinimized)
	if isMinimized then
		scrollList.Visible = false
		revokeBtn.Visible = false
		menuFrame:TweenSize(UDim2.new(0, 250, 0, 35), "Out", "Quad", 0.2, true)
		toggleBtn.Text = "+"
	else
		menuFrame:TweenSize(UDim2.new(0, 250, 0, 300), "Out", "Quad", 0.2, true)
		task.delay(0.2, function()
			scrollList.Visible = true
			revokeBtn.Visible = true
		end)
		toggleBtn.Text = "-"
	end
end)

local ccRequiem = Lighting:FindFirstChild("RequiemCC") or Instance.new("ColorCorrectionEffect")
ccRequiem.Name = "RequiemCC"
ccRequiem.Enabled = false
ccRequiem.Parent = Lighting

local centerText = Instance.new("TextLabel")
centerText.Size = UDim2.new(1, 0, 1, 0)
centerText.BackgroundTransparency = 1
centerText.Text = "RETURN TO ZERO"
centerText.TextColor3 = Color3.fromRGB(255, 230, 100)
centerText.TextStrokeColor3 = Color3.fromRGB(255, 0, 0)
centerText.TextStrokeTransparency = 0
centerText.Font = Enum.Font.FredokaOne
centerText.TextSize = 1
centerText.TextTransparency = 1
centerText.Visible = false
centerText.ZIndex = 100
centerText.Parent = gui

local function UpdateMenu()
	for _, child in ipairs(scrollList:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if char and char:HasTag("in-game") and not char:HasTag("exe") and player ~= LocalPlayer then
			local displayer = ReplicatedStorage:WaitForChild("displayPlayers"):FindFirstChild(player.Name)
			local charName = displayer and displayer:FindFirstChild("stats") and displayer.stats:FindFirstChild("character").Value or "sonic"
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, 0, 0, 45)
			btn.BackgroundColor3 = (currentProtected == player) and Color3.fromRGB(0, 150, 50) or Color3.fromRGB(50, 50, 60)
			btn.Text = "     " .. player.Name
			btn.TextColor3 = Color3.new(1,1,1)
			btn.Font = Enum.Font.SourceSansBold
			btn.TextSize = 16
			btn.TextXAlignment = Enum.TextXAlignment.Left
			btn.Parent = scrollList
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

			local icon = Instance.new("ImageLabel")
			icon.Size = UDim2.new(0, 35, 0, 35)
			icon.Position = UDim2.new(1, -40, 0.5, -17.5)
			icon.BackgroundTransparency = 1
			icon.Image = "rbxassetid://" .. tostring(dataStorage.requestAsset("characterIcons", charName, 1))
			icon.Parent = btn

			btn.MouseButton1Click:Connect(function()
				if isAutoActive then return end
				requiemRemote:FireServer("SetProtected", player)
			end)
		end
	end
	scrollList.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y)
end

revokeBtn.MouseButton1Click:Connect(function()
	if isAutoActive then return end
	requiemRemote:FireServer("SetProtected", "Revoke")
	UpdateMenu()
end)

local function createAnimeClones(targetExePlayer)
	local targetExe = targetExePlayer.Character
	if not targetExe then return end
	local history = exeVisualHistory[targetExePlayer]
	if not history or #history == 0 then return end

	local sfx = Instance.new("Sound")
	sfx.SoundId = "rbxassetid://109377376119044"
	sfx.Volume = 3
	local sfxGroup = SoundService:FindFirstChild("soundEffects")
	if sfxGroup then sfx.SoundGroup = sfxGroup end
	sfx.Parent = workspace
	sfx:Play()
	Debris:AddItem(sfx, 8)

	ccRequiem.Enabled = true
	ccRequiem.TintColor = Color3.fromRGB(255, 150, 255)
	ccRequiem.Contrast = 1.5
	ccRequiem.Saturation = -1
	TweenService:Create(ccRequiem, TweenInfo.new(0.8, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
		Contrast = 0, Saturation = 0, TintColor = Color3.fromRGB(255, 255, 255)
	}):Play()
	task.delay(0.8, function() ccRequiem.Enabled = false end)

	local wasArchivable = targetExe.Archivable
	targetExe.Archivable = true
	local baseGhost = targetExe:Clone()
	targetExe.Archivable = wasArchivable
	if not baseGhost then return end
	baseGhost.Name = "GER_Clone"

	-- [OPTIMIZACIÓN 1]: Limpiar la plantilla base eliminando partes innecesarias,
	-- scripts, y detalles pequeños antes de clonarla, ahorrando un 60% de recursos en el bucle.
	for _, tag in ipairs(baseGhost:GetTags()) do baseGhost:RemoveTag(tag) end
	for _, part in ipairs(baseGhost:GetDescendants()) do
		if part:IsA("Script") or part:IsA("LocalScript") or part:IsA("Humanoid") or part:IsA("Motor6D") or part:IsA("Weld") or part:IsA("WeldConstraint") or part:IsA("BillboardGui") or part:IsA("SurfaceGui") or part:IsA("Highlight") or part:IsA("ParticleEmitter") or part:IsA("Trail") then
			part:Destroy()
		elseif part:IsA("BasePart") then
			local lowName = string.lower(part.Name)
			if string.find(lowName, "hitbox") or lowName == "collision" or lowName == "humanoidrootpart" or part.Size.Magnitude < 1.1 then
				part:Destroy()
			else
				part.Anchored = true; part.CanCollide = false; part.CanQuery = false; part.CanTouch = false; part.Massless = true
				for _, pTag in ipairs(part:GetTags()) do part:RemoveTag(pTag) end
			end
		end
	end

	-- [S72 · GER · CLONES] Peticion de la duena: menos imagenes fantasma, en lapsos mas
	-- largos y que tarden mas en desaparecer. Antes: una por fotograma (~60 por segundo,
	-- solo descartando las que estuvieran a menos de 1.5 studs) y desvanecidas en 0.25 s.
	local CLONE_INTERVAL = 0.12   -- segundos entre imagen e imagen (~8 por segundo)
	local CLONE_MIN_DISTANCE = 3  -- studs minimos entre imagen e imagen
	local CLONE_MAX = 14          -- tope de imagenes por rebobinado
	local FADE_TIME = 0.9         -- segundos hasta desaparecer (antes 0.25)

	task.spawn(function()
		local targetHrp = targetExe:FindFirstChild("HumanoidRootPart")
		local lastPos = nil
		local spawned = 0

		for i = 1, #history do
			if spawned >= CLONE_MAX then break end
			local snapshot = history[i]
			local currentPos = snapshot._pos
			if targetHrp and currentPos then
				if (currentPos - targetHrp.Position).Magnitude < 2.5 then break end
			end
			if lastPos and currentPos and (currentPos - lastPos).Magnitude < CLONE_MIN_DISTANCE then continue end
			lastPos = currentPos
			spawned += 1

			local clone = baseGhost:Clone()
			for pathStr, snapData in pairs(snapshot) do
				if pathStr == "_pos" then continue end
				local pathNames = string.split(pathStr, "/")
				local targetObj = clone
				for _, name in ipairs(pathNames) do
					if targetObj then targetObj = targetObj:FindFirstChild(name) else break end
				end
				if targetObj then
					if targetObj:IsA("BasePart") then
						if snapData.cf then targetObj.CFrame = snapData.cf end
						targetObj.Transparency = snapData.trans >= 0.95 and 1 or 0.5
					elseif targetObj:IsA("Decal") or targetObj:IsA("Texture") then
						targetObj.Transparency = snapData.trans >= 0.95 and 1 or 0.5
					end
				end
			end

			clone.Parent = workspace.CurrentCamera

			-- [OPTIMIZACIÓN 2]: Fading nativo y directo por fotograma en un solo hilo local por clon.
			-- Eliminamos la creación de más de 1,600 Tweens en el C++ Engine, destruyendo el lag.
			task.spawn(function()
				local duration = FADE_TIME
				local startTime = tick()
				local parts = {}
				for _, p in ipairs(clone:GetDescendants()) do
					if (p:IsA("BasePart") or p:IsA("Decal") or p:IsA("Texture")) and p.Transparency < 1 then
						table.insert(parts, p)
					end
				end
				while tick() - startTime < duration do
					local dt = RunService.RenderStepped:Wait()
					local elapsed = tick() - startTime
					local alpha = elapsed / duration
					local currentTrans = 0.5 + (alpha * 0.5)

					for k = #parts, 1, -1 do
						local p = parts[k]
						if p and p.Parent then
							p.Transparency = currentTrans
						else
							table.remove(parts, k)
						end
					end
				end
				if clone and clone.Parent then
					clone:Destroy()
				end
			end)

			task.wait(CLONE_INTERVAL)
		end
		baseGhost:Destroy()
	end)
end

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	local char = LocalPlayer.Character
	if not char or not char:GetAttribute("IsAmyPrime") then return end
	if input.KeyCode == KEY_MENU then
		menuFrame.Visible = not menuFrame.Visible
		if menuFrame.Visible then UpdateMenu() end
	elseif input.KeyCode == KEY_TOGGLE_PASSIVE then
		requiemRemote:FireServer("TogglePassive")
	elseif input.KeyCode == KEY_MANUAL_RTZ then
		requiemRemote:FireServer("ManualRequiem")
	end
end)

requiemRemote.OnClientEvent:Connect(function(action, arg1, arg2)
	if action == "UpdateStatus" then
		isAutoActive = arg1
		currentProtected = arg2
		if myHighlight then myHighlight:Destroy() end
		if isAutoActive then
			local targetChar = (currentProtected and currentProtected.Character) or LocalPlayer.Character
			if targetChar then
				myHighlight = Instance.new("Highlight")
				myHighlight.FillColor = Color3.fromRGB(255, 215, 0)
				myHighlight.OutlineColor = Color3.fromRGB(255, 255, 255)
				myHighlight.FillTransparency = 0.6
				myHighlight.Parent = targetChar
			end
			local sfx = Instance.new("Sound", workspace)
			sfx.SoundId = "rbxassetid://86154244646195"
			sfx.Volume = 2
			local sfxGroup = SoundService:FindFirstChild("soundEffects")
			if sfxGroup then sfx.SoundGroup = sfxGroup end
			sfx:Play(); Debris:AddItem(sfx, 2)
		end
	elseif action == "PlayRewind" then
		local exePlayer = arg1
		if exePlayer and exePlayer.Character then
			createAnimeClones(exePlayer)
			-- [S64] Character puede ser nil un instante al reaparecer: guardia
			local myChar = LocalPlayer.Character
			if LocalPlayer == exePlayer or (myChar and myChar:GetAttribute("IsAmyPrime")) then
				centerText.Visible = true
				centerText.TextTransparency = 0
				TweenService:Create(centerText, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {TextSize = 80}):Play()
				task.delay(1.5, function()
					local textOut = TweenService:Create(centerText, TweenInfo.new(0.5), {TextSize = 150, TextTransparency = 1})
					textOut:Play()
					task.delay(0.5, function() centerText.Visible = false end)
				end)
			end
		end
	elseif action == "FullRewind" then
		-- [S60 · GER completo] El servidor rebobino la partida: mismo flash para
		-- todos (arg1 = segundos retrocedidos).
		ccRequiem.Enabled = true
		ccRequiem.TintColor = Color3.fromRGB(255, 150, 255)
		ccRequiem.Contrast = 1.5
		ccRequiem.Saturation = -1
		TweenService:Create(ccRequiem, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Contrast = 0, Saturation = 0, TintColor = Color3.fromRGB(255, 255, 255)
		}):Play()
		task.delay(1.2, function() ccRequiem.Enabled = false end)
		centerText.Visible = true
		centerText.Text = "RETURN TO ZERO" .. (type(arg1) == "number" and ("  -" .. tostring(math.floor(arg1 + 0.5)) .. " s") or "")
		centerText.TextTransparency = 0
		TweenService:Create(centerText, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {TextSize = 80}):Play()
		task.delay(1.5, function()
			local textOut = TweenService:Create(centerText, TweenInfo.new(0.5), {TextSize = 150, TextTransparency = 1})
			textOut:Play()
			task.delay(0.5, function() centerText.Visible = false end)
		end)
	end
end)
