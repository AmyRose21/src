--------------------------------------------------------------------------------
-- SoulLogServer v1.0 · Diagnóstico del sistema Soul / Continue (SERVIDOR)
--------------------------------------------------------------------------------
-- UBICACIÓN: ServerScriptService > SoulLogServer   (Script normal)
--            ⚠ SOLO PARA DIAGNOSTICAR: quítalo cuando terminemos.
--
-- QUÉ HACE:
--   1. Vigila las muertes/respawns de la dueña (Amy) con marcas de tiempo.
--   2. Vigila TODO RemoteEvent cuyo nombre contenga: continue, continuar, soul,
--      alma, respawn, revivir, muerte, death, dead... e imprime quién lo dispara,
--      cuándo y con qué argumentos (para ver si el "continue reutilizado" se
--      dispara dos veces, en mal momento, o con datos raros).
--
-- CÓMO USARLO:
--   1. Install + Play (F5).
--   2. Muérete UNA vez como Amy y espera ~15 segundos.
--   3. Copia TODO el Output (View > Output) y pégamelo en el chat.
--------------------------------------------------------------------------------

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--════════════════ CONFIG ════════════════
local OBSERVAR_TODOS = false            -- true = vigilar a todos los jugadores
local NOMBRES_DUENA = { "Amy" }         -- nombre de cuenta o DisplayName de Amy
local PATRONES_REMOTE = {
	"continue", "continuar", "soul", "alma",
	"respawn", "revivir", "muerte", "death", "dead", "reanimar",
}

--════════════════ NÚCLEO ════════════════
local t0 = os.clock()
local function marca()
	return string.format("[%08.3f]", os.clock() - t0)
end
local function log(msg)
	print("[SOUL-S] " .. marca() .. " " .. msg)
end

local function esObjetivo(player)
	if OBSERVAR_TODOS then return true end
	for _, n in ipairs(NOMBRES_DUENA) do
		if player.Name:lower() == n:lower() or player.DisplayName:lower() == n:lower() then
			return true
		end
	end
	return false
end

--════════════════ REMOTES VIGILADOS ════════════════
local remotesConectados = {}

local function esRemoteSoul(nombre)
	local n = nombre:lower()
	for _, p in ipairs(PATRONES_REMOTE) do
		if n:find(p, 1, true) then return true end
	end
	return false
end

local function conectarRemote(r)
	if remotesConectados[r] then return end
	remotesConectados[r] = true
	log("👁 RemoteEvent vigilado: " .. r:GetFullName())
	r.OnServerEvent:Connect(function(jugador, ...)
		local args = {}
		for i, v in ipairs({ ... }) do
			args[i] = tostring(v)
		end
		log("▶ " .. r.Name .. " ← " .. jugador.Name
			.. (#args > 0 and (" · args: " .. table.concat(args, " | ")) or " · (sin args)"))
	end)
end

local function escanearRemotes()
	for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
		if d:IsA("RemoteEvent") and esRemoteSoul(d.Name) then
			conectarRemote(d)
		end
	end
end

escanearRemotes()
ReplicatedStorage.DescendantAdded:Connect(function(d)
	if d:IsA("RemoteEvent") and esRemoteSoul(d.Name) then
		conectarRemote(d)
	end
end)

--════════════════ MUERTE / RESPAWN DE AMY ════════════════
local function vigilar(player)
	if not esObjetivo(player) then return end
	log("jugador vigilado: " .. player.Name)

	player.CharacterAdded:Connect(function(c)
		log("🧍 " .. player.Name .. " → personaje NUEVO (" .. c.Name .. ") — ¿respawn correcto?")
		local hum = c:WaitForChild("Humanoid", 10)
		if hum then
			hum.Died:Connect(function()
				local raiz = c:FindFirstChild("HumanoidRootPart")
				log("💀 " .. player.Name .. " MURIÓ · salud=" .. math.floor(hum.Health)
					.. " · pos=" .. (raiz and tostring(raiz.Position) or "?"))
				task.delay(6, function()
					log("⏱ 6s tras la muerte de " .. player.Name)
				end)
				task.delay(12, function()
					log("⏱ 12s tras la muerte de " .. player.Name
						.. " — si no hubo 'personaje NUEVO' entre estas 2 líneas = el continue/timer está atascado")
				end)
			end)
		end
		c.AncestryChanged:Connect(function(_, padre)
			if padre == nil then
				log("🧹 " .. player.Name .. " → personaje ELIMINADO del árbol (fin de animación de alma o respawn)")
			end
		end)
	end)

	player.CharacterRemoving:Connect(function(c)
		log("📤 " .. player.Name .. " → CharacterRemoving (" .. c.Name .. ")")
	end)
end

Players.PlayerAdded:Connect(vigilar)
for _, p in ipairs(Players:GetPlayers()) do
	vigilar(p)
end

log("diagnóstico ACTIVO · muérete una vez como Amy, espera 15s y pásame el Output completo")
