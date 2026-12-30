--[[
    MAP ENVIROMENT SYSTEM  (client side)

    Applies the look and the sound of the current map. requestEnviroment(mapName, mode, forced) is
    the entry point every other client module uses: it sets the lighting / skybox / soundtrack
    through the shortcuts submodule, adds the downed / dead / in water / blackout states of the
    local player and is re-run by the signals wired below. The "solo" attribute is maintained by
    the solo submodule. init.client.luau calls setEnviromentSystem once per character.
    Comments that were Spanish in the original were translated.

    setEnviromentSystem(...) arguments (from the call in StarterGui/client/init.client.luau):
      currentCamera          Camera               workspace.CurrentCamera
      localPlayer            Player               game.Players.LocalPlayer
      character              Model                the local player's character
      humanoid               Humanoid             character.Humanoid
      stats                  Instance             PlayerGui.stats (attribute store)
      soundService           SoundService         SoundService
      runService             RunService           RunService
      collectionService      CollectionService    CollectionService
      tweenService           TweenService         TweenService
      lighting               Lighting             Lighting
      skyboxes               Folder               ReplicatedStorage.skyboxes
      colorCorrection        ColorCorrectionEffect  Lighting.colorCorrection
      atmosphere             Atmosphere           Lighting.atmosphere
      blur                   BlurEffect           Lighting.blur
      mainSoundsCurrent      Sound                SoundService.mainSounds.current (the soundtrack)
      regularSoundEffects    Folder               SoundService.soundEffects.regularSoundEffects (sounds)
      enviromentSoundEffects Folder               SoundService.soundEffects.enviromentSoundEffects (sounds)
      displayPlayers         Folder               ReplicatedStorage.displayPlayers
      gameOverSetting        BoolValue            settingsDisplay.gameOver
      gameOverHud            GuiObject            gui.hud.gameOver (screen)
      spectateHud            GuiObject            gui.hud.spectate
      currentMap             Instance             workspace.game.currentMap
      dataStorage            module               script.dataStorage (requestAsset)
      selectionHud           GuiObject            gui.hud.selection
      continueHud            GuiObject            gui.hud.continue
      localStorage           Folder               ReplicatedStorage.localStorage
      screenEffects          module               clientReplication.screenEffects (createImage)
      gamemode               StringValue          settingsDisplay.gamemode
]]
local enviroment = {}

function enviroment.setEnviromentSystem(
	currentCamera,
	localPlayer,
	character,
	humanoid,
	stats,
	soundService,
	runService,
	collectionService,
	tweenService,
	lighting,
	skyboxes,
	colorCorrection,
	atmosphere,
	blur,
	mainSoundsCurrent,
	regularSoundEffects,
	enviromentSoundEffects,
	displayPlayers,
	gameOverSetting,
	gameOverHud,
	spectateHud,
	currentMap,
	dataStorage,
	selectionHud,
	continueHud,
	localStorage,
	screenEffects,
	gamemode
)
	local solo = require(script.solo)
	local shortcuts = require(script.shortcuts)
	solo.setSoloState(stats, collectionService, displayPlayers)
	shortcuts.setShortcuts(stats, currentCamera, mainSoundsCurrent, lighting, atmosphere, colorCorrection, skyboxes, regularSoundEffects, enviromentSoundEffects, blur, soundService, collectionService, runService, localStorage, dataStorage, selectionHud)
	-- name of the map folder inside currentMap; shared by the functions below
	local currentMapName = "lobby"
	-- both flags are set while the "..._escape" soundtrack plays and reset when the map folder is
	-- destroyed; nothing reads them
	local escapeMark12 = false
	local escapeMark53 = false
	local downedTweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	-- tweens started by the downed blood listener; cancelled on death and on every new request
	local downedTintTween = nil
	local downedBlurTween = nil

	-- mapName: map to apply (forced to "lobby" outside a round); mode: "bypass" / "mute" / "regular"
	-- / "escape" / "selection" / "soloSelection" or nil; forced: true keeps the current soundtrack
	function enviroment.requestEnviroment(mapName, mode, forced)
		if (humanoid.Health > 0 and gameOverSetting.Value == false or mode == "bypass") and (continueHud.Visible == false or mode == "bypass") then
			if downedTintTween ~= nil then
				downedTintTween:Cancel()
				downedTintTween = nil
			end
			if downedBlurTween ~= nil then
				downedBlurTween:Cancel()
				downedBlurTween = nil
			end
			shortcuts.setSoundAmbient(3.33, 1, "NoReverb")
			shortcuts.stopAllEnviromentSfx()
			if mode == "mute" then
				mainSoundsCurrent:Stop()
			else
				-- no selection, not in game, not spectating and no game over: the lobby look is used
				if selectionHud.Visible == false and not collectionService:HasTag(character, "in-game") and spectateHud.Visible == false and gameOverHud.Visible == false then
					mapName = "lobby"
				end
				if stats:GetAttribute("isDowned") == false and stats:GetAttribute("isDead") == false or mode == "bypass" then
					shortcuts.setEnviroment(mapName, mode)
					if selectionHud.Visible == false and #collectionService:GetTagged("exit") <= 0 or mode == "regular" then
						if forced ~= true and stats:GetAttribute("solo") == false then
							shortcuts.changeCurrentAudio(mapName)
						end
						if stats:GetAttribute("reactorZone") ~= "none" then
							shortcuts.callReactorTemplate(stats:GetAttribute("reactorZone"))
						end
					elseif #collectionService:GetTagged("exit") > 0 or mode == "escape" then
						-- note: changeCurrentAudio runs once in the condition and once more in the body
						if forced ~= true and shortcuts.changeCurrentAudio(mapName .. "_escape") ~= nil then
							shortcuts.changeCurrentAudio(mapName .. "_escape")
						end
						local currentSoundId = mainSoundsCurrent.SoundId
						local escapeLoopBusy = false
						local soundtrackTime = 0
						local soundIdChangedConnection = nil
						local escapeLoopConnection = nil
						local initialSoundId = currentSoundId
						do
							-- the closures below share these aliases; the locals above only hold their initial values
							local escapeLoopBusyRef, soundtrackTimeRef, soundIdChangedRef, escapeLoopRef =
								escapeLoopBusy, soundtrackTime, soundIdChangedConnection, escapeLoopConnection
							-- note: compares the SoundId with "rbxassetid://" followed by the SoundId itself, so it never matches
							soundIdChangedRef = mainSoundsCurrent:GetPropertyChangedSignal("SoundId"):Connect(function()
								if mainSoundsCurrent.SoundId == "rbxassetid://" .. initialSoundId then
									soundIdChangedRef:Disconnect()
									soundIdChangedRef = nil
									if escapeLoopRef ~= nil then
										escapeLoopRef:Disconnect()
										escapeLoopRef = nil
									end
								end
							end)
							if currentSoundId == "rbxassetid://" .. dataStorage.requestAsset("soundtracks", "..._escape", 1) then
								escapeLoopRef = runService.RenderStepped:Connect(function()
									if escapeLoopBusyRef == false then
										escapeLoopBusyRef = true
										soundtrackTimeRef = math.round(mainSoundsCurrent.TimePosition * 10) / 10
										if soundtrackTimeRef >= 12 and escapeMark12 == false then
											escapeMark12 = true
										elseif soundtrackTimeRef >= 53 and escapeMark53 == false then
											escapeMark53 = true
										end
										task.wait(0.1)
										escapeLoopBusyRef = false
									end
								end)
							end
						end
					elseif (mode == "selection" or mode == "soloSelection") and forced ~= true then
						if gamemode.Value == "" then
							if mode == "selection" then
								shortcuts.changeCurrentAudio(mapName .. "_selection")
							else
								shortcuts.changeCurrentAudio("solo_selection")
								colorCorrection.Saturation = -1
							end
						else
							shortcuts.changeCurrentAudio(gamemode.Value)
						end
					end
					if stats:GetAttribute("solo") == true and forced ~= true then
						shortcuts.changeCurrentAudio("solo")
					end
				end
			end
			if displayPlayers:FindFirstChild(localPlayer.Name) and gameOverSetting.Value == false then
				local playerFolder = displayPlayers[localPlayer.Name]
				local blood = playerFolder:WaitForChild("blood")
				if stats:GetAttribute("isDead") == true and spectateHud.Visible == false then
					mainSoundsCurrent:Stop()
					regularSoundEffects.heartbeats:Stop() -- [FIX] stop the heartbeats when dying for good
					shortcuts.setColorCorrection(colorCorrection.Brightness, 0, -1, Color3.fromRGB(255, 0, 0))
					if continueHud.Visible == false and gamemode.Value ~= "doubleTrouble" then
						regularSoundEffects.died:Play()
						task.delay(4, function()
							regularSoundEffects.laugh:Play()
						end)
					end
				elseif stats:GetAttribute("isDowned") == true and mainSoundsCurrent.SoundId ~= "rbxassetid://" .. dataStorage.requestAsset("soundtracks", "downed", 1) then
					shortcuts.setColorCorrection(0, 0, -1, Color3.fromRGB(255, 255, 255))
					local initialBlurSize = blur.Size
					local initialBrightness = colorCorrection.Brightness
					local gameOverChangedConnection = nil
					local bloodChangedConnection = nil
					local grabbedBloodConnection = nil
					local downedRemovedConnection = nil
					do
						-- the closures below share these aliases; the locals above only hold their initial values
						local gameOverChangedRef, bloodChangedRef, grabbedBloodRef, downedRemovedRef =
							gameOverChangedConnection, bloodChangedConnection, grabbedBloodConnection, downedRemovedConnection
						gameOverChangedRef = gameOverSetting:GetPropertyChangedSignal("Value"):Connect(function()
							-- game over: disconnect every listener of the downed state
							if gameOverSetting.Value == true then
								if gameOverChangedRef ~= nil then
									gameOverChangedRef:Disconnect()
									gameOverChangedRef = nil
								end
								if bloodChangedRef ~= nil then
									bloodChangedRef:Disconnect()
									bloodChangedRef = nil
								end
								if downedRemovedRef ~= nil then
									downedRemovedRef:Disconnect()
									downedRemovedRef = nil
								end
								if grabbedBloodRef ~= nil then
									grabbedBloodRef:Disconnect()
									grabbedBloodRef = nil
								end
							end
						end)
						bloodChangedRef = blood:GetPropertyChangedSignal("Value"):Connect(function()
							-- the tint and the blur follow the blood value
							local tintGreen = blood.Value * 0.8
							local tintBlue = blood.Value * 0.8
							local blurSize = 7 + (initialBlurSize - blood.Value / 30)
							local brightness = -0.3 + (initialBrightness + blood.Value / 100)
							if blurSize > 11 then
								blurSize = 11
							elseif blurSize < initialBlurSize then
								blurSize = initialBlurSize
							end
							if initialBrightness < brightness then
								brightness = initialBrightness
							end
							if blood.Value > 100 then
								downedTintTween = tweenService:Create(colorCorrection, downedTweenInfo, {
									TintColor = Color3.fromRGB(255, tintGreen, tintBlue)
								})
							else
								downedTintTween = tweenService:Create(colorCorrection, downedTweenInfo, {
									TintColor = Color3.fromRGB(255, tintGreen, tintBlue),
									Brightness = brightness
								})
							end
							downedBlurTween = tweenService:Create(blur, downedTweenInfo, {
								Size = blurSize
							})
							downedTintTween:Play()
							downedBlurTween:Play()
						end)
						downedRemovedRef = collectionService:GetInstanceRemovedSignal("downed"):Connect(function(instance)
							if instance == character then
								if downedRemovedRef ~= nil then
									downedRemovedRef:Disconnect()
									downedRemovedRef = nil
								end
								if bloodChangedRef ~= nil then
									bloodChangedRef:Disconnect()
									bloodChangedRef = nil
								end
								if gameOverChangedRef ~= nil then
									gameOverChangedRef:Disconnect()
									gameOverChangedRef = nil
								end
								if grabbedBloodRef ~= nil then
									grabbedBloodRef:Disconnect()
									grabbedBloodRef = nil
								end
							end
						end)
						if collectionService:HasTag(character, "metalsonic") then
							screenEffects.createImage("downedBorder", "rbxassetid://15629026059", Color3.fromRGB(0, 0, 0), 0, true)
						else
							screenEffects.createImage("downedBorder", "rbxassetid://15629026059", Color3.fromRGB(85, 0, 0), 0, true)
						end
						if playerFolder:FindFirstChild("grabbed") == nil then
							shortcuts.changeCurrentAudio("downed", true)
						else
							grabbedBloodRef = blood:GetPropertyChangedSignal("Value"):Connect(function()
								if blood.Value >= 100 then
									shortcuts.changeCurrentAudio("grabbed_stage_2", true)
									return
								else
									shortcuts.changeCurrentAudio("grabbed_stage_3", true)
									return
								end
							end)
						end
						shortcuts.setSoundAmbient(1000, 1000, "UnderWater")
					end
				elseif playerFolder:FindFirstChild("hallucinations") then
					colorCorrection.TintColor = Color3.fromRGB(255, 100, 100)
					shortcuts.changeCurrentAudio("hallucinating")
				elseif playerFolder:FindFirstChild("grabbed") or playerFolder:FindFirstChild("grabbing") then
					shortcuts.changeCurrentAudio("grabbed", true)
					shortcuts.setLighting(Color3.fromRGB(0, 0, 0), 0, 1, 1, Color3.fromRGB(70, 70, 70), 12)
				-- [HEARTBEATS FIX] the condition "blood 0 + alive" is handled here
				elseif blood.Value <= 0 and collectionService:HasTag(character, "alive") then
					-- only with the "injured" tag (given by the revive system) do the heartbeats play
					if collectionService:HasTag(character, "injured") then
						regularSoundEffects.heartbeats:Play()
						if colorCorrection.Saturation > -0.6 then
							colorCorrection.Saturation = -0.6
						end
					else
						-- at round start (blood 0, alive, but NOT injured) the sound is muted
						regularSoundEffects.heartbeats:Stop()
					end
				end
			end
			if stats:GetAttribute("inWater") == true then
				shortcuts.setSoundAmbient(100, 2, "UnderWater")
				colorCorrection.Saturation = -0.8
				colorCorrection.TintColor = Color3.fromRGB(255, 44, 44)
				blur.Size = 11
				enviromentSoundEffects.underwater:Play()
			elseif #collectionService:GetTagged("blackout") > 0 and #collectionService:GetTagged("exit") <= 0 then
				colorCorrection.Brightness = 0.12
				colorCorrection.Saturation = -0.5
				lighting.ClockTime = 0
				mainSoundsCurrent.SoundId = "rbxassetid://" .. 104149909232629
				mainSoundsCurrent.Volume = 1
				enviromentSoundEffects.wind:Play()
				shortcuts.setSoundAmbient(300, 2, "StoneRoom")
				atmosphere.Color = Color3.fromRGB(140, 140, 140)
				atmosphere.Density = 0.7
			end
			shortcuts.setSkybox(mapName)
		end
	end

	-- soundtrack: key passed straight to changeCurrentAudio (see shortcuts)
	function enviroment.forceSoundtrack(soundtrack)
		shortcuts.changeCurrentAudio(soundtrack)
	end

	-- returns the name of the map folder inside currentMap ("lobby" when there is none) and
	-- stores it in currentMapName
	function enviroment.findCurrentMap()
		if currentMap:FindFirstChildOfClass("Folder") then
			currentMapName = currentMap:FindFirstChildOfClass("Folder").Name
		else
			currentMapName = "lobby"
		end
		return currentMapName
	end

	-- the connections made below are never disconnected
	local reactorZoneChangedConnection = nil
	local gameOverScreenVisibleConnection = nil
	local gameOverSettingChangedConnection = nil
	local spectateVisibleConnection = nil
	local soloAttributeConnection = nil
	local humanoidDiedConnection = nil
	local isDownedChangedConnection = nil
	local isDeadChangedConnection = nil
	local inWaterChangedConnection = nil
	local exitAddedConnection = nil
	local mapFolderChildAddedConnection = nil
	local blackoutAddedConnection = nil
	local displayPlayersChildAddedConnection = nil

	enviroment.findCurrentMap()
	shortcuts.resetSoundFilters()
	shortcuts.stopAllSfx()
	enviroment.requestEnviroment(currentMapName)
	reactorZoneChangedConnection = stats:GetAttributeChangedSignal("reactorZone"):Connect(function()
		enviroment.findCurrentMap()
		enviroment.requestEnviroment(currentMapName)
	end)
	gameOverScreenVisibleConnection = gameOverHud.screen:GetPropertyChangedSignal("Visible"):Connect(function()
		if gameOverHud.screen.Visible == true then
			if mainSoundsCurrent.SoundId == "rbxassetid://" .. dataStorage.requestAsset("soundtracks", "worst_ending", 1) then
				colorCorrection.Saturation = -1
				return
			elseif mainSoundsCurrent.SoundId == "rbxassetid://" .. dataStorage.requestAsset("soundtracks", "solo_ending", 1) then
				colorCorrection.Saturation = -1
			end
		end
	end)
	gameOverSettingChangedConnection = gameOverSetting:GetPropertyChangedSignal("Value"):Connect(function()
		if gameOverSetting.Value == true then
			enviroment.findCurrentMap()
			enviroment.requestEnviroment(currentMapName, "bypass", true)
			shortcuts.stopAllEnviromentSfx()
			mainSoundsCurrent.Looped = false
			return
		else
			enviroment.findCurrentMap()
			enviroment.requestEnviroment(currentMapName)
			mainSoundsCurrent.Looped = true
			return
		end
	end)
	spectateVisibleConnection = spectateHud:GetPropertyChangedSignal("Visible"):Connect(function()
		if gameOverSetting.Value == false then
			enviroment.findCurrentMap()
			enviroment.requestEnviroment(currentMapName, "bypass")
		end
	end)
	soloAttributeConnection = stats:GetAttributeChangedSignal("solo"):Connect(function()
		enviroment.findCurrentMap()
		enviroment.requestEnviroment(currentMapName)
	end)
	humanoidDiedConnection = humanoid.Died:Connect(function()
		if downedTintTween ~= nil then
			downedTintTween:Cancel()
			downedTintTween = nil
		end
		if downedBlurTween ~= nil then
			downedBlurTween:Cancel()
			downedBlurTween = nil
		end
	end)
	isDownedChangedConnection = stats:GetAttributeChangedSignal("isDowned"):Connect(function()
		if gameOverSetting.Value == false then
			enviroment.findCurrentMap()
			enviroment.requestEnviroment(currentMapName)
		end
	end)
	exitAddedConnection = collectionService:GetInstanceAddedSignal("exit"):Connect(function(_)
		enviroment.findCurrentMap()
		if stats:GetAttribute("isBeingChased") == true and gameOverSetting.Value == false then
			enviroment.requestEnviroment(currentMapName, "bypass", true)
			return
		else
			enviroment.requestEnviroment(currentMapName)
			return
		end
	end)
	isDeadChangedConnection = stats:GetAttributeChangedSignal("isDead"):Connect(function()
		if gameOverSetting.Value == false then
			enviroment.findCurrentMap()
			enviroment.requestEnviroment(currentMapName, "bypass")
		end
	end)
	inWaterChangedConnection = stats:GetAttributeChangedSignal("inWater"):Connect(function()
		enviroment.findCurrentMap()
		enviroment.requestEnviroment(currentMapName)
	end)
	mapFolderChildAddedConnection = currentMap.ChildAdded:Connect(function(child)
		if child.ClassName == "Folder" then
			enviroment.findCurrentMap()
			enviroment.requestEnviroment(currentMapName)
			local folderDestroyingConnection = nil
			do
				-- the handler below captures its own connection handle through this alias
				local folderDestroyingRef = folderDestroyingConnection
				folderDestroyingRef = child.Destroying:Connect(function()
					folderDestroyingRef:Disconnect()
					folderDestroyingRef = nil
					escapeMark12 = false
					escapeMark53 = false
					enviroment.findCurrentMap()
					enviroment.requestEnviroment(currentMapName)
				end)
			end
		end
	end)
	blackoutAddedConnection = collectionService:GetInstanceAddedSignal("blackout"):Connect(function(instance)
		enviroment.findCurrentMap()
		enviroment.requestEnviroment(currentMapName)
		task.delay(0.1, function()
			regularSoundEffects.blackout:Play()
		end)
		local blackoutRemovedConnection = nil
		blackoutRemovedConnection = collectionService:GetInstanceRemovedSignal("blackout"):Connect(function(removedInstance)
			if instance == removedInstance then
				blackoutRemovedConnection:Disconnect()
				blackoutRemovedConnection = nil
				enviroment.findCurrentMap()
				enviroment.requestEnviroment(currentMapName)
			end
		end)
	end)
	displayPlayersChildAddedConnection = displayPlayers.ChildAdded:Connect(function(playerFolder)
		if playerFolder.Name == localPlayer.Name then
			local folderDestroyingConnection = nil
			local statusChildAddedConnection = nil
			do
				-- the handlers below capture their own connection handles through these aliases
				local folderDestroyingRef, statusChildAddedRef = folderDestroyingConnection, statusChildAddedConnection
				folderDestroyingRef = playerFolder.Destroying:Connect(function()
					folderDestroyingRef:Disconnect()
					folderDestroyingRef = nil
					statusChildAddedRef:Disconnect()
					statusChildAddedRef = nil
				end)
				statusChildAddedRef = playerFolder.ChildAdded:Connect(function(statusChild)
					if statusChild.Name == "grabbed" or statusChild.Name == "grabbing" or statusChild.Name == "hallucinations" then
						enviroment.findCurrentMap()
						enviroment.requestEnviroment(currentMapName)
						local statusDestroyingConnection = nil
						do
							local statusDestroyingRef = statusDestroyingConnection
							statusDestroyingRef = statusChild.Destroying:Connect(function()
								if gameOverSetting.Value == false then
									enviroment.findCurrentMap()
									if statusChild.Name == "grabbed" or statusChild.Name == "grabbing" or statusChild.Name == "hallucinations" then
										if stats:GetAttribute("isBeingChased") == true then
											enviroment.requestEnviroment(currentMapName, "bypass", true)
										else
											enviroment.requestEnviroment(currentMapName)
										end
									else
										enviroment.requestEnviroment(currentMapName)
									end
								end
								statusDestroyingRef:Disconnect()
								statusDestroyingRef = nil
							end)
						end
					end
				end)
			end
		end
	end)
end

return enviroment
