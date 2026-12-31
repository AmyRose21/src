-- === BEGIN AmyMusicManager.luau ===
local AmyMusicManager = {}
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local GlobalState = ReplicatedStorage

local MUSIC_CONFIG = {
	["amy"] = { { id = "rbxassetid://97940742545113", duration = 230, volume = 1.2, speed = 1 } },
	["amy_prime"] = {
		{ id = "rbxassetid://81937778924210", duration = 152, volume = 2.5, speed = 1 },
		{ id = "rbxassetid://81175538860311", duration = 198, volume = 3, speed = 1 }
	},
	["cream"] = { { id = "rbxassetid://79184013191062", duration = 218, volume = 2, speed = 1 } },
	["shadow"] = { { id = "rbxassetid://94385000996942", duration = 220, volume = 1.5, speed = 1 } },
	["metalsonic"] = { { id = "rbxassetid://71309663985913", duration = 189, volume = 2, speed = 1 } },
	["eggman"] = { { id = "rbxassetid://111583944298145", duration = 197, volume = 2, speed = 1 } },
	["tails"] = { { id = "rbxassetid://85725669235829", duration = 205, volume = 2, speed = 1 } },
	["sally"] = { { id = "rbxassetid://107736428480238", duration = 191, volume = 2, speed = 1 } },
	["sallyspect"] = { { id = "rbxassetid://107736428480238", duration = 191, volume = 2, speed = 1 } },
	["silver"] = { { id = "rbxassetid://78464412165424", duration = 258, volume = 1, speed = 1 } },
	["rouge"] = { { id = "rbxassetid://140418755373322", duration = 144, volume = 1.5, speed = 1 } },
	["rouge_divadoll"] = {
		{ id = "rbxassetid://81937778924210", duration = 152, volume = 3, speed = 1 },
		{ id = "rbxassetid://81175538860311", duration = 198, volume = 3, speed = 1 }
	},
	["knuckles"] = { { id = "rbxassetid://96618865605062", duration = 233, volume = 2, speed = 1 } },
	["sonic"] = {
		{ id = "rbxassetid://138538770875614", duration = 360, volume = 4.5, speed = 1 },
		{ id = "rbxassetid://117549975509619", duration = 360, volume = 4.5, speed = 1 }
	},
	-- [S75] duration = 0: el juego mide la duracion REAL de la pista al cargarla
	-- (Sound.TimeLength) y ajusta a ella el marcador del LMS. Antes ponia 250 a
	-- mano y el temporizador no coincidia con la musica.
	["dante"] = { { id = "rbxassetid://110875410244716", duration = 0, volume = 2, speed = 1 } },
	-- [S75 · THE KIT] Musica de ultimo superviviente (3 min): el marcador del LMS se ajusta a 180 s.
	["thekit"] = { { id = "rbxassetid://134172325656985", duration = 180, volume = 2, speed = 1 } },
	["vanilla"] = { { id = "rbxassetid://114559209162778", duration = 218, volume = 2, speed = 1 } },
	["fiona"] = { { id = "rbxassetid://114559209162778", duration = 218, volume = 2, speed = 1 } },
	["whisper"] = { { id = "rbxassetid://124914914179446", duration = 233, volume = 2, speed = 1 } }, -- Usa música de Blaze (placeholder)
	["tangle"] = { { id = "rbxassetid://124914914179446", duration = 233, volume = 2, speed = 1 } }, -- Usa música de Blaze (placeholder)
	["amyspectr"] = { { id = "rbxassetid://97940742545113", duration = 230, volume = 1.2, speed = 1 } },
    ["lilac"] = { { id = "rbxassetid://94385000996942", duration = 220, volume = 1.5, speed = 1 } }
}
local SURVIVOR_TAGS = {"sonic", "tails", "knuckles", "eggman", "amy", "cream", "sally", "shadow", "rouge", "metalsonic", "silver", "blaze", "vanilla", "fiona", "whisper", "tangle", "amyspectr", "lilac"}

local SUPER_THEMES = {
	{ id = "rbxassetid://97940742545113", volume = 1.3, speed = 1 },
	{ id = "rbxassetid://98900188402098", volume = 1.3, speed = 1 }
}

local BASE_LMS_HEALTH_ADDITION = 75
local TANK_LMS_HEALTH_ADDITION = 100

local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local ingameTimer = settingsDisplay:WaitForChild("ingameTimer")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")

local isLMSActive = false
local isSuperActive = false
local lmsMusicSound = nil
local hasReceivedLMSBonus = false

local function getValidLMSSurvivor(): (Model?, string?, Player?, {Model}?)
	local downedPlayers = CollectionService:GetTagged("downed")
	if #downedPlayers > 0 then return nil, nil, nil, nil end

	local alivePlayers = CollectionService:GetTagged("alive")
	if #alivePlayers == 2 then
		local surv1 = alivePlayers[1]
		local surv2 = alivePlayers[2]

		if surv1 and surv2 then
			local isAmy1 = surv1:GetAttribute("IsAmyPrime") or surv1:HasTag("amyrosefrontier") or surv1:HasTag("amyspectr")
			local isSonic1 = surv1:GetAttribute("IsSonicPrime") or surv1:HasTag("sonic")
			local isAmy2 = surv2:GetAttribute("IsAmyPrime") or surv2:HasTag("amyrosefrontier") or surv2:HasTag("amyspectr")
			local isSonic2 = surv2:GetAttribute("IsSonicPrime") or surv2:HasTag("sonic")

			local customConfigsJson = GlobalState:GetAttribute("CustomLMSConfigs")
			local customConfigs = {}
			if customConfigsJson then
				pcall(function() customConfigs = HttpService:JSONDecode(customConfigsJson) end)
			end

			for key, customDuo in pairs(customConfigs) do
				if string.find(key, "custom_duo_") then
					if customDuo.char1 and customDuo.char2 and customDuo.char1 ~= "" and customDuo.char2 ~= "" then
						local s1Match = surv1:HasTag(customDuo.char1) or surv1:HasTag(customDuo.char2)
						local s2Match = surv2:HasTag(customDuo.char1) or surv2:HasTag(customDuo.char2)
						if s1Match and s2Match and ((surv1:HasTag(customDuo.char1) and surv2:HasTag(customDuo.char2)) or (surv1:HasTag(customDuo.char2) and surv2:HasTag(customDuo.char1))) then
							local targetChar = surv1:HasTag(customDuo.char1) and surv1 or surv2
							local targetPlr = Players:GetPlayerFromCharacter(targetChar)
							if targetPlr then
								return targetChar, key, targetPlr, alivePlayers
							end
						end
					end
				end
			end

			if (isAmy1 and isSonic2) or (isSonic1 and isAmy2) then
				local sonicChar = isSonic1 and surv1 or surv2
				local sonicPlr = Players:GetPlayerFromCharacter(sonicChar)
				if sonicPlr then
					return sonicChar, "duo_sonic", sonicPlr, alivePlayers
				end
			end

			if isAmy1 or isAmy2 then
				local targetChar = isAmy1 and surv2 or surv1
				local targetPlr = Players:GetPlayerFromCharacter(targetChar)
				local survTag = "unknown"
				for _, tag in ipairs(SURVIVOR_TAGS) do
					if targetChar:HasTag(tag) then survTag = tag; break end
				end
				return targetChar, "duo_" .. survTag, targetPlr, alivePlayers
			end
		end
	end

	if #alivePlayers == 1 then
		local survivor = alivePlayers[1]
		local plr = Players:GetPlayerFromCharacter(survivor)
		if survivor and plr then
			if (survivor:HasTag("amy") or survivor:HasTag("amyrosefrontier") or survivor:HasTag("amyspectr")) and survivor:GetAttribute("IsAmyPrime") then
				return survivor, "amy_prime", plr, nil
			end

			if survivor:HasTag("rouge") and survivor:GetAttribute("DivaDoll") then
				return survivor, "rouge_divadoll", plr, nil
			end

			if survivor:HasTag("sallytrue") or survivor:HasTag("sallyspect") then
				return survivor, "sally", plr, nil
			end

			for tag, config in pairs(MUSIC_CONFIG) do
				if survivor:HasTag(tag) then
					if tag == "shadow" and not survivor:GetAttribute("IsShady") then continue end
					if tag == "amy_prime" or tag == "rouge_divadoll" then continue end
					return survivor, tag, plr, nil
				end
			end

			return survivor, "vanilla", plr, nil
		end
	end

	return nil, nil, nil, nil
end

local function arePlayersSelecting()
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if char and char:HasTag("selecting") then return true end
	end
	return false
end

local function applyLMSHealthBonus(player: Player, character: Model, charType: string)
	local healthBonus = BASE_LMS_HEALTH_ADDITION
	if charType == "shadow" or charType == "metalsonic" then
		healthBonus = TANK_LMS_HEALTH_ADDITION
	end
	local playerFolder = displayPlayers:FindFirstChild(player.Name)
	if playerFolder then
		local healthObj = playerFolder:FindFirstChild("health")
		if healthObj and (healthObj:IsA("NumberValue") or healthObj:IsA("IntValue")) then
			local currentMax = healthObj:GetAttribute("maxHealth") or 100
			local newMaxHealth = currentMax + healthBonus
			healthObj:SetAttribute("maxHealth", newMaxHealth)
			healthObj.Value = healthObj.Value + healthBonus
		end
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.MaxHealth = humanoid.MaxHealth + healthBonus
		humanoid.Health = humanoid.Health + healthBonus
	end
	local torso = character:FindFirstChild("torso") or character:FindFirstChild("HumanoidRootPart")
	if torso then
		local particles = Instance.new("ParticleEmitter")
		particles.Color = ColorSequence.new(Color3.fromRGB(0, 255, 0))
		particles.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0)})
		particles.Texture = "rbxassetid://243098098"
		particles.Lifetime = NumberRange.new(1, 2)
		particles.Rate = 20
		particles.Speed = NumberRange.new(2, 4)
		particles.Parent = torso
		Debris:AddItem(particles, 2.1)
	end
end

function AmyMusicManager.silenceMusic()
	local mainSounds = SoundService:FindFirstChild("mainSounds")
	if mainSounds then
		for _, s in pairs(mainSounds:GetChildren()) do
			if s:IsA("Sound") then s.Volume = 0 end
		end
	end
	if lmsMusicSound then lmsMusicSound.Volume = 0 end
end

function AmyMusicManager.restoreMusic()
	local mainSounds = SoundService:FindFirstChild("mainSounds")
	if mainSounds then
		for _, s in pairs(mainSounds:GetChildren()) do
			if s:IsA("Sound") then
				if s.Name == "current" then s.Volume = 1.5 end
				if s.Name == "chase" then s.Volume = 1.5 end
			end
		end
	end
end

function AmyMusicManager.triggerSuperMode(player: Player, character: Model)
	isSuperActive = true
	isLMSActive = true
	GlobalState:SetAttribute("LMSActive", true)
	if lmsMusicSound then lmsMusicSound:Destroy(); lmsMusicSound = nil end

	AmyMusicManager.silenceMusic()

	local chosenData = SUPER_THEMES[math.random(1, #SUPER_THEMES)]
	local mainSounds = SoundService:FindFirstChild("mainSounds")
	lmsMusicSound = Instance.new("Sound")
	lmsMusicSound.Name = "Super_Amy_Theme"
	lmsMusicSound.SoundId = chosenData.id
	lmsMusicSound.Looped = true
	lmsMusicSound.Volume = chosenData.volume or 1.3
	lmsMusicSound.PlaybackSpeed = chosenData.speed or 1
	lmsMusicSound.Parent = mainSounds or SoundService

	if mainSounds and mainSounds:IsA("SoundGroup") then
		lmsMusicSound.SoundGroup = mainSounds
	end
	lmsMusicSound:Play()

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.MaxHealth = math.huge
		humanoid.Health = math.huge
	end
end

function AmyMusicManager.deactivateSuperMode()
	if not isSuperActive then return end
	isSuperActive = false
	isLMSActive = false
	GlobalState:SetAttribute("LMSActive", nil)
	if lmsMusicSound then lmsMusicSound:Destroy(); lmsMusicSound = nil end
	AmyMusicManager.restoreMusic()
end

function AmyMusicManager.activateLMS(charType: string, survivor: Model, player: Player, duoTable: {Model}?)
	-- [LMS-TOGGLE-V1] Red de seguridad: con el modo apagado (boton del menu de
	-- skins de Amy), LMS no arranca aunque otro flujo llegue a llamar aqui.
	-- Super Mode NO pasa por esta funcion y sigue igual (transformacion
	-- manual de Amy Prime).
	if workspace:GetAttribute("DisableLMS") == true then return end
	if isSuperActive or isLMSActive or arePlayersSelecting() then return end

	isLMSActive = true
	GlobalState:SetAttribute("LMSActive", true)

	local selected = nil
	local customConfigsJson = GlobalState:GetAttribute("CustomLMSConfigs")
	local customConfigs = {}
	if customConfigsJson then
		pcall(function() customConfigs = HttpService:JSONDecode(customConfigsJson) end)
	end

	local customCfg = customConfigs[charType]
	if customCfg and customCfg.id and customCfg.id ~= "" then
		selected = { 
			id = "rbxassetid://" .. customCfg.id, 
			volume = tonumber(customCfg.volume) or 2, 
			speed = tonumber(customCfg.speed) or 1,
			pitch = tonumber(customCfg.pitch) or 1,
			duration = tonumber(customCfg.duration) or 0
		}
	end

	if not selected then
		-- Si charType = "duo_tails" y no tiene config, usa fallback "amy" o su por defecto.
		local baseCharType = charType:gsub("duo_", ""):gsub("custom_duo_%d+", "sonic")
		local choices = MUSIC_CONFIG[baseCharType] or MUSIC_CONFIG["amy"]
		selected = choices[math.random(1, #choices)]
	end

	AmyMusicManager.silenceMusic()
	if lmsMusicSound then lmsMusicSound:Destroy() end

	local mainSounds = SoundService:FindFirstChild("mainSounds")
	lmsMusicSound = Instance.new("Sound")
	lmsMusicSound.Name = "LMS_Active_Music"
	lmsMusicSound.SoundId = selected.id
	lmsMusicSound.Looped = true
	lmsMusicSound.Volume = selected.volume or 2
	lmsMusicSound.PlaybackSpeed = selected.speed or 1
	lmsMusicSound.Parent = mainSounds or SoundService

	local targetPitch = selected.pitch or 1
	local pitchShift = Instance.new("PitchShiftSoundEffect")
	pitchShift.Octave = targetPitch
	pitchShift.Parent = lmsMusicSound

	if mainSounds and mainSounds:IsA("SoundGroup") then
		lmsMusicSound.SoundGroup = mainSounds
	end

	lmsMusicSound:Play()

	task.spawn(function()
		local setDuration = selected.duration or 0
		if setDuration <= 0 then
			if not lmsMusicSound.IsLoaded then
				lmsMusicSound.Loaded:Wait()
			end
			setDuration = math.ceil(lmsMusicSound.TimeLength)
		end

		if setDuration > 0 then
			ingameTimer:SetAttribute("StopTimer", true)
			ingameTimer.Value = setDuration
			task.delay(0.5, function() ingameTimer:SetAttribute("StopTimer", nil) end)
		end
	end)

	if not hasReceivedLMSBonus then
		task.delay(0.1, function()
			if duoTable then
				for _, s in ipairs(duoTable) do
					local p = Players:GetPlayerFromCharacter(s)
					if p then applyLMSHealthBonus(p, s, "sonic") end
				end
			elseif survivor and survivor.Parent then
				applyLMSHealthBonus(player, survivor, charType)
			end
		end)
		hasReceivedLMSBonus = true
	end
end

function AmyMusicManager.deactivateLMS()
	if not isLMSActive then return end
	isLMSActive = false
	isSuperActive = false
	GlobalState:SetAttribute("LMSActive", nil)
	if lmsMusicSound then lmsMusicSound:Destroy(); lmsMusicSound = nil end
	AmyMusicManager.restoreMusic()
end

function AmyMusicManager.startMonitoring()
	GlobalState:SetAttribute("LMSActive", nil)
	if RunService:IsStudio() and workspace:GetAttribute("DisableLMS") == nil then
		workspace:SetAttribute("DisableLMS", true)
	end

	local lastDeadFakesCount = 0
	task.spawn(function()
		while true do
			task.wait(0.5)
			-- [LMS-TOGGLE-V1] El interruptor de la duena ya no es solo para Studio: el
			-- boton del menu de skins escribe DisableLMS tambien en servidores reales.
			-- Con el modo apagado la ronda fluye como antes del LMS (sin musica, sin
			-- bonus, sin pausa del timer); si estaba sonando, se corta en el acto.
			if workspace:GetAttribute("DisableLMS") == true then
				if isLMSActive and not isSuperActive then AmyMusicManager.deactivateLMS() end
				continue
			end
			if isSuperActive then continue end

			local currentDeadFakes = 0
			for _, p in ipairs(Players:GetPlayers()) do
				local c = p.Character
				if c and (c:HasTag("dead") or c:HasTag("downed")) then
					if not (c:GetAttribute("IsSonicPrime") or c:GetAttribute("IsShady") or c:GetAttribute("DivaDoll") or c:GetAttribute("IsSallyTrue") or c:GetAttribute("IsAmyPrime")) then
						currentDeadFakes += 1
					end
				end
			end

			local newFakeDeaths = math.max(0, currentDeadFakes - lastDeadFakesCount)
			lastDeadFakesCount = currentDeadFakes

			for _, pAMY in ipairs(Players:GetPlayers()) do
				local pc = pAMY.Character
				if pc and pc:GetAttribute("IsAmyPrime") then
					if pc:GetAttribute("IsSuperForm") or isSuperActive then
						pc:SetAttribute("SadnessMeter", 0)
						continue
					end
					local currSadness = pc:GetAttribute("SadnessMeter") or 0
					local targetSadness = newFakeDeaths > 0 and math.clamp(currSadness + (newFakeDeaths * 30), 0, 100) or math.clamp(currSadness - 1, 0, 100)
					pc:SetAttribute("SadnessMeter", targetSadness)
				end
			end

			local survivor, charType, player = getValidLMSSurvivor()
			local selecting = arePlayersSelecting()

			if survivor and charType and player and not selecting and not isLMSActive then
				task.wait(1.2)
				local stillSurvivor, _, _ = getValidLMSSurvivor()
				if stillSurvivor == survivor and not isLMSActive and not settingsDisplay.gameOver.Value then
					AmyMusicManager.activateLMS(charType, survivor, player)
				end
			end

			if isLMSActive and not isSuperActive and not survivor then
				AmyMusicManager.deactivateLMS()
			end
		end
	end)
end

function AmyMusicManager.onRoundEnd()
	AmyMusicManager.deactivateLMS()
	hasReceivedLMSBonus = false
	isSuperActive = false
	GlobalState:SetAttribute("LMSActive", nil)
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if char then
			char:SetAttribute("IsSuperForm", nil)
			char:SetAttribute("IsAmyPrime", nil)
			if char:HasTag("Super") then char:RemoveTag("Super") end
		end
	end
end

function AmyMusicManager.onRoundStart()
	hasReceivedLMSBonus = false
	isSuperActive = false
	GlobalState:SetAttribute("LMSActive", nil)
	-- [FIX FINAL ESCAPE] Destruir la música LMS del ciclo anterior: sin esto, el
	-- tema LMS seguía sonando dentro de la zona siguiente (onRoundStart no la
	-- apagaba) y se mezclaba con la música del mapa. deactivateLMS se auto-salta
	-- si no hay LMS activa, así que es seguro llamarlo siempre.
	AmyMusicManager.deactivateLMS()
end

function AmyMusicManager.isSuper() return isSuperActive end

function AmyMusicManager.getAllAudioIds()
	local ids = {}
	for _, configList in pairs(MUSIC_CONFIG) do
		for _, track in ipairs(configList) do table.insert(ids, track.id) end
	end
	for _, track in ipairs(SUPER_THEMES) do table.insert(ids, track.id) end
	return ids
end

local remotes = ReplicatedStorage:FindFirstChild("remotes")
if remotes then
	local getAudioFunc = remotes:FindFirstChild("GetServerAudioIDs") or Instance.new("RemoteFunction", remotes)
	getAudioFunc.Name = "GetServerAudioIDs"
	getAudioFunc.OnServerInvoke = function(player) return AmyMusicManager.getAllAudioIds() end
end

return AmyMusicManager
-- === END AmyMusicManager.luau ===