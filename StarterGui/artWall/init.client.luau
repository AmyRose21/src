--!strict
-- Muro convertido a Ranking de Servidor Global y en Tiempo Real

local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local rankingRemote = ReplicatedStorage:WaitForChild("remotes"):WaitForChild("UpdateGlobalRanking")

local fanart = workspace:WaitForChild("game"):WaitForChild("fanart")
local fanartGui = fanart:WaitForChild("gui")
local frame = fanartGui:WaitForChild("Frame")
local title = fanartGui:FindFirstChild("title")
local description = fanartGui:FindFirstChild("description")

local dataStorage = require(Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("client"):WaitForChild("dataStorage"))

local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

-- 1. Modificar los títulos base del muro
if title and title:IsA("TextLabel") then 
	title.Text = "GLOBAL RANKING" 
	title.TextColor3 = Color3.fromRGB(0, 255, 200)
end
if description and description:IsA("TextLabel") then 
	description.Text = "LIVE TOP SCORES" 
end

-- 2. Limpiar el Frame de basura vieja y añadir un Layout
for _, child in ipairs(frame:GetChildren()) do
	if child:IsA("GuiObject") then child:Destroy() end
end

local listLayout = Instance.new("UIListLayout")
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.Padding = UDim.new(0, 10)
listLayout.Parent = frame

-- [FIX] Añadir Padding para empujar las filas hacia abajo y que no choquen con el título
local uiPadding = Instance.new("UIPadding")
uiPadding.PaddingTop = UDim.new(0, 60) -- Baja el contenido 60 píxeles. (Puedes subir o bajar este número a tu gusto)
uiPadding.Parent = frame


-- 3. Creador de Filas 
local function createPlayerRow(rank: number, name: string, score: number, charName: string)
	local row = Instance.new("Frame")
	row.Name = "Rank_" .. rank
	row.Size = UDim2.new(0.95, 0, 0, 60)
	row.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
	row.BackgroundTransparency = 0.3
	row.BorderSizePixel = 0
	row.LayoutOrder = rank
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = row
	
	local stroke = Instance.new("UIStroke")
	stroke.Color = rank == 1 and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(60, 60, 60)
	stroke.Thickness = rank == 1 and 2 or 1.5
	stroke.Parent = row

	-- Número de Rango
	local rankLabel = Instance.new("TextLabel")
	rankLabel.Name = "RankNum"
	rankLabel.Size = UDim2.new(0, 60, 1, 0)
	rankLabel.Position = UDim2.new(0, 10, 0, 0)
	rankLabel.BackgroundTransparency = 1
	rankLabel.Text = "#" .. rank
	rankLabel.Font = Enum.Font.FredokaOne
	rankLabel.TextSize = 35
	rankLabel.TextColor3 = rank == 1 and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(200, 200, 200)
	rankLabel.TextXAlignment = Enum.TextXAlignment.Center
	rankLabel.Parent = row

	-- Icono del Personaje
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.Size = UDim2.new(0, 55, 0, 55)
	icon.Position = UDim2.new(0, 80, 0.5, 0)
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.BackgroundTransparency = 1
	
	local iconId = dataStorage.requestAsset("characterIcons", charName, 1)
	if iconId then
		icon.Image = "rbxassetid://" .. tostring(iconId)
	else
		icon.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
	end
	icon.Parent = row

	-- Nombre del Jugador
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "PlayerName"
	nameLabel.Size = UDim2.new(0.4, 0, 1, 0)
	nameLabel.Position = UDim2.new(0, 150, 0, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = name
	nameLabel.Font = Enum.Font.FredokaOne
	nameLabel.TextSize = 28
	nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = row

	-- Puntuación
	local scoreLabel = Instance.new("TextLabel")
	scoreLabel.Name = "Score"
	scoreLabel.Size = UDim2.new(0, 250, 1, 0)
	scoreLabel.Position = UDim2.new(1, -260, 0, 0)
	scoreLabel.BackgroundTransparency = 1
	scoreLabel.Text = string.format("SCORE: %05d", score)
	scoreLabel.Font = Enum.Font.FredokaOne
	scoreLabel.TextSize = 28
	scoreLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
	scoreLabel.TextXAlignment = Enum.TextXAlignment.Right
	scoreLabel.Parent = row

	return row
end

-- 4. Escuchar al Servidor y Actualizar en vivo SIN ROMPER LA UI
rankingRemote.OnClientEvent:Connect(function(leaderboardData)
	if not frame.ClipsDescendants then frame.ClipsDescendants = true end 
	
	local maxToShow = math.min(#leaderboardData, 5)
	
	-- Ocultar filas que sobren si un jugador se sale
	for _, child in ipairs(frame:GetChildren()) do
		if child:IsA("Frame") and child.Name:match("Rank_") then
			local rankNum = tonumber(child.Name:match("%d+"))
			if rankNum and rankNum > maxToShow then
				child.Visible = false
			end
		end
	end

	-- Actualizar o crear filas
	for i = 1, maxToShow do
		local pData = leaderboardData[i]
		local row = frame:FindFirstChild("Rank_" .. i)
		
		if not row then
			-- Si no existe, la creamos y hacemos una animación de aparición (Fade In)
			row = createPlayerRow(i, pData.name, pData.score, pData.bestChar)
			row.Parent = frame
			
			row.BackgroundTransparency = 1
			for _, v in ipairs(row:GetDescendants()) do
				if v:IsA("TextLabel") then v.TextTransparency = 1 end
				if v:IsA("ImageLabel") then v.ImageTransparency = 1 end
				if v:IsA("UIStroke") then v.Transparency = 1 end
			end
			
			TweenService:Create(row, tweenInfo, { BackgroundTransparency = 0.3 }):Play()
			for _, v in ipairs(row:GetDescendants()) do
				if v:IsA("TextLabel") then TweenService:Create(v, tweenInfo, {TextTransparency = 0}):Play() end
				if v:IsA("ImageLabel") then TweenService:Create(v, tweenInfo, {ImageTransparency = 0}):Play() end
				if v:IsA("UIStroke") then TweenService:Create(v, tweenInfo, {Transparency = 0}):Play() end
			end
		else
			-- [EL SECRETO] Si la fila ya existe, SOLO actualizamos el texto y la imagen (Sin lag, ni parpadeos)
			row.Visible = true
			local nameLbl = row:FindFirstChild("PlayerName")
			local scoreLbl = row:FindFirstChild("Score")
			local icon = row:FindFirstChild("Icon")
			
			if nameLbl then nameLbl.Text = pData.name end
			if scoreLbl then scoreLbl.Text = string.format("SCORE: %05d", pData.score) end
			if icon then
				local iconId = dataStorage.requestAsset("characterIcons", pData.bestChar, 1)
				icon.Image = iconId and ("rbxassetid://" .. tostring(iconId)) or "rbxasset://textures/ui/GuiImagePlaceholder.png"
			end
		end
	end
end)