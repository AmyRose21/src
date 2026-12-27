-- [SESION 38 · DANTE NATIVO TD] abilityBasics/dante/quickSwing.luau ========
-- E — golpe frontal con la HEROSBLADE. Patron knuckles/punch.luau:
-- setQuickSwing monta (anims/sonidos del rig) y devuelve el ejecutor
-- v0.quickSwing(inputState). El servidor (abilities/dante.luau) resuelve
-- el golpe: stun escalado, knockback 25, IFrames 0.8, cooldown 22 (mitad
-- si la victima es del bando enemigo de apoyo).
-- ============================================================================

local v0 = {}

v0.setQuickSwing = function(abilityRemote, character, humanoid, runService, shortcuts, cooldownsFolder)
	local anims = {}

	-- cooldowns del HUD (patron knuckles/punch: displayPlayers/<jugador>/
	-- cooldowns; el servidor crea el value real con createCooldown)
	local cdFolder = cooldownsFolder
	if not cdFolder then
		local displayPlayers = game:GetService("ReplicatedStorage"):FindFirstChild("displayPlayers")
		local myDisplay = displayPlayers and displayPlayers:FindFirstChild(game.Players.LocalPlayer.Name)
		cdFolder = myDisplay and myDisplay:FindFirstChild("cooldowns")
	end

	-- animaciones Swing1/Swing2 del rig de Dante (hijos Animation); si el
	-- rig no las trae, el move funciona igual (sin anim local).
	if humanoid then
		for _, name in ipairs({ "Swing1", "Swing2" }) do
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

	local swingState = 1

	v0.quickSwing = function(inputState)
		if inputState ~= Enum.UserInputState.Begin then return end
		if not character or not character.Parent then return end
		if humanoid and humanoid.Health <= 0 then return end
		if character:HasTag("stunned") or character:HasTag("flying") then return end

		-- gate de cooldown local (patron knuckles/punch: shortcuts)
		if cdFolder and shortcuts and shortcuts.checkForCooldowns
			and shortcuts.checkForCooldowns(cdFolder, "danteQuickSwingCooldown") then
			return
		end
		if cdFolder and shortcuts and shortcuts.secureLocalCooldowns then
			shortcuts.secureLocalCooldowns(cdFolder, "danteQuickSwingCooldown")
		end

		-- alterna Swing1 <-> Swing2 (original)
		swingState = (swingState == 1) and 2 or 1
		local track = anims["Swing" .. tostring(swingState)]
		if track then track:Play(0.2) end

		-- sonido swing del rig (Character.Weapon: Swing1/Swing2)
		local weapon = character:FindFirstChild("Weapon")
		if weapon then
			local sfx = weapon:FindFirstChild("Swing" .. tostring(swingState))
			if sfx and sfx:IsA("Sound") then sfx:Play() end
		end

		abilityRemote:FireServer("quickSwing")
	end
end

return v0
