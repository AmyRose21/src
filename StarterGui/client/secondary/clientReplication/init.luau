--!nonstrict
--@gameripper665
--[[
    clientReplication.luau
    This module handles client-side replication setup and connections.
]]

-- Top
local module = {}

-- Services
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local HapticService = game:GetService("HapticService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

-- Reference
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local playerScripts = localPlayer:WaitForChild("PlayerScripts")
local currentCamera = workspace.CurrentCamera
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local animator = humanoid:WaitForChild("Animator")
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local mouse = localPlayer:GetMouse()
local gui = playerGui:WaitForChild("gui")
local gradients = playerGui:WaitForChild("client"):WaitForChild("gradients")
local stats = playerGui:WaitForChild("stats")
local gameFolder = workspace:WaitForChild("game")
local currentMap = gameFolder:WaitForChild("currentMap")
local selectionIntro = gameFolder:WaitForChild("selectionIntro")
local exeList = gameFolder:WaitForChild("exeList")
local rules = gameFolder:WaitForChild("rules")
local credits = gameFolder:WaitForChild("credits")
local mapList = gameFolder:WaitForChild("mapList")
local donations = gameFolder:WaitForChild("donations")
local characterInfo = gameFolder:WaitForChild("characterInfo")
local hud = gui:WaitForChild("hud")
local drowning = hud:WaitForChild("drowning")
local cameras = hud:WaitForChild("cameras")
local secondaryHud = hud:WaitForChild("secondaryHud")
local debugHud = hud:WaitForChild("debug")
local characterList = debugHud:WaitForChild("characterList")
local expressionList = debugHud:WaitForChild("expressionList")
local cooldownsList = debugHud:WaitForChild("cooldownsList")
local abilitiesHud = hud:WaitForChild("abilities")
local buttons = hud:WaitForChild("buttons")
local healthbars = hud:WaitForChild("healthbars")
local spectate = hud:WaitForChild("spectate")
local settingsHud = hud:WaitForChild("settings")
local continueHud = hud:WaitForChild("continue")
local reviveHud = hud:WaitForChild("revive")
local performance = hud:WaitForChild("performance")
local downed = hud:WaitForChild("downed")
local selection = hud:WaitForChild("selection")
local playerList = hud:WaitForChild("playerList")
local indicators = hud:WaitForChild("indicators")
local mobileButtonPositions = hud:WaitForChild("mobileButtonPositions")
local gameOverHud = hud:WaitForChild("gameOver")
local intro = hud:WaitForChild("intro")
local info = hud:WaitForChild("info")
local message = hud:WaitForChild("message")
local timer = hud:WaitForChild("timer")
local gamemodeMessage = hud:WaitForChild("gamemodeMessage")
local afkButton = buttons:WaitForChild("afkButton")
local spectateButton = buttons:WaitForChild("spectateButton")
local settingsButton = buttons:WaitForChild("settingsButton")
local mainSounds = SoundService:WaitForChild("mainSounds")
local soundEffects = SoundService:WaitForChild("soundEffects")
local currentSound = mainSounds:WaitForChild("current")
local chaseSound = mainSounds:WaitForChild("chase")
local enviromentSoundEffects = soundEffects:WaitForChild("enviromentSoundEffects")
local regularSoundEffects = soundEffects:WaitForChild("regularSoundEffects")
local atmosphere = Lighting:WaitForChild("atmosphere")
local colorCorrection = Lighting:WaitForChild("colorCorrection")
local blur = Lighting:WaitForChild("blur")
local dummies = ReplicatedStorage:WaitForChild("dummies")
local continueDummy = dummies:WaitForChild("continue")
local selectionDummy = dummies:WaitForChild("selection")
local skyboxes = ReplicatedStorage:WaitForChild("skyboxes")
local remotes = ReplicatedStorage:WaitForChild("remotes")
local localStorage = ReplicatedStorage:WaitForChild("localStorage")
local selectionProps = ReplicatedStorage:WaitForChild("selectionProps")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local displayStats = ReplicatedStorage:WaitForChild("displayStats")
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local settings = displayStats:WaitForChild(localPlayer.Name):WaitForChild("settings")
local gameOver = settingsDisplay:WaitForChild("gameOver")
local debugMode = settingsDisplay:WaitForChild("debugMode")
local selectionTimer = settingsDisplay:WaitForChild("selectionTimer")
local gamemode = settingsDisplay:WaitForChild("gamemode")
local particlesStorage = localStorage:WaitForChild("particlesStorage")
local tag = localStorage:WaitForChild("tag")
local arrow = localStorage:WaitForChild("arrow")
local morphsRemote = remotes:WaitForChild("morphs")
local actionsRemote = remotes:WaitForChild("actions")
local abilitiesRemote = remotes:WaitForChild("abilities")
local hitRegRemote = remotes:WaitForChild("hitReg")
local gameStatsRemote = remotes:WaitForChild("gameStats")
local expressionsRemote = remotes:WaitForChild("expressions")
local headRotationRemote = remotes:WaitForChild("headRotation")
local blinkRemote = remotes:WaitForChild("blink")
local replicationRemote = remotes:WaitForChild("replication")
local infectRemote = remotes:WaitForChild("infect")
local abilityCooldownsRemote = remotes:WaitForChild("abilityCooldowns")
local movementRemote = remotes:WaitForChild("movement")
local playerSoundsRemote = remotes:WaitForChild("playerSounds")
local unreliableReplicationRemote = remotes:WaitForChild("unreliableReplication")

-- Modules
local shortcuts = require(script:WaitForChild("shortcuts"))
local replication = require(script:WaitForChild("replication"))
local unreliableReplication = require(script:WaitForChild("unreliableReplication"))
local screenEffects = require(script:WaitForChild("screenEffects"))
local dataStorage = require(script.Parent.Parent:WaitForChild("dataStorage"))

-- Internal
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

-- Init
task.spawn(function()
    module.setClientReplication()
end)

return module