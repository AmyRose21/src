-- ============================================================================
-- AmyStandManagerGUI.client.luau — [S60 · REWORK del panel de stands]
-- Panel de la dueña (AmyRose_Dm0) para prestar / quitar / reiniciar stands y
-- para configurar sus poderes (The World, King Crimson, GER). El servidor
-- (StandShareSystem) solo hace caso a la dueña; aqui la puerta es la misma.
--
--  · Se abre con K (PC) o con el boton "STANDS" (movil / tactil / mando).
--  · Se arrastra con el raton o con el dedo; se escala solo a la pantalla.
--  · Pestaña STANDS: lista de jugadores + tarjetas de stand + reclamar todos.
--  · Pestaña OPCIONES: las opciones del motor (StandPowers), guardadas por el
--    servidor en atributos StandOpt_* (este panel las lee y las cambia).
--  · GER: boton "RETROCEDER AHORA" cuando la ventana de GER esta activa.
-- ============================================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("remotes", math.huge)
local standRemote = remotes:WaitForChild("StandShareRemote", math.huge)
local getPlayersFunc = remotes:WaitForChild("GetStandPlayersList", math.huge)

local KEY_MENU = Enum.KeyCode.K
local isDebugMode = false
local selectedPlayer: Player? = nil

-- [S71 · SOLO LA DUEÑA] El panel de stands es exclusivo de AmyRose: nombre de usuario
-- o UserId (el nombre visible NO sirve: cualquiera puede ponerse "AmyRose"). Antes
-- cualquier jugador en Studio (segunda cuenta de prueba) lo abría con K, y en movil /
-- mando el botón "STANDS" aparecía para TODOS porque refreshOpenButton no consultaba
-- la puerta.
local DUENA_NAME = "AmyRose_Dm0"
local DUENA_USERID = 9052988857
local function canUsePanel(): boolean
	return LocalPlayer.Name == DUENA_NAME or LocalPlayer.UserId == DUENA_USERID
end
local panelAllowed = canUsePanel()

local STAND_COLORS = {
	["TheWorld"] = Color3.fromRGB(100, 200, 255),
	["KingCrimson"] = Color3.fromRGB(255, 50, 50),
	["GER"] = Color3.fromRGB(255, 215, 0),
	["StickyChaos"] = Color3.fromRGB(180, 50, 255),
}

-- ---------------------------------------------------------------- helpers --
local function new(className: string, props: { [string]: any }, parent: Instance?): Instance
	local inst = Instance.new(className)
	for k, v in pairs(props) do
		(inst :: any)[k] = v
	end
	inst.Parent = parent
	return inst
end

local function round(parent: Instance, radius: number)
	return new("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function button(props: { [string]: any }, parent: Instance): TextButton
	local defaults: { [string]: any } = {
		BackgroundColor3 = Color3.fromRGB(50, 50, 60),
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.FredokaOne,
		TextSize = 14,
		AutoButtonColor = true,
		Text = "",
	}
	for k, v in pairs(props) do defaults[k] = v end
	local b = new("TextButton", defaults, parent)
	round(b, 6)
	return b
end

local function device(): string
	local stats = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("stats")
	local d = stats and stats:GetAttribute("currentActiveDevice") or "computer"
	if d == "computer" and UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "mobile"
	end
	return d
end

-- ---------------------------------------------------------------- gui root --
local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("StandManagerGUI")
if old then old:Destroy() end

local gui = new("ScreenGui", { Name = "StandManagerGUI", ResetOnSpawn = false }, playerGui)
if not panelAllowed then
	-- nadie más ve nada del panel (el sonido de "recall" del stand sigue sonando para todos:
	-- ese oyente vive en este script, no en la GUI)
	gui.Enabled = false
end

local mainFrame = new("Frame", {
	Size = UDim2.fromOffset(540, 440),
	Position = UDim2.new(0.5, -270, 0.5, -220),
	BackgroundColor3 = Color3.fromRGB(15, 15, 25),
	Visible = false,
	Active = true,
}, gui)
round(mainFrame, 10)
new("UIStroke", { Color = Color3.fromRGB(255, 215, 0), Thickness = 1.5 }, mainFrame)
local uiScale = new("UIScale", { Scale = 1 }, mainFrame)

-- boton de apertura para movil / mando / tactil
local openBtn = button({
	Name = "OpenButton",
	Size = UDim2.fromOffset(92, 34),
	Position = UDim2.new(0, 10, 0, 64),
	Text = "STANDS",
	TextSize = 15,
	BackgroundColor3 = Color3.fromRGB(40, 30, 60),
	Visible = false,
}, gui)
new("UIStroke", { Color = Color3.fromRGB(255, 215, 0), Thickness = 1.5 }, openBtn)

-- ---------------------------------------------------------------- title bar --
local titleBar = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 38),
	BackgroundColor3 = Color3.fromRGB(30, 30, 40),
	Text = "  STANDS · PANEL DE AMY",
	TextColor3 = Color3.fromRGB(255, 215, 0),
	Font = Enum.Font.FredokaOne,
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
	Active = true,
}, mainFrame)
round(titleBar, 10)

local debugBtn = button({
	Size = UDim2.fromOffset(130, 24),
	Position = UDim2.new(1, -280, 0, 7),
	Text = "DEBUG EXE: OFF",
	BackgroundColor3 = Color3.fromRGB(50, 50, 50),
	TextSize = 13,
}, titleBar)

local tabStands = button({
	Size = UDim2.fromOffset(80, 24),
	Position = UDim2.new(1, -142, 0, 7),
	Text = "STANDS",
	BackgroundColor3 = Color3.fromRGB(70, 60, 20),
	TextSize = 13,
}, titleBar)
local tabOptions = button({
	Size = UDim2.fromOffset(92, 24),
	Position = UDim2.new(1, -56, 0, 7),
	Text = "OPCIONES",
	BackgroundColor3 = Color3.fromRGB(50, 50, 60),
	TextSize = 13,
}, titleBar)
local closeBtn = button({
	Size = UDim2.fromOffset(24, 24),
	Position = UDim2.new(1, -28, 0, 7),
	Text = "X",
	BackgroundColor3 = Color3.fromRGB(120, 20, 20),
	TextSize = 13,
}, titleBar)

-- ---------------------------------------------------------------- pestaña STANDS --
local standsTab = new("Frame", { Size = UDim2.new(1, -16, 1, -46), Position = UDim2.new(0, 8, 0, 42), BackgroundTransparency = 1 }, mainFrame)

new("TextLabel", {
	Size = UDim2.new(0.42, 0, 0, 18),
	Text = "JUGADORES (elige a quien prestar)",
	BackgroundTransparency = 1,
	TextColor3 = Color3.fromRGB(200, 200, 210),
	Font = Enum.Font.SourceSansBold,
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
}, standsTab)

local playerList = new("ScrollingFrame", {
	Size = UDim2.new(0.42, 0, 1, -62),
	Position = UDim2.new(0, 0, 0, 22),
	BackgroundTransparency = 1,
	ScrollBarThickness = 4,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
}, standsTab)
new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, playerList)

local standPanel = new("ScrollingFrame", {
	Size = UDim2.new(0.54, 0, 1, -62),
	Position = UDim2.new(0.46, 0, 0, 22),
	BackgroundTransparency = 1,
	ScrollBarThickness = 4,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
}, standsTab)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, standPanel)

local statusLabel = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 18),
	Position = UDim2.new(0, 0, 1, -40),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Color3.fromRGB(0, 255, 160),
	Font = Enum.Font.FredokaOne,
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
}, standsTab)

local recallBtn = button({
	Size = UDim2.new(1, 0, 0, 34),
	Position = UDim2.new(0, 0, 1, -20),
	BackgroundColor3 = Color3.fromRGB(150, 0, 0),
	Text = "RECLAMAR TODOS LOS STANDS",
	TextSize = 15,
}, standsTab)
new("UIStroke", { Color = Color3.fromRGB(255, 50, 50) }, recallBtn)

local gerRewindBtn = button({
	Size = UDim2.new(1, 0, 0, 34),
	Position = UDim2.new(0, 0, 1, -62),
	BackgroundColor3 = Color3.fromRGB(120, 90, 0),
	Text = "GER · RETROCEDER AHORA",
	TextSize = 15,
	Visible = false,
}, standsTab)

-- tarjetas de stand
local standUIs: { [string]: { btn: TextButton, ownerLabel: TextLabel, stroke: UIStroke, revokeMini: TextButton, resetMini: TextButton, layoutOrder: number } } = {}

local function createStandButton(id: string, name: string, desc: string, color: Color3, order: number)
	local btn = button({
		Size = UDim2.new(1, -6, 0, 92),
		BackgroundColor3 = Color3.fromRGB(30, 30, 40),
		LayoutOrder = order,
		Text = "",
		AutoButtonColor = false,
	}, standPanel)
	local uiStroke = new("UIStroke", { Color = color, Thickness = 1.5 }, btn)

	new("TextLabel", {
		Size = UDim2.new(1, -70, 0, 20),
		Position = UDim2.new(0, 8, 0, 5),
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = color,
		Font = Enum.Font.FredokaOne,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, btn)
	new("TextLabel", {
		Size = UDim2.new(1, -16, 0, 36),
		Position = UDim2.new(0, 8, 0, 25),
		BackgroundTransparency = 1,
		Text = desc,
		TextColor3 = Color3.fromRGB(0.8, 0.8, 0.8),
		Font = Enum.Font.SourceSans,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, btn)
	local ownerLabel = new("TextLabel", {
		Size = UDim2.new(1, -16, 0, 20),
		Position = UDim2.new(0, 8, 0, 68),
		BackgroundTransparency = 1,
		Text = "DISPONIBLE",
		TextColor3 = Color3.fromRGB(0, 255, 100),
		Font = Enum.Font.FredokaOne,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, btn)

	local revokeMini = button({
		Size = UDim2.fromOffset(26, 24),
		Position = UDim2.new(1, -60, 0, 4),
		BackgroundColor3 = Color3.fromRGB(80, 20, 20),
		Text = "QUITAR",
		TextSize = 10,
		Visible = false,
		ZIndex = 15,
	}, btn)
	local resetMini = button({
		Size = UDim2.fromOffset(26, 24),
		Position = UDim2.new(1, -30, 0, 4),
		BackgroundColor3 = Color3.fromRGB(80, 80, 20),
		Text = "CD",
		TextSize = 10,
		Visible = false,
		ZIndex = 15,
	}, btn)

	standUIs[id] = { btn = btn, ownerLabel = ownerLabel, stroke = uiStroke, revokeMini = revokeMini, resetMini = resetMini, layoutOrder = order }

	revokeMini.MouseButton1Click:Connect(function()
		standRemote:FireServer("RevokeStand", id)
	end)
	resetMini.MouseButton1Click:Connect(function()
		standRemote:FireServer("ResetCooldown", id)
	end)
	btn.MouseButton1Click:Connect(function()
		if not selectedPlayer then
			statusLabel.Text = "Elige primero un jugador de la lista"
			statusLabel.TextColor3 = Color3.fromRGB(255, 200, 80)
			return
		end
		if ReplicatedStorage:GetAttribute("StandOwner_" .. id) then
			-- ya esta prestado: el parpadeo rojo avisa
			TweenService:Create(uiStroke, TweenInfo.new(0.1), { Color = Color3.fromRGB(255, 0, 0) }):Play()
			task.delay(0.1, function()
				TweenService:Create(uiStroke, TweenInfo.new(0.3), { Color = color }):Play()
			end)
			return
		end
		TweenService:Create(btn, TweenInfo.new(0.1, Enum.EasingStyle.Bounce), { BackgroundColor3 = color }):Play()
		task.delay(0.1, function()
			TweenService:Create(btn, TweenInfo.new(0.3), { BackgroundColor3 = Color3.fromRGB(30, 30, 40) }):Play()
		end)
		statusLabel.Text = "Stand " .. name .. " prestado a " .. selectedPlayer.Name
		statusLabel.TextColor3 = Color3.fromRGB(0, 255, 160)
		standRemote:FireServer("LendStand", id, selectedPlayer)
	end)
end

createStandButton("TheWorld", "THE WORLD", "Detiene TODO por 8 s: jugadores, proyectiles, sonidos (no la musica), particulas, stuns y el tiempo de la partida.\nCD: 75 s", STAND_COLORS["TheWorld"], 1)
createStandButton("KingCrimson", "KING CRIMSON", "8 s de tiempo borrado: nadie te toca. Los golpes que recibes se ven (barra que baja, fantasma caido) pero son una ilusion: al terminar todo vuelve a como estaba.\nCD: 60 s", STAND_COLORS["KingCrimson"], 2)
createStandButton("GER", "G.E.R (RETURN TO ZERO)", "15 s de ventana. El que te ataque vuelve atras, queda aturdido y recibe el dano que iba a hacerte (ignora anti-aturdimiento e i-frames). Con la ventana activa, pulsa otra vez para RETROCEDER la partida.\nCD: 50 s", STAND_COLORS["GER"], 3)
createStandButton("StickyChaos", "STICKY CHAOS", "Portales: a un aliado, a traves de una pared, de A a B, o a un punto al azar. El EXE que los cruce queda aturdido.\nCD: 45 s", STAND_COLORS["StickyChaos"], 4)

-- ---------------------------------------------------------------- pestaña OPCIONES --
local optionsTab = new("ScrollingFrame", {
	Size = UDim2.new(1, -16, 1, -46),
	Position = UDim2.new(0, 8, 0, 42),
	BackgroundTransparency = 1,
	ScrollBarThickness = 4,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	Visible = false,
}, mainFrame)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, optionsTab)

local function sectionTitle(text: string, order: number)
	new("TextLabel", {
		Size = UDim2.new(1, -8, 0, 22),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = Color3.fromRGB(255, 215, 0),
		Font = Enum.Font.FredokaOne,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = order,
	}, optionsTab)
end

-- filas de opcion: el servidor manda (atributos StandOpt_*); el panel solo pide
local optionRows: { () -> () } = {}
local function optionRow(option: string, label: string, hint: string, order: number, kind: "bool" | "choice" | "number")
	local row = new("Frame", { Size = UDim2.new(1, -8, 0, 44), BackgroundColor3 = Color3.fromRGB(30, 30, 40), LayoutOrder = order }, optionsTab)
	round(row, 6)
	new("TextLabel", {
		Size = UDim2.new(1, -150, 0, 18),
		Position = UDim2.new(0, 8, 0, 4),
		BackgroundTransparency = 1,
		Text = label,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.FredokaOne,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	new("TextLabel", {
		Size = UDim2.new(1, -150, 0, 20),
		Position = UDim2.new(0, 8, 0, 22),
		BackgroundTransparency = 1,
		Text = hint,
		TextColor3 = Color3.fromRGB(170, 170, 180),
		Font = Enum.Font.SourceSans,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, row)
	local control = new("Frame", { Size = UDim2.fromOffset(140, 28), Position = UDim2.new(1, -146, 0, 8), BackgroundTransparency = 1 }, row)
	local current = ReplicatedStorage:GetAttribute("StandOpt_" .. option)

	if kind == "bool" then
		local toggle = button({ Size = UDim2.fromOffset(140, 28), Text = "", TextSize = 14 }, control)
		local function paint(value: boolean)
			toggle.Text = value and "SÍ" or "NO"
			toggle.BackgroundColor3 = value and Color3.fromRGB(0, 130, 60) or Color3.fromRGB(90, 30, 30)
		end
		paint(current == true)
		toggle.MouseButton1Click:Connect(function()
			-- pide lo contrario de lo que el servidor tiene ahora
			standRemote:FireServer("SetOption", option, not (ReplicatedStorage:GetAttribute("StandOpt_" .. option) == true))
		end)
		ReplicatedStorage:GetAttributeChangedSignal("StandOpt_" .. option):Connect(function()
			paint(ReplicatedStorage:GetAttribute("StandOpt_" .. option) == true)
		end)
		optionRows[#optionRows + 1] = function() paint(ReplicatedStorage:GetAttribute("StandOpt_" .. option) == true) end
	elseif kind == "choice" then
		local reflect = button({ Size = UDim2.fromOffset(68, 28), Position = UDim2.new(0, 0, 0, 0), Text = "REFLEJO", TextSize = 12 }, control)
		local fixed = button({ Size = UDim2.fromOffset(68, 28), Position = UDim2.new(1, -68, 0, 0), Text = "FIJO", TextSize = 12 }, control)
		local function paint(value: string)
			local isReflect = value ~= "fixed"
			reflect.BackgroundColor3 = isReflect and Color3.fromRGB(0, 130, 60) or Color3.fromRGB(50, 50, 60)
			fixed.BackgroundColor3 = (not isReflect) and Color3.fromRGB(0, 130, 60) or Color3.fromRGB(50, 50, 60)
		end
		paint(current or "reflect")
		reflect.MouseButton1Click:Connect(function() standRemote:FireServer("SetOption", option, "reflect") end)
		fixed.MouseButton1Click:Connect(function() standRemote:FireServer("SetOption", option, "fixed") end)
		ReplicatedStorage:GetAttributeChangedSignal("StandOpt_" .. option):Connect(function()
			paint(ReplicatedStorage:GetAttribute("StandOpt_" .. option) or "reflect")
		end)
		optionRows[#optionRows + 1] = function() paint(ReplicatedStorage:GetAttribute("StandOpt_" .. option) or "reflect") end
	elseif kind == "number" then
		local minus = button({ Size = UDim2.fromOffset(32, 28), Text = "-", TextSize = 18 }, control)
		local valueLabel = new("TextLabel", {
			Size = UDim2.fromOffset(72, 28),
			Position = UDim2.new(0, 34, 0, 0),
			BackgroundColor3 = Color3.fromRGB(20, 20, 28),
			TextColor3 = Color3.new(1, 1, 1),
			Font = Enum.Font.FredokaOne,
			TextSize = 15,
			Text = "",
		}, control)
		round(valueLabel, 6)
		local plus = button({ Size = UDim2.fromOffset(32, 28), Position = UDim2.new(1, -32, 0, 0), Text = "+", TextSize = 18 }, control)
		local function paint(value: number)
			valueLabel.Text = tostring(value) .. (string.sub(option, -7) == "Seconds" and " s" or "")
		end
		paint(current or 0)
		minus.MouseButton1Click:Connect(function()
			standRemote:FireServer("SetOption", option, (ReplicatedStorage:GetAttribute("StandOpt_" .. option) or 0) - 1)
		end)
		plus.MouseButton1Click:Connect(function()
			standRemote:FireServer("SetOption", option, (ReplicatedStorage:GetAttribute("StandOpt_" .. option) or 0) + 1)
		end)
		ReplicatedStorage:GetAttributeChangedSignal("StandOpt_" .. option):Connect(function()
			paint(ReplicatedStorage:GetAttribute("StandOpt_" .. option) or 0)
		end)
	end
end

new("TextLabel", {
	Size = UDim2.new(1, -8, 0, 60),
	BackgroundTransparency = 1,
	Text = "Las opciones se guardan en la nube y valen para todos los servidores. Solo Amy puede cambiarlas.",
	TextColor3 = Color3.fromRGB(170, 170, 180),
	Font = Enum.Font.SourceSans,
	TextSize = 13,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	LayoutOrder = 90,
}, optionsTab)

sectionTitle("THE WORLD (detencion total del tiempo)", 1)
optionRow("FreezeOwnerAsExe", "Congelarme cuando soy EXE", "Si esta en SÍ, el tiempo detenido tambien te congela cuando eres el EXE.", 2, "bool")
optionRow("StopMatchTimer", "Detener el tiempo de la partida", "El reloj de la ronda tampoco corre mientras el tiempo esta detenido.", 3, "bool")
optionRow("StopSounds", "Detener los sonidos", "Se pausan los efectos de sonido (los golpes, las habilidades).", 4, "bool")
optionRow("StopMusic", "Detener tambien la musica", "Apagado = la musica sigue sonando, como pediste.", 5, "bool")
optionRow("StopParticles", "Detener las particulas", "Las particulas del mapa y de las habilidades se quedan quietas.", 6, "bool")
optionRow("StopProjectiles", "Clavar los proyectiles", "Los proyectiles se quedan clavados donde estaban.", 7, "bool")
sectionTitle("GER · RETROCESO DEL TIEMPO", 10)
optionRow("RewindPositions", "Retroceder posiciones", "Todos vuelven a donde estaban hace los segundos elegidos.", 11, "bool")
optionRow("RewindHealth", "Retroceder barras de vida", "El dano hecho en ese lapso se deshace.", 12, "bool")
optionRow("RewindCooldowns", "Retroceder cooldowns", "Los cooldowns vuelven a como estaban (15 -> 16 -> ... -> 20).", 13, "bool")
optionRow("RewindStuns", "Retroceder stuns", "Los aturdimientos en curso vuelven a su tiempo restante de entonces.", 14, "bool")
optionRow("RewindObjects", "Retroceder proyectiles y objetos", "Los proyectiles u objetos creados despues del punto desaparecen.", 15, "bool")
optionRow("RewindSeconds", "Segundos a retroceder", "1 a 10 segundos (por defecto 5).", 16, "number")
optionRow("GerCounterMode", "Dano del contraataque", "REFLEJO: el dano que iba a hacerte el EXE (minimo 15). FIJO: el numero de abajo.", 17, "choice")
optionRow("GerCounterFixed", "Dano fijo", "Solo se usa si el modo es FIJO.", 18, "number")
optionRow("GerFullOnCounter", "El contraataque tambien retrocede", "Cada Return to Zero rebobina ademas la partida entera.", 19, "bool")
optionRow("GerFullManual", "El disparo manual hace el retroceso completo", "Pulsar otra vez la ranura de GER (o el boton) retrocede la partida.", 20, "bool")

-- ---------------------------------------------------------------- listas --
local function refreshPlayerList()
	for _, child in ipairs(playerList:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	local players = getPlayersFunc:InvokeServer(isDebugMode) or {}
	for _, pData in ipairs(players) do
		local btn = button({
			Size = UDim2.new(1, -8, 0, 36),
			BackgroundColor3 = pData.IsExe and Color3.fromRGB(60, 20, 20) or Color3.fromRGB(40, 40, 50),
			Text = "      " .. pData.Name,
			Font = Enum.Font.SourceSansBold,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, playerList)
		local charDisplay = ReplicatedStorage:FindFirstChild("displayPlayers")
		charDisplay = charDisplay and charDisplay:FindFirstChild(pData.Name)
		local charName = "sonic"
		if charDisplay and charDisplay:FindFirstChild("stats") and charDisplay.stats:FindFirstChild("character") then
			charName = charDisplay.stats.character.Value
		end
		local icon = new("ImageLabel", {
			Size = UDim2.fromOffset(24, 24),
			Position = UDim2.new(0, 5, 0.5, -12),
			BackgroundTransparency = 1,
			Image = "",
		}, btn)
		pcall(function()
			local dataStorage = require(LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("client"):WaitForChild("dataStorage"))
			icon.Image = "rbxassetid://" .. tostring(dataStorage.requestAsset("characterIcons", charName, 1) or "0")
		end)
		btn.MouseButton1Click:Connect(function()
			selectedPlayer = Players:GetPlayerByUserId(pData.UserId)
			for _, b in ipairs(playerList:GetChildren()) do
				if b:IsA("TextButton") then
					local existingStroke = b:FindFirstChildOfClass("UIStroke")
					if existingStroke then existingStroke.Transparency = 1 end
				end
			end
			local strk = btn:FindFirstChildOfClass("UIStroke")
			if not strk then strk = new("UIStroke", {}, btn) end
			strk.Color = Color3.fromRGB(0, 255, 255)
			strk.Transparency = 0
			strk.Thickness = 2
			statusLabel.Text = "Seleccionado: " .. pData.Name .. "  (toca un stand para prestarselo)"
			statusLabel.TextColor3 = Color3.fromRGB(0, 255, 160)
		end)
	end
end

local function refreshStandCards()
	for id, ui in pairs(standUIs) do
		local globalOwner = ReplicatedStorage:GetAttribute("StandOwner_" .. id)
		if globalOwner then
			local cd = ReplicatedStorage:GetAttribute("StandCD_" .. id) or 0
			local cdText = ""
			if cd > 0 then
				cdText = " | CD: " .. tostring(math.ceil(cd)) .. "s"
				ui.resetMini.Visible = true
			else
				ui.resetMini.Visible = false
			end
			ui.ownerLabel.Text = "EN USO: " .. globalOwner .. cdText
			ui.ownerLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
			ui.btn.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
			ui.revokeMini.Visible = true
		else
			ui.ownerLabel.Text = "DISPONIBLE"
			ui.ownerLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
			ui.btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
			ui.revokeMini.Visible = false
			ui.resetMini.Visible = false
		end
	end
end

local function refreshOpenButton()
	openBtn.Visible = panelAllowed and not mainFrame.Visible and (device() ~= "computer")
end

local function setVisible(visible: boolean)
	if visible and not panelAllowed then return end -- [S71] nadie más puede abrirlo
	mainFrame.Visible = visible
	refreshOpenButton()
	if visible then
		selectedPlayer = nil
		statusLabel.Text = ""
		pcall(refreshPlayerList)
		refreshStandCards()
		for _, paint in ipairs(optionRows) do paint() end
	end
end

-- pestañas
local function showTab(options: boolean)
	tabStands.BackgroundColor3 = options and Color3.fromRGB(50, 50, 60) or Color3.fromRGB(70, 60, 20)
	tabOptions.BackgroundColor3 = options and Color3.fromRGB(70, 60, 20) or Color3.fromRGB(50, 50, 60)
	standsTab.Visible = not options
	optionsTab.Visible = options
	if options then
		for _, paint in ipairs(optionRows) do paint() end
	end
end
tabStands.MouseButton1Click:Connect(function() showTab(false) end)
tabOptions.MouseButton1Click:Connect(function() showTab(true) end)
closeBtn.MouseButton1Click:Connect(function() setVisible(false) end)
openBtn.MouseButton1Click:Connect(function() setVisible(not mainFrame.Visible) end)
debugBtn.MouseButton1Click:Connect(function()
	isDebugMode = not isDebugMode
	debugBtn.Text = isDebugMode and "DEBUG EXE: ON" or "DEBUG EXE: OFF"
	debugBtn.BackgroundColor3 = isDebugMode and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(50, 50, 50)
	pcall(refreshPlayerList)
end)
recallBtn.MouseButton1Click:Connect(function()
	standRemote:FireServer("RecallAll")
	setVisible(false)
end)
gerRewindBtn.MouseButton1Click:Connect(function()
	standRemote:FireServer("FullRewind")
end)

-- escala automatica a la pantalla
local function fitScale()
	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local scale = math.clamp(math.min(viewport.X / 760, viewport.Y / 620), 0.45, 1.15)
	uiScale.Scale = scale
end
fitScale()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale)
refreshOpenButton()

-- arrastre (raton y dedo)
local dragging, dragInput, dragStart, startPos
local function beginDrag(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end
titleBar.InputBegan:Connect(beginDrag)
titleBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- K abre / cierra (solo la duena o Studio)
UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if not canUsePanel() then return end
	if input.KeyCode == KEY_MENU then
		setVisible(not mainFrame.Visible)
	end
end)

-- cierra al reaparecer
LocalPlayer.CharacterAdded:Connect(function()
	setVisible(false)
end)

-- refresco suave mientras esta abierto
task.spawn(function()
	while true do
		task.wait(0.5)
		if mainFrame.Visible then
			refreshStandCards()
			-- [S61] El boton de retroceso aparece con la ventana del stand GER
			-- activa O siendo Amy Prime (su GER propio), que es quien lo pide.
			local char = LocalPlayer.Character
			local activeGer = char and char:GetAttribute("GER_Active") == true and LocalPlayer:GetAttribute("HasStand") == "GER"
			local isPrime = char and (char:GetAttribute("IsAmyPrime") == true or LocalPlayer:GetAttribute("GlobalAmyPrime") == true)
			gerRewindBtn.Visible = activeGer == true or isPrime == true
			local myStand = LocalPlayer:GetAttribute("HasStand")
			if myStand then
				local cd = ReplicatedStorage:GetAttribute("StandCD_" .. myStand) or 0
				if statusLabel.Text == "" then
					statusLabel.Text = "Tu stand: " .. myStand .. (cd > 0 and ("  ·  CD " .. tostring(math.ceil(cd)) .. " s") or "  ·  listo")
					statusLabel.TextColor3 = Color3.fromRGB(0, 255, 160)
				end
			end
		end
	end
end)

-- refresco de la lista de jugadores cada 2 s mientras esta abierta
task.spawn(function()
	while true do
		task.wait(2)
		if mainFrame.Visible and standsTab.Visible then
			pcall(refreshPlayerList)
		end
	end
end)

standRemote.OnClientEvent:Connect(function(action)
	if action == "PlayRecallSound" then
		local sfx = Instance.new("Sound", workspace)
		sfx.SoundId = "rbxassetid://4612375233"
		sfx.Volume = 2
		local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
		if sfxGroup then sfx.SoundGroup = sfxGroup end
		sfx:Play()
		game.Debris:AddItem(sfx, 2)
	end
end)
