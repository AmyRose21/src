local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("remotes", 10)
local standRemote = remotes:WaitForChild("StandShareRemote", 10)
if not standRemote then return end

local dataStorage = require(LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("client"):WaitForChild("dataStorage"))

local STAND_INFO = {
	["TheWorld"] = { Icon = 11112493182, Color = Color3.fromRGB(100, 200, 255) },
	["KingCrimson"] = { Icon = 16652740464, Color = Color3.fromRGB(255, 50, 50) },
	["GER"] = { Icon = 18927463663, Color = Color3.fromRGB(255, 215, 0) },
	["StickyChaos"] = { Icon = 11133717709, Color = Color3.fromRGB(180, 50, 255) }
}

local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local existingGui = playerGui:FindFirstChild("SharedStandUI")
if existingGui then existingGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SharedStandUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("ImageButton")
mainFrame.Name = "StandSlot"
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 20, 35)
mainFrame.AutoButtonColor = false
mainFrame.Visible = false
mainFrame.Parent = screenGui

local uiAspectRatio = Instance.new("UIAspectRatioConstraint")
uiAspectRatio.AspectRatio = 1
uiAspectRatio.DominantAxis = Enum.DominantAxis.Width
uiAspectRatio.Parent = mainFrame
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(1, 0)

local uiStroke = Instance.new("UIStroke")
uiStroke.Color = Color3.fromRGB(255, 255, 255)
uiStroke.Thickness = 3.5
uiStroke.Parent = mainFrame

local uiScale = Instance.new("UIScale")
uiScale.Scale = 0
uiScale.Parent = mainFrame

local spellIcon = Instance.new("ImageLabel")
spellIcon.Size = UDim2.new(0.7, 0, 0.7, 0)
spellIcon.Position = UDim2.new(0.15, 0, 0.15, 0)
spellIcon.BackgroundTransparency = 1
spellIcon.Parent = mainFrame

local bindContainer = Instance.new("Frame")
bindContainer.Size = UDim2.new(0.35, 0, 0.35, 0)
bindContainer.Position = UDim2.new(0.75, 0, -0.1, 0)
bindContainer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
bindContainer.Parent = mainFrame
Instance.new("UICorner", bindContainer).CornerRadius = UDim.new(1, 0)
local bindStroke = Instance.new("UIStroke", bindContainer)
bindStroke.Color = Color3.fromRGB(0, 255, 255)
bindStroke.Thickness = 1.5

local bindText = Instance.new("TextLabel")
bindText.Size = UDim2.new(1, 0, 1, 0)
bindText.BackgroundTransparency = 1
bindText.TextColor3 = Color3.fromRGB(255, 255, 255)
bindText.Font = Enum.Font.FredokaOne
bindText.TextSize = 16
bindText.Text = "V"
bindText.Parent = bindContainer

local cooldownText = Instance.new("TextLabel")
cooldownText.Size = UDim2.new(1, 0, 1, 0)
cooldownText.BackgroundTransparency = 1
cooldownText.TextColor3 = Color3.fromRGB(255, 50, 50)
cooldownText.Font = Enum.Font.FredokaOne
cooldownText.TextSize = 35
cooldownText.Text = ""
cooldownText.ZIndex = 10
cooldownText.Parent = mainFrame

local function updateSlotPosition()
	local stats = playerGui:FindFirstChild("stats")
	local device = stats and stats:GetAttribute("currentActiveDevice") or "computer"

	if device == "mobile" then
		local mSize = dataStorage.requestAsset("mobileButtons", "button5", 1) or UDim2.new(0.08, 0, 0.173, 0)
		local mPos = dataStorage.requestAsset("mobileButtons", "button5", 2) or UDim2.new(0.787, 0, 0.672, 0)
		mainFrame.Size = mSize
		mainFrame.Position = mPos - UDim2.new(0, 0, 0.15, 0)
		bindContainer.Visible = false
	else
		local pcSize = dataStorage.requestAsset("abilityPositions", 5, 1) or UDim2.new(0.082, 0, 0.137, 0)
		local pcPos = dataStorage.requestAsset("abilityPositions", 5, 2) or UDim2.new(0.87, 0, 0.55, 0)
		mainFrame.Size = UDim2.new(pcSize.X.Scale * 0.85, 0, pcSize.Y.Scale * 0.85, 0)
		mainFrame.Position = pcPos
		bindContainer.Visible = true
	end
end

local function toggleUI(show: boolean, standName: string?)
	if show and standName then
		local info = STAND_INFO[standName]
		if info then
			spellIcon.Image = "rbxassetid://" .. info.Icon
			uiStroke.Color = info.Color
			bindStroke.Color = info.Color
		end
		updateSlotPosition()
		mainFrame.Visible = true
		TweenService:Create(uiScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
	else
		local hideTween = TweenService:Create(uiScale, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {Scale = 0})
		hideTween:Play()
		hideTween.Completed:Connect(function() mainFrame.Visible = false end)
	end
end

local function executeStand()
	local myStand = LocalPlayer:GetAttribute("HasStand")
	if not myStand then return end
	-- [S60 · GER completo] Con la ventana de GER activa, otra pulsacion de la
	-- ranura dispara el retroceso del tiempo (posiciones, barras, cooldowns,
	-- stuns, proyectiles) los segundos elegidos en el panel.
	local myChar = LocalPlayer.Character
	if myStand == "GER" and myChar and myChar:GetAttribute("GER_Active") == true then
		standRemote:FireServer("FullRewind")
		return
	end
	local cdEnds = ReplicatedStorage:GetAttribute("StandCDEnds_" .. myStand)
	if cdEnds and cdEnds > os.time() then return end

	TweenService:Create(uiScale, TweenInfo.new(0.1), {Scale = 0.8}):Play()
	task.wait(0.1)
	TweenService:Create(uiScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

	-- CÓDIGO ACTUALIZADO PARA DAR SOPORTE A MÓVILES
	local stats = playerGui:FindFirstChild("stats")
	local device = stats and stats:GetAttribute("currentActiveDevice") or "computer"
	local targetPos, targetInst

	if device == "mobile" or device == "xbox" or device == "playstation" then
		local cam = workspace.CurrentCamera
		local ray = cam:ViewportPointToRay(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {LocalPlayer.Character}
		local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		targetPos = result and result.Position or (ray.Origin + ray.Direction * 100)
		targetInst = result and result.Instance or nil
	else
		local mouse = LocalPlayer:GetMouse()
		targetPos = mouse.Hit.Position
		targetInst = mouse.Target
	end

	standRemote:FireServer("UseStand", targetPos, targetInst)
end

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.V or input.KeyCode == Enum.KeyCode.DPadUp then
		if mainFrame.Visible then executeStand() end
	end
end)

mainFrame.MouseButton1Click:Connect(executeStand)

standRemote.OnClientEvent:Connect(function(action, arg1)
	if action == "StandReceived" then
		toggleUI(true, arg1)
	elseif action == "StandRevoked" then
		toggleUI(false)
	elseif action == "PlayRecallSound" then
		local sfx = Instance.new("Sound", workspace)
		sfx.SoundId = "rbxassetid://4612375233"
		sfx.Volume = 2
		local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
		if sfxGroup then sfx.SoundGroup = sfxGroup end
		sfx:Play()
		game.Debris:AddItem(sfx, 2)
	end
end)

RunService.RenderStepped:Connect(function()
	local myStand = LocalPlayer:GetAttribute("HasStand")
	if myStand then
		local cd = ReplicatedStorage:GetAttribute("StandCD_" .. myStand) or 0
		if cd > 0 then
			spellIcon.ImageTransparency = 0.8
			cooldownText.Text = tostring(math.ceil(cd))
		else
			spellIcon.ImageTransparency = 0
			cooldownText.Text = ""
		end
	else
		spellIcon.ImageTransparency = 0
		cooldownText.Text = ""
	end
end)

RunService.Heartbeat:Connect(function()
	local char = LocalPlayer.Character
	local canSeeStands = char and (char:GetAttribute("IsAmyPrime") or char:GetAttribute("SharedStand") ~= nil)

	for _, p in ipairs(Players:GetPlayers()) do
		local pChar = p.Character
		if pChar then
			local standName = pChar:GetAttribute("SharedStand")
			local hlName = "StandAuraHighlight"
			local hl = pChar:FindFirstChild(hlName)

			if standName and canSeeStands then
				if not hl then
					hl = Instance.new("Highlight")
					hl.Name = hlName
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.FillTransparency = 0.6
					hl.OutlineTransparency = 0.1
					hl.Parent = pChar
				end
				local info = STAND_INFO[standName]
				if info then
					hl.FillColor = info.Color
					hl.OutlineColor = info.Color
				end
			else
				if hl then hl:Destroy() end
			end
		end
	end
end)