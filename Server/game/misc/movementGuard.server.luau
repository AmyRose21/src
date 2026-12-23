-- [AC-V1.1] GUARDIÁN DE MOVIMIENTO — anticheat avanzado del lado del servidor.
-- Vive junto a beingChased.server.luau (Server/game/misc). Autocontenido:
-- no requiere ningún require ni RemoteEvent nuevo del árbol.
--
-- QUÉ VIGILA (por jugador, muestreando ~10 veces por segundo):
--   1. Velocidad horizontal sostenida por encima del límite (speed/fly hacks).
--   2. Ascenso vertical sostenido ilegal (fly hacks de subida).
--   3. Saltos de posición instantáneos (teleport hacks; p. ej. al anillo de salida).
--   4. Honeypots: remotes señuelo que solo un script malicioso dispararía.
--
-- QUÉ RESPETA (whitelist — nada de esto es falsificable desde el cliente,
-- porque los tags, atributos y señuelos solo los escribe el servidor):
--   · Tags de estados legítimos: «flying», «gliding», «rolling», «spinning»,
--     «dropDashing», «peelingOut» (¡su tocho legítimo es 135!), «sliding»,
--     «charging», «Super», «revivedBoost», «TimeEraseActive», etc. V1.1: también
--     los tags de velocidad de speedsBoosts («eggmanJetpackBoost» 104,
--     «invisible» 79, «speedRadius», «speedBoostEnabled»...) y «grappled».
--   · Atributos: «IsSuperForm» (vuelo súper forma) y «IsShady» (homing a 195).
--   · Física del juego en el HRP: hijos «knockback»/«knockbackOrientation».
--   · Garfios: hijos «grappling»/«grappled» en displayPlayers (jalones ≤ 75).
--   · HRP anclado: si el servidor ancla al personaje (Requiem, tortura,
--     spawns, portales) es el juego quien lo controla → se refresca la línea
--     base y no se sanciona. Un cliente anclado no puede moverse en el servidor.
--   · Tags de gracia que el propio servidor se pone al hacer teleports
--     legítimos (spawn, tortura, teleport del exe, rebobinados, portales del
--     Caos, succión del martillo Prime): «acTpGrace» (2,5 s) y
--     «acPhysGrace» (springs/succión, 1,5 s).
--   · 1,5 s de cortesía tras perder la whitelist (el impulso decae solo).
--   · Velocidad autorizada por administración (atributo «acMaxSpeed» en
--     PlayerGui.stats, lo escriben los comandos :setRunningSpeed/:setWalkspeed):
--     el límite se eleva para no frenar a jugadores inocentes en eventos.
--
-- CAMBIOS V1.1 (anti "TP hacia atrás a cada rato"):
--   · Caducidad de la posición buena: 3 s -> 1,2 s (nunca arrastrar lejos).
--   · Cooldown de 1 s entre correcciones del mismo jugador.
--   · Presupuesto: máx. 4 correcciones por 30 s; al agotarse, el jugador pasa
--     a modo observar 60 s con aviso claro en consola (F9). Así, aunque
--     aparezca una mecánica legítima nueva sin whitelist, JAMÁS se le tira
--     hacia atrás "a cada rato": como mucho 4 tirones cortos y luego paz,
--     mientras el aviso pide revisar la whitelist.
--   · En modo estricto, el presupuesto agotado TAMBIÉN bloquea el kick
--     (una tormenta de falsos positivos nunca expulsa a un inocente).
--   · Tras cada corrección: 0,75 s de asentamiento y línea base re-anclada
--     a la posición corregida (adiós a los strikes fantasma).
--   · Escalado por WalkSpeed acotado a 72 (un bug que escribiera WalkSpeed
--     500 en el servidor ya no infla el límite a 1100).
--   · Coraza de errores: el bucle va dentro de pcall; un error puntual no
--     desconecta al guardián en silencio.
--   · Honeypots auto-rearmados cada 30 s (este place borra objetos a veces).
--
-- MODOS (constante de abajo):
--   observar : solo registra en la consola (F9). Nunca toca al jugador.
--   corregir : además recoloca al jugador en su última posición válida
--              («rubber-band») y anula su velocidad. Sin expulsiones.
--   estricto : como «corregir» y además expulsa a la acumulación de strikes.
--   En Studio se fuerza «observar» para poder probar sin sobresaltos.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

-- ============================ CONFIGURACIÓN ============================
local MODO = "corregir" -- "observar" | "corregir" | "estricto"

local INTERVALO_MUESTREO = 0.1 -- segundos entre muestras por jugador
local LIMITE_HORIZONTAL = 160 -- techo legítimo del juego: peel-out a 135
local LIMITE_ASCENSO = 150 -- rebote del martillo de Amy: 95 de pico
local LIMITE_SALTO_POSICION = 100 -- studs por muestra (1000 studs/s)
local MUESTRAS_SOSTENIDAS = 5 -- 0,5 s seguidos para declarar infracción
local GRACIA_TRAS_WHITELIST = 1.5 -- cortesía cuando caduca un estado legítimo
local GRACIA_SPAWN = 1.5 -- al (re)aparecer el personaje
local GRACIA_ENTRADA_RONDA = 4 -- al recibir el tag «in-game» (spawn de ronda)
local VENTANA_STRIKES = 60 -- ventana móvil para contar strikes
local STRIKES_PARA_KICK = 10 -- umbral de expulsión (solo modo estricto)
local CADUCIDAD_BUENO = 1.2 -- [V1.1] la posición buena caduca rápido: no arrastrar lejos
local WALKSPEED_CONFIADO = 72 -- [V1.1] tope del escalado por WalkSpeed del servidor

-- [V1.1] Anti "TP a cada rato": ritmo y presupuesto de correcciones.
local CORRECCION_MINIMA = 1 -- segundos mínimos entre correcciones de un jugador
local PRESUPUESTO_CORRECCIONES = 4 -- correcciones máximas...
local VENTANA_PRESUPUESTO = 30 -- ...por esta ventana (s)
local ENFRIAMIENTO_PRESUPUESTO = 60 -- al agotar: modo observar para ese jugador
local GRACIA_POST_CORRECCION = 0.75 -- asentamiento tras corregir

-- Estados legítimos que eximen de los límites de VELOCIDAD.
-- (Los tags no se pueden falsificar desde el cliente: no replican hacia el servidor.)
local TAGS_VELOCIDAD = {
	"flying", "gliding", "rolling", "spinning", "thiefSpinning",
	"dropDashing", "peelingOut", "sliding", "charging", "hammerSpinning",
	"grappling", "pushing", "grabbing", "stunned", "knocked", "downed",
	"dead", "ragdolled", "Super", "revivedBoost", "TimeEraseActive",
	"spindash", "morphed", "acTpGrace", "acPhysGrace",
	-- [V1.1] Tags de la tabla speedsBoosts (por si la dueña sube algún valor):
	"speedRadius", "speedRadiusBoost", "eggmanJetpackBoost", "invisible",
	"boostedSpeedEnabled", "speedBoostEnabled", "thiefSpeedPhase1",
	"thiefSpeedPhase2", "shieldBoost", "teammateBoost", "hallucinating",
	"heatWaveCharged", "grappled",
	"trophyGrabbed", -- [GRAB-V2] víctimas del sistema de trofeos de la dueña
}

-- [V1.1] Atributos de variantes con movimiento especial (escritos por el servidor).
local ATRIBUTOS_VELOCIDAD = {
	"IsSuperForm", -- vuelo de la súper forma
	"IsShady", -- homing attack de Shady a 195 studs/s
}

-- Honeypots: nombres de remote que NINGÚN código legítimo del juego usa.
-- Si alguien los dispara, es porque un script los estaba buscando.
local NOMBRES_HONEYPOT = {
	"AC_SetWalkSpeed",
	"AC_Teleport",
	"AC_GodMode",
	"AC_KillAll",
}

local esStudio = RunService:IsStudio()
local modoActivo = esStudio and "observar" or MODO

-- ============================== ESTADO ==============================
local estados = {}
local displayFolder = ReplicatedStorage:FindFirstChild("displayPlayers")

local function nuevoEstado()
	return {
		ultimoT = 0,
		ultimaPos = nil,
		ultimoCFrameBueno = nil,
		buenoDesde = 0,
		rachaH = 0,
		rachaV = 0,
		graciaHasta = 0,
		whitelistHasta = 0,
		strikes = {},
		correcciones = {}, -- [V1.1] timestamps de correcciones (presupuesto)
		correccionHasta = 0, -- [V1.1] cooldown entre correcciones
		presupuestoHasta = 0, -- [V1.1] modo observar forzado tras agotar presupuesto
		ultimoWarnError = 0, -- [V1.1] anti-spam de la coraza de errores
	}
end

local function podarVentana(lista, ahora, ventana)
	local podadas = {}
	for i, ts in ipairs(lista) do
		if (ahora - ts) > ventana then
			table.insert(podadas, i)
		else
			break
		end
	end
	for i = #podadas, 1, -1 do
		table.remove(lista, podadas[i])
	end
end

local function registrarStrike(player, estado, motivo, detalle, limite, valor, hrp, ahora)
	table.insert(estado.strikes, ahora)
	podarVentana(estado.strikes, ahora, VENTANA_STRIKES)

	-- [V1.1] ¿Presupuesto agotado? Solo se observa y se avisa: jamás tormenta
	-- de correcciones (el bug del "me tira hacia atrás a cada rato").
	local presupuestoAgotado = ahora < estado.presupuestoHasta

	warn(string.format(
		"[AC-V1] %s · motivo=%s · detalle=%s · valor=%.0f · límite=%.0f · modo=%s · strikes=%d%s",
		player.Name, motivo, detalle, valor or 0, limite or 0, modoActivo, #estado.strikes,
		presupuestoAgotado and " · PRESUPUESTO AGOTADO (solo observando: revisa si es mecánica legítima sin whitelist)" or ""
	))

	if modoActivo == "observar" or presupuestoAgotado then
		return
	end

	-- Corrección (con ritmo): recolocar en la última posición válida y frenar.
	local puedeCorregir = ahora >= estado.correccionHasta
	if puedeCorregir and hrp and hrp.Parent then
		table.insert(estado.correcciones, ahora)
		podarVentana(estado.correcciones, ahora, VENTANA_PRESUPUESTO)

		local bueno = estado.ultimoCFrameBueno
		if bueno and (ahora - estado.buenoDesde) <= CADUCIDAD_BUENO then
			local personaje = player.Character
			if personaje and personaje.Parent then
				personaje:PivotTo(bueno)
				-- [V1.1] Re-anclar la línea base a la posición corregida:
				-- sin esto, la muestra siguiente medía un delta fantasma y
				-- volvía a sancionar el mismo evento una y otra vez.
				estado.ultimaPos = bueno.Position
				estado.ultimoCFrameBueno = bueno
				estado.buenoDesde = ahora
			end
			hrp.AssemblyLinearVelocity = Vector3.zero
		else
			-- La posición buena está vieja: no arrastrar al jugador lejos.
			hrp.AssemblyLinearVelocity = Vector3.zero
			estado.ultimaPos = hrp.Position
			estado.buenoDesde = ahora
		end

		estado.correccionHasta = ahora + CORRECCION_MINIMA
		estado.graciaHasta = math.max(estado.graciaHasta, ahora + GRACIA_POST_CORRECCION)

		-- [V1.1] Presupuesto: a la N-ésima corrección en la ventana, este
		-- jugador pasa a solo-observar un rato. Si esto ocurre con jugadores
		-- honestos, es señal de una mecánica legítima sin whitelist: el aviso
		-- de arriba lo dice y se corrige añadiendo el tag (nada más que hacer).
		if #estado.correcciones >= PRESUPUESTO_CORRECCIONES then
			estado.presupuestoHasta = ahora + ENFRIAMIENTO_PRESUPUESTO
			estado.correcciones = {}
			warn(string.format(
				"[AC-V1] %s agotó el presupuesto de correcciones (%d en %d s). Pasa a SOLO OBSERVAR %d s para evitar el bug del «TP hacia atrás a cada rato». Si es un jugador honesto, añade su mecánica a la whitelist de movementGuard.",
				player.Name, PRESUPUESTO_CORRECCIONES, VENTANA_PRESUPUESTO, ENFRIAMIENTO_PRESUPUESTO
			))
		end
	end

	-- Kick solo en estricto, y nunca con el presupuesto agotado (una tormenta
	-- de falsos positivos no debe expulsar a nadie).
	if modoActivo == "estricto" and #estado.strikes >= STRIKES_PARA_KICK and not presupuestoAgotado then
		player:Kick("[AC-V1] El Guardián de Movimiento te ha expulsado: actividad sospechosa sostenida.")
	end
end

local function enWhitelist(player, personaje, hrp, ahora, estado)
	for _, tag in ipairs(TAGS_VELOCIDAD) do
		if personaje:HasTag(tag) then
			estado.whitelistHasta = ahora + GRACIA_TRAS_WHITELIST
			return true
		end
	end
	for _, atributo in ipairs(ATRIBUTOS_VELOCIDAD) do
		if personaje:GetAttribute(atributo) == true then
			estado.whitelistHasta = ahora + GRACIA_TRAS_WHITELIST
			return true
		end
	end
	if hrp:FindFirstChild("knockback") or hrp:FindFirstChild("knockbackOrientation") then
		estado.whitelistHasta = ahora + GRACIA_TRAS_WHITELIST
		return true
	end
	-- [V1.1] Garfios del juego: mientras el jugador jala o es jalado, el
	-- movimiento lo escribe el servidor (PULL_SPEED = 75, bajo el límite,
	-- pero mejor eximirlo explícitamente por si algún día se sube).
	if displayFolder then
		local dis = displayFolder:FindFirstChild(player.Name)
		if dis and (dis:FindFirstChild("grappling") or dis:FindFirstChild("grappled")) then
			estado.whitelistHasta = ahora + GRACIA_TRAS_WHITELIST
			return true
		end
	end
	-- Cortesía residual de un estado legítimo que acaba de caducar.
	if ahora < estado.whitelistHasta then
		return true
	end
	return false
end

-- ============================== BUCLE ==============================
local function procesarJugador(player, ahora)
	local estado = estados[player]
	if not estado then
		estado = nuevoEstado()
		estados[player] = estado
	end

	local personaje = player.Character
	local hrp = personaje and personaje:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp.Parent or not personaje.Parent then
		return
	end
	if (ahora - estado.ultimoT) < INTERVALO_MUESTREO then
		return
	end
	estado.ultimoT = ahora

	local posicion = hrp.Position
	if estado.ultimaPos == nil then
		estado.ultimaPos = posicion
		estado.ultimoCFrameBueno = hrp.CFrame
		estado.buenoDesde = ahora
		return
	end

	-- [V1.1] HRP anclado = el servidor está controlando al personaje
	-- (rebobinado de Requiem, entrada/salida de tortura, spawns de ronda,
	-- portales del Caos, placeOnGround). Se refresca la línea base y no se
	-- sanciona: un personaje anclado no replica movimiento desde el cliente.
	if hrp.Anchored then
		estado.rachaH = 0
		estado.rachaV = 0
		estado.ultimaPos = posicion
		estado.ultimoCFrameBueno = hrp.CFrame
		estado.buenoDesde = ahora
		return
	end

	-- El límite horizontal se adapta al WalkSpeed del servidor (p. ej. el
	-- comando :setWalkspeed escribe aquí) PERO acotado: un bug que dejara un
	-- WalkSpeed gigante en el servidor ya no puede inflar el límite.
	-- «acMaxSpeed» lo escriben los comandos admin de velocidad cuando piden
	-- más de 72, para que los eventos con velocidad alta no frenen a inocentes.
	local humanoide = personaje:FindFirstChildOfClass("Humanoid")
	local walkspeed = humanoide and humanoide.WalkSpeed or 16
	local limiteHorizontal = math.max(
		LIMITE_HORIZONTAL,
		math.min(walkspeed, WALKSPEED_CONFIADO) * 2.2
	)
	local playerGui = player:FindFirstChild("PlayerGui")
	local statsFolder = playerGui and playerGui:FindFirstChild("stats")
	local adminMax = statsFolder and statsFolder:GetAttribute("acMaxSpeed")
	if typeof(adminMax) == "number" and adminMax > 0 then
		limiteHorizontal = math.max(limiteHorizontal, adminMax * 1.15)
	end

	if enWhitelist(player, personaje, hrp, ahora, estado) or ahora < estado.graciaHasta then
		estado.rachaH = 0
		estado.rachaV = 0
		estado.ultimaPos = posicion
		estado.ultimoCFrameBueno = hrp.CFrame
		estado.buenoDesde = ahora
		return
	end

	-- 1) Salto de posición (teleport).
	local delta = (posicion - estado.ultimaPos).Magnitude
	if delta > LIMITE_SALTO_POSICION then
		registrarStrike(player, estado, "teleport",
			string.format("salto de %.0f studs en una muestra", delta),
			LIMITE_SALTO_POSICION, delta, hrp, ahora)
		-- La corrección (si ocurrió) ya re-ancló la línea base dentro de
		-- registrarStrike; si no corrigió, la siguiente muestra parte de aquí.
		estado.ultimaPos = hrp.Position
		return
	end

	-- 2) Velocidad sostenida.
	local velocidad = hrp.AssemblyLinearVelocity
	local horizontal = Vector3.new(velocidad.X, 0, velocidad.Z).Magnitude
	local ascenso = math.max(velocidad.Y, 0)

	if horizontal > limiteHorizontal then
		estado.rachaH += 1
	else
		estado.rachaH = 0
	end
	if ascenso > LIMITE_ASCENSO then
		estado.rachaV += 1
	else
		estado.rachaV = 0
	end

	if estado.rachaH >= MUESTRAS_SOSTENIDAS then
		registrarStrike(player, estado, "velocidad_horizontal",
			"velocidad sostenida", limiteHorizontal, horizontal, hrp, ahora)
		estado.rachaH = 0
	elseif estado.rachaV >= MUESTRAS_SOSTENIDAS then
		registrarStrike(player, estado, "ascenso",
			"ascenso sostenido", LIMITE_ASCENSO, ascenso, hrp, ahora)
		estado.rachaV = 0
	end

	estado.ultimaPos = hrp.Position
	if estado.rachaH == 0 and estado.rachaV == 0 then
		estado.ultimoCFrameBueno = hrp.CFrame
		estado.buenoDesde = ahora
	end
end

RunService.Heartbeat:Connect(function()
	local ahora = os.clock()
	for _, player in ipairs(Players:GetPlayers()) do
		-- [V1.1] Coraza: un error puntual NO desconecta el guardián en
		-- silencio (sin pcall, el Heartbeat moriría con la primera excepción).
		local ok, err = pcall(procesarJugador, player, ahora)
		if not ok then
			local estado = estados[player]
			local ts = estado and estado.ultimoWarnError or 0
			if (ahora - ts) > 5 then
				if estado then
					estado.ultimoWarnError = ahora
				end
				warn(string.format("[AC-V1] Error interno (no fatal) vigilando a %s: %s", player.Name, tostring(err)))
			end
		end
	end
end)

-- ============================== SEÑALES ==============================
Players.PlayerAdded:Connect(function(player)
	estados[player] = nuevoEstado()
	player.CharacterAdded:Connect(function()
		local estado = estados[player]
		if estado then
			estados[player] = nuevoEstado()
			estados[player].graciaHasta = os.clock() + GRACIA_SPAWN
		end
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	estados[player] = nil
end)

-- El tag «in-game» marca la entrada a la ronda: los spawns de ronda
-- mueven al personaje de golpe y son legítimos.
CollectionService:GetInstanceAddedSignal("in-game"):Connect(function(instancia)
	if not instancia or not instancia:IsA("Model") then
		return
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character == instancia then
			local estado = estados[player]
			if estado then
				estado.graciaHasta = math.max(estado.graciaHasta, os.clock() + GRACIA_ENTRADA_RONDA)
			end
			return
		end
	end
end)

-- Jugadores que ya estaban al arrancar este script.
for _, player in ipairs(Players:GetPlayers()) do
	estados[player] = nuevoEstado()
	player.CharacterAdded:Connect(function()
		if estados[player] then
			estados[player] = nuevoEstado()
			estados[player].graciaHasta = os.clock() + GRACIA_SPAWN
		end
	end)
end

-- ============================== HONEYPOTS ==============================
-- Remotes señuelo: si algo los dispara, ese cliente estaba husmeando.
-- [V1.1] Se rearman solos cada 30 s: este place a veces borra objetos.
local honeypots = {}

local function armarHoneypot(nombre)
	local previo = honeypots[nombre]
	if previo and previo.instancia and previo.instancia.Parent == ReplicatedStorage then
		return -- sigue vivo
	end
	if previo and previo.conexion then
		pcall(function() previo.conexion:Disconnect() end)
	end

	local señuelo = ReplicatedStorage:FindFirstChild(nombre)
	if not señuelo then
		señuelo = Instance.new("RemoteEvent")
		señuelo.Name = nombre
		señuelo.Parent = ReplicatedStorage
	elseif not señuelo:IsA("RemoteEvent") then
		return
	end

	local conexion = señuelo.OnServerEvent:Connect(function(player)
		warn(string.format(
			"[AC-V1] %s ha disparado el honeypot «%s» (solo un script malicioso hace eso).",
			player.Name, nombre
		))
		if modoActivo == "observar" then
			return
		end
		player:Kick("[AC-V1] El Guardián de Movimiento te ha expulsado: manipulación de remotes.")
	end)

	honeypots[nombre] = { instancia = señuelo, conexion = conexion }
end

task.spawn(function()
	for _, nombre in ipairs(NOMBRES_HONEYPOT) do
		armarHoneypot(nombre)
	end
	while task.wait(30) do
		for _, nombre in ipairs(NOMBRES_HONEYPOT) do
			local registro = honeypots[nombre]
			if not registro or not registro.instancia or registro.instancia.Parent ~= ReplicatedStorage then
				armarHoneypot(nombre)
				warn(string.format("[AC-V1] Honeypot «%s» re-armado (había desaparecido del place).", nombre))
			end
		end
	end
end)

print(string.format(
	"[AC-V1.1] Guardián de Movimiento activo · modo=%s (Studio=%s) · límites: horizontal>=%d (escalable por WalkSpeed≤%d o acMaxSpeed admin), ascenso>=%d, teleport>%d studs/muestra · anti-rubber-band: cooldown %d s + presupuesto %d/%d s.",
	modoActivo, tostring(esStudio), LIMITE_HORIZONTAL, WALKSPEED_CONFIADO, LIMITE_ASCENSO,
	LIMITE_SALTO_POSICION, CORRECCION_MINIMA, PRESUPUESTO_CORRECCIONES, VENTANA_PRESUPUESTO
))
