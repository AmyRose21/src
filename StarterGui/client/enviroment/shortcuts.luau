--[[
    ENVIROMENT SHORTCUTS  (client side)

    The building blocks of the client enviroment system: the per map lighting / atmosphere /
    color correction / blur / skybox templates, the soundtrack switch and the small sound helpers.
    enviroment/init.luau requires this module and calls setShortcuts once from
    setEnviromentSystem; that call defines every other function of the module, which
    requestEnviroment (in enviroment/init.luau) and the functions of this file then use.
    Comments that were Spanish in the original were translated.

    setShortcuts(...) arguments (from the call in StarterGui/client/enviroment/init.luau):
      _                      Instance        PlayerGui.stats of the local player (never read:
                                             changeCurrentAudio looks the folder up by itself)
      currentCamera          Camera          workspace.CurrentCamera (weather effects follow it)
      mainSoundsCurrent      Sound           SoundService.mainSounds.current (the soundtrack)
      lighting               Lighting        Lighting service
      atmosphere             Atmosphere      Lighting.atmosphere
      colorCorrection        ColorCorrectionEffect  Lighting.colorCorrection
      skyboxes               Folder          ReplicatedStorage.skyboxes
      regularSoundEffects    Folder          SoundService.soundEffects.regularSoundEffects (sounds)
      enviromentSoundEffects Folder          SoundService.soundEffects.enviromentSoundEffects (sounds)
      blur                   BlurEffect      Lighting.blur
      soundService           SoundService    SoundService (sound filters / ambient reverb)
      collectionService      CollectionService  tag queries ("exit")
      runService             RunService      RunService (Stepped drives the weather effects)
      localStorage           Folder          ReplicatedStorage.localStorage (enviroment effect folders)
      dataStorage            module          client dataStorage module (requestAsset "soundtracks")
      selectionHud           GuiObject       gui.hud.selection (its Visible property)
]]
local shortcuts = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage") -- needed to check the global LMS flag
local Lighting = game:GetService("Lighting") -- declared in the original and never read

function shortcuts.setShortcuts(
	_,
	currentCamera,
	mainSoundsCurrent,
	lighting,
	atmosphere,
	colorCorrection,
	skyboxes,
	regularSoundEffects,
	enviromentSoundEffects,
	blur,
	soundService,
	collectionService,
	runService,
	localStorage,
	dataStorage,
	selectionHud
)
	-- helper that tells whether the global "last man standing" mode is active
	local function isLMSActive()
		return ReplicatedStorage:GetAttribute("LMSActive") == true
	end

	-- mapName: map whose ambience is applied; mode: nil / "selection" / "escape" / "regular" ...
	function shortcuts.setEnviroment(mapName, mode)
		-- 1. apply the visual base of the map (must always run)
		shortcuts.callEnviromentTemplate(mapName)

		-- 2. selection / lobby logic (dense fog for the selection)
		if selectionHud.Visible == true and mode == nil or mode == "selection" then
			shortcuts.setBlur(7)
			atmosphere.Density = 0.7
		end

		local lmsMode = isLMSActive()

		-- 3. map specific logic (visuals + conditional audio)
		if mapName == "lobby" then
			if not lmsMode then enviromentSoundEffects.wind:Play() end
			return
		else
			if mapName == "hill" or mapName == "GREEN HILL" or mapName == "hill 1.0" then -- [1.0 SERIES] same logic as hill
				if #collectionService:GetTagged("exit") > 0 or mode == "escape" then
					-- visuals (always)
					shortcuts.setColorCorrection(0.15, 0.4, -0.9, Color3.fromRGB(250, 50, 0))
					shortcuts.setBlur(8)

					-- audio (only without LMS)
					if not lmsMode then
						enviromentSoundEffects.tornado:Play()
						enviromentSoundEffects.hardRain:Play()
						enviromentSoundEffects.wind:Play()
						enviromentSoundEffects.storm:Play()
						enviromentSoundEffects.waves:Play()
					end
					return
				elseif selectionHud.Visible == false or mode == "regular" then
					if not lmsMode then
						enviromentSoundEffects.rain:Play()
						enviromentSoundEffects.wind:Play()
						enviromentSoundEffects.storm:Play()
						enviromentSoundEffects.waves:Play()
					end
					return
				end
			elseif mapName == "act 9" then
				return
			elseif mapName == "you can't run" or mapName == "you can't run 1.0" then -- [1.0 SERIES]
				return
			elseif mapName == "hide and seek" or mapName == "hide and seek 1.0" then -- [1.0 SERIES]
				if #collectionService:GetTagged("exit") > 0 or mode == "escape" then
					-- visuals
					shortcuts.setColorCorrection(0, 0.2, -0.5, Color3.fromRGB(255, 49, 49))

					-- audio
					if not lmsMode then
						enviromentSoundEffects.lava:Play()
						enviromentSoundEffects.fire:Play()
					end
					return
				elseif selectionHud.Visible == false or mode == "regular" then
					if not lmsMode then
						enviromentSoundEffects.lava:Play()
						enviromentSoundEffects.fire:Play()
					end
					return
				end
			elseif mapName == "hide and seek act 2" or mapName == "mystic cave" or mapName == "hide and seek act 2 1.0" then -- [1.0 SERIES]
				if #collectionService:GetTagged("exit") > 0 or mode == "escape" then
					if not lmsMode then
						enviromentSoundEffects.cave:Play()
						shortcuts.setSoundAmbient(300, 2, "ConcertHall")
					end
					return
				elseif selectionHud.Visible == false or mode == "regular" then
					if not lmsMode then
						enviromentSoundEffects.cave:Play()
						shortcuts.setSoundAmbient(300, 2, "ConcertHall")
					end
					return
				end
			elseif mapName == "..." or mapName == "x's castle" then -- [X CASTLE] same logic as "..." (owner's request)
				if #collectionService:GetTagged("exit") > 0 or mode == "escape" then
					-- visuals
					shortcuts.setColorCorrection(0.3, 0.5, -0.5, Color3.fromRGB(216, 119, 119))

					-- audio
					if not lmsMode then
						shortcuts.setSoundAmbient(300, 2, "ConcertHall")
					end
					return
				elseif selectionHud.Visible == false or mode == "regular" then
					if not lmsMode then
						shortcuts.setSoundAmbient(300, 2, "ConcertHall")
					end
					return
				end
			elseif mapName == "YCR" then -- [OM MAP] purple city at night with a storm (original audio: thunder)
				if #collectionService:GetTagged("exit") > 0 or mode == "escape" then
					-- visuals: the same as in the normal phase (as in its original Final80)
					-- audio: the storm goes on; the Final80 music provides the drama
					if not lmsMode then
						enviromentSoundEffects.storm:Play()
						enviromentSoundEffects.wind:Play()
					end
					return
				elseif selectionHud.Visible == false or mode == "regular" then
					if not lmsMode then
						enviromentSoundEffects.storm:Play()
						enviromentSoundEffects.wind:Play()
					end
					return
				end
			elseif mapName == "Green HillV0.1" then -- [OM MAP] clear daytime (NO rain or fog in the normal phase)
				if #collectionService:GetTagged("exit") > 0 or mode == "escape" then
					-- original Final80: loaded sky with glare (4.11) and a lavender tint
					shortcuts.setColorCorrection(0.28, 0.7, -0.8, Color3.fromRGB(220, 180, 255))
					shortcuts.setAtmosphere(0.393, Color3.fromRGB(152, 152, 152), Color3.fromRGB(99, 99, 99), 4.11, 1.88)
					shortcuts.setBlur(3)
					-- audio: electric storm (the original Final80 had lightning bolts falling)
					if not lmsMode then
						enviromentSoundEffects.storm:Play()
						enviromentSoundEffects.hardRain:Play()
						enviromentSoundEffects.wind:Play()
					end
					return
				elseif selectionHud.Visible == false or mode == "regular" then
					-- normal phase: clear map, without fog and without rain (owner's request)
					if not lmsMode then
						shortcuts.setSoundAmbient(300, 2, "NoReverb")
					end
					return
				end
			elseif mapName == "kind and fair" or mapName == "kind and fair 1.0" then -- [1.0 SERIES]
				if #collectionService:GetTagged("exit") > 0 or mode == "escape" then
					-- visuals (critical for this map in escape)
					shortcuts.setLighting(Color3.fromRGB(70, 70, 70), 1, 1, 1, Color3.fromRGB(0, 0, 0), 0)
					shortcuts.setColorCorrection(0, 0, -0.3, Color3.fromRGB(222, 216, 255))
					return
				end
			elseif mapName == "base" then
				if #collectionService:GetTagged("exit") > 0 or mode == "escape" then
					-- visuals
					shortcuts.setColorCorrection(0.1, 0, -0.7, Color3.fromRGB(255, 106, 106))
					shortcuts.setBlur(8)

					-- audio
					if not lmsMode then
						enviromentSoundEffects.alarm:Play()
					end
					return
				elseif selectionHud.Visible == false or mode == "regular" then
					if not lmsMode then
						enviromentSoundEffects.machines:Play()
					end
					return
				end
			elseif mapName == "not perfect" or mapName == "not perfect OM" then
				if #collectionService:GetTagged("exit") > 0 or mode == "escape" then
					-- visuals
					shortcuts.callReactorTemplate("not perfect stage 2", true)

					-- audio
					if not lmsMode then
						enviromentSoundEffects.whispers:Play()
					end
					return
				elseif selectionHud.Visible == false or mode == "regular" then
					if not lmsMode then
						enviromentSoundEffects.wind:Play()
					end
				end
			end
			return
		end
	end

	-- the visual base of every map (color correction, atmosphere, lighting, effect, blur)
	function shortcuts.callEnviromentTemplate(mapName)
		if mapName == "lobby" then
			shortcuts.setColorCorrection(0, 0, -0.5, Color3.fromRGB(255, 255, 255))
			shortcuts.setAtmosphere(0.5, Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255), 0, 0)
			shortcuts.setLighting(Color3.fromRGB(255, 255, 255), 3, 1, 1, Color3.fromRGB(150, 150, 150), 0)
			shortcuts.setEnviromentEffect(nil)
			shortcuts.setBlur(7)
			return
		elseif mapName == "hill" or mapName == "GREEN HILL" or mapName == "hill 1.0" then -- [1.0 SERIES] same ambience as hill
			shortcuts.setColorCorrection(0.2, 0.5, -0.9, Color3.fromRGB(203, 220, 198))
			shortcuts.setAtmosphere(0.6, Color3.fromRGB(200, 200, 200), Color3.fromRGB(200, 200, 200), 2, 2)
			shortcuts.setLighting(Color3.fromRGB(70, 70, 70), 2, 1, 1, Color3.fromRGB(70, 70, 70), 0)
			shortcuts.setEnviromentEffect("rain")
			shortcuts.setBlur(7)
			return
		elseif mapName == "you can't run" or mapName == "you can't run 1.0" then -- [1.0 SERIES]
			shortcuts.setColorCorrection(0.1, 0.2, -0.5, Color3.fromRGB(255, 117, 117))
			shortcuts.setAtmosphere(0.5, Color3.fromRGB(150, 0, 0), Color3.fromRGB(150, 0, 0), 0, 5)
			shortcuts.setLighting(Color3.fromRGB(70, 70, 70), 2, 1, 1, Color3.fromRGB(70, 70, 70), 12)
			shortcuts.setEnviromentEffect(nil)
			shortcuts.setBlur(7)
			return
		elseif mapName == "hide and seek" or mapName == "hide and seek 1.0" then -- [1.0 SERIES]
			shortcuts.setColorCorrection(0, 1.4, -0.5, Color3.fromRGB(255, 255, 200))
			shortcuts.setAtmosphere(0.5, Color3.fromRGB(170, 0, 0), Color3.fromRGB(85, 0, 0), 0, 2)
			shortcuts.setLighting(Color3.fromRGB(70, 70, 70), 2, 1, 1, Color3.fromRGB(70, 70, 70), 12)
			shortcuts.setEnviromentEffect("ashes")
			shortcuts.setBlur(7)
			return
		elseif mapName == "hide and seek act 2" or mapName == "mystic cave" or mapName == "hide and seek act 2 1.0" then -- [1.0 SERIES]
			shortcuts.setColorCorrection(0.3, 0.5, -0.9, Color3.fromRGB(200, 200, 200))
			shortcuts.setAtmosphere(0.6, Color3.fromRGB(100, 100, 100), Color3.fromRGB(70, 70, 70), 0, 0)
			shortcuts.setLighting(Color3.fromRGB(210, 210, 210), 0, 1, 1, Color3.fromRGB(70, 70, 70), 0)
			shortcuts.setEnviromentEffect(nil)
			shortcuts.setBlur(8)
			return
		elseif mapName == "..." or mapName == "x's castle" then -- [X CASTLE] same dark ambience as "..."
			shortcuts.setColorCorrection(0.5, 1, -0.5, Color3.fromRGB(250, 223, 255))
			shortcuts.setAtmosphere(0.5, Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0), 0, 0)
			shortcuts.setLighting(Color3.fromRGB(150, 150, 150), 0, 1, 1, Color3.fromRGB(0, 0, 0), 0)
			shortcuts.setBlur(8)
			return
		elseif mapName == "YCR" then -- [OM MAP] EXACT values of its original "Lighting" Configuration
			shortcuts.setColorCorrection(0.1, 0.4, -0.8, Color3.fromRGB(255, 198, 198))
			shortcuts.setAtmosphere(0.446, Color3.fromRGB(144, 8, 96), Color3.fromRGB(58, 23, 42), 0.18, 5.89)
			shortcuts.setLighting(Color3.fromRGB(70, 70, 70), 2, 1, 1, Color3.fromRGB(70, 70, 70), 0)
			shortcuts.setEnviromentEffect(nil)
			shortcuts.setBlur(0)
			return
		elseif mapName == "Green HillV0.1" then -- [OM MAP] EXACT values of its original NormalLighting (clear daytime)
			shortcuts.setColorCorrection(0.28, 0.7, -0.8, Color3.fromRGB(255, 255, 255))
			shortcuts.setAtmosphere(0.446, Color3.fromRGB(131, 131, 131), Color3.fromRGB(54, 54, 54), 0, 0.01)
			shortcuts.setLighting(Color3.fromRGB(70, 70, 70), 2, 1, 1, Color3.fromRGB(70, 70, 70), 12)
			shortcuts.setEnviromentEffect(nil)
			shortcuts.setBlur(4)
			return
		elseif mapName == "kind and fair" or mapName == "kind and fair 1.0" then -- [1.0 SERIES]
			shortcuts.setColorCorrection(0.2, 0.4, 0.2, Color3.fromRGB(222, 215, 255))
			shortcuts.setAtmosphere(0.45, Color3.fromRGB(255, 255, 255), Color3.fromRGB(0, 0, 0), 0.6, 2.5)
			shortcuts.setLighting(Color3.fromRGB(70, 70, 70), 1, 1, 1, Color3.fromRGB(70, 70, 70), 12)
			shortcuts.setEnviromentEffect(nil)
			shortcuts.setBlur(5)
			return
		elseif mapName == "base" then
			shortcuts.setColorCorrection(0.1, 0.2, -0.3, Color3.fromRGB(255, 251, 212))
			shortcuts.setAtmosphere(0.6, Color3.fromRGB(255, 0, 0), Color3.fromRGB(50, 80, 0), 0, 10)
			shortcuts.setLighting(Color3.fromRGB(255, 255, 255), 0, 1, 1, Color3.fromRGB(70, 70, 70), 12)
			shortcuts.setEnviromentEffect(nil)
			shortcuts.setBlur(5)
			return
		elseif mapName == "not perfect" or mapName == "not perfect OM" then
			shortcuts.setColorCorrection(0, 0.2, 0, Color3.fromRGB(255, 213, 255))
			shortcuts.setAtmosphere(0.6, Color3.fromRGB(130, 130, 130), Color3.fromRGB(170, 0, 127), 0, 2)
			shortcuts.setLighting(Color3.fromRGB(255, 255, 255), 0, 1, 1, Color3.fromRGB(150, 150, 150), 12)
			shortcuts.setEnviromentEffect(nil)
			shortcuts.setBlur(7)
			return
		elseif mapName == "act 9" then
			shortcuts.setColorCorrection(0.1, 0.2, -0.5, Color3.fromRGB(255, 117, 117))
			shortcuts.setAtmosphere(0.5, Color3.fromRGB(150, 0, 0), Color3.fromRGB(150, 0, 0), 0, 5)
			shortcuts.setLighting(Color3.fromRGB(70, 70, 70), 2, 1, 1, Color3.fromRGB(70, 70, 70), 12)
			shortcuts.setEnviromentEffect(nil)
			shortcuts.setBlur(7)
			return
		elseif mapName == "test zone" then
			shortcuts.setColorCorrection(0.1, 0, -0.8, Color3.fromRGB(200, 200, 200))
			shortcuts.setAtmosphere(0.5, Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255))
			shortcuts.setLighting(Color3.fromRGB(70, 70, 70), 1, 1, 1, Color3.fromRGB(70, 70, 70), 12)
			shortcuts.setEnviromentEffect(nil)
			shortcuts.setBlur(7)
			return
		end
	end

	-- zoneName: reactor zone (the "reactorZone" attribute of stats); withoutAudio: skip the soundtrack
	function shortcuts.callReactorTemplate(zoneName, withoutAudio)
		if withoutAudio ~= true then
			shortcuts.changeCurrentAudio(zoneName)
		end
		if zoneName == "lab" then
			shortcuts.setAtmosphere(0.7, Color3.fromRGB(255, 50, 50), Color3.fromRGB(50, 0, 0), 0, 10)
			shortcuts.setColorCorrection(0.1, 0.2, 0, Color3.fromRGB(255, 60, 60))
			return
		elseif zoneName == "stage collapse" then
			shortcuts.setAtmosphere(0.6, Color3.fromRGB(88, 0, 0), Color3.fromRGB(0, 0, 0), 0, 5)
			shortcuts.setColorCorrection(0, 0.2, -0.5, Color3.fromRGB(255, 203, 199))
			return
		else
			if zoneName == "not perfect stage 2" then
				shortcuts.setAtmosphere(0.6, Color3.fromRGB(80, 80, 80), Color3.fromRGB(0, 0, 0), 2, 2)
				shortcuts.setColorCorrection(0, 0.2, -0.8, Color3.fromRGB(255, 100, 100))
				shortcuts.setLighting(Color3.fromRGB(255, 255, 255), 0, 1, 1, Color3.fromRGB(150, 150, 150), 0)
			end
			return
		end
	end

	function shortcuts.resetSoundFilters()
		for _, descendant in pairs(soundService:GetDescendants()) do
			if descendant.ClassName == "EqualizerSoundEffect" then
				descendant.Enabled = false
			end
		end
	end

	function shortcuts.setSoundAmbient(distanceFactor, dopplerScale, ambientReverb)
		soundService.DistanceFactor = distanceFactor
		soundService.DopplerScale = dopplerScale
		soundService.AmbientReverb = ambientReverb
	end

	-- soundtrackName: key looked up in the "soundtracks" assets; forced: also play while not chased
	function shortcuts.changeCurrentAudio(soundtrackName, forced)
		local stats = game:GetService("Players").LocalPlayer
			and game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("stats")

		-- tells whether the track is a game over song
		local isEnding = soundtrackName and string.find(soundtrackName, "ending") ~= nil

		if ReplicatedStorage:GetAttribute("LMSActive") == true and not isEnding then
			mainSoundsCurrent:Stop()
			return
		end

		local isChased = false
		if stats then
			isChased = stats:GetAttribute("isBeingChased")
		end

		-- when not chased, when forced, OR when it is an ending
		if isChased == false or forced == true or isEnding then
			local soundtrack = dataStorage.requestAsset("soundtracks", soundtrackName)
			if soundtrack ~= nil then
				local _ = mainSoundsCurrent.SoundId -- read in the original and never used (kept)
				mainSoundsCurrent.SoundId = "rbxassetid://" .. soundtrack[1]
				mainSoundsCurrent.Volume = soundtrack[2]
				mainSoundsCurrent.PlaybackSpeed = soundtrack[3]
				-- [MUSIC AHEAD FIX] Always Stop + Play so that TimePosition restarts at 0.
				-- Before, when the SoundId was the same (lobby -> round with the same ID), Resume()
				-- was called and the song continued from where it was. This made the first round of
				-- the server start with the music ahead.
				mainSoundsCurrent:Stop()
				mainSoundsCurrent:Play()
				return
			end
		end
	end

	function shortcuts.clearSkybox()
		for _, child in pairs(lighting:GetChildren()) do
			if child.ClassName == "Sky" then
				child:Destroy()
			end
		end
	end

	function shortcuts.setSkybox(mapName)
		shortcuts.clearSkybox()
		-- [X CASTLE + 1.0 SERIES] The sky is looked up by name; while a map has no sky of its own
		-- in ReplicatedStorage > skyboxes, it uses the one of its base map (same ambience). If you
		-- create a sky with the exact name of the map, only that one is used.
		local skybox = skyboxes:FindFirstChild(mapName)
		if not skybox then
			local fallbacks = {
				["x's castle"] = "...",
				["kind and fair 1.0"] = "kind and fair",
				["hill 1.0"] = "hill",
				["you can't run 1.0"] = "you can't run",
				["hide and seek 1.0"] = "hide and seek",
				["hide and seek act 2 1.0"] = "hide and seek act 2",
				["YCR"] = "you can't run",
				["Green HillV0.1"] = "GREEN HILL"
			}
			local fallback = fallbacks[mapName]
			if fallback then
				skybox = skyboxes:FindFirstChild(fallback)
			end
		end
		if skybox then
			skybox:Clone().Parent = lighting
		end
	end

	function shortcuts.setColorCorrection(brightness, contrast, saturation, tintColor)
		colorCorrection.Brightness = brightness
		colorCorrection.Contrast = contrast
		colorCorrection.Saturation = saturation
		colorCorrection.TintColor = tintColor
	end

	function shortcuts.setAtmosphere(density, color, decay, glare, haze)
		atmosphere.Density = density
		atmosphere.Color = color
		atmosphere.Decay = decay
		atmosphere.Glare = glare
		atmosphere.Haze = haze
	end

	-- outdoorAmbient is lifted when it is dark and the diffuse scale is on; a dark map gets a
	-- minimum brightness
	function shortcuts.setLighting(
		ambient,
		brightness,
		environmentDiffuseScale,
		environmentSpecularScale,
		outdoorAmbient,
		clockTime
	)
		lighting.Ambient = ambient
		lighting.Brightness = brightness
		lighting.OutdoorAmbient = outdoorAmbient
		lighting.EnvironmentDiffuseScale = environmentDiffuseScale
		lighting.EnvironmentSpecularScale = environmentSpecularScale
		lighting.ClockTime = clockTime

		local h, s, v = outdoorAmbient:ToHSV()
		if v < 0.4 and environmentDiffuseScale >= 1 then
			lighting.OutdoorAmbient = Color3.fromHSV(h, s, math.clamp(v + 0.15, 0, 1))
		end

		if brightness <= 0.1 then
			lighting.Brightness = 0.8
		end
	end

	function shortcuts.setBlur(size)
		blur.Size = size
	end

	function shortcuts.stopAllSfx()
		for _, sound in pairs(regularSoundEffects:GetChildren()) do
			sound:Stop()
		end
	end

	function shortcuts.stopAllEnviromentSfx()
		for _, sound in pairs(enviromentSoundEffects:GetChildren()) do
			sound:Stop()
		end
	end

	-- effect: cloned enviroment effect; the weather ones are attached to the camera at a height
	function shortcuts.checkCamera(effect)
		if effect.Name == "rain" or effect.Name == "hardRain" then
			shortcuts.connectCameraEffect(effect, 17)
			return
		elseif effect.Name == "snow" then
			shortcuts.connectCameraEffect(effect, 25)
			return
		else
			if effect.Name == "ashes" then
				shortcuts.connectCameraEffect(effect, 4)
			end
			return
		end
	end

	-- effectName: name of an effect folder in localStorage; the clone is parented to the camera
	function shortcuts.setEnviromentEffect(effectName)
		currentCamera:ClearAllChildren()
		if effectName ~= nil and localStorage:FindFirstChild(effectName) then
			local effect = localStorage[effectName]:Clone()
			effect.Parent = currentCamera
			shortcuts.checkCamera(effect)
		end
	end

	function shortcuts.connectCameraEffect(effect, height)
		local steppedConnection = nil
		local destroyingConnection = nil
		steppedConnection = runService.Stepped:Connect(function()
			effect.Position = currentCamera.CFrame.Position + Vector3.new(0, height, 0)
		end)
		destroyingConnection = effect.Destroying:Connect(function()
			destroyingConnection:Disconnect()
			destroyingConnection = nil
			steppedConnection:Disconnect()
			steppedConnection = nil
		end)
	end
end

return shortcuts
