--[[
    CLIENT BOOTSTRAP  (client side, LocalScript)

    Runs once when the local player joins. Waits for the character, the HUD, the
    remotes and the settings folders, requires every client module (in load order:
    the modules have side effects at require time) and then, inside one
    task.spawn, hands each module the objects it needs by calling its setter.
    Nothing else in the client is wired: every other client module is loaded from
    here.

    At the end a hand-written block installs the "global music mute" system of
    Amy Prime (guarded by _G.GlobalMusicMuterInit).

    module.setClientReplication() is a hand-written stub that is never called
    (this is a LocalScript, its return value is discarded). Its body only
    references undeclared globals; it is kept exactly as it was.
]]
local localPlayer = game.Players.LocalPlayer
local playerGui = localPlayer.PlayerGui
local playerScripts = localPlayer.PlayerScripts
local currentCameraInstance = workspace.CurrentCamera
local localCharacter = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local localHumanoid = localCharacter:WaitForChild("Humanoid")
local humanoidAnimator = localHumanoid:WaitForChild("Animator")
local localHumanoidRootPart = localCharacter:WaitForChild("HumanoidRootPart")
local mouse = localPlayer:GetMouse()
local gui = playerGui:WaitForChild("gui")
local gradients = script:WaitForChild("gradients")
local statsFolder = playerGui:WaitForChild("stats")
local gameFolder = workspace:WaitForChild("game")
local currentMapFolder = gameFolder:WaitForChild("currentMap")
local selectionIntro = gameFolder:WaitForChild("selectionIntro")
local exeListFolder = gameFolder:WaitForChild("exeList")
local rulesFolder = gameFolder:WaitForChild("rules")
local creditsFolder = gameFolder:WaitForChild("credits")
local mapListFolder = gameFolder:WaitForChild("mapList")
local donationsFolder = gameFolder:WaitForChild("donations")
local characterInfoFolder = gameFolder:WaitForChild("characterInfo")
local hudFolder = gui:WaitForChild("hud")
local drowning = hudFolder:WaitForChild("drowning")
local cameras = hudFolder:WaitForChild("cameras")
local secondaryHudFolder = hudFolder:WaitForChild("secondaryHud")
local debugHud = hudFolder:WaitForChild("debug")
local characterList = debugHud:WaitForChild("characterList")
local expressionList = debugHud:WaitForChild("expressionList")
local cooldownsList = debugHud:WaitForChild("cooldownsList")
local abilitiesHud = hudFolder:WaitForChild("abilities")
local buttonsHud = hudFolder:WaitForChild("buttons")
local healthbarsHud = hudFolder:WaitForChild("healthbars")
local spectateHud = hudFolder:WaitForChild("spectate")
local settingsHud = hudFolder:WaitForChild("settings")
local continueHud = hudFolder:WaitForChild("continue")
local reviveHud = hudFolder:WaitForChild("revive")
local performanceHud = hudFolder:WaitForChild("performance")
local downedHud = hudFolder:WaitForChild("downed")
local selectionHud = hudFolder:WaitForChild("selection")
local playerListHud = hudFolder:WaitForChild("playerList")
local indicatorsHud = hudFolder:WaitForChild("indicators")
local mobileButtonPositions = hudFolder:WaitForChild("mobileButtonPositions")
local gameOverHud = hudFolder:WaitForChild("gameOver")
local introHud = hudFolder:WaitForChild("intro")
local infoHud = hudFolder:WaitForChild("info")
local messageHud = hudFolder:WaitForChild("message")
local timerHud = hudFolder:WaitForChild("timer")
local gamemodeMessageHud = hudFolder:WaitForChild("gamemodeMessage")
local afkButton = buttonsHud:WaitForChild("afkButton")
local spectateButton = buttonsHud:WaitForChild("spectateButton")
local settingsButton = buttonsHud:WaitForChild("settingsButton")
local contextActionService = game:GetService("ContextActionService")
local collectionService = game:GetService("CollectionService")
local userInputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")
local starterGui = game:GetService("StarterGui")
local replicatedStorage = game:GetService("ReplicatedStorage")
local debris = game:GetService("Debris")
local lighting = game:GetService("Lighting")
local hapticService = game:GetService("HapticService")
local playersService = game:GetService("Players")
local soundService = game:GetService("SoundService")
local mainSoundsFolder = soundService:WaitForChild("mainSounds")
local soundEffects = soundService:WaitForChild("soundEffects")
local mainSoundsCurrent = mainSoundsFolder:WaitForChild("current")
local mainSoundsChase = mainSoundsFolder:WaitForChild("chase")
local enviromentSoundEffects = soundEffects.enviromentSoundEffects
local regularSoundEffectsFolder = soundEffects.regularSoundEffects
local atmosphere = lighting:WaitForChild("atmosphere")
local colorCorrectionEffect = lighting:WaitForChild("colorCorrection")
local blurEffect = lighting:WaitForChild("blur")
local topDonors = replicatedStorage:WaitForChild("topDonors")
local dummies = replicatedStorage:WaitForChild("dummies")
local continueDummy = dummies:WaitForChild("continue")
local selectionDummy = dummies:WaitForChild("selection")
local skyboxes = replicatedStorage:WaitForChild("skyboxes")
local remotes = replicatedStorage:WaitForChild("remotes")
local localStorageFolder = replicatedStorage:WaitForChild("localStorage")
local selectionProps = replicatedStorage:WaitForChild("selectionProps")
local displayPlayersFolder = replicatedStorage:WaitForChild("displayPlayers")
local displayStatsFolder = replicatedStorage:WaitForChild("displayStats")
local settingsDisplay = replicatedStorage:WaitForChild("settingsDisplay")
local playerSettings = displayStatsFolder:WaitForChild(localPlayer.Name):WaitForChild("settings")
local gameOverSetting = settingsDisplay:WaitForChild("gameOver")
local debugMode = settingsDisplay:WaitForChild("debugMode")
local selectionTimer = settingsDisplay:WaitForChild("selectionTimer")
local gamemodeSetting = settingsDisplay:WaitForChild("gamemode")
local particlesStorageFolder = localStorageFolder:WaitForChild("particlesStorage")
local tag = localStorageFolder:WaitForChild("tag")
local arrow = localStorageFolder:WaitForChild("arrow")
local morphsRemote = remotes:WaitForChild("morphs")
local actionsRemote = remotes:WaitForChild("actions")
local abilitiesRemoteEvent = remotes:WaitForChild("abilities")
local hitRegRemote = remotes:WaitForChild("hitReg")
local gameStatsRemote = remotes:WaitForChild("gameStats")
local expressionsRemote = remotes:WaitForChild("expressions")
local headRotationRemote = remotes:WaitForChild("headRotation")
local blinkRemote = remotes:WaitForChild("blink")
local replicationRemoteEvent = remotes:WaitForChild("replication")
local infectRemote = remotes:WaitForChild("infect")
local abilityCooldownsRemote = remotes:WaitForChild("abilityCooldowns")
local movementRemote = remotes:WaitForChild("movement")
local playerSoundsRemote = remotes:WaitForChild("playerSounds")
local unreliableReplicationEvent = remotes:WaitForChild("unreliableReplication")
local secondaryFolder = script:WaitForChild("secondary")
local defaultModule = require(script.default)
local animatorModule = require(script.animator)
local dataStorageModule = require(script.dataStorage)
local buttonsModule = require(script.buttons)
local abilitiesModule = require(script.abilities)
local healthbarsModule = require(script.healthbars)
local downedModule = require(script.downed)
local continueModule = require(script.continue)
local indicatorsModule = require(script.indicators)
local reviveModule = require(script.revive)
local selectionModule = require(script.selection)
local enviromentModule = require(script.enviroment)
local mobileButtonsModule = require(script.mobileButtons)
local blinkModule = require(secondaryFolder.blink)
local headRotationModule = require(secondaryFolder.headRotation)
local playerListModule = require(secondaryFolder.playerList)
local cameraModule = require(secondaryFolder.camera)
local chaseModule = require(secondaryFolder.chase)
local expressionsModule = require(secondaryFolder.expressions)
local laddersModule = require(secondaryFolder.ladders)
local objectsModule = require(secondaryFolder.objects)
local textsModule = require(secondaryFolder.texts)
local clientReplicationModule = require(secondaryFolder.clientReplication)
local crosshairModule = require(secondaryFolder.crosshair)
local gameOverModule = require(secondaryFolder.gameOver)
local bloodPoolModule = require(secondaryFolder.bloodPool)
local panicModule = require(secondaryFolder.panic)
local reactorsModule = require(secondaryFolder.reactors)
local mechanicsModule = require(secondaryFolder.mechanics)
local cutsceneModule = require(secondaryFolder.cutscene)
local introModule = require(secondaryFolder.intro)
local infoModule = require(secondaryFolder.info)
local animatorScript = script.animator
local dataStorageScript = script.dataStorage
local clientReplicationScript = secondaryFolder.clientReplication
local clientScript = script
local enviromentScript = script.enviroment
local indicatorsScript = script.indicators
local screenEffectsModule = require(clientReplicationScript.screenEffects)
local clientReplicationShortcutsModule = require(clientReplicationScript.shortcuts)
local indicatorsShortcutsModule = require(indicatorsScript.shortcuts)

local module = {}

function module.setClientReplication()
	shortcuts.setShortcuts(
		dataStorage,
		displayStats,
		character,
		humanoidRootPart,
		humanoid,
		donations,
		exeList,
		rules,
		credits,
		mapList,
		characterInfo,
		stats,
		settings,
		displayPlayers,
		animator,
		screenEffects,
		CollectionService,
		Debris,
		SoundService,
		RunService,
		TweenService,
		spectate,
		localStorage,
		particlesStorage,
		currentMap,
		blur,
		colorCorrection,
		gameOver,
		secondaryHud,
		regularSoundEffects,
		gamemodeMessage,
		abilitiesRemote
	)
	screenEffects.setScreenEffects(
		currentCamera,
		hud,
		gameOver,
		Debris,
		CollectionService,
		TweenService,
		RunService,
		UserInputService,
		HapticService,
		settings
	)
	screenEffects.setStaticAnimator()
	replication.setReliableClientReplication(character, displayPlayers, shortcuts, screenEffects, replicationRemote)
	unreliableReplication.setUnreliableClientReplication(character, unreliableReplicationRemote, unreliableReplication, shortcuts)
end

task.spawn(function()
	headRotationModule.setHeadRotation(
		humanoidAnimator,
		statsFolder,
		localCharacter,
		currentCameraInstance,
		localHumanoidRootPart,
		runService,
		collectionService,
		headRotationRemote,
		tweenService,
		dataStorageModule
	)
	headRotationModule.replicateOtherHeadRotations(
		headRotationRemote,
		localCharacter,
		tweenService
	)
	defaultModule.setCustomJumpButton(
		currentCameraInstance,
		playerGui,
		hudFolder,
		dataStorageModule,
		mobileButtonPositions,
		gui,
		tweenService
	)
	defaultModule.clearObjectsOnMapRemoval(
		currentMapFolder
	)
	defaultModule.setPerformanceStats(
		gameStatsRemote,
		runService,
		performanceHud
	)
	defaultModule.setResetButton(
		starterGui,
		collectionService,
		localCharacter,
		localHumanoid
	)
	defaultModule.setTiltingSystem(
		localCharacter,
		localHumanoidRootPart,
		collectionService,
		runService,
		statsFolder
	)
	defaultModule.removeDefaultScripts(
		playerScripts
	)
	defaultModule.SetJumpCooldown(
		localHumanoid,
		localHumanoidRootPart,
		statsFolder
	)
	defaultModule.hideOwnNametag(
		localHumanoidRootPart
	)
	defaultModule.setDebugStuff(
		localPlayer,
		debugMode,
		cooldownsList,
		characterList,
		expressionList,
		healthbarsHud,
		morphsRemote,
		expressionsRemote,
		actionsRemote,
		displayPlayersFolder,
		settingsDisplay
	)
	defaultModule.setMovementReplication(
		localCharacter,
		localHumanoidRootPart,
		collectionService,
		tweenService,
		runService,
		displayPlayersFolder,
		movementRemote
	)
	abilitiesModule.setAbilities(
		currentCameraInstance,
		localPlayer,
		localCharacter,
		localHumanoidRootPart,
		localHumanoid,
		statsFolder,
		displayPlayersFolder,
		clientScript,
		userInputService,
		debris,
		runService,
		collectionService,
		tweenService,
		contextActionService,
		dataStorageModule,
		mobileButtonsModule,
		clientReplicationScript,
		abilitiesHud,
		selectionHud,
		introHud,
		hudFolder,
		secondaryHudFolder,
		mouse,
		abilitiesRemoteEvent,
		hitRegRemote,
		actionsRemote,
		abilityCooldownsRemote,
		localStorageFolder,
		cameraModule,
		animatorModule,
		regularSoundEffectsFolder,
		enviromentSoundEffects,
		screenEffectsModule,
		enviromentModule,
		mainSoundsCurrent,
		particlesStorageFolder,
		currentMapFolder,
		lighting,
		crosshairModule,
		playerGui,
		debugMode,
		indicatorsScript
	)
	buttonsModule.setButtons(
		statsFolder,
		localCharacter,
		localHumanoid,
		currentCameraInstance,
		debris,
		soundService,
		userInputService,
		tweenService,
		collectionService,
		contextActionService,
		afkButton,
		spectateButton,
		settingsButton,
		actionsRemote,
		spectateHud,
		settingsHud,
		buttonsHud,
		healthbarsHud,
		healthbarsModule,
		tag,
		gameOverSetting,
		dataStorageModule,
		playerSettings,
		regularSoundEffectsFolder,
		mobileButtonPositions
	)
	healthbarsModule.setHealthbars(
		gamemodeSetting,
		topDonors,
		gradients,
		localCharacter,
		playersService,
		displayStatsFolder,
		debris,
		userInputService,
		collectionService,
		runService,
		tweenService,
		healthbarsHud,
		displayPlayersFolder,
		animatorModule,
		dataStorageModule,
		regularSoundEffectsFolder,
		actionsRemote,
		abilityCooldownsRemote,
		screenEffectsModule,
		debugMode,
		playerSettings,
		spectateHud,
		enviromentModule,
		colorCorrectionEffect
	)
	downedModule.setDownedSystem(
		localPlayer,
		localCharacter,
		localHumanoid,
		displayPlayersFolder,
		statsFolder,
		downedHud,
		tweenService,
		userInputService,
		contextActionService,
		animatorScript,
		mobileButtonsModule,
		dataStorageModule
	)
	continueModule.setContinueScreenStuff(
		localCharacter,
		localHumanoid,
		continueHud,
		mainSoundsCurrent,
		contextActionService,
		collectionService,
		runService,
		tweenService,
		statsFolder,
		infectRemote,
		animatorScript,
		spectateHud,
		gameOverSetting,
		regularSoundEffectsFolder,
		continueDummy,
		dataStorageModule,
		enviromentModule,
		screenEffectsModule,
		gamemodeSetting
	)
	objectsModule.setObjects(
		localPlayer,
		currentCameraInstance,
		localCharacter,
		localHumanoid,
		localHumanoidRootPart,
		soundService,
		runService,
		tweenService,
		collectionService,
		debris,
		statsFolder,
		actionsRemote,
		displayPlayersFolder,
		currentMapFolder,
		replicationRemoteEvent,
		localStorageFolder,
		indicatorsShortcutsModule
	)
	indicatorsModule.setIndicators(
		introHud,
		gameOverHud,
		displayStatsFolder,
		currentCameraInstance,
		localHumanoid,
		localCharacter,
		indicatorsHud,
		tag,
		arrow,
		collectionService,
		userInputService,
		tweenService,
		runService,
		displayPlayersFolder,
		playersService,
		statsFolder,
		localStorageFolder
	)
	reviveModule.setReviveMechanic(
		statsFolder,
		displayPlayersFolder,
		localCharacter,
		localHumanoidRootPart,
		tweenService,
		userInputService,
		collectionService,
		runService,
		contextActionService,
		reviveHud,
		actionsRemote,
		mobileButtonsModule,
		dataStorageModule
	)
	playerListModule.setPlayerList(
		localPlayer,
		localCharacter,
		playersService,
		userInputService,
		collectionService,
		contextActionService,
		displayStatsFolder,
		playerListHud,
		dataStorageModule,
		mobileButtonsModule,
		hudFolder,
		spectateHud,
		selectionHud
	)
	enviromentModule.setEnviromentSystem(
		currentCameraInstance,
		localPlayer,
		localCharacter,
		localHumanoid,
		statsFolder,
		soundService,
		runService,
		collectionService,
		tweenService,
		lighting,
		skyboxes,
		colorCorrectionEffect,
		atmosphere,
		blurEffect,
		mainSoundsCurrent,
		regularSoundEffectsFolder,
		enviromentSoundEffects,
		displayPlayersFolder,
		gameOverSetting,
		gameOverHud,
		spectateHud,
		currentMapFolder,
		dataStorageModule,
		selectionHud,
		continueHud,
		localStorageFolder,
		screenEffectsModule,
		gamemodeSetting
	)
	expressionsModule.setExpressionsSystem(
		localCharacter,
		localHumanoidRootPart,
		statsFolder,
		collectionService,
		runService,
		expressionsRemote,
		dataStorageModule,
		enviromentScript,
		displayPlayersFolder,
		headRotationModule
	)
	laddersModule.setLadders(
		localCharacter,
		localHumanoid,
		collectionService,
		currentMapFolder,
		displayPlayersFolder
	)
	textsModule.setTexts(
		gamemodeSetting,
		statsFolder,
		currentMapFolder,
		localCharacter,
		runService,
		collectionService,
		tweenService,
		messageHud,
		timerHud,
		settingsDisplay,
		selectionHud,
		regularSoundEffectsFolder
	)
	clientReplicationModule.setClientReplication(
		dataStorageModule,
		displayStatsFolder,
		currentCameraInstance,
		localCharacter,
		localHumanoidRootPart,
		localHumanoid,
		donationsFolder,
		exeListFolder,
		rulesFolder,
		creditsFolder,
		mapListFolder,
		characterInfoFolder,
		statsFolder,
		abilitiesRemoteEvent,
		replicationRemoteEvent,
		unreliableReplicationEvent,
		collectionService,
		tweenService,
		runService,
		userInputService,
		hapticService,
		debris,
		soundService,
		localStorageFolder,
		particlesStorageFolder,
		currentMapFolder,
		animatorModule,
		displayPlayersFolder,
		hudFolder,
		secondaryHudFolder,
		spectateHud,
		gameOverSetting,
		colorCorrectionEffect,
		blurEffect,
		regularSoundEffectsFolder,
		playerSettings,
		gamemodeMessageHud
	)
	gameOverModule.setGameOverSystem(
		gamemodeSetting,
		displayStatsFolder,
		currentCameraInstance,
		localCharacter,
		localHumanoid,
		gameOverSetting,
		gameOverHud,
		displayPlayersFolder,
		dataStorageModule,
		runService,
		collectionService,
		tweenService,
		hudFolder,
		currentMapFolder,
		enviromentScript,
		mainSoundsCurrent
	)
	selectionModule.setSelectionScreen(
		statsFolder,
		displayStatsFolder,
		currentCameraInstance,
		localCharacter,
		localHumanoid,
		debris,
		runService,
		tweenService,
		contextActionService,
		collectionService,
		selectionHud,
		dataStorageModule,
		screenEffectsModule,
		enviromentModule,
		currentMapFolder,
		regularSoundEffectsFolder,
		replicationRemoteEvent,
		morphsRemote,
		dummies,
		localStorageFolder,
		selectionProps,
		selectionTimer,
		gamemodeSetting,
		healthbarsHud,
		abilitiesHud,
		hudFolder,
		selectionIntro,
		selectionDummy
	)
	panicModule.setPanicMechanic(
		localCharacter,
		localHumanoidRootPart,
		gui,
		colorCorrectionEffect,
		currentCameraInstance,
		mainSoundsCurrent,
		collectionService,
		runService,
		tweenService,
		debris,
		soundService,
		regularSoundEffectsFolder,
		screenEffectsModule
	)
	reactorsModule.setMapReactors(
		localCharacter,
		statsFolder,
		currentMapFolder
	)
	mechanicsModule.setBarriersMechanic(
		localCharacter,
		collectionService
	)
	mechanicsModule.setShieldsMechanic(
		statsFolder,
		localCharacter,
		localHumanoid,
		localHumanoidRootPart,
		contextActionService,
		collectionService,
		abilitiesRemoteEvent,
		clientReplicationScript,
		secondaryHudFolder,
		dataStorageModule,
		mobileButtonsModule
	)
	mechanicsModule.setMapMechanics(
		localPlayer,
		currentCameraInstance,
		statsFolder,
		displayPlayersFolder,
		localCharacter,
		localHumanoid,
		localHumanoidRootPart,
		debris,
		collectionService,
		runService,
		tweenService,
		soundEffects,
		drowning,
		actionsRemote,
		localStorageFolder,
		healthbarsHud,
		cameras,
		abilitiesHud,
		screenEffectsModule,
		enviromentModule,
		regularSoundEffectsFolder,
		particlesStorageFolder,
		unreliableReplicationEvent,
		clientReplicationShortcutsModule
	)

	-- [SISTEMA DE MUTE GLOBAL DE AMY PRIME]
	task.spawn(function()
		if not _G.GlobalMusicMuterInit then
			_G.GlobalMusicMuterInit = true
			local SoundService = game:GetService("SoundService")
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			local RunService = game:GetService("RunService")

			ReplicatedStorage:GetAttributeChangedSignal("GlobalMusicOverride"):Connect(function()
				local isOverride = ReplicatedStorage:GetAttribute("GlobalMusicOverride") == true
				local soundsToMute = {}
				local mainSounds = SoundService:FindFirstChild("mainSounds")
				if mainSounds then
					for _, s in ipairs(mainSounds:GetChildren()) do table.insert(soundsToMute, s) end
				end
				for _, s in ipairs(SoundService:GetChildren()) do table.insert(soundsToMute, s) end

				for _, sound in ipairs(soundsToMute) do
					if sound:IsA("Sound") and sound.Name ~= "AmyPrimeCustomOverride" then
						if isOverride then
							if not _G.SavedOriginalVolumes then _G.SavedOriginalVolumes = {} end
							_G.SavedOriginalVolumes[sound] = sound.Volume
							sound.Volume = 0
						else
							if _G.SavedOriginalVolumes and _G.SavedOriginalVolumes[sound] then
								sound.Volume = _G.SavedOriginalVolumes[sound]
							end
						end
					end
				end
			end)

			-- Bucle continuo para asegurar que ninguna otra función suba el volumen durante el Override
			RunService.Heartbeat:Connect(function()
				if ReplicatedStorage:GetAttribute("GlobalMusicOverride") == true then
					local soundsToMute = {}
					local mainSounds = SoundService:FindFirstChild("mainSounds")
					if mainSounds then
						for _, s in ipairs(mainSounds:GetChildren()) do table.insert(soundsToMute, s) end
					end
					for _, s in ipairs(SoundService:GetChildren()) do table.insert(soundsToMute, s) end

					for _, sound in ipairs(soundsToMute) do
						if sound:IsA("Sound") and sound.Name ~= "AmyPrimeCustomOverride" and sound.Volume > 0 then
							if not _G.SavedOriginalVolumes then _G.SavedOriginalVolumes = {} end
							_G.SavedOriginalVolumes[sound] = sound.Volume
							sound.Volume = 0
						end
					end
				end
			end)

			-- Reparador del silencio por Cambio de Mapa/Ring
			ReplicatedStorage:GetAttributeChangedSignal("LMSActive"):Connect(function()
				if ReplicatedStorage:GetAttribute("LMSActive") == false or ReplicatedStorage:GetAttribute("LMSActive") == nil then
					if gameOverSetting.Value == true then return end -- FIX: No restaurar música de mapa si hay Game Over
					local mapFolder = workspace:FindFirstChild("game") and workspace.game:FindFirstChild("currentMap")
					local actualMap = mapFolder and mapFolder:GetChildren()[1]
					if actualMap then
						require(enviromentScript).requestEnviroment(actualMap.Name, "bypass")
					end
				end
			end)
		end
	end)
end)

return module
