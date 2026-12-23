-- [GRAB-V2] SISTEMA DE TROFEOS (grab) — rescate de la exp anterior + mejoras.
-- Servidor. Rescatado del place viejo de la dueña y adaptado a este juego:
--   · Remote en ReplicatedStorage/remotes/GrabEvent (antes: carpeta "Events").
--   · Las víctimas llevan el tag «grabbed» mientras estén capturadas: así el
--     Anti-Ragdoll del cliente las deja en paz (ya tenía la excepción) y el
--     anticheat movementGuard las exime de los límites de velocidad.
--   · Arreglos del original: track:Destroy() (no existe en AnimationTrack y
--     rompía cambiar de baile tras el primero), víctimas congeladas si Amy
--     moría/reseteaba, JumpPower restaurado de verdad, «torso» en minúscula
--     de los morphs, propiedad de red cedida a la dueña (carga sin tirones).
--   · Nuevo: emojis flotantes sobre los trofeos, PlayAllEmote (baile grupal),
--     validación servidor de víctimas y IDs, y estado push al cliente.
-- Solo la dueña (AmyRose_Dm0) puede usarlo; en Studio pasa siempre (pruebas).
--
-- [V2.1] SOLO LOBBY: el sistema se desactiva por completo durante las rondas
-- (solo queda «liberar», que siempre funciona). En cuanto una ronda arranca,
-- TODO trofeo se libera de forma síncrona (nadie entra soldado/estatua al
-- teleport) y las cartas guardadas se destruyen. Así jamás interfiere con
-- las rondas ni con otros sistemas del juego.
--
-- [V2.2] POSES POR NÚMERO: el GUI trae un campo para pegar el número de
--   cualquier emote/animación del catálogo; el cliente lo identifica solo
--   (nombre, tipo, creador) y lo aplica a todos/mano/hombros. El servidor
--   solo añade el aviso «NoTargets» cuando se pide un baile sin trofeos
--   puestos. Pausa/seguir/stop y la restauración de velocidad y demás al
--   liberar siguen intactas y cubren también estas poses.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")

-- Remote con la convención de este juego (carpeta remotes, auto-creada)
local remotes = ReplicatedStorage:FindFirstChild("remotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "remotes"
	remotes.Parent = ReplicatedStorage
end
local grabEvent = remotes:FindFirstChild("GrabEvent")
if not grabEvent then
	grabEvent = Instance.new("RemoteEvent")
	grabEvent.Name = "GrabEvent"
	grabEvent.Parent = remotes
end

local CONFIG = {
	SPECIAL_PLAYER_NAME = "AmyRose_Dm0",
	RING_COLOR = Color3.fromRGB(255, 105, 180),
	RING_SIZE = Vector3.new(6, 6, 1),
	GRAB_SOUND_ID = "rbxassetid://79489463035275",
	STORE_SOUND_ID = "rbxassetid://94001519310138",
	MAX_GRAB_DISTANCE = 12,  -- [V2] nadie agarra a distancia (anti-teleport)
	MAX_EMOTE_ID_LEN = 20,   -- [V2] tope de dígitos de un ID de animación
	MAX_EMOJI_BYTES = 24,    -- [V2] tope de bytes del emoji flotante
	POSES = {
		{ Name = "Arriba", Offset = CFrame.new(0, 4.5, 0) * CFrame.Angles(0, 0, math.rad(90)) },
		{ Name = "Frente", Offset = CFrame.new(0, 0, -3) * CFrame.Angles(0, math.rad(90), 0) },
		{ Name = "Espalda", Offset = CFrame.new(0, 1, 2) * CFrame.Angles(0, math.rad(90), 0) }
	}
}

local sessions = {}        -- [player] = { Hand, Left, Right, PoseIndex }
local activeEmotes = {}    -- [victimChar] = AnimationTrack
local persistentData = {}  -- [victimChar] = { ID, Paused } (sobre todo entre cartas)
local toggleCooldowns = {} -- [player] = os.clock()
local victimConnections = {}   -- [victimChar] = { RBXScriptConnection }
local attackerConnections = {} -- [player]    = { RBXScriptConnection }

local function getSession(player)
	if not sessions[player] then
		sessions[player] = { Hand = nil, Left = nil, Right = nil, PoseIndex = 1 }
	end
	return sessions[player]
end

-- [V2] Los morphs de este juego usan «torso»/«head» en minúscula.
local function getTorso(character)
	return character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or character:FindFirstChild("torso")
end

local function getHead(character)
	return character:FindFirstChild("Head") or character:FindFirstChild("head") or character:FindFirstChild("HumanoidRootPart")
end

local function setVictimPhysics(victimChar, state)
	local hum = victimChar:FindFirstChild("Humanoid")
	local root = victimChar:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return end

	if state == "Rigid" then
		-- [V2] Guardar el JumpPower real la primera vez (este juego lo varía
		-- por personaje); el original lo restauraba hardcodeado a 50.
		if victimChar:GetAttribute("Grab_OrigJumpPower") == nil then
			victimChar:SetAttribute("Grab_OrigJumpPower", hum.JumpPower)
		end
		hum.PlatformStand = true
		hum.AutoRotate = false
		hum.JumpPower = 0
		root.Anchored = false
	elseif state == "Trophy" then
		hum.PlatformStand = true
		hum.AutoRotate = false
		root.Anchored = true
	elseif state == "Normal" then
		hum.PlatformStand = false
		hum.AutoRotate = true
		hum.JumpPower = victimChar:GetAttribute("Grab_OrigJumpPower") or 50
		root.Anchored = false
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		task.defer(function()
			if root and root.Parent and root:CanSetNetworkOwnership() then
				root:SetNetworkOwnershipAuto()
			end
		end)
	end
end

local function setCharacterVisuals(character, isVisible, scale)
	local hum = character:FindFirstChild("Humanoid")
	if hum then
		local scales = {"BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale"}
		for _, vName in ipairs(scales) do
			local val = hum:FindFirstChild(vName)
			if val then
				local origAttr = "Orig_" .. vName
				if not character:GetAttribute(origAttr) then character:SetAttribute(origAttr, val.Value) end
				val.Value = (scale == 1) and character:GetAttribute(origAttr) or (character:GetAttribute(origAttr) * scale)
			end
		end

		local origHip = character:GetAttribute("Orig_HipHeight")
		if not origHip then
			character:SetAttribute("Orig_HipHeight", hum.HipHeight)
			origHip = hum.HipHeight
		end
		hum.HipHeight = (scale < 1) and (origHip * scale) or origHip
		hum.DisplayDistanceType = isVisible and Enum.HumanoidDisplayDistanceType.Viewer or Enum.HumanoidDisplayDistanceType.None
	end

	for _, child in ipairs(character:GetDescendants()) do
		if child:IsA("BasePart") then
			if child.Name ~= "HumanoidRootPart" and child.Name ~= "AmyCaptureRing" then
				child.Transparency = isVisible and 0 or 1
			end
			if child.Name ~= "HumanoidRootPart" then
				child.CanCollide = isVisible and (scale == 1)
			end
			child.Massless = not isVisible
		elseif child:IsA("Decal") and child.Name == "face" then
			child.Transparency = isVisible and 0 or 1
		elseif child:IsA("Accessory") then
			local handle = child:FindFirstChild("Handle")
			if handle then handle.Transparency = isVisible and 0 or 1 end
		end
	end
end

local function updateRing(victimChar, isVisible)
	local root = victimChar:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local ring = root:FindFirstChild("AmyCaptureRing")
	if isVisible then
		if not ring then
			ring = Instance.new("Part")
			ring.Name = "AmyCaptureRing"; ring.Size = Vector3.new(1, 1, 1)
			ring.Transparency = 0; ring.CanCollide = false; ring.Massless = true
			ring.Material = Enum.Material.Neon; ring.Color = CONFIG.RING_COLOR

			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.FileMesh; mesh.MeshId = "rbxassetid://3270017"; mesh.Scale = CONFIG.RING_SIZE
			mesh.Parent = ring
			ring.CFrame = root.CFrame

			local weld = Instance.new("WeldConstraint"); weld.Part0 = root; weld.Part1 = ring; weld.Parent = ring
			ring.Parent = root
		end
	else
		if ring then ring:Destroy() end
	end
end

-- [V2-NUEVO] Emoji flotante sobre la cabeza de un trofeo (nil = quitar).
local function setVictimEmoji(victimChar, emoji)
	local head = getHead(victimChar)
	if not head then return end
	local old = head:FindFirstChild("GrabEmoji")
	if old then old:Destroy() end
	if not emoji or emoji == "" then return end

	local bb = Instance.new("BillboardGui")
	bb.Name = "GrabEmoji"
	bb.Size = UDim2.new(4, 0, 3, 0)
	bb.StudsOffset = Vector3.new(0, 2.5, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 150
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = emoji
	lbl.TextScaled = true
	lbl.Font = Enum.Font.FredokaOne
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.TextStrokeTransparency = 0.2
	lbl.Parent = bb
	bb.Parent = head
end

local function stopEmote(victim)
	local track = activeEmotes[victim]
	if track then
		-- [V2-FIX] El original llamaba track:Destroy(), que NO existe en
		-- AnimationTrack: lanzaba error y partía playEmote a la mitad (no se
		-- podía cambiar de baile tras el primero). Stop(0.1) es lo correcto.
		pcall(function() track:Stop(0.1) end)
		activeEmotes[victim] = nil
	end
	persistentData[victim] = nil
end

local function playEmote(victim, assetId, startPaused)
	local hum = victim:FindFirstChild("Humanoid")
	if not hum then return end

	local animator = hum:FindFirstChild("Animator") or Instance.new("Animator", hum)
	stopEmote(victim)

	local cleanId = string.match(tostring(assetId), "%d+")
	-- [V2] Validación: sin ID o ID kilométrico = no cargar nada.
	if not cleanId or #cleanId > CONFIG.MAX_EMOTE_ID_LEN then return end

	local anim = Instance.new("Animation")
	anim.AnimationId = "rbxassetid://" .. cleanId
	local track = animator:LoadAnimation(anim)
	track.Priority = Enum.AnimationPriority.Action4
	track.Looped = true
	track:Play()

	if startPaused then track:AdjustSpeed(0) end
	activeEmotes[victim] = track
	persistentData[victim] = {ID = cleanId, Paused = startPaused or false}
end

local function applyWeld(attacker, victim, mode)
	local attRoot = attacker:FindFirstChild("HumanoidRootPart")
	local vicRoot = victim:FindFirstChild("HumanoidRootPart")
	local attTorso = getTorso(attacker)

	if not attRoot or not vicRoot then return end
	if vicRoot:FindFirstChild("GrabWeld") then vicRoot.GrabWeld:Destroy() end
	vicRoot.Anchored = true

	local session = getSession(Players:GetPlayerFromCharacter(attacker))

	-- [V2] Tag «trophyGrabbed»: Anti-Ragdoll del cliente lo respeta (deja aplicar
	-- PlatformStand) y el movementGuard lo whitelistéa mientras dure la carga.
	if not victim:HasTag("trophyGrabbed") then victim:AddTag("trophyGrabbed") end

	if mode == "Hand" then
		setVictimPhysics(victim, "Rigid")
		setCharacterVisuals(victim, true, 1)
		updateRing(victim, true)
		vicRoot.CFrame = attRoot.CFrame * CONFIG.POSES[session.PoseIndex].Offset * CFrame.Angles(0, math.rad(90), 0)
	elseif mode == "Left" or mode == "Right" then
		setVictimPhysics(victim, "Rigid")
		setCharacterVisuals(victim, true, 0.3)
		updateRing(victim, false)
		local sideOffset = (mode == "Left") and -1.3 or 1.3
		vicRoot.CFrame = (attTorso or attRoot).CFrame * CFrame.new(sideOffset, 0.8, 0.2)
	elseif mode == "Side" then
		setVictimPhysics(victim, "Rigid")
		setCharacterVisuals(victim, true, 1)
		updateRing(victim, false)
		vicRoot.CFrame = attRoot.CFrame * CFrame.new(3, 2, 0)
	elseif mode == "Backpack" then
		setVictimPhysics(victim, "Rigid")
		setCharacterVisuals(victim, false, 1)
		vicRoot.CFrame = attRoot.CFrame
	end

	local weld = Instance.new("WeldConstraint")
	weld.Name = "GrabWeld"
	weld.Part0 = (mode == "Left" or mode == "Right") and (attTorso or attRoot) or attRoot
	weld.Part1 = vicRoot
	weld.Parent = vicRoot
	vicRoot.Anchored = false

	-- [V2] Ceder la propiedad de red a la dueña: la víctima viaja fluida con
	-- ella (sin tirones/rubber-band del cliente de la víctima). Al liberar,
	-- «Normal» devuelve el auto-ownership.
	local attPlayer = Players:GetPlayerFromCharacter(attacker)
	if attPlayer then
		task.defer(function()
			if vicRoot and vicRoot.Parent and not vicRoot.Anchored then
				pcall(function()
					if vicRoot:CanSetNetworkOwnership() then
						vicRoot:SetNetworkOwnership(attPlayer)
					end
				end)
			end
		end)
	end
end

local function removeCard(player, victimName)
	local toolName = "Card: " .. victimName
	if player:FindFirstChild("Backpack") then
		for _, item in ipairs(player.Backpack:GetChildren()) do if item.Name == toolName then item:Destroy() end end
	end
	if player.Character then
		for _, item in ipairs(player.Character:GetChildren()) do if item.Name == toolName then item:Destroy() end end
	end
end

-- [V2-NUEVO] Estado push: qué lleva la dueña en cada hueco (para el menú).
local function pushStatus(player)
	local session = sessions[player]
	if not session then return end
	local function nameOf(m)
		if not m then return nil end
		local p = Players:GetPlayerFromCharacter(m)
		return p and p.DisplayName or m.Name
	end
	grabEvent:FireClient(player, "Status", {
		Hand = nameOf(session.Hand),
		Left = nameOf(session.Left),
		Right = nameOf(session.Right),
	})
end

-- === CICLO DE VIDA (Previene memory leaks y víctimas zombis) ===
local function forceReleaseSpecific(victimChar)
	for player, session in pairs(sessions) do
		local changed = false
		if session.Hand == victimChar then session.Hand = nil; changed = true end
		if session.Left == victimChar then session.Left = nil; changed = true end
		if session.Right == victimChar then session.Right = nil; changed = true end

		local toolName = "Card: " .. victimChar.Name
		local hasCard = (player:FindFirstChild("Backpack") and player.Backpack:FindFirstChild(toolName)) or (player.Character and player.Character:FindFirstChild(toolName))

		if changed or hasCard then
			removeCard(player, victimChar.Name)
			grabEvent:FireClient(player, "ForceRelease")
			pushStatus(player)
		end
	end

	if not victimChar then return end
	stopEmote(victimChar)
	setVictimPhysics(victimChar, "Normal")
	setCharacterVisuals(victimChar, true, 1)
	updateRing(victimChar, false)
	setVictimEmoji(victimChar, nil)
	victimChar:RemoveTag("trophyGrabbed")

	local root = victimChar:FindFirstChild("HumanoidRootPart")
	if root then
		if root:FindFirstChild("GrabWeld") then root.GrabWeld:Destroy() end
		root.Anchored = false
	end

	if victimConnections[victimChar] then
		for _, conn in ipairs(victimConnections[victimChar]) do conn:Disconnect() end
		victimConnections[victimChar] = nil
	end
end

local function trackVictimLifecycle(victimChar)
	if victimConnections[victimChar] then return end
	local hum = victimChar:FindFirstChild("Humanoid")
	local connections = {}

	local function clean() forceReleaseSpecific(victimChar) end
	if hum then table.insert(connections, hum.Died:Connect(clean)) end
	table.insert(connections, victimChar.AncestryChanged:Connect(function(_, parent) if not parent then clean() end end))

	local victimPlayer = Players:GetPlayerFromCharacter(victimChar)
	if victimPlayer then
		table.insert(connections, Players.PlayerRemoving:Connect(function(p) if p == victimPlayer then clean() end end))
	end
	victimConnections[victimChar] = connections
end

-- [V2-NUEVO] Si la dueña muere o respawnea con trofeos puestos, todo se
-- libera limpio. En el original las víctimas quedaban rígidas para siempre
-- (PlatformStand sin nadie que lo quitara) cuando Amy reseteaba.
local function trackAttackerLifecycle(player)
	if attackerConnections[player] then return end
	local connections = {}

	local function releaseAll()
		local session = sessions[player]
		if not session then return end
		if session.Hand then forceReleaseSpecific(session.Hand) end
		if session.Left then forceReleaseSpecific(session.Left) end
		if session.Right then forceReleaseSpecific(session.Right) end
	end

	local char = player.Character
	if char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then table.insert(connections, hum.Died:Connect(releaseAll)) end
	end
	table.insert(connections, player.CharacterAdded:Connect(releaseAll))

	table.insert(connections, Players.PlayerRemoving:Connect(function(p)
		if p == player then
			releaseAll()
			for _, c in ipairs(connections) do c:Disconnect() end
			attackerConnections[player] = nil
			sessions[player] = nil
			toggleCooldowns[player] = nil
		end
	end))
	attackerConnections[player] = connections
end
-- =============================================

-- ================== [V2.1] SOLO-LOBBY ==================
-- ¿Estamos en lobby? Tres fuentes combinadas (la más fiable gana):
--   1. rounds.inProgress()  → estado oficial del bucle de rondas.
--   2. tag «in-game»        → ya hay participantes elegidos/teleportados.
--   3. gameOver == true     → cinemática de fin de ronda (aún no es lobby).
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local rounds = nil
if serverGameFolder and serverGameFolder:FindFirstChild("rounds") then
		pcall(function() rounds = require(serverGameFolder:FindFirstChild("rounds")) end)
end
local settingsDisplay = ReplicatedStorage:FindFirstChild("settingsDisplay")
local gameOverValue = settingsDisplay and settingsDisplay:FindFirstChild("gameOver")

local function isLobbyNow()
	if rounds and rounds.inProgress() then return false end
	if #CollectionService:GetTagged("in-game") > 0 then return false end
	if gameOverValue and gameOverValue.Value == true then return false end
	return true
end

-- Liberación TOTAL al arrancar una ronda: sesiones (mano/hombros), estatuas
-- trofeo y cartas del inventario. Es idempotente: sin trofeos no hace nada.
local function roundStartCleanup()
	for _, victim in ipairs(CollectionService:GetTagged("trophyGrabbed")) do
		forceReleaseSpecific(victim)
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		local bp = plr:FindFirstChild("Backpack")
		if bp then
			for _, item in ipairs(bp:GetChildren()) do
				if item:IsA("Tool") and string.match(item.Name, "^Card: ") then item:Destroy() end
			end
		end
		if plr.Character then
			for _, item in ipairs(plr.Character:GetChildren()) do
				if item:IsA("Tool") and string.match(item.Name, "^Card: ") then item:Destroy() end
			end
		end
	end
end

-- Push del estado lobby/ronda a los clientes (la GUI se bloquea sola).
local lastPushedLobby = nil
local function pushRoundState(fuerza)
	local lobby = isLobbyNow()
	if not fuerza and lobby == lastPushedLobby then return end
	lastPushedLobby = lobby
	grabEvent:FireAllClients("RoundState", lobby)
end

-- SÍNCRONO con rounds.luau: esta señal corre DENTRO del AddTag("in-game")
-- (línea previa al teleportRandomLocation), así que los trofeos quedan
-- libres ANTES de que la ronda teletransporte a nadie. Cero arrastres.
CollectionService:GetInstanceAddedSignal("in-game"):Connect(function()
	if not isLobbyNow() then
		roundStartCleanup()
	end
	pushRoundState()
end)

CollectionService:GetInstanceRemovedSignal("in-game"):Connect(function()
	task.defer(function() pushRoundState() end)
end)

if gameOverValue then
	gameOverValue:GetPropertyChangedSignal("Value"):Connect(function()
		task.defer(function() pushRoundState() end)
	end)
end

-- Estado inicial para quien entre, y latido de respaldo (2s) por si algún
-- caso raro no dispara señales (recarga de Argon, abort de ronda, etc.).
Players.PlayerAdded:Connect(function(p)
	task.delay(2, function()
		if p.Parent then pushRoundState(true) end
	end)
end)
task.spawn(function()
	while true do
		task.wait(2)
		pushRoundState()
	end
end)
pushRoundState(true)
-- =============== FIN BLOQUE SOLO-LOBBY ===============

local function createCard(player, victimChar)
	local toolName = "Card: " .. victimChar.Name
	if player.Backpack:FindFirstChild(toolName) or (player.Character and player.Character:FindFirstChild(toolName)) then return end

	local tool = Instance.new("Tool")
	tool.Name = toolName; tool.RequiresHandle = false; tool.CanBeDropped = false
	tool.TextureId = "rbxassetid://13658235698"
	local val = Instance.new("ObjectValue"); val.Name = "VictimRef"; val.Value = victimChar; val.Parent = tool

	tool.Equipped:Connect(function()
		-- [V2.1] La ronda empezó con cartas guardadas: se destruyen al usarlas.
		if not isLobbyNow() then tool:Destroy() return end
		local session = getSession(player)
		if player.Character and not session.Hand then
			session.Hand = victimChar
			applyWeld(player.Character, victimChar, "Hand")
			local data = persistentData[victimChar]
			if data then playEmote(victimChar, data.ID, data.Paused) end

			local sound = Instance.new("Sound")
			sound.SoundId = CONFIG.STORE_SOUND_ID; sound.Parent = player.Character:FindFirstChild("HumanoidRootPart")
			if sound.Parent then sound:Play(); Debris:AddItem(sound, 2) end
			grabEvent:FireClient(player, "Equipped")
			pushStatus(player)
		end
	end)

	tool.Unequipped:Connect(function()
		local session = getSession(player)
		if session.Hand == victimChar then
			applyWeld(player.Character, victimChar, "Backpack")
			session.Hand = nil
			grabEvent:FireClient(player, "ForceRelease")
			pushStatus(player)
		end
	end)
	tool.Parent = player.Backpack
end

-- [V2] Validación de servidor de una víctima potencial: modelo vivo de un
-- jugador real (o Dummy de pruebas en Studio), a distancia legal.
local function isValidVictim(player, char, candidate)
	if typeof(candidate) ~= "Instance" then return false end
	if not candidate:IsA("Model") or not candidate.Parent then return false end
	if candidate == char then return false end

	local vHum = candidate:FindFirstChildOfClass("Humanoid")
	local vRoot = candidate:FindFirstChild("HumanoidRootPart")
	local myRoot = char:FindFirstChild("HumanoidRootPart")
	if not vHum or not vRoot or not myRoot then return false end
	if vHum.Health <= 0 then return false end

	local vPlayer = Players:GetPlayerFromCharacter(candidate)
	if not vPlayer then
		-- Dummy de pruebas con proxy (solo Studio, misma convención del juego)
		if not (RunService:IsStudio() and candidate:HasTag("Dummy")) then return false end
	end

	if (vRoot.Position - myRoot.Position).Magnitude > CONFIG.MAX_GRAB_DISTANCE then return false end
	return true
end

grabEvent.OnServerEvent:Connect(function(player, action, arg1)
	if player.Name ~= CONFIG.SPECIAL_PLAYER_NAME and not RunService:IsStudio() then return end
	local char = player.Character
	if not char then return end
	local session = getSession(player)

	-- [V2.1] SOLO LOBBY: durante las rondas no se acepta ninguna acción,
	-- salvo liberar (válvula de escape que siempre funciona).
	if not isLobbyNow() and action ~= "ReleaseItem" and action ~= "ReleaseAll" then
		grabEvent:FireClient(player, "Blocked")
		return
	end

	if action == "Grab" and arg1 then
		if isValidVictim(player, char, arg1) and not session.Hand and arg1 ~= session.Left and arg1 ~= session.Right then
			session.Hand = arg1
			trackVictimLifecycle(arg1)
			trackAttackerLifecycle(player)
			applyWeld(char, arg1, "Hand")
			local s = Instance.new("Sound"); s.SoundId = CONFIG.GRAB_SOUND_ID; s.Parent = char:FindFirstChild("HumanoidRootPart")
			if s.Parent then s:Play(); Debris:AddItem(s, 2) end
			pushStatus(player)
		end

	elseif action == "SwitchPose" then
		if session.Hand then
			session.PoseIndex = (session.PoseIndex % #CONFIG.POSES) + 1
			applyWeld(char, session.Hand, "Hand")
		end

	elseif action == "ToggleTrophy" then
		if session.Hand then
			local v = session.Hand
			if v:FindFirstChild("HumanoidRootPart") and v.HumanoidRootPart:FindFirstChild("GrabWeld") then v.HumanoidRootPart.GrabWeld:Destroy() end
			setVictimPhysics(v, "Trophy")
			session.Hand = nil
			grabEvent:FireClient(player, "ForceRelease")
			pushStatus(player)
		else
			-- [V2] El original agarraba CUALQUIER personaje anclado cerca
			-- (torturas, Requiem, spawns...). Ahora solo trofeos: tag «grabbed».
			for _, other in ipairs(Players:GetPlayers()) do
				local vChar = other.Character
				if vChar and vChar ~= char and vChar:HasTag("trophyGrabbed") and vChar:FindFirstChild("HumanoidRootPart") and vChar.HumanoidRootPart.Anchored then
					if (char.HumanoidRootPart.Position - vChar.HumanoidRootPart.Position).Magnitude < 10 then
						session.Hand = vChar
						trackVictimLifecycle(vChar)
						applyWeld(char, vChar, "Hand")
						grabEvent:FireClient(player, "Equipped")
						pushStatus(player)
						break
					end
				end
			end
		end

	elseif action == "ToggleMini" then
		if toggleCooldowns[player] and (os.clock() - toggleCooldowns[player] < 0.6) then return end
		toggleCooldowns[player] = os.clock()

		local v = session.Hand
		if not v then
			local tool = char:FindFirstChildWhichIsA("Tool")
			if tool and tool:FindFirstChild("VictimRef") then v = tool.VictimRef.Value; tool:Destroy() end
		end

		if v then
			if not session.Left then
				session.Left = v; if session.Hand == v then session.Hand = nil end
				applyWeld(char, v, "Left"); grabEvent:FireClient(player, "ForceRelease")
			elseif not session.Right then
				session.Right = v; if session.Hand == v then session.Hand = nil end
				applyWeld(char, v, "Right"); grabEvent:FireClient(player, "ForceRelease")
			end
			pushStatus(player)
		else
			if session.Right then
				session.Hand = session.Right; session.Right = nil
				applyWeld(char, session.Hand, "Hand"); grabEvent:FireClient(player, "Equipped")
			elseif session.Left then
				session.Hand = session.Left; session.Left = nil
				applyWeld(char, session.Hand, "Hand"); grabEvent:FireClient(player, "Equipped")
			end
			pushStatus(player)
		end

	elseif action == "ToggleSide" then
		if session.Hand then applyWeld(char, session.Hand, "Side") end

	elseif action == "PlayEmote" then
		if typeof(arg1) == "table" then
			-- [V2] Resolución de hueco sin ambigüedad (el original, con su
			-- and/or, resolvía "Left sin víctima" como la del hombro derecho).
			local target = nil
			if arg1.Side == "Left" then target = session.Left
			elseif arg1.Side == "Right" then target = session.Right
			else target = session.Hand end
			if target then
				playEmote(target, arg1.ID, false)
			else
				grabEvent:FireClient(player, "NoTargets") -- [V2.2] sin trofeos puestos
			end
		end

	elseif action == "PlayAllEmote" then
		-- [V2-NUEVO] Baile grupal: el mismo emote en Mano + hombro izq + der.
		local id = (typeof(arg1) == "table") and arg1.ID or arg1
		local any = false -- [V2.2]
		for _, v in ipairs({session.Hand, session.Left, session.Right}) do
			if v then playEmote(v, id, false); any = true end
		end
		if not any then grabEvent:FireClient(player, "NoTargets") end -- [V2.2]

	elseif action == "ShowEmoji" then
		-- [V2-NUEVO] Emoji flotante sobre TODOS los trofeos actuales.
		local emoji = string.gsub(tostring(arg1 or ""), "%s", "")
		if #emoji == 0 or #emoji > CONFIG.MAX_EMOJI_BYTES then return end
		for _, v in ipairs({session.Hand, session.Left, session.Right}) do
			if v then setVictimEmoji(v, emoji) end
		end

	elseif action == "ClearEmoji" then
		for _, v in ipairs({session.Hand, session.Left, session.Right}) do
			if v then setVictimEmoji(v, nil) end
		end

	elseif action == "StopEmote" then
		if session.Hand then stopEmote(session.Hand) end
		if session.Left then stopEmote(session.Left) end
		if session.Right then stopEmote(session.Right) end

	elseif action == "PauseEmote" or action == "ResumeEmote" then
		local isPause = (action == "PauseEmote")
		local list = {session.Hand, session.Left, session.Right}
		for _, v in ipairs(list) do
			if v and activeEmotes[v] then
				activeEmotes[v]:AdjustSpeed(isPause and 0 or 1)
				if persistentData[v] then persistentData[v].Paused = isPause end
			end
		end

	elseif action == "ReleaseItem" then
		if session.Hand then forceReleaseSpecific(session.Hand) end

	elseif action == "ReleaseAll" then
		if session.Hand then forceReleaseSpecific(session.Hand) end
		if session.Left then forceReleaseSpecific(session.Left) end
		if session.Right then forceReleaseSpecific(session.Right) end

	elseif action == "Store" then
		if session.Hand then
			local v = session.Hand
			applyWeld(char, v, "Backpack")
			createCard(player, v)
			session.Hand = nil
			grabEvent:FireClient(player, "ForceRelease")
			pushStatus(player)
		end

	elseif action == "Throw" then
		if session.Hand then
			local v = session.Hand
			forceReleaseSpecific(v)
			local root = v:FindFirstChild("HumanoidRootPart")
			if root then
				local vel = Instance.new("BodyVelocity"); vel.MaxForce = Vector3.new(1e6, 1e6, 1e6)
				vel.Velocity = char.HumanoidRootPart.CFrame.LookVector * 80 + Vector3.new(0, 40, 0)
				vel.Parent = root; Debris:AddItem(vel, 0.3)
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(p)
	sessions[p] = nil
	toggleCooldowns[p] = nil
end)
