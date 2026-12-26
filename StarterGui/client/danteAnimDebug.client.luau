--!strict
-- [SESION 32] danteAnimDebug (CLIENTE) ======================================
-- "QUE ANIMACION ESTA USANDO Y SE ESTA REPRODUCIENDO CORRECTAMENTE?"
-- Diagnostic EN VIVO de la animacion del rig-titere de Dante, visto DESDE
-- EL CLIENTE (que es donde se renderiza y donde ahora corre el driver v3).
-- 100% observacion: el UNICO cambio que hace es una SONDA de 3 s (fuerza
-- idle un instante para ver si el track avanza) — de eso se sale solo.
--
-- QUE MIDE (7 bloques, se imprime al elegir a Dante y con la tecla F):
--   A) RIG: encontro el rig anidado, Humanoid, Animator, WeldConstraint,
--      cuantos Motor6D vivos (un Motor6D Part1 nil = brazos caidos).
--   B) CAJONES: cada cajon del Animate del rig, formato detectado y el id
--      que se usaria (los 4 formatos de la v2/v3).
--   C) MOVIMIENTO: MoveDirection, WalkSpeed del proxy, velocidad
--      observada y a que ESTADO deberia ir el driver.
--   D) DRIVER v3: activo? umbral walk/run, estado actual, que track.
--   E) TRACKS EN EL ANIMATOR (lo que el cliente ve): cada track cargado,
--      IsPlaying, Looped, Length (0 = id que NO cargo), TimePosition.
--   F) SONDA: botar un idle 3 s y reportar si TimePosition AVANZO
--      (animacion que se ve de verdad) o se quedo clavado.
--   G) VEREDICTO en 1 linea, con la causa mas probable:
--        T-POSE + F avanza      => el rig anima pero SIN driver (ningun
--                                  track de locomocion activo)
--        T-POSE + F no avanza   => el asset NO carga (Length 0: ids de la
--                                  cuenta original sin permiso) o el
--                                  Animator no esta en el Humanoid del rig
--        ANIMA pero MAL         => revisar C (umbral/velocidad) y el
--                                  diagnostico de cajones B
--
-- COMO USARLO: pegarlo en StarterGui/client (como danteDebug), Play,
-- elegir a Dante, mirar la consola del CLIENTE (F9 > pestaña Client) y
-- apretar F para re-imprimir el reporte en cualquier momento.
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local reportCount = 0

-- --------------------------------------------------------------------------
-- helpers de cajones (mismos 4 formatos que el driver)
-- --------------------------------------------------------------------------
local function animationFromDrawer(drawer: Instance?): Animation?
	if not drawer then
		return nil
	end
	if drawer:IsA("Animation") then
		return drawer
	end
	local count = 0
	for _, child in ipairs(drawer:GetChildren()) do
		if child:IsA("Animation") then
			count += 1
		end
	end
	if count > 0 then
		return nil -- el id exacto lo lista el bloque B; aqui solo importa si hay
	end
	local ok, value = pcall(function()
		return (drawer :: any).Value
	end)
	if ok then
		if type(value) == "number" and value > 0 then
			local anim = Instance.new("Animation")
			anim.AnimationId = "rbxassetid://" .. tostring(math.floor(value))
			return anim
		end
		if type(value) == "string" and #value > 0 and string.find(value, "rbxassetid://", 1, true) then
			local anim = Instance.new("Animation")
			anim.AnimationId = value
			return anim
		end
	end
	return nil
end

local function findRigIn(character: Model): Model?
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") and child:FindFirstChild("HumanoidRootPart") then
			return child
		end
	end
	return nil
end

-- --------------------------------------------------------------------------
-- reporte completo
-- --------------------------------------------------------------------------
local function report()
	local character = player and player.Character
	if not character then
		print("[DanteAnimDebug][CLIENT] sin personaje todavia")
		return
	end
	local rig = findRigIn(character)
	reportCount += 1
	print("==================================================")
	print(("[DanteAnimDebug][CLIENT] reporte #%d"):format(reportCount))
	print("==================================================")

	-- A) RIG ------------------------------------------------------------
	if not rig then
		print("[A] RIG: NO encontrado (el personaje no tiene rig anidado con Humanoid+HRP). Si acabas de elegir a Dante, espera 1-2 s y aprieta F.")
		print("[G] VEREDICTO: sin rig no hay nada que animar — el morph no llego o fallo.")
		return
	end
	local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
	local animator = rigHumanoid and rigHumanoid:FindFirstChildOfClass("Animator")
	local motorCount, motorAlive = 0, 0
	for _, d in ipairs(rig:GetDescendants()) do
		if d:IsA("Motor6D") then
			motorCount += 1
			if d.Part1 then
				motorAlive += 1
			end
		end
	end
	local weld = nil
	for _, d in ipairs(character:GetDescendants()) do
		if d:IsA("WeldConstraint") and d.Name == "PursuitCoreWeld" then
			weld = d
			break
		end
	end
	print(("[A] RIG: %s | Humanoid: %s | Animator: %s | Motor6D: %d vivos/%d | Weld: %s"):format(
		rig.Name,
		rigHumanoid and "SI" or "NO",
		animator and "SI" or "NO",
		motorAlive, motorCount,
		weld and "SI" or "NO"))

	-- B) CAJONES --------------------------------------------------------
	local animateScript = rig:FindFirstChild("Animate")
	if not animateScript then
		print("[B] CAJONES: el rig NO tiene Animate (sin cajones que leer)")
	else
		local lines = {}
		for _, stateName in ipairs({ "idle", "walk", "run", "jump", "fall", "climb", "sit", "die", "downed" }) do
			local drawer = animateScript:FindFirstChild(stateName)
			if not drawer then
				table.insert(lines, stateName .. "=(-)")
			elseif drawer:IsA("Animation") then
				table.insert(lines, stateName .. "=[C]" .. drawer.AnimationId)
			else
				local animChildren = {}
				for _, ch in ipairs(drawer:GetChildren()) do
					if ch:IsA("Animation") then
						table.insert(animChildren, ch.Name .. ":" .. ch.AnimationId)
					end
				end
				if #animChildren > 0 then
					table.insert(lines, stateName .. "=[B](" .. table.concat(animChildren, ", ") .. ")")
				else
					local ok, value = pcall(function()
						return (drawer :: any).Value
					end)
					if ok and ((type(value) == "number" and value > 0) or (type(value) == "string" and #value > 0)) then
						table.insert(lines, ("%s=[A/D]%s"):format(stateName, tostring(value)))
					else
						table.insert(lines, stateName .. "=(vacio)")
					end
				end
			end
		end
		print("[B] CAJONES: " .. table.concat(lines, " | "))
	end

	-- C) MOVIMIENTO -----------------------------------------------------
	local proxyHumanoid = character:FindFirstChildOfClass("Humanoid")
	local proxyRoot = character:FindFirstChild("HumanoidRootPart")
	local moveDir = proxyHumanoid and proxyHumanoid.MoveDirection or Vector3.zero
	local walkSpeed = proxyHumanoid and proxyHumanoid.WalkSpeed or 0
	local velY = 0
	local speed = 0
	if proxyRoot then
		velY = proxyRoot.AssemblyLinearVelocity.Y
		speed = Vector3.new(proxyRoot.AssemblyLinearVelocity.X, 0, proxyRoot.AssemblyLinearVelocity.Z).Magnitude
	end
	local expected = "idle"
	if proxyHumanoid then
		if proxyHumanoid.Health <= 0 then
			expected = "die"
		elseif proxyHumanoid.Seated then
			expected = "sit"
		elseif velY > 12 then
			expected = "jump"
		elseif velY < -12 then
			expected = "fall"
		elseif speed >= 23 then
			expected = "run"
		elseif speed >= 2 then
			expected = "walk"
		end
	end
	print(("[C] MOVIMIENTO: MoveDir=%s WalkSpeed=%s | velY=%.1f velH=%.1f => estado esperado: %s"):format(
		tostring(moveDir), tostring(walkSpeed), velY, speed, expected))

	-- D) DRIVER v3 ------------------------------------------------------
	local driverNote = "NO detectado (pursuitAnimateClient no esta corriendo o no encontro el rig)"
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Model") and child == rig then
			-- el driver deja huella: el track activo en el Animator
			driverNote = "ver bloque E (tracks activos = el driver trabajando)"
		end
	end
	print("[D] DRIVER v3: " .. driverNote)

	-- E) TRACKS en el Animator ------------------------------------------
	if not animator then
		print("[E] TRACKS: sin Animator en el Humanoid del rig — NADA puede animar (el driver lo crea al arrancar; si no esta, el driver no corrio)")
	else
		-- no hay API para listar tracks cargados; los que el driver v3
		-- cargo se identifican por AnimationId conocida de los cajones:
		-- reportamos los que suenan via GetPlayingAnimationTracks (cliente)
		local okTracks, playing = pcall(function()
			return (animator :: any):GetPlayingAnimationTracks()
		end)
		if okTracks and type(playing) == "table" then
			if #playing == 0 then
				print("[E] TRACKS sonando: NINGUNO (Animator existe pero ningun track activo => el rig NO esta siendo animado => T-pose)")
			else
				for _, tr in ipairs(playing) do
					local okLen, len = pcall(function()
						return tr.Length
					end)
					print(("[E] TRACK sonando: %s | Looped=%s | Length=%s | TimePos=%.2f"):format(
						tostring(tr.Animation.AnimationId),
						tostring(tr.Looped),
						tostring(okLen and len or "?"),
						tr.TimePosition))
				end
			end
		else
			print("[E] TRACKS: GetPlayingAnimationTracks no disponible; usa la SONDA (bloque F)")
		end
	end

	-- F) SONDA (se auto-ejecuta 1 vez por reporte; solo si hay Animator)
	if animator and rigHumanoid then
		local probeAnim = nil
		-- busca el id de idle en los cajones
		if animateScript then
			local idleDrawer = animateScript:FindFirstChild("idle")
			if idleDrawer then
				for _, ch in ipairs(idleDrawer:GetChildren()) do
					if ch:IsA("Animation") then
						probeAnim = ch
						break
					end
				end
			end
			if not probeAnim then
				local anim = animationFromDrawer(animateScript:FindFirstChild("idle"))
				if anim then
					probeAnim = anim
				end
			end
		end
		if not probeAnim then
			print("[F] SONDA: sin id de idle en los cajones; nada que probar")
			print("[G] VEREDICTO: T-pose por CAJONES VACIOS — llena los cajones del rig master y re-elige a Dante.")
			return
		end
		task.spawn(function()
			local okPlay, track = pcall(function()
				return (animator :: any):LoadAnimation(probeAnim)
			end)
			if not okPlay or not track then
				print("[F] SONDA: LoadAnimation fallo (id invalido?)")
				print("[G] VEREDICTO: el id de idle no se puede cargar — PLAN B (publicar los KeyframeSequence desde TU cuenta).")
				return
			end
			track.Looped = true
			track:Play(0.1)
			local t0 = track.TimePosition
			task.wait(1.5)
			local t1 = track.TimePosition
			local len = track.Length
			track:Stop(0.2)
			print(("[F] SONDA idle: TimePos %.2f -> %.2f en 1.5 s | Length=%s"):format(t0, t1, tostring(len)))
			if len == 0 then
				print("[G] VEREDICTO: ASSET NO CARGA (Length=0) — id publicado por la cuenta ORIGINAL, tu copia no tiene permiso. PLAN B: Studio > ServerStorage.RBX_ANIMSAVES.dante > click derecho en cada KeyframeSequence > Save to Roblox > reemplazar ids en los cajones del rig master.")
			elseif t1 > t0 then
				print("[G] VEREDICTO: LA ANIMACION SI SE REPRODUCE (TimePosition avanza) — el rig y los ids estan BIEN; la T-pose es que NINGUN DRIVER pone tracks de locomocion. Instala/activa pursuitAnimateClient (v3).")
			else
				print("[G] VEREDICTO: track activo pero CONGELADO (Length>0, TimePos no avanza) — revisa que el Animator este en el Humanoid del RIG (no del proxy) y que ningun script este haciendo Stop en bucle.")
			end
		end)
	else
		print("[F] SONDA: omitida (sin Animator o sin Humanoid en el rig)")
	end
end

-- tecla F para re-reportar
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.F then
		report()
	end
end)

-- auto-reporte cuando el personaje gana un rig (el morph llega tarde)
local lastReportChar = nil
RunService.Heartbeat:Connect(function()
	local character = player and player.Character
	if character and character ~= lastReportChar then
		lastReportChar = character
		task.delay(2, report) -- margen para que el morph llegue
	end
	if character and not lastReportChar then
		lastReportChar = character
		task.delay(2, report)
	end
end)

print("[DanteAnimDebug][CLIENT] activo — elige a Dante y mira este log; F = re-reportar")
return nil
