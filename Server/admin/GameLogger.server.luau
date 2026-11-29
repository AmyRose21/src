--!strict
-- Server/admin/GameLogger.server.luau
-- Sistema de Logs Avanzado para Discord con Configuración Toggle
-- Ubicación: ServerScriptService/admin/GameLogger.server.luau

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- 1. Intentamos cargar el módulo con seguridad
local successLoad, SecureWebhook = pcall(function()
	return require(ServerScriptService.modules.SecureWebhook)
end)

if not successLoad then
	warn("❌ [GameLogger] CRÍTICO: No se encontró el módulo SecureWebhook en ServerScriptService/modules.")
	return
end

-- ============================================================================
-- ⚙️ CONFIGURACIÓN DE LOGS (ACTIVA O DESACTIVA AQUÍ)
-- ============================================================================
local LOG_CONFIG = {
	ENABLE_CHAT = false,        -- [OFF] Registro de mensajes del chat
	ENABLE_JOINS = true,        -- [ON] Entradas de jugadores
	ENABLE_ROUNDS = true,       -- [ON] Inicio y fin de rondas
	ENABLE_ITEMS = true,        -- [ON] Recolección de Anillos y Esmeraldas
	ENABLE_SUPER = true,        -- [ON] Transformaciones a Super Forma
	ENABLE_ANTICHEAT = true,    -- [ON] Alertas de distancias sospechosas
	ENABLE_DEBUG_START = true   -- [ON] Mensaje de "Servidor Iniciado"
}
-- ============================================================================

-- TU URL DE WEBHOOK
-- [SEGURIDAD P0] WEBHOOK VIEJO ELIMINADO (estaba embebido aquí y el place
-- ya circuló decompilado: hay que asumirlo filtrado). Pasos:
--   1) En Discord: Editar canal -> Integraciones -> Webhooks -> borrá el viejo.
--   2) Creá uno NUEVO y pegá su URL entre las comillas de WEBHOOK_URL.
-- Mientras esté vacía, los logs no se envían (SendLog lo saltea con 1 warn).
local WEBHOOK_URL = ""
local webhookPendienteAvisado = false

-- Referencias del Juego
local globalFolder = ServerScriptService:WaitForChild("global")
local signals = globalFolder:WaitForChild("signals")
local remotes = ReplicatedStorage:WaitForChild("remotes")
local actionsRemote = remotes:WaitForChild("actions")

-- Colores para los Embeds (Formato Decimal)
local COLORS = {
	START = 65280,         -- Verde
	END = 16711680,        -- Rojo
	ITEM = 16776960,       -- Amarillo
	ALERT = 16744192,      -- Naranja
	CHAT = 3447003,        -- Azul claro
	PLAYER_JOIN = 3426654  -- Turquesa
}

-- Función Maestra de Envío
local function SendLog(title: string, description: string, color: number, fields: {any}?)
	-- [SEGURIDAD P0] Guard: sin webhook configurado no se intenta enviar nada.
	if WEBHOOK_URL == "" then
		if not webhookPendienteAvisado then
			webhookPendienteAvisado = true
			warn("[GameLogger] WEBHOOK_URL vacía: rotá el webhook viejo en Discord y pegá el nuevo en la constante WEBHOOK_URL de arriba.")
		end
		return
	end
	local serverId = game.JobId ~= "" and game.JobId or "Studio/Local"
	
	local messageData = {
		username = "TDR Watchdog",
		avatar_url = "https://i.imgur.com/4M34hi2.png",
		embeds = {
			{
				title = title,
				description = description,
				color = color,
				fields = fields or {},
				footer = {
					text = "Server ID: " .. serverId .. " | TDR Logs"
				},
				timestamp = DateTime.now():ToIsoDate()
			}
		}
	}

	local sent, status, _ = SecureWebhook.generic(WEBHOOK_URL, messageData)
	
	if not sent then
		warn("⚠️ [GameLogger] Fallo al enviar log a Discord: " .. tostring(status))
	end
end

-- ============================================================================
-- PRUEBA DE INICIO
-- ============================================================================
task.spawn(function()
	if not LOG_CONFIG.ENABLE_DEBUG_START then return end
	
	print("🔵 [GameLogger] Iniciando prueba de conexión con Discord...")
	local testPayload = {
		username = "TDR System",
		embeds = {{
			title = "🟢 Servidor Conectado - GameLogger Activo",
			description = "El sistema de logs está en línea y monitoreando el servidor.",
			color = COLORS.START
		}}
	}
	local success = SecureWebhook.generic(WEBHOOK_URL, testPayload)
	if success then
		print("✅ [GameLogger] Conexión establecida. Logs activos.")
	else
		warn("❌ [GameLogger] Error conectando al Webhook. Revisa la URL y los permisos HTTP.")
	end
end)

-- ============================================================================
-- 1. MONITOREO DE JUGADORES (Entrada)
-- ============================================================================
Players.PlayerAdded:Connect(function(player)
	if not LOG_CONFIG.ENABLE_JOINS then return end

	SendLog(
		"📥 Jugador Entró",
		"Un nuevo jugador se ha unido al servidor.",
		COLORS.PLAYER_JOIN,
		{
			{ name = "Nombre", value = player.Name, inline = true },
			{ name = "UserID", value = tostring(player.UserId), inline = true }
		}
	)
end)


-- ============================================================================
-- 2. MONITOREO DE RONDAS
-- ============================================================================

signals.roundStarted.Event:Connect(function(players, mapInfo)
	if not LOG_CONFIG.ENABLE_ROUNDS then return end

	local mapName = mapInfo and mapInfo.mapData and mapInfo.mapData.name or "Desconocido"
	local playerCount = #players

	SendLog("🏁 Ronda Iniciada", "Nueva partida en curso.", COLORS.START, {
		{ name = "Mapa", value = mapName, inline = true },
		{ name = "Jugadores", value = tostring(playerCount), inline = true }
	})
end)

signals.roundEnded.Event:Connect(function()
	if not LOG_CONFIG.ENABLE_ROUNDS then return end
	SendLog("🛑 Ronda Finalizada", "La partida ha terminado.", COLORS.END)
end)

-- ============================================================================
-- 3. MONITOREO DE ÍTEMS (Anillos Rojos)
-- ============================================================================

actionsRemote.OnServerEvent:Connect(function(player, actionName, instance)
	if actionName == "ringCollected" then
		local char = player.Character
		local distStr = "N/A"
		local isSuspicious = false
		
		if char and char.PrimaryPart and typeof(instance) == "Instance" and instance:IsA("BasePart") then
			local distance = (char.PrimaryPart.Position - instance.Position).Magnitude
			distStr = tostring(math.floor(distance)) .. " studs"
			if distance > 15 then isSuspicious = true end
		end
		
		-- Filtrado por configuración
		if isSuspicious then
			if not LOG_CONFIG.ENABLE_ANTICHEAT then return end
			SendLog("⚠️ ALERTA: Anillo Sospechoso", "Jugador recogió un anillo desde muy lejos.", COLORS.ALERT, {
				{ name = "Jugador", value = player.Name, inline = true },
				{ name = "Distancia", value = distStr, inline = true }
			})
		else
			if not LOG_CONFIG.ENABLE_ITEMS then return end
			SendLog("💍 Anillo Rojo", "Jugador encontró un anillo.", COLORS.ITEM, {
				{ name = "Jugador", value = player.Name, inline = true },
				{ name = "Distancia", value = distStr, inline = true }
			})
		end
	end
end)

-- ============================================================================
-- 4. FUNCIÓN GLOBAL (Para Esmeraldas, Super Formas y CHAT)
-- ============================================================================

_G.LogGameEvent = function(eventType: string, player: Player, details: string)
	-- Filtros de Configuración
	if eventType == "Chat" and not LOG_CONFIG.ENABLE_CHAT then return end
	if eventType == "Emerald" and not LOG_CONFIG.ENABLE_ITEMS then return end
	if eventType == "SuperForm" and not LOG_CONFIG.ENABLE_SUPER then return end

	-- Lógica de envío
	if eventType == "Emerald" then
		SendLog("💎 Chaos Emerald", player.Name .. " recogió: " .. details, COLORS.ITEM)
		
	elseif eventType == "SuperForm" then
		SendLog("🔥 TRANSFORMACIÓN SUPER", "¡" .. player.Name .. " ACTIVÓ SUPER FORMA!", COLORS.ALERT)
		
	elseif eventType == "Chat" then
		SendLog("💬 Chat Global", details, COLORS.CHAT, {
			{ name = "Usuario", value = player.Name, inline = true },
			{ name = "ID", value = tostring(player.UserId), inline = true }
		})
	end
end

print("✅ [GameLogger] Módulo cargado con configuración personalizada.")