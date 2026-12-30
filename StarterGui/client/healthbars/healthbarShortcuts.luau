--[[
    HEALTHBAR BUILDERS  (client side)

    setHealthbarVariables stores the framework objects and defines the functions
    healthbars/init.luau uses to build the healthbars. setNewHealthbar(displayPlayer) builds one
    player's healthbar (frame, icon, username, chase hands, ability icons, evasion bar) and keeps
    it updated through updateHealthbar, re-run by every health / blood / tag / child change of
    the display player (alive, downed, bleeding, shielded, hallucinating, escaped, EXE and dead
    states). createEvasionBarForExistingHealthbar adds the evasion bar to healthbars that were
    built before it existed.

    setHealthbarVariables(...) arguments (from the call in healthbars/init.luau):
      topDonors            Instance        ReplicatedStorage.topDonors
      gradients            Instance        the init script's "gradients" child
      healthbarsHud        GuiObject       hud.healthbars (list / player / template)
      regularSoundEffects  Instance        soundEffects.regularSoundEffects (escaped / died / grabWarn Sounds)
      character            Model           the local player's character
      debrisService        Debris
      playersService       Players
      runService           RunService
      tweenService         TweenService
      collectionService    CollectionService
      _                                    userInputService (not used)
      animator             module          client animator (requestCurrentCharacter)
      chaseSubmodule       module          healthbars/chase (setChaseAnimations)
      dataStorage          module          client dataStorage (requestAsset)
      shortcutsSubmodule   module          healthbars/shortcuts
      _                                    abilityCooldownsRemote (not used)
      debugMode            Instance        settingsDisplay.debugMode (Value read when a display player is destroyed)
      settings             Instance        displayStats.<player>.settings (showUsername)
      _                                    displayPlayers (not used)
      clientScreenEffects  module          clientReplication.screenEffects (bleedingBorder image)
      enviroment           module          client enviroment (findCurrentMap / requestEnviroment)
      colorCorrection      ColorCorrection Lighting.colorCorrection (bleeding tint)

    setNewHealthbar(displayPlayer, name) arguments (from healthbars/init.luau):
      displayPlayer        Instance        ReplicatedStorage.displayPlayers.<player>
      name                 string?         only for the local player's bar (hud.player); nil otherwise
    createEvasionBarForExistingHealthbar(healthbarFrame)
      healthbarFrame       Frame           a Frame under hud.healthbars (list.<player> or player)
]]
local healthbarShortcuts = {};

function healthbarShortcuts.setHealthbarVariables(topDonors, gradients, healthbarsHud, regularSoundEffects, character, debrisService, playersService, runService, tweenService, collectionService, _, animator, chaseSubmodule, dataStorage, shortcutsSubmodule, _, debugMode, settings, _, clientScreenEffects, enviroment, colorCorrection)
	local staticTextures = dataStorage.requestAsset("healthbarTextures", "staticTexture");
	local healthbarList = healthbarsHud.list;
	local healthTweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0);
	local downedEffectTweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0);
	local _ = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 1e999, true, 0);
	local damageFlashTweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0);
	local chaseNudgeTweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0);
	local chaseReturnTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0);
	local bleedingTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0);
	-- { image id, colour } of the blood splats shown on big hits
	local splatTextures = {
		{
			9685346757,
			Color3.fromRGB(232, 0, 0)
		},
		{
			9685348010,
			Color3.fromRGB(221, 0, 0)
		}
	};

	-- adds the evasion bar (background, fill, number, icon) below the health bar
	local function buildEvasionBarUI(evasionMeter, healthbar, bar, background, healthFill, number, healthIcon)
		if not (evasionMeter and healthbar and bar and background and healthFill and number and healthIcon) then return end

		healthbar.ClipsDescendants = false
		local evasionBar = Instance.new("Frame")
		evasionBar.Name = "evasionBar"
		evasionBar.Size = bar.Size
		evasionBar.BackgroundTransparency = 1
		evasionBar.ZIndex = bar.ZIndex + 10
		evasionBar.Position = UDim2.new(bar.Position.X.Scale, bar.Position.X.Offset, bar.Position.Y.Scale + 0.42, bar.Position.Y.Offset)
		evasionBar.Parent = healthbar

		local evasionBackground = Instance.new("ImageLabel")
		evasionBackground.Name = "background"
		evasionBackground.Size = UDim2.new(1, 0, 1, 0)
		evasionBackground.BackgroundTransparency = 1
		evasionBackground.Image = background.Image
		evasionBackground.ImageColor3 = Color3.fromRGB(0, 0, 0)
		evasionBackground.ScaleType = background.ScaleType
		evasionBackground.SliceCenter = background.SliceCenter
		evasionBackground.ZIndex = evasionBar.ZIndex + 1
		evasionBackground.Parent = evasionBar

		local maxEva = evasionMeter:GetAttribute("maxEvasion") or 50
		local evasionFill = Instance.new("ImageLabel")
		evasionFill.Name = "evasionFill"
		evasionFill.Size = UDim2.new(math.clamp(evasionMeter.Value / maxEva, 0, 1), 0, 0.28, 0)
		evasionFill.Position = UDim2.new(0, 0, 0.36, 0)
		evasionFill.BackgroundTransparency = 1
		evasionFill.Image = healthFill.Image
		evasionFill.ImageColor3 = Color3.fromRGB(0, 100, 255)
		evasionFill.ScaleType = healthFill.ScaleType
		evasionFill.TileSize = healthFill.TileSize
		evasionFill.ZIndex = evasionBar.ZIndex + 2
		evasionFill.Parent = evasionBar

		local evasionStroke = Instance.new("UIStroke")
		evasionStroke.Color = Color3.fromRGB(0, 50, 150)
		evasionStroke.Thickness = 2
		evasionStroke.Parent = evasionFill

		local evasionNumber = Instance.new("TextLabel")
		evasionNumber.Name = "evasionNumber"
		evasionNumber.Size = number.Size
		evasionNumber.Position = number.Position + UDim2.new(0, 0, -0.1, 0)
		evasionNumber.BackgroundTransparency = 1
		evasionNumber.Text = tostring(math.floor(evasionMeter.Value))
		evasionNumber.TextColor3 = Color3.fromRGB(100, 200, 255)
		evasionNumber.Font = number.Font
		evasionNumber.TextScaled = true
		evasionNumber.ZIndex = evasionBar.ZIndex + 3
		evasionNumber.Parent = evasionBar

		local evasionNumberStroke = Instance.new("UIStroke")
		evasionNumberStroke.Name = "stroke"
		evasionNumberStroke.Color = Color3.fromRGB(0, 30, 80)
		evasionNumberStroke.Thickness = 2
		evasionNumberStroke.Parent = evasionNumber

		local evasionIcon = Instance.new("ImageLabel")
		evasionIcon.Name = "evasionIcon"
		evasionIcon.Size = healthIcon.Size
		evasionIcon.Position = healthIcon.Position + UDim2.new(0, 0, 0.35, 0)
		evasionIcon.BackgroundTransparency = 1
		evasionIcon.Image = "rbxassetid://18554710455"
		evasionIcon.ImageColor3 = Color3.fromRGB(100, 200, 255)
		evasionIcon.ZIndex = evasionBar.ZIndex + 3
		evasionIcon.Parent = evasionBar

		bar:GetPropertyChangedSignal("Position"):Connect(function()
			if evasionBar.Parent then
				evasionBar.Position = UDim2.new(bar.Position.X.Scale, bar.Position.X.Offset, bar.Position.Y.Scale + 0.28, bar.Position.Y.Offset)
			end
		end)

		evasionMeter:GetPropertyChangedSignal("Value"):Connect(function()
			if not evasionFill or not evasionFill.Parent then return end
			local mEva = evasionMeter:GetAttribute("maxEvasion") or 50
			local pct = math.clamp(evasionMeter.Value / mEva, 0, 1)
			evasionFill:TweenSize(UDim2.new(pct, 0, 0.28, 0), "Out", "Sine", 0.2, true)
			evasionNumber.Text = tostring(math.floor(evasionMeter.Value))

			if evasionMeter.Value <= 0 then
				evasionFill.ImageColor3 = Color3.fromRGB(60, 60, 80)
				evasionNumber.TextColor3 = Color3.fromRGB(100, 100, 120)
				evasionIcon.ImageColor3 = Color3.fromRGB(100, 100, 120)
				evasionStroke.Color = Color3.fromRGB(40, 40, 60)
				evasionNumberStroke.Color = Color3.fromRGB(40, 40, 60)
			else
				evasionFill.ImageColor3 = Color3.fromRGB(0, 100, 255)
				evasionNumber.TextColor3 = Color3.fromRGB(100, 200, 255)
				evasionIcon.ImageColor3 = Color3.fromRGB(100, 200, 255)
				evasionStroke.Color = Color3.fromRGB(0, 50, 150)
				evasionNumberStroke.Color = Color3.fromRGB(0, 30, 80)
			end
		end)
	end

	function healthbarShortcuts.setNewHealthbar(displayPlayer, name)
		if healthbarList:FindFirstChild(displayPlayer.Name) == nil then
			local player: any = playersService:FindFirstChild(displayPlayer.Name)
			if not player then
				if game:GetService("RunService"):IsStudio() then
					player = { Name = displayPlayer.Name, UserId = 1 }
				else
					player = playersService:WaitForChild(displayPlayer.Name)
				end
			end
			local characterModel = workspace:WaitForChild(displayPlayer.Name)
			local cooldownsFolder = displayPlayer:WaitForChild("cooldowns", 5) or Instance.new("Folder")
			local _ = animator.requestCurrentCharacter(character);
			local characterName = animator.requestCurrentCharacter(characterModel);

			local retryCount = 0
			while not characterName and retryCount < 15 do
				task.wait(0.1)
				characterName = animator.requestCurrentCharacter(characterModel)
				retryCount = retryCount + 1
			end

			if characterName then
				local theirTeam = collectionService:HasTag(characterModel, "team1") and "team1" or collectionService:HasTag(characterModel, "team2") and "team2" or nil;
				local myTeam = collectionService:HasTag(character, "team1") and "team1" or collectionService:HasTag(character, "team2") and "team2" or nil;
				local healthValue = displayPlayer:WaitForChild("health");
				local maxHealthAttribute = healthValue:GetAttribute("maxHealth");
				local bloodValue = displayPlayer:WaitForChild("blood");
				-- { value object, value } at the previous update; the drop since then drives the hit feedback
				local initialPreviousHealth = {
					healthValue,
					healthValue.Value
				};
				local dataTable = shortcutsSubmodule.setDataTable();
				local playerFrame = shortcutsSubmodule.checkHealthbarOwnership(displayPlayer, character, characterModel, settings, name, myTeam, theirTeam);
				-- per-healthbar state. The decompiled file copies it into the closure scope of the
				-- update function and its connections below (the "initial" copies are never read again);
				-- kept 1:1, so each name reappears there without the prefix
				local initialDisplayPlayerDestroyedConnection = nil;
				local initialFrameDestroyedConnection = nil;
				local initialHealthChangedConnection = nil;
				local initialChaseColorChangedConnection = nil;
				local initialTemporalHealthChangedConnection = nil;
				local initialBloodChangedConnection = nil;
				local initialHealthBarTween = nil;
				local initialShieldAddedConnection = nil;
				local initialBleedingAddedConnection = nil;
				local initialHealTagAddedConnection = nil;
				local initialGrabbedAddedConnection = nil;
				local initialBeingCampedAddedConnection = nil;
				local initialHallucinationsSteppedConnection = nil;
				local initialExeTagAddedConnection = nil;
				local initialEscapedAddedConnection = nil;
				local initialLowBloodShaken = false;
				local initialCampingState = nil;
				local initialDeathStainsApplied = false;
				local initialIconFlashTween = nil;
				local initialDownedEffectTween = nil;
				local initialTemporalHealthTween = nil;
				local initialBackgroundFlashTween = nil;
				local initialLeftHandNudgeTween = nil;
				local initialRightHandNudgeTween = nil;
				local initialBleedingColorTween = nil;
				local healthbar = playerFrame:WaitForChild("healthbar");
				local effectTemplate = healthbar.effect;
				local bar = healthbar.bar;
				local username = healthbar.username;
				local background = healthbar.background;
				local chase = healthbar.chase;
				local secondaryChase = healthbar.secondaryChase;
				local minionChase = healthbar.minionChase;
				local healthFill = bar.health;
				local temporalHealth = bar.temporalHealth;
				local number = healthbar.number;
				local healthIcon = healthbar.healthIcon;
				local icon = healthbar.icon;
				local deadOverlay = healthbar.dead;
				local abilities = healthbar.abilities;
				local firstGradient = icon.first;
				local secondGradient = icon.second;
				local escapedGradient = icon:FindFirstChild("escaped")
				local deadGradient = icon.dead;
				local usernameStroke = username:WaitForChild("stroke");
				local numberStroke = number:WaitForChild("stroke");

				task.spawn(function()
					local evasionMeter = displayPlayer:WaitForChild("evasionMeter", 3)
					if evasionMeter then
						buildEvasionBarUI(evasionMeter, healthbar, bar, background, healthFill, number, healthIcon)
					end
				end)

				-- users whose username colour slowly alternates between two colours
				local userStyles = {
					["SonicTheHedgehog_Dm0"] = {
						Color1 = Color3.fromRGB(0, 80, 255),
						Color2 = Color3.fromRGB(0, 255, 255)
					},
					["SophiaTH_Dm0"] = {
						Color1 = Color3.fromRGB(255, 0, 0),
						Color2 = Color3.fromRGB(100, 0, 0)
					},
					["AmyRose_Dm0"] = {
						Color1 = Color3.fromRGB(255, 20, 147),
						Color2 = Color3.fromRGB(255, 182, 193)
					},
					["wxaa_flire"] = {
						Color1 = Color3.fromRGB(255, 255, 255),
						Color2 = Color3.fromRGB(230, 230, 250)
					},
					["Galletita_rrellena"] = {
						Color1 = Color3.fromRGB(255, 140, 0),
						Color2 = Color3.fromRGB(210, 105, 30)
					}
				}

				local style = userStyles[displayPlayer.Name]
				if style then
					task.spawn(function()
						while username and username.Parent do
							local t = tick() * 3
							local alpha = (math.sin(t) + 1) / 2
							username.TextColor3 = style.Color1:Lerp(style.Color2, alpha)
							task.wait()
						end
					end)
				end

				shortcutsSubmodule.setHealthbarExtras(username, background, icon, topDonors, gradients, player, characterName, playerFrame, displayPlayer, dataTable, myTeam, theirTeam);
				chaseSubmodule.setChaseAnimations(displayPlayer, chase, secondaryChase, minionChase);
				shortcutsSubmodule.setAbilityIndicators(characterModel, character, characterName, abilities, cooldownsFolder, dataTable, myTeam, theirTeam);

				-- chase indicator position of this character (4th entry of its character info)
				local infoEntry = dataTable.characterInfo[characterName]
				if infoEntry and infoEntry[4] then
					chase.Position = infoEntry[4]
				end

				local slideInTime = 0.2;
				if not playerFrame.Visible then
					playerFrame.Visible = true
				end
				-- other players (no teams): the higher in the list, the earlier the bar slides in
				if characterModel ~= character and myTeam == nil then
					for position, listFrame in pairs(healthbarsHud.list:GetChildren()) do
						if listFrame == playerFrame then
							playerFrame.LayoutOrder = tonumber(100 - position);
							slideInTime = slideInTime + position / 10 * 1.4;
						end;
					end;
				end;

				-- more than 6 bars at once: shrink the whole list
				local totalBars = #healthbarsHud.list:GetChildren()
				local listScale = healthbarsHud.list:FindFirstChildOfClass("UIScale")
				if not listScale then
					listScale = Instance.new("UIScale")
					listScale.Parent = healthbarsHud.list
				end

				local listLayout = healthbarsHud.list:FindFirstChildOfClass("UIListLayout")
				if listLayout then
					listLayout.Padding = UDim.new(0, 18)
				end

				if totalBars > 6 then
					listScale.Scale = 6.2 / totalBars
				else
					listScale.Scale = 1
				end

				-- the background pattern of every morphed character that is this display player
				for patternIndex, morphedModel in pairs(collectionService:GetTagged("morphed")) do
					if morphedModel == characterModel then
						if background:FindFirstChild("pattern" .. patternIndex) then
							background["pattern" .. patternIndex].Visible = true;
						end;
					end;
				end;
				healthbar.Position = UDim2.new(-1.5, 0, 0, 0);
				healthbar:TweenPosition(UDim2.new(0, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Sine, slideInTime);
				local initialUpdateHealthbar = nil;
				do
					local previousHealth, displayPlayerDestroyedConnection, frameDestroyedConnection,
						healthChangedConnection, chaseColorChangedConnection, temporalHealthChangedConnection,
						bloodChangedConnection, healthBarTween, shieldAddedConnection,
						bleedingAddedConnection, healTagAddedConnection,
						grabbedAddedConnection, beingCampedAddedConnection,
						hallucinationsSteppedConnection, exeTagAddedConnection, escapedAddedConnection,
						lowBloodShaken, campingState, deathStainsApplied, iconFlashTween, downedEffectTween,
						temporalHealthTween, backgroundFlashTween, leftHandNudgeTween, rightHandNudgeTween, bleedingColorTween,
						updateHealthbar =
						initialPreviousHealth, initialDisplayPlayerDestroyedConnection, initialFrameDestroyedConnection,
						initialHealthChangedConnection, initialChaseColorChangedConnection, initialTemporalHealthChangedConnection,
						initialBloodChangedConnection, initialHealthBarTween, initialShieldAddedConnection,
						initialBleedingAddedConnection, initialHealTagAddedConnection,
						initialGrabbedAddedConnection, initialBeingCampedAddedConnection,
						initialHallucinationsSteppedConnection, initialExeTagAddedConnection, initialEscapedAddedConnection,
						initialLowBloodShaken, initialCampingState, initialDeathStainsApplied, initialIconFlashTween, initialDownedEffectTween,
						initialTemporalHealthTween, initialBackgroundFlashTween, initialLeftHandNudgeTween, initialRightHandNudgeTween, initialBleedingColorTween,
						initialUpdateHealthbar;
					-- redraws the healthbar for the current state of the display player;
					-- playSound = true (value changes) plays the escaped / died sounds and the death shake,
					-- state = "deadState" (display player destroyed) forces the dead look
					function updateHealthbar(playSound, state)
						if deathStainsApplied == false and (bloodValue.Value <= 0 or healthValue.Value <= 0) then
							deathStainsApplied = true;
							shortcutsSubmodule.modifyBackgroundStains(background, Color3.fromRGB(150, 0, 0), 0);
						end;

						-- temporal health bar: shown up to (health + temporal health) / max health
						local currentMaxHealth = healthValue:GetAttribute("maxHealth") or maxHealthAttribute
						if healthValue.Value + (healthValue:GetAttribute("temporalHealth") or 0) > currentMaxHealth then
							temporalHealthTween = tweenService:Create(temporalHealth, healthTweenInfo, {
								Position = UDim2.new(-(-(currentMaxHealth / currentMaxHealth) + 1), 0, 0.31, 0)
							});
						else
							temporalHealthTween = tweenService:Create(temporalHealth, healthTweenInfo, {
								Position = UDim2.new(-(-((healthValue.Value + (healthValue:GetAttribute("temporalHealth") or 0)) / currentMaxHealth) + 1), 0, 0.31, 0)
							});
						end;
						temporalHealthTween:Play();

						if healthValue.Value > 0
							and characterModel ~= character
							and not collectionService:HasTag(characterModel, "exe")
							and not collectionService:HasTag(character, "exe")
							and (myTeam == nil or myTeam == theirTeam) then
							abilities.Visible = true;
						end;
						if displayPlayer:FindFirstChild("escaped") then
							if playSound == true and healthbarList.Visible == true then
								regularSoundEffects.escaped:Play();
							end;
							healthFill.Image = dataStorage.requestAsset("healthbarTextures", "bloodTexture");
							healthFill.ImageColor3 = Color3.fromRGB(0, 255, 0);
							temporalHealth.Visible = false;
							if bar and bar:FindFirstChild("stroke") then
								bar:FindFirstChild("stroke").Color = Color3.fromRGB(0, 85, 0);
							end
							healthFill.TileSize = UDim2.new(0.6, 0, 1, 0);
							for _, gradient in pairs(icon:GetChildren()) do
								if gradient.ClassName == "UIGradient" then
									gradient.Enabled = false;
								end;
							end;
							if escapedGradient then escapedGradient.Enabled = true; end
							icon.Image = "rbxassetid://" .. dataStorage.requestAsset("characterIcons", characterName, 3);
							number.Visible = false;
							healthIcon.Visible = false;
							username.TextColor3 = Color3.fromRGB(170, 255, 127);
							shortcutsSubmodule.disconnectStuff({
								healthChangedConnection,
								chaseColorChangedConnection,
								temporalHealthChangedConnection,
								bloodChangedConnection,
								shieldAddedConnection,
								bleedingAddedConnection,
								healTagAddedConnection,
								grabbedAddedConnection,
								exeTagAddedConnection,
								beingCampedAddedConnection,
								hallucinationsSteppedConnection,
								escapedAddedConnection,
								nil
							});
							abilities.Visible = false;
						elseif healthValue.Value <= 0
							and bloodValue.Value <= 0
							and not collectionService:HasTag(characterModel, "exe")
							or state == "deadState" then
							if escapedGradient and escapedGradient.Enabled == false then
								if healthbar:GetAttribute("shaking") == true then
									healthbar:SetAttribute("cancelShake", true);
								end;
								if playSound == true then
									shortcutsSubmodule.shakeHealthbar(healthbar, 5, 15, 7);
									if healthbarList.Visible == true then
										regularSoundEffects.died:Play();
									end;
								end;
								firstGradient.Enabled = false;
								secondGradient.Enabled = false;
								deadGradient.Enabled = true;
								username.TextColor3 = Color3.fromRGB(255, 255, 255);
								temporalHealth.Visible = false;
								deadOverlay.Visible = true;
								-- one random death pattern of the dead overlay
								local deadPatternIndex = math.random(1, #deadOverlay:GetChildren() - 1);
								for _, deadChild in pairs(deadOverlay:GetChildren()) do
									if deadChild.Name == "pattern" .. deadPatternIndex then
										deadChild.Visible = true;
									end;
								end;
								shortcutsSubmodule.modifyBackgroundStains(background, Color3.fromRGB(150, 0, 0), 0);
								bar.ImageColor3 = Color3.fromRGB(0, 0, 0);
								background.ImageColor3 = Color3.fromRGB(100, 0, 0);
								abilities.Visible = false;
								healthFill.Visible = false;
								number.Visible = false;
								healthIcon.Visible = false;
							end;
						elseif collectionService:HasTag(characterModel, "exe") then
							username.TextColor3 = Color3.fromRGB(255, 0, 0);
							background.ImageColor3 = Color3.fromRGB(0, 0, 0);
							deadOverlay.Visible = false;
							if escapedGradient then escapedGradient.Enabled = false; end

							-- special EXE variants keep the "first" gradient, the others the "second" one
							local isSpecial = characterModel:GetAttribute("IsAmyPrime")
								or characterModel:GetAttribute("DivaDoll")
								or characterModel:GetAttribute("IsSallyTrue")
								or characterModel:GetAttribute("IsSonicPrime")
							if isSpecial then
								icon.Image = "rbxassetid://" .. dataStorage.requestAsset("characterIcons", characterName, 1);
								for _, iconChild in pairs(icon:GetChildren()) do
									if iconChild.Name == "first" then
										iconChild.Enabled = true;
									else
										iconChild.Enabled = false;
									end;
								end;
							else
								icon.Image = "rbxassetid://" .. dataStorage.requestAsset("characterIcons", characterName, 2);
								for _, iconChild in pairs(icon:GetChildren()) do
									if iconChild.Name ~= "second" then
										iconChild.Enabled = false;
									else
										iconChild.Enabled = true;
									end;
								end;
							end;

							shortcutsSubmodule.modifyBackgroundStains(background, Color3.fromRGB(150, 0, 0), 0);
							bar.ImageColor3 = Color3.fromRGB(0, 0, 0);
							abilities.Visible = false;
							healthFill.Visible = true;
							number.Visible = true;
							healthIcon.Visible = true;
							healthFill.Image = dataStorage.requestAsset("healthbarTextures", "bloodTexture");
							healthFill.ImageColor3 = Color3.fromRGB(150, 0, 0);

							local currentMaxHealth = healthValue:GetAttribute("maxHealth") or maxHealthAttribute
							healthBarTween = tweenService:Create(healthFill, healthTweenInfo, {
								Position = UDim2.new(-(-(healthValue.Value / currentMaxHealth) + 1), 0, 0.28, 0)
							});
							number.Text = tostring(math.ceil(healthValue.Value));
							number.TextColor3 = Color3.fromRGB(255, 100, 100);
							numberStroke.Color = Color3.fromRGB(50, 0, 0);
						elseif healthValue.Value > 0
							and displayPlayer:FindFirstChild("shieldHealth") == nil
							and displayPlayer:FindFirstChild("hallucinations") == nil then
							local currentMaxHealth = healthValue:GetAttribute("maxHealth") or maxHealthAttribute
							healthBarTween = tweenService:Create(healthFill, healthTweenInfo, {
								Position = UDim2.new(-(-(healthValue.Value / currentMaxHealth) + 1), 0, 0.28, 0)
							});
							campingState = nil;

							-- [FIX] Ocultar la raya roja de muerte al ser revivido
							if deadOverlay then
								deadOverlay.Visible = false;
								for _, pattern in ipairs(deadOverlay:GetChildren()) do
									if pattern:IsA("Frame") or pattern:IsA("ImageLabel") then
										pattern.Visible = false;
									end;
								end;
							end;
							if deadGradient then
								deadGradient.Enabled = false;
							end;

							if escapedGradient then escapedGradient.Enabled = false end
							username.TextColor3 = Color3.fromRGB(255, 255, 255);
							usernameStroke.Color = Color3.fromRGB(0, 0, 0);
							number.Text = tostring(math.ceil(healthValue.Value + (healthValue:GetAttribute("temporalHealth") or 0)));
							number.TextColor3 = Color3.fromRGB(255, 255, 255);
							number.stroke.Color = Color3.fromRGB(170, 0, 0);
							number.Visible = true;
							healthIcon.Visible = true;
							for _, gradient in pairs(icon:GetChildren()) do
								if gradient.ClassName == "UIGradient" then
									gradient.Enabled = false;
								end;
							end;
							if healthFill.Image ~= dataStorage.requestAsset("healthbarTextures", "healthTexture") then
								temporalHealth.Visible = true;
								icon.Image = "rbxassetid://" .. dataStorage.requestAsset("characterIcons", characterName, 1);
							end;
							if collectionService:HasTag(characterModel, "bleeding")
								and healthFill.Image ~= dataStorage.requestAsset("healthbarTextures", "bleedingTexture") then
								shortcutsSubmodule.shakeHealthbar(healthbar, "infinite", 1.5, 1);
								healthFill.Image = dataStorage.requestAsset("healthbarTextures", "bleedingTexture");
							elseif not collectionService:HasTag(characterModel, "bleeding")
								and healthFill.Image ~= dataStorage.requestAsset("healthbarTextures", "healthTexture") then
								if healthbar:GetAttribute("shaking") == true then
									healthbar:SetAttribute("cancelShake", true);
								end;
								healthFill.Image = dataStorage.requestAsset("healthbarTextures", "healthTexture");
							end;
							if bloodValue.Value <= 0 then
								-- (HasTag is called with one argument here, as in the original)
								if collectionService:HasTag("injured") then
									firstGradient.Enabled = false;
									secondGradient.Enabled = true;
								else
									firstGradient.Enabled = true;
									secondGradient.Enabled = false;
								end
							end;
							if not collectionService:HasTag(characterModel, "bleeding") then
								healthFill.ImageColor3 = Color3.fromRGB(150, 0, 0);
							else
								healthFill.ImageColor3 = Color3.fromRGB(100, 0, 0);
							end;
							background.ImageColor3 = Color3.fromRGB(0, 0, 0);
							bar.ImageColor3 = Color3.fromRGB(0, 0, 0);
							if previousHealth[2] - healthValue.Value >= 5 then
								-- lost at least 5 health since the previous update: hit feedback
								if iconFlashTween ~= nil then
									iconFlashTween:Cancel();
								end;
								shortcutsSubmodule.shakeHealthbar(healthbar, 5, 15, 7);
								icon.ImageColor3 = Color3.fromRGB(255, 40, 20);
								if chase.BackgroundColor3 == Color3.fromRGB(0, 255, 0) then
									chase.BackgroundColor3 = Color3.fromRGB(255, 255, 0);
									local leftPosition = chase.left.Position;
									local rightPosition = chase.right.Position;
									-- (Play() returns nothing, so both variables end up nil; kept as in the original)
									leftHandNudgeTween = tweenService:Create(chase.left, chaseNudgeTweenInfo, {
										Position = UDim2.new(-0.143, 0, 0.078, 0)
									}):Play();
									rightHandNudgeTween = tweenService:Create(chase.right, chaseNudgeTweenInfo, {
										Position = UDim2.new(0.069, 0, -0.03, 0)
									}):Play();
									local leftPositionAlias = leftPosition;
									local rightPositionAlias = rightPosition;
									task.delay(0.1, function()
										leftHandNudgeTween = tweenService:Create(chase.left, chaseReturnTweenInfo, {
											Position = leftPositionAlias
										}):Play();
										rightHandNudgeTween = tweenService:Create(chase.right, chaseReturnTweenInfo, {
											Position = rightPositionAlias
										}):Play();
										task.delay(0.3, function()
											if chase.BackgroundColor3 == Color3.fromRGB(255, 255, 0) then
												chase.BackgroundColor3 = Color3.fromRGB(0, 255, 0);
											end;
										end);
									end);
								end;
								icon.Image = "rbxassetid://" .. dataStorage.requestAsset("characterIcons", characterName, 4);
								task.delay(0.6, function()
									if displayPlayer:FindFirstChild("escaped") == nil and chase.BackgroundColor3 == Color3.fromRGB(255, 0, 0) then
										icon.Image = "rbxassetid://" .. dataStorage.requestAsset("characterIcons", characterName, 1);
									end;
									iconFlashTween = tweenService:Create(icon, damageFlashTweenInfo, {
										ImageColor3 = Color3.fromRGB(255, 255, 255)
									});
									iconFlashTween:Play();
								end);
								background.ImageColor3 = Color3.fromRGB(150, 0, 0);
								backgroundFlashTween = tweenService:Create(background, damageFlashTweenInfo, {
									ImageColor3 = Color3.fromRGB(0, 0, 0)
								});
								backgroundFlashTween:Play();
								-- random blood splat that fades out 4 s later (and is removed from Debris 1 s after that)
								local splat = Instance.new("ImageLabel");
								local splatIndex = math.random(1, #splatTextures);
								splat.BackgroundTransparency = 1;
								splat.Image = "rbxassetid://" .. splatTextures[splatIndex][1];
								splat.ImageColor3 = splatTextures[splatIndex][2];
								splat.ZIndex = 0;
								splat.Size = UDim2.new(0.4, 0, 2.3, 0);
								splat.Position = UDim2.new(math.random(7, 65) / 100, 0, -0.4, 0);
								splat.Rotation = math.random(0, 360);
								splat.Parent = healthbar.splatBackground;
								local splatFadeTween = tweenService:Create(splat, damageFlashTweenInfo, {
									ImageTransparency = 0.75
								});
								task.delay(4, function()
									splatFadeTween:Play();
								end);
								debrisService:AddItem(splatFadeTween, 1);
							end;
							healthFill.TileSize = UDim2.new(1, 0, 5, 0);
							previousHealth = {
								healthValue,
								healthValue.Value
							};
							-- the health number is coloured by health range
							if healthValue.Value > 65 and number.TextColor3 ~= Color3.fromRGB(255, 255, 255) then
								number.TextColor3 = Color3.fromRGB(255, 255, 255);
								numberStroke.Color = Color3.fromRGB(45, 41, 85);
							elseif healthValue.Value <= 65 and healthValue.Value > 30 and number.TextColor3 ~= Color3.fromRGB(255, 255, 0) then
								number.TextColor3 = Color3.fromRGB(255, 255, 0);
								numberStroke.Color = Color3.fromRGB(116, 39, 0);
							elseif healthValue.Value <= 30 and healthValue.Value > 9 and number.TextColor3 ~= Color3.fromRGB(255, 90, 90) then
								number.TextColor3 = Color3.fromRGB(255, 90, 90);
								numberStroke.Color = Color3.fromRGB(66, 22, 0);
							elseif healthValue.Value <= 9 and number.TextColor3 ~= Color3.fromRGB(0, 0, 0) then
								number.TextColor3 = Color3.fromRGB(0, 0, 0);
								numberStroke.Color = Color3.fromRGB(200, 0, 0);
							end;
						elseif healthValue.Value > 0 and displayPlayer:FindFirstChild("hallucinations") then
							local hallucinations = displayPlayer.hallucinations;
							local initialFrameBusy = false;
							local initialStaticFrame = 1;
							local currentMaxHealth = healthValue:GetAttribute("maxHealth") or maxHealthAttribute
							healthBarTween = tweenService:Create(healthFill, healthTweenInfo, {
								Position = UDim2.new(-(-(healthValue.Value / currentMaxHealth) + 1), 0, 0.28, 0)
							});
							number.Text = tostring(math.ceil(healthValue.Value));
							if escapedGradient then escapedGradient.Enabled = false; end
							temporalHealth.Visible = false;
							healthbar.static.Visible = true;
							icon.Image = "rbxassetid://" .. dataStorage.requestAsset("characterIcons", characterName, 4);
							healthFill.TileSize = UDim2.new(2, 0, 10, 0);
							do
								local frameBusy, staticFrame = initialFrameBusy, initialStaticFrame;
								-- the static animation runs until the "hallucinations" child is destroyed
								if hallucinationsSteppedConnection == nil then
									local initialDestroyingConnection = nil;
									healthFill.ImageColor3 = Color3.fromRGB(255, 0, 0);
									numberStroke.Color = Color3.fromRGB(0, 0, 0);
									do
										local destroyingConnection = initialDestroyingConnection;
										destroyingConnection = hallucinations.Destroying:Connect(function()
											destroyingConnection:Disconnect();
											destroyingConnection = nil;
											hallucinationsSteppedConnection:Disconnect();
											hallucinationsSteppedConnection = nil;
											healthFill.ImageColor3 = Color3.fromRGB(255, 0, 0);
											healthbar.static.Visible = false;
											updateHealthbar();
										end);
										hallucinationsSteppedConnection = runService.Stepped:Connect(function()
											if frameBusy == false then
												frameBusy = true;
												if staticFrame + 1 <= #staticTextures then
													staticFrame = staticFrame + 1;
												else
													staticFrame = 1;
												end;
												healthbar.static.Image = staticTextures[staticFrame];
												healthFill.Image = staticTextures[staticFrame];
												task.wait(0.05);
												frameBusy = false;
											end;
										end);
									end;
								end;
							end;
						elseif healthValue.Value > 0 and displayPlayer:FindFirstChild("shieldHealth") then
							local shieldHealth = displayPlayer.shieldHealth;
							healthBarTween = tweenService:Create(healthFill, healthTweenInfo, {
								Position = UDim2.new(-(-(shieldHealth.Value / 30) + 1), 0, 0.28, 0)
							});
							healthBarTween:Play();
							username.TextColor3 = Color3.fromRGB(255, 255, 255);
							number.Text = tostring(math.ceil(shieldHealth.Value));
							number.TextColor3 = Color3.fromRGB(255, 255, 255);
							number.stroke.Color = Color3.fromRGB(0, 40, 60);
							if escapedGradient then escapedGradient.Enabled = false; end
							temporalHealth.Visible = false;
							healthFill.ImageColor3 = Color3.fromRGB(255, 255, 255);
							healthFill.TileSize = UDim2.new(1, 0, 1, 0);
							if healthFill.Image ~= dataStorage.requestAsset("healthbarTextures", "shieldTexture") then
								healthFill.Image = dataStorage.requestAsset("healthbarTextures", "shieldTexture");
							end;
						elseif healthValue.Value <= 0 and bloodValue.Value > 0 then
							-- downed: the bar shows the blood value (out of 300)
							healthBarTween = tweenService:Create(healthFill, healthTweenInfo, {
								Position = UDim2.new(-(-(bloodValue.Value / 300) + 1), 0, 0.28, 0)
							});
							-- [S69 · RENDIMIENTO] solo hacen falta los hijos directos de background
							-- (el filtro ya exigia descendant.Parent == background); antes se
							-- recorria todo el HUD de barras con GetDescendants
							for _, descendant in pairs(background:GetChildren()) do
								if descendant.ClassName == "Frame" and descendant.Visible == true then
									for _, stainImage in pairs(descendant:GetChildren()) do
										stainImage.ImageColor3 = Color3.fromRGB(200, 0, 0);
									end;
								end;
							end;
							local asset = dataStorage.requestAsset("characterIcons", characterName, 4)
							if typeof(asset) == "string" then
								icon.Image = "rbxassetid://" .. asset
							end
							if escapedGradient then escapedGradient.Enabled = false; end
							abilities.Visible = false;
							firstGradient.Enabled = false;
							secondGradient.Enabled = true;
							number.Text = tostring(math.ceil(bloodValue.Value));
							numberStroke.Color = Color3.fromRGB(0, 0, 0);
							usernameStroke.Color = Color3.fromRGB(85, 0, 0);
							username.TextColor3 = Color3.fromRGB(255, 255, 255);
							healthFill.ImageColor3 = Color3.fromRGB(255, 100, 100);
							bar.ImageColor3 = Color3.fromRGB(0, 0, 0);
							healthFill.TileSize = UDim2.new(0.6, 0, 1, 0);
							-- being camped while downed: the bar turns black / the number white
							if displayPlayer:FindFirstChild("beingCamped") and campingState ~= true then
								campingState = true;
								number.TextColor3 = Color3.fromRGB(255, 255, 255);
								background.ImageColor3 = Color3.fromRGB(0, 0, 0);
							elseif displayPlayer:FindFirstChild("beingCamped") == nil and campingState ~= false then
								campingState = false;
								number.TextColor3 = Color3.fromRGB(255, 110, 110);
								background.ImageColor3 = Color3.fromRGB(70, 0, 0);
							end;
							if previousHealth[2] - bloodValue.Value >= 10 and bloodValue.Value > 0 then
								shortcutsSubmodule.shakeHealthbar(healthbar, 5, 15, 7);
							end;
							if bloodValue.Value <= 100 then
								number.TextColor3 = Color3.fromRGB(255, 0, 0);
								numberStroke.Color = Color3.fromRGB(100, 0, 0);
								if lowBloodShaken == false then
									shortcutsSubmodule.shakeHealthbar(healthbar, "infinite", 1.5, 1);
									lowBloodShaken = true;
								end;
							end;
							previousHealth = {
								bloodValue,
								bloodValue.Value
							};
							-- short red flash over the bar when the player goes down
							if healthbar:FindFirstChild("downedEffect") == nil and healthbar.Parent ~= nil then
								local downedEffect = effectTemplate:Clone();
								downedEffect.Name = "downedEffect";
								downedEffect.Size = bar.Size;
								downedEffect.Visible = true;
								downedEffect.Parent = healthbar;
								downedEffectTween = tweenService:Create(downedEffect, downedEffectTweenInfo, {
									ImageTransparency = 1,
									Position = UDim2.new(0.072, 0, -0.028, 0),
									Size = UDim2.new(0.98, 0, 1.195, 0)
								});
								downedEffectTween:Play();
								debrisService:AddItem(downedEffect, 0.5);
							end;
							if healthFill.Image ~= dataStorage.requestAsset("healthbarTextures", "bloodTexture") then
								healthFill.Image = dataStorage.requestAsset("healthbarTextures", "bloodTexture");
								if healthbar:GetAttribute("shaking") == true then
									healthbar:SetAttribute("cancelShake", true);
								end;
								shortcutsSubmodule.shakeHealthbar(healthbar, 5, 15, 7);
							end;
						end;
						if healthBarTween ~= nil then
							healthBarTween:Play();
						end;
					end;
					updateHealthbar();
					healthChangedConnection = healthValue:GetPropertyChangedSignal("Value"):Connect(function()
						if healthValue.Value <= 0 and bloodValue.Value <= 0 then
							updateHealthbar(true);
							return;
						else
							updateHealthbar();
							return;
						end;
					end);
					-- chased (green): hurt icon; not chased (red): normal icon
					chaseColorChangedConnection = chase:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
						if chase.BackgroundColor3 == Color3.fromRGB(0, 255, 0) then
							icon.Image = "rbxassetid://" .. dataStorage.requestAsset("characterIcons", characterName, 4);
							return;
						else
							if chase.BackgroundColor3 == Color3.fromRGB(255, 0, 0) then
								icon.Image = "rbxassetid://" .. dataStorage.requestAsset("characterIcons", characterName, 1);
							end;
							return;
						end;
					end);
					temporalHealthChangedConnection = healthValue:GetAttributeChangedSignal("temporalHealth"):Connect(function()
						if healthValue.Value <= 0 and bloodValue.Value <= 0 then
							updateHealthbar(true);
							return;
						else
							updateHealthbar();
							return;
						end;
					end);
					bloodChangedConnection = bloodValue:GetPropertyChangedSignal("Value"):Connect(function()
						if healthValue.Value <= 0 and bloodValue.Value <= 0 then
							updateHealthbar(true);
							return;
						else
							updateHealthbar();
							return;
						end;
					end);
					grabbedAddedConnection = displayPlayer.ChildAdded:Connect(function(child)
						if child.Name == "grabbed" and healthbarList.Visible == true then
							regularSoundEffects.grabWarn:Play();
						end;
					end);
					shieldAddedConnection = displayPlayer.ChildAdded:Connect(function(child)
						if child.Name == "shieldHealth" then
							updateHealthbar();
							local initialDestroyingConnection = nil;
							local initialValueChangedConnection = nil;
							do
								local destroyingConnection, valueChangedConnection = initialDestroyingConnection, initialValueChangedConnection;
								destroyingConnection = child.Destroying:Connect(function()
									updateHealthbar();
									shortcutsSubmodule.disconnectStuff({
										destroyingConnection,
										valueChangedConnection
									});
								end);
								valueChangedConnection = child:GetPropertyChangedSignal("Value"):Connect(updateHealthbar);
							end;
						end;
					end);
					bleedingAddedConnection = collectionService:GetInstanceAddedSignal("bleeding"):Connect(function(addedInstance)
						if addedInstance == characterModel then
							updateHealthbar();
							-- the local player bleeding: desaturated red screen + bleeding border image
							if addedInstance == character then
								if bleedingColorTween ~= nil then
									bleedingColorTween:Cancel();
									bleedingColorTween = nil;
								end;
								bleedingColorTween = tweenService:Create(colorCorrection, bleedingTweenInfo, {
									Saturation = -0.5,
									TintColor = Color3.fromRGB(255, 100, 100)
								});
								bleedingColorTween:Play();
								clientScreenEffects.createImage("bleedingBorder", "rbxassetid://15629026059", Color3.fromRGB(85, 0, 0), 0, true);
							end;
							local initialRemovedConnection = nil;
							do
								local removedConnection = initialRemovedConnection;
								removedConnection = collectionService:GetInstanceRemovedSignal("bleeding"):Connect(function(removedInstance)
									if removedInstance == characterModel then
										removedConnection:Disconnect();
										removedConnection = nil;
										if addedInstance == character then
											local currentMap = enviroment.findCurrentMap();
											local savedColor = nil;
											bleedingColorTween:Cancel();
											bleedingColorTween = nil;
											enviroment.requestEnviroment(currentMap);
											savedColor = {
												colorCorrection.Saturation,
												colorCorrection.TintColor
											};
											colorCorrection.Saturation = -0.5;
											colorCorrection.TintColor = Color3.fromRGB(255, 100, 100);
											bleedingColorTween = tweenService:Create(colorCorrection, bleedingTweenInfo, {
												Saturation = savedColor[1],
												TintColor = savedColor[2]
											});
											bleedingColorTween:Play();
											clientScreenEffects.removeImage("bleedingBorder");
										end;
										updateHealthbar();
									end;
								end);
							end;
						end;
					end);
					healTagAddedConnection = characterModel.ChildAdded:Connect(function(child)
						if child.Name == "healTag" then
							updateHealthbar();
							local initialDestroyingConnection = nil;
							do
								local destroyingConnection = initialDestroyingConnection;
								destroyingConnection = child.Destroying:Connect(function()
									shortcutsSubmodule.disconnectStuff({
										destroyingConnection
									});
									updateHealthbar();
								end);
							end;
						end;
					end);
					beingCampedAddedConnection = displayPlayer.ChildAdded:Connect(function(child)
						if child.Name == "beingCamped" then
							updateHealthbar();
							local initialDestroyingConnection = nil;
							do
								local destroyingConnection = initialDestroyingConnection;
								destroyingConnection = child.Destroying:Connect(function()
									shortcutsSubmodule.disconnectStuff({
										destroyingConnection
									});
									updateHealthbar();
								end);
							end;
						end;
					end);
					exeTagAddedConnection = collectionService:GetInstanceAddedSignal("exe"):Connect(function(instance)
						if instance == characterModel then
							shortcutsSubmodule.disconnectStuff({
								exeTagAddedConnection
							});
							updateHealthbar();
							if characterModel == character then
								for _, listFrame in pairs(healthbarsHud.list:GetChildren()) do
									if listFrame.ClassName == "Frame" then
										listFrame.healthbar.abilities.Visible = false;
									end;
								end;
							end;
						end;
					end);
					escapedAddedConnection = displayPlayer.ChildAdded:Connect(function(child)
						if child.Name == "escaped" then
							shortcutsSubmodule.disconnectStuff({
								healthChangedConnection,
								chaseColorChangedConnection,
								temporalHealthChangedConnection,
								bloodChangedConnection,
								shieldAddedConnection,
								bleedingAddedConnection,
								healTagAddedConnection,
								grabbedAddedConnection,
								exeTagAddedConnection,
								beingCampedAddedConnection,
								hallucinationsSteppedConnection,
								escapedAddedConnection,
								nil
							});
							updateHealthbar(true);
						end;
					end);
					displayPlayerDestroyedConnection = displayPlayer.Destroying:Connect(function()
						displayPlayerDestroyedConnection:Disconnect();
						displayPlayerDestroyedConnection = nil;
						if debugMode.Value == true then
							playerFrame:Destroy();
							return;
						else
							updateHealthbar(true, "deadState");
							return;
						end;
					end);
					frameDestroyedConnection = playerFrame.Destroying:Connect(function()
						frameDestroyedConnection:Disconnect();
						frameDestroyedConnection = nil;
						if displayPlayerDestroyedConnection ~= nil then
							displayPlayerDestroyedConnection:Disconnect();
							displayPlayerDestroyedConnection = nil;
						end;
						shortcutsSubmodule.disconnectStuff({
							healthChangedConnection,
							chaseColorChangedConnection,
							temporalHealthChangedConnection,
							bloodChangedConnection,
							shieldAddedConnection,
							bleedingAddedConnection,
							healTagAddedConnection,
							grabbedAddedConnection,
							exeTagAddedConnection,
							beingCampedAddedConnection,
							hallucinationsSteppedConnection,
							escapedAddedConnection,
							nil
						});
					end);
				end;
			end;
		end;
	end;

	function healthbarShortcuts.createEvasionBarForExistingHealthbar(healthbarFrame)
		if not healthbarFrame or not healthbarFrame:IsA("Frame") then return end
		if healthbarFrame:FindFirstChild("evasionBar") then return end

		local playerName = healthbarFrame.Name
		if playerName == "player" then
			playerName = game.Players.LocalPlayer.Name
		end

		local displayPlayers = game:GetService("ReplicatedStorage"):FindFirstChild("displayPlayers")
		local playerFolder = displayPlayers and displayPlayers:FindFirstChild(playerName)
		local evasionMeter = playerFolder and playerFolder:FindFirstChild("evasionMeter")
		if not evasionMeter then return end

		local bar = healthbarFrame:FindFirstChild("bar")
		local background = healthbarFrame:FindFirstChild("background")
		local healthFill = bar and bar:FindFirstChild("health")
		local number = healthbarFrame:FindFirstChild("number")
		local healthIcon = healthbarFrame:FindFirstChild("healthIcon")

		buildEvasionBarUI(evasionMeter, healthbarFrame, bar, background, healthFill, number, healthIcon)
	end
end;

return healthbarShortcuts;
