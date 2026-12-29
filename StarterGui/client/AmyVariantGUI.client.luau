--!strict
-- AmyVariantGUI.client.luau
-- Menu Draggable para selección de variantes exclusivas para AmyRose_Dm0
-- ACTUALIZADO: Posición y Minimizado guardados en la nube.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local AUTHORIZED_USER = "AmyRose_Dm0"

local ATTR_POS_X = "AmySkinGui_X"
local ATTR_POS_Y = "AmySkinGui_Y"
local ATTR_MINIMIZED = "AmySkinGui_Minimized"

if player.Name ~= AUTHORIZED_USER then
	script:Destroy()
	return
end

local remotes = ReplicatedStorage:WaitForChild("remotes", 30)
if not remotes then return end

local variantRemote = remotes:WaitForChild("AmyVariantChange")
local getVariantsFunc = remotes:WaitForChild("GetAmyVariants")
local morphsRemote = remotes:WaitForChild("morphs")

-- [NUEVO] Remotes del Sistema de Guardado en la Nube
local saveConfigEvent = remotes:WaitForChild("SaveGUIConfig")
local getConfigFunc = remotes:WaitForChild("GetGUIConfigs")

-- [NUEVO] Cargar datos de la nube al iniciar
local cloudData = getConfigFunc:InvokeServer() or {}

local savedX = cloudData[ATTR_POS_X]
local savedY = cloudData[ATTR_POS_Y]
local minimized = cloudData[ATTR_MINIMIZED] or false

local startPosition = UDim2.new(0.02, 0, 0.6, 0)
if savedX and savedY then
	local xOff = cloudData[ATTR_POS_X .. "_Off"] or 0
	local yOff = cloudData[ATTR_POS_Y .. "_Off"] or 0
	startPosition = UDim2.new(savedX, xOff, savedY, yOff)
end

local playerGui = player:WaitForChild("PlayerGui")
local existingGui = playerGui:FindFirstChild("AmyVariantSelector")
if existingGui then existingGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AmyVariantSelector"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = minimized and UDim2.new(0, 220, 0, 35) or UDim2.new(0, 220, 0, 320)
mainFrame.Position = startPosition
mainFrame.BackgroundColor3 = Color3.fromRGB(255, 235, 245)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = false
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner", mainFrame)
uiCorner.CornerRadius = UDim.new(0, 12)
local uiStroke = Instance.new("UIStroke", mainFrame)
uiStroke.Color = Color3.fromRGB(255, 105, 180)
uiStroke.Thickness = 3
uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local titleBar = Instance.new("TextLabel")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(255, 20, 147)
titleBar.Text = "★ AMY SKINS ★"
titleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
titleBar.Font = Enum.Font.FredokaOne
titleBar.TextSize = 18
titleBar.Active = true
titleBar.Parent = mainFrame
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 12)

local bottomCover = Instance.new("Frame")
bottomCover.Size = UDim2.new(1, 0, 0, 10)
bottomCover.Position = UDim2.new(0, 0, 1, -10)
bottomCover.BackgroundColor3 = titleBar.BackgroundColor3
bottomCover.BorderSizePixel = 0
bottomCover.Parent = titleBar

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 30, 0, 30)
toggleBtn.Position = UDim2.new(1, -30, 0, 2)
toggleBtn.BackgroundTransparency = 1
toggleBtn.Text = minimized and "+" or "-"
toggleBtn.TextColor3 = Color3.new(1,1,1)
toggleBtn.Font = Enum.Font.FredokaOne
toggleBtn.TextSize = 22
toggleBtn.Parent = titleBar

local contentFrame = Instance.new("ScrollingFrame")
contentFrame.Size = UDim2.new(1, -10, 1, -45)
contentFrame.Position = UDim2.new(0, 5, 0, 40)
contentFrame.BackgroundTransparency = 1
contentFrame.BorderSizePixel = 0
contentFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 105, 180)
contentFrame.ScrollBarThickness = 5
contentFrame.Visible = not minimized
contentFrame.Parent = mainFrame

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Padding = UDim.new(0, 6)
uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Parent = contentFrame

uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	contentFrame.CanvasSize = UDim2.new(0, 0, 0, uiListLayout.AbsoluteContentSize.Y + 10)
end)

local dragging, dragInput, dragStart, lastPos

titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		lastPos = mainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				-- [GUARDADO EN NUBE]
				saveConfigEvent:FireServer(ATTR_POS_X, mainFrame.Position.X.Scale)
				saveConfigEvent:FireServer(ATTR_POS_Y, mainFrame.Position.Y.Scale)
				saveConfigEvent:FireServer(ATTR_POS_X .. "_Off", mainFrame.Position.X.Offset)
				saveConfigEvent:FireServer(ATTR_POS_Y .. "_Off", mainFrame.Position.Y.Offset)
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
		mainFrame.Position = UDim2.new(lastPos.X.Scale, lastPos.X.Offset + delta.X, lastPos.Y.Scale, lastPos.Y.Offset + delta.Y)
	end
end)

toggleBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	saveConfigEvent:FireServer(ATTR_MINIMIZED, minimized) -- [GUARDADO EN NUBE]

	contentFrame.Visible = not minimized
	toggleBtn.Text = minimized and "+" or "-"
	mainFrame:TweenSize(minimized and UDim2.new(0, 220, 0, 35) or UDim2.new(0, 220, 0, 320), "Out", "Quad", 0.3, true)
end)

local function createButton(name: string, isDefault: boolean, isDivaDoll: boolean?)
	if contentFrame:FindFirstChild(name) then return end

	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(0.95, 0, 0, 38)

	if isDivaDoll then
		btn.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
		btn.TextColor3 = Color3.fromRGB(255, 210, 235)
		btn.Text = "★ ROUGE DIVA DOLL ★\n(" .. name .. ")"
		btn.TextSize = 13
	elseif name == "amyspectr" then
		btn.BackgroundColor3 = Color3.fromRGB(100, 100, 255) -- Color Azul/Fantasma
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Text = "★ AMY SPECTR ★"
		btn.TextSize = 15
	elseif name == "lilac" then
		btn.BackgroundColor3 = Color3.fromRGB(130, 80, 200) -- Morado/Lila
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Text = "★ LILAC ★"
		btn.TextSize = 15
	else
		btn.BackgroundColor3 = isDefault and Color3.fromRGB(255, 182, 193) or Color3.fromRGB(255, 105, 180)
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Text = name
		btn.TextSize = 16
	end

	btn.LayoutOrder = isDefault and 0 or (isDivaDoll and 999 or (name == "amyspectr" and 998 or 1))
	btn.Font = Enum.Font.FredokaOne
	btn.Parent = contentFrame

	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	local btnStroke = Instance.new("UIStroke", btn)
	if isDivaDoll then
		btnStroke.Color = Color3.fromRGB(70, 0, 100)
	elseif name == "amyspectr" then
		btnStroke.Color = Color3.fromRGB(0, 0, 150)
	elseif name == "lilac" then
		btnStroke.Color = Color3.fromRGB(80, 30, 150)
	else
		btnStroke.Color = Color3.fromRGB(180, 20, 100)
	end
	btnStroke.Thickness = 1.5

	btn.MouseButton1Click:Connect(function()
		local clickColor = isDivaDoll and Color3.fromRGB(100, 0, 150) or (name == "amyspectr" and Color3.fromRGB(50, 50, 200) or (name == "lilac" and Color3.fromRGB(90, 50, 150) or Color3.fromRGB(255, 20, 147)))
		local resetColor = btn.BackgroundColor3
		btn.BackgroundColor3 = clickColor
		TweenService:Create(btn, TweenInfo.new(0.3), {BackgroundColor3 = resetColor}):Play()

		if isDivaDoll then
			local rougeRemote = remotes:WaitForChild("RougeVariantChange")
			rougeRemote:FireServer(name)
			morphsRemote:FireServer("rouge")
		elseif name == "amyspectr" then
			variantRemote:FireServer("Default") -- Limpiamos cualquier skin de Amy
			morphsRemote:FireServer("amyspectr") -- Morph del personaje Spectr
		elseif name == "lilac" then
			variantRemote:FireServer("Default")
			morphsRemote:FireServer("lilac") -- Morph a Lilac
		else
			variantRemote:FireServer(name)
			morphsRemote:FireServer("amyrosefrontier")
		end
	end)
end

local hasLoaded = false
local function loadVariants()
	if hasLoaded then return end

	for _, child in ipairs(contentFrame:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end

	createButton("Default", true)

	local variants = getVariantsFunc:InvokeServer()
	if variants then
		for _, variantName in ipairs(variants) do
			createButton(variantName, false)
		end
		hasLoaded = true
	end

	createButton("amyspectr", false)
	createButton("lilac", false)
	createButton("rouge_riders", false, true)

	local function createHeader(text)
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 0, 25)
		label.BackgroundTransparency = 1
		label.Text = "--- " .. text .. " ---"
		label.TextColor3 = Color3.fromRGB(255, 255, 0)
		label.Font = Enum.Font.FredokaOne
		label.TextSize = 13
		label.LayoutOrder = 1000
		label.Parent = contentFrame
		return label
	end

	if RunService:IsStudio() or player.Name == AUTHORIZED_USER then
		createHeader("SISTEMAS FEAR METER (TEST)")

		local btnDet = Instance.new("TextButton")
		btnDet.Name = "DEBUG_DETERMINATION"
		btnDet.Size = UDim2.new(0.95, 0, 0, 35)
		btnDet.BackgroundColor3 = Color3.fromRGB(210, 150, 0)
		btnDet.TextColor3 = Color3.fromRGB(255, 255, 255)
		btnDet.Text = "🌟 LLENAR DETERMINACIÓN"
		btnDet.TextSize = 13
		btnDet.LayoutOrder = 1002
		btnDet.Font = Enum.Font.FredokaOne
		btnDet.Parent = contentFrame
		Instance.new("UICorner", btnDet).CornerRadius = UDim.new(0, 6)
		local strokeDet = Instance.new("UIStroke", btnDet)
		strokeDet.Color = Color3.fromRGB(100, 70, 0)
		strokeDet.Thickness = 1.5

		btnDet.MouseButton1Click:Connect(function()
			variantRemote:FireServer("DEBUG_DETERMINATION")
			btnDet.Text = "🌟 LLENANDO..."
			task.delay(1.5, function() btnDet.Text = "🌟 LLENAR DETERMINACIÓN" end)
		end)
	end

	local btnKillExes = Instance.new("TextButton")
	btnKillExes.Name = "DEBUG_KILLEXES"
	btnKillExes.Size = UDim2.new(0.95, 0, 0, 35)
	btnKillExes.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
	btnKillExes.TextColor3 = Color3.fromRGB(255, 255, 255)
	btnKillExes.Text = "⚡ MATAR EXES (TEST)"
	btnKillExes.TextSize = 13
	btnKillExes.LayoutOrder = 1003
	btnKillExes.Font = Enum.Font.FredokaOne
	btnKillExes.Parent = contentFrame
	Instance.new("UICorner", btnKillExes).CornerRadius = UDim.new(0, 6)
	local strokeKill = Instance.new("UIStroke", btnKillExes)
	strokeKill.Color = Color3.fromRGB(100, 0, 0)
	strokeKill.Thickness = 1.5

	btnKillExes.MouseButton1Click:Connect(function()
		variantRemote:FireServer("DEBUG_KILLEXES")
		btnKillExes.Text = "⚡ EJECUTANDO..."
		task.delay(1.5, function() btnKillExes.Text = "⚡ MATAR EXES (TEST)" end)
	end)

	local function createActClearButton(name, id)
		local btn = Instance.new("TextButton")
		btn.Name = "ActClear_"..name
		btn.Size = UDim2.new(0.95, 0, 0, 30)
		btn.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
		btn.TextColor3 = Color3.fromRGB(0, 0, 0)
		btn.Text = "🎵 " .. name
		btn.TextSize = 13
		btn.LayoutOrder = 1002
		btn.Font = Enum.Font.FredokaOne
		btn.Parent = contentFrame
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
		local stroke = Instance.new("UIStroke", btn)
		stroke.Color = Color3.fromRGB(200, 100, 0)
		stroke.Thickness = 1.5

		btn.MouseButton1Click:Connect(function()
			variantRemote:FireServer("ACT_CLEAR:" .. id)
			btn.Text = "✅ " .. name
			task.delay(1, function() btn.Text = "🎵 " .. name end)
		end)
	end

	createHeader("MÚSICA DE VICTORIA GLOBAL")
	createActClearButton("Sonic 3 Act Clear", "102270799037784")
	createActClearButton("Sonic 4 cap 2", "101279371321753")
	createActClearButton("SADX Level Clear", "76765616726025")
	createActClearButton("Sonic CDJ", "110810421994561")
	createActClearButton("Sonic 1 Act Clear", "127168720959097")
	createActClearButton("Desactivar (Default)", "DEFAULT")

	-- ============================================================
	-- [LMS-TOGGLE-V1] Interruptor del modo Last Man Standing.
	-- DESACTIVADO = ronda normal como antes del LMS: sin musica LMS,
	-- sin bonus de vida y sin pausa del timer. La preferencia se
	-- guarda en la nube y se re-aplica sola al reconectar (solo
	-- desactiva, nunca activa) mientras estes en el servidor.
	-- ============================================================
	local lmsHeader = Instance.new("TextLabel")
	lmsHeader.Name = "LMS_Header"
	lmsHeader.Size = UDim2.new(1, 0, 0, 25)
	lmsHeader.BackgroundTransparency = 1
	lmsHeader.Text = "--- MODO LMS (RONDA) ---"
	lmsHeader.TextColor3 = Color3.fromRGB(255, 255, 0)
	lmsHeader.Font = Enum.Font.FredokaOne
	lmsHeader.TextSize = 13
	lmsHeader.LayoutOrder = 1004
	lmsHeader.Parent = contentFrame

	local lmsBtn = Instance.new("TextButton")
	lmsBtn.Name = "LMS_Toggle"
	lmsBtn.Size = UDim2.new(0.95, 0, 0, 42)
	lmsBtn.TextSize = 13
	lmsBtn.Font = Enum.Font.FredokaOne
	lmsBtn.LayoutOrder = 1005
	lmsBtn.Parent = contentFrame
	Instance.new("UICorner", lmsBtn).CornerRadius = UDim.new(0, 8)
	local lmsStroke = Instance.new("UIStroke", lmsBtn)
	lmsStroke.Thickness = 1.5

	local function refreshLMSButton()
		local lmsOff = workspace:GetAttribute("DisableLMS") == true
		if lmsOff then
			lmsBtn.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
			lmsBtn.TextColor3 = Color3.fromRGB(235, 235, 235)
			lmsBtn.Text = "LMS: DESACTIVADO\n(ronda normal, sin musica LMS)"
			lmsStroke.Color = Color3.fromRGB(70, 70, 70)
		else
			lmsBtn.BackgroundColor3 = Color3.fromRGB(35, 150, 85)
			lmsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			lmsBtn.Text = "LMS: ACTIVADO\n(con musica y bonus de vida)"
			lmsStroke.Color = Color3.fromRGB(15, 90, 45)
		end
	end

	refreshLMSButton()
	workspace:GetAttributeChangedSignal("DisableLMS"):Connect(refreshLMSButton)

	lmsBtn.MouseButton1Click:Connect(function()
		-- flash visual (mismo feel que el resto del menu)
		local resetColor = lmsBtn.BackgroundColor3
		lmsBtn.BackgroundColor3 = Color3.fromRGB(90, 90, 220)
		TweenService:Create(lmsBtn, TweenInfo.new(0.3), {BackgroundColor3 = resetColor}):Play()

		variantRemote:FireServer("LMS_TOGGLE")

		-- Persistir la preferencia en la nube cuando el servidor confirme
		-- (espera la replicacion del atributo hasta 1 s; si tarda mas, guarda
		-- el estado actual, que en el peor caso es el mismo de antes).
		local estadoAntes = workspace:GetAttribute("DisableLMS") == true
		task.spawn(function()
			local t0 = os.clock()
			while os.clock() - t0 < 1 do
				if (workspace:GetAttribute("DisableLMS") == true) ~= estadoAntes then break end
				task.wait(0.05)
			end
			saveConfigEvent:FireServer("AmySkinGui_LMSOff", workspace:GetAttribute("DisableLMS") == true)
		end)
	end)

	-- Re-aplicar la preferencia guardada al entrar (solo desactiva, nunca
	-- activa): si apagaste el LMS y el servidor se reinicio, queda apagado
	-- mientras estes conectada. En Studio no molesta: ahi DisableLMS ya
	-- nace en true (auto-off de pruebas).
	if cloudData["AmySkinGui_LMSOff"] == true and workspace:GetAttribute("DisableLMS") ~= true then
		variantRemote:FireServer("LMS_TOGGLE")
	end
end

loadVariants()