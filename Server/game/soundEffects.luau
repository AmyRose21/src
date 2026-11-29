local soundEffects = {}
local ServerScriptService = game:GetService("ServerScriptService")
local Debris = game:GetService("Debris")

local gameFolder = ServerScriptService:FindFirstChild("game")
local replication = require(gameFolder:FindFirstChild("replication"))

local THIEF_SOUNDS = {
	["homingAttackStart"] = "rbxassetid://7699333859",
	["homingAttackDash"] = "rbxassetid://162460823",
	["homingAttackImpact"] = "rbxassetid://5086517804"
}

-- [NUEVO] DICCIONARIO DE SONIDOS FALLBACK (SE AUTO-CREAN JUSTO CUANDO SE PIDEN)
local FALLBACK_SOUNDS = {
	["blocking"] = {
		soundId = "rbxassetid://9113520892",
		volume = 0.5,
		playbackSpeed = 1,
		rollOffMinDistance = 10,
		rollOffMaxDistance = 10000,
		looped = false
	},
	["blocked"] = {
		soundId = "rbxassetid://4516507682",
		volume = 2,
		playbackSpeed = 1.5,
		rollOffMinDistance = 35,
		rollOffMaxDistance = 10000,
		looped = false
	}
}

function soundEffects.createSound(target: Player | Model, soundName: string?, config: {
	soundId: string,
	playing: boolean?,
	playbackSpeed: number?,
	looped: boolean?,
	timePosition: number?,
	volume: number?,
	rollOffMaxDistance: number?,
	rollOffMinDistance: number?,
	rollOffMode: Enum.RollOffMode?
	}): Sound?
	local parentPart: BasePart? = nil

	if typeof(target) == "Instance" and target:IsA("Player") then
		local player = target :: Player
		if not player or not player.Parent then return nil end
		local character: any = player.Character

		-- 1. Prioridad Absoluta a la jerarquía torso.torso
		local torsoFolder: Folder = character:FindFirstChild("torso")
		local torsoMesh: any = torsoFolder and torsoFolder:FindFirstChild("torso")

		-- 2. Fallback por si usan skin R6 estándar sin carpeta torso
		if not torsoMesh then torsoMesh = character:FindFirstChild("HumanoidRootPart") end
		if not torsoMesh then return nil end
		parentPart = torsoMesh

	elseif typeof(target) == "Instance" and target:IsA("Model") then
		local model = target :: Model

		-- Buscar si el modelo (ej. señuelo) tiene torso.torso
		local torsoFolder = model:FindFirstChild("torso")
		local torsoMesh = torsoFolder and torsoFolder:FindFirstChild("torso")

		if torsoMesh then
			parentPart = torsoMesh
		else
			local base = model:FindFirstChild("base") :: MeshPart?
			if base then
				parentPart = base
			else
				parentPart = model.PrimaryPart or model:FindFirstChildOfClass("BasePart")
			end
		end

		if not parentPart then return nil end
	else
		return nil
	end

	local sound = Instance.new("Sound")
	sound.Name = soundName or "sound-" .. math.random(1, 10000)
	sound.SoundId = config.soundId
	if config.playing ~= nil then sound.Playing = config.playing end
	if config.playbackSpeed ~= nil then sound.PlaybackSpeed = config.playbackSpeed end
	if config.looped ~= nil then sound.Looped = config.looped end
	if config.timePosition ~= nil then sound.TimePosition = config.timePosition end
	if config.volume ~= nil then sound.Volume = config.volume end
	if config.rollOffMaxDistance ~= nil then sound.RollOffMaxDistance = config.rollOffMaxDistance end
	if config.rollOffMinDistance ~= nil then sound.RollOffMinDistance = config.rollOffMinDistance end
	if config.rollOffMode ~= nil then sound.RollOffMode = config.rollOffMode end

	sound.Parent = parentPart
	return sound
end

function soundEffects.playSound(target: Player | Model, soundName: string? | Instance): boolean
	local char = nil
	local rootPart = nil

	if typeof(target) == "Instance" and target:IsA("Player") then
		char = target.Character
		rootPart = char and char:FindFirstChild("HumanoidRootPart")
	elseif typeof(target) == "Instance" and target:IsA("Model") then
		char = target
		rootPart = char.PrimaryPart or char:FindFirstChild("HumanoidRootPart")
	end

	-- Manejo directo de Sonidos Thief en caché (Legacy support)
	if typeof(soundName) == "string" and THIEF_SOUNDS[soundName] then
		if rootPart then
			local sfx = Instance.new("Sound", rootPart)
			sfx.Name = soundName
			sfx.SoundId = THIEF_SOUNDS[soundName]
			sfx.Volume = 2
			sfx.RollOffMaxDistance = 1000
			sfx.RollOffMode = Enum.RollOffMode.Linear
			sfx:Play()
			Debris:AddItem(sfx, 3)
			replication.handleReplication(nil, "playSound", char, sfx)
			return true
		end
	end

	if typeof(target) == "Instance" and target:IsA("Player") then
		local player = target :: Player
		if not player or not player.Parent then return false end
		local character: any = player.Character

		-- Prioridad torso.torso
		local torsoFolder: Folder = character:FindFirstChild("torso")
		local torsoMesh: any = torsoFolder and torsoFolder:FindFirstChild("torso")
		if not torsoMesh then torsoMesh = character:FindFirstChild("HumanoidRootPart") end

		if typeof(soundName) == "string" then
			local soundInstance = torsoMesh and torsoMesh:FindFirstChild(soundName)

			-- [CREACIÓN AL VUELO] Si pidieron el sonido y no existe, se crea en este milisegundo.
			if not soundInstance and FALLBACK_SOUNDS[soundName] then
				soundInstance = soundEffects.createSound(player, soundName, FALLBACK_SOUNDS[soundName])
			end

			if soundInstance then
				replication.handleReplication(nil, "playSound", character, soundInstance)
				return true
			end
		else
			replication.handleReplication(nil, "playSound", character, soundName)
			return true
		end

	elseif typeof(target) == "Instance" and target:IsA("Model") then
		local model = target :: Model
		local parentPart: BasePart? = nil

		local torsoFolder = model:FindFirstChild("torso")
		local torsoMesh = torsoFolder and torsoFolder:FindFirstChild("torso")

		if torsoMesh then
			parentPart = torsoMesh
		else
			local base = model:FindFirstChild("base") :: MeshPart?
			if base then
				parentPart = base
			else
				parentPart = model.PrimaryPart or model:FindFirstChildOfClass("BasePart")
			end
		end

		if not parentPart then return false end

		if typeof(soundName) == "string" then
			local soundInstance = parentPart:FindFirstChild(soundName) :: Sound?

			-- [CREACIÓN AL VUELO PARA SEÑUELOS/CLONES]
			if not soundInstance and FALLBACK_SOUNDS[soundName] then
				soundInstance = soundEffects.createSound(model, soundName, FALLBACK_SOUNDS[soundName])
			end

			if soundInstance then
				if soundName == "repaired" then
					local min, max = 0.8, 1.2
					local randomValue = min + math.random() * (max - min)
					soundInstance.PlaybackSpeed = randomValue
				end
				soundInstance:Play()
				return true
			end
		elseif typeof(soundName) == "Instance" and soundName:IsA("Sound") then
			soundName:Play()
			return true
		end
	end

	return false
end

function soundEffects.stopSound(target: Player | Model, soundName: string? | Instance): boolean
	if typeof(target) == "Instance" and target:IsA("Player") then
		local player = target :: Player
		if not player or not player.Parent then return false end
		local character: any = player.Character
		local torsoFolder: Folder = character:FindFirstChild("torso")
		local torsoMesh: any = torsoFolder and torsoFolder:FindFirstChild("torso")

		if not torsoMesh then torsoMesh = character:FindFirstChild("HumanoidRootPart") end

		if typeof(soundName) == "string" then
			local soundInstance = torsoMesh and torsoMesh:FindFirstChild(soundName)
			if soundInstance then
				replication.handleReplication(nil, "stopSound", character, soundInstance)
				return true
			end
		else
			replication.handleReplication(nil, "stopSound", character, soundName)
			return true
		end
	elseif typeof(target) == "Instance" and target:IsA("Model") then
		local model = target :: Model
		local parentPart: BasePart? = nil

		local torsoFolder = model:FindFirstChild("torso")
		local torsoMesh = torsoFolder and torsoFolder:FindFirstChild("torso")

		if torsoMesh then
			parentPart = torsoMesh
		else
			local base = model:FindFirstChild("base") :: MeshPart?
			if base then
				parentPart = base
			else
				parentPart = model.PrimaryPart or model:FindFirstChildOfClass("BasePart")
			end
		end

		if not parentPart then return false end

		if typeof(soundName) == "string" then
			local soundInstance = parentPart:FindFirstChild(soundName) :: Sound?
			if soundInstance then
				soundInstance:Stop()
				return true
			end
		elseif typeof(soundName) == "Instance" and soundName:IsA("Sound") then
			soundName:Stop()
			return true
		end
	end
	return false
end

function soundEffects.playTurretSound(turret: Model, soundName: "damaged"|"destroyed"|"fireSound"|'fullyRepaired'|'placed'|'repaired'|'shot')
	return soundEffects.playSound(turret, soundName)
end

return soundEffects