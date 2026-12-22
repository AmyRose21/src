--!native
--!strict
-- ============================================================
-- [NUEVO: PURSUIT EN TD] wingbeat.luau (Dante)
-- Cliente de WINGBEAT (Q): reproduce el flujo del dump en su mitad
-- cliente (la que es del cliente de verdad):
--   1. PREPARE: apunta hacia la camara, JumpPower=0, anim prepare.
--      Mouse1/R2/Boton movil = lanzar. Timeout 2.8s (666 ticks del dump).
--   2. LANZAR: anim leap, BodyVelocity NO (el servidor mueve con
--      LinearVelocity validado), fire danteWingbeatLaunch(direction).
--   3. El servidor: impulso, iframes, hitbox de colision, stun.
-- Cancel durante prepare -> danteWingbeatCancel (cooldown 10s).
--
-- Patron cooldown: sonic/dropDash (checkForCooldowns/secureLocal).
-- ============================================================

local v0 = {}
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

v0.setWingbeat = function(character, hrp, humanoid, cooldownsFolder, abilityRemote, abilitiesUI, animationsTable, shortcuts, debris, stats)
	local preparing = false
	local launchConn = nil
	local inputConns = {}

	-- animaciones del rig (carpeta Animations del Dante: WingbeatPrepare/
	-- WingbeatLeap/WingbeatHit), fallback al placeholder del init.
	local function loadAnim(name: string): AnimationTrack?
		local anims = character:FindFirstChild("Animations")
		local anim = anims and anims:FindFirstChild(name)
		if anim and anim:IsA("Animation") then
			local animator = humanoid:FindFirstChildOfClass("Animator")
			if animator then
				return animator:LoadAnimation(anim)
			end
		end
		return animationsTable[name] or nil
	end

	local function stopPrepare()
		preparing = false
		for _, conn in ipairs(inputConns) do
			conn:Disconnect()
		end
		table.clear(inputConns)
		if launchConn then launchConn:Disconnect(); launchConn = nil end
		if humanoid.Parent then
			humanoid.JumpPower = 60
		end
	end

	local function launch()
		if not preparing then return end
		stopPrepare()

		-- direccion: hacia donde mira la camara (dump: ViewportPointToRay)
		local camera = workspace.CurrentCamera
		local vp = camera.ViewportSize / 2
		local ray = camera:ViewportPointToRay(vp.X, vp.Y, 0)
		local direction = ray.Direction
		if direction.Y < 0 then
			-- el dump evita picar hacia abajo directo
			direction = Vector3.new(direction.X, 0.2, direction.Z)
		end
		direction = direction.Unit

		local leapTrack = loadAnim("WingbeatLeap")
		if leapTrack then
			leapTrack:Play(0.1)
			task.delay(5, function() leapTrack:Stop() end)
		end

		-- el servidor valida el vector y mueve al character
		abilityRemote:FireServer("danteWingbeatLaunch", direction)
	end

	v0.wingbeat = function(inputState)
		if inputState == Enum.UserInputState.Begin then
			if preparing then return end
			if shortcuts.checkForCooldowns(cooldownsFolder, "danteWingbeatCooldown") then return end
			if character.Parent == nil or hrp.Parent == nil then return end

			-- el server valida cooldown de nuevo; el local evita spam
			shortcuts.secureLocalCooldowns(cooldownsFolder, "danteWingbeatCooldown")
			v0.callWingbeat()
		end
	end

	v0.callWingbeat = function()
		preparing = true

		local prepareTrack = loadAnim("WingbeatPrepare")
		if prepareTrack then
			prepareTrack:Play(0.1)
		end

		humanoid.JumpPower = 0 -- dump: no saltar mientras apuntas

		-- lanzar con Mouse1 / R2 (dump InputBegan) o boton movil
		table.insert(inputConns, UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.KeyCode == Enum.KeyCode.ButtonR2 then
				launch()
			end
		end))

		-- timeout de prepare: 2.8s (666 * 1/240 del dump aprox)
		launchConn = task.delay(2.8, function()
			if preparing then
				-- timeout: cancelar sin gastar el cooldown completo
				if prepareTrack then prepareTrack:Stop() end
				stopPrepare()
				abilityRemote:FireServer("danteWingbeatCancel")
			end
		end)
	end

	-- keybind Q
	table.insert(inputConns, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.KeyCode == Enum.KeyCode.Q then
			if character.Parent and hrp.Parent then
				v0.wingbeat(Enum.UserInputState.Begin)
			end
		end
	end))

	-- limpiar al morir el character
	character.Destroying:Connect(function()
		stopPrepare()
	end)
end

return v0
