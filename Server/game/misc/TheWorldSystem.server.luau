local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local remotes = ReplicatedStorage:FindFirstChild("remotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "remotes"
	remotes.Parent = ReplicatedStorage
end

local timeStopRemote = remotes:FindFirstChild("TheWorldRemote")
if not timeStopRemote then
	timeStopRemote = Instance.new("RemoteEvent")
	timeStopRemote.Name = "TheWorldRemote"
	timeStopRemote.Parent = remotes
end

local DURATION = 13
local COOLDOWN = 20
local isTimeStopped = false
local currentCaster = nil
local timeStopCooldown = false

-- [AMY PRIME · Task 29] Intro de la dueña: cuando ELLA detiene el tiempo con
-- una Amy (normal, spectr, frontier, legacy) con estatus Prime, PRIMERO se
-- escucha su audio especial (elegido al azar) y la detección de tiempo real
-- se activa 0.5s después con su sonido ORIGINAL (ZaWarudoStop) y su efecto
-- completo. Cualquier otro caster: sin intro ni retardo (todo original).
local DUENA_USER_ID = 9052988857
local DUENA_NAME = "AmyRose_Dm0"
local PRIME_INTRO_DELAY = 0.5
local PRIME_INTRO_SOUNDS = 2

local function isAmyVariantChar(char)
	for _, tagName in ipairs({ "amy", "amylegacy", "amyspectr", "amyrosefrontier" }) do
		if char:HasTag(tagName) then return true end
	end
	return false
end

local function isPrimeOwnerCaster(casterPlayer, casterChar)
	if not casterPlayer or not casterChar then return false end
	if casterPlayer.UserId ~= DUENA_USER_ID and casterPlayer.Name ~= DUENA_NAME then return false end
	if not isAmyVariantChar(casterChar) then return false end
	return casterChar:GetAttribute("IsAmyPrime") == true or casterPlayer:GetAttribute("GlobalAmyPrime") == true
end


local frozenData = {
	Parts = {},
	Animators = {},
	Velocities = {},
	AssemblyVelocities = {}
}

local function resumeTime()
	if not isTimeStopped then return end
	if currentCaster then
		currentCaster:SetAttribute("IsTimeStopCaster", nil)
	end
	isTimeStopped = false
	currentCaster = nil
	ReplicatedStorage:SetAttribute("TimeStopped", nil)

	timeStopRemote:FireAllClients("Resume")

	for animator, tracks in pairs(frozenData.Animators) do
		if animator and animator.Parent then
			for track, speed in pairs(tracks) do
				if track then track:AdjustSpeed(speed) end
			end
		end
	end

	for velObj, state in pairs(frozenData.Velocities) do
		if velObj and velObj.Parent then
			velObj.Enabled = state
		end
	end

	for part, anchoredState in pairs(frozenData.Parts) do
		if part and part.Parent then
			part.Anchored = anchoredState
			if frozenData.AssemblyVelocities[part] then
				part.AssemblyLinearVelocity = frozenData.AssemblyVelocities[part]
			end
		end
	end

	frozenData = { Parts = {}, Animators = {}, Velocities = {}, AssemblyVelocities = {} }
end

-- Función para evitar anclar accesorios de los jugadores inmunes
local function getCharacterFromDescendant(descendant)
	local current = descendant
	while current and current ~= workspace do
		if current:IsA("Model") and current:FindFirstChildOfClass("Humanoid") then
			return current
		end
		current = current.Parent
	end
	return nil
end

local function executeStop(casterPlayer, casterChar, skipCooldown)
	if isTimeStopped then return end
	isTimeStopped = true
	currentCaster = casterPlayer

	if not skipCooldown then
		timeStopCooldown = true
	end

	local originPos = casterChar and casterChar.PrimaryPart and casterChar.PrimaryPart.Position or Vector3.zero

	casterPlayer:SetAttribute("IsTimeStopCaster", true)
	ReplicatedStorage:SetAttribute("TimeStopped", true)
	timeStopRemote:FireAllClients("Stop", originPos, casterChar)

	task.delay(1, function()
		if not isTimeStopped then return end

		local function isImmuneToTimeStop(model)
			if not model then return false end
			if model:GetAttribute("IsAmyPrime") or model:GetAttribute("SharedStand") == "TheWorld" then return true end

			-- Por si acaban de reaparecer y el Character aún no carga bien su atributo, revisamos el Player
			local plr = Players:GetPlayerFromCharacter(model)
			if plr then
				if plr:GetAttribute("HasStand") == "TheWorld" or plr.Name == "AmyRose_Dm0" then return true end
			end

			return model:HasTag("peelingOut") or model:HasTag("CarryingAmy") or model:HasTag("CarriedBySonic")
		end

		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and obj ~= casterChar then
				if isImmuneToTimeStop(obj) then continue end
				local root = obj:FindFirstChild("HumanoidRootPart")
				if root then
					frozenData.Parts[root] = root.Anchored
					frozenData.AssemblyVelocities[root] = root.AssemblyLinearVelocity
					root.Anchored = true
				end
				local animator = obj:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
				if animator then
					frozenData.Animators[animator] = {}
					for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
						frozenData.Animators[animator][track] = track.Speed
						track:AdjustSpeed(0)
					end
				end
			elseif (obj:IsA("LinearVelocity") or obj:IsA("BodyVelocity")) then
				local parentChar = getCharacterFromDescendant(obj)
				-- Ignorar velocidades que pertenezcan a un jugador inmune o al propio caster
				if parentChar and (parentChar == casterChar or isImmuneToTimeStop(parentChar)) then continue end

				frozenData.Velocities[obj] = obj.Enabled
				obj.Enabled = false
			elseif obj:IsA("BasePart") and not obj.Anchored and obj.Name ~= "HumanoidRootPart" then
				local parentChar = getCharacterFromDescendant(obj)
				-- Asegurar que ningún accesorio del inmune sea anclado accidentalmente
				if parentChar and (parentChar == casterChar or isImmuneToTimeStop(parentChar)) then continue end

				frozenData.Parts[obj] = obj.Anchored
				frozenData.AssemblyVelocities[obj] = obj.AssemblyLinearVelocity
				obj.Anchored = true
			end
		end
	end)

	task.delay(DURATION, function()
		if isTimeStopped and currentCaster == casterPlayer then
			resumeTime()
		end
	end)

	if not skipCooldown then
		task.delay(COOLDOWN, function()
			timeStopCooldown = false
		end)
	end
end

local function stopTime(casterPlayer)
	if isTimeStopped or timeStopCooldown then return end
	local casterChar = casterPlayer.Character
	if not casterChar then return end

	-- [AMY PRIME] La dueña escucha PRIMERO su audio especial; la detección
	-- de tiempo se activa 0.5s después con su sonido original y su efecto.
	if isPrimeOwnerCaster(casterPlayer, casterChar) then
		if primeIntroPending then return end
		primeIntroPending = true
		timeStopCooldown = true -- reserva la ventana y alinea el cooldown con el cliente

		local soundIndex = math.random(1, PRIME_INTRO_SOUNDS)
		timeStopRemote:FireAllClients("PrimeIntro", soundIndex, casterChar)

		task.delay(PRIME_INTRO_DELAY, function()
			primeIntroPending = false
			if isTimeStopped then return end
			local freshChar = casterPlayer.Parent and casterPlayer.Character or nil
			if not freshChar then return end
			executeStop(casterPlayer, freshChar, true)
		end)

		task.delay(COOLDOWN, function()
			timeStopCooldown = false
		end)
		return
	end

	executeStop(casterPlayer, casterChar, false)
end

timeStopRemote.OnServerEvent:Connect(function(player, action)
	local char = player.Character
	if not char or not char:GetAttribute("IsAmyPrime") then return end
	if action == "Toggle" then
		if isTimeStopped and currentCaster == player then
			resumeTime()
		elseif not isTimeStopped then
			stopTime(player)
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	if isTimeStopped and currentCaster == player then
		resumeTime()
	end
end)