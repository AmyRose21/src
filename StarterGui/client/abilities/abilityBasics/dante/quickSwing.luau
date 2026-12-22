--!native
--!strict
-- ============================================================
-- [NUEVO: PURSUIT EN TD] quickSwing.luau (Dante)
-- Cliente de QUICK SWING (E): cooldown local + animacion de swing +
-- fire al server (danteQuickSwing). El servidor (abilities/dante.luau)
-- valida, hace el hitbox y aplica stun por el pipeline del TD.
--
-- Patron: sonic/dropDash.luau del TD (checkForCooldowns ->
-- secureLocalCooldowns -> fire). Animacion: el dump carga
-- script.Swing1/Swing2 (Animation del moveset); aqui se usan las
-- animaciones del rig del modelo Dante (carpeta Animations del
-- personaje, fallback id) porque el moveset anidado no se porta.
-- ============================================================

local v0 = {}
local UserInputService = game:GetService("UserInputService")

v0.setQuickSwing = function(character, hrp, humanoid, cooldownsFolder, abilityRemote, abilitiesUI, animationsTable, shortcuts, debris, stats)
	local swing = 1

	-- Animation del swing: carpeta Animations del rig Dante (patron
	-- AnimHandler: <character>.Animations.Swing{n}), fallback al id
	-- del placeholder hasta que el rig traiga la suya.
	local function loadSwingAnim(n: number): AnimationTrack?
		local anims = character:FindFirstChild("Animations")
		local anim = anims and anims:FindFirstChild("Swing" .. n)
		if anim and anim:IsA("Animation") then
			local animator = humanoid:FindFirstChildOfClass("Animator")
			if animator then
				return animator:LoadAnimation(anim)
			end
		end
		return animationsTable["quickSwing" .. n]
	end

	v0.quickSwing = function(inputState)
		if inputState == Enum.UserInputState.Begin then
			if shortcuts.checkForCooldowns(cooldownsFolder, "danteQuickSwingCooldown") == false then
				shortcuts.secureLocalCooldowns(cooldownsFolder, "danteQuickSwingCooldown")
				v0.callQuickSwing()
			end
		end
	end

	v0.callQuickSwing = function()
		-- alternar swing 1/2 como el dump (sonido Swing1/Swing2)
		if swing == 1 then
			swing = 2
		else
			swing = 1
		end

		local track = loadSwingAnim(swing)
		if track then
			track:Play(0.1)
		end

		-- el servidor hace TODO (hitbox, stun, cooldown real)
		abilityRemote:FireServer("danteQuickSwing")
	end

	-- keybind E (mismo InputBegan que dropDash espera del dispatcher:
	-- el TD bindea por abilityUI order; aqui manual y seguro)
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.KeyCode == Enum.KeyCode.E then
			if character.Parent and hrp.Parent then
				v0.quickSwing(Enum.UserInputState.Begin)
			end
		end
	end)
end

return v0
