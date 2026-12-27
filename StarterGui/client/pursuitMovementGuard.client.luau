-- [SESION 18] GUARDIÁN DE MOVIMIENTO (CLIENTE) — "las teclas no mueven a Dante"
-- Script INDEPENDIENTE: vive en StarterGui/client, corre solo y NO depende
-- del animator ni de ningún otro modulo (la cadena "morphed" del animator es
-- justamente lo que se corta para personajes pursuit). Es la capa cliente de
-- la Sesión 18; la capa servidor vive en pursuitBridge (ambas ediciones).
--
-- POR QUÉ EXISTE (causa raíz verificada en código, Sesión 18):
--   * Un golpe con stun (el M1 del EXE/clon) deja WalkSpeed=0 y JumpPower=0
--     (stunning.luau, applyStunEffectsToCharacter) mientras dura el stun, y
--     un watcher re-aplica el 0 cada 0.1 s hasta que termina.
--   * Al TERMINAR el stun, el servidor solo restaura AutoRotate: la velocidad
--     la tiene que restaurar el CLIENTE (movement.luau via stats.isStunned).
--     Para Dante esa cadena puede no correr (callback del animator cortado,
--     InputControl copiado peleando) -> WalkSpeed queda en 0 PARA SIEMPRE.
--   * Con WalkSpeed=0, el "forzador de velocidad" del propio juego CLAVA al
--     personaje en el piso cada frame, y SOLO cede ante el LinearVelocity
--     del knockback: por eso el clón te EMPUJA pero las teclas no te mueven
--     (exactamente el sintoma reportado). El personaje NO esta anclado.
--
-- QUÉ HACE (solo con tag "pursuitcore", respeta todos los estados legítimos):
--   1. Piso de velocidad: WalkSpeed/JumpPower en 0 sin estado legítimo ->
--      restaura (base stats o 16/60). Respeta el congelado del intro via
--      stats.canMove (atributo que solo el cliente puede leer).
--   2. Controles: si presionás WASD y el Humanoid no recibe dirección
--      (MoveDirection en 0) -> el ControlModule fue apagado por algo
--      (sospechoso nº1: la copia de CharacterMovesets.InputControl) ->
--      se REACTIVA y se avisa en consola.
--   3. Desatascador instantáneo de PlatformStand / Sit pegados.
--   4. Diagnóstico: mientras intentes moverte y no puedas, imprime cada 5 s
--      una línea con TODO el estado (pega esa línea en el chat si algo
--      sigue fallando: nombra al culpable).
--
-- Rollback: borrar este archivo. Nada más.
--
-- [SESION 22] EJECUTOR DE SALTO (FIRMA C: "el estado entra pero el impulso se
-- cancela"). El trazado del debug mostro 18 frames con la senal de salto viva,
-- JumpPower=60, en el suelo y velY clavada en -0.0: algo apaga el impulso en el
-- MISMO frame (el SetJumpCooldown del TD para chars fuera de keepJumpActive —
-- fix paralelo en default.luau — y cualquier writer que re-clava la velocidad
-- Y a 0 mientras el humanoid sigue en Running). Es el MISMO bug que tuvo el
-- trampolin, y se resuelve igual: si la senal de salto se disparo y al frame
-- siguiente NO hay despegue fisico (sigue en el suelo, velY ~0, compuertas
-- OK), el impulso se escribe POR FUERA de la maquina de estados:
-- AssemblyLinearVelocity.Y = JumpPower + ChangeState(Freefall) para soltar el
-- pin del Running. Solo para pursuit (Dante); los TD nativos ni se enteran.
--
-- [SESION 24] "AUN SIGUE PASANDO... ¿por que hay 2 botones de salto?"
-- El usuario ve DOS botones de salto y sospecha del InputControl copiado —
-- con razon. El InputControl de PursuitCore es el sistema de controles
-- COMPLETO del juego original (CharModule L148 lo clona al Backpack) y trae
-- SU PROPIA UI de salto (GameGUI). Los dos botones son:
--   1. el NATIVO de Roblox (TouchGui/TouchControlFrame/JumpButton, el que el
--      TD estiliza en default.setCustomJumpButton) -> ControlModule ->
--      Humanoid del proxy. ESTE FUNCIONA.
--   2. el del InputControl COPIADO (vive en el GameGUI que provisionamos en
--      S19 si-falta, o en la copia del usuario) -> logica PursuitCore, que
--      en el mundo TD (proxy + rig anidado) ejecuta su salto contra el
--      Humanoid que NO maneja la fisica -> FIRMA C: la senal se dispara pero
--      el impulso muere. Si el usuario presiona ESTE, el salto muere aunque
--      el rescate S23 este perfecto... porque el executor solo escuchaba
--      humanoid.Jumping del proxy y esa senal NUNCA llego.
-- El fix S24 tiene 3 piezas:
--   a) DISPARADOR POR INPUT CRUDO: Espacio / ButtonA / boton tactil NATIVO
--      registran el intento DIRECTAMENTE (ya no dependemos de que la senal
--      del humanoid llegue viva). Las compuertas del executor siguen
--      decidiendo si se rescata (downed/stun/etc. bloquean igual que antes).
--   b) RESCATE ANTI-DESTRUCTOR: si el boost es destruido antes de despegar
--      (un ghost que lo mata cada frame), se RE-CREA mientras el intento
--      viva (0.9 s, re-creacion max 1 vez cada 0.12 s). Solo re-crea si
--      SIGUE en el suelo con velY < 5: si despego, el intento se suelta
--      (imposible vuelo gratis).
--   c) OCULTADOR DEL 2do BOTON: para pursuit, se ocultan los GuiButtons
--      ajenos cuyo nombre/texto dice "jump"/"salto" (el nativo queda intacto
--      — se lo identifica por su ruta TouchGui>TouchControlFrame) + un
--      inventario UNICO de los botones del GameGUI en consola (si el boton
--      duplicado tiene un nombre raro, el log lo nombra y lo cazamos).
-- ============================================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Estados legítimos en los que el personaje DEBE quedarse quieto (mismo set
-- que el guardián del servidor, Sesión 17 — no inventar tags nuevos).
local LEGIT_TAGS = { "downed", "stunned", "dead", "knocked", "grabbed", "ragdolled" }

-- Teclas de movimiento (PC). En consola/táctil el chequeo de teclas no
-- aplica y el diagnóstico se apoya en el resto de las señales.
local MOVE_KEYS = {
	Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D,
	Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right,
}

local CHECK_INTERVAL = 0.5 -- 0.5 s: gana la carrera a casi cualquier congelamiento
local JUMP_RESCUE_VELY = 5 -- velY >= 5 ya cuenta como despegue fisico real
local JUMP_LAUNCH_VELY = 30 -- en SUELO: solo un impulso REAL (salto nativo 60+, trampolin) supera esto. Caminar/correr una rampa empinada da velY 5-21 y NO es despegue.
local JUMP_RESCUE_COOLDOWN = 0.4 -- s entre rescates (anti-rebote del propio rescate)
local JUMP_BOOST_NAME = "PursuitJumpRescue" -- [S23] nombre del LinearVelocity de rescate
local JUMP_BOOST_TIME = 0.18 -- [S23] s de vida del constraint (~11 frames): le gana
	-- la carrera a CUALQUIER escritor de velY que re-clave 0 despues del impulso
	-- (InputControl copiado, scripts del rig, el propio Running). La solucion es
	-- la MISMA del trampolin que SI funciona en este juego (objects.luau: el
	-- LinearVelocity persistente gana el pulso porque la fisica lo re-aplica
	-- cada frame; una escritura de un solo frame se la come el writer siguiente).
local WARN_COOLDOWN = 5 -- un aviso por tema cada 5 s (consola limpia)
local CONTROLS_GRACE = 1.5 -- s de teclas presionadas sin respuesta antes de tocar el ControlModule
local JUMP_ATTEMPT_WINDOW = 0.9 -- [S24] s que vive un intento de salto por input crudo
local JUMP_NATIVE_GRACE = 0.10 -- [S36->S37] s de gracia al salto NATIVO antes del
	-- primer rescate: si el nativo despega (sano tras S25/S26), NUNCA apilamos
	-- constraint ni escribimos velY (eso era el "cuando salto lagea": doble
	-- impulso + Freefall pisando el estado Jumping nativo + re-creaciones
	-- durante 0.9 s). S37: 0.25 -> 0.10 s (6 frames): el nativo sano despega
	-- en 1-2 frames; para FIRMA C (nunca despega) 0.25 s era demora VISIBLE
	-- en cada salto ("aprieto y no pasa nada").
local JUMP_RECREATE_INTERVAL = 0.12 -- [S24] s minima entre creaciones de boost (anti-spawn:
	-- si un ghost lo destruye cada frame, re-creamos a ~8 Hz, no a 60 Hz)

local lastWarn = { floor = 0, controls = 0, stand = 0, diag = 0, err = 0, jumpstate = 0, jumpexec = 0, usejp = 0, stale = 0, ghostbtn = 0 }
local jumpSignalAt = nil -- [SESION 22] cuando disparo la senal humanoid.Jumping
local jumpSignalConn = nil -- reconectar por personaje
local jumpInputAt = nil -- [S24] cuando el usuario presiono Espacio/ButtonA/boton tactil NATIVO
local attemptStartAt = nil -- [S24] cuando empezo el intento ACTUAL (input o senal):
	-- distingue "primer rescate del intento" (respeta cooldown 0.4 s) de
	-- "re-creacion anti-destructor" (solo throttle 0.12 s)
local lastJumpRescue = -math.huge -- throttle del ejecutor de salto (arranca sin bloquear)
local lastBoostCreate = -math.huge -- [S24] throttle de creacion/re-creacion del boost
local stillSince = nil -- cuándo empezó "teclas presionadas + MoveDirection en 0"

local function throttled(topic: string): boolean
	local now = os.clock()
	if now - lastWarn[topic] > WARN_COOLDOWN then
		lastWarn[topic] = now
		return true
	end
	return false
end

local function getStats(): Instance?
	return playerGui:FindFirstChild("stats")
end

local function hasLegitHold(character: Instance): boolean
	for _, tag in ipairs(LEGIT_TAGS) do
		if character:HasTag(tag) then
			return true
		end
	end
	return false
end

local function anyMoveKeyDown(): boolean
	for _, key in ipairs(MOVE_KEYS) do
		if UserInputService:IsKeyDown(key) then
			return true
		end
	end
	return false
end

-- PlayerModule (controles por defecto de Roblox). Se carga UNA vez y jamás
-- puede romper este script: todo dentro de pcall. Si el modulo no existe,
-- la funcionalidad 2 queda deshabilitada (el resto sigue igual).
local controlsCache: any = nil
local controlsTried = false
local function getControls(): any
	if controlsTried then
		return controlsCache
	end
	controlsTried = true
	local ok, result = pcall(function()
		local playerScripts = localPlayer:FindFirstChild("PlayerScripts")
		if not playerScripts then
			return nil
		end
		local playerModule = playerScripts:FindFirstChild("PlayerModule")
		if not playerModule then
			return nil
		end
		local required = require(playerModule)
		if type(required) == "table" and type(required.GetControls) == "function" then
			return required:GetControls()
		end
		return nil
	end)
	if ok then
		controlsCache = result
	end
	return controlsCache
end

-- Línea de diagnóstico completa: TODO lo que puede congelar un personaje en
-- un solo print. Si Dante sigue sin moverse, esta línea dice cuál es.
local function describeState(character: Instance, humanoid: Humanoid, hrp: BasePart): string
	local tags = {}
	for _, tag in ipairs(character:GetTags()) do
		table.insert(tags, tag)
	end
	local st = getStats()
	local canMove = st and st:GetAttribute("canMove") or "nil"
	local isStunned = st and st:GetAttribute("isStunned") or "nil"
	local controls = getControls()
	local controlsState = "n/d"
	if controls then
		controlsState = tostring(controls.Enabled)
		if controlsState == "nil" then
			controlsState = "n/d"
		end
	end
	return string.format(
		"[PursuitCore] Diagnóstico de teclado de %s: WalkSpeed=%.1f | JumpPower=%.1f | MoveDirection=%.2f | PlatformStand=%s | Sit=%s | HRP anclado=%s | stats.canMove=%s | stats.isStunned=%s | controles activos=%s | tags=[%s]",
		localPlayer.Name,
		humanoid.WalkSpeed,
		humanoid.JumpPower,
		humanoid.MoveDirection.Magnitude,
		tostring(humanoid.PlatformStand),
		tostring(humanoid.Sit),
		tostring(hrp.Anchored),
		tostring(canMove),
		tostring(isStunned),
		controlsState,
		table.concat(tags, ",")
	)
end

-- [SESION 22] EJECUTOR DE SALTO =================================================
-- La senal humanoid.Jumping se dispara aunque el impulso muera en el mismo
-- frame (por eso "suena el salto" sin despegar). Aqui escuchamos esa senal y,
-- en el Heartbeat SIGUIENTE, si no hubo despegue fisico y todas las compuertas
-- estan abiertas, ejecutamos el salto a mano (solucion trampolin): impulso
-- directo + ChangeState(Freefall) para que Running no re-clave velY a 0.
-- [SESION 23] El rescate ahora usa la RECETA COMPLETA del trampolin: ademas de
-- la escritura puntual, un LinearVelocity PERSISTENTE (0.18 s) sostiene el
-- impulso contra cualquier writer que lo re-clave a 0 en los frames siguientes
-- (el asesino FIRMA C no es del TD — los nativos saltan igual con el mismo
-- cooldown — sino algo exclusivo del lado pursuit: InputControl copiado o los
-- scripts embebidos del rig, que viven en Studio y no podemos editar).
local RunService = game:GetService("RunService")

-- [SESION 27] Reconocimiento pursuit INMUNE a la perdida de tag: el tag
-- "pursuitcore" lo agrega el servidor al morph (markPursuitCharacter) pero un
-- character re-creado tras downed/revive puede perderlo antes del re-morph.
-- El atributo HasPursuitAdapter lo escribe el propio puente (pursuitBridge
-- L2007) y sobrevive en el mismo character; con CUALQUIERA de los dos, el
-- guard actua. (El guard sigue siendo inofensivo para TD nativos: todos sus
-- ramas de reparacion solo se disparan ante estados ilegitimos.)
local function isPursuitCharacter(character: Instance): boolean
	if not character then
		return false
	end
	if character:HasTag("pursuitcore") then
		return true
	end
	local ok, has = pcall(function()
		return character:GetAttribute("HasPursuitAdapter") == true
	end)
	return ok and has
end

local function jumpGatesOpen(character: Instance, humanoid: Humanoid, hrp: BasePart): boolean
	if humanoid.Health <= 0 then
		return false
	end
	if hasLegitHold(character) then
		return false
	end
	if hrp.Anchored then
		return false
	end
	if hrp:FindFirstChild("knockback") or hrp:FindFirstChild("knockbackOrientation") then
		return false
	end
	local st = getStats()
	if st and st:GetAttribute("canMove") == false then
		return false -- congelado del intro/cutscene: el juego manda
	end
	if humanoid.JumpPower <= 0 then
		return false
	end
	-- [S28] cooldown legítimo: el TD apaga el estado Jumping 1.8 s tras
	-- aterrizar. Con el executor ahora abierto a todos los characters (sin
	-- gate de tag), sin esta compuerta el boost rescataría DURANTE ese
	-- cooldown y rompería el ritmo de salto de los TD nativos.
	-- [SESION 37] EXCEPCIÓN FIRMA C: para personajes PURSUIT este gate era el
	-- "salto muerto 1.8 s" — Dante FIRMA C NUNCA despega por si mismo, el
	-- cooldown del TD apaga Jumping tras cada intento, y el rescate (que
	-- tampoco necesita el estado: escribe velY + Freefall directamente)
	-- quedaba bloqueado. Ahora: pursuit characters con INTENTO ACTIVO pueden
	-- ser rescatados aun con Jumping deshabilitado (el TD nativo sigue
	-- respetando el gate completo porque su salto nativo SI depende del estado).
	if humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping) == false then
		if not (isPursuitCharacter(character) and (jumpSignalAt or jumpInputAt)) then
			return false
		end
	end
	return true
end

-- Se llama en cada Heartbeat mientras haya un intento de salto pendiente
-- (senal del humanoid S22 O input crudo S24).
local function runJumpExecutor()
	if not jumpSignalAt and not jumpInputAt then
		return
	end
	local character = localPlayer.Character
	-- [S28] el rescate de salto ya NO exige ser pursuit: el bug del impulso
	-- cero no respeta tags (captura del usuario: char sin pursuitcore ni
	-- adapter, salto muerto igual). jumpGatesOpen sigue filtrando todos los
	-- estados legítimos (muerte, knockback, congelado, agarres, anclado).
	if not character or not character.Parent then
		jumpSignalAt = nil
		jumpInputAt = nil
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not hrp or not hrp:IsA("BasePart") then
		jumpSignalAt = nil
		jumpInputAt = nil
		return
	end

	-- [S24] El intento vive lo mas largo de las dos fuentes (input crudo
	-- 0.9 s / senal 0.25 s). El input crudo es la fuente CONFIABLE: si el
	-- usuario presiono el boton, el intento existe aunque la senal del
	-- humanoid muera al instante (FIRMA C por el 2do sistema de salto).
	local now = os.clock()
	if jumpSignalAt and now - jumpSignalAt > 0.25 then
		jumpSignalAt = nil
	end
	if jumpInputAt and now - jumpInputAt > JUMP_ATTEMPT_WINDOW then
		jumpInputAt = nil
	end
	if not jumpSignalAt and not jumpInputAt then
		attemptStartAt = nil
		return
	end
	if attemptStartAt == nil then
		attemptStartAt = now
	end

	-- Ya despego por si mismo (salto normal sano): nada que hacer. PERO si
	-- el despegue lo causo NUESTRO boost (el write inmediato + constraint
	-- viven), el intento se limpia igual: la fisica ya tomo el control y el
	-- constraint sostiene el impulso el resto de la ventana.
	if humanoid.FloorMaterial == Enum.Material.Air then
		jumpSignalAt = nil
		jumpInputAt = nil
		attemptStartAt = nil
		return
	end
	local vel = hrp.AssemblyLinearVelocity
	-- [S23] defensa: si por cualquier causa la velocidad (o su componente Y)
	-- no es legible, no dejemos morir al ejecutor con un error — un error aqui
	-- mataria TODOS los rescates futuros. Se re-intenta en el proximo Heartbeat
	-- mientras el intento este vivo.
	if type(vel) ~= "table" and typeof(vel) ~= "Vector3" then
		return
	end
	if type(vel.Y) ~= "number" then
		return
	end
	-- [S24] Despegue = FloorMaterial Air (fisica tomo el control) O velY ya
	-- subiendo por otra causa (salto nativo sano, trampolin, lanzamiento):
	-- en esos casos NUNCA apilamos nuestro boost encima (un trampolin que
	-- lanza a 100 no debe ser frenado por nuestro constraint de 60). La
	-- re-creacion anti-destructor solo corre cuando el ghost re-clavo
	-- velY < 5 — exactamente su firma.
	-- [FIX RAMPA] Aqui el personaje esta EN EL SUELO (FloorMaterial ~= Air,
	-- ya chequeado arriba). Un velY moderado (5-21) en suelo es solo
	-- LOCOMOCION en pendiente, no despegue: caminando una rampa a 30 studs/s
	-- con 45 grados da velY ~21. Confundirlo con despegue matuba el salto en
	-- subidas (el intento se limpiaba sin rescate y el ghost writer mataba
	-- el salto nativo). Solo un impulso REAL de lanzamiento (>= 30) cuenta
	-- como "ya despego solo" estando en el suelo.
	if vel.Y >= JUMP_LAUNCH_VELY then
		jumpSignalAt = nil
		jumpInputAt = nil
		attemptStartAt = nil
		return
	end

	-- El intento sigue vivo y en el suelo: compuertas y rescate.
	if not jumpGatesOpen(character, humanoid, hrp) then
		return
	end

	-- [SESION 36] GRACIA NATIVA (fix del "cuando salto lagea el cliente") =====
	-- ANTES: el PRIMER rescate disparaba en el MISMO Heartbeat del input:
	-- ChangeState(Freefall) + LinearVelocity(0,100000,0) + velY=jp ARRIBA del
	-- salto nativo que ya venia sano (tras S25/S26 el salto nativo de Dante
	-- funciona). Resultado: DOBLE impulso (60+60), el estado Jumping nativo
	-- pisado por Freefall (animación de salto rota), y el constraint
	-- re-creado por el detector anti-ghost mientras el intento vivia 0.9 s:
	-- el cliente renderiza el personaje a tirones = "salta y LAGEA".
	-- AHORA: al PRIMER rescate de un intento le damos GRACIA NATIVA de
	-- 0.25 s (varios frames): si el salto nativo despega en ella, arriba ya
	-- retornamos (FloorMaterial Air / velY >= 30) y NO tocamos nada — ni
	-- constraint, ni escritura de velocidad, ni ChangeState. El rescate solo
	-- entra si tras la gracia el personaje SIGUE en el suelo con velY < 5
	-- (la firma exacta del salto muerto). El input crudo mantiene el intento
	-- vivo durante la gracia, asi el ghost-slayer sigue cubierto: si el boost
	-- es destruido tras un rescate REAL, la re-creacion anti-destructor
	-- (0.12 s) no se ve afectada por esta gracia.
	-- [SESION 37] GRACIA ACORTADA 0.25 -> 0.10 s: para DANTE (FIRMA C) el
	-- salto nativo NUNCA despega, asi que la gracia era puro RETRASO
	-- perceptible ("aprieto y no pasa nada") en cada salto. 0.10 s = 6 frames:
	-- sigue cubriendo al nativo sano (despega en 1-2 frames) y el usuario
	-- no percibe demora. Los TD nativos siguen intactos: gracia + gates.
	local isFirstRescueOfAttempt = (lastJumpRescue < (attemptStartAt or now))
	if isFirstRescueOfAttempt and now - (attemptStartAt or now) < JUMP_NATIVE_GRACE then
		return -- gracia: el salto nativo tiene la palabra todavia
	end

	-- [S24] RESCATE ANTI-DESTRUCTOR =================================================
	-- Dos casos, dos reglas:
	--   * PRIMER rescate del intento: respeta el cooldown 0.4 s (anti-spam
	--     entre intentos distintos).
	--   * RE-CREACION dentro del mismo intento: el boost que creamos ya no
	--     existe (un ghost lo destruyo) y el personaje SIGUE en el suelo con
	--     velY < 5. Aqui el cooldown 0.4 s seria un regalo para el ghost:
	--     re-creamos con solo el throttle corto 0.12 s. Si despego de verdad,
	--     ya retornamos arriba (velY >= 5 / FloorMaterial Air) — imposible
	--     sostener el vuelo con esto.
	if isFirstRescueOfAttempt and now - lastJumpRescue < JUMP_RESCUE_COOLDOWN then
		return
	end
	if now - lastBoostCreate < JUMP_RECREATE_INTERVAL then
		return
	end

	-- Impulso POR FUERA de la maquina de estados (fix trampolin) + Freefall
	-- para soltar el pin de Running sobre la velocidad Y.
	local st = getStats()
	local jp = humanoid.JumpPower
	local stJp = st and st:GetAttribute("jumpPower")
	if type(stJp) == "number" and stJp > 0 then
		jp = stJp
	end
	if jp <= 0 then
		jp = 60
	end

	-- [FIX SESION 23] LA RECETA COMPLETA DEL TRAMPOLIN (no solo la escritura).
	-- El S22 escribia AssemblyLinearVelocity UNA vez y el impulso muria al
	-- frame siguiente: algo que SOLO corre para personajes pursuit (el
	-- InputControl copiado del juego de origen en el Backpack, o los scripts
	-- embebidos del rig) re-clava la velocidad Y a 0 DESPUES del impulso,
	-- aunque el estado haya llegado a Freefall (FIRMA C persistente: "el
	-- estado entro pero el impulso se cancelo", 18 frames a velY=-0.0). Los
	-- TD nativos saltan normal con el mismo SetJumpCooldown, asi que el
	-- asesino no es del TD: es un writer exclusivo del lado pursuit que no
	-- esta en este repo (vive en Studio). No podemos editar lo que no vemos:
	-- PODEMOS ganarle el pulso con fisica. El trampolin de este juego
	-- (objects.luau, fix "trampolin en suelo") ya lo resolvio igual: un
	-- LinearVelocity PERSISTENTE con MaxAxesForce alto gana contra cualquier
	-- escritura de velocidad porque el motor de fisica lo re-aplica cada
	-- frame; el pin de Running "le gana el pulso" a una escritura puntual,
	-- no a un constraint vivo.
	lastBoostCreate = now

	local attachment = hrp:FindFirstChildOfClass("Attachment")
	if not attachment then
		attachment = Instance.new("Attachment")
		attachment.Name = "PursuitJumpRootAttachment"
		attachment.Parent = hrp
	end
	local boost = Instance.new("LinearVelocity")
	boost.Name = JUMP_BOOST_NAME
	boost.Attachment0 = attachment
	boost.RelativeTo = Enum.ActuatorRelativeTo.World
	boost.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	boost.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	-- Solo eje Y: la velocidad horizontal la sigue manejando el jugador.
	boost.MaxAxesForce = Vector3.new(0, 100000, 0)
	boost.VectorVelocity = Vector3.new(0, jp, 0)
	boost.Parent = hrp
	-- Escritura inmediata tambien (arranca el despegue en ESTE frame, como
	-- el trampolin) + Freefall para soltar el pin de Running.
	hrp.AssemblyLinearVelocity = Vector3.new(vel.X, jp, vel.Z)
	pcall(function()
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
	end)
	-- Vida corta del constraint: se autodestruye al cumplir el tiempo. Un
	-- LinearVelocity muerto vivo = vuelo gratis; por eso el plazo es corto
	-- y ademas el intento se suelta en cuanto hay despegue real (arriba).
	task.delay(JUMP_BOOST_TIME, function()
		if boost and boost.Parent then
			boost:Destroy()
		end
	end)

	lastJumpRescue = now
	-- [S24] La senal del humanoid se limpia tras el primer rescate (como
	-- S23). El intento por INPUT CRUDO sigue vivo: si el ghost destruye el
	-- boost, el proximo Heartbeat lo re-crea (anti-destructor). El intento
	-- muere solo al despegar de verdad o al cumplir 0.9 s.
	jumpSignalAt = nil
	if isFirstRescueOfAttempt then
		if throttled("jumpexec") then
			warn(string.format(
				"[PursuitCore] Guardián de movimiento (cliente): salto de %s RESCATADO con impulso persistente (FIRMA C: senal disparada sin despegue, velY=%.1f) -> LinearVelocity %.0f por %.2f s + Freefall (receta trampolin; gana el pulso a cualquier writer que re-clave la velocidad).",
				localPlayer.Name, vel.Y, jp, JUMP_BOOST_TIME))
		end
	else
		if throttled("jumpexec") then
			warn(string.format(
				"[PursuitCore] Guardián de movimiento (cliente): boost de salto de %s DESTRUIDO antes de despegar (ghost writer) -> RE-CREADO (%.0f, ventana %.1f s restante). El intento sigue vivo.",
				localPlayer.Name, jp, math.max(0, JUMP_ATTEMPT_WINDOW - (now - (attemptStartAt or now)))))
		end
	end
end

-- Escucha la senal de salto del personaje ACTUAL (re-conecta por respawn).
local function wireJumpSignal(character: Instance)
	if jumpSignalConn then
		pcall(function()
			jumpSignalConn:Disconnect()
		end)
		jumpSignalConn = nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return -- el respawn re-llamara cuando exista
	end
	jumpSignalConn = humanoid.Jumping:Connect(function()
		jumpSignalAt = os.clock()
	end)
end

-- [S24] DISPARADOR POR INPUT CRUDO =================================================
-- La senal humanoid.Jumping puede NUNCA llegar (2do sistema de salto que muere
-- antes de tocar el Humanoid del proxy — FIRMA C total). Por eso el intento
-- tambien se registra directamente desde el INPUT del usuario: Espacio (PC),
-- ButtonA (gamepad) y el boton tactil NATIVO de Roblox (TouchGui>
-- TouchControlFrame>JumpButton, el que SI funciona). gameProcessed se ignora
-- A PROPOSITO para el boton NATIVO (es un GuiButton: siempre llega marcado);
-- para teclado/gamepad si se respeta (un salto tipeado en el chat no es un
-- intento de saltar).
local rawInputConn = nil
local function wireRawJumpInput()
	if rawInputConn then
		return
	end
	rawInputConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
			if gameProcessed then
				return
			end
			jumpInputAt = os.clock()
			return
		end
		-- Boton tactil NATIVO: llega como InputObject de tipo Touch sobre el
		-- JumpButton de TouchGui. gameProcessed==true es lo esperado (es un
		-- boton de UI). Solo nos interesa si el toque empezo EN el JumpButton.
		if input.UserInputType == Enum.UserInputType.Touch and gameProcessed then
			local touchGui = playerGui:FindFirstChild("TouchGui")
			if not touchGui then
				return
			end
			local frame = touchGui:FindFirstChild("TouchControlFrame")
			if not frame then
				return
			end
			local jb = frame:FindFirstChild("JumpButton")
			if jb and input.KeyCode == Enum.KeyCode.Unknown then
				-- Verificacion de posicion: el toque cae dentro del JumpButton
				-- (el boton nativo es el unico juez de su propio area).
				local okPos = true
				pcall(function()
					local pos = input.Position
					local abs = jb.AbsolutePosition
					local sz = jb.AbsoluteSize
					okPos = pos.X >= abs.X and pos.X <= abs.X + sz.X
						and pos.Y >= abs.Y and pos.Y <= abs.Y + sz.Y
				end)
				if okPos then
					jumpInputAt = os.clock()
				end
			end
		end
	end)
end
-- FIN DISPARADOR POR INPUT CRUDO ==================================================

-- [S24] OCULTADOR DEL 2do BOTON DE SALTO ===========================================
-- El InputControl copiado de PursuitCore trae SU PROPIA UI de salto (GameGUI):
-- presionarla ejecuta la logica del juego original contra el Humanoid que no
-- maneja la fisica del proxy -> FIRMA C garantizada. Para pursuit, ocultamos
-- TODO GuiButton "de salto" que NO sea el nativo de Roblox (identificado por
-- su ruta TouchGui>TouchControlFrame>JumpButton). El boton nativo es el que
-- el propio TD estiliza (default.setCustomJumpButton): queda INTACTO.
-- Ademas se imprime UNA VEZ un inventario de los botones del GameGUI (si el
-- boton duplicado tiene un nombre raro, queda nombrado en consola).
local function isNativeJumpButton(inst: Instance): boolean
	-- El boton NATIVO vive SIEMPRE en TouchGui>TouchControlFrame>JumpButton.
	-- Cualquier otra ruta (GameGUI del InputControl copiado, GUIs propias)
	-- es un boton ajeno.
	local touchGui = playerGui:FindFirstChild("TouchGui")
	if not touchGui then
		return false
	end
	local frame = touchGui:FindFirstChild("TouchControlFrame")
	if not frame then
		return false
	end
	local jb = frame:FindFirstChild("JumpButton")
	return jb == inst
end

local function looksLikeJumpControl(inst: Instance): boolean
	local name = string.lower(tostring(inst.Name))
	if string.find(name, "jump", 1, true) or string.find(name, "salto", 1, true) then
		return true
	end
	local ok, isBtn = pcall(function()
		return inst:IsA("GuiButton")
	end)
	if not ok or not isBtn then
		return false
	end
	local text = ""
	pcall(function()
		text = string.lower(tostring(inst.Text))
	end)
	return string.find(text, "jump", 1, true) ~= nil or string.find(text, "salto", 1, true) ~= nil
end

local ghostHiddenCount = 0
local lastHiderSweep = 0 -- [S24] throttle del ocultador (solo modo reposo)
local hiderFastMode = false -- true mientras el ghost insista (re-mostrados)
local lastHiderHit = 0 -- [S24] ultimo sweep que oculto algo: el modo rapido
	-- se mantiene 1 s tras el ULTIMO ocultado (un ghost que re-muestra cada
	-- 3 frames no debe vernos volver a reposo entre sus golpes)
local HIDER_SLOW = 0.5 -- s entre sweeps en reposo (el botón ajeno aparece 1 vez)
local HIDER_FAST_HOLD = 1.0 -- s de modo rapido tras el ultimo botón ocultado

local function hideAlienJumpButtons(force: boolean?)
	-- [S24] Throttle: en reposo un sweep cada 0.5 s (despreciable). El modo
	-- rapido (sweep por Heartbeat) se mantiene 1 s tras el ULTIMO boton
	-- ocultado — un ghost que re-muestra cada pocos frames nunca nos ve en
	-- reposo; cuando se rinde de verdad, volvemos a 0.5 s solos. force=true
	-- salta el throttle (spawn/respawn del personaje).
	local now = os.clock()
	if hiderFastMode and now - lastHiderHit > HIDER_FAST_HOLD then
		hiderFastMode = false
	end
	if not force and not hiderFastMode then
		if now - lastHiderSweep < HIDER_SLOW then
			return 0
		end
	end
	lastHiderSweep = now

	local character = localPlayer.Character
	if not character or not character.Parent or not isPursuitCharacter(character) then
		return 0
	end
	local scanned = 0
	local hidSomething = false
	for _, gui in ipairs(playerGui:GetChildren()) do
		-- El TouchGui del sistema (boton nativo) se salta POR RUTA: sus
		-- controles nunca se tocan, incluido su JumpButton.
		if gui.Name ~= "TouchGui" then
			local ok, descendants = pcall(function()
				return gui:GetDescendants()
			end)
			if ok then
				for _, inst in ipairs(descendants) do
					local okBtn, isBtn = pcall(function()
						return inst:IsA("GuiButton")
					end)
					if okBtn and isBtn and looksLikeJumpControl(inst) and not isNativeJumpButton(inst) then
						local wasVisible = true
						pcall(function()
							wasVisible = inst.Visible
						end)
						pcall(function()
							inst.Visible = false
						end)
						if wasVisible then
							hidSomething = true
							ghostHiddenCount = ghostHiddenCount + 1
							if throttled("ghostbtn") then
								local parentName = "?"
								pcall(function()
									parentName = tostring(inst.Parent and inst.Parent.Name or "?")
								end)
								warn(string.format(
									"[PursuitCore] Guardián de movimiento (cliente): 2do botón de salto DETECTADO y ocultado para %s: '%s' (hijo de '%s' en '%s'). El botón de salto que queda es el NATIVO de Roblox (abajo a la derecha). El ocultado pertenecía al InputControl copiado de PursuitCore y ejecutaba su salto contra el Humanoid equivocado (FIRMA C).",
									localPlayer.Name, tostring(inst.Name), parentName, tostring(gui.Name)))
							end
						end
					end
					scanned = scanned + 1
				end
			end
		end
	end
	-- Modo rapido mientras haya re-mostrados recientes (ataque de UI); tras
	-- 1 s limpio volvemos a reposo solos.
	if hidSomething then
		lastHiderHit = os.clock()
		hiderFastMode = true
	end
	return scanned
end

-- Inventario UNICO de los botones del GameGUI (una sola vez por sesion de
-- juego): si el 2do boton tiene un nombre que no matchea 'jump'/'salto', el
-- log lo nombra y la proxima sesion lo agrega al filtro.
local gameGuiInventoried = false
local function inventoryGameGUIButtons()
	if gameGuiInventoried then
		return
	end
	gameGuiInventoried = true
	local gameGui = playerGui:FindFirstChild("GameGUI")
	if not gameGui then
		return
	end
	local ok, descendants = pcall(function()
		return gameGui:GetDescendants()
	end)
	if not ok then
		return
	end
	local lines = {}
	for _, inst in ipairs(descendants) do
		local okBtn, isBtn = pcall(function()
			return inst:IsA("GuiButton")
		end)
		if okBtn and isBtn then
			table.insert(lines, string.format("  [GameGUI] %s '%s' (Visible=%s)",
				inst.ClassName, tostring(inst.Name), tostring(inst.Visible)))
		end
	end
	if #lines > 0 then
		print("[PursuitCore] Inventario de botones del GameGUI (InputControl copiado; ocultos si dicen jump/salto):\n"
			.. table.concat(lines, "\n"))
	end
end
-- FIN OCULTADOR DEL 2do BOTON =====================================================

-- [S28] SANADOR UNIVERSAL DEL ESPEJISMO + CONSTRAINTS PIN ==================
-- Por qué SIN gate de tag: el bug del impulso cero no respeta tags (la captura
-- del usuario: character SIN pursuitcore y SIN adapter, salto muerto igual).
-- Este bloque corre para CUALQUIER character del jugador, pero solo TOCA algo
-- en condiciones ilegítimas: stats.canJump=true (el juego dice que puedes
-- saltar), sin congelado del juego (canMove), vivo, sin estados legítimos.
-- El espejismo: UseJumpPower=false + JumpHeight<=0 => impulso real 0 aunque
-- JumpPower muestre 60. Reparación: UseJumpPower=true + JumpPower oficial.
local lastMirageFix = 0
local function healJumpMirage(character: Instance, humanoid: Humanoid)
	local now = os.clock()
	if now - lastMirageFix < 0.5 then
		return
	end
	if humanoid.Health <= 0 then
		return
	end
	local st = getStats()
	if st and st:GetAttribute("canMove") == false then
		return
	end
	if st and st:GetAttribute("canJump") ~= true then
		return -- el juego mismo bloquea el salto: no es espejismo
	end
	if humanoid.UseJumpPower == false and humanoid.JumpHeight <= 0.01 then
		humanoid.UseJumpPower = true
		local jp = st and st:GetAttribute("jumpPower")
		if type(jp) ~= "number" or jp <= 0 then
			jp = humanoid.JumpPower
		end
		if type(jp) ~= "number" or jp <= 0 then
			jp = 60
		end
		humanoid.JumpPower = jp
		lastMirageFix = now
		if throttled("mirage") then
			warn(string.format(
				"[PursuitCore] Guardián de movimiento (cliente): ESPEJISMO DE SALTO reparado en %s — UseJumpPower estaba en false con JumpHeight=0 (impulso real 0 aunque JumpPower mostrara %.0f) -> UseJumpPower=true, JumpPower=%.0f. (FIRMA F)",
				localPlayer.Name, humanoid.JumpPower, jp))
		end
		return
	end
	-- [S28] Constraint huérfano clavando Y: LinearVelocity/BodyVelocity del
	-- HRP con fuerza en Y y velocidad Y=0 anulan el impulso cada frame. Solo
	-- se desactivan DURANTE un intento de salto vivo (jumpInputAt/jumpSignalAt)
	-- y sin estado legítimo que los justifique (knockback ya se excluyó por
	-- nombre en jumpGatesOpen). Los nombres del juego (DyingBV del downed,
	-- CreamFlutter, etc.) nunca cumplen "Y=0 clavada" a la vez que canJump=true.
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") or hrp.Anchored then
		return
	end
	if not jumpSignalAt and not jumpInputAt then
		return
	end
	local healed = {}
	for _, ch in ipairs(hrp:GetChildren()) do
		local isPin = false
		if ch:IsA("LinearVelocity") and ch.Enabled
			and ch.MaxAxesForce.Y > 0 and math.abs(ch.VectorVelocity.Y) < 0.01 then
			isPin = true
		elseif ch:IsA("BodyVelocity") and ch.MaxForce.Y > 0
			and math.abs(ch.Velocity.Y) < 0.01 then
			isPin = true
		end
		if isPin and ch.Name ~= JUMP_BOOST_NAME then
			ch.Enabled = false
			table.insert(healed, ch.Name)
		end
	end
	if #healed > 0 then
		lastMirageFix = now
		if throttled("piny") then
			warn("[PursuitCore] Guardián de movimiento (cliente): constraint(s) clavando velocidad Y desactivados durante el salto de "
				.. localPlayer.Name .. ": " .. table.concat(healed, ", ") .. " (FIRMA G)")
		end
	end
end

RunService.Heartbeat:Connect(function()
	local ok, err = pcall(runJumpExecutor)
	if not ok then
		warn("[PursuitCore] Guardián de movimiento (cliente): error no fatal del ejecutor de salto: " .. tostring(err))
	end
	-- [S24] Sweep del ocultador por Heartbeat con throttle adaptativo:
	-- 0.5 s en reposo (despreciable), 0.1 s mientras el InputControl copiado
	-- insista en re-mostrar su boton (ataque de UI). Solo pursuit, en pcall.
	local okH, errH = pcall(hideAlienJumpButtons, false)
	if not okH and throttled("ghostbtn") then
		warn("[PursuitCore] Guardián de movimiento (cliente): error no fatal del ocultador de botones: " .. tostring(errH))
	end
	-- [S28] sanador universal: espejismo UseJumpPower/JumpHeight y constraints
	-- pin de Y. Corre para CUALQUIER character del jugador (el bug no respeta
	-- tags), envuelto en pcall: un error aqui jamás mata el Heartbeat.
	local ch = localPlayer.Character
	if ch and ch.Parent then
		local hum = ch:FindFirstChildOfClass("Humanoid")
		if hum then
			local okM, errM = pcall(healJumpMirage, ch, hum)
			if not okM and throttled("mirage") then
				warn("[PursuitCore] Guardián de movimiento (cliente): error no fatal del sanador de salto: " .. tostring(errM))
			end
		end
	end
end)
wireRawJumpInput() -- [S24] input crudo: funciona desde el frame 1, sin personaje
localPlayer.CharacterAdded:Connect(function(character)
	task.defer(function()
		wireJumpSignal(character)
		ghostHiddenCount = 0 -- [S24] reinicia el contador de ocultados por personaje
		task.defer(function()
			-- el GameGUI puede aparecer un frame despues del morph
			inventoryGameGUIButtons()
			hideAlienJumpButtons(true) -- force: barrido inmediato del spawn
		end)
	end)
end)
if localPlayer.Character then
	wireJumpSignal(localPlayer.Character)
	task.defer(function()
		inventoryGameGUIButtons()
		hideAlienJumpButtons(true) -- force: barrido inmediato del arranque
	end)
end
-- FIN EJECUTOR DE SALTO =======================================================

-- Un "tick" del guardián. Devuelve siempre (nunca lanza): el bucle externo
-- además lo envuelve en pcall por si algún edge case escapa.
local function tick()
	local character = localPlayer.Character
	if not character or not character.Parent then
		stillSince = nil
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not hrp or not hrp:IsA("BasePart") then
		stillSince = nil
		return
	end

	-- [SESION 22] Re-conexion de respaldo de la senal de salto: si el
	-- CharacterAdded llego antes de que existiera el Humanoid del proxy,
	-- wireJumpSignal se rindio; aqui se recupera en el siguiente tick.
	if not jumpSignalConn or not jumpSignalConn.Connected then
		wireJumpSignal(character)
	end

-- Solo personajes PursuitCore (Dante y futuros). Los TD tienen su propia
-- cadena de restauración (funciona) y no hay que tocarlos.
if not isPursuitCharacter(character) then
	stillSince = nil
	return
end

-- [S24] Ocultador del 2do boton de salto (respaldo del sweep por Heartbeat:
-- cubre el caso "el juego congelo los Heartbeats del guard" por cualquier
-- causa; el throttle interno evita trabajo duplicado).
pcall(hideAlienJumpButtons, false)
pcall(inventoryGameGUIButtons)

	-- [1] Estados legítimos: el juego QUIERE quieto al personaje. Nada de tocar.
	if humanoid.Health <= 0 then
		stillSince = nil
		return
	end
	if hasLegitHold(character) then
		stillSince = nil
		return
	end
	if hrp.Anchored then
		-- Anclado a propósito (tortura / Requiem / KingCrimson / downed con
		-- HRP anclado): eso lo maneja el juego, no este guardián.
		stillSince = nil
		return
	end

	local st = getStats()
	-- Congelado legítimo del intro / cutscene: canMove=false SOLO lo escribe
	-- el cliente (intro), por eso este chequeo vive del lado cliente.
	local frozenByGame = (st ~= nil) and (st:GetAttribute("canMove") == false)

	if not frozenByGame then
		-- [2] PISO DE VELOCIDAD: la causa exacta del "golpeado y nunca más
		-- caminó". El stun pone 0 y el que restaura es el cliente — este script.
		if humanoid.WalkSpeed <= 0 then
			local base = st and st:GetAttribute("walkingSpeed")
			if type(base) ~= "number" or base <= 0 then
				base = 16
			end
			humanoid.WalkSpeed = base
			if throttled("floor") then
				warn(string.format(
					"[PursuitCore] Guardián de movimiento (cliente): WalkSpeed de %s estaba en 0 sin estado legítimo -> restaurado a %.1f. Causa típica: un stun terminó y nada restauró la velocidad (el knockback te empuja igual, por eso parece 'anclado pero empujable').",
					localPlayer.Name, base))
			end
		end
		if humanoid.JumpPower <= 0 then
			local jp = st and st:GetAttribute("jumpPower")
			if type(jp) ~= "number" or jp <= 0 then
				jp = 60
			end
			humanoid.JumpPower = jp
			if throttled("floor") then
				warn(string.format(
					"[PursuitCore] Guardián de movimiento (cliente): JumpPower de %s estaba en 0 sin estado legítimo -> restaurado a %.1f.",
					localPlayer.Name, jp))
			end
		end
		-- [FIX SESION 21c] Punto ciego UseJumpPower: con UseJumpPower=false el
		-- humanoid salta según JumpHeight; si algo lo apagó dejando JumpHeight
		-- en 0, JumpPower=60 era un espejismo (el salto físico seguía muerto).
		-- El TD siempre opera con UseJumpPower=true (morphs lo setea así).
		if humanoid.UseJumpPower == false then
			humanoid.UseJumpPower = true
			local jp2 = st and st:GetAttribute("jumpPower")
			if type(jp2) == "number" and jp2 > 0 then
				humanoid.JumpPower = jp2
			end
			if throttled("usejp") then
				warn("[PursuitCore] Guardián de movimiento (cliente): UseJumpPower estaba en false (salto por JumpHeight, punto ciego) -> restaurado a true.")
			end
		end
		-- [FIX SESION 21c] stats de muerte pegados: isDead/isDowned/isStunned en
		-- true hacen que movement.luau NUNCA re-aplique jumpPower y que
		-- SetJumpCooldown no re-habilite el estado Jumping (salto muerto para
		-- siempre). Tras un respawn/revive la vida real vuelve, pero el atributo
		-- puede quedar huérfano. Con vida >0, sin tags legítimos y sin congelado
		-- del juego, se limpian (aviso una sola vez por tipo).
		if st and humanoid.Health > 0 and not frozenByGame then
			local staleAttrs = {}
			for _, attrName in ipairs({ "isDead", "isDowned", "isStunned" }) do
				if st:GetAttribute(attrName) == true then
					table.insert(staleAttrs, attrName)
				end
			end
			if #staleAttrs > 0 then
				for _, attrName in ipairs(staleAttrs) do
					st:SetAttribute(attrName, false)
				end
				if throttled("stale") then
					warn("[PursuitCore] Guardián de movimiento (cliente): atributos de estado pegados en true con vida > 0 -> limpiados: "
						.. table.concat(staleAttrs, ", ") .. ". (Causa típica: la ventana health=0+blood=0 del downed los marcó y nadie los levantó; saltaban el sonido pero el salto físico quedaba bloqueado.)")
				end
			end
		end

		-- [FIX SESION 21] ESTADO DE SALTO: el TD apaga HumanoidStateType.Jumping
		-- tras cada salto (cooldown 1.8 s) y lo re-habilita solo si
		-- stats.canJump == true. Si un writer huérfano dejó canJump=false (la
		-- causa raíz del bug del salto de Dante: el intro moría antes de
		-- cerrarse), el estado queda OFF para siempre y el personaje no salta
		-- (solo "salta" spameando junto a un borde por la ventana de aterrizaje).
		-- Re-habilitación defensiva: con suelo bajo los pies, sin knockback
		-- activo (el knockback legítimo apaga canJump), sin congelado del
		-- juego y con JumpPower > 0. El intro legítimo mantiene prioridad
		-- porque escribe canMove=false a la vez (frozenByGame ya retornó arriba).
		if humanoid.JumpPower > 0
			and humanoid.FloorMaterial ~= Enum.Material.Air
			and not hrp:FindFirstChild("knockback")
			and not hrp:FindFirstChild("knockbackOrientation")
			and humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping) == false
		then
			-- ¿canJump sigue en false por un writer muerto? Doble puerta:
			-- lo arreglamos Y avisamos (si el intro legítimo lo puso false a
			-- propósito, frozenByGame ya nos sacó de este bloque antes).
			local canJumpAttr = st and st:GetAttribute("canJump")
			if canJumpAttr == false then
				st:SetAttribute("canJump", true)
			end
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
			if throttled("jumpstate") then
				warn("[PursuitCore] Guardián de movimiento (cliente): estado de salto (Jumping) deshabilitado sin razón legítima -> re-habilitado" ..
					(canJumpAttr == false and " (stats.canJump estaba en false: corregido también)." or "."))
			end
		end

		-- [3] PlatformStand / Sit atascados (más rápido que el guardián del
		-- servidor, 0.5 s vs 1 s — y en el cliente no hay replication delay).
		if humanoid.PlatformStand then
			humanoid.PlatformStand = false
			if throttled("stand") then
				warn("[PursuitCore] Guardián de movimiento (cliente): PlatformStand atascado de " .. localPlayer.Name .. " liberado.")
			end
		end
		if humanoid.Sit and humanoid.SeatPart == nil then
			humanoid.Sit = false
			if throttled("stand") then
				warn("[PursuitCore] Guardián de movimiento (cliente): Sit atascado de " .. localPlayer.Name .. " liberado (sin SeatPart).")
			end
		end
	end

	-- [4] CONTROLES: teclas presionadas y el Humanoid NO recibe dirección.
	-- Significa que el ControlModule (controles por defecto de Roblox) fue
	-- desactivado por algo — el último sospechoso de la Sesión 17 (la copia
	-- de ReplicatedStorage.CharacterMovesets.InputControl del usuario).
	local pressing = anyMoveKeyDown()
	if pressing and humanoid.MoveDirection.Magnitude < 0.05 then
		if stillSince == nil then
			stillSince = os.clock()
		end
		local stuckFor = os.clock() - stillSince
		if stuckFor > CONTROLS_GRACE then
			if not frozenByGame then
				local controls = getControls()
				if controls then
					local wasDisabled = (controls.Enabled == false)
					if type(controls.Enable) == "function" then
						pcall(function()
							controls:Enable()
						end)
					end
					if throttled("controls") then
						warn("[PursuitCore] Guardián de movimiento (cliente): presionabas teclas de movimiento y el Humanoid no recibía dirección -> ControlModule REACTIVADO"
							.. (wasDisabled and " (estaba DESACTIVADO: revisá tu copia de ReplicatedStorage.CharacterMovesets.InputControl — si tiene un GetControls():Disable(), comentalo)" or "")
							.. ".")
					end
				end
			end
			-- [5] Diagnóstico completo mientras dure el problema (1 línea / 5 s).
			if throttled("diag") then
				print(describeState(character, humanoid, hrp))
			end
		end
	else
		stillSince = nil
	end
end

-- Bucle principal: un tick cada 0.5 s, envuelto en pcall (un error puntual
-- jamás puede matar el guardián — eso sería repetir la lección de la Sesión 17).
task.spawn(function()
	while true do
		task.wait(CHECK_INTERVAL)
		local ok, err = pcall(tick)
		if not ok and throttled("err") then
			warn("[PursuitCore] Guardián de movimiento (cliente): error interno no fatal: " .. tostring(err))
		end
	end
end)
