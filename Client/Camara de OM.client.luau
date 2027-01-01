--!nonstrict
-- (Se mantiene el modo del original: este archivo es un parche quirúrgico
--  sobre código existente, no una reescritura. Ver cabecera de fixes.)
--==============================================================================
-- Camara de OM v6 — QoL Senior pass sobre el original (ronda 3: fix unlock) + S51/S56 PursuitCore
-- Ubicación en el Explorer: StarterPlayer/StarterPlayerScripts/Camara de OM
--                            (LocalScript)
-- (En el repo Rojo: Client/Camara de OM.client.luau)
--
-- FIXES v4 (el resto del archivo es el original intacto; v4 = v3 + ronda 3
-- de fixes de camara, basada en el diagnostico del jugador: bloquear el
-- mouse debe centrar SOLO el cursor, JAMAS mover la camara):
--   [F1] (v2) Inicializacion al activarse: el original asignaba el PITCH a
--        la X y TAMBIEN a la Y (yaw) -> giro absurdo. Ahora pitch/yaw se
--        derivan del LookVector actual.
--   [F2] (v3) AL BLOQUEAR NO SE MUEVE LA CAMARA. LockCenter teletransporta
--        el cursor al centro y ese salto llegaba como input falso en
--        InputChanged -> la camara rotaba "por cuenta propia" hacia donde
--        estaba el raton. v2 solo tragaba UN evento; el salto puede llegar
--        partido en varios eventos o medir <150 px. v3 abre una ventana de
--        0.12s que ignora TODO input de mouse tras el flanco de subida a
--        bloqueado (Ctrl o apuntado). Resultado = shift lock nativo: el
--        cursor va al centro y la camara se queda exactamente donde estaba.
--   [F2b] (v3) Bug de v2: al pausarse la OM cam (muerte/seleccion/
--        blackout/fin de ronda) el flag de flanco quedaba podrido; al
--        reanudarse con el lock aun activo habia NUEVO teletransporte sin
--        supresion -> salto. Ahora CASO 1 resetea el flag.
--   [F3] (v2) Delta de mouse > 150 px por evento se ignora (artefactos de
--        scripts peleando por el MouseBehavior).
--   [F4] (v3) El TILT usaba GetMouseDelta() sin filtro: en el frame del
--        lock esa funcion devuelve el teletransporte (solo reporta con el
--        mouse bloqueado) -> golpe de inclinacion lateral proporcional a la
--        distancia cursor->centro. Ahora vale 0 durante la ventana de
--        supresion y tiene clamp de +/-80 px fuera de ella.
--   [F5] (v3) Garantia activa: durante la ventana, la rotacion se re-afirma
--        al valor snapshot en cada frame (salvo touch: no hay cursor alli).
--   [F6] (v4) AL TERMINAR las habilidades que bloquean la camara
--        (lanzamiento del martillo, laser de Tails, zapper, orb, grapple,
--        heatWave, hechizos...) la camara se caia hacia abajo. La habilidad
--        llama deactivateShiftLock() -> MouseBehavior = Default a MITAD de
--        frame, mientras globalIsAiming sigue true (stale) hasta el
--        siguiente render step de esta camara: en ese hueco, el engine
--        libera el cursor y este salta del centro a su posicion restaurada
--        (acumulada con el movimiento fisico del raton durante TODO el
--        apuntado, tipicamente hacia abajo) -> ese delta entraba como
--        input real por la compuerta aun abierta. Ahora la misma ventana
--        de supresion 0.12s del flanco de subida se arma tambien en el
--        flanco de BAJADA: (a) watcher de MouseBehavior en el instante
--        exacto de la transicion LockCenter -> otra cosa (cubre las 17
--        llamadas a deactivateShiftLock() en 14 scripts de habilidad, sin
--        tocarlos) y (b) deteccion del flanco en el render loop. Bloquear
--        Y desbloquear JAMAS mueven la camara.
--   [F7] (v5 · S51) PURSUITCORE: CAMARA QUIETA PARA DANTE (y los siguientes
--        de PursuitCore). El origen de la orbita era la CABEZA del
--        personaje; con Dante esa cabeza es la del avatar invisible, que el
--        animator del juego anima con las animaciones de Dante -> la camara
--        subia y bajaba con cada movimiento de cabeza (temblor arriba/
--        abajo). Los TD no lo sufren (usan su pieza "head" propia). Ahora
--        los personajes de STILL_CAMERA_TAGS (dante; futuros de PursuitCore)
--        o con atributo PCStillCamera=true no exponen cabeza: la orbita
--        sale de un punto FIJO sobre la raiz (el mismo respaldo estable que
--        ya usaba el original al girar/saltar). Comprobado SIN cache: el
--        morph cambia los tags del MISMO personaje y una cache por
--        personaje devolveria la cabeza vieja tras des-morfar.
--   [F8] (v6 · S56) CAMARA QUIETA = TAMBIEN ESTABLE EN ALTURA. La duena volvio
--        a ver temblor con Dante. Con la orbita ya en la raiz, lo unico que
--        puede mover la camara es la propia raiz (el proxy fisico). Para los
--        personajes de STILL_CAMERA_TAGS la ALTURA del origen sigue a la raiz
--        con un filtro: en el suelo ignora el micro-rebote (< 0.06 studs),
--        suaviza los cambios pequenos y sigue directos los saltos de altura
--        (escalones, saltos); en el aire sigue a la raiz sin filtro. El resto
--        de personajes (TD) no cambia nada. Al activarse se imprime UNA vez
--        "[OM-CAM] camara QUIETA para <personaje>" para comprobar la instalacion.
--==============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local playerGui = player:WaitForChild("PlayerGui")
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local displayStats = ReplicatedStorage:WaitForChild("displayStats")
local omCameraValue: BoolValue? = nil
local SETTINGS = {
	Sensitivity = 0.38,
	MobileSensitivity = 1.1,
	RotationSmoothness = 0.18,
	PositionStiffness = 0.85,
	MinZoom = 1.5,
	MaxZoom = 25,
	ZoomStep = 2.5,
	AimZoom = 5,
	AimOffset = Vector2.new(3, 1.5),
	NormalOffset = Vector3.new(2.2, 1.6, 0),
	ClipCorrection = 0.5,
	CollisionSmoothOut = 0.2,
	TiltIntensity = 0.6,
	BobIntensity = 0.012,
	BobSpeed = 8,
	ToggleKey = Enum.KeyCode.LeftControl,
	-- [F8 · S56] estabilizador vertical de la camara quieta (solo PursuitCore)
	StillDeadBand = 0.06,   -- variacion de altura que se ignora del todo (en el suelo)
	StillSmooth = 0.25,     -- parte del resto que se sigue en cada frame (cambios pequenos)
	StillSnap = 0.5,        -- a partir de esta distancia sigue directo (escalones, teleport, respawn)
	-- [S72 · PENDIENTES] cortesia antes de dar por perdido el suelo: al bajar una rampa el
	-- Humanoid alterna suelo/aire un frame si y otro no; sin esta demora la camara
	-- cambia de modo (altura filtrada <-> directa) varias veces por segundo.
	StillAirGrace = 0.12,
}

-- ============================================================
-- LIMITES DE CAMARA DEFAULT DE ROBLOX (cuando OM Cam esta apagada)
-- ============================================================
-- Estos limites se aplican cuando el jugador tiene OM Cam desactivada.
-- Impiden: primera persona (ver los ojos del personaje), acercamiento excesivo,
-- y alejamiento mayor al rango permitido.
local DEFAULT_CAMERA_LIMITS = {
	MinDistance = 8,        -- Distancia minima (no puede acercarse mas que esto)
	MaxDistance = 25,       -- Distancia maxima (no puede alejarse mas que esto)
	DisableFirstPerson = true, -- Bloquear primera persona
}

local inputRotation = Vector2.new(0, 0)
local visualRotation = Vector2.new(0, 0)
local currentPos = camera.CFrame.Position
local targetZoom = 12
local currentZoom = 12
local collisionZoom = 12
local isMobile = UserInputService.TouchEnabled
local isLocked = isMobile
local rightMouseDown = false
local isOMActive = false
local globalIsAiming = false

-- [F2] Supresion del teletransporte del LockCenter: cuando el mouse pasa de
-- libre a LockCenter, el cursor salta de donde estaba al centro de la
-- pantalla y el engine emite ese salto como InputChanged con delta enorme
-- (a veces partido en varios eventos, a veces de <150 px si el cursor estaba
-- cerca del centro). Defensa a prueba de balas: ventana de 0.12s sin input
-- de mouse tras el flanco de subida + snapshot de rotacion re-afirmado.
-- prevEffectivelyLocked detecta el flanco (subida) a bloqueado.
local prevEffectivelyLocked = false
local lockSnapSuppressUntil = 0
local lockedSnapshotRotation: Vector2? = nil

-- [F6] Supresion del teletransporte del cursor en el flanco de BAJADA
-- (unlock). v3 solo suprimia el flanco de subida (libre -> LockCenter).
-- Al TERMINAR una habilidad de apuntado, su script llama
-- deactivateShiftLock() -> MouseBehavior = Default a mitad de frame,
-- mientras globalIsAiming sigue true (stale) hasta el siguiente render
-- step de esta camara: en ese hueco, el cursor saltaba del centro a su
-- posicion restaurada y ese delta gigante entraba como input legitimo ->
-- la camara caia hacia abajo al terminar el ataque (lanzamiento, laser,
-- etc). El watcher arma la MISMA ventana de supresion en el instante
-- exacto de la transicion LockCenter -> otra cosa, sea quien sea quien la
-- escriba. (El flanco detectado aqui abajo en el render loop cubre el
-- unlock que escribe esta misma camara.)
local lastKnownMouseBehavior = UserInputService.MouseBehavior
local function armUnlockSuppression()
	lockSnapSuppressUntil = os.clock() + 0.12
	lockedSnapshotRotation = inputRotation
end
UserInputService:GetPropertyChangedSignal("MouseBehavior"):Connect(function()
	local newBehavior = UserInputService.MouseBehavior
	local wasLockCenter = lastKnownMouseBehavior == Enum.MouseBehavior.LockCenter
	lastKnownMouseBehavior = newBehavior
	if wasLockCenter and newBehavior ~= Enum.MouseBehavior.LockCenter and isOMActive and (globalIsAiming or isLocked) then
		armUnlockSuppression()
	end
end)

-- ============================================================
-- REPORTAR DISPOSITIVO AL SERVIDOR (para que ajuste el default de omCamera)
-- ============================================================
-- El cliente le dice al servidor si es PC o mobile. El servidor usa esto
-- para forzar omCamera = false (mobile) u omCamera = true (PC) SOLO si el
-- jugador es nuevo (no tenia preferencia guardada en DataStore).
task.spawn(function()
	local remotes = ReplicatedStorage:WaitForChild("remotes", 10)
	if not remotes then return end
	local reportDevice = remotes:FindFirstChild("reportDevice")
	if not reportDevice then
		-- Crear el remote si no existe (fallback)
		reportDevice = Instance.new("RemoteEvent")
		reportDevice.Name = "reportDevice"
		reportDevice.Parent = remotes
	end
	-- Detectar plataforma
	local deviceStr = "pc"
	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		deviceStr = "mobile"
	elseif UserInputService.GamepadEnabled and not UserInputService.MouseEnabled then
		deviceStr = "mobile"
	end
	reportDevice:FireServer(deviceStr)
end)

-- ============================================================
-- CARGA DEL TOGGLE omCamera
-- ============================================================
task.spawn(function()
	local myStats = displayStats:WaitForChild(player.Name, 30)
	if not myStats then return end
	local mySettings = myStats:WaitForChild("settings", 10)
	if not mySettings then return end

	omCameraValue = mySettings:WaitForChild("omCamera", 15) :: BoolValue
	if omCameraValue then
		-- [FIX] Forzar true si por alguna razon cargo como nil
		if omCameraValue.Value == nil then
			omCameraValue.Value = true
		end
	end
end)

-- ============================================================
-- APLICAR LIMITES A LA CAMARA DEFAULT DE ROBLOX
-- ============================================================
-- Esta funcion se llama cada frame cuando la OM Cam esta desactivada.
-- Fuerza la distancia de la cámara default dentro de los limites permitidos.
local function applyDefaultCameraLimits()
	if camera.CameraType ~= Enum.CameraType.Custom then return end

	-- Bloquear primera persona: forzar CameraMinZoomDistance y CameraMaxZoomDistance
	-- Estas propiedades son del Player, no de la Camera.
	if DEFAULT_CAMERA_LIMITS.DisableFirstPerson then
		player.CameraMinZoomDistance = DEFAULT_CAMERA_LIMITS.MinDistance
		player.CameraMaxZoomDistance = DEFAULT_CAMERA_LIMITS.MaxDistance
	end

	-- Forzar que el zoom actual este dentro de los limites
	local currentDistance = (camera.CFrame.Position - (player.Character and player.Character.PrimaryPart and player.Character.PrimaryPart.Position or camera.CFrame.Position)).Magnitude
	if currentDistance < DEFAULT_CAMERA_LIMITS.MinDistance then
		-- Si el jugador intento entrar en primera persona, forzar vuelta a tercera persona
		player.CameraMode = Enum.CameraMode.Classic
	end
end

-- ============================================================
-- CACHÉ DE HEAD
-- ============================================================
-- [F7 · S51] Personajes PursuitCore con CAMARA QUIETA: no exponen cabeza
-- (la orbita sale de la raiz, sin seguir ningun hueso animado). Para
-- anadir a un futuro personaje de PursuitCore: pon su tag en
-- STILL_CAMERA_TAGS, o marca el atributo PCStillCamera=true en su morph.
local STILL_CAMERA_TAGS = {
	dante = true, -- [PURSUITCORE] Dante: camara quieta (no sigue la cabeza)
	thekit = true, -- [PURSUITCORE · S74] The Kit: mismo rig-proxy, camara quieta desde la raiz
}

local function isStillCameraCharacter(char: Model): boolean
	if char:GetAttribute("PCStillCamera") == true then
		return true
	end
	for tag in pairs(STILL_CAMERA_TAGS) do
		if char:HasTag(tag) then
			return true
		end
	end
	return false
end

-- [F8 · S56] altura filtrada del origen de la orbita para la camara quieta.
-- grounded: en el suelo se filtra; en el aire se sigue directo.
local stillOriginY: number? = nil
local stillReportedChar: Model? = nil
local function stillCameraHeight(rootY: number, grounded: boolean): number
	if not grounded or stillOriginY == nil then
		stillOriginY = rootY
		return rootY
	end
	local diff = rootY - stillOriginY
	local absDiff = math.abs(diff)
	if absDiff <= SETTINGS.StillDeadBand then
		-- variacion por debajo de la banda muerta: la camara no se entera
		return stillOriginY
	end
	-- [S72 · PENDIENTES] Seguimiento PROPORCIONAL, sin salto. Antes habia dos tramos:
	-- por debajo de StillSnap se seguia solo el 25 % del exceso y al llegar a 0.5 la
	-- camara saltaba de golpe a la altura real. Bajando una pendiente corriendo la raiz
	-- baja ~0.26 studs por frame: el retraso crecia hasta 0.5, saltaba, volvia a crecer...
	-- (temblor). Ahora la parte que se sigue crece de forma continua desde la banda muerta
	-- hasta StillSnap: un descenso constante da un retraso pequeno y estable, y un
	-- escalon o teleport (>= StillSnap) sigue siendo directo.
	local span = math.max(SETTINGS.StillSnap - SETTINGS.StillDeadBand, 0.01)
	local follow = math.clamp((absDiff - SETTINGS.StillDeadBand) / span, 0, 1)
	stillOriginY = stillOriginY + diff * follow
	return stillOriginY
end

-- [S72 · PENDIENTES] suelo con histeresis para la camara quieta: el aire cuenta como aire
-- solo si dura mas de StillAirGrace segundos.
local stillAirSince: number? = nil
local function isStillGrounded(midAir: boolean): boolean
	local t = os.clock()
	if not midAir then
		stillAirSince = nil
		return true
	end
	if stillAirSince == nil then
		stillAirSince = t
	end
	return (t - stillAirSince) < SETTINGS.StillAirGrace
end

local lastCharacter = nil
local cachedHead = nil

local function getActualHead(char: Model): BasePart?
	-- [F7 · S51] Comprobacion SIN cache (el morph cambia los tags del MISMO
	-- personaje: una cache devolveria la cabeza del personaje anterior).
	if isStillCameraCharacter(char) then
		return nil
	end
	if char == lastCharacter and cachedHead then
		return cachedHead
	end
	lastCharacter = char
	cachedHead = nil
	local headFolder = char:FindFirstChild("head")
	if headFolder then
		for _, descendant in ipairs(headFolder:GetDescendants()) do
			if descendant:IsA("BasePart") and descendant.Name == "head" then
				cachedHead = descendant
				break
			end
		end
	end
	if not cachedHead then
		local fallbackHead = char:FindFirstChild("Head")
		if fallbackHead and fallbackHead:IsA("BasePart") then
			cachedHead = fallbackHead
		end
	end
	return cachedHead
end

local function updateTransparency(char: Model, transparency: number)
	for _, part in pairs(char:GetChildren()) do
		if part:IsA("BasePart") then part.LocalTransparencyModifier = transparency end
	end
	local headFolder = char:FindFirstChild("head")
	if headFolder then
		for _, desc in pairs(headFolder:GetDescendants()) do
			if desc:IsA("BasePart") then desc.LocalTransparencyModifier = transparency end
		end
	end
end

-- ============================================================
-- CONDICIONES PARA QUE LA OM CAM CORRA
-- ============================================================
local function shouldRunOMCamera(): boolean
	-- Si el toggle omCamera esta explicitamente en false, desactivar OM Cam.
	if omCameraValue ~= nil and omCameraValue.Value == false then
		return false
	end

	local character = player.Character
	if not character then return false end
	local root = character:FindFirstChild("HumanoidRootPart")
	local hum = character:FindFirstChild("Humanoid")
	if not root or not hum or hum.Health <= 0 then return false end
	if not character:HasTag("morphed") then return false end
	if character:HasTag("selecting") then return false end
	if character:HasTag("dead") then return false end
	if character:HasTag("escaped") then return false end
	if settingsDisplay.gameOver.Value == true then return false end

	local gui = playerGui:FindFirstChild("gui")
	if gui then
		local hud = gui:FindFirstChild("hud")
		if hud and hud:FindFirstChild("selection") and hud.selection.Visible == true then
			return false
		end
	end

	if character:HasTag("blackout") then return false end
	return true
end

local screenGui = Instance.new("ScreenGui", playerGui)
screenGui.Name = "OM_Reticle"
screenGui.IgnoreGuiInset = true
local reticle = Instance.new("ImageLabel", screenGui)
reticle.AnchorPoint = Vector2.new(0.5, 0.5)
reticle.Position = UDim2.fromScale(0.5, 0.5)
reticle.Size = UDim2.fromOffset(8, 8)
reticle.BackgroundTransparency = 1
reticle.Image = "rbxassetid://131015651"
reticle.Visible = false

UserInputService.InputBegan:Connect(function(input, gpe)
	if input.KeyCode == SETTINGS.ToggleKey then
		isLocked = not isLocked
		return
	end
	if gpe then return end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		rightMouseDown = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		rightMouseDown = false
	end
end)

UserInputService.InputChanged:Connect(function(input, gpe)
	if gpe then return end
	if not isOMActive then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		if isLocked or rightMouseDown or globalIsAiming or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Delta
			-- [F2] Ventana de supresion tras el flanco a bloqueado: el
			-- teletransporte cursor->centro puede llegar como uno o varios
			-- MouseMovement (grandes, o pequenos si el cursor estaba cerca
			-- del centro). Se ignora TODO input de mouse dentro de la
			-- ventana. El Touch no se suprime: no hay cursor que
			-- teletransportar en movil.
			if input.UserInputType == Enum.UserInputType.MouseMovement then
				if os.clock() < lockSnapSuppressUntil then
					return
				end
				-- [F3] Delta imposible (>150 px de golpe): artefacto de otro script
				-- peleando por MouseBehavior. Se ignora para que la camara no se
				-- dispare. Un swipe legit por evento va muy por debajo de 150.
				if math.abs(delta.X) > 150 or math.abs(delta.Y) > 150 then
					return
				end
			end
			local activeSens = SETTINGS.Sensitivity
			if input.UserInputType == Enum.UserInputType.Touch then
				activeSens = SETTINGS.MobileSensitivity
			end
			inputRotation = inputRotation - Vector2.new(delta.Y * activeSens, delta.X * activeSens)
			inputRotation = Vector2.new(math.clamp(inputRotation.X, -78, 78), inputRotation.Y)
		end
	end
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		targetZoom = math.clamp(targetZoom - (input.Position.Z * SETTINGS.ZoomStep), SETTINGS.MinZoom, SETTINGS.MaxZoom)
	end
end)

RunService:BindToRenderStep("OM_V23_BobbleConfig", Enum.RenderPriority.Camera.Value + 1, function(dt)
	-- ============================================================
	-- CASO 1: OM Cam apagada -> aplicar limites a la camara default de Roblox
	-- ============================================================
	if not shouldRunOMCamera() then
		if isOMActive then
			isOMActive = false
			reticle.Visible = false
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			if settingsDisplay.gameOver.Value == false then
				if camera.CameraType == Enum.CameraType.Scriptable then
					camera.CameraType = Enum.CameraType.Custom
				end
			end
			if player.Character then updateTransparency(player.Character, 0) end
			-- [F2b] Al pausarse la OM cam el cursor se libera (Default). Si el
			-- jugador seguia con isLocked=true, al reanudarse la OM cam se
			-- re-bloquea y hay NUEVO teletransporte: sin este reset, el flag
			-- de flanco quedaba podrido (true) y ese re-lock entraba SIN
			-- supresion -> salto de camara al reanudar.
			prevEffectivelyLocked = false
			lockSnapSuppressUntil = 0
		end
		-- [LIMITE] Mientras la OM Cam esta apagada, aplicar limites a la camara default
		applyDefaultCameraLimits()
		return
	end

	-- ============================================================
	-- CASO 2: OM Cam activa -> lógica original
	-- ============================================================
	local char = player.Character
	local root = char.HumanoidRootPart
	local head = getActualHead(char)
	local hum = char.Humanoid
	local abilities = playerGui.gui.hud:FindFirstChild("abilities")
	local regularAbilities = abilities and abilities:FindFirstChild("abilitiesScreen") and abilities.abilitiesScreen:FindFirstChild("regular")

	local isSonicCharging = regularAbilities and regularAbilities:FindFirstChild("spindash") and regularAbilities.spindash:GetAttribute("active") == true
	local isSurvivorSonicCharging = regularAbilities and regularAbilities:FindFirstChild("dropDash") and regularAbilities.dropDash:GetAttribute("active") == true

	local isSonicSpinMoving = root:FindFirstChild("spindashBoost") ~= nil
	local isDropDashing = root:FindFirstChild("DropDashVel") ~= nil or root:FindFirstChild("ThiefDropDashVel") ~= nil
	local isPeelOuting = root:FindFirstChild("PeelOutVel") ~= nil or root:FindFirstChild("ThiefPeelOutVel") ~= nil or char:HasTag("peelingOut")
	local isShadowHoming = root:FindFirstChild("liftBoostAttack") ~= nil or root:FindFirstChild("liftBoost") ~= nil or char:HasTag("thiefHoming")
	local isBlazeSpin = char:HasTag("spinning") or char:HasTag("thiefSpinning")
	local isAmySpin = char:HasTag("hammerSpinning")
	local isKolossosCharging = char:HasTag("charging")
	local isStunned = char:HasTag("stunned") or char:GetAttribute("isStunned") == true
	local isDowned = char:HasTag("downed") or char:GetAttribute("isDowned") == true
	local isDead = char:HasTag("dead") or char:GetAttribute("isDead") == true
	local isGrabbed = char:HasTag("grabbed")
	local isMidAir = hum.FloorMaterial == Enum.Material.Air
	local isUnstableAction = isSonicSpinMoving or isDropDashing or isPeelOuting or isSonicCharging or isSurvivorSonicCharging or isShadowHoming or isBlazeSpin or isAmySpin or isKolossosCharging or isMidAir
	globalIsAiming = false
	local isZoomAbility = false
	local abilities = playerGui.gui.hud:FindFirstChild("abilities")
	if abilities and abilities:FindFirstChild("abilitiesScreen") then
		local regularScreen = abilities.abilitiesScreen:FindFirstChild("regular")
		if regularScreen then
			local aimAbilities = {"armCannon", "hammerThrow", "zapper", "orb", "grapple", "heatWave"}
			for _, abilName in ipairs(aimAbilities) do
				local btn = regularScreen:FindFirstChild(abilName)
				if btn and btn:GetAttribute("active") == true then
					globalIsAiming = true
					if abilName ~= "hammerThrow" then
						isZoomAbility = true
					end
					break
				end
			end
		end
	end
	local aimingSpell = player:GetAttribute("IsAimingSpell")
	if aimingSpell then
		globalIsAiming = true
		if aimingSpell ~= "hammerThrow" then
			isZoomAbility = true
		end
	end
	local effectivelyLocked = isLocked
	if globalIsAiming then effectivelyLocked = true end
	reticle.Visible = effectivelyLocked
	if effectivelyLocked then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	elseif rightMouseDown then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
	else
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
	-- [F2] Flanco de subida a bloqueado: el LockCenter teletransporta (o
	-- acaba de teletransportar) el cursor al centro. Se abre la ventana de
	-- supresion (0.12s) y se snapshot-ea la rotacion actual. Esto arregla
	-- el "la camara salta hacia donde estaba el raton" al pulsar Ctrl o al
	-- empezar a apuntar (hammerThrow y demas aimAbilities), sin mover la
	-- camara ni un grado.
	if effectivelyLocked and not prevEffectivelyLocked then
		lockSnapSuppressUntil = os.clock() + 0.12
		lockedSnapshotRotation = inputRotation
	end
	-- [F6] Flanco de BAJADA a libre (fin de apuntado o soltar Ctrl):
	-- misma ventana de supresion, para que el salto del cursor al
	-- desbloquearse JAMAS mueva la camara (la camara "se caia" al
	-- terminar el lanzamiento / laser / etc).
	if not effectivelyLocked and prevEffectivelyLocked then
		armUnlockSuppression()
	end
	prevEffectivelyLocked = effectivelyLocked
	-- [F5] Garantia activa: mientras la ventana este abierta, la rotacion
	-- no puede cambiar aunque algo se cuele por una via no prevista. Con
	-- esto, bloquear el mouse JAMAS mueve la camara. (En touch no aplica:
	-- no hay cursor que teletransportar.)
	if lockedSnapshotRotation and os.clock() < lockSnapSuppressUntil and not isMobile then
		inputRotation = lockedSnapshotRotation
	end
	if not isOMActive then
		camera.CameraType = Enum.CameraType.Scriptable
		-- [F1] Pitch/yaw reales derivados del LookVector. El original asignaba
		-- el PITCH a X y tambien a la Y (yaw) -> giro absurdo al activarse.
		local look = camera.CFrame.LookVector
		local pitchDeg = math.deg(math.asin(math.clamp(look.Y, -1, 1)))
		local yawDeg = math.deg(math.atan2(-look.X, -look.Z))
		inputRotation = Vector2.new(pitchDeg, yawDeg)
		visualRotation = inputRotation
		-- [F5] Si la OM cam se activa dentro de una ventana de supresion
		-- (p.ej. reanudacion tras pausa con isLocked=true), el snapshot
		-- valido es ESTE (derivado de la camara actual), no el capturado
		-- antes del init. Se refresca para no re-afirmar rotacion vieja.
		if os.clock() < lockSnapSuppressUntil then
			lockedSnapshotRotation = inputRotation
		end
		currentPos = camera.CFrame.Position
		collisionZoom = targetZoom
		isOMActive = true
	end
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Scriptable
	end
	visualRotation = visualRotation:Lerp(inputRotation, SETTINGS.RotationSmoothness)
	local finalRotation = CFrame.Angles(0, math.rad(visualRotation.Y), 0) * CFrame.Angles(math.rad(visualRotation.X), 0, 0)
	local desiredZoomBase = isZoomAbility and SETTINGS.AimZoom or targetZoom
	currentZoom = math.lerp(currentZoom, desiredZoomBase, 0.12)
	local transparencyTarget = (collisionZoom < 3) and (1 - (collisionZoom / 3)) or 0
	updateTransparency(char, transparencyTarget)
	local activeOffset
	if globalIsAiming then
		activeOffset = Vector3.new(SETTINGS.AimOffset.X, SETTINGS.AimOffset.Y, 0)
	else
		activeOffset = SETTINGS.NormalOffset
	end
	local cameraOrigin
	if head and not isUnstableAction then
		cameraOrigin = head.Position
	else
		-- [F8 · S56] PursuitCore (camara quieta): altura filtrada; el micro-rebote
		-- de la raiz nunca llega a la camara. TD: exactamente igual que antes.
		local origin = root.Position + Vector3.new(0, 1.8, 0)
		if isStillCameraCharacter(char) then
			if stillReportedChar ~= char then
				stillReportedChar = char
				print("[OM-CAM] camara QUIETA para " .. char.Name .. " (v6 · S56: orbita en la raiz + altura estable)")
			end
			cameraOrigin = Vector3.new(origin.X, stillCameraHeight(origin.Y, isStillGrounded(isMidAir)), origin.Z)
		else
			cameraOrigin = origin
		end
	end
	currentPos = currentPos:Lerp(cameraOrigin, SETTINGS.PositionStiffness)
	local rayDirection = (finalRotation * CFrame.new(activeOffset.X, activeOffset.Y, currentZoom)).Position
	local rayParam = RaycastParams.new()
	local ignoreList = {char}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then table.insert(ignoreList, p.Character) end
	end
	for _, obj in ipairs(CollectionService:GetTagged("morphed")) do table.insert(ignoreList, obj) end
	for _, obj in ipairs(CollectionService:GetTagged("decoy")) do table.insert(ignoreList, obj) end
	for _, obj in ipairs(CollectionService:GetTagged("minion")) do table.insert(ignoreList, obj) end
	for _, obj in ipairs(CollectionService:GetTagged("sensor")) do table.insert(ignoreList, obj) end
	for _, obj in ipairs(CollectionService:GetTagged("remoteTrap")) do table.insert(ignoreList, obj) end
	for _, obj in ipairs(CollectionService:GetTagged("turret")) do table.insert(ignoreList, obj) end
	for _, obj in ipairs(CollectionService:GetTagged("Dummy")) do table.insert(ignoreList, obj) end
	local hammer = workspace:FindFirstChild("pickUpHammer")
	if hammer then table.insert(ignoreList, hammer) end
	local charsFolder = workspace:FindFirstChild("characters")
	if charsFolder then table.insert(ignoreList, charsFolder) end
	rayParam.FilterDescendantsInstances = ignoreList
	rayParam.FilterType = Enum.RaycastFilterType.Exclude
	local rayResult = workspace:Raycast(currentPos, rayDirection, rayParam)
	local maxPierces = 5
	while rayResult and maxPierces > 0 do
		local hitPart = rayResult.Instance
		if not hitPart.CanCollide or hitPart.Transparency >= 1 or hitPart.Name == "HumanoidRootPart" then
			table.insert(ignoreList, hitPart)
			rayParam.FilterDescendantsInstances = ignoreList
			rayResult = workspace:Raycast(currentPos, rayDirection, rayParam)
			maxPierces -= 1
		else
			break
		end
	end
	local targetDist = currentZoom
	if rayResult then
		targetDist = (rayResult.Position - currentPos).Magnitude - SETTINGS.ClipCorrection
	end
	if targetDist < collisionZoom then
		collisionZoom = targetDist
	else
		collisionZoom = math.lerp(collisionZoom, targetDist, SETTINGS.CollisionSmoothOut)
	end
	-- [F4] GetMouseDelta() solo reporta con el mouse bloqueado e INCLUYE el
	-- teletransporte del lock: sin filtro, el frame del bloqueo daba un golpe
	-- de inclinacion lateral proporcional a la distancia cursor->centro (la
	-- camara "se inclinaba sola" con solo bloquear). Cero durante la ventana
	-- de supresion; clamp de +/-80 px fuera de ella (un flick legit por frame
	-- va muy por debajo).
	local tiltDeltaX = 0
	if os.clock() >= lockSnapSuppressUntil then
		tiltDeltaX = math.clamp(UserInputService:GetMouseDelta().X, -80, 80)
	end
	local tiltAngle = -tiltDeltaX * SETTINGS.TiltIntensity * 0.01
	local velocity = root.AssemblyLinearVelocity.Magnitude
	-- El cabeceo (bobble) siempre activo cuando la OM Cam corre.
	local walkCycle = 0
	if velocity > 1 and not isUnstableAction and not globalIsAiming then
		walkCycle = math.sin(tick() * SETTINGS.BobSpeed) * SETTINGS.BobIntensity * math.clamp(velocity/22, 0, 1)
	end
	camera.CFrame = CFrame.new(currentPos)
		* finalRotation
		* CFrame.new(activeOffset.X, activeOffset.Y, collisionZoom)
		* CFrame.Angles(0, 0, math.rad(tiltAngle))
		+ Vector3.new(0, walkCycle, 0)
	local stats = playerGui:FindFirstChild("stats")
	local canMove = true
	if stats and stats:GetAttribute("canMove") == false then
		canMove = false
	end
	-- [S76 · THE KIT] "shiftlock real solo al disparar": con el bloqueo de la OM activo, mientras
	-- The Kit dispara su cuerpo mira hacia donde apunta la camara (lo gira su Pistola, atributo
	-- TheKitAiming) y la camara no lo vuelve a girar hacia la direccion de movimiento.
	local kitAimingLocked = isLocked and char:GetAttribute("TheKitAiming") == true
	if canMove and not globalIsAiming and not kitAimingLocked and not isUnstableAction and not isStunned and not isDowned and not isDead and not isGrabbed then
		if hum.MoveDirection.Magnitude > 0 then
			root.CFrame = root.CFrame:Lerp(CFrame.new(root.Position, root.Position + hum.MoveDirection), 0.18)
		end
	end
end)

-- ============================================================
-- LIMITES DE CAMARA DEFAULT APLICADOS AL INICIO (siempre)
-- ============================================================
-- Estos limites se aplican SIEMPRE, incluso cuando la OM Cam esta activa,
-- para que cuando el jugador la apague no pueda acercarse a los ojos.
task.spawn(function()
	-- Esperar a que el jugador tenga character
	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		if DEFAULT_CAMERA_LIMITS.DisableFirstPerson then
			player.CameraMinZoomDistance = DEFAULT_CAMERA_LIMITS.MinDistance
			player.CameraMaxZoomDistance = DEFAULT_CAMERA_LIMITS.MaxDistance
		end
	end)
	-- Aplicar tambien al character actual si ya existe
	if player.Character then
		task.wait(0.5)
		if DEFAULT_CAMERA_LIMITS.DisableFirstPerson then
			player.CameraMinZoomDistance = DEFAULT_CAMERA_LIMITS.MinDistance
			player.CameraMaxZoomDistance = DEFAULT_CAMERA_LIMITS.MaxDistance
		end
	end
end)

player.CharacterAdded:Connect(function()
	isOMActive = false
	stillOriginY = nil -- [F8 · S56] nueva altura base en cada respawn
	stillAirSince = nil -- [S72]
	stillReportedChar = nil
	inputRotation = Vector2.new(0, 0)
	visualRotation = Vector2.new(0, 0)
	lockSnapSuppressUntil = 0 -- [F2] estado limpio en cada respawn
	lockedSnapshotRotation = nil
	prevEffectivelyLocked = false
	if UserInputService.TouchEnabled then
		isLocked = true
	else
		isLocked = false
	end
end)

print("[OM-CAM] Camara de OM v6 (S56) cargada: PursuitCore (dante) = camara QUIETA, sin seguir la cabeza y con altura estable. TD: igual que siempre (siguen su pieza head).")
