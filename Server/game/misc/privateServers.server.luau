--!strict 

local Players = game:GetService("Players")

local AMY_PRIME_USER = "AmyRose_Dm0" -- Usuario específico de Amy Prime

local function getServerType()
	if game.PrivateServerId ~= "" then
		if game.PrivateServerOwnerId ~= 0 then
			return "VIPServer"
		end

		return "ReservedServer"
	end

	if game:GetService("RunService"):IsStudio() then
		return "VIPServer"
	end

	return "StandardServer"
end

local bypassIds = {
	6005650019,
	482622187,
	442696567,
	3922287740,
	5539260626,
	5761840506; 
	5044068287;
}

local function canBypass(player: Player): boolean
	-- 1. Acceso por Servidor Privado (Dueño)
	if getServerType() == "VIPServer" then
		if player.UserId == game.PrivateServerOwnerId  then
			return true
		end
	end

	-- 2. Acceso por Studio
	if game:GetService("RunService"):IsStudio() then
		return true
	end

	-- 3. Acceso por Lista de IDs (Devs/Admins)
	if table.find(bypassIds, player.UserId) then
		return true
	end

	-- 4. Acceso Especial: Amy Prime (AmyRose_Dm0)
	if player.Name == AMY_PRIME_USER then
		return true
	end

	return false
end
 
Players.PlayerAdded:Connect(function(plr: Player)  
	if not canBypass(plr) then
		return
	end
	
	local assetsFolder = game.ServerStorage.assets
	local globalFolder = game.ServerScriptService.global
	local signals = globalFolder.signals
	local settingsDisplay = game.ReplicatedStorage:WaitForChild("settingsDisplay")
	local vipServerOwner = settingsDisplay:WaitForChild("vipServerOwner")
	local gamemodeThing = settingsDisplay:WaitForChild("gamemode") 
	local playergui = plr.PlayerGui
	local mainGui = playergui:WaitForChild("gui"):WaitForChild("hud")
	local buttonsFrame = mainGui:WaitForChild("buttons") 

	local exeList = require(game.ServerScriptService.game:FindFirstChild("exeList"));

	if vipServerOwner then
		vipServerOwner.Value = plr.UserId
	end
	
	local function initServerHud()
		local privateServerHud = script.privateServerHud:Clone()
		privateServerHud.Parent = playergui
		local button = privateServerHud.hud.buttons.privateServerButton
		local isButtonActivated = false

		local function enforceVisible()
			if button and button.Parent then
				if button.Visible == false then
					button.Visible = true
				end
			end
		end

		local visibleConnection = button:GetPropertyChangedSignal("Visible"):Connect(enforceVisible)

		button.MouseButton1Click:Connect(function()  
			privateServerHud.hud.vipServer.Visible = not privateServerHud.hud.vipServer.Visible 
		end)  

		local frame = privateServerHud.hud.vipServer:FindFirstChild("frame")
		local background = frame and frame:FindFirstChild("background")
		local scroller = background and background:FindFirstChild("scroller")
		local uiGamemodes = scroller and scroller:FindFirstChild("gamemodes")
		if uiGamemodes then
			task.spawn(function()
				local settingsControl = uiGamemodes:FindFirstChild("controls")
				local doubleTrobleThing = settingsControl and settingsControl:FindFirstChild("doubleTrouble")
				local teamVsTeamThing = settingsControl and settingsControl:FindFirstChild("teamVsTeam")
				local normalModeThing = settingsControl and settingsControl:FindFirstChild("normalMode")
				local finalEscapeThing = settingsControl and settingsControl:FindFirstChild("finalEscape")

				if doubleTrobleThing then
					doubleTrobleThing:WaitForChild("button").MouseButton1Click:Connect(function()
						gamemodeThing.Value = "doubleTrouble"
						game.SoundService.soundEffects.regularSoundEffects.buttonClick:Play()
					end)
				end

				if teamVsTeamThing then
					teamVsTeamThing:WaitForChild("button").MouseButton1Click:Connect(function()
                        gamemodeThing.Value = "teamVsTeam"
						game.SoundService.soundEffects.regularSoundEffects.buttonClick:Play()
					end)
				end

				if normalModeThing then
					normalModeThing:WaitForChild("button").MouseButton1Click:Connect(function()
						gamemodeThing.Value = ""
						game.SoundService.soundEffects.regularSoundEffects.buttonClick:Play()
					end)
				end

				if finalEscapeThing then
					finalEscapeThing:WaitForChild("button").MouseButton1Click:Connect(function()
						gamemodeThing.Value = "finalEscape"
						game.SoundService.soundEffects.regularSoundEffects.buttonClick:Play()
					end)
				end

				local function updateGamemodeButtons()
					local currentMode = gamemodeThing.Value

					if doubleTrobleThing then
						doubleTrobleThing:WaitForChild("button").Text = (currentMode == "doubleTrouble") and "SELECTED" or "SELECT"
					end

					if teamVsTeamThing then
						teamVsTeamThing:WaitForChild("button").Text = (currentMode == "teamVsTeam") and "SELECTED" or "SELECT"
					end

					if normalModeThing then
						normalModeThing:WaitForChild("button").Text = (currentMode == "") and "SELECTED" or "SELECT"
					end

					if finalEscapeThing then
						finalEscapeThing:WaitForChild("button").Text = (currentMode == "finalEscape") and "SELECTED" or "SELECT"
					end
				end

				-- Set initial button states
				updateGamemodeButtons()

				gamemodeThing.Changed:Connect(updateGamemodeButtons)
			end)
		end

		local uiSettings = scroller and scroller:FindFirstChild("settings")
		if uiSettings then
			task.spawn(function()
				local settingsControl = uiSettings:FindFirstChild("controls")
				local lockIntermission = settingsControl and settingsControl:FindFirstChild("lockIntermission")
				if lockIntermission then
					lockIntermission:WaitForChild("button").MouseButton1Click:Connect(function()
						local currentValue = settingsDisplay.lockIntermission.Value
						settingsDisplay.lockIntermission.Changed:Connect(function()
							if settingsDisplay.lockIntermission.Value then
								lockIntermission.button.Text = "LOCK"
							else
								lockIntermission.button.Text = "LOCKED"
							end
						end)
						game.SoundService.soundEffects.regularSoundEffects.buttonClick:Play()
						settingsDisplay.lockIntermission.Value = not currentValue
					end)
				end

				local shuffleExeList = settingsControl and settingsControl:FindFirstChild("shuffleExeList")
				if shuffleExeList then
					shuffleExeList:WaitForChild("button").MouseButton1Click:Connect(function()
						game.SoundService.soundEffects.regularSoundEffects.buttonClick:Play()
						exeList.Shuffle();
					end)
				end

				local skipMapControl = settingsControl and settingsControl:FindFirstChild("skipMap")
				if skipMapControl then
					skipMapControl:WaitForChild("button").MouseButton1Click:Connect(function()
						game.SoundService.soundEffects.regularSoundEffects.buttonClick:Play()
						signals.shuffleExeList.Parent:FindFirstChild("skipMap"):Fire()
					end)
				end
			end)
		end

		local uiPlayers = scroller and scroller:FindFirstChild("players")
		if uiPlayers then
			task.spawn(function()
				local playerControls = uiPlayers:FindFirstChild("controls")
				local playerTemplate = playerControls and playerControls:FindFirstChild("template")
				local clonedTemplate = playerTemplate and playerTemplate:Clone()

				local function addButtonPlayer(player)
					local newTemplate = clonedTemplate:Clone()
					newTemplate.Name = tostring(player.UserId)
					newTemplate.Active = true
					newTemplate.Visible = true
					newTemplate.title.Text = player.Name
					newTemplate.button.MouseButton1Click:Connect(function()
						game.SoundService.soundEffects.regularSoundEffects.buttonClick:Play()
						player:Kick("Kicked by Owner.")
					end)
					newTemplate.Parent = playerControls
				end
				
				game.Players.PlayerAdded:Connect(function(player)
					if not playerControls:FindFirstChild(tostring(player.UserId)) then
						addButtonPlayer(player)
					end
				end)

				game.Players.PlayerRemoving:Connect(function(player)
					local foundPlayer = playerControls:FindFirstChild(tostring(player.UserId))
					if foundPlayer then
						foundPlayer:Destroy()
					end
				end)

				for _, player in pairs(game.Players:GetPlayers()) do
					if not playerControls:FindFirstChild(tostring(player.UserId)) then
						addButtonPlayer(player)
					end
				end
			end) 
		end

		game.SoundService.soundEffects.regularSoundEffects.buttonClick:Play()
	end
	
	initServerHud()
	plr.CharacterAdded:Connect(function()
		if not playergui:FindFirstChild("privateServerHud") then
			initServerHud()
		end
	end)
end)