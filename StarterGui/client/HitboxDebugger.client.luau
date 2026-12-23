--[SYSTEM: DEBUG MODE V5 - GUI TOGGLE]
-- Ubicación: StarterPlayer -> StarterPlayerScripts -> HitboxDebugger

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui") -- Usamos PlayerGui para el botón

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Referencias HitReg
local remotes = ReplicatedStorage:WaitForChild("remotes", 10)
local hitRegRemote = remotes and remotes:WaitForChild("hitReg", 10)

-- Configuración
local IS_DEBUG_ACTIVE = false -- Empieza desactivado
local HIT_COOLDOWN = 0.2
local lastHitTimes = {}

local TARGET_PART_NAMES = {
	["hitbox"] = true,
	["spindashHitbox"] = true,
	["chargeHitbox"] = true,
	["hammerHitbox"] = true,
	["collision"] = false 
}

-- Colores
local COLOR_OFF = Color3.fromRGB(255, 50, 50)
local COLOR_ON = Color3.fromRGB(50, 255, 50)
local BOX_COLOR = BrickColor.new("Really red")
local HIT_COLOR = BrickColor.new("Lime green")

-- Almacén de cajas visuales
local activeBoxes = {}

--------------------------------------------------------------------------------
-- GUI CREATION
--------------------------------------------------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HitboxDebugGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "ToggleDebug"
toggleBtn.Size = UDim2.new(0, 150, 0, 40)
toggleBtn.Position = UDim2.new(0.5, -75, 0, 10) -- Arriba centro
toggleBtn.BackgroundColor3 = COLOR_OFF
toggleBtn.Text = "DEBUG: OFF"
toggleBtn.TextColor3 = Color3.new(1,1,1)
toggleBtn.Font = Enum.Font.SourceSansBold
toggleBtn.TextSize = 18
toggleBtn.Parent = screenGui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = toggleBtn

--------------------------------------------------------------------------------
-- LOGICA VISUALIZADOR
--------------------------------------------------------------------------------

local function updateVisualsState()
	for part, visualElements in pairs(activeBoxes) do
		if visualElements.Box then visualElements.Box.Visible = IS_DEBUG_ACTIVE end
		if visualElements.Bg then visualElements.Bg.Enabled = IS_DEBUG_ACTIVE end
	end
end

local function decoratePart(part: BasePart)
	if activeBoxes[part] then return end -- Ya registrado

	-- Caja
	local box = Instance.new("SelectionBox")
	box.Name = "DebugBox"
	box.Adornee = part
	box.LineThickness = 0.08
	box.Color = BOX_COLOR
	box.SurfaceTransparency = 0.8 
	box.Transparency = 0 
	box.SurfaceColor3 = Color3.new(1, 0, 0)
	box.Visible = IS_DEBUG_ACTIVE
	box.Parent = part

	-- Texto
	local bg = Instance.new("BillboardGui")
	bg.Name = "DebugLabel"
	bg.Adornee = part
	bg.Size = UDim2.new(0, 100, 0, 50)
	bg.StudsOffset = Vector3.new(0, 2, 0)
	bg.AlwaysOnTop = true 
	bg.Enabled = IS_DEBUG_ACTIVE
	
	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, 0, 1, 0)
	text.BackgroundTransparency = 1
	text.TextColor3 = Color3.new(1, 1, 1)
	text.TextStrokeTransparency = 0
	text.Text = part.Name
	text.Parent = bg
	bg.Parent = part
	
	activeBoxes[part] = {Box = box, Bg = bg}

	-- Evento Touch
	part.Touched:Connect(function(hit)
		if not IS_DEBUG_ACTIVE then return end -- Solo procesar si está activo

		local victim = hit.Parent
		if victim and victim:IsA("Model") and victim:FindFirstChild("Humanoid") and victim.Name ~= LocalPlayer.Name then
			
			if CollectionService:HasTag(victim, "alive") or CollectionService:HasTag(victim, "survivor") or CollectionService:HasTag(victim, "in-game") then
				
				local t = tick()
				if not lastHitTimes[victim] or (t - lastHitTimes[victim] > HIT_COOLDOWN) then
					lastHitTimes[victim] = t
					
					-- Visual Feedback
					box.Color = HIT_COLOR
					box.SurfaceColor3 = Color3.new(0, 1, 0)
					task.delay(0.15, function()
						if box then 
							box.Color = BOX_COLOR 
							box.SurfaceColor3 = Color3.new(1, 0, 0)
						end
					end)
					
					print(string.format("⚔️ [DEBUG] Hitbox '%s' tocó a '%s'. Enviando Remote...", part.Name, victim.Name))
					
					if hitRegRemote then
						hitRegRemote:FireServer(victim)
					end
				end
			end
		end
	end)
	
	-- Limpieza automática si la parte se destruye
	part.AncestryChanged:Connect(function(_, parent)
		if not parent then
			activeBoxes[part] = nil
		end
	end)
end

local function scanObj(obj)
	if obj:IsA("BasePart") and TARGET_PART_NAMES[obj.Name] then
		decoratePart(obj)
	end
end

local function setupCharacter(char)
	if not char then return end
	-- Escaneo inicial
	for _, desc in pairs(char:GetDescendants()) do
		scanObj(desc)
	end
	-- Escaneo continuo (para armas que aparecen después)
	char.DescendantAdded:Connect(function(desc)
		task.wait()
		scanObj(desc)
	end)
end

--------------------------------------------------------------------------------
-- CONTROL
--------------------------------------------------------------------------------

toggleBtn.MouseButton1Click:Connect(function()
	IS_DEBUG_ACTIVE = not IS_DEBUG_ACTIVE
	
	if IS_DEBUG_ACTIVE then
		toggleBtn.Text = "DEBUG: ON"
		toggleBtn.BackgroundColor3 = COLOR_ON
		print("✅ Debugger Activado - Visualizando Hitboxes")
		-- Re-escanear por si acaso
		if LocalPlayer.Character then setupCharacter(LocalPlayer.Character) end
	else
		toggleBtn.Text = "DEBUG: OFF"
		toggleBtn.BackgroundColor3 = COLOR_OFF
		print("❌ Debugger Desactivado")
	end
	
	updateVisualsState()
end)

-- Inicialización
if LocalPlayer.Character then
	setupCharacter(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(function(char)
	task.wait(1)
	setupCharacter(char)
end)