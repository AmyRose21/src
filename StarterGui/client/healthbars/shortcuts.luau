--[[
    HEALTHBAR SHORTCUTS  (client side)

    Helper functions shared by healthbars/init.luau and healthbars/healthbarShortcuts.luau:
    the data table behind every healthbar (ability names and chase indicator position per
    character, special player names and their gradients), healthbar ownership / cloning,
    donor and special-name styling, ability cooldown icons, the healthbar shake and the
    background stains. setShortcuts only defines the other functions (the framework objects
    are their upvalues); everything else is called later while the healthbars are built.

    setShortcuts(...) arguments (from the call in healthbars/init.luau):
      character               Model              the local player's character
      gamemode                Instance           settingsDisplay.gamemode (its Value is compared with "teamVsTeam")
      playersService          Players            (player index while styling the username)
      displayStats            Instance           ReplicatedStorage.displayStats (per player folders)
      runService              RunService         (RenderStepped shake loop)
      tweenService            TweenService
      collectionService       CollectionService  ("exe" / "morphed" tags)
      userInputService        UserInputService   (TouchEnabled moves the local healthbar)
      healthbarsHud           Frame              hud.healthbars (player / list / template)
      dataStorage             module             client dataStorage (requestAsset, findCurrentCharacter)
      abilityCooldownsRemote  RemoteEvent        remotes.abilityCooldowns (OnClientEvent: color, abilityName)

    Other exported functions (callers: healthbars/healthbarShortcuts.luau):
      setDataTable()                       no arguments; returns { characterInfo, specialNames }
      disconnectStuff(connections)         table of connections (nil entries allowed)
      checkHealthbarOwnership(displayPlayer, localCharacter, _, settings, name, myTeam, theirTeam)
        displayPlayer    Instance  displayPlayers.<player>
        localCharacter   Model     the local player's character
        _                Model     the workspace model of the display player (not used)
        settings         Instance  displayStats.<player>.settings (its "showUsername" value object)
        name             string?   name shown on the healthbar (nil while building other players' bars)
        myTeam, theirTeam  string?  "team1" / "team2" / nil
      modifyBackgroundStains(background, color, transparency)
      setHealthbarExtras(username, _, icon, topDonors, gradients, player, characterName, healthbarFrame,
                         displayPlayer, dataTable, myTeam, theirTeam)
        username         TextLabel  healthbar.username
        _                Frame      healthbar.background (not used)
        icon             ImageLabel healthbar.icon
        topDonors        Instance   ReplicatedStorage.topDonors
        gradients        Instance   the init script's "gradients" child (donor / rank / enemy gradients)
        player           Player     the Players entry of the healthbar's player (a { Name, UserId } table in Studio)
        characterName    string     current character name (dataStorage.requestAsset key)
        healthbarFrame   Frame      the player's frame under hud.list (or hud.player); sized in team vs team
        displayPlayer    Instance   displayPlayers.<player>
        dataTable        table      setDataTable() result
      shakeHealthbar(healthbarFrame, duration, maxOffsetX, maxOffsetY)
        duration         number | "infinite"   frames to shake (one per RenderStepped) or until cancelled
        maxOffsetX/Y     number                 jitter amplitude in scale percent
      setAbilityIndicators(characterModel, character, characterName, abilities, cooldowns, dataTable,
                           myTeam, theirTeam)
        characterModel   Model     the workspace model of the display player
        character        Model     the local player's character
        characterName    string?   current character name (nil while the tags are missing)
        abilities        Instance  healthbar.abilities (children named <characterName><abilityName>)
        cooldowns        Instance  displayPlayers.<player>.cooldowns (<indicator>Cooldown value objects)
        dataTable        table     setDataTable() result
]]
local shortcuts = {}
local cooldownListener = nil
function shortcuts.setShortcuts(character, gamemode, playersService, displayStats, runService, tweenService, collectionService, userInputService, healthbarsHud, dataStorage, abilityCooldownsRemote)

	-- ability 1, ability 2, ability 3 (nil when none), chase indicator position
	function shortcuts.setDataTable()
		return {
			characterInfo = {
				tails = {
					"tailsGlide", "tailsArmCannon",
					nil, UDim2.new(-0.03, 0, 0, 0)
				},
				knuckles = {
					"knucklesPunch", "knucklesBlock",
					nil, UDim2.new(-0.03, 0, -0.1, 0)
				},
				eggman = {
					"eggmanTurret", "eggmanZapper",
					nil, UDim2.new(0, 0, -0.1, 0)
				},
				amy = {
					"amyHammerAttack", "amyHammerSpin",
					"amyRoll", UDim2.new(-0.03, 0, 0, 0)
				},
				cream = {
					"creamSpeedBoost", "creamOverheal",
					nil, UDim2.new(-0.03, 0, 0, 0)
				},
				sally = {
					"sallyShield", "sallyShieldShare",
					nil, UDim2.new(-0.04, 0, -0.05, 0)
				},
				shadow = {
					"shadowBoost", "shadowHomingAttack",
					nil, UDim2.new(-0.03, 0, 0.05, 0)
				},
				rouge = {
					"rougeSlide", "rougeFlashbang",
					nil, UDim2.new(-0.04, 0, 0, 0)
				},
				metalsonic = {
					"metalsonicGrapple", "metalsonicPush",
					nil, UDim2.new(-0.04, 0, 0.05, 0)
				},
				sonic = {
					"sonicDropDash", "sonicPeelOut",
					nil, UDim2.new(-0.03, 0, 0, 0)
				},
				silver = {
					"silverSpeedRadius", "silverOrb",
					nil, UDim2.new(-0.03, 0, -0.1, 0)
				},
				blaze = {
					"blazeHeatWave", "blazeFireTornado",
					nil, UDim2.new(-0.03, 0, -0.1, 0)
				},
				vanilla = {
					"vanillaGrab", nil,
					nil, UDim2.new(-0.03, 0, -0.1, 0)
				},
				fiona = {
					nil, nil,
					nil, UDim2.new(-0.03, 0, -0.1, 0)
				},

				-- [DANTE PARTE 2 · S54] Iconos de cooldown de sus 2 habilidades en la
				-- barra de vida (posicion del indicador de persecucion por defecto).
				dante = {
					"danteQuickSwing", "danteWingbeat",
					nil, UDim2.new(-0.03, 0, 0, 0)
				},
				-- [THE KIT · S74] iconos de cooldown de sus 2 habilidades en la barra de vida
				thekit = {
					"thekitPistol", "thekitChargeUp",
					nil, UDim2.new(-0.03, 0, 0, 0)
				}
			},

			-- { real user name, displayed name, gradient name in script.gradients }
			specialNames = {
				-- Outlaik
				{ "AmyRose_Dm0", "AmyRose Original", "amy" },

				-- GameRipper665
				{ "SonicTheHedgehog_Dm0",  "Sonic Original",  "sonic" },
				{ "...",  "Shady TH",  "shady" },
				{ "Galletita_rrellena",  "Sally acorn",  "sally acorn" },

				-- MajinBacon
				{ "wxaa_flire",  "Rouge The Bat",  "tester" },
				{ "BuildIntoMelstroy",  "MajinBacon",  "developer" },
				{ "...",  "MajinBacon",  "developer" },

				-- King Troy
				{ "...",  "Troy",  "developer" },
				{ "...",  "Troy",  "developer" },

				-- Lootboi
				{ "...",  "Lootboi",  "developer" },

				-- Hitfusion
				{ "....",  "Hitfusion",  "developer" },

				-- LocalOnex
				{ "...",  "Onex (Developer)",  "developer" },
				{ "...",  "OneX (Developer)",  "developer" },

				-- Nextix
				{ "NextixDev",  "2Tix (Meow meow)",  "developer" },

				-- other devs
				{ "...",  "Leopardi",  "developer" },
				{ "...",  "Devilish",  "developer" },
				{ "...",  "SoulKeeper",  "developer" },
				{ "...",  "Mothvomit",  "developer" },
				{ "...", "AYTHA-", "developer" },
				{ "...", "Tetoris-", "developer" },
				{ "...", "YacineTD-", "developer" },

				-- special
				{ "...", "Romeo", "special" },

				-- moderators
				{ "...", "Ashin", "moderator" },
				{ "...", "Sigma", "moderator" },
				{ "...", "suvi", "moderator" },
				{ "...", "Harv", "moderator" },
				{ "...", "AcousticOne", "moderator" },
				{ "...", "Expressly", "moderator" },
				{ "...", "Mal", "gamemod" },
				{ "...", "Dansheno", "moderator" },
				{ "...", "Soulkeeper", "moderator" },
				{ "...", "Timmy", "moderator" },
				{ "...", "Stardust", "moderator" },
				{ "...", "Koda", "moderator" },
				{ "...", "Mal", "moderator" },

				-- testers
				{ "...", "Devilish", "tester" },
				{ "...", "Yacine", "tester" },
				{ "...", "Soulpam", "tester" },
				{ "...", "Nextix", "tester" },
				{ "...", "Sobbe", "tester" },

				-- contributors
				{ "...", "Panther", "contributor"},
				{ "...", "Kadatonic", "contributor"},
				{ "...", "Doge", "contributor"},
				{ "...", "Stardust", "contributor"},
				{ "...", "SimitarchVO", "contributor"},
				{ "...", "ExpresslyVOs", "contributor"},
				{ "...", "Rujo", "contributor"},
				{ "...",  "AstraNova",  "contributor" },
				{ "...", "SBMB-", "contributor" },
				{ "...", "AUDI-666-", "contributor" },
				{ "...", "TCODCynda-", "contributor" },
				{ "...", "dayy-", "contributor" },
				{ "...", "Lazy-", "contributor" },
				{ "...", "Lock_Trap_[LT]", "contributor" },
				{ "...", "SimitarchVOs", "contributor" },
				{ "...", "VioShift", "tester" },
				{ "...", "Lay.", "tester" },

				-- studio
				{ "Player1", "P1", "developer" },
				{ "Player2", "P2", "developer" },
				{ "Player3", "P3", "developer" },
				{ "Player4", "P4", "developer" },
				{ "Player5", "P5", "developer" },
				{ "Player6", "P6", "developer" },
				{ "Player7", "P7", "developer" },
				{ "Player8", "P8", "developer" },
				{ "Player9", "P9", "developer" },
				{ "Player10", "P10", "developer" },

				-- VIPs
				{ "...", "Zeitholighto", "vip" },
				{ "...", "Armandog", "vip" },
				{ "...", "Alchemist", "vip" },
				{ "...", "Obsidian", "vip" },
				{ "...", "Dum", "vip" },
				{ "...", "Freezy", "vip" },
				{ "...", "MoonAlternative", "vip" },
				{ "...", "Jainix", "vip" },
				{ "...", "Verseto", "vip" },
				{ "...", "Daiky", "vip" },
				{ "...", "MovieRat", "vip" },
				{ "...", "BLOCKY LU", "vip" },
				{ "...", "Blissy", "vip" },
				{ "...", "Blaze_Tron", "vip" },
				{ "...", "Duncachi", "vip" },
				{ "...", "Samy_knucksTDR", "vip" },
				{ "...", "Finchh", "vip" },
				{ "...", "PlakiQuendo", "vip" },
				{ "...", "Somosfutboleros", "vip" },
				{ "...", "Team_Mint", "vip" },
				{ "...", "Yoonmie", "vip" },
				{ "...", "YT_YourAverageNerd", "vip" },
				{ "...", "L8hu", "vip" },
				{ "...", "Andrew", "vip" },
				{ "...", "Zeith", "vip" }
			}
		}
	end

	function shortcuts.disconnectStuff(connections)
		for _, connection in pairs(connections) do
			if connection ~= nil then
				connection:Disconnect()
				connection = nil
			end
		end
	end

	-- with a name: styles the local player's healthbar (hud.player); without one: clones the
	-- template under hud.list for another player (LayoutOrder 99 when both teams match)
	function shortcuts.checkHealthbarOwnership(displayPlayer, localCharacter, _, settings, name, myTeam, theirTeam)
		local playerFrame = healthbarsHud.player
		if name ~= nil then
			local username = playerFrame:WaitForChild("healthbar"):WaitForChild("username")
			local showUsername = settings:WaitForChild("showUsername")
			if userInputService.TouchEnabled then
				playerFrame.Position = UDim2.new(0.35, 0, 0.8, 0)
			end
			if showUsername.Value == true or name ~= localCharacter.Name then
				username.Visible = true
				return playerFrame
			elseif showUsername.Value == false and name == localCharacter.Name then
				username.Visible = false
				return playerFrame
			end
		elseif healthbarsHud.list:FindFirstChild(displayPlayer.Name) == nil then
			playerFrame = healthbarsHud.template:Clone()
			playerFrame.Name = displayPlayer.Name
			playerFrame.Parent = healthbarsHud.list
			if myTeam == theirTeam then
				playerFrame.LayoutOrder = 99
				return playerFrame
			else
				playerFrame.LayoutOrder = 0
			end
		end

		return playerFrame
	end

	function shortcuts.modifyBackgroundStains(background, color, transparency)
		for _, stain in pairs(background:GetChildren()) do
			if stain.ClassName == "Frame" and stain.Visible == true then
				for _, stainImage in pairs(stain:GetChildren()) do
					stainImage.ImageColor3 = color
					stainImage.ImageTransparency = transparency
				end
			end
		end
	end

	function shortcuts.setHealthbarExtras(username, _, icon, topDonors, gradients, player, characterName, healthbarFrame, displayPlayer, dataTable, myTeam, theirTeam)
		username.Text = displayPlayer.Name
		-- top donor: the donor gradient replaces every gradient under the username
		for _, topDonor in pairs(topDonors:GetChildren()) do
			if topDonor.Name == player.Name then
				local donorGradient = gradients:FindFirstChild("donor")
				if donorGradient ~= nil then
					for _, gradient in pairs(username:GetChildren()) do
						if gradient.ClassName == "UIGradient" then
							gradient.Enabled = false
						end
					end

					donorGradient:Clone().Parent = username
				end
			end
		end

		-- special names: displayed name + rank gradient (an admin "fakeUsername" overrides it)
		for _, specialName in pairs(dataTable.specialNames) do
			if username.Text == specialName[1] then
				local useDefaultName = true
				local pStatsFolder = displayStats:WaitForChild(player.Name, 5)
				local adminSettings = pStatsFolder and pStatsFolder:FindFirstChild("adminSettings")

				if adminSettings ~= nil then
					local fakeUsername = adminSettings:WaitForChild("fakeUsername", 3) -- [FIX] Timeout para no bloquear el hilo
					local fakeUsernameConnection = nil
					if fakeUsername and fakeUsername.Value ~= "" then
						useDefaultName = false
						username.Text = fakeUsername.Value
					end

					-- (indexing fakeUsernameAlias errors when the WaitForChild above timed out; kept as is)
					local fakeUsernameAlias = fakeUsername
					fakeUsernameConnection = fakeUsername:GetPropertyChangedSignal("Value"):Connect(function()
						if fakeUsernameAlias.Value ~= "" then
							username.Text = fakeUsernameAlias.Value
							local rankGradient = gradients:FindFirstChild(specialName[3])
							if rankGradient ~= nil then
								for _, gradient in pairs(username:GetChildren()) do
									if gradient.ClassName == "UIGradient" then
										gradient.Enabled = false
										if gradient.Name == "regular" then
											gradient.Enabled = true
										end
									end
								end
								rankGradient:Clone().Parent = username
								return
							end
						else
							username.Text = specialName[2]
							local rankGradient = gradients:FindFirstChild(specialName[3])
							if rankGradient ~= nil then
								for _, gradient in pairs(username:GetChildren()) do
									if gradient.ClassName == "UIGradient" then
										gradient.Enabled = false
									end
								end
								rankGradient:Clone().Parent = username
							end
						end
					end)
				end

				if useDefaultName == true then
					username.Text = specialName[2]

					local rankGradient = gradients:FindFirstChild(specialName[3])
					if rankGradient ~= nil then
						for _, gradient in pairs(username:GetChildren()) do
							if gradient.ClassName == "UIGradient" then
								gradient.Enabled = false
							end
						end
						rankGradient:Clone().Parent = username
					end
				end
			end
		end

		-- team vs team: enemy gradient and a flatter healthbar for the other team
		if gamemode.Value ~= "" and gamemode.Value == "teamVsTeam" then
			local displayCharacter = workspace:WaitForChild(displayPlayer.Name)
			if myTeam ~= theirTeam then
				local enemyGradient = gradients.enemy:Clone()
				for _, gradient in pairs(username:GetChildren()) do
					if gradient.ClassName == "UIGradient" then
						gradient:Destroy()
					end
				end
				enemyGradient.Parent = username
				healthbarFrame.Size = UDim2.new(0.2, 0, 0.05, 0)
			elseif displayCharacter ~= character then
				healthbarFrame.Size = UDim2.new(0.22, 0, 0.1, 0)
			end
		end

		-- (the player index is computed but never read)
		local playerIndex = nil
		for index, otherPlayer in pairs(playersService:GetPlayers()) do
			if otherPlayer == player then
				playerIndex = index
			end
		end

		icon.Image = "rbxassetid://" .. tostring(dataStorage.requestAsset("characterIcons", characterName, 1));  -- this
		local resultSize = dataStorage.requestAsset("characterIconStats", characterName, 1)
		if typeof(resultSize) == "UDim2" then
			icon.Size = resultSize
		end

		local resultPosition = dataStorage.requestAsset("characterIconStats", characterName, 2)
		if typeof(resultPosition) == "UDim2" then
			icon.Position = resultPosition
		end
	end

	-- shakes the healthbar around its position at call time; a numeric duration counts
	-- frames, "infinite" shakes until the "cancelShake" attribute is set
	function shortcuts.shakeHealthbar(healthbarFrame, duration, maxOffsetX, maxOffsetY)
		if healthbarFrame:GetAttribute("shaking") ~= true then
			local initialRenderConnection = nil
			local initialCancelConnection = nil
			local initialBusy = false
			local initialElapsedFrames = 0
			local originPosition = UDim2.new(0, 0, 0, 0)
			healthbarFrame:SetAttribute("shaking", true)
			-- the decompiled file keeps the shake state in its own closure scope (kept 1:1)
			do
				local renderConnection, cancelConnection, busy, elapsedFrames =
					initialRenderConnection, initialCancelConnection, initialBusy, initialElapsedFrames
				renderConnection = runService.RenderStepped:Connect(function()
					if busy == false then
						busy = true
						if duration == "infinite" or elapsedFrames < duration then
							local offsetX = math.random(0, maxOffsetX) / 100
							local offsetY = math.random(0, maxOffsetY) / 100
							healthbarFrame.Position = originPosition + UDim2.new(offsetX, 0, offsetY, 0)
							if duration ~= "infinite" then
								elapsedFrames = elapsedFrames + 1
							end
						elseif duration <= elapsedFrames then
							healthbarFrame:SetAttribute("cancelShake", true)
						end
						task.wait(0.01)
						busy = false
					end
				end)
				cancelConnection = healthbarFrame:GetAttributeChangedSignal("cancelShake"):Connect(function()
					if healthbarFrame:GetAttribute("cancelShake") == true then
						cancelConnection:Disconnect()
						cancelConnection = nil
						if renderConnection ~= nil then
							renderConnection:Disconnect()
							renderConnection = nil
						end
						healthbarFrame:SetAttribute("cancelShake", false)
						healthbarFrame:SetAttribute("shaking", false)
						healthbarFrame.Position = originPosition
					end
				end)
			end
		end
	end

	-- ability icons and cooldown colouring of one healthbar (skipped for EXEs and team mates)
	function shortcuts.setAbilityIndicators(characterModel, character, characterName, abilities, cooldowns, dataTable, myTeam, theirTeam)
		if not collectionService:HasTag(characterModel, "exe")
			and not collectionService:HasTag(character, "exe")
			and characterModel ~= character
			and (gamemode.Value ~= "teamVsTeam" or myTeam == theirTeam) then
			local mainIcon = nil
			local secondaryIcon = nil

			for _, child in pairs(abilities:GetChildren()) do
				if child.ClassName == "ImageLabel" then
					if child:GetAttribute("mainAbility") ~= nil then
						mainIcon = child
					elseif child:GetAttribute("secondaryAbility") ~= nil then
						secondaryIcon = child
					end
				end
			end

			abilities.Visible = true

			-- [FIX CRÍTICO] Verificación de tipos y existencia para evitar crash con Shady/Tags retrasados
			if not characterName or type(dataTable.characterInfo[characterName]) ~= "table" then
				if mainIcon then mainIcon.Image = "" end
				if secondaryIcon then secondaryIcon.Image = "" end

				-- Esperar a que el personaje reciba sus tags si aún no los tiene
				local retryConn
				retryConn = collectionService:GetInstanceAddedSignal("morphed"):Connect(function(char)
					if char == characterModel then
						retryConn:Disconnect()
						local newCharName = dataStorage.findCurrentCharacter(characterModel, collectionService)
						if newCharName and type(dataTable.characterInfo[newCharName]) == "table" then
							local mIcon = dataStorage.requestAsset("abilityIcons", dataTable.characterInfo[newCharName][1])
							if mainIcon and (type(mIcon) == "number" or type(mIcon) == "string") then
								mainIcon.Image = "rbxassetid://" .. mIcon
								mainIcon.Name = dataTable.characterInfo[newCharName][1] or "Ability1"
							end
							local sIcon = dataStorage.requestAsset("abilityIcons", dataTable.characterInfo[newCharName][2])
							if secondaryIcon and (type(sIcon) == "number" or type(sIcon) == "string") then
								secondaryIcon.Image = "rbxassetid://" .. sIcon
								secondaryIcon.Name = dataTable.characterInfo[newCharName][2] or "Ability2"
							end
						end
					end
				end)
			else
				local mainIconId = dataStorage.requestAsset("abilityIcons", dataTable.characterInfo[characterName][1])
				if type(mainIconId) == "number" or type(mainIconId) == "string" then
					mainIcon.Image = "rbxassetid://" .. mainIconId
					mainIcon.Name = dataTable.characterInfo[characterName][1] or "Ability1"
				else
					mainIcon.Image = ""
				end

				local secIconId = dataStorage.requestAsset("abilityIcons", dataTable.characterInfo[characterName][2])
				if type(secIconId) == "number" or type(secIconId) == "string" then
					secondaryIcon.Image = "rbxassetid://" .. secIconId
					secondaryIcon.Name = dataTable.characterInfo[characterName][2] or "Ability2"
				else
					secondaryIcon.Image = ""
				end
			end
			-- the decompiled file copies the two icons into their own closure scope (kept 1:1)
			do
				local mainIconScope, secondaryIconScope = mainIcon, secondaryIcon;
				-- Amy: the secondary icon becomes the hammer's roll icon while the hammer is transparent
				if characterName == "amy" then
					local hammerMain = characterModel:WaitForChild("arm1"):WaitForChild("hammer"):WaitForChild("hammerMain");
					local initialTransparencyConnection = nil;
					local initialDestroyingConnection = nil;
					initialTransparencyConnection = hammerMain:GetPropertyChangedSignal("Transparency"):Connect(function()
						if hammerMain.Transparency == 1 then
							secondaryIconScope.Image = "rbxassetid://" .. dataStorage.requestAsset("abilityIcons", dataTable.characterInfo[characterName][3]);
							secondaryIconScope.Name = dataTable.characterInfo[characterName][3];
							mainIconScope.Visible = false;
							return;
						else
							secondaryIconScope.Image = "rbxassetid://" .. dataStorage.requestAsset("abilityIcons", dataTable.characterInfo[characterName][2]);
							secondaryIconScope.Name = dataTable.characterInfo[characterName][2];
							mainIconScope.Visible = true;
							return;
						end;
					end);
					do
						local transparencyConnection, destroyingConnection = initialTransparencyConnection, initialDestroyingConnection;
						destroyingConnection = characterModel.Destroying:Connect(function()
							destroyingConnection:Disconnect();
							destroyingConnection = nil;
							transparencyConnection:Disconnect();
							transparencyConnection = nil;
						end);
					end;
				end;

				-- [FIX] Limpieza de conexión previa del Cooldown Listener
				if cooldownListener then
					cooldownListener:Disconnect()
					cooldownListener = nil
				end

				local colorTween = nil
				local colorTweenInfo = nil

				-- [FIX] Asignar nueva conexión a la variable externa
				cooldownListener = abilityCooldownsRemote.OnClientEvent:Connect(function(color, abilityName)
					-- [CRITICAL FIX] Validar que ambos sean strings o números válidos antes de concatenar
					if type(characterName) ~= "string" or type(abilityName) ~= "string" then
						-- warn("[Healthbars]: Datos inválidos recibidos en cooldown listener. Ignorando.")
						return
					end

					local indicatorName = characterName .. abilityName
					if abilities:FindFirstChild(indicatorName) then
						local indicator = abilities[indicatorName]
						if color == Color3.fromRGB(255, 0, 0) then
							indicator.glow.Visible = true
						else
							indicator.glow.Visible = false
							if colorTween ~= nil then
								colorTween:Cancel()
								colorTween = nil
							end
						end

						indicator.ImageColor3 = color

						-- red = cooldown started: fade the icon back to white over the cooldown time
						if cooldowns:FindFirstChild(indicatorName .. "Cooldown") then
							local cooldownValue = cooldowns:FindFirstChild(indicatorName .. "Cooldown")
							if color == Color3.fromRGB(255, 0, 0) then
								colorTweenInfo = TweenInfo.new(cooldownValue.Value, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
								colorTween = tweenService:Create(abilities[indicatorName], colorTweenInfo, {
									ImageColor3 = Color3.fromRGB(255, 255, 255)
								})
								colorTween:Play()
							end
						end
					end
				end)
			end
		end
	end
end

return shortcuts
