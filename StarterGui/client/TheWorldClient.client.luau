-- [FILE: TheWorldClient.client.luau]
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("remotes")
local timeStopRemote = remotes:WaitForChild("TheWorldRemote")

-- [NUEVO] CONFIGURACIÓN DE ANIMACIÓN
local ZA_WARUDO_ANIM_ID = "rbxassetid://89611855781597" -- <- PON TU ID AQUÍ
local ZA_WARUDO_ANIM_SPEED = 1.0 -- <- AJUSTA LA VELOCIDAD AQUÍ (1.0 es normal, 0.5 es lento, 2.0 es rápido)

local debounce = false
local isTimeStoppedClient = false
local lastCastTime = 0
local COOLDOWN = 20

local activeBubble = nil
local currentCasterHighlight = nil
local casterAnimTrack = nil

local cc = Lighting:FindFirstChild("ZaWarudoCC") or Instance.new("ColorCorrectionEffect")
cc.Name = "ZaWarudoCC"
cc.Parent = Lighting

local SoundService = game:GetService("SoundService")
local sfxGroup = SoundService:FindFirstChild("soundEffects")

local stopSfx = workspace:FindFirstChild("ZaWarudoStop") or Instance.new("Sound")
stopSfx.Name = "ZaWarudoStop"
stopSfx.SoundId = "rbxassetid://85157490736820"
stopSfx.Volume = 5
stopSfx.SoundGroup = sfxGroup -- Se enlaza al volumen del juego
stopSfx.Parent = workspace

local tickSfx = workspace:FindFirstChild("ZaWarudoTick") or Instance.new("Sound")
tickSfx.Name = "ZaWarudoTick"
tickSfx.SoundId = "rbxassetid://87015034430808"
tickSfx.Volume = 1
tickSfx.Looped = true
tickSfx.SoundGroup = sfxGroup -- Se enlaza al volumen del juego
tickSfx.Parent = workspace

local resumeSfx = workspace:FindFirstChild("ZaWarudoResume") or Instance.new("Sound")
resumeSfx.Name = "ZaWarudoResume"
resumeSfx.SoundId = "rbxassetid://108352964103276"
resumeSfx.Volume = 4
resumeSfx.SoundGroup = sfxGroup -- Se enlaza al volumen del juego
resumeSfx.Parent = workspace

-- [AMY PRIME · Task 29] Audios de intro de la dueña. NO reemplazan el
-- sonido del tiempo detenido: al usar la detección de tiempo con Amy
-- Prime suena PRIMERO uno de estos 2 (al azar, elegido por el servidor
-- para que todos escuchen el mismo) y 0.5s después llega el "Stop" con
-- su sonido ORIGINAL (ZaWarudoStop) y todo el efecto de tiempo detenido.
local primeStopA = workspace:FindFirstChild("ZaWarudoPrimeA") or Instance.new("Sound")
primeStopA.Name = "ZaWarudoPrimeA"
primeStopA.SoundId = "rbxassetid://87709867658484"
primeStopA.Volume = 5
primeStopA.SoundGroup = sfxGroup -- Se enlaza al volumen del juego
primeStopA.Parent = workspace

local primeStopB = workspace:FindFirstChild("ZaWarudoPrimeB") or Instance.new("Sound")
primeStopB.Name = "ZaWarudoPrimeB"
primeStopB.SoundId = "rbxassetid://127487722322499"
primeStopB.Volume = 5
primeStopB.SoundGroup = sfxGroup -- Se enlaza al volumen del juego
primeStopB.Parent = workspace

local PRIME_INTRO_SOUNDS = { primeStopA, primeStopB }


local function playBubbleEffect(originPos, casterChar)
	if activeBubble then activeBubble:Destroy() end
	if currentCasterHighlight then currentCasterHighlight:Destroy() end

	if casterChar then
		currentCasterHighlight = Instance.new("Highlight")
		currentCasterHighlight.Name = "ZaWarudoCasterAura"
		currentCasterHighlight.FillColor = Color3.fromRGB(255, 105, 180)
		currentCasterHighlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		currentCasterHighlight.FillTransparency = 0.5
		currentCasterHighlight.OutlineTransparency = 0
		currentCasterHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		currentCasterHighlight.Parent = casterChar
	end

	activeBubble = Instance.new("Part")
	activeBubble.Shape = Enum.PartType.Ball
	activeBubble.Material = Enum.Material.ForceField
	activeBubble.Color = Color3.new(2.5, 5.0, 5.0) 
	activeBubble.Size = Vector3.new(1, 1, 1)
	activeBubble.Anchored = true
	activeBubble.CanCollide = false
	activeBubble.CanQuery = false
	activeBubble.CanTouch = false
	activeBubble.Position = originPos
	activeBubble.Parent = workspace

	local bubbleHighlight = Instance.new("Highlight")
	bubbleHighlight.FillTransparency = 1
	bubbleHighlight.OutlineColor = Color3.fromRGB(0, 255, 255)
	bubbleHighlight.OutlineTransparency = 0
	bubbleHighlight.Parent = activeBubble

	local expandInfo = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	local retractInfo = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In)

	local expandTween = TweenService:Create(activeBubble, expandInfo, {Size = Vector3.new(2500, 2500, 2500)})
	local retractTween = TweenService:Create(activeBubble, retractInfo, {Size = Vector3.new(0, 0, 0)})

	cc.Saturation = -1
	cc.Contrast = 1.5
	cc.TintColor = Color3.fromRGB(0, 255, 255)
	TweenService:Create(cc, TweenInfo.new(1.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
		Contrast = 0.3,
		TintColor = Color3.fromRGB(150, 80, 255)
	}):Play()

	expandTween:Play()
	expandTween.Completed:Connect(function()
		retractTween:Play()
		retractTween.Completed:Connect(function()
			if activeBubble then activeBubble:Destroy() activeBubble = nil end
			if isTimeStoppedClient then
				tickSfx:Play()
			end
		end)
	end)
end

-- [S60 · THE WORLD TOTAL] En el cliente se pausan los sonidos LOCALES (los que
-- reproducen los LocalScripts: pasos, golpes, habilidades). El servidor ya
-- pausa los suyos. La musica sigue (salvo la opcion del panel) y los sonidos
-- de Za Warudo nunca se tocan. Si soy el caster (o Amy Prime / otro The
-- World) mis propios sonidos siguen: para mi el tiempo corre.
local clientPausedSounds: { [Sound]: boolean } = {}
local function isClientMusic(sound: Sound): boolean
	if sound.Name == "Super_Amy_Theme" then return true end
	local parent = sound.Parent
	return parent ~= nil and parent.Name == "mainSounds" and parent.Parent == SoundService
end
local function iAmImmuneToThisStop(): boolean
	if LocalPlayer:GetAttribute("IsTimeStopCaster") == true then return true end
	local char = LocalPlayer.Character
	return char ~= nil and (char:GetAttribute("IsAmyPrime") == true or char:GetAttribute("SharedStand") == "TheWorld")
end
local function pauseClientSounds()
	local stopMusic = ReplicatedStorage:GetAttribute("StandOpt_StopMusic") == true
	local immune = iAmImmuneToThisStop()
	local char = LocalPlayer.Character
	local function scan(container: Instance?)
		if not container then return end
		for _, d in ipairs(container:GetDescendants()) do
			if d:IsA("Sound") and d.IsPlaying and not clientPausedSounds[d] then
				local isZaWarudo = string.sub(d.Name, 1, 8) == "ZaWarudo"
				local mine = char ~= nil and char:IsAncestorOf(d)
				if not isZaWarudo and not (mine and immune) then
					if isClientMusic(d) and not stopMusic then continue end
					clientPausedSounds[d] = true
					d:Pause()
				end
			end
		end
	end
	pcall(scan, workspace)
	pcall(scan, SoundService)
	pcall(scan, game:GetService("StarterGui"))
end
local function resumeClientSounds()
	for sound in pairs(clientPausedSounds) do
		if sound and sound.Parent then pcall(function() sound:Play() end) end
	end
	table.clear(clientPausedSounds)
end

local function restoreColors()
	TweenService:Create(cc, TweenInfo.new(0.3), {
		Saturation = 0,
		Contrast = 0,
		TintColor = Color3.fromRGB(255, 255, 255)
	}):Play()

	if activeBubble then activeBubble:Destroy() activeBubble = nil end
	if currentCasterHighlight then currentCasterHighlight:Destroy() currentCasterHighlight = nil end
end

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end

	if input.KeyCode == Enum.KeyCode.U then
		local char = LocalPlayer.Character
		if not char then return end

		if char:GetAttribute("IsAmyPrime") then
			if not isTimeStoppedClient then
				-- INICIAR TIEMPO DETENIDO
				if tick() - lastCastTime < COOLDOWN then
					print("[The World Client] Aún en Cooldown.")
					return
				end
				lastCastTime = tick()
				debounce = true

				-- 1. Iniciar Animación Instantánea con velocidad ajustable
				local hum = char:FindFirstChildOfClass("Humanoid")
				local animator = hum and hum:FindFirstChildOfClass("Animator")
				if animator then
					local anim = Instance.new("Animation")
					anim.AnimationId = ZA_WARUDO_ANIM_ID
					casterAnimTrack = animator:LoadAnimation(anim)
					casterAnimTrack.Priority = Enum.AnimationPriority.Action4
					
					-- :Play() toma (FadeTime, Weight, Speed)
					casterAnimTrack:Play(0.1, 1, ZA_WARUDO_ANIM_SPEED) 
				end

				-- 2. Suspender en el Aire (Levitación de Anime)
				local hrp = char:FindFirstChild("HumanoidRootPart")
				if hrp then
					local floatVel = Instance.new("LinearVelocity")
					floatVel.Name = "ZaWarudoFloat"
					floatVel.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
					floatVel.MaxAxesForce = Vector3.new(100000, 100000, 100000)
					floatVel.VectorVelocity = Vector3.zero -- Lo ancla en el aire con velocidad 0
					floatVel.Parent = hrp
					
					-- Soltar al jugador después de 1.5s (cuando termina la pose)
					task.delay(1.5, function()
						if floatVel then floatVel:Destroy() end
						if casterAnimTrack then casterAnimTrack:Stop(0.2) end
					end)
				end

				-- 3. Avisar al Servidor para congelar a los demás
				timeStopRemote:FireServer("Toggle")
				task.delay(1, function() debounce = false end)

			else
				-- REANUDAR TIEMPO ANTES DE HORA
				if not debounce then
					debounce = true
					timeStopRemote:FireServer("Toggle")
					task.delay(1, function() debounce = false end)
				end
			end
		end
	end
end)

timeStopRemote.OnClientEvent:Connect(function(action, payload, casterChar)
	if action == "Stop" then
		-- [AMY PRIME] El sonido de la parada SIEMPRE es el original: la intro
		-- de la dueña (si aplica) sonó 0.5s antes vía "PrimeIntro".
		isTimeStoppedClient = true
		stopSfx:Play()
		-- [S60] sonidos locales pausados mientras dure la parada
		task.spawn(function()
			while isTimeStoppedClient do
				pauseClientSounds()
				task.wait(0.1)
			end
		end)
		
		task.delay(1, function()
			if isTimeStoppedClient then
				playBubbleEffect(payload, casterChar)
			end
		end)

	elseif action == "PrimeIntro" then
		-- [AMY PRIME] La dueña activó la detección de tiempo: suena PRIMERO su
		-- audio especial (payload = 1 o 2, elegido al azar por el servidor para
		-- que todos escuchen el mismo) y 0.5s después llega el "Stop" real con
		-- el sonido original y el efecto completo.
		local primeSfx = PRIME_INTRO_SOUNDS[payload] or PRIME_INTRO_SOUNDS[1]
		if primeSfx then primeSfx:Play() end

	elseif action == "Resume" then
		isTimeStoppedClient = false
		tickSfx:Stop()
		resumeClientSounds() -- [S60]
		resumeSfx:Play()
		restoreColors()
	end
end)

-- [AÑADIDO] Canal de comunicación para la UI externa
local twBindable = ReplicatedStorage:FindFirstChild("TheWorldBindable") or Instance.new("BindableEvent", ReplicatedStorage)
twBindable.Name = "TheWorldBindable"

twBindable.Event:Connect(function()
	local char = LocalPlayer.Character
	if not char or not char:GetAttribute("IsAmyPrime") then return end
	if not isTimeStoppedClient then
		if tick() - lastCastTime < COOLDOWN then
			return
		end
		lastCastTime = tick()
		debounce = true
		local hum = char:FindFirstChildOfClass("Humanoid")
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if animator then
			local anim = Instance.new("Animation")
			anim.AnimationId = ZA_WARUDO_ANIM_ID
			casterAnimTrack = animator:LoadAnimation(anim)
			casterAnimTrack.Priority = Enum.AnimationPriority.Action4
			casterAnimTrack:Play(0.1, 1, ZA_WARUDO_ANIM_SPEED)
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then
			local floatVel = Instance.new("LinearVelocity")
			floatVel.Name = "ZaWarudoFloat"
			floatVel.Attachment0 = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
			floatVel.MaxAxesForce = Vector3.new(100000, 100000, 100000)
			floatVel.VectorVelocity = Vector3.zero
			floatVel.Parent = hrp
			task.delay(1.5, function()
				if floatVel then floatVel:Destroy() end
				if casterAnimTrack then casterAnimTrack:Stop(0.2) end
			end)
		end
		timeStopRemote:FireServer("Toggle")
		task.delay(1, function() debounce = false end)
	else
		if not debounce then
			debounce = true
			timeStopRemote:FireServer("Toggle")
			task.delay(1, function() debounce = false end)
		end
	end
end)