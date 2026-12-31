--[[
    ╔══════════════════════════════════════════════════════════════════════════╗
    ║  MapDiet · S69 · HERRAMIENTA DE STUDIO  (NO es un script del juego)      ║
    ╚══════════════════════════════════════════════════════════════════════════╝
    Adelgaza los mapas de ServerStorage.maps siguiendo el reporte de Studio de
    la dueña (decales duplicados, luces dinámicas, partículas, uniones, partes
    sin anclar, transparencia, sonidos duplicados). Los mapas SON assets de
    Studio (no viven en el repo), por eso esto se ejecuta UNA VEZ en Studio.

    CÓMO USARLO
      1. Abre el place en Studio en modo EDICIÓN (sin darle a Play).
      2. Pega TODO este archivo en la Command Bar (pestaña View → Command Bar)
         y pulsa Enter. (Si el pegado de varias líneas da problemas: guarda el
         texto como plugin local con un botón que haga `loadstring(código)()`.)
      3. Por defecto APLICAR = false → SOLO INFORMA, no cambia nada. Lee la
         tabla por mapa en la Output.
      4. Cuando quieras aplicar, cambia `local APLICAR = false` a `true` y
         ejecútalo otra vez. Todo queda en un solo punto del historial:
         Ctrl+Z (una vez) deshace todos los cambios.

    QUÉ ELIMINA CON APLICAR = true (solo cosas que NO SE VEN, el mapa queda igual):
      · Decales/Texturas invisibles: Transparency >= 1 o sin imagen (Texture = "").
      · Decales/Texturas "huérfanas": su padre no es una parte (no se dibujan).
      · Decales/Texturas en una cara de un bloque TAPADA por completo por otra
        parte opaca delante (la cara está pegada a otra parte). Se comprueba con
        física: 9 puntos de la cara cubiertos a dos profundidades. Solo cuentan
        como "tapa" bloques opacos (Part · Block); meshes, uniones y cuñas no.
        OJO: si una parte que tapa una cara se destruye durante el juego (una
        pared rompible), el decal que estaba detrás tampoco existirá ya.
      · Luces apagadas: Enabled = false, o Brightness = 0, o Range = 0.

    QUÉ SOLO INFORMA (cambiarlo altera el aspecto o la mecánica: decides tú):
      · Luces con sombras (Shadows = true): las más caras. Bajar a 0-2 por zona.
      · Decales/Texturas totales: si un mapa tiene miles con pocas imágenes
        distintas, lo ideal es rehacerlo con MaterialVariant/SurfaceAppearance.
      · Partes sin anclar (coste de física en el servidor): anclar decoración.
      · Uniones, meshes, cristal, reflejos y partes transparentes (coste de
        render). Sonidos (y cuántas imágenes de sonido distintas comparten).
      · Emisores de partículas (y los de Rate >= 50).

    Cada mapa se mueve a workspace un instante (las consultas de física solo
    funcionan allí) y se devuelve a su sitio SIEMPRE, aunque algo falle. Si en
    tu Studio "tapadas" saliera 0 en todos los mapas, es que el motor no
    respondió a las consultas en modo edición: no pasa nada, no se borra nada
    de más (solo se pierde esa parte de la limpieza).
]]
--!nonstrict

local APLICAR = false -- false = SOLO INFORMAR · true = aplicar (ver arriba)
local QUITAR_DECALS_TAPADAS = true
local MAPAS = { "ServerStorage", "maps" } -- ruta de la carpeta de mapas

local ChangeHistoryService = game:GetService("ChangeHistoryService")

-- ------------------------------------------------------------ resúmenes ----
local function nuevoResumen()
	return {
		decales = 0, decalInvisible = 0, decalHuerfana = 0, decalTapada = 0,
		luces = 0, luzApagada = 0, lucesConSombra = 0,
		partes = 0, sinAnclar = 0, transparentes = 0, unions = 0, meshes = 0, cristal = 0, reflejos = 0,
		sonidos = 0, sonidosEnBucle = 0, idsSonido = {},
		emisores = 0, emisoresIntensos = 0,
		eliminar = {}, -- instancias que NO se ven (solo se destruyen con APLICAR)
	}
end

local function sumar(total, res)
	for clave, valor in pairs(res) do
		if type(valor) == "number" then total[clave] += valor end
	end
	for id in pairs(res.idsSonido) do total.idsSonido[id] = true end
	for _, inst in ipairs(res.eliminar) do table.insert(total.eliminar, inst) end
end

-- ¿El decal/textura no tiene imagen? (Texture es un Content: su Source es "" si está vacío)
local function sinImagen(inst)
	local imagen = inst.Texture
	local ok, fuente = pcall(function() return imagen.Source end)
	if ok and type(fuente) == "string" then
		return fuente == ""
	end
	return imagen == ""
end

local function contar(t)
	local n = 0
	for _ in pairs(t) do n += 1 end
	return n
end

-- ------------------------------------------------- caras tapadas (física) ----
-- [Enum.NormalId] = { eje, signo } de la cara en el espacio local del bloque
local CARAS = {
	[Enum.NormalId.Front] = { eje = "Z", signo = -1 }, [Enum.NormalId.Back] = { eje = "Z", signo = 1 },
	[Enum.NormalId.Right] = { eje = "X", signo = 1 }, [Enum.NormalId.Left] = { eje = "X", signo = -1 },
	[Enum.NormalId.Top] = { eje = "Y", signo = 1 }, [Enum.NormalId.Bottom] = { eje = "Y", signo = -1 },
}
local OTROS_EJES = { X = { "Y", "Z" }, Y = { "X", "Z" }, Z = { "X", "Y" } }
local PROFUNDIDADES = { 0.08, 0.3 } -- se mira si la tapa está pegada o un poco separada

local function puntoDentro(parte, punto, margen)
	local q = parte.CFrame:PointToObjectSpace(punto)
	local s = parte.Size
	return math.abs(q.X) <= s.X / 2 + margen
		and math.abs(q.Y) <= s.Y / 2 + margen
		and math.abs(q.Z) <= s.Z / 2 + margen
end

-- ¿La cara `cara` del bloque `parte` está tapada por completo por bloques opacos delante?
local function caraTapada(parte, cara, params)
	local definicion = CARAS[cara]
	if not definicion then return false end
	local cf, tam = parte.CFrame, parte.Size
	local ejes = { X = cf.RightVector, Y = cf.UpVector, Z = -cf.LookVector }
	local normal = ejes[definicion.eje] * definicion.signo
	local ejeU, ejeV = OTROS_EJES[definicion.eje][1], OTROS_EJES[definicion.eje][2]
	local u, v = ejes[ejeU], ejes[ejeV]
	local semia, semib = tam[ejeU] / 2, tam[ejeV] / 2
	local centro = cf.Position + normal * (tam[definicion.eje] / 2)

	-- caja fina delante de la cara para preguntar al motor qué partes hay ahí
	local caja = CFrame.fromMatrix(centro + normal * 0.28, u, normal, v) -- X = u, Y = normal, Z = v
	local tamCaja = Vector3.new(semia * 2 + 0.1, 0.5, semib * 2 + 0.1)
	params.FilterDescendantsInstances = { parte }
	local candidatas = workspace:GetPartBoundsInBox(caja, tamCaja, params)
	local opacas = {}
	for _, candidata in ipairs(candidatas) do
		if candidata.ClassName == "Part" and candidata.Shape == Enum.PartType.Block and candidata.Transparency == 0 then
			table.insert(opacas, candidata)
		end
	end
	if #opacas == 0 then return false end

	-- 9 puntos de la cara (centro, bordes y esquinas, con un pequeño margen)
	local margen = math.min(0.25, semia * 0.2, semib * 0.2)
	local desvios = { -(semia - margen), 0, semia - margen }
	local desviosV = { -(semib - margen), 0, semib - margen }
	for _, du in ipairs(desvios) do
		for _, dv in ipairs(desviosV) do
			local punto = centro + u * du + v * dv
			local cubierto = false
			for _, profundidad in ipairs(PROFUNDIDADES) do
				local sondeado = punto + normal * profundidad
				for _, opaca in ipairs(opacas) do
					if puntoDentro(opaca, sondeado, 0.05) then
						cubierto = true
						break
					end
				end
				if cubierto then break end
			end
			if not cubierto then return false end
		end
	end
	return true
end

-- ------------------------------------------------------------ análisis ------
local function analizarMapa(mapa, res, params)
	for _, inst in ipairs(mapa:GetDescendants()) do
		local cn = inst.ClassName
		if cn == "Decal" or cn == "Texture" then
			res.decales += 1
			local padre = inst.Parent
			if inst.Transparency >= 1 or sinImagen(inst) then
				res.decalInvisible += 1
				table.insert(res.eliminar, inst)
			elseif not (padre and padre:IsA("BasePart")) then
				res.decalHuerfana += 1
				table.insert(res.eliminar, inst)
			elseif QUITAR_DECALS_TAPADAS
				and padre.ClassName == "Part" and padre.Shape == Enum.PartType.Block
				and caraTapada(padre, inst.Face, params) then
				res.decalTapada += 1
				table.insert(res.eliminar, inst)
			end
		elseif cn == "PointLight" or cn == "SpotLight" or cn == "SurfaceLight" then
			res.luces += 1
			if inst.Shadows then res.lucesConSombra += 1 end
			if not inst.Enabled or inst.Brightness <= 0 or inst.Range <= 0 then
				res.luzApagada += 1
				table.insert(res.eliminar, inst)
			end
		elseif inst:IsA("BasePart") then
			res.partes += 1
			if not inst.Anchored then res.sinAnclar += 1 end
			if inst.Transparency > 0 then res.transparentes += 1 end
			if cn == "UnionOperation" then res.unions += 1 end
			if cn == "MeshPart" then res.meshes += 1 end
			if inst.Material == Enum.Material.Glass then res.cristal += 1 end
			if inst.Reflectance > 0 then res.reflejos += 1 end
		elseif cn == "Sound" then
			res.sonidos += 1
			res.idsSonido[inst.SoundId] = true
			if inst.Looped and inst.Playing then res.sonidosEnBucle += 1 end
		elseif cn == "ParticleEmitter" then
			res.emisores += 1
			if inst.Rate >= 50 then res.emisoresIntensos += 1 end
		end
	end
end

-- ------------------------------------------------------------ impresión ----
local function linea(mapa, res, aplicado)
	local quitar = #res.eliminar
	return string.format(
		"%s | decales %d (invisibles %d, huérfanas %d, tapadas %d) | luces %d (apagadas %d, con sombra %d) | "
			.. "sin anclar %d | uniones %d | meshes %d | transparentes %d | cristal %d | reflejos %d | "
			.. "sonidos %d (%d imágenes, %d en bucle) | emisores %d (%d intensos) | %s %d",
		mapa.Name, res.decales, res.decalInvisible, res.decalHuerfana, res.decalTapada,
		res.luces, res.luzApagada, res.lucesConSombra,
		res.sinAnclar, res.unions, res.meshes, res.transparentes, res.cristal, res.reflejos,
		res.sonidos, contar(res.idsSonido), res.sonidosEnBucle, res.emisores, res.emisoresIntensos,
		aplicado and "ELIMINADAS" or "eliminables", quitar
	)
end

-- ---------------------------------------------------------------- main ------
local carpeta = game
for _, nombre in ipairs(MAPAS) do
	carpeta = carpeta and carpeta:FindFirstChild(nombre) or nil
end
if not carpeta then
	warn("[MapDiet] No se encuentra " .. table.concat(MAPAS, " > ") .. ": no se ha hecho nada.")
	return
end

local temporal = Instance.new("Folder")
temporal.Name = "__MapDietTmp"
temporal.Parent = workspace
local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

local totales = nuevoResumen()
local inicio = os.clock()
local mapasOk, mapasConError = 0, 0
print(("[MapDiet] %s · %d mapas en %s"):format(APLICAR and "APLICAR cambios" or "SOLO INFORMAR (no cambia nada)", #carpeta:GetChildren(), table.concat(MAPAS, " > ")))
ChangeHistoryService:SetWaypoint("MapDiet: antes")

for _, mapa in ipairs(carpeta:GetChildren()) do
	local padreOriginal = mapa.Parent
	local res = nuevoResumen()
	local ok, err = pcall(function()
		mapa.Parent = temporal -- las consultas de física solo funcionan dentro de workspace
		task.wait() -- un frame: deja que el mundo de física incorpore las partes del mapa
		analizarMapa(mapa, res, params)
		if APLICAR then
			for _, inst in ipairs(res.eliminar) do inst:Destroy() end
		end
	end)
	mapa.Parent = padreOriginal -- SIEMPRE se devuelve, aunque haya fallado
	if ok then
		mapasOk += 1
		sumar(totales, res)
		print("   " .. linea(mapa, res, APLICAR))
	else
		mapasConError += 1
		warn(("[MapDiet] %s: error al analizar (el mapa se ha devuelto a su sitio sin cambios): %s"):format(mapa.Name, tostring(err)))
	end
end

temporal:Destroy()
ChangeHistoryService:SetWaypoint("MapDiet: después")
print(("[MapDiet] TOTAL (%d mapas, %d con error, %.1f s): %s"):format(mapasOk, mapasConError, os.clock() - inicio, linea({ Name = "TODOS" }, totales, APLICAR)))
if not APLICAR and #totales.eliminar > 0 then
	print("[MapDiet] Para eliminar las instancias que no se ven, pon `local APLICAR = true` al inicio y ejecuta esto otra vez (Ctrl+Z lo deshace todo).")
end
