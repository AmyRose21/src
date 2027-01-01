-- ============================================================================
-- [THE KIT · S74 / S75 / S76] TheKitPassives — pasivas + guardian del rig (CLIENTE) ===
-- ============================================================================
-- LocalScript en StarterGui > client (misma carpeta que TheKitAnimator). Hace
-- en el cliente estas cosas que el servidor NO puede hacer:
--
--  1. HUMANOID DEL RIG NEUTRALIZADO EN EL CLIENTE (S44 de Dante). El rig de
--     The Kit trae su propio Humanoid; el morph lo pone en Physics en el
--     SERVIDOR, pero el ensamblaje (proxy + rig soldados) lo simula el
--     CLIENTE. Si el Humanoid del rig queda en Running en el cliente, su
--     fuerza de mantenerse de pie ancla en Y el ensamblaje entero y MATA EL
--     SALTO del proxy (salto pedido, estado Jumping, velY = 0). Aqui se le
--     desactivan los estados de apoyo/salto y se le fuerza Physics en el lado
--     que manda, con un guardia que lo re-fuerza si sale.
--  2. DOBLE SALTO — pasiva LEGENDARY CAPE (port de KitPassivesClient del rig,
--     fuente original en Workspace/characters/thekit/KitPassivesClient):
--     JumpRequest en el aire sin haberlo usado -> animacion de doble salto
--     (Animation del rig, capa "doubleJump" del TheKitAnimator) + impulso de
--     salto. El original hace Humanoid:ChangeState(Jumping); en el TD el
--     cooldown de salto del juego (default.luau) desactiva ese estado justo
--     despues del primer salto, asi que el impulso se aplica por velocidad
--     (AssemblyLinearVelocity.Y = JumpPower, la tecnica del rescate S44) y el
--     ChangeState se intenta encima por si el estado esta habilitado.
--     Sonidos Jump / DoubleJump del rig (HRP): el original los ponia el
--     SERVIDOR por RemoteEvent; aqui se piden por el remote "abilities"
--     ("thekitJumpSound") para que los oigan todos.
--     [S75] BUFF: el doble salto sube un 20 % MAS ALTO (velocidad de salida x
--     raiz(1.2); la altura va con el cuadrado de la velocidad).
--  3. FRAGILE — GUI DE MUERTE (port del mismo script): al llegar a 0 de vida
--     clona el ScreenGui KitDeath del rig al PlayerGui ("GAME OVER - You
--     cannot retry"), reproduce su sonido a los 0.25 s y desvanece los textos
--     a los 5 s (4 s de fundido). El rig no puede ser derribado (revives.luau).
--     [S76 · SAVE & LOAD] Si muere con un save (atributo TheKitLoadPending del
--     personaje, lo pone el servidor), el texto pasa a "PRESIONA ESPACIO PARA
--     CONTINUAR" con su cuenta atras: ESPACIO / boton A del mando / tocar la
--     pantalla piden cargar el punto ("thekitLoad"). Si no pulsa a tiempo, el
--     servidor convierte la muerte en real y la pantalla vuelve a la de siempre.
--  4. CUERPO SIN COLISION: el morph mete el cuerpo en el grupo fantasma
--     (a prueba del motor). Si el grupo no se pudo registrar, el atributo
--     TheKitBodyGhost no llega y este script hace el barrido de respaldo por
--     frame (CanCollide = false en las partes del rig, menos la hitbox).
--  5. SENTIDO (S75, pasiva nueva anti-campeo): un asesino a 60 studs o menos
--     se dibuja con CONTORNO ROJO solo si The Kit no lo tiene a la vista
--     (detras de una pared, o invisible). Es un Highlight de este cliente (como
--     el SoulSight de indicators): solo lo ve el jugador de The Kit. En cuanto
--     el asesino queda a la vista, el contorno desaparece.
--  6. GIRO RETRO (S76, estilo PursuitCore): port de KitPassivesClient del rig.
--     El original apaga Humanoid.AutoRotate y, cuando cambia la direccion de
--     movimiento, gira la raiz de golpe hacia ella (CFrame.lookAt), salvo en
--     aturdimiento. Es el cambio de frente SECO de PursuitCore (la camara del
--     TD ya giraba al personaje, pero suavizado). Se respeta el ragdoll de stun
--     y los agarres del juego, y el giro de punteria de la Pistola (TheKitAiming).
--  7. BALAS DE LOS DEMAS (S76): "thekitShotVisual" (servidor) dibuja en este
--     cliente la bala de otro The Kit desde el arma del rig que AQUI se ve.
--
-- La EXPLOSION AL MORIR (cuerpo en pedazos, S75) la hace el SERVIDOR:
-- Server/game/abilities/thekit.luau (explodeKitRig).
--
-- Todo se engancha al tag "thekit" del personaje local y encuentra el hijo
-- "TheKitRig" sin pegar nada dentro del rig (leccion S47 de Dante).
-- ============================================================================

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local BUILD = "S77"
local PREFIX = "[THEKIT-PASSIVES]"
local RIG_CHILD = "TheKitRig"
local TAG = "thekit"
local RIG_WAIT_SECONDS = 45
-- [S75] Doble salto un 20 % MAS ALTO. La altura crece con el cuadrado de la
-- velocidad de salida, asi que para un +20 % de ALTURA la velocidad se multiplica
-- por raiz(1.20) = 1.095 (multiplicarla por 1.2 daria un +44 % de altura).
local DOUBLE_JUMP_HEIGHT_BONUS = 0.20
local DOUBLE_JUMP_VELOCITY_FACTOR = math.sqrt(1 + DOUBLE_JUMP_HEIGHT_BONUS)
-- [S75] SENTIDO (anti-campeo): The Kit ve el CONTORNO ROJO de un asesino cercano
-- SOLO cuando no lo tiene a la vista: esta detras de una pared o es invisible.
local SENSE_RANGE = 60 -- studs desde The Kit hasta el asesino (edita aqui)
local SENSE_INTERVAL = 0.15 -- segundos entre escaneos
local SENSE_COLOR = Color3.fromRGB(255, 0, 0)
local SENSE_HIGHLIGHT_NAME = "KitSenseHighlight"
-- [S76 · SAVE & LOAD] pantalla de muerte con save
local CONTINUE_TEXT = "PRESIONA ESPACIO PARA CONTINUAR" -- texto mientras espera la tecla (edita aqui)
local CONTINUE_COLOR = Color3.fromRGB(255, 225, 70) -- amarillo del ChargeShot del arma
local LOAD_REQUEST_GAP = 0.4 -- s entre peticiones de carga (el servidor solo acepta una)
local LOAD_PENDING_ATTR = "TheKitLoadPending"
local LOAD_DEADLINE_ATTR = "TheKitLoadUntil"
-- [S76] palabras del texto original que dicen que no se puede reintentar (la linea que cambia)
local RETRY_WORDS = { "retry", "cannot", "can't" }
-- [S76 · GIRO RETRO] estados del juego en los que el cuerpo no se gira a mano
local ROTATION_LOCK_TAGS = { "ragdolled", "Pickup", "grabbed", "trophyGrabbed", "SilverGrabbed", "chokeGrabbed",
	"pushed", "stunned", "downed", "dead" }
local PELLET_MODULE = "TheKitPellet" -- ModuleScript hermano (StarterGui > client)
local PELLET_SPEED_NORMAL = 300 -- original: v4 = 300
local PELLET_SPEED_CHARGED = 150 -- original: v4 = 150 con la carga
local PELLET_MUZZLE_AHEAD = 1.5 -- studs que la bala adelanta al arma al nacer
local AIMING_ATTR = "TheKitAiming" -- lo pone la Pistola mientras dispara con el bloqueo de camara

-- estados del Humanoid del rig que un titere no necesita (S44 de Dante)
local RIG_PUPPET_DISABLE = {
	Enum.HumanoidStateType.Running,
	Enum.HumanoidStateType.RunningNoPhysics,
	Enum.HumanoidStateType.StrafingNoPhysics,
	Enum.HumanoidStateType.GettingUp,
	Enum.HumanoidStateType.Jumping,
	Enum.HumanoidStateType.Freefall,
	Enum.HumanoidStateType.Landed,
	Enum.HumanoidStateType.Seated,
	Enum.HumanoidStateType.Swimming,
}

-- ---------------------------------------------------------------------------
-- 1. HUMANOID DEL RIG NEUTRALIZADO EN EL CLIENTE
-- ---------------------------------------------------------------------------
local function neutralizeRigHumanoid(rigHumanoid)
	pcall(function()
		for _, rigState in ipairs(RIG_PUPPET_DISABLE) do
			rigHumanoid:SetStateEnabled(rigState, false)
		end
		rigHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
	end)
end

local function watchRigHumanoid(rig, rigHumanoid)
	neutralizeRigHumanoid(rigHumanoid)
	local lastAlert = 0
	rigHumanoid.StateChanged:Connect(function(_, newState)
		if newState ~= Enum.HumanoidStateType.Physics and rigHumanoid.Parent then
			neutralizeRigHumanoid(rigHumanoid)
			if os.clock() - lastAlert > 5 then
				lastAlert = os.clock()
				warn(PREFIX .. " el Humanoid del rig salio de Physics -> " .. tostring(newState) .. " (re-neutralizado en el cliente).")
			end
		end
	end)
end

-- ---------------------------------------------------------------------------
-- 4. CUERPO SIN COLISION (respaldo si no hay grupo fantasma)
-- ---------------------------------------------------------------------------
local function watchRigCollision(character, rig)
	local ghostGroup = character:GetAttribute("TheKitBodyGhost")
	if type(ghostGroup) == "string" and #ghostGroup > 0 then
		return -- grupo fantasma activo: el motor no puede re-activar la colision
	end
	warn(PREFIX .. " el cuerpo no llego en el grupo fantasma: barrido de respaldo por frame (CanCollide = false en el rig).")
	-- la hitbox "collision" nunca entra al barrido (debe seguir sin colision fisica
	-- pero consultable); el resto del rig se mantiene sin colision
	-- [S75] el barrido solo vale mientras el rig ES el cuerpo del personaje: si sale
	-- de el (restos de la explosion al morir, o el juego lo retira) se suelta
	local function sweep()
		if not rig.Parent or rig.Parent ~= character then
			return
		end
		for _, part in ipairs(rig:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "collision" and part.CanCollide then
				part.CanCollide = false
			end
		end
	end
	local connection
	connection = RunService.Stepped:Connect(function()
		if not rig.Parent or rig.Parent ~= character then
			connection:Disconnect()
			return
		end
		sweep()
	end)
end

-- ---------------------------------------------------------------------------
-- 6. GIRO RETRO (S76): cambio de frente seco, como en KitPassivesClient del rig
-- ---------------------------------------------------------------------------
local function isRotationLocked(character)
	for _, tagName in ipairs(ROTATION_LOCK_TAGS) do
		if character:HasTag(tagName) then
			return true
		end
	end
	return false
end

local function setupRetroRotation(character, humanoid, hrp)
	local lastDirection = Vector3.new(0, 0, 0)
	local connection
	connection = RunService.Stepped:Connect(function()
		if not character.Parent or character ~= LocalPlayer.Character then
			connection:Disconnect()
			return
		end
		-- el juego manda: ragdoll de stun, agarres, aturdimiento... o la Pistola apuntando
		if character:GetAttribute(AIMING_ATTR) == true or isRotationLocked(character) then
			lastDirection = Vector3.new(0, 0, 0)
			return
		end
		-- original: Humanoid.AutoRotate = false (el cuerpo NO gira solo y suave)
		if humanoid.AutoRotate then
			humanoid.AutoRotate = false
		end
		-- original: al cambiar MoveDirection, HRP.CFrame = CFrame.lookAt(pos, pos + direccion)
		local direction = humanoid.MoveDirection
		if direction.Magnitude > 0.05 and (direction - lastDirection).Magnitude > 0.01 then
			local flat = Vector3.new(direction.X, 0, direction.Z)
			if flat.Magnitude > 0.05 then
				lastDirection = direction
				local position = hrp.Position
				hrp.CFrame = CFrame.lookAt(position, position + flat.Unit)
			end
		end
	end)
end

-- ---------------------------------------------------------------------------
-- 2. DOBLE SALTO (Legendary Cape)
-- ---------------------------------------------------------------------------
local function setupDoubleJump(character, humanoid, hrp, rig)
	local usedDoubleJump = false     -- original: v1
	local canDoubleJump = true       -- original: v3
	local requestDebounce = false    -- original: v4
	local doubleJumpSoundSent = false
	local abilitiesRemote = ReplicatedStorage:FindFirstChild("remotes")
		and ReplicatedStorage.remotes:FindFirstChild("abilities")

	local function requestSound(kind)
		if abilitiesRemote then
			abilitiesRemote:FireServer("thekitJumpSound", kind)
		end
	end

	local function playDoubleJumpAnimation()
		-- original: track:Play(0) sobre la Animation del KitPassivesClient del rig;
		-- aqui es la capa "doubleJump" del TheKitAnimator (misma id, mismo rig)
		rig:SetAttribute("TheKitAnimOverlay", "doubleJump")
	end

	UserInputService.JumpRequest:Connect(function()
		if requestDebounce then
			return
		end
		requestDebounce = true
		task.delay(0.1, function()
			requestDebounce = false
		end)
		if humanoid.FloorMaterial == Enum.Material.Air then
			if not usedDoubleJump and canDoubleJump then
				usedDoubleJump = true
				doubleJumpSoundSent = false
				playDoubleJumpAnimation()
				-- original: Parent.Humanoid:ChangeState(Jumping). En el TD ese estado
				-- puede estar desactivado por el cooldown de salto del juego: el
				-- impulso se garantiza por velocidad (tecnica del rescate S44).
				pcall(function()
					humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
				end)
				local velocity = hrp.AssemblyLinearVelocity
				-- [S75] buff: la misma altura del salto + 20 % (velocidad x raiz(1.2))
				local jumpVelocity = humanoid.JumpPower
				if typeof(jumpVelocity) ~= "number" or jumpVelocity <= 0 then
					jumpVelocity = 60
				end
				hrp.AssemblyLinearVelocity = Vector3.new(velocity.X, jumpVelocity * DOUBLE_JUMP_VELOCITY_FACTOR, velocity.Z)
				-- si el estado Jumping no entro (desactivado), el StateChanged de abajo
				-- no salta: se pide el sonido igual
				task.delay(0.05, function()
					if not doubleJumpSoundSent then
						doubleJumpSoundSent = true
						requestSound("DoubleJump")
					end
				end)
			end
		else
			usedDoubleJump = false
			canDoubleJump = false
			task.delay(0.1, function()
				canDoubleJump = true
			end)
		end
	end)

	humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Landed then
			usedDoubleJump = false
		elseif newState == Enum.HumanoidStateType.Jumping then
			doubleJumpSoundSent = true
			if not usedDoubleJump then
				requestSound("Jump")
			else
				requestSound("DoubleJump")
			end
		end
	end)
end

-- ---------------------------------------------------------------------------
-- 3. FRAGILE — GUI DE MUERTE (KitDeath del rig) + SAVE & LOAD (S76)
-- ---------------------------------------------------------------------------
local deathGui = nil -- pantalla en pantalla: { clone, frame, mode, fadeStarted, prompt, button, countdownConn, attrConn }
local loadRequestedAt = 0
local warnedNoRetryLabel = false

local function findKitDeath(rig)
	local passives = rig:FindFirstChild("KitPassivesClient") or rig:FindFirstChild("KitPassivesClient_Original")
	return passives and passives:FindFirstChild("KitDeath")
end

local function destroyDeathGui()
	local current = deathGui
	deathGui = nil
	if not current then
		return
	end
	if current.countdownConn then
		current.countdownConn:Disconnect()
	end
	if current.attrConn then
		current.attrConn:Disconnect()
	end
	if current.clone.Parent then
		current.clone:Destroy()
	end
end

local function serverNow()
	if type(Workspace.GetServerTimeNow) == "function" then
		local ok, value = pcall(function()
			return Workspace:GetServerTimeNow()
		end)
		if ok and type(value) == "number" then
			return value
		end
	end
	return os.clock() -- respaldo (solo fuera de Roblox)
end

local function isWaitingForLoad(character)
	return character ~= nil and character:GetAttribute(LOAD_PENDING_ATTR) == true
end

-- ESPACIO / boton A / toque: pedir al servidor la carga del punto guardado
local function requestLoad(character)
	if not deathGui or deathGui.mode ~= "continue" or not isWaitingForLoad(character) then
		return
	end
	local now = os.clock()
	if now - loadRequestedAt < LOAD_REQUEST_GAP then
		return
	end
	loadRequestedAt = now
	local remotes = ReplicatedStorage:FindFirstChild("remotes")
	local abilitiesRemote = remotes and remotes:FindFirstChild("abilities")
	if abilitiesRemote then
		abilitiesRemote:FireServer("thekitLoad")
	end
end

-- aplica el modo de la pantalla: "continue" (esperando ESPACIO) o "gameOver"
local function applyDeathMode(mode, character)
	local current = deathGui
	if not current then
		return
	end
	current.mode = mode
	local frame = current.frame
	local continue = mode == "continue"
	-- 1) la linea "no puedes volver a intentarlo" del original se cambia / se restaura
	for _, label in ipairs(current.retryLabels) do
		label.Text = continue and CONTINUE_TEXT or label:GetAttribute("TheKitOriginalText")
	end
	if continue and #current.retryLabels == 0 and not warnedNoRetryLabel then
		warnedNoRetryLabel = true
		warn(PREFIX .. " KitDeath no trae ninguna linea de 'no puedes reintentar': se muestra solo el aviso de ESPACIO.")
	end
	-- 2) aviso + cuenta atras + boton (tactil / raton) solo mientras espera ESPACIO
	current.prompt.Visible = continue
	current.button.Visible = continue
	if current.countdownConn then
		current.countdownConn:Disconnect()
		current.countdownConn = nil
	end
	if continue then
		local function updateCountdown()
			local remaining = (character:GetAttribute(LOAD_DEADLINE_ATTR) or 0) - serverNow()
			local seconds = math.ceil(remaining)
			local countdown = seconds > 0 and ("(" .. seconds .. ")") or ""
			-- la linea del original ya dice "presiona ESPACIO...": abajo solo la cuenta atras
			current.prompt.Text = #current.retryLabels > 0 and countdown or (CONTINUE_TEXT .. "  " .. countdown)
		end
		updateCountdown()
		current.countdownConn = RunService.Heartbeat:Connect(function()
			if not deathGui or deathGui ~= current then
				current.countdownConn:Disconnect()
				return
			end
			updateCountdown()
		end)
		return
	end
	-- 3) sin espera (o se acabo): el fundido original de los textos (a los 5 s, en 4 s)
	if not current.fadeStarted then
		current.fadeStarted = true
		task.delay(5, function()
			if deathGui ~= current or not current.clone.Parent then
				return
			end
			for _, name in ipairs({ "T1", "T2", "T3" }) do
				local label = frame and frame:FindFirstChild(name)
				if label and label:IsA("TextLabel") then
					TweenService:Create(label, TweenInfo.new(4), { TextTransparency = 1 }):Play()
				end
			end
		end)
	end
end

-- source: la pantalla KitDeath suelta (la copia guardada por setupDeathGui) o, como
-- antes, el rig que la contiene
local function showDeathGui(source, character)
	if source and not source:IsA("ScreenGui") then
		source = findKitDeath(source)
	end
	if not source then
		return
	end
	-- original: clon al PlayerGui, sonido a los 0.25 s, textos se apagan a los 5 s en 4 s
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	if not playerGui then
		return
	end
	destroyDeathGui()
	local clone = source:Clone()
	clone.Parent = playerGui
	local frame = clone:FindFirstChild("Frame")
	local current = { clone = clone, frame = frame, mode = nil, fadeStarted = false, retryLabels = {} }
	deathGui = current
	-- las etiquetas que dicen que no se puede reintentar (su texto original se guarda)
	local function collect(parent)
		for _, child in ipairs(parent:GetDescendants()) do
			if child:IsA("TextLabel") then
				local text = string.lower(child.Text)
				for _, word in ipairs(RETRY_WORDS) do
					if string.find(text, word, 1, true) then
						child:SetAttribute("TheKitOriginalText", child.Text)
						table.insert(current.retryLabels, child)
						break
					end
				end
			end
		end
	end
	pcall(collect, clone)
	-- aviso de continuar (amarillo, abajo) y boton invisible para tactil / raton
	local prompt = Instance.new("TextLabel")
	prompt.Name = "TheKitContinue"
	prompt.AnchorPoint = Vector2.new(0.5, 0.5)
	prompt.Position = UDim2.fromScale(0.5, 0.8)
	prompt.Size = UDim2.fromScale(0.8, 0.08)
	prompt.BackgroundTransparency = 1
	prompt.Font = Enum.Font.GothamBold
	prompt.TextScaled = true
	prompt.Text = CONTINUE_TEXT
	prompt.TextColor3 = CONTINUE_COLOR
	prompt.TextStrokeTransparency = 0.2
	prompt.ZIndex = 51
	prompt.Visible = false
	local button = Instance.new("TextButton")
	button.Name = "TheKitContinueButton"
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position = UDim2.fromScale(0.5, 0.5)
	button.Size = UDim2.fromScale(1, 1)
	button.BackgroundTransparency = 1
	button.Text = ""
	button.Visible = false
	button.AutoButtonColor = false
	button.ZIndex = 50
	if frame then
		prompt.Parent = frame
		button.Parent = frame
	else
		prompt.Parent = clone
		button.Parent = clone
	end
	button.Activated:Connect(function()
		requestLoad(character)
	end)
	current.prompt = prompt
	current.button = button
	task.delay(0.25, function()
		local sound = clone:FindFirstChild("Sound")
		if clone.Parent and sound and sound:IsA("Sound") then
			sound:Play()
		end
	end)
	applyDeathMode(isWaitingForLoad(character) and "continue" or "gameOver", character)
	-- el servidor marca / desmarca la espera (muerte con save, o se acaba el plazo)
	current.attrConn = character:GetAttributeChangedSignal(LOAD_PENDING_ATTR):Connect(function()
		if deathGui == current then
			applyDeathMode(isWaitingForLoad(character) and "continue" or "gameOver", character)
		end
	end)
end

local function setupDeathGui(rig, character)
	local template = findKitDeath(rig)
	if not template then
		warn(PREFIX .. " el rig no trae KitPassivesClient.KitDeath: no se mostrara la pantalla 'GAME OVER' propia de The Kit.")
		return
	end
	-- [S77] El servidor retira el rig del personaje en el mismo instante en que la vida
	-- llega a 0 (la explosion son copias de sus piezas): se guarda una copia suelta de la
	-- pantalla para poder mostrarla aunque el rig ya no este cuando llegue la noticia
	template = template:Clone()
	local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")
	if not displayPlayers then
		return
	end
	local function watch(displayFolder)
		local health = displayFolder:FindFirstChild("health")
		if not health then
			return
		end
		health:GetPropertyChangedSignal("Value"):Connect(function()
			if health.Value > 0 then
				-- vida nueva (nueva ronda, o The Kit cargo su save): la pantalla se retira
				if deathGui then
					destroyDeathGui()
				end
				return
			end
			if deathGui then
				return -- ya esta en pantalla
			end
			if not character.Parent or character ~= LocalPlayer.Character or not character:HasTag(TAG) then
				return
			end
			showDeathGui(template, character)
		end)
	end
	local displayFolder = displayPlayers:FindFirstChild(LocalPlayer.Name)
	if displayFolder then
		watch(displayFolder)
		return
	end
	local connection
	connection = displayPlayers.ChildAdded:Connect(function(child)
		if child.Name == LocalPlayer.Name then
			connection:Disconnect()
			watch(child)
		end
	end)
end

-- ESPACIO o boton A del mando mientras la pantalla espera la carga
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode ~= Enum.KeyCode.Space and input.KeyCode ~= Enum.KeyCode.ButtonA then
		return
	end
	local character = LocalPlayer.Character
	if character and character:HasTag(TAG) then
		requestLoad(character)
	end
end)

-- ---------------------------------------------------------------------------
-- 7. BALAS DE LOS DEMAS (S76): "thekitShotVisual" del servidor
-- ---------------------------------------------------------------------------
local function setupShotVisuals()
	local remotes = ReplicatedStorage:FindFirstChild("remotes")
	local abilitiesRemote = remotes and remotes:FindFirstChild("abilities")
	local pelletModule = script.Parent and script.Parent:FindFirstChild(PELLET_MODULE)
	-- el require va protegido: un modulo de balas roto NUNCA puede tumbar este script (el doble
	-- salto, el sentido, la pantalla de muerte y el giro retro viven aqui)
	local ok, pellet = pcall(function()
		return pelletModule and require(pelletModule)
	end)
	if not abilitiesRemote then
		return
	end
	if not ok or type(pellet) ~= "table" or type(pellet.spawn) ~= "function" then
		warn(PREFIX .. " falta el modulo " .. PELLET_MODULE .. " (o no carga): los demas jugadores no veran las balas de The Kit de este cliente.")
		return
	end
	local function getMuzzle(shooterCharacter)
		local rig = shooterCharacter and shooterCharacter:FindFirstChild(RIG_CHILD)
		local weapon = rig and rig:FindFirstChild("Weapon")
		if weapon and weapon:IsA("BasePart") then
			return weapon.Position
		end
		return nil
	end
	abilitiesRemote.OnClientEvent:Connect(function(action, shooterCharacter, origin, direction, charged)
		if action ~= "thekitShotVisual" or typeof(direction) ~= "Vector3" or direction.Magnitude < 0.5 then
			return
		end
		-- solo si el tirador no soy yo (mi bala la dibuja mi propia Pistola)
		if shooterCharacter == LocalPlayer.Character then
			return
		end
		local unit = direction.Unit
		local muzzle = getMuzzle(shooterCharacter) or (typeof(origin) == "Vector3" and origin or nil)
		if not muzzle then
			return
		end
		pellet.spawn(muzzle + unit * PELLET_MUZZLE_AHEAD, unit, charged and PELLET_SPEED_CHARGED or PELLET_SPEED_NORMAL, charged == true, nil)
	end)
end

-- ---------------------------------------------------------------------------
-- 5. SENTIDO (S75, pasiva nueva anti-campeo): contorno rojo del asesino
--    cercano SOLO si esta detras de una pared o es invisible. Es un Highlight
--    creado en ESTE cliente (como el SoulSight de indicators): solo el jugador
--    de The Kit lo ve. Mismo dibujo que el sensor de Rouge (lineado rojo), pero
--    sin etiqueta ni flecha, y desaparece en cuanto el asesino queda a la vista.
-- ---------------------------------------------------------------------------
local function setupSense(character, humanoid, hrp)
	local shown = {} -- [Model del asesino] = Highlight que ESTE modulo puso
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.RespectCanCollide = true -- solo lo que es pared de verdad bloquea el rayo
	rayParams.IgnoreWater = true

	local function isInvisible(target)
		if target:HasTag("invisible") then
			return true
		end
		-- sin el tag: invisible si TODAS sus piezas de cuerpo estan al 90 % o mas transparentes
		-- (la raiz invisible, la hitbox y las partes de agarre no son cuerpo y no cuentan)
		local utility = { humanoidrootpart = true, collision = true, hitbox = true, blockhitbox = true, grabpart = true }
		local checked = 0
		for _, descendant in ipairs(target:GetDescendants()) do
			if descendant:IsA("BasePart") then -- incluye MeshPart
				local name = string.lower(descendant.Name)
				if not utility[name] then
					checked += 1
					if descendant.Transparency < 0.9 then
						return false -- hay una pieza visible
					end
				end
			end
		end
		return checked > 0
	end

	local function isOccluded(target, targetRoot, origin)
		local exclude = { character, target }
		for _, other in ipairs(Players:GetPlayers()) do
			if other.Character then
				table.insert(exclude, other.Character)
			end
		end
		for _, other in ipairs(CollectionService:GetTagged("exe")) do
			if other ~= target then
				table.insert(exclude, other)
			end
		end
		rayParams.FilterDescendantsInstances = exclude
		-- varios puntos del cuerpo: si UNO se ve, el asesino esta a la vista
		local head = target:FindFirstChild("Head") or target:FindFirstChild("head")
		local points = {
			targetRoot.Position,
			targetRoot.Position + Vector3.new(0, 1.5, 0),
			targetRoot.Position - Vector3.new(0, 1, 0),
		}
		if head and head:IsA("BasePart") then
			table.insert(points, head.Position)
		end
		local checked = 0
		for _, point in ipairs(points) do
			local delta = point - origin
			if delta.Magnitude < 0.05 then
				continue -- punto de muestra encima de The Kit: no dice nada
			end
			checked += 1
			local result = workspace:Raycast(origin, delta, rayParams)
			if not result then
				return false -- rayo limpio: se le ve
			end
			if result.Instance and result.Instance:IsDescendantOf(target) then
				return false
			end
		end
		if checked == 0 then
			return false -- sin muestras utiles (esta encima): se le considera a la vista
		end
		return true -- todos los rayos chocan con algo que no es el
	end

	local function showOutline(target)
		local highlight = shown[target]
		if highlight and highlight.Parent then
			return
		end
		highlight = Instance.new("Highlight")
		highlight.Name = SENSE_HIGHLIGHT_NAME
		highlight.FillColor = SENSE_COLOR
		highlight.OutlineColor = SENSE_COLOR
		highlight.FillTransparency = 1
		highlight.OutlineTransparency = 0
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Parent = target
		shown[target] = highlight
	end

	local function hideOutline(target)
		local highlight = shown[target]
		if highlight then
			if highlight.Parent then
				highlight:Destroy()
			end
			shown[target] = nil
		end
	end

	task.spawn(function()
		local warned = false
		while character.Parent and character == LocalPlayer.Character do
			-- [S76] muerto a la espera de cargar su save: el sentido sigue (va a continuar)
			if character:HasTag("dead") and not isWaitingForLoad(character) then
				break
			end
			local head = character:FindFirstChild("Head")
			local origin = (head and head:IsA("BasePart") and head.Position or hrp.Position) + Vector3.new(0, 0.5, 0)
			local sensed = {}
			for _, target in ipairs(CollectionService:GetTagged("exe")) do
				if target ~= character and target:IsA("Model") and target.Parent and not target:HasTag("dead") then
					local targetRoot = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
					if targetRoot and targetRoot:IsA("BasePart") and (targetRoot.Position - origin).Magnitude <= SENSE_RANGE then
						sensed[target] = true
						local ok, hidden = pcall(function()
							return isInvisible(target) or isOccluded(target, targetRoot, origin)
						end)
						if ok and hidden then
							showOutline(target)
						else
							hideOutline(target)
							if not ok and not warned then
								warned = true
								warn(PREFIX .. " sentido: fallo al comprobar un asesino: " .. tostring(hidden))
							end
						end
					end
				end
			end
			for target in pairs(shown) do
				if not sensed[target] then
					hideOutline(target)
				end
			end
			task.wait(SENSE_INTERVAL)
		end
		for target in pairs(shown) do
			hideOutline(target)
		end
	end)
end

-- ---------------------------------------------------------------------------
-- Enganche: tag "thekit" sobre el personaje local -> esperar el TheKitRig
-- ---------------------------------------------------------------------------
local function bindCharacter(character)
	if character ~= LocalPlayer.Character then
		return
	end
	local deadline = os.clock() + RIG_WAIT_SECONDS
	local function poll()
		while character.Parent and character == LocalPlayer.Character do
			local rig = character:FindFirstChild(RIG_CHILD)
			if rig and rig:IsA("Model") then
				local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local hrp = character:FindFirstChild("HumanoidRootPart")
				if rigHumanoid and humanoid and hrp then
					watchRigHumanoid(rig, rigHumanoid)
					watchRigCollision(character, rig)
					setupRetroRotation(character, humanoid, hrp)
					setupDoubleJump(character, humanoid, hrp, rig)
					setupDeathGui(rig, character)
					setupSense(character, humanoid, hrp)
					print(PREFIX .. " rig de The Kit encontrado y protegido (Humanoid del rig neutralizado en el cliente, giro retro, doble salto +20 % de altura, sentido anti-campeo, GUI de muerte con Save & Load y balas de los demas activos) · " .. BUILD)
					return
				end
			end
			if os.clock() > deadline then
				warn(PREFIX .. " el personaje es thekit pero no trae hijo '" .. RIG_CHILD .. "' tras " .. RIG_WAIT_SECONDS .. " s (el morph no adjunto el cuerpo).")
				return
			end
			task.wait(0.1)
		end
	end
	task.spawn(poll)
end

setupShotVisuals()
print(PREFIX .. " TheKitPassives " .. BUILD .. " cargado (StarterGui > client > TheKitPassives): esperando el rig de The Kit.")
LocalPlayer.CharacterAdded:Connect(function(character)
	task.defer(function()
		if character:HasTag(TAG) then
			bindCharacter(character)
		end
	end)
end)
CollectionService:GetInstanceAddedSignal(TAG):Connect(function(instance)
	if instance == LocalPlayer.Character then
		bindCharacter(instance)
	end
end)
if LocalPlayer.Character and LocalPlayer.Character:HasTag(TAG) then
	bindCharacter(LocalPlayer.Character)
end
