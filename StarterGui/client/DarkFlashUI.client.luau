--!strict
-- StarterGui/client/DarkFlashUI.client.luau
-- Habilidad Separada, Creada como Overlay Visual Test y Disparador Propio.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

-- [NUEVA RESTRICCIÓN DE AUTORIZACIÓN] --
if LocalPlayer.Name ~= "SonicTheHedgehog_Dm0" and not game:GetService("RunService"):IsStudio() then
	script:Destroy()
	return
end


-- Ubicar Puentes remotos.  Asumiremos de un inicio tardio a un render asincronico natural
local remotes = ReplicatedStorage:WaitForChild("remotes", 25)
local darkFlashEvent = remotes:WaitForChild("DarkFlashTest", 10)

-- Utilizamos tu Data Storage de manera Externa solo a animaciones. Evita bugs a lo habitual
local dataModuleScript = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("client"):WaitForChild("dataStorage")
local dataStorage = require(dataModuleScript) 

-- == COOLDOWNS INDIVIDUAL == --
local D_FLASH_COOLDOWN = 18 
local coolingDown = false

-- == EL MENÚ PRUEBA REUBICABLE UI GUI == --
local gui = Instance.new("ScreenGui")
gui.Name = "TestingCustomDarkFlashHUD"
gui.ResetOnSpawn = false 
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local castBtn = Instance.new("TextButton")
castBtn.Name = "ButtonP"
castBtn.Size = UDim2.new(0, 90, 0, 90)
castBtn.Position = UDim2.new(1, -120, 0.4, 0) -- Colocado centro Derecho
castBtn.BackgroundColor3 = Color3.fromRGB(30, 5, 45)
castBtn.Text = "  [P] \nDark \nFlash "
castBtn.TextColor3 = Color3.fromRGB(150, 100, 255)
castBtn.Font = Enum.Font.FredokaOne
castBtn.TextSize = 17
castBtn.AutoButtonColor = false
castBtn.Parent = gui

Instance.new("UICorner", castBtn).CornerRadius = UDim.new(0, 12)
local strk = Instance.new("UIStroke", castBtn)
strk.Thickness = 2
strk.Color = Color3.fromRGB(200, 50, 255)


-- Dispara Logica Pidiendo Cargar Track Real del TD pero independientemente gestionada aqui sin corrupir ActionList. 
local function ExecuteDarkFlash()
	if coolingDown then return end

	local char = LocalPlayer.Character
	if not char or char:HasTag("dead") or char:HasTag("downed") or char:HasTag("stunned") then return end
	if char:HasTag("exe") or char:HasTag("selecting") then return end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end

	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)

	-- Animacion (Usa base Knuckles Data del Core de juego si halla sino frena) 
	local animID = dataStorage.requestAsset("abilityAnimations", "knucklesPunch")
	if animID then
		local animInstance = Instance.new("Animation")
		animInstance.AnimationId = "rbxassetid://" .. tostring(animID)
		local t = animator:LoadAnimation(animInstance)
		t:Play(0.1, nil, 1.4) 
	end

	coolingDown = true
	castBtn.BackgroundColor3 = Color3.fromRGB(10, 10, 10)

	-- Invoca al Master File Paralelo de Atack de Flash (el que hiciste antes Servidor)!
	darkFlashEvent:FireServer()

	-- Ciclo Test Custom Para GUI Timer "Visual Reloj". (Cooldown local por Test visual) 
	task.spawn(function()
		local dur = D_FLASH_COOLDOWN
		while dur > 0 do
			castBtn.Text = string.format("%.1fs", dur)
			task.wait(0.1)
			dur -= 0.1
		end

		-- Finalizacion enfriada Restora normal estado! 
		coolingDown = false
		castBtn.BackgroundColor3 = Color3.fromRGB(30, 5, 45)
		castBtn.Text = "  [P] \nDark \nFlash "

		TweenService:Create(castBtn, TweenInfo.new(0.3, Enum.EasingStyle.Bounce), {Size = UDim2.new(0, 100, 0, 100)}):Play()
		task.wait(0.3)
		TweenService:Create(castBtn, TweenInfo.new(0.3), {Size = UDim2.new(0, 90, 0, 90)}):Play()
	end)
end

-- DETECTOR TECLA & MOUSE CUALQUIERA DEL BOTÓN.
UserInputService.InputBegan:Connect(function(input, gpsProcess)
	if gpsProcess then return end
	if input.KeyCode == Enum.KeyCode.P then
		ExecuteDarkFlash()
	end
end)

-- Tap tactil de Prueba o Clics del mouse si quieres desde Celular, Xbox Pointer Mouse!.
castBtn.MouseButton1Click:Connect(ExecuteDarkFlash)