--!strict

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

-- Reference
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local gamemodeValue = settingsDisplay:WaitForChild("gamemode")
local serverGameFolder = ServerScriptService:FindFirstChild("game")
local globalFolder = ServerScriptService:FindFirstChild("global")
local signalsFolder = globalFolder:FindFirstChild("signals")
local roundStarted = signalsFolder:FindFirstChild("roundStarted")

-- Modules
local revives = require(serverGameFolder:FindFirstChild("revives"))
local guiModule = require(serverGameFolder:FindFirstChild("gui"))

-- Settings
local DOWNED_SETTINGS = {
	INITIAL_BLOOD = 300,
	BLEED_OUT_RATE_PER_SECOND = 3,
	RESPAWN_DELAY = 6,
	IFRAME_DURATION = 10,
	SPEED_BOOST_DURATION = 10,
	EXE_PROXIMITY_DISTANCE = 25
}

-- Variables
local PlayerState = {
	ALIVE = "alive",
	DOWNED = "downed", 
	DEAD = "dead",
	RESPAWNING = "respawning"
}

local playerStates = {}
local playerConnections = {}
local playerCoroutines = {}

-- [FIX GRAVEDAD] Función: Limpiar fuerzas, caer recto y anclar al tocar suelo
local function forceGroundAndFreeze(character: Model, freeze: boolean)
	local hrp = character:FindFirstChild("HumanoidRootPart") :: BasePart
	
	if hrp then
		if freeze then
			-- 1. DESTRUIR FUERZAS DEL ROLL/HABILIDADES INMEDIATAMENTE
			-- Esto evita que el personaje salga disparado o flote por el LinearVelocity del Roll
			for _, obj in ipairs(hrp:GetChildren()) do
				if obj:IsA("LinearVelocity") or obj:IsA("BodyVelocity") or obj:IsA("AlignOrientation") or obj:IsA("VectorForce") or obj:IsA("BodyGyro") then
					-- No borramos el RootJoint u otros esenciales, solo físicas externas
					obj:Destroy()
				end
			end
			
			-- 2. FRENAR VELOCIDAD HORIZONTAL, MANTENER VERTICAL (GRAVEDAD)
			-- X y Z a 0 para que no deslice. Y se mantiene para que caiga.
			hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0)
			hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			
			-- 3. ESPERAR A TOCAR EL SUELO
			task.spawn(function()
				local startTick = tick()
				-- Damos un máximo de 4 segundos para caer (por si cae al vacío)
				while tick() - startTick < 7 do
					-- Raycast corto hacia abajo para ver si estamos en el suelo
					local rayParams = RaycastParams.new()
					rayParams.FilterDescendantsInstances = {character}
					rayParams.FilterType = Enum.RaycastFilterType.Exclude
					
					local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -3.5, 0), rayParams)
					
					if hit then
						-- TOCÓ SUELO: Romper el bucle y anclar
						break 
					end
					
					-- Si sigue en el aire, asegurarse que no gane velocidad horizontal fantasma
					if hrp and hrp.Parent then
						hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0)
					else
						return -- El personaje se borró
					end
					
					task.wait(0.1)
				end
				
				-- 4. ANCLAR FINALMENTE
				if hrp and hrp.Parent then
					hrp.Anchored = true
				end
			end)
		else
			-- Al revivir, devolvemos físicas
			hrp.Anchored = false
		end
	end
end

-- Internal
local function cleanupPlayer(player: Player)
	if playerCoroutines[player] then
		for _, coroutine in pairs(playerCoroutines[player]) do
			task.cancel(coroutine)
		end
		playerCoroutines[player] = nil
	end

	if playerConnections[player] then
		for _, connection in pairs(playerConnections[player]) do
			if connection and connection.Connected then
				connection:Disconnect()
			end
		end
		playerConnections[player] = nil
	end

	playerStates[player] = nil
end

local function setPlayerState(player: Player, newState: string)
	if not player or not player.Parent then
		return false
	end

	local currentState = playerStates[player]
	if currentState == newState then
		return false
	end

	playerStates[player] = newState
	return true
end

local function getPlayerState(player: Player): string?
	return playerStates[player]
end

local function updatePlayerDisplay(player: Player, isDowned: boolean, isDead: boolean)
	local playerDisplay = displayPlayers:FindFirstChild(player.Name)
	if not playerDisplay then
		return
	end

	playerDisplay:SetAttribute("isDowned", isDowned)
	playerDisplay:SetAttribute("isDead", isDead)
end

local function updateCharacterTags(character: Model, state: string)
	if not character or not character.Parent then
		return
	end

	for _, tag in ipairs({"alive", "downed", "dead"}) do
		if character:HasTag(tag) then
			character:RemoveTag(tag)
		end
	end

	if state == PlayerState.ALIVE then
		character:AddTag("alive")
	elseif state == PlayerState.DOWNED then
		character:AddTag("downed")
	elseif state == PlayerState.DEAD then
		character:AddTag("dead")
	end
end

local function isExeNearby(downedCharacter: Model): boolean
	if not downedCharacter or not downedCharacter.PrimaryPart then
		return false
	end

	local downedPosition = downedCharacter.PrimaryPart.Position

	for _, otherPlayer in ipairs(Players:GetPlayers()) do
		local otherCharacter = otherPlayer.Character
		if otherCharacter and otherCharacter:HasTag("exe") and otherCharacter.PrimaryPart then
			local distance = (downedPosition - otherCharacter.PrimaryPart.Position).Magnitude
			if distance <= DOWNED_SETTINGS.EXE_PROXIMITY_DISTANCE then
				return true
			end
		end
	end

	return false
end

local function checkTeamWipe()
    if gamemodeValue.Value ~= "teamVsTeam" then
        return
    end

    local team1Players = {}
    local team2Players = {}

    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        if character and not character:HasTag("exe") then
            if character:HasTag("team1") then
                table.insert(team1Players, player)
            elseif character:HasTag("team2") then
                table.insert(team2Players, player)
            end
        end
    end

    local function killTeamPlayers(teamPlayers)
        for _, player in ipairs(teamPlayers) do
            local state = getPlayerState(player)
            if state == PlayerState.DOWNED then
                handlePlayerDeath(player)
            end
        end
    end

    local team1AllDownedOrDead = true
    local team2AllDownedOrDead = true
    for _, player in ipairs(team1Players) do
        local state = getPlayerState(player)
        if state == PlayerState.ALIVE then
            team1AllDownedOrDead = false
            break
        end
    end

    for _, player in ipairs(team2Players) do
        local state = getPlayerState(player)
        if state == PlayerState.ALIVE then
            team2AllDownedOrDead = false
            break
        end
    end

    if team1AllDownedOrDead and #team1Players > 0 then
        killTeamPlayers(team1Players)
    end

    if team2AllDownedOrDead and #team2Players > 0 then
        killTeamPlayers(team2Players)
    end
end

local function applyRevivalBonus(player: Player, character: Model)
	if character:HasTag("iframes") then
		return
	end

	local playerGui = player.PlayerGui
	if not playerGui then
		return
	end

	local stats = playerGui:FindFirstChild("stats")
	if not stats then
		return
	end

	local baseSpeed = stats:GetAttribute("walkingSpeed") or 16
	local baseRun = stats:GetAttribute("runningSpeed") or 16

	guiModule.changePlayerStats(player, {
		walkingSpeed = math.clamp(baseSpeed + 10, 0, 30)
	})
	guiModule.changePlayerStats(player, {
		runningSpeed = math.clamp(baseRun + 53, 0, 53)
	})

	guiModule.changePlayerStats(player, {
		walkingSpeed = baseSpeed
	}, DOWNED_SETTINGS.SPEED_BOOST_DURATION)

	guiModule.changePlayerStats(player, {
		runningSpeed = baseRun
	}, DOWNED_SETTINGS.SPEED_BOOST_DURATION)

    character:AddTag("iframes")
    
	task.delay(DOWNED_SETTINGS.IFRAME_DURATION, function()
		if character and character.Parent then
			character:RemoveTag("iframes")
		end
	end)
end

function handlePlayerDeath(player: Player)
	-- [S60/S61 · KC "nota falsa"] La barra de un fantasma (tiempo borrado de
	-- King Crimson) es una ILUSION: el fantasma cae y sangra, pero Amy no muere
	-- de verdad. Guardia repetida por si se salta la de onHealthChanged.
	local kcChar = player.Character
	if kcChar and kcChar:HasTag("KCPhantom") then return end
	if not setPlayerState(player, PlayerState.DEAD) then
		return
	end

	local playerDisplay = displayPlayers:FindFirstChild(player.Name)
	local character = player.Character

	if playerDisplay then
		local healthVal = playerDisplay:FindFirstChild("health")
		local bloodVal = playerDisplay:FindFirstChild("blood")

		if healthVal then
			healthVal.Value = 0
        end
        
		if bloodVal then
			bloodVal.Value = 0
		end

		updatePlayerDisplay(player, false, true)
	end

	if character then
		updateCharacterTags(character, PlayerState.DEAD)
		forceGroundAndFreeze(character, true) -- [FIX] Caer y Anclar
	end

	if not playerCoroutines[player] then
		playerCoroutines[player] = {}
	end
	
	if playerCoroutines[player].respawn then
		pcall(function() task.cancel(playerCoroutines[player].respawn) end)
	end

	playerCoroutines[player].respawn = task.delay(DOWNED_SETTINGS.RESPAWN_DELAY, function()
		if not player or not player.Parent then
			return
		end
		
		if getPlayerState(player) ~= PlayerState.DEAD then
			return
		end
		
		local currentCharacter = player.Character
		if not currentCharacter or not currentCharacter:HasTag("in-game") then
			return
		end

		local infected = playerDisplay and playerDisplay:FindFirstChild("infected")
		if infected and infected.Value == true then
			return
		end
		
		if gamemodeValue.Value == "doubleTrouble" then
			return
        end
        
        guiModule.showSpectate(player)
	end)
end

local function bleedOutCoroutine(player: Player)
	local playerDisplay = displayPlayers:FindFirstChild(player.Name)
	if not playerDisplay then
		return
	end

	local bloodVal = playerDisplay:FindFirstChild("blood")
	if not bloodVal then
		return
	end

	while getPlayerState(player) == PlayerState.DOWNED and player.Character and player.Parent do
		if not bloodVal.Parent then
			break
		end

		if not isExeNearby(player.Character) and bloodVal.Value > 0 then
			bloodVal.Value = math.max(0, bloodVal.Value - DOWNED_SETTINGS.BLEED_OUT_RATE_PER_SECOND)
		end

		if bloodVal.Value <= 0 then
			handlePlayerDeath(player)
			break
		end

		task.wait(1)
	end
end

local function handlePlayerDowned(player: Player)
	-- [S62 · KC "nota falsa"] Guardia tambien aqui (tercer punto de entrada del
	-- derribo): una barra ilusoria JAMAS derriba a la jugadora.
	local kcDownedChar = player.Character
	if kcDownedChar and kcDownedChar:HasTag("KCPhantom") then return end
	if not setPlayerState(player, PlayerState.DOWNED) then
		return
	end

	local playerDisplay = displayPlayers:FindFirstChild(player.Name)
	local character = player.Character

	if playerDisplay then
		local healthVal = playerDisplay:FindFirstChild("health")
		local bloodVal = playerDisplay:FindFirstChild("blood")
		if healthVal then
			healthVal.Value = 0
		end

		if bloodVal then
			bloodVal.Value = DOWNED_SETTINGS.INITIAL_BLOOD
		end

		updatePlayerDisplay(player, true, false)
	end

	if character then
        updateCharacterTags(character, PlayerState.DOWNED)
        
        coroutine.wrap(function()
            if character:HasTag("slashBleedout") or character:HasTag("bleeding") then
                local slashBleedoutValue = playerDisplay:FindFirstChild("slashBleedout")
                if slashBleedoutValue then
                    slashBleedoutValue:Destroy()
                end

                character:RemoveTag("slashing")
                character:RemoveTag("slashBleedout")
                character:RemoveTag("canHit")
            end
        end)()
	end

	if not playerCoroutines[player] then
		playerCoroutines[player] = {}
	end

    playerCoroutines[player].bleedOut = task.spawn(bleedOutCoroutine, player)
    
    checkTeamWipe()
end

local function handlePlayerRevived(player: Player)
	if not setPlayerState(player, PlayerState.ALIVE) then
		return
	end

	local playerDisplay = displayPlayers:FindFirstChild(player.Name)
	local character = player.Character

	if playerDisplay then
		updatePlayerDisplay(player, false, false)
	end

	if character then
		updateCharacterTags(character, PlayerState.ALIVE)
		forceGroundAndFreeze(character, false) -- [FIX] Desanclar al revivir
		applyRevivalBonus(player, character)
	end

	if playerCoroutines[player] and playerCoroutines[player].bleedOut then
		task.cancel(playerCoroutines[player].bleedOut)
		playerCoroutines[player].bleedOut = nil
	end
end


local function triggerResurrection(player: Player, character: Model, playerDisplay: Instance)
	-- Consumir Determinación
	character:SetAttribute("DeterminationMeter", 0)
	
	-- 1. ROMPER AGARRE DE KOLOSSOS SI EXISTE
	if playerDisplay:FindFirstChild("grabbed") or character:HasTag("grabbed") then
		for _, grabber in ipairs(Players:GetPlayers()) do
			local grabberDisplay = displayPlayers:FindFirstChild(grabber.Name)
			local grabberChar = grabber.Character
			if grabberDisplay and grabberDisplay:FindFirstChild("grabbing") and grabberChar then
				local torso = grabberChar:FindFirstChild("torso")
				if torso then
					local grabMotor = torso:FindFirstChild("grabPart") or torso:FindFirstChild("eggmanGrabPart")
					if grabMotor then
						local motor = grabMotor:FindFirstChild(player.Name)
						if motor then
							grabberChar:RemoveTag("grabbing")
							character:RemoveTag("grabbed")
							if grabberDisplay:FindFirstChild("grabbing") then grabberDisplay.grabbing:Destroy() end
							if playerDisplay:FindFirstChild("grabbed") then playerDisplay.grabbed:Destroy() end
							motor:Destroy()
							local targetHum = character:FindFirstChild("Humanoid")
							if targetHum then targetHum.PlatformStand = false end
							for _, part in ipairs(character:GetChildren()) do
								if part:IsA("BasePart") then part.Massless = false end
							end
						end
					end
				end
			end
		end
	end

	-- 2. LIMPIAR ESTADOS NEGATIVOS Y SANGRADO (FIX)
	for _, tag in ipairs({"downed", "dead", "injured", "slashBleedout", "bleeding", "stunned", "knocked"}) do
		if character:HasTag(tag) then character:RemoveTag(tag) end
	end
	if playerDisplay:FindFirstChild("slashBleedout") then playerDisplay.slashBleedout:Destroy() end
	if not character:HasTag("alive") then character:AddTag("alive") end
	
	-- 3. INMUNIDAD
	character:AddTag("invincibility")
	character:AddTag("iframes")
	
	setPlayerState(player, PlayerState.ALIVE)
	updatePlayerDisplay(player, false, false)
	forceGroundAndFreeze(character, false)
	
	-- Efecto de sonido de resurgir
	local sfx = Instance.new("Sound")
	sfx.SoundId = "rbxassetid://134012322"
	sfx.Volume = 2
	sfx.Parent = character.PrimaryPart
	sfx:Play()
	game:GetService("Debris"):AddItem(sfx, 3)

	-- 4. CURACIÓN PROGRESIVA SEGURA (OPTIMIZADA)
	task.spawn(function()
		local healthVal = playerDisplay:FindFirstChild("health") :: NumberValue
		local bloodVal = playerDisplay:FindFirstChild("blood") :: NumberValue
		local maxHealth = healthVal and healthVal:GetAttribute("maxHealth") or 100
		
		if bloodVal then bloodVal.Value = 0 end
		if healthVal and healthVal.Value <= 0 then healthVal.Value = 1 end
		
		-- Calculamos un llenado dinámico para que no importa cuanta vida sea, se llene en ~1.5s
		local healStep = math.max(1, math.floor(maxHealth / 30))
		
		while character and character.Parent and healthVal and healthVal.Value < maxHealth do
			healthVal.Value = math.min(maxHealth, healthVal.Value + healStep)
			task.wait(0.04) 
		end
		
		if healthVal then healthVal.Value = maxHealth end -- Forzar tope exacto
		
		-- Inmunidad se mantiene 3 segundos más después de llenarse la vida
		task.wait(3)
		if character and character.Parent then
			character:RemoveTag("invincibility")
			character:RemoveTag("iframes")
		end
	end)
end



local function onHealthChanged(player: Player, newHealth: number)
	local currentState = getPlayerState(player)
	local character = player.Character
	if not character or not character.Parent then return end
	-- [S60 · KC "nota falsa"] La barra de un fantasma (tiempo borrado de King
	-- Crimson) es una ILUSION: StandPowers la repinta y la restaura al
	-- terminar. Aqui no puede derribar ni matar a nadie de verdad.
	if character:HasTag("KCPhantom") then return end
	local playerDisplay = displayPlayers:FindFirstChild(player.Name)
	if not playerDisplay or not playerDisplay.Parent then return end

	if newHealth <= 0 then
		-- (¡SE BORRÓ EL BLOQUE DE "triggerResurrection" AQUÍ!)
		if currentState == PlayerState.ALIVE then
			if character:HasTag("exe") then
				handlePlayerDeath(player)
			elseif revives.isEligibleForRevive(player) then
				handlePlayerDowned(player)
			else
				handlePlayerDeath(player)
			end
		elseif currentState == PlayerState.DOWNED then
			local bloodVal = playerDisplay:FindFirstChild("blood")
			if bloodVal and bloodVal.Value <= 0 then
				handlePlayerDeath(player)
			end
		end
	else
		if currentState == PlayerState.DOWNED or currentState == PlayerState.DEAD then
			handlePlayerRevived(player)
		end
	end
end

local function setupHealthListener(player: Player, character: Model)
	local playerDisplay = displayPlayers:FindFirstChild(player.Name)
	if not playerDisplay then
		return
	end

	local healthVal = playerDisplay:FindFirstChild("health")
	if not healthVal then
		return
	end

	if not playerConnections[player] then
		playerConnections[player] = {}
	end

	if playerConnections[player].health then
		playerConnections[player].health:Disconnect()
	end

	playerConnections[player].health = healthVal.Changed:Connect(function(newHealth)
		onHealthChanged(player, newHealth)
	end)

	if not getPlayerState(player) then
		if healthVal.Value <= 0 then
			if revives.isEligibleForRevive(player) then
				setPlayerState(player, PlayerState.DOWNED)
				updatePlayerDisplay(player, true, false)
				updateCharacterTags(character, PlayerState.DOWNED)
			else
				setPlayerState(player, PlayerState.DEAD)
				updatePlayerDisplay(player, false, true)
				updateCharacterTags(character, PlayerState.DEAD)
				forceGroundAndFreeze(character, true) -- [FIX] Check inicial
			end
		else
			setPlayerState(player, PlayerState.ALIVE)
			updatePlayerDisplay(player, false, false)
			updateCharacterTags(character, PlayerState.ALIVE)
			forceGroundAndFreeze(character, false) -- [FIX] Check inicial
		end
	end
end

local function onCharacterAdded(character: Model)
	local player = Players:GetPlayerFromCharacter(character)
	if not player then
		return
	end
	
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid then
		humanoid.Died:Connect(function()
			if getPlayerState(player) ~= PlayerState.DEAD then
				handlePlayerDeath(player)
			end
		end)
	end

	setPlayerState(player, PlayerState.ALIVE)

	local playerDisplay = displayPlayers:FindFirstChild(player.Name)
	if playerDisplay then
		setupHealthListener(player, character)
	else
		local connection
		connection = displayPlayers.ChildAdded:Connect(function(child)
			if child.Name == player.Name and child:IsA("Folder") then
				connection:Disconnect()
				setupHealthListener(player, character)
			end
		end)

		if not playerConnections[player] then
			playerConnections[player] = {}
		end

		playerConnections[player].displayWait = connection
	end
end

-- External
Players.PlayerAdded:Connect(function(player: Player)
	setPlayerState(player, PlayerState.ALIVE)

	local playerDisplay = displayPlayers:FindFirstChild(player.Name)
	if playerDisplay then
		updatePlayerDisplay(player, false, false)
	end

	if player.Character then
		onCharacterAdded(player.Character)
	end

	if not playerConnections[player] then
		playerConnections[player] = {}
	end

	playerConnections[player].characterAdded = player.CharacterAdded:Connect(onCharacterAdded)
end)

Players.PlayerRemoving:Connect(function(player: Player)
	cleanupPlayer(player)
end)

roundStarted.Event:Connect(function()
	for _, player in ipairs(Players:GetPlayers()) do
		revives.resetEligibilityForPlayer(player)
	end
end)