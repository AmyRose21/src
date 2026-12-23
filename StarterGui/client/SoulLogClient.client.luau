--------------------------------------------------------------------------------
-- SoulLogClient v1.0 · Diagnóstico del sistema Soul / Continue (CLIENTE)
--------------------------------------------------------------------------------
-- UBICACIÓN: StarterPlayer > StarterPlayerScripts > SoulLogClient  (LocalScript)
--            ⚠ SOLO PARA DIAGNOSTICAR: quítalo cuando terminemos.
--
-- QUÉ HACE (lado cliente, lo que el servidor no puede ver):
--   1. Durante los 10 segundos posteriores a tu muerte, vigila QUÉ animaciones
--      se reproducen (la de alma, si se repite, si no se detiene...).
--   2. Vigila qué GUIs u objetos con nombre "continue/soul/alma..." aparecen
--      en PlayerGui (la GUI del continue reutilizado).
--   3. Vigila tu salud durante esa ventana.
--
-- CÓMO USARLO: igual que el del servidor — muérete una vez, espera ~15s,
-- copia el Output completo (el del cliente también) y pégamelo.
--------------------------------------------------------------------------------

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JUGADOR = Players.LocalPlayer

--════════════════ CONFIG ════════════════
local PATRONES = {
	"continue", "continuar", "soul", "alma",
	"respawn", "revivir", "muerte", "death", "dead", "reanimar",
}
local SEGUNDOS_VENTANA = 10

--════════════════ NÚCLEO ════════════════
local t0 = os.clock()
local function marca()
	return string.format("[%08.3f]", os.clock() - t0)
end
local function log(msg)
	print("[SOUL-C] " .. marca() .. " " .. msg)
end

local function coincide(nombre)
	local n = nombre:lower()
	for _, p in ipairs(PATRONES) do
		if n:find(p, 1, true) then return true end
	end
	return false
end

--════════════════ GUIs VIGILADAS ════════════════
local playerGui = JUGADOR:WaitForChild("PlayerGui")
playerGui.DescendantAdded:Connect(function(d)
	if coincide(d.Name) then
		log("🖥 + " .. d.ClassName .. " '" .. d.Name .. "' apareció en PlayerGui")
	end
end)
playerGui.DescendantRemoving:Connect(function(d)
	if coincide(d.Name) then
		log("🖥 - " .. d.ClassName .. " '" .. d.Name .. "' desapareció de PlayerGui")
	end
end)

--════════════════ PERSONAJE: MUERTE + ANIMACIONES ════════════════
local enVentana = false

local function vigilarPersonaje(c)
	local hum = c:WaitForChild("Humanoid", 10)
	if not hum then return end
	local animador = c:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5)

	hum.Died:Connect(function()
		enVentana = true
		log("💀 MUERTE local — ventana de vigilancia abierta (" .. SEGUNDOS_VENTANA .. "s)")
		task.delay(SEGUNDOS_VENTANA, function()
			enVentana = false
			log("ventana de vigilancia cerrada")
		end)
	end)

	hum.HealthChanged:Connect(function(h)
		if enVentana then
			log("❤ salud: " .. math.floor(h))
		end
	end)

	if animador then
		task.spawn(function()
			local previas = {}
			while c.Parent do
				if enVentana then
					local actuales = {}
					for _, track in ipairs(animador:GetPlayingAnimationTracks()) do
						actuales[track] = true
						if not previas[track] then
							local id = ""
							if track.Animation then
								id = tostring(track.Animation.AnimationId)
							end
							log("🎬 animación INICIADA: '" .. tostring(track.Name) .. "' · " .. id)
						end
					end
					for track in pairs(previas) do
						if not actuales[track] then
							log("🎬 animación detenida: '" .. tostring(track.Name) .. "'")
						end
					end
					previas = actuales
				end
				task.wait(0.3)
			end
		end)
	else
		log("⚠ sin Animator en el personaje — no puedo vigilar animaciones")
	end
end

if JUGADOR.Character then
	vigilarPersonaje(JUGADOR.Character)
end
JUGADOR.CharacterAdded:Connect(function(c)
	enVentana = false
	log("🧍 personaje local NUEVO — estado reiniciado")
	vigilarPersonaje(c)
end)

log("diagnóstico cliente ACTIVO · muérete una vez y pásame el Output (cliente y servidor)")
