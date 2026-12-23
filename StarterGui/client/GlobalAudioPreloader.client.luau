--!strict
-- AudioPreloader.client.luau (VERSIÓN DINÁMICA - CERO MANTENIMIENTO)
-- Lee automáticamente todo desde dataStorage (Cliente) y AmyMusicManager (Servidor)

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Referencia al módulo local
local dataStorage = require(script.Parent:WaitForChild("dataStorage"))
local remotes = ReplicatedStorage:WaitForChild("remotes")

local PRELOAD_QUEUE = {}

-- 1. RECOLECTAR DE DATASTORAGE (Música del Lobby, Mapas, Endings, etc.)
local function collectClientAudio()
	local soundtracks = dataStorage.requestAsset("soundtracks")
	local count = 0
	if soundtracks then
		for name, data in pairs(soundtracks) do
			if data[1] then
				table.insert(PRELOAD_QUEUE, data[1])
				count += 1
			end
		end
		print("[PRELOADER] Extraídos " .. count .. " audios de dataStorage (Mapas/Lobby).")
	end
end

-- 2. RECOLECTAR DEL SERVIDOR (Música de LMS, Super, etc.)
local function collectServerAudio()
	-- Esperamos a que el servidor cree la función (hasta 10 segundos de límite)
	local getAudioFunc = remotes:WaitForChild("GetServerAudioIDs", 10) :: RemoteFunction
	if getAudioFunc then
		local success, serverIDs = pcall(function()
			return getAudioFunc:InvokeServer()
		end)
		
		if success and serverIDs then
			local count = 0
			for _, id in ipairs(serverIDs) do
				table.insert(PRELOAD_QUEUE, id)
				count += 1
			end
			print("[PRELOADER] Extraídos " .. count .. " audios del Servidor (AmyMusicManager).")
		else
			warn("[PRELOADER] Falló la obtención de IDs del servidor.")
		end
	else
		warn("[PRELOADER] No se encontró el puente GetServerAudioIDs en los remotes.")
	end
end

-- [MODO BAJOS RECURSOS] En dispositivos de gama baja no se precarga la
-- música (mapas/lobby/LMS): es el mayor consumo de RAM del cliente.
-- Los SFX críticos siguen cargándose para no romper la jugabilidad.
local function isLowResourceModeActive(): boolean
	local getCfg = remotes:FindFirstChild("GetGUIConfigs", 5)
	if not getCfg or not getCfg:IsA("RemoteFunction") then
		return false
	end
	local ok, cfg = pcall(function()
		return getCfg:InvokeServer()
	end)
	return ok and type(cfg) == "table" and cfg["LowResourceMode_Active"] == true
end

-- 3. MOTOR DE DESCARGA ASÍNCRONO
local function startPreloading()
	task.spawn(function()
		-- [MODO BAJOS RECURSOS] Sin música si el modo está activo: solo SFX.
		if isLowResourceModeActive() then
			print("[PRELOADER] Modo Bajos Recursos activo: se omite la música (solo SFX críticos).")
		else
			-- Llenar la lista de reproducción dinámicamente
			collectClientAudio()
			collectServerAudio()
		end
		
		-- Añadimos los SFX críticos y nuevos para precarga forzada
		local extraSFX = {
			78482169223608,   -- Transform Start SFX
			116656719670647,  -- Silence SFX
			4516507682,       -- Bloqueo de Ladrona (Zoe)
			4612375233,       -- Evasión (Miss) / Peel Out
			6007425121,       -- Pasiva Spell Thief / Chime
			134171392550921,  -- Heat Wave Impacto
			9113399562,       -- Beep Sensor / Trampa
			9063170284,       -- Arm Cannon Carga (Zoe)
			376107717,        -- Arm Cannon Listo (Zoe)
			86342441238630,   -- Arm Cannon Disparo (Zoe)
			117106568138300,  -- Arm Cannon Impacto (Zoe)
			7699333859,       -- Homing Start
			162460823,        -- Homing Dash
			5086517804,       -- Homing Impact
			9113225979,       -- Impacto Genérico (Trampas/Clon)
			850177790,        -- Recolección Chaos Emerald
			106659650063895,  -- Proximidad Chaos Emerald
			8421058187,       -- Láser Beam (Tails/Zoe)
			89334943746523,   -- Drop Dash Sfx
			134566795784027,  -- Spring Sfx (Trampolín)
			121381348891986,  -- Evasión Kolossos/Spindash
			6881026094,       -- Impacto Buzzsaw/Daño
			
			-- [NUEVOS] Voces de Salto de Amy Prime
			80790788931180, 76180153534043, 136461900249322, 124430463131661,
			119614050673131, 99341266252028, 123915290940218, 80297251732231
		}
		
		for _, sfx in ipairs(extraSFX) do 
			table.insert(PRELOAD_QUEUE, sfx) 
		end

		local startTime = tick()
		local batch = {}
		local BATCH_SIZE = 5 -- Lotes pequeños para no congelar el juego al entrar
		local totalAssets = #PRELOAD_QUEUE
		
		print("[PRELOADER] Iniciando descarga dinámica de " .. totalAssets .. " audios...")
		
		for i, id in ipairs(PRELOAD_QUEUE) do
			local tempSound = Instance.new("Sound")
			
			-- Formateo seguro del ID
			local idStr = tostring(id)
			if not string.find(idStr, "rbxassetid://") then
				idStr = "rbxassetid://" .. idStr
			end
			
			tempSound.SoundId = idStr
			table.insert(batch, tempSound)
			
			-- Cargar por lotes
			if #batch >= BATCH_SIZE or i == totalAssets then
				pcall(function()
					ContentProvider:PreloadAsync(batch)
				end)
				
				-- Limpiar memoria RAM destruyendo instancias temporales
				for _, s in ipairs(batch) do
					s:Destroy()
				end
				table.clear(batch)
				
				task.wait(0.05)
			end
		end
		
		print(string.format("[PRELOADER] ✅ Pre-carga total completada en %.2f segundos.", tick() - startTime))
	end)
end

-- Ejecutar inmediatamente
startPreloading()