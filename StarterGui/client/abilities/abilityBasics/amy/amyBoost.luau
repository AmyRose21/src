--[[
    AMY ROSE · SPEED BOOST  (client side)

    Amy's "amyBoost" ability: a short LinearVelocity push ("amyBoostEffect") plus a local boost
    theme. While the boost runs every music track in SoundService.mainSounds is muted and it is
    restored afterwards by priority (LMS music > chase music > map music). The server confirms
    the boost and ends it through remotes.abilities ("activateAmyBoost" / "deactivateAmyBoost").
    The state lives for the whole session: a new boost is refused while one is running or within
    0.5 s of the previous press. hammerThrow rebuilds the slot table (updateAbilityTable) and
    resets the effect (resetState) when the hammer comes back.

    setAmyBoost(...) arguments (verified at runtime):
      character        Model        the local player's character (speedBoostEnabled / boostedSpeedEnabled tags)
      hrp              Part         HumanoidRootPart (the boost velocity attaches here)
      humanoid         Humanoid     MoveDirection / FloorMaterial pick the push direction and speed
      slots            table        { amyBoost = { regularSlot, mobileSlot }, ... } (refreshed through updateAbilityTable)
      stats            Folder       PlayerGui.stats (isBeingChased decides which music comes back)
      cooldowns        Folder       displayPlayers.<player>.cooldowns ("amyBoostCooldown")
      abilitiesRemote  RemoteEvent  remotes.abilities (FireServer "amyBoost"; activate / deactivate events)
      animations       table        animation tracks (not used by the boost)
      shortcuts        table        abilities/shortcuts (hasTag, cooldowns)
      debris           Debris
]]
local amyBoost = {}

local SoundService = game:GetService("SoundService")
local _Debris = game:GetService("Debris") -- service handles kept from the original setup, not used by the boost
local TweenService = game:GetService("TweenService")
local _RunService = game:GetService("RunService")

local isBoosting = false
local lastUsageTime = 0

-- audio settings
local BOOST_MUSIC_ID = "rbxassetid://119326963529061"
local boostSoundInstance = nil
local savedVolumes = {} -- remembers the volume of every muted music track

-- Mutes or restores the game music by priority: LMS music > chase music > map ("current") music
local function toggleGameMusic(mute, stats)
	local mainSounds = SoundService:FindFirstChild("mainSounds")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	if not mainSounds then return end

	if mute then
		table.clear(savedVolumes)

		-- only mainSounds is walked; the soundEffects folder next to it is left alone
		for _, sound in pairs(mainSounds:GetChildren()) do
			if sound:IsA("Sound") and sound.Name ~= "AmyBoostTheme" then
				if sound.IsPlaying and sound.Volume > 0 then
					savedVolumes[sound] = sound.Volume
					sound.Volume = 0

					-- stop the chase music completely, otherwise its pitch breaks in limbo
					if sound.Name == "chase" then
						sound:Stop()
					end
				end
			end
		end
	else
		-- smart restoration
		local isLMS = ReplicatedStorage:GetAttribute("LMSActive") == true
		local isChased = stats and stats:GetAttribute("isBeingChased") == true

		for sound, originalVol in pairs(savedVolumes) do
			if sound and sound.Parent then
				-- the name of the LMS track varies, so it is detected by its known names
				local isLmsSound = sound.Name == "LMS_Active_Music" or sound.Name == "Super_Amy_Theme"

				if isLmsSound then
					-- 1. top priority: LMS
					if isLMS then
						sound.Volume = originalVol
						if not sound.IsPlaying then sound:Play() end
					else
						sound:Stop()
					end
				elseif sound.Name == "chase" then
					-- 2. chase music, only while chased and without LMS
					if isChased and not isLMS then
						sound.PlaybackSpeed = 1 -- undo the slowed down pitch
						sound.Volume = originalVol
						if not sound.IsPlaying then sound:Play() end
					else
						sound:Stop()
					end
				elseif sound.Name == "current" then
					-- 3. map / escape music, only without LMS and without a chase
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

-- debug helper: every boost message goes to the console with a label
local function debugLog(msg)
	warn("[AMY BOOST DEBUG]: " .. tostring(msg))
end

function amyBoost.setAmyBoost(character, hrp, humanoid, slots, stats, cooldowns, abilitiesRemote, animations, shortcuts, debris)
	debugLog("--- INICIALIZANDO BOOST ---")

	-- hammerThrow calls this with the rebuilt slot table; a running boost stays marked on the new slot
	function amyBoost.updateAbilityTable(newTable)
		slots = newTable
		if isBoosting and slots.amyBoost and slots.amyBoost[1] then
			slots.amyBoost[1]:SetAttribute("active", true)
		end
	end

	-- manual reset (hammerThrow calls it when the hammer is picked up again)
	function amyBoost.resetState()
		debugLog(">>> UI RESET (Martillo Recogido) - Manteniendo Música/Efectos <<<")
		if hrp and hrp:FindFirstChild("amyBoostEffect") then
			hrp.amyBoostEffect:Destroy()
		end
	end

	-- cleans everything up when the boost ends
	local function stopEffects()
		isBoosting = false
		if slots and slots.amyBoost and slots.amyBoost[1] then
			slots.amyBoost[1]:SetAttribute("active", false)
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
		toggleGameMusic(false, stats) -- stats is needed to validate the chase state
	end

	amyBoost.cancelAmyBoost = stopEffects

	function amyBoost.amyBoost(inputState)
		if inputState == Enum.UserInputState.Begin then
			local currentTime = tick()

			if (currentTime - lastUsageTime) < 0.5 then return end
			if isBoosting then return end
			if hrp:FindFirstChild("amyBoostEffect") then return end

			if shortcuts.hasTag(character, "speedBoostEnabled") or shortcuts.hasTag(character, "boostedSpeedEnabled") then return end

			local onCooldown = shortcuts.checkForCooldowns(cooldowns, "amyBoostCooldown")
			if onCooldown then return end

			-- run
			debugLog("✅ ACTIVANDO BOOST + MÚSICA")
			isBoosting = true
			lastUsageTime = currentTime

			amyBoost.callAmyBoost()
			shortcuts.secureLocalCooldowns(cooldowns, "amyBoostCooldown")
			abilitiesRemote:FireServer("amyBoost")
		end
	end

	function amyBoost.callAmyBoost()
		if slots and slots.amyBoost and slots.amyBoost[1] then
			slots.amyBoost[1]:SetAttribute("active", true)
		end

		-- audio
		toggleGameMusic(true, stats) -- stats is passed so the state can be checked on restore
		if boostSoundInstance then boostSoundInstance:Destroy() end
		boostSoundInstance = Instance.new("Sound")
		boostSoundInstance.Name = "AmyBoostTheme"
		boostSoundInstance.SoundId = BOOST_MUSIC_ID
		boostSoundInstance.Volume = 2
		boostSoundInstance.Parent = SoundService
		boostSoundInstance:Play()

		-- physics (initial push)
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

	-- server side of the boost
	abilitiesRemote.OnClientEvent:Connect(function(_, action)
		if action == "activateAmyBoost" then
			if slots and slots.amyBoost and slots.amyBoost[1] then
				slots.amyBoost[1]:SetAttribute("active", true)
			end
			isBoosting = true -- keep in sync with the server
		elseif action == "deactivateAmyBoost" then
			debugLog("SERVIDOR: Fin del Boost.")
			stopEffects()
		end
	end)

	-- safety cleanup
	script.Destroying:Connect(function()
		stopEffects()
	end)
end

return amyBoost
