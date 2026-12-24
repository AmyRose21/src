--!strict
-- [PURSUITCORE MUNDO B] pursuitWorld =================================================
-- SESION 20 — "Dos mundos, un server" (idea de la usuaria).
--
-- QUÉ ES ESTE ARCHIVO: el REGISTRO CENTRAL del "mundo B" (PursuitCore).
-- Hasta S19, la pertenencia al mundo B estaba regada como excepciones
-- sueltas por 5+ archivos (morphs PURSUITCORE_NAMES, dataStorage lista
-- dante, healthbars shortcuts, selection, RigConverter anti-R15...).
-- Desde ahora TODO archivo consulta ESTE modulo y solo este: agregar un
-- personaje nuevo al mundo B = agregar una entrada aqui y nada mas.
--
-- [SESION 20b — UBICACION] Este ModuleScript debe vivir DONDE AMBOS lados
-- puedan requirearlo. Los LocalScripts NO ven ServerScriptService (no se
-- replica al cliente), por eso dataStorage/healthbars/intro (cliente) no
-- podian leerlo desde la carpeta del puente. Dos ubicaciones validas:
--   * REPLICATEDSTORAGE (recomendado): pegalo como
--     ReplicatedStorage/pursuitWorld (ModuleScript). Server y cliente lo
--     ven. El host lo busca alli si-falta.
--   * Carpeta del puente (ServerScriptService/game/misc/pursuitBridge):
--     solo el SERVER lo ve (morphs/standard). El host lo clona a
--     ReplicatedStorage al arrancar para que el cliente tambien lo tenga.
-- En ambos casos funciona igual; la lectura se hace con el helper de abajo.
--
-- REGLAS DEL MUNDO B (las mismas para todos sus personajes):
--   * Rig R15 nativo SE CONSERVA (jamás se convierte ni se destruye).
--   * Tamaño NATIVO: jamás ScaleTo/clamp de tamaño (inmune al anti-R15).
--   * Vida/barra/daño: por puente (healthBridge + hitReg pursuitDamageRequested).
--   * Selección/salida: mismo carrusel y mismo botón X del TD (S12-S16).
--   * Movimiento: su propio InputControl copiado (CharacterMovesets).
--   * NO usan: abilities HUD TD, tips TD propios, animaciones TD forzadas.
-- =====================================================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")

local world = {}

-- [REGISTRO] Una entrada por personaje del mundo B. La forma es la MISMA
-- que pursuitStandard.REGISTRY (ese sigue siendo el que alimenta al puente
-- host/character); este modulo lo extiende con lo que el lado TD necesita.
world.REGISTRY = {
	dante = {
		-- identidad
		displayName = "Dante",
		-- membresia del mundo B (la consultan morphs/dataStorage/selection)
		membership = true,
		-- inmunidad anti-R15: SIEMPRE true para el mundo B (regla fija)
		nativeR15 = true,
		-- tamaño: nil = tamaño nativo del rig, jamás escalar ni clampear
		customScale = nil,
		-- red de estadisticas fiel al juego de origen
		health = 100,
		walkSpeed = 16,
		runSpeed = 30,
		jumpPower = 50,
		-- movimiento: InputControl copiado de PursuitCore
		inputControl = true,
		-- movimiento propio del juego de origen (Quick Swing / Wingbeat)
		moveset = { "danteQuickSwing", "danteWingbeat" },
		-- tips del intro (S17)
		tips = {
			"Quick Swing is fast and cheap: use it to interrupt an exe mid-attack.",
			"Wingbeat launches Dante into the air — it can save you from grabs and dives.",
			"Last Man Surge activates when you're the last survivor standing: fight harder.",
		},
		-- iconos de barra de vida (S19: oficiales del juego de origen)
		healthbarIcons = { "danteQuickSwing", "danteWingbeat" },
		-- entrada del carrusel de seleccion (S12)
		selection = { dummyHeight = 5 },
	},
	-- Personajes futuros del mundo B (Mikaela, Nyan, ...) van AQUI con la
	-- misma forma. Con solo agregarlos, morphs/selection/healthbars/RigConverter
	-- los aceptan automaticamente (ver arriba: todos consultan este modulo).
}

-- [CONSULTA] ¿name pertenece al mundo B? (case-insensitive; nil-safe)
function world.isWorldMember(name: string?): boolean
	if not name then return false end
	local entry = world.REGISTRY[string.lower(name)]
	return entry ~= nil and (entry.membership ~= false)
end

-- [CONSULTA] Config completa por nombre (nil si no es del mundo B)
function world.getConfig(name: string?): {[string]: any}?
	if not name then return nil end
	return world.REGISTRY[string.lower(name)]
end

-- [CONSULTA] ¿el rig conserva su R15 nativo y tamaño propio?
-- Regla fija del mundo B: siempre true para miembros.
function world.keepsNativeR15(name: string?): boolean
	return world.isWorldMember(name)
end

-- [CONSULTA] Escala a aplicar (nil = JAMAS escalar; tamaño nativo)
function world.getScale(name: string?): number?
	local entry = world.getConfig(name)
	if not entry then return nil end
	return entry.customScale
end

-- [CONSULTA] Tips del intro para este personaje
function world.getTips(name: string?): {string}?
	local entry = world.getConfig(name)
	if not entry then return nil end
	return entry.tips
end

-- [CONSULTA] Iconos de barra de vida
function world.getHealthbarIcons(name: string?): {string}?
	local entry = world.getConfig(name)
	if not entry then return nil end
	return entry.healthbarIcons
end

-- [ARRANQUE] Reporte visible en consola: cuantos personajes del mundo B
-- estan registrados (ayuda a verificar la instalacion en un vistazo).
do
	local names = {}
	for name, _ in pairs(world.REGISTRY) do
		table.insert(names, name)
	end
	table.sort(names)
	print("[PursuitCore] [MUNDO B] pursuitWorld: " .. #names
		.. " personaje(s) en el registro (" .. table.concat(names, ", ") .. ").")

	-- [SESION 20b] Auto-publicacion: si este modulo corre en el SERVER y
	-- esta en la carpeta del puente (ServerScriptService), clonarse a
	-- ReplicatedStorage para que los LocalScripts (dataStorage, healthbars,
	-- intro/selection) tambien puedan requerirlo. Si ya hay un
	-- pursuitWorld en ReplicatedStorage (pegado a mano alli), no tocarlo.
	if RunService:IsServer() and ServerScriptService:IsAncestorOf(script) then
		local existing = ReplicatedStorage:FindFirstChild("pursuitWorld")
		if existing == nil then
			local clone = script:Clone()
			clone.Parent = ReplicatedStorage
			print("[PursuitCore] [MUNDO B] pursuitWorld publicado en ReplicatedStorage (los clientes ya pueden leer el registro).")
		end
	end
end

return world
