local l_LocalPlayer_0 = game.Players.LocalPlayer
local l_PlayerGui_0 = l_LocalPlayer_0.PlayerGui
local l_PlayerScripts_0 = l_LocalPlayer_0.PlayerScripts
local l_CurrentCamera_0 = workspace.CurrentCamera
local v4 = l_LocalPlayer_0.Character or l_LocalPlayer_0.CharacterAdded:Wait()
local l_Humanoid_0 = v4:WaitForChild("Humanoid")
local l_Animator_0 = l_Humanoid_0:WaitForChild("Animator")
local l_HumanoidRootPart_0 = v4:WaitForChild("HumanoidRootPart")
local l_l_LocalPlayer_0_Mouse_0 = l_LocalPlayer_0:GetMouse()
local l_gui_0 = l_PlayerGui_0:WaitForChild("gui")
local l_gradients_0 = script:WaitForChild("gradients")
local l_stats_0 = l_PlayerGui_0:WaitForChild("stats")
local l_game_0 = workspace:WaitForChild("game")
local l_currentMap_0 = l_game_0:WaitForChild("currentMap")
local l_selectionIntro_0 = l_game_0:WaitForChild("selectionIntro")
local l_exeList_0 = l_game_0:WaitForChild("exeList")
local l_rules_0 = l_game_0:WaitForChild("rules")
local l_credits_0 = l_game_0:WaitForChild("credits")
local l_mapList_0 = l_game_0:WaitForChild("mapList")
local l_donations_0 = l_game_0:WaitForChild("donations")
local l_characterInfo_0 = l_game_0:WaitForChild("characterInfo")
local l_hud_0 = l_gui_0:WaitForChild("hud")
local l_drowning_0 = l_hud_0:WaitForChild("drowning")
local l_cameras_0 = l_hud_0:WaitForChild("cameras")
local l_secondaryHud_0 = l_hud_0:WaitForChild("secondaryHud")
local l_debug_0 = l_hud_0:WaitForChild("debug")
local l_characterList_0 = l_debug_0:WaitForChild("characterList")
local l_expressionList_0 = l_debug_0:WaitForChild("expressionList")
local l_cooldownsList_0 = l_debug_0:WaitForChild("cooldownsList")
local l_abilities_0 = l_hud_0:WaitForChild("abilities")
local l_buttons_0 = l_hud_0:WaitForChild("buttons")
local l_healthbars_0 = l_hud_0:WaitForChild("healthbars")
local l_spectate_0 = l_hud_0:WaitForChild("spectate")
local l_settings_0 = l_hud_0:WaitForChild("settings")
local l_continue_0 = l_hud_0:WaitForChild("continue")
local l_revive_0 = l_hud_0:WaitForChild("revive")
local l_performance_0 = l_hud_0:WaitForChild("performance")
local l_downed_0 = l_hud_0:WaitForChild("downed")
local l_selection_0 = l_hud_0:WaitForChild("selection")
local l_playerList_0 = l_hud_0:WaitForChild("playerList")
local l_indicators_0 = l_hud_0:WaitForChild("indicators")
local l_mobileButtonPositions_0 = l_hud_0:WaitForChild("mobileButtonPositions")
local l_gameOver_0 = l_hud_0:WaitForChild("gameOver")
local l_intro_0 = l_hud_0:WaitForChild("intro")
local l_info_0 = l_hud_0:WaitForChild("info")
local l_message_0 = l_hud_0:WaitForChild("message")
local l_timer_0 = l_hud_0:WaitForChild("timer")
local l_gamemodeMessage_0 = l_hud_0:WaitForChild("gamemodeMessage")
local l_afkButton_0 = l_buttons_0:WaitForChild("afkButton")
local l_spectateButton_0 = l_buttons_0:WaitForChild("spectateButton")
local l_settingsButton_0 = l_buttons_0:WaitForChild("settingsButton")
local l_ContextActionService_0 = game:GetService("ContextActionService")
local l_CollectionService_0 = game:GetService("CollectionService")
local l_UserInputService_0 = game:GetService("UserInputService")
local l_RunService_0 = game:GetService("RunService")
local l_TweenService_0 = game:GetService("TweenService")
local l_StarterGui_0 = game:GetService("StarterGui")
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage")
local l_Debris_0 = game:GetService("Debris")
local l_Lighting_0 = game:GetService("Lighting")
local l_HapticService_0 = game:GetService("HapticService")
local l_Players_0 = game:GetService("Players")
local l_SoundService_0 = game:GetService("SoundService")
local l_mainSounds_0 = l_SoundService_0:WaitForChild("mainSounds")
local l_soundEffects_0 = l_SoundService_0:WaitForChild("soundEffects")
local l_current_0 = l_mainSounds_0:WaitForChild("current")
local l_chase_0 = l_mainSounds_0:WaitForChild("chase")
local l_enviromentSoundEffects_0 = l_soundEffects_0.enviromentSoundEffects
local l_regularSoundEffects_0 = l_soundEffects_0.regularSoundEffects
local l_atmosphere_0 = l_Lighting_0:WaitForChild("atmosphere")
local l_colorCorrection_0 = l_Lighting_0:WaitForChild("colorCorrection")
local l_blur_0 = l_Lighting_0:WaitForChild("blur")
local l_topDonors_0 = l_ReplicatedStorage_0:WaitForChild("topDonors")
local l_dummies_0 = l_ReplicatedStorage_0:WaitForChild("dummies")
local l_continue_1 = l_dummies_0:WaitForChild("continue")
local l_selection_1 = l_dummies_0:WaitForChild("selection")
local l_skyboxes_0 = l_ReplicatedStorage_0:WaitForChild("skyboxes")
local l_remotes_0 = l_ReplicatedStorage_0:WaitForChild("remotes")
local l_localStorage_0 = l_ReplicatedStorage_0:WaitForChild("localStorage")
local l_selectionProps_0 = l_ReplicatedStorage_0:WaitForChild("selectionProps")
local l_displayPlayers_0 = l_ReplicatedStorage_0:WaitForChild("displayPlayers")
local l_displayStats_0 = l_ReplicatedStorage_0:WaitForChild("displayStats")
local l_settingsDisplay_0 = l_ReplicatedStorage_0:WaitForChild("settingsDisplay")
local l_settings_1 = l_displayStats_0:WaitForChild(l_LocalPlayer_0.Name):WaitForChild("settings")
local l_gameOver_1 = l_settingsDisplay_0:WaitForChild("gameOver")
local l_debugMode_0 = l_settingsDisplay_0:WaitForChild("debugMode")
local l_selectionTimer_0 = l_settingsDisplay_0:WaitForChild("selectionTimer")
local l_gamemode_0 = l_settingsDisplay_0:WaitForChild("gamemode")
local l_particlesStorage_0 = l_localStorage_0:WaitForChild("particlesStorage")
local l_tag_0 = l_localStorage_0:WaitForChild("tag")
local l_arrow_0 = l_localStorage_0:WaitForChild("arrow")
local l_morphs_0 = l_remotes_0:WaitForChild("morphs")
local l_actions_0 = l_remotes_0:WaitForChild("actions")
local l_abilities_1 = l_remotes_0:WaitForChild("abilities")
local l_hitReg_0 = l_remotes_0:WaitForChild("hitReg")
local l_gameStats_0 = l_remotes_0:WaitForChild("gameStats")
local l_expressions_0 = l_remotes_0:WaitForChild("expressions")
local l_headRotation_0 = l_remotes_0:WaitForChild("headRotation")
local l_blink_0 = l_remotes_0:WaitForChild("blink")
local l_replication_0 = l_remotes_0:WaitForChild("replication")
local l_infect_0 = l_remotes_0:WaitForChild("infect")
local l_abilityCooldowns_0 = l_remotes_0:WaitForChild("abilityCooldowns")
local l_movement_0 = l_remotes_0:WaitForChild("movement")
local l_playerSounds_0 = l_remotes_0:WaitForChild("playerSounds")
local l_unreliableReplication_0 = l_remotes_0:WaitForChild("unreliableReplication")
local secondaryFolder = script:WaitForChild("secondary")
local v109 = require(script.default)
local v110 = require(script.animator)
local v111 = require(script.dataStorage)
local v112 = require(script.buttons)
local v113 = require(script.abilities)
local v114 = require(script.healthbars)
local v115 = require(script.downed)
local v116 = require(script.continue)
local v117 = require(script.indicators)
local v118 = require(script.revive)
local v119 = require(script.selection)
local v120 = require(script.enviroment)
local v121 = require(script.mobileButtons)
local v122 = require(secondaryFolder.blink)
local v123 = require(secondaryFolder.headRotation)
local v124 = require(secondaryFolder.playerList)
local v125 = require(secondaryFolder.camera)
local v126 = require(secondaryFolder.chase)
local v127 = require(secondaryFolder.expressions)
local v128 = require(secondaryFolder.ladders)
local v129 = require(secondaryFolder.objects)
local v130 = require(secondaryFolder.texts)
local v131 = require(secondaryFolder.clientReplication)
local v132 = require(secondaryFolder.crosshair)
local v133 = require(secondaryFolder.gameOver)
local v134 = require(secondaryFolder.bloodPool)
local v135 = require(secondaryFolder.panic)
local v136 = require(secondaryFolder.reactors)
local v138 = require(secondaryFolder.mechanics)
local v139 = require(secondaryFolder.cutscene)
local v140 = require(secondaryFolder.intro)
local v141 = require(secondaryFolder.info)
local l_animator_0 = script.animator
local l_dataStorage_0 = script.dataStorage
local l_clientReplication_0 = secondaryFolder.clientReplication
local l_script_0 = script
local l_enviroment_0 = script.enviroment
local l_indicators_1 = script.indicators
local v148 = require(l_clientReplication_0.screenEffects)
local v149 = require(l_clientReplication_0.shortcuts)
local v150 = require(l_indicators_1.shortcuts)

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
	v123.setHeadRotation(
		l_Animator_0,
		l_stats_0,
		v4,
		l_CurrentCamera_0,
		l_HumanoidRootPart_0,
		l_RunService_0,
		l_CollectionService_0,
		l_headRotation_0,
		l_TweenService_0,
		v111
	)
	v123.replicateOtherHeadRotations(
		l_headRotation_0,
		v4,
		l_TweenService_0
	)
	v109.setCustomJumpButton(
		l_CurrentCamera_0,
		l_PlayerGui_0,
		l_hud_0,
		v111,
		l_mobileButtonPositions_0,
		l_gui_0,
		l_TweenService_0
	)
	v109.clearObjectsOnMapRemoval(
		l_currentMap_0
	)
	v109.setPerformanceStats(
		l_gameStats_0,
		l_RunService_0,
		l_performance_0
	)
	v109.setResetButton(
		l_StarterGui_0,
		l_CollectionService_0,
		v4,
		l_Humanoid_0
	)
	v109.setTiltingSystem(
		v4,
		l_HumanoidRootPart_0,
		l_CollectionService_0,
		l_RunService_0,
		l_stats_0
	)
	v109.removeDefaultScripts(
		l_PlayerScripts_0
	)
	v109.SetJumpCooldown(
		l_Humanoid_0,
		l_HumanoidRootPart_0,
		l_stats_0
	)
	v109.hideOwnNametag(
		l_HumanoidRootPart_0
	)
	v109.setDebugStuff(
		l_LocalPlayer_0,
		l_debugMode_0,
		l_cooldownsList_0,
		l_characterList_0,
		l_expressionList_0,
		l_healthbars_0,
		l_morphs_0,
		l_expressions_0,
		l_actions_0,
		l_displayPlayers_0,
		l_settingsDisplay_0
	)
	v109.setMovementReplication(
		v4,
		l_HumanoidRootPart_0,
		l_CollectionService_0,
		l_TweenService_0,
		l_RunService_0,
		l_displayPlayers_0,
		l_movement_0
	)
	v113.setAbilities(
		l_CurrentCamera_0,
		l_LocalPlayer_0,
		v4,
		l_HumanoidRootPart_0,
		l_Humanoid_0,
		l_stats_0,
		l_displayPlayers_0,
		l_script_0,
		l_UserInputService_0,
		l_Debris_0,
		l_RunService_0,
		l_CollectionService_0,
		l_TweenService_0,
		l_ContextActionService_0,
		v111,
		v121,
		l_clientReplication_0,
		l_abilities_0,
		l_selection_0,
		l_intro_0,
		l_hud_0,
		l_secondaryHud_0,
		l_l_LocalPlayer_0_Mouse_0,
		l_abilities_1,
		l_hitReg_0,
		l_actions_0,
		l_abilityCooldowns_0,
		l_localStorage_0,
		v125,
		v110,
		l_regularSoundEffects_0,
		l_enviromentSoundEffects_0,
		v148,
		v120,
		l_current_0,
		l_particlesStorage_0,
		l_currentMap_0,
		l_Lighting_0,
		v132,
		l_PlayerGui_0,
		l_debugMode_0,
		l_indicators_1
	)
	v112.setButtons(
		l_stats_0,
		v4,
		l_Humanoid_0,
		l_CurrentCamera_0,
		l_Debris_0,
		l_SoundService_0,
		l_UserInputService_0,
		l_TweenService_0,
		l_CollectionService_0,
		l_ContextActionService_0,
		l_afkButton_0,
		l_spectateButton_0,
		l_settingsButton_0,
		l_actions_0,
		l_spectate_0,
		l_settings_0,
		l_buttons_0,
		l_healthbars_0,
		v114,
		l_tag_0,
		l_gameOver_1,
		v111,
		l_settings_1,
		l_regularSoundEffects_0,
		l_mobileButtonPositions_0
	)
	v114.setHealthbars(
		l_gamemode_0,
		l_topDonors_0,
		l_gradients_0,
		v4,
		l_Players_0,
		l_displayStats_0,
		l_Debris_0,
		l_UserInputService_0,
		l_CollectionService_0,
		l_RunService_0,
		l_TweenService_0,
		l_healthbars_0,
		l_displayPlayers_0,
		v110,
		v111,
		l_regularSoundEffects_0,
		l_actions_0,
		l_abilityCooldowns_0,
		v148,
		l_debugMode_0,
		l_settings_1,
		l_spectate_0,
		v120,
		l_colorCorrection_0
	)
	v115.setDownedSystem(
		l_LocalPlayer_0,
		v4,
		l_Humanoid_0,
		l_displayPlayers_0,
		l_stats_0,
		l_downed_0,
		l_TweenService_0,
		l_UserInputService_0,
		l_ContextActionService_0,
		l_animator_0,
		v121,
		v111
	)
	v116.setContinueScreenStuff(
		v4,
		l_Humanoid_0,
		l_continue_0,
		l_current_0,
		l_ContextActionService_0,
		l_CollectionService_0,
		l_RunService_0,
		l_TweenService_0,
		l_stats_0,
		l_infect_0,
		l_animator_0,
		l_spectate_0,
		l_gameOver_1,
		l_regularSoundEffects_0,
		l_continue_1,
		v111,
		v120,
		v148,
		l_gamemode_0
	)
	v129.setObjects(
		l_LocalPlayer_0,
		l_CurrentCamera_0,
		v4,
		l_Humanoid_0,
		l_HumanoidRootPart_0,
		l_SoundService_0,
		l_RunService_0,
		l_TweenService_0,
		l_CollectionService_0,
		l_Debris_0,
		l_stats_0,
		l_actions_0,
		l_displayPlayers_0,
		l_currentMap_0,
		l_replication_0,
		l_localStorage_0,
		v150
	)
	v117.setIndicators(
		l_intro_0,
		l_gameOver_0,
		l_displayStats_0,
		l_CurrentCamera_0,
		l_Humanoid_0,
		v4,
		l_indicators_0,
		l_tag_0,
		l_arrow_0,
		l_CollectionService_0,
		l_UserInputService_0,
		l_TweenService_0,
		l_RunService_0,
		l_displayPlayers_0,
		l_Players_0,
		l_stats_0,
		l_localStorage_0
	)
	v118.setReviveMechanic(
		l_stats_0,
		l_displayPlayers_0,
		v4,
		l_HumanoidRootPart_0,
		l_TweenService_0,
		l_UserInputService_0,
		l_CollectionService_0,
		l_RunService_0,
		l_ContextActionService_0,
		l_revive_0,
		l_actions_0,
		v121,
		v111
	)
	v124.setPlayerList(
		l_LocalPlayer_0,
		v4,
		l_Players_0,
		l_UserInputService_0,
		l_CollectionService_0,
		l_ContextActionService_0,
		l_displayStats_0,
		l_playerList_0,
		v111,
		v121,
		l_hud_0,
		l_spectate_0,
		l_selection_0
	)
	v120.setEnviromentSystem(
		l_CurrentCamera_0,
		l_LocalPlayer_0,
		v4,
		l_Humanoid_0,
		l_stats_0,
		l_SoundService_0,
		l_RunService_0,
		l_CollectionService_0,
		l_TweenService_0,
		l_Lighting_0,
		l_skyboxes_0,
		l_colorCorrection_0,
		l_atmosphere_0,
		l_blur_0,
		l_current_0,
		l_regularSoundEffects_0,
		l_enviromentSoundEffects_0,
		l_displayPlayers_0,
		l_gameOver_1,
		l_gameOver_0,
		l_spectate_0,
		l_currentMap_0,
		v111,
		l_selection_0,
		l_continue_0,
		l_localStorage_0,
		v148,
		l_gamemode_0
	)
	v127.setExpressionsSystem(
		v4,
		l_HumanoidRootPart_0,
		l_stats_0,
		l_CollectionService_0,
		l_RunService_0,
		l_expressions_0,
		v111,
		l_enviroment_0,
		l_displayPlayers_0,
		v123
	)
	v128.setLadders(
		v4,
		l_Humanoid_0,
		l_CollectionService_0,
		l_currentMap_0,
		l_displayPlayers_0
	)
	v130.setTexts(
		l_gamemode_0,
		l_stats_0,
		l_currentMap_0,
		v4,
		l_RunService_0,
		l_CollectionService_0,
		l_TweenService_0,
		l_message_0,
		l_timer_0,
		l_settingsDisplay_0,
		l_selection_0,
		l_regularSoundEffects_0
	)
	v131.setClientReplication(
		v111,
		l_displayStats_0,
		l_CurrentCamera_0,
		v4,
		l_HumanoidRootPart_0,
		l_Humanoid_0,
		l_donations_0,
		l_exeList_0,
		l_rules_0,
		l_credits_0,
		l_mapList_0,
		l_characterInfo_0,
		l_stats_0,
		l_abilities_1,
		l_replication_0,
		l_unreliableReplication_0,
		l_CollectionService_0,
		l_TweenService_0,
		l_RunService_0,
		l_UserInputService_0,
		l_HapticService_0,
		l_Debris_0,
		l_SoundService_0,
		l_localStorage_0,
		l_particlesStorage_0,
		l_currentMap_0,
		v110,
		l_displayPlayers_0,
		l_hud_0,
		l_secondaryHud_0,
		l_spectate_0,
		l_gameOver_1,
		l_colorCorrection_0,
		l_blur_0,
		l_regularSoundEffects_0,
		l_settings_1,
		l_gamemodeMessage_0
	)
	v133.setGameOverSystem(
		l_gamemode_0,
		l_displayStats_0,
		l_CurrentCamera_0,
		v4,
		l_Humanoid_0,
		l_gameOver_1,
		l_gameOver_0,
		l_displayPlayers_0,
		v111,
		l_RunService_0,
		l_CollectionService_0,
		l_TweenService_0,
		l_hud_0,
		l_currentMap_0,
		l_enviroment_0,
		l_current_0
	)
	v119.setSelectionScreen(
		l_stats_0,
		l_displayStats_0,
		l_CurrentCamera_0,
		v4,
		l_Humanoid_0,
		l_Debris_0,
		l_RunService_0,
		l_TweenService_0,
		l_ContextActionService_0,
		l_CollectionService_0,
		l_selection_0,
		v111,
		v148,
		v120,
		l_currentMap_0,
		l_regularSoundEffects_0,
		l_replication_0,
		l_morphs_0,
		l_dummies_0,
		l_localStorage_0,
		l_selectionProps_0,
		l_selectionTimer_0,
		l_gamemode_0,
		l_healthbars_0,
		l_abilities_0,
		l_hud_0,
		l_selectionIntro_0,
		l_selection_1
	)
	v135.setPanicMechanic(
		v4,
		l_HumanoidRootPart_0,
		l_gui_0,
		l_colorCorrection_0,
		l_CurrentCamera_0,
		l_current_0,
		l_CollectionService_0,
		l_RunService_0,
		l_TweenService_0,
		l_Debris_0,
		l_SoundService_0,
		l_regularSoundEffects_0,
		v148
	)
	v136.setMapReactors(
		v4,
		l_stats_0,
		l_currentMap_0
	)
	v138.setBarriersMechanic(
		v4,
		l_CollectionService_0
	)
	v138.setShieldsMechanic(
		l_stats_0,
		v4,
		l_Humanoid_0,
		l_HumanoidRootPart_0,
		l_ContextActionService_0,
		l_CollectionService_0,
		l_abilities_1,
		l_clientReplication_0,
		l_secondaryHud_0,
		v111,
		v121
	)
	v138.setMapMechanics(
		l_LocalPlayer_0,
		l_CurrentCamera_0,
		l_stats_0,
		l_displayPlayers_0,
		v4,
		l_Humanoid_0,
		l_HumanoidRootPart_0,
		l_Debris_0,
		l_CollectionService_0,
		l_RunService_0,
		l_TweenService_0,
		l_soundEffects_0,
		l_drowning_0,
		l_actions_0,
		l_localStorage_0,
		l_healthbars_0,
		l_cameras_0,
		l_abilities_0,
		v148,
		v120,
		l_regularSoundEffects_0,
		l_particlesStorage_0,
		l_unreliableReplication_0,
		v149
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
					if l_gameOver_1.Value == true then return end -- FIX: No restaurar música de mapa si hay Game Over
					local mapFolder = workspace:FindFirstChild("game") and workspace.game:FindFirstChild("currentMap")
					local actualMap = mapFolder and mapFolder:GetChildren()[1]
					if actualMap then
						require(l_enviroment_0).requestEnviroment(actualMap.Name, "bypass")
					end
				end
			end)
		end
	end)
end)

return module