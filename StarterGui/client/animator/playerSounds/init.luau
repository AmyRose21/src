--[[
    ANIMATOR · PLAYER SOUNDS  (client side)

    Footstep / land / jump / climb sounds of the local character and of every other morphed
    character. animator/init.luau calls setPlayerSounds once, right after the character morphs.
    The module returns a table with that single function; every helper lives in
    playerSounds/shortcuts, whose functions are created by the setShortcuts call made here.

    setPlayerSounds(...) arguments (from the real call site in animator/init.luau):
      character          Model         the local player's character (leg1 / leg2 shoe effects)
      humanoid           Humanoid      FloorMaterial
      humanoidRootPart   Part          character.HumanoidRootPart (walk / land / crawl / jump / climb
                                       sounds are created in it)
      collectionService  CollectionService ("morphed", "shadow" and "tails" tags)
      mainAnimations     table         animationTables "mainAnimations" table (walk / run / land /
                                       softLand / movingLand / sprint / jump / climb tracks)
      downedAnimations   table         animationTables "downedAnimations" table (downedMove track)
      localStorage       Instance      ReplicatedStorage.localStorage (sound templates)
      particlesStorage   Instance      localStorage.particlesStorage
      currentMap         Instance      workspace.game.currentMap
      debris             Debris
      _                  string        name of the current character (not used here)
      playerSoundsRemote RemoteEvent    remotes.playerSounds: FireServer "footstep" / "landSound" /
                                       "softLandSound" / "jumpSound" (own sounds, for the other
                                       clients); OnClientEvent(character, soundName, floorMaterial)
                                       plays the sounds of the other characters
      stats              Instance      PlayerGui.stats (attribute store)
      soundService       SoundService  its "soundEffects" SoundGroup receives every created sound

    Every connection made here is stored in the global table _G.ActiveAudioConns; a new call
    first disconnects the connections of the previous one.

    The Spanish comments of the original were translated to English.
]]
local playerSounds = {}
local shortcuts = require(script.shortcuts)

-- [NEW] Random jump voice manager for Amy Prime
local lastAmyJumpIdx = 0
local AMY_PRIME_JUMPS = {
	80790788931180,
	76180153534043,
	136461900249322,
	124430463131661,
	119614050673131,
	99341266252028,
	123915290940218,
	80297251732231
}

function playerSounds.setPlayerSounds(character, humanoid, humanoidRootPart, collectionService, mainAnimations, downedAnimations, localStorage, particlesStorage, currentMap, debris, _, playerSoundsRemote, stats, soundService)
	-- [MULTI-SOUND FIX] Kill the old events when reloading
	if _G.ActiveAudioConns then
		for _, c in ipairs(_G.ActiveAudioConns) do
			if c then c:Disconnect() end
		end
	end
	_G.ActiveAudioConns = {}

	local leg1 = character:WaitForChild("leg1")
	local leg2 = character:WaitForChild("leg2")
	local walkSound = nil
	local landSound = nil
	local crawlSound = nil
	local jumpSound = nil
	local climbSound = nil
	local walkSoundOverridden = false
	local morphedAddedConnection = nil
	local playerSoundsRemoteConnection = nil
	local runChangedConnection = nil
	local landChangedConnection = nil
	local softLandChangedConnection = nil
	local movingLandChangedConnection = nil
	local sprintChangedConnection = nil
	local jumpChangedConnection = nil
	local floorMaterialChangedConnection = nil
	local climbMarkerConnection = nil

	shortcuts.setShortcuts(stats, humanoid, humanoidRootPart, localStorage, particlesStorage, currentMap, collectionService, debris, soundService, playerSoundsRemote)

	for _, morphedCharacter in pairs(collectionService:GetTagged("morphed")) do
		if morphedCharacter ~= character then
			shortcuts.setTargetSounds(morphedCharacter)
		end
	end

	shortcuts.setTargetSounds(character)

	walkSound = humanoidRootPart:WaitForChild("walk")
	landSound = humanoidRootPart:WaitForChild("land")
	crawlSound = humanoidRootPart:WaitForChild("crawl")
	jumpSound = humanoidRootPart:WaitForChild("jump")
	climbSound = humanoidRootPart:WaitForChild("climb")

	shortcuts.updateFootstepSounds(walkSound, landSound, humanoid.FloorMaterial, character, walkSoundOverridden)
	shortcuts.setCharacterUniqueSounds("amy", "jump", {
		1295417556,
		0.2,
		1
	})

	shortcuts.setCharacterUniqueSounds("amyrosefrontier", "jump", {
		1295417556,
		0.2,
		1
	})

	shortcuts.setCharacterUniqueSounds("sally", "jump", {
		1295417556,
		0.2,
		1
	})

	shortcuts.setCharacterUniqueSounds("rouge", "jump", {
		1295417556,
		0.2,
		1
	})

	shortcuts.setCharacterUniqueSounds("kolossos", "jump", {
		4732049288,
		0.8,
		0.8
	})

	shortcuts.setCharacterUniqueSounds("eggman", "jump", {
		1295417556,
		0.2,
		1
	})

	shortcuts.setCharacterUniqueSounds("metalsonic", "jump", {
		8512645056,
		0.5,
		1
	})

	shortcuts.linkAnimationFootsteps(mainAnimations.walk, walkSound, 100, 130)
	shortcuts.linkAnimationFootsteps(mainAnimations.injuredWalk, walkSound, 100, 130)
	shortcuts.linkAnimationFootsteps(mainAnimations.exeWalk, walkSound, 100, 130)
	shortcuts.linkAnimationFootsteps(mainAnimations.run, walkSound, 130, 160)
	shortcuts.linkAnimationFootsteps(mainAnimations.injuredRun, walkSound, 130, 160)
	shortcuts.linkAnimationFootsteps(mainAnimations.exeRun, walkSound, 130, 160)
	shortcuts.linkAnimationFootsteps(mainAnimations.sprint, walkSound, 130, 160)
	shortcuts.linkAnimationFootsteps(downedAnimations.downedMove, crawlSound, 90, 110)

	morphedAddedConnection = collectionService:GetInstanceAddedSignal("morphed"):Connect(function(morphedCharacter)
		shortcuts.setTargetSounds(morphedCharacter)
	end)

	playerSoundsRemoteConnection = playerSoundsRemote.OnClientEvent:Connect(function(targetCharacter, soundName, floorMaterial)
		if targetCharacter ~= character and targetCharacter:FindFirstChild("HumanoidRootPart") then
			local targetRootPart = targetCharacter.HumanoidRootPart
			local targetWalkSound = targetRootPart:FindFirstChild("walk")
			local targetJumpSound = targetRootPart:FindFirstChild("jump")
			local targetLandSound = targetRootPart:FindFirstChild("land")

			if floorMaterial ~= nil then
				if targetWalkSound and targetLandSound then
					shortcuts.updateFootstepSounds(targetWalkSound, targetLandSound, floorMaterial, targetCharacter, walkSoundOverridden)
				end
			end

			if soundName == "footstep" then
				if targetRootPart:FindFirstChild("heavy") then
					if targetWalkSound then
						targetWalkSound.pitch.Octave = math.random(60, 80) / 100
						targetWalkSound.Volume = 0.8
						targetWalkSound:Play()
					end
				else
					if targetWalkSound then
						targetWalkSound.PlaybackSpeed = math.random(90, 120) / 100
						targetWalkSound:Play()
					end
				end

				if targetRootPart:FindFirstChild("cling") or targetRootPart:FindFirstChild("heavy") then
					local footstepEffectSound = targetRootPart:FindFirstChild("cling") or targetRootPart:FindFirstChild("heavy")
					if footstepEffectSound then
						footstepEffectSound:Play()
						footstepEffectSound.PlaybackSpeed = math.random(90, 120) / 100
					end
					return
				end

			elseif soundName == "landSound" then
				if targetLandSound then
					targetLandSound:Play()
				end

			elseif soundName == "softLandSound" then
				if targetLandSound then
					targetLandSound.Volume = 0.3
					targetLandSound:Play()
					task.delay(1, function()
						shortcuts.updateFootstepSounds(targetWalkSound, targetLandSound, floorMaterial, targetCharacter, walkSoundOverridden)
					end)
				end

			elseif soundName == "jumpSound" then
				if targetJumpSound then
					-- [AMY PRIME JUMP REPLICATION - EXTRA VOICE]
					if targetCharacter:GetAttribute("IsAmyPrime") and not targetCharacter:GetAttribute("DivaDoll") then
						local availableJumps = {}
						for i, id in ipairs(AMY_PRIME_JUMPS) do
							if i ~= lastAmyJumpIdx then table.insert(availableJumps, i) end
						end
						local chosenIdx = availableJumps[math.random(1, #availableJumps)]
						lastAmyJumpIdx = chosenIdx

						local torsoFolder = targetCharacter:FindFirstChild("torso")
						local actualTorso = (torsoFolder and torsoFolder:FindFirstChild("torso")) or targetCharacter:FindFirstChild("Torso") or targetRootPart

						local voiceSfx = Instance.new("Sound")
						voiceSfx.Name = "AmyPrimeJumpVoice"
						voiceSfx.SoundId = "rbxassetid://" .. tostring(AMY_PRIME_JUMPS[chosenIdx])
						voiceSfx.Volume = 1

						-- [AUDIO FIX] Route to the SFX volume manager (SoundGroup)
						local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
						if sfxGroup then voiceSfx.SoundGroup = sfxGroup end

						voiceSfx.Parent = actualTorso
						voiceSfx:Play()
						game:GetService("Debris"):AddItem(voiceSfx, 2)
					end

					-- [NORMAL JUMP]
					targetJumpSound:Play()
				end
			end
		end
	end)

	runChangedConnection = mainAnimations.run.Changed:Connect(function()
		if collectionService:HasTag(character, "shadow") then
			if mainAnimations.run.IsPlaying then
				walkSoundOverridden = true
				walkSound.SoundId = "rbxassetid://" .. 121349029137435
				walkSound.Volume = 0.2
				leg1.shoe.effect1.fire.Enabled = true
				leg2.shoe.effect2.fire.Enabled = true
			elseif not mainAnimations.run.IsPlaying then
				walkSoundOverridden = false
				shortcuts.updateFootstepSounds(walkSound, landSound, humanoid.FloorMaterial, character, walkSoundOverridden)
				leg1.shoe.effect1.fire.Enabled = false
				leg2.shoe.effect2.fire.Enabled = false
			end
		end
	end)

	landChangedConnection = mainAnimations.land.Changed:Connect(function()
		if mainAnimations.land.IsPlaying then
			landSound:Play()
			playerSoundsRemote:FireServer("landSound", humanoid.FloorMaterial)
		end
	end)

	softLandChangedConnection = mainAnimations.softLand.Changed:Connect(function()
		if mainAnimations.softLand.IsPlaying then
			landSound.Volume = 0.3
			landSound:Play()
			playerSoundsRemote:FireServer("softLandSound", humanoid.FloorMaterial)
			task.delay(1, function()
				shortcuts.updateFootstepSounds(walkSound, landSound, humanoid.FloorMaterial, character, walkSoundOverridden)
			end)
		end
	end)

	movingLandChangedConnection = mainAnimations.movingLand.Changed:Connect(function()
		if mainAnimations.movingLand.IsPlaying then
			landSound:Play()
			playerSoundsRemote:FireServer("landSound", humanoid.FloorMaterial)
		end
	end)

	sprintChangedConnection = mainAnimations.sprint.Changed:Connect(function()
		if collectionService:HasTag(character, "tails") then
			if mainAnimations.sprint.IsPlaying then
				walkSoundOverridden = true
				shortcuts.updateFootstepSounds(walkSound, landSound, humanoid.FloorMaterial, character, walkSoundOverridden)
				walkSound.SoundId = "rbxassetid://" .. 85944927672457
				walkSound.PlaybackSpeed = 1.2
				walkSound.Volume = 0.5
				walkSound:Play()
				walkSound.Looped = true
			elseif not mainAnimations.sprint.IsPlaying then
				walkSound:Stop()
				walkSoundOverridden = false
				walkSound.Looped = false
				shortcuts.updateFootstepSounds(walkSound, landSound, humanoid.FloorMaterial, character, walkSoundOverridden)
			end
		end
	end)

	local localJumpDebounce = false
	jumpChangedConnection = mainAnimations.jump:GetPropertyChangedSignal("IsPlaying"):Connect(function()
		if mainAnimations.jump.IsPlaying then
			if localJumpDebounce then return end
			localJumpDebounce = true
			task.delay(0.3, function() localJumpDebounce = false end)

			-- [AMY PRIME LOCAL JUMP - EXTRA VOICE]
			if character:GetAttribute("IsAmyPrime") and not character:GetAttribute("DivaDoll") then
				local availableJumps = {}
				for i, id in ipairs(AMY_PRIME_JUMPS) do
					if i ~= lastAmyJumpIdx then table.insert(availableJumps, i) end
				end
				local chosenIdx = availableJumps[math.random(1, #availableJumps)]
				lastAmyJumpIdx = chosenIdx

				local torsoFolder = character:FindFirstChild("torso")
				local actualTorso = (torsoFolder and torsoFolder:FindFirstChild("torso")) or character:FindFirstChild("Torso") or humanoidRootPart

				local voiceSfx = Instance.new("Sound")
				voiceSfx.Name = "AmyPrimeJumpVoice"
				voiceSfx.SoundId = "rbxassetid://" .. tostring(AMY_PRIME_JUMPS[chosenIdx])
				voiceSfx.Volume = 1

				-- [AUDIO FIX] Route to the SFX volume manager (SoundGroup)
				local sfxGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
				if sfxGroup then voiceSfx.SoundGroup = sfxGroup end

				voiceSfx.Parent = actualTorso
				voiceSfx:Play()
				game:GetService("Debris"):AddItem(voiceSfx, 2)
			end

			-- [NORMAL JUMP]
			jumpSound:Play()
			playerSoundsRemote:FireServer("jumpSound", humanoid.FloorMaterial)
		end
	end)

	floorMaterialChangedConnection = humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
		shortcuts.updateFootstepSounds(walkSound, landSound, humanoid.FloorMaterial, character, walkSoundOverridden)
	end)

	climbMarkerConnection = mainAnimations.climb:GetMarkerReachedSignal("sound"):Connect(function()
		climbSound.PlaybackSpeed = math.random(90, 120) / 100
		climbSound:Play()
	end)

	-- [MULTI-SOUND FIX] Stored in memory so that they are cleaned up later
	table.insert(_G.ActiveAudioConns, morphedAddedConnection)
	table.insert(_G.ActiveAudioConns, playerSoundsRemoteConnection)
	table.insert(_G.ActiveAudioConns, runChangedConnection)
	table.insert(_G.ActiveAudioConns, landChangedConnection)
	table.insert(_G.ActiveAudioConns, softLandChangedConnection)
	table.insert(_G.ActiveAudioConns, movingLandChangedConnection)
	table.insert(_G.ActiveAudioConns, sprintChangedConnection)
	table.insert(_G.ActiveAudioConns, jumpChangedConnection)
	table.insert(_G.ActiveAudioConns, floorMaterialChangedConnection)
	table.insert(_G.ActiveAudioConns, climbMarkerConnection)
end
return playerSounds
