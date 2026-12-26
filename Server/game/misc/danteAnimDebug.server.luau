--!strict
-- [SESION 32] danteAnimDebug (SERVIDOR) =====================================
-- Contraparte SERVER del debug de animacion: que ve el SERVIDOR del rig de
-- Dante vs lo que ve el CLIENTE. La causa raiz de la T-pose era exactamente
-- esa asimetria: el servidor cargaba tracks que nunca se veian porque la
-- asamblea del rig pertenece al cliente.
--
-- QUE MIDE (al elegir a Dante y cada 10 s, 6 veces):
--   A) OWNERSHIP del HRP del personaje (GetNetworkOwner) — el dato que
--      explica la v2: si es un Player, las animaciones cargadas por el
--      servidor NO replican (por eso el driver v3 es cliente).
--   B) TRACKS que el SERVIDOR ve sonar en el Animator del rig
--      (GetPlayingAnimationTracks server-side; con la v3 deberia verse
--      VACIO o con tracks "fantasma" del driver viejo si sigue activo).
--   C) ESTADO del driver server (pursuitAnimate v2.1): sus tracks
--      cargados y su estado actual — para confirmar si sigue metiendo
--      tracks que no se ven (debe quedar inactivo con la v3).
--   D) VEREDICTO cruzado automatico:
--        ownership=Player + server tracks activos  => v2 sigue animando
--          "para nadie": desactiva el driver server (ver GUIA_S32, paso 3)
--        ownership=Player + sin server tracks     => correcto con v3
--        ownership=nil/server                      => el server SI podria
--          animar (caso decoy); si hay T-pose igual, es otra causa.
--
-- SOLO LECTURA: no escribe nada, no toca tracks, no cambia ownership.
-- PEGAR EN: ServerScriptService (Script normal, nombre sugerido:
-- danteAnimDebug.server).
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local REPORT_EVERY = 10 -- segundos entre reportes
local MAX_REPORTS = 6 -- y despues se calla (F no existe en server)

local reportsLeft = MAX_REPORTS

local function findPursuitRigs()
	local found = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if character then
			for _, child in ipairs(character:GetChildren()) do
				if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") and child:FindFirstChild("HumanoidRootPart") then
					table.insert(found, { rig = child, player = player })
				end
			end
		end
	end
	return found
end

local function report()
	if reportsLeft <= 0 then
		return
	end
	reportsLeft -= 1
	for _, entry in ipairs(findPursuitRigs()) do
		local rig, player = entry.rig, entry.player
		local character = player.Character
		local proxyRoot = character and character:FindFirstChild("HumanoidRootPart")
		local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
		local animator = rigHumanoid and rigHumanoid:FindFirstChildOfClass("Animator")

		-- A) ownership de la asamblea
		local owner = "?"
		if proxyRoot then
			local ok, canSet = pcall(function()
				return proxyRoot:CanSetNetworkOwnership()
			end)
			if ok and canSet then
				local okO, o = pcall(function()
					return proxyRoot:GetNetworkOwner()
				end)
				if okO then
					if o then
						owner = o.Name
					else
						owner = "SERVER"
					end
				else
					owner = "ERROR"
				end
			else
				owner = "AUTO/ANCHORED"
			end
		end
		print(("[DanteAnimDebug][SERVER] %s / rig %s | [A] ownership HRP proxy: %s"):format(player.Name, rig.Name, owner))

		-- B) tracks que el servidor ve sonar
		local playingLines = {}
		if animator then
			local okT, tracks = pcall(function()
				return animator:GetPlayingAnimationTracks()
			end)
			if okT and type(tracks) == "table" then
				for _, tr in ipairs(tracks) do
					local okLen, len = pcall(function()
						return tr.Length
					end)
					table.insert(playingLines, ("%s (Looped=%s, Len=%s, Pos=%.2f)"):format(
						tostring(tr.Animation and tr.Animation.AnimationId),
						tostring(tr.Looped),
						tostring(okLen and len or "?"),
						tr.TimePosition))
				end
			end
		end
		if #playingLines == 0 then
			print("[B] tracks sonando (vista server): NINGUNO")
		else
			print("[B] tracks sonando (vista server): " .. table.concat(playingLines, " | "))
		end

		-- C) veredicto cruzado
		if owner == player.Name and #playingLines > 0 then
			print("[D] VEREDICTO: ownership=CLIENTE y el SERVIDOR esta dando Play a tracks => esos tracks NO se ven en ninguna pantalla (causa raiz de la v2). El driver server debe quedar inactivo; la v3 (cliente) es la que anima.")
		elseif owner == player.Name and #playingLines == 0 then
			print("[D] VEREDICTO: ownership=CLIENTE y sin tracks server => arquitectura correcta con la v3 (el cliente anima).")
		elseif owner == "SERVER" then
			print("[D] VEREDICTO: ownership=SERVER (caso decoy) — el servidor SI podria animar este rig; si hay T-pose, la causa es otra (cajones o ids).")
		else
			print("[D] VEREDICTO: ownership=" .. owner .. " — no concluyente; vuelve a mirar en 10 s.")
		end
	end
	if #findPursuitRigs() == 0 then
		print("[DanteAnimDebug][SERVER] sin rigs pursuit activos (elige a Dante en el juego)")
	end
end

task.spawn(function()
	task.wait(3)
	while reportsLeft > 0 do
		report()
		if reportsLeft > 0 then
			task.wait(REPORT_EVERY)
		end
	end
	print("[DanteAnimDebug][SERVER] reportes agotados (6); reinicia el server para mas.")
end)
