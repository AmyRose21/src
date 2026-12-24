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
local WARN_COOLDOWN = 5 -- un aviso por tema cada 5 s (consola limpia)
local CONTROLS_GRACE = 1.5 -- s de teclas presionadas sin respuesta antes de tocar el ControlModule

local lastWarn = { floor = 0, controls = 0, stand = 0, diag = 0, err = 0, jumpstate = 0 }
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

	-- Solo personajes PursuitCore (Dante y futuros). Los TD tienen su propia
	-- cadena de restauración (funciona) y no hay que tocarlos.
	if not character:HasTag("pursuitcore") then
		stillSince = nil
		return
	end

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
