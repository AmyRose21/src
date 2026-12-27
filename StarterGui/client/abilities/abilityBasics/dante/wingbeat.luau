-- [SESION 38 · DANTE NATIVO TD] abilityBasics/dante/wingbeat.luau ==========
-- Q — el vuelo alado del original (352 l), re-hecho con el PATRON del TD
-- (tailsdoll/fly.luau): RenderStepped + AssemblyLinearVelocity hacia la
-- camara (80 + 20 up — valores originales), corte por stun/knock/muerte,
-- golpe aereo (hitbox local 7.5x7x7.5 @ (0,-0.5,0) rango 3 → FireServer
-- "wingbeatHit" con la victima; el servidor stunea y responde
-- "wingbeatFace" para girar). Fin/cancel: FireServer("wingbeatEnd").
-- ============================================================================

local v0 = {}

v0.setWingbeat = function(abilityRemote, character, humanoid, hrp, camera, runService, shortcuts, cooldownsFolder)
	local flyConn = nil
	local isWingbeatActive = false
	local isPreparing = false

	-- cooldowns del HUD (patron knuckles; el conteo real lo crea el server)
	local cdFolder = cooldownsFolder
	if not cdFolder then
		local displayPlayers = game:GetService("ReplicatedStorage"):FindFirstChild("displayPlayers")
		local myDisplay = displayPlayers and displayPlayers:FindFirstChild(game.Players.LocalPlayer.Name)
		cdFolder = myDisplay and myDisplay:FindFirstChild("cooldowns")
	end

	-- animaciones del rig (WingbeatPrepare/WingbeatLeap como Animation
	-- hijos del rig de Dante; si no están, el vuelo funciona igual).
	local anims = {}
	if humanoid then
		for _, name in ipairs({ "WingbeatPrepare", "WingbeatLeap" }) do
			local anim = character:FindFirstChild(name, true)
			if anim and anim:IsA("Animation") then
				local okA, trackA = pcall(function()
					return humanoid:LoadAnimation(anim)
				end)
				if okA then
					trackA.Name = name
					anims[name] = trackA
				end
			end
		end
	end

	local function stopFlight(soft)
		if flyConn then
			flyConn:Disconnect()
			flyConn = nil
		end
		if isWingbeatActive then
			isWingbeatActive = false
			abilityRemote:FireServer("wingbeatEnd")
		end
		-- liberacion suave (patron DOLL-V2 del fly del TD)
		if soft and hrp and hrp.Parent then
			local v = hrp.AssemblyLinearVelocity
			hrp.AssemblyLinearVelocity = Vector3.new(v.X, math.min(v.Y, 5), v.Z)
		end
		local leap = anims["WingbeatLeap"]
		if leap then leap:Stop(0.2) end
	end

	v0.wingbeat = function(inputState)
		if inputState ~= Enum.UserInputState.Begin then return end
		if not character or not character.Parent then return end
		if humanoid and humanoid.Health <= 0 then return end
		if character:HasTag("stunned") then return end
		if isWingbeatActive then
			stopFlight(false) -- Q de nuevo: cancelo
			return
		end

		-- gate de cooldown local (patron knuckles/punch: shortcuts)
		if cdFolder and shortcuts and shortcuts.checkForCooldowns
			and shortcuts.checkForCooldowns(cdFolder, "danteWingbeatCooldown") then
			return
		end
		if cdFolder and shortcuts and shortcuts.secureLocalCooldowns then
			shortcuts.secureLocalCooldowns(cdFolder, "danteWingbeatCooldown")
		end

		-- preparacion breve (original: WingbeatPrepare mirando a camara)
		isPreparing = true
		local prep = anims["WingbeatPrepare"]
		if prep then prep:Play(0.2) end

		task.delay(0.15, function()
			if not isPreparing then return end
			isPreparing = false
			if not character.Parent or (humanoid and humanoid.Health <= 0) then return end
			if character:HasTag("stunned") then return end

			isWingbeatActive = true
			if prep then prep:Stop(0.1) end
			local leap = anims["WingbeatLeap"]
			if leap then leap:Play(0.2) end

			abilityRemote:FireServer("wingbeatStart")

			-- PATRON tailsdoll/fly.luau: RenderStepped con Velocity.
			if flyConn then flyConn:Disconnect() end
			flyConn = runService.RenderStepped:Connect(function()
				-- corte de seguridad (stun/knock/muerte), igual que fly.luau
				if not character.Parent
					or character:HasTag("stunned") or character:HasTag("knocked")
					or (humanoid and humanoid.Health <= 0)
					or (hrp:FindFirstChild("knockback")) then
					stopFlight(true)
					return
				end

				-- impulso de vuelo (original: 80 + 20 up hacia la camara)
				local camLook = camera.CFrame.LookVector
				if humanoid.MoveDirection ~= Vector3.zero then
					hrp.AssemblyLinearVelocity = camLook * 80 + Vector3.new(0, 20, 0)
				else
					-- reposo en el aire: flotar suave
					local v = hrp.AssemblyLinearVelocity
					hrp.AssemblyLinearVelocity = Vector3.new(v.X * 0.9, 5, v.Z * 0.9)
				end

				-- aterrizaje: piso real
				if humanoid.FloorMaterial ~= Enum.Material.Air then
					stopFlight(false)
					return
				end

				-- GOLPE AEREO: victima frente al jugador (original: hitbox
				-- 7.5x7x7.5 @ (0,-0.5,0), rango 3)
				local origin = hrp.Position
				local overlapParams = OverlapParams.new()
				overlapParams.FilterType = Enum.RaycastFilterType.Exclude
				overlapParams.FilterDescendantsInstances = {character}
				overlapParams.MaxParts = 5
				local parts = workspace:GetPartBoundsInRadius(origin + Vector3.new(0, -0.5, 0), 3, overlapParams)
				for _, part in ipairs(parts) do
					local targetChar = part.Parent
					if targetChar and targetChar:IsA("Model")
						and (targetChar:HasTag("exe") or targetChar:HasTag("decoy")) then
						local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
						if targetHum and targetHum.Health > 0 then
							abilityRemote:FireServer("wingbeatHit", targetChar)
							stopFlight(false)
							return
						end
					end
				end
			end)
		end)
	end

	-- cortes de vuelo si el personaje desaparece
	if character.AncestryChanged then
		character.AncestryChanged:Connect(function()
			stopFlight(false)
		end)
	end

	-- el servidor manda "wingbeatFace" tras el golpe aereo (FireClient del
	-- original): girar hacia la victima.
	if abilityRemote.OnClientEvent then
		abilityRemote.OnClientEvent:Connect(function(action, targetPos)
			if action == "wingbeatFace" and hrp and hrp.Parent and typeof(targetPos) == "Vector3" then
				local flat = Vector3.new(targetPos.X, hrp.Position.Y, targetPos.Z)
				hrp.CFrame = CFrame.lookAt(hrp.Position, flat)
			end
		end)
	end
end

return v0
