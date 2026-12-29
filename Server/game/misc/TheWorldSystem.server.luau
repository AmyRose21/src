local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
-- [S60] motor compartido de los stands (detencion total del tiempo)
local StandPowers = require(ServerScriptService:WaitForChild("game"):WaitForChild("misc"):WaitForChild("StandPowers"))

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


local function resumeTime()
	if not isTimeStopped then return end
	if currentCaster then
		currentCaster:SetAttribute("IsTimeStopCaster", nil)
	end
	isTimeStopped = false
	currentCaster = nil
	ReplicatedStorage:SetAttribute("TimeStopped", nil)

	-- [S60] el motor compartido reanuda todo lo que congelo (personajes,
	-- fisicas, proyectiles, sonidos, particulas, stuns, tiempo de la partida)
	StandPowers.resumeTimeNow()

	timeStopRemote:FireAllClients("Resume")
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

	-- [S60] Detencion TOTAL a traves del motor compartido (congela 1 s
	-- despues, como siempre, y reanuda solo a los DURATION segundos). La
	-- duena decide en el panel si quiere congelarse cuando es EXE.
	if not StandPowers.timeStop(casterPlayer, casterChar, DURATION) then
		isTimeStopped = false
		currentCaster = nil
		casterPlayer:SetAttribute("IsTimeStopCaster", nil)
		ReplicatedStorage:SetAttribute("TimeStopped", nil)
		return
	end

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