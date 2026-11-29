-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw
-- [UPDATED]: Ghost Effect moved to Global Replication for all players to see.

local v0 = {}

local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local isBoosting = false
local lastUsageTime = 0

-- Configuración de Audio
local BOOST_MUSIC_ID = "rbxassetid://119326963529061"
local boostSoundInstance = nil
local savedVolumes = {} -- Memoria de audio inteligente

-- Función para silenciar/restaurar música del juego respetando jerarquías (LMS > Chase > 80s/Normal)
local function toggleGameMusic(mute, stats)
	local mainSounds = SoundService:FindFirstChild("mainSounds")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	if not mainSounds then return end

	if mute then
		table.clear(savedVolumes)
		
		-- [FIX AMBIENTE] Iteramos SOLAMENTE sobre mainSounds, ignorando la carpeta soundEffects
		for _, sound in pairs(mainSounds:GetChildren()) do
			if sound:IsA("Sound") and sound.Name ~= "AmyBoostTheme" then
				if sound.IsPlaying and sound.Volume > 0 then
					savedVolumes[sound] = sound.Volume
					sound.Volume = 0
					
					-- Matar completamente el chase para evitar el bug del pitch en el limbo
					if sound.Name == "chase" then
						sound:Stop()
					end
				end
			end
		end
		
	else
		-- FASE DE RESTAURACIÓN INTELIGENTE
		local isLMS = ReplicatedStorage:GetAttribute("LMSActive") == true
		local isChased = stats and stats:GetAttribute("isBeingChased") == true
		
		for sound, originalVol in pairs(savedVolumes) do
			if sound and sound.Parent then
				-- El nombre del sonido LMS puede variar, así que lo detectamos por su ID o nombre conocido
				local isLmsSound = sound.Name == "LMS_Active_Music" or sound.Name == "Super_Amy_Theme"

				if isLmsSound then
					-- 1. Prioridad Máxima: LMS
					if isLMS then
						sound.Volume = originalVol
						if not sound.IsPlaying then sound:Play() end
					else
						sound:Stop()
					end
					
				elseif sound.Name == "chase" then
					-- 2. Prioridad Media: Chase (Solo si no hay LMS y nos persiguen)
					if isChased and not isLMS then
						sound.PlaybackSpeed = 1 -- Fix al pitch ralentizado
						sound.Volume = originalVol
						if not sound.IsPlaying then sound:Play() end
					else
						sound:Stop()
					end
					
				elseif sound.Name == "current" then
					-- 3. Prioridad Baja: Música de Mapa / 80 segundos (Escape)
					-- Solo suena si NO hay LMS y NO nos persiguen
					if not isLMS and not isChased then
						sound.Volume = originalVol
						if not sound.IsPlaying then sound:Play() end
					else
						sound.Volume = 0
					end
				end
			end
		end
		table.clear(savedVolumes)
	end
end

-- [DEBUG] Función auxiliar para imprimir con etiqueta
local function debugLog(msg)
	warn("[AMY BOOST DEBUG]: " .. tostring(msg))
end

v0.setAmyBoost = function(character, hrp, humanoid, abilitiesUI, stats, cooldownsFolder, abilityRemote, animationsTable, shortcuts, debris)
	
	debugLog("--- INICIALIZANDO BOOST ---")

	v0.updateAbilityTable = function(newTable)
		abilitiesUI = newTable
		if isBoosting and abilitiesUI.amyBoost and abilitiesUI.amyBoost[1] then
			abilitiesUI.amyBoost[1]:SetAttribute("active", true)
		end
	end

	-- [DEBUG] Función de reset manual (Llamada al recoger martillo)
	v0.resetState = function()
		debugLog(">>> UI RESET (Martillo Recogido) - Manteniendo Música/Efectos <<<")
		if hrp and hrp:FindFirstChild("amyBoostEffect") then
			hrp.amyBoostEffect:Destroy()
		end
	end

	-- Función interna para limpiar todo al terminar
	local function stopEffects()
		isBoosting = false
		if abilitiesUI and abilitiesUI.amyBoost and abilitiesUI.amyBoost[1] then
			abilitiesUI.amyBoost[1]:SetAttribute("active", false)
		end
		if boostSoundInstance then
			local tween = TweenService:Create(boostSoundInstance, TweenInfo.new(1), {Volume = 0})
			tween:Play()
			task.delay(1, function()
				if boostSoundInstance then
					boostSoundInstance:Destroy()
					boostSoundInstance = nil
				end
			end)
		end
		toggleGameMusic(false, stats) -- [FIX] Pasamos stats para validar el chase
	end

	v0.cancelAmyBoost = stopEffects

	v0.amyBoost = function(inputState)
		if inputState == Enum.UserInputState.Begin then
			local currentTime = tick()

			if (currentTime - lastUsageTime) < 0.5 then return end
			if isBoosting then return end
			if hrp:FindFirstChild("amyBoostEffect") then return end
			
			if shortcuts.hasTag(character, "speedBoostEnabled") or shortcuts.hasTag(character, "boostedSpeedEnabled") then return end
			
			local onCooldown = shortcuts.checkForCooldowns(cooldownsFolder, "amyBoostCooldown")
			if onCooldown then return end

			-- EJECUCIÓN
			debugLog("✅ ACTIVANDO BOOST + MÚSICA")
			isBoosting = true
			lastUsageTime = currentTime
			
			v0.callAmyBoost()
			shortcuts.secureLocalCooldowns(cooldownsFolder, "amyBoostCooldown")
			abilityRemote:FireServer("amyBoost")
		end
	end

	v0.callAmyBoost = function()
		if abilitiesUI and abilitiesUI.amyBoost and abilitiesUI.amyBoost[1] then
			abilitiesUI.amyBoost[1]:SetAttribute("active", true)
		end

		-- [AUDIO START]
		toggleGameMusic(true, stats) --[FIX] Pasamos stats para guardar estados
		if boostSoundInstance then boostSoundInstance:Destroy() end
		boostSoundInstance = Instance.new("Sound")
		boostSoundInstance.Name = "AmyBoostTheme"
		boostSoundInstance.SoundId = BOOST_MUSIC_ID
		boostSoundInstance.Volume = 2
		boostSoundInstance.Parent = SoundService
		boostSoundInstance:Play()

		-- Físicas (Impulso inicial)
		local linearVelocity = Instance.new("LinearVelocity")
		linearVelocity.Name = "amyBoostEffect"
		linearVelocity.Attachment0 = hrp:FindFirstChildOfClass("Attachment")
		linearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		linearVelocity.MaxAxesForce = Vector3.new(20000, 0, 20000)
		
		if humanoid.MoveDirection ~= Vector3.zero then
			local speed = (humanoid.FloorMaterial == Enum.Material.Air) and 90 or 100
			linearVelocity.VectorVelocity = humanoid.MoveDirection * speed
		else
			local speed = (humanoid.FloorMaterial == Enum.Material.Air) and 90 or 100
			linearVelocity.VectorVelocity = hrp.CFrame.LookVector * speed
		end

		linearVelocity.Parent = hrp
		debris:AddItem(linearVelocity, 0.3)
	end

	-- Listener del Servidor
	abilityRemote.OnClientEvent:Connect(function(_, action)
		if action == "activateAmyBoost" then
			if abilitiesUI and abilitiesUI.amyBoost and abilitiesUI.amyBoost[1] then
				abilitiesUI.amyBoost[1]:SetAttribute("active", true)
			end
			isBoosting = true -- Sincronizar estado

		elseif action == "deactivateAmyBoost" then
			debugLog("SERVIDOR: Fin del Boost.")
			stopEffects()
		end
	end)
	
	-- Limpieza de seguridad
	script.Destroying:Connect(function()
		stopEffects()
	end)
end

return v0