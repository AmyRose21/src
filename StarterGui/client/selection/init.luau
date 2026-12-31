--[[
    CHARACTER SELECTION SCREEN  (client side)

    Builds the character selection screen of the local player: a preview dummy for every morphed
    player on the selection floor, the next / previous / select controls (keyboard, gamepad and
    the clickable buttons), the selection timer, the map specific look of the floor and the
    transition into the round. init.client.luau calls setSelectionScreen once per character; the
    screen opens when the character gets the "selecting" tag and closes when the tag is removed.
    The camera side lives in cameraLoop.luau. Comments that were Spanish in the original were
    translated.

    setSelectionScreen(...) arguments (from the call in StarterGui/client/init.client.luau; the
    type annotations of the first ten parameters come from the original and are kept):
      statsFolder          Configuration        PlayerGui.stats (attribute store: currentActiveDevice)
      displayStats         Configuration        ReplicatedStorage.displayStats (per player settings)
      currentCamera        Camera               workspace.CurrentCamera
      character            Model                the local player's character
      humanoid             Humanoid             character.Humanoid
      debrisService        Debris               Debris service
      runService           RunService           RunService
      tweenService         TweenService         TweenService
      contextActionService ContextActionService ContextActionService
      collectionService    CollectionService    CollectionService
      selectionHud                              gui.hud.selection (screen, binds, transition)
      dataStorage                               script.dataStorage module (requestAsset / createAnimation)
      screenEffects                             clientReplication.screenEffects module (createStatic ...)
      enviromentModule                          client enviroment module (findCurrentMap / requestEnviroment)
      currentMap                                workspace.game.currentMap
      regularSoundEffects                       SoundService.soundEffects.regularSoundEffects (sounds)
      _                                         remotes.replication (never read)
      morphs                                    remotes.morphs (FireServer with the chosen character)
      _                                         ReplicatedStorage.dummies (never read)
      localStorage                              ReplicatedStorage.localStorage (selectionDummyTag, leftParticles)
      selectionProps                            ReplicatedStorage.selectionProps (prop folders per map)
      selectionTimer                            settingsDisplay.selectionTimer (Value)
      gamemode                                  settingsDisplay.gamemode (Value)
      healthbarsHud                             gui.hud.healthbars
      abilitiesHud                              gui.hud.abilities
      hud                                       gui.hud (timer, message)
      selectionIntro                            workspace.game.selectionIntro (floor, positions, props)
      selectionDummies                          ReplicatedStorage.dummies.selection ("<name> dummy")
]]
local selection = {}

-- TODO: some testing

-- The setter is kept as a field assignment with a comment in front of the "=" on purpose: the
-- static equivalence check turns a field-assigned function into the function syntax on both
-- files, and the decompiled original carries its name comment exactly there, so only this layout
-- stays token-identical to the original.
selection.setSelectionScreen --[[ main setter; see the header ]] = function(
	statsFolder: Configuration,
	displayStats: Configuration,
	currentCamera: Camera,
	character: Model,
	humanoid: Humanoid,
	debrisService: Debris,
	runService: RunService,
	tweenService: TweenService,
	contextActionService: ContextActionService,
	collectionService: CollectionService,
	selectionHud,
	dataStorage,
	screenEffects,
	enviromentModule,
	currentMap,
	regularSoundEffects,
	_, -- remotes.replication (never read)
	morphs,
	_, -- ReplicatedStorage.dummies (never read)
	localStorage,
	selectionProps,
	selectionTimer,
	gamemode,
	healthbarsHud,
	abilitiesHud,
	hud,
	selectionIntro,
	selectionDummies
)
	local cameraLoop = require(script.cameraLoop)

	local screen = selectionHud.screen
	local binds = screen.binds
	local selectionFloor = selectionIntro:WaitForChild("floor")
	local floorPart = selectionFloor:WaitForChild("floor")
	local floorController = selectionFloor:WaitForChild("controller")
	local floorAnimation = dataStorage.createAnimation(104463609909799, floorController)
	local nextBind = binds.next
	local previousBind = binds.previous
	local selectBind = binds.select
	local transition = selectionHud.transition
	local screenList = screen.screenList
	local buttons = screen.buttons
	local staticImage = screen.static
	local timer = screen.timer
	local parallax = screen.parallax
	local gamemodeLabel = screen.gamemode
	local nextButton = buttons.next
	local previousButton = buttons.previous
	local selectButton = buttons.select
	local borderBlinkBusy = false
	local selectionDebounce = false -- debounce variable
	local selectedIndex = 1
	local transitionTweenInfo = TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local buttonTweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true, 0)
	local parallaxTweenInfo = TweenInfo.new(20, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local runTweenInfo = TweenInfo.new(2.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local transitionTween = nil
	local parallaxTween = tweenService:Create(parallax, parallaxTweenInfo, { Position = UDim2.new(-1, 0, 0, 0) })
	local nextButtonTween = tweenService:Create(nextButton, buttonTweenInfo, { Position = UDim2.new(0.611, 0, 0.791, 0) })
	local previousButtonTween = tweenService:Create(previousButton, buttonTweenInfo,
		{ Position = UDim2.new(0.33, 0, 0.791, 0) })
	local characterNames = dataStorage.requestAsset("characters", "names")
	local survivorNames = dataStorage.requestAsset("characters", "survivors")
	local exeNames = dataStorage.requestAsset("characters", "exes")
	local previewDummies = {}
	local selectableNames = nil
	local laughSoundIds = {
		sonicexe = "rbxassetid://" .. 4809228552,

		kolossos = "rbxassetid://" .. 4763265782,

		tailsdoll = "rbxassetid://" .. 87477214022530
	}
	local staticImageIds = {
		4388380516,

		4388381112,

		4388381606,

		4388382104,

		4388382493,

		4388382958,

		4388383410,

		4388383891
	}
	local previewHeights = {
		sonicexe = 4,

		kolossos = 5,

		tailsdoll = 4,

		tails = 3.7,

		knuckles = 4,

		eggman = 5,

		amy = 4,

		amyrosefrontier = 4,

		cream = 3.7,

		sally = 4,

		shadow = 4,

		rouge = 4,

		metalsonic = 4,

		silver = 4,

		blaze = 4,

		sonic = 4, -- standard height

		vanilla = 5, -- same small height as Cream and Tails

		fiona = 4, -- same height as Rouge

		maria = 4, -- same height as Amy

		whisper = 4, -- same height as Silver

		tangle = 4, -- same height as Silver

		amyspectr = 4, -- same height as Amy

		sallyspect = 4, -- same height as Sally

		lilac = 4, -- [DEFENSIVE FIX] was missing (Vector3.new(0, nil, 0) broke the preview)

		dante = 4.5, -- [DANTE PART 1] R15 rig (somewhat taller than a TD character)
		thekit = 4.4 -- [THE KIT · S74] rig propio: 4.4 studs del suelo a la cima de la cabeza (dump del rig)
	}
	local parallaxLoopConnection = nil
	local borderBlinkConnection = nil
	local diedConnection = nil
	local selectingAddedConnection = nil
	local screenVisibleConnection = nil
	local nextClickConnection = nil
	local previousClickConnection = nil
	local selectClickConnection = nil
	local selectionErrorConnection = nil
	local staticCycleConnection = nil
	local morphedAddedConnection = nil
	local characterAddedConn = nil
	local characterRemovedConn = nil

	-- mirrors the selection timer on the timer label (red and with a countdown sound at 5 or less)
	local function makeSelectionTimerWork()
		local timerConnection = nil
		timerConnection = selectionTimer:GetPropertyChangedSignal("Value"):Connect(function()
			timer.Text = selectionTimer.Value
			timer.shadow.Text = selectionTimer.Value
			if selectionTimer.Value <= 5 and selectionHud.Visible == true then
				regularSoundEffects.countdown:Play()
				timer.shadow.TextColor3 = Color3.fromRGB(255, 0, 0)
				return
			else
				-- note: compares the Text of the shadow label with a Color3, so this is always true
				if timer.shadow.Text ~= Color3.fromRGB(255, 255, 255) then
					timer.shadow.TextColor3 = Color3.fromRGB(255, 255, 255)
				end
				return
			end
		end)
		timer.Text = selectionTimer.Value
		timer.shadow.Text = selectionTimer.Value
	end
	local function disconnectStuff(connections)
		for _, connection in pairs(connections) do
			if connection ~= nil then
				connection:Disconnect()
				connection = nil
			end
		end
	end
	-- player: a player tagged "morphed"; places its preview dummy on the selection floor
	local function setSelectionDummy(player)
		for _, characterName in pairs(characterNames) do
			if collectionService:HasTag(player, characterName) then
				local positions = selectionIntro:WaitForChild("positions")
				local survivors = positions:WaitForChild("survivors")
				local exes = positions:WaitForChild("exes")
				-- [DANTE PART 1] Tolerance for missing dummies: before, a WaitForChild without a
				-- dummy hung the preview forever.
				local dummySource = selectionDummies:FindFirstChild(characterName .. " dummy")
				if not dummySource then
					warn("[SELECCION] Falta el dummy de preview '" .. characterName .. " dummy' (crearlo en ReplicatedStorage.dummies.selection): se omite su preview.")
					continue
				end
				local previewDummy = dummySource:Clone()
				local humanoidRootPart = previewDummy:FindFirstChild("HumanoidRootPart")
				local controller = previewDummy:FindFirstChild("controller")
				if not humanoidRootPart or not controller then
					warn("[SELECCION] Dummy '" .. characterName .. " dummy' sin HumanoidRootPart/controller: se omite su preview.")
					previewDummy:Destroy()
					continue
				end
				local slotName = "player" .. #collectionService:GetTagged("alive")
				local usernameBillboard = localStorage:WaitForChild("selectionDummyTag"):Clone()
				local usernameLabel = usernameBillboard.username
				local displayName = player.Name
				local previewCFrame = nil
				local team = collectionService:HasTag(player, "team1") and "team1"
					or collectionService:HasTag(player, "team2") and "team2" or nil
				local positionFolder = survivors
				local runTween = nil
				local runTweenChangedConn = nil
				local morphedRemovedConn = nil
				local timerChangedConn = nil
				local destroyingConn = nil
				local displayStatsEntry = displayStats:FindFirstChild(player.Name)
				-- a fake username (admin setting) replaces the real name on the billboard
				if displayStatsEntry ~= nil then
					local adminSettings = displayStatsEntry:FindFirstChild("adminSettings")
					if adminSettings ~= nil then
						local fakeUsername = adminSettings:WaitForChild("fakeUsername")
						if fakeUsername.Value ~= "" then
							displayName = fakeUsername.Value
						end
					end
				end
				usernameLabel.Text = displayName
				usernameBillboard.Parent = humanoidRootPart
				if collectionService:HasTag(player, "exe") and team == nil then
					positionFolder = exes
					usernameBillboard.StudsOffset = Vector3.new(0, 5.5, 0, 0)
					usernameBillboard.MaxDistance = 90
					usernameLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
					usernameLabel.stroke.Color = Color3.fromRGB(255, 0, 0)
					if #collectionService:GetTagged("exe") == 1 then
						slotName = not collectionService:HasTag(character, "team1") and collectionService:HasTag(character, "team2") and "team2Exe1" or "exe" .. 1
					else
						local slotIndex = 1
						local slotFound = false
						for _ = #exes:GetChildren(), 0, -1 do
							if slotFound == false and exes:FindFirstChild("doubleTroubleExe" .. slotIndex) then
								local slot = exes["doubleTroubleExe" .. slotIndex]
								if slot:FindFirstChildOfClass("Model") == nil then
									slotFound = true
									slotName = slot.Name
								end
							end
							slotIndex = slotIndex + 1
						end
					end
					if exes[slotName] and previewHeights[characterName] and exes[slotName].CFrame then -- // Should be gud :3
						previewCFrame = exes[slotName].CFrame + Vector3.new(0, previewHeights[characterName], 0)
					end
				elseif not collectionService:HasTag(player, "exe") or collectionService:HasTag(player, "exe") and team ~= nil then
					local slotIndex = 1
					local slotFound = false
					if team == nil then
						for _ = #survivors:GetChildren(), 0, -1 do
							if slotFound == false and survivors:FindFirstChild("player" .. slotIndex) then
								local slot = survivors["player" .. slotIndex]
								if slot:FindFirstChildOfClass("Model") == nil then
									slotFound = true
									slotName = slot.Name
								end
							end
							slotIndex = slotIndex + 1
						end
					else
						for _ = #survivors:GetChildren(), 0, -1 do
							if slotFound == false and survivors:FindFirstChild(team .. "Player" .. slotIndex) then
								local slot = survivors[team .. "Player" .. slotIndex]
								if slot:FindFirstChildOfClass("Model") == nil then
									slotFound = true
									slotName = slot.Name
								end
							end
							slotIndex = slotIndex + 1
						end
					end
					previewCFrame = survivors[slotName].CFrame - survivors[slotName].CFrame.LookVector * 65
						+ Vector3.new(0, previewHeights[characterName], 0)
				end
				table.insert(previewDummies, previewDummy)
				previewDummy:PivotTo(previewCFrame)
				previewDummy.Parent = positionFolder[slotName]
				local animTarget = characterName
				if animTarget == "amyspectr" then animTarget = "amy" end
				if animTarget == "sallyspect" then animTarget = "sally" end
				-- note: the animation assets are requested with characterName, not with animTarget
				local animations = dataStorage.requestAsset("animations", characterName)
				local idleAnimation = dataStorage.createAnimation(animations.idle[1], controller)
				local walkAnimation = dataStorage.createAnimation(animations.walk[1], controller)
				local runAnimation = dataStorage.createAnimation(animations.run[1], controller)
				local amyAnimation = nil
				if collectionService:HasTag(player, "amy") then
					amyAnimation = dataStorage.createAnimation(76475406641975, controller)
				end
				idleAnimation:Play()
				if amyAnimation ~= nil then
					amyAnimation:Play()
				end
				if collectionService:HasTag(player, "exe") and team == nil then
					if gamemode.Value ~= "teamVsTeam" then
						walkAnimation:Play(0.2, nil, 1.2)
					end
				else
					runAnimation:Play(0.2, nil, 1.2)
					runTween = tweenService:Create(humanoidRootPart, runTweenInfo, {
						CFrame = positionFolder[slotName].CFrame + Vector3.new(0, previewHeights[characterName], 0)
					})
					runTween:Play()
				end
				do
					-- the closures below share these aliases; the locals declared above only hold
					-- their initial values
					local runTweenRef, runTweenChangedRef, morphedRemovedRef, timerChangedRef, destroyingRef =
						runTween, runTweenChangedConn, morphedRemovedConn, timerChangedConn, destroyingConn
					if runTweenRef ~= nil then
						runTweenChangedRef = runTweenRef.Changed:Connect(function()
							-- note: the "or" with PlaybackState.Completed is always true, so any change ends the run
							if runTweenRef.PlaybackState == Enum.PlaybackState.Cancelled or Enum.PlaybackState.Completed then
								runTweenChangedRef:Disconnect()
								runTweenChangedRef = nil
								runAnimation:Stop(0.2)
								if team == nil then
									walkAnimation:Play(0.2, nil, 1.2)
								end
							end
						end)
					end
					morphedRemovedRef = collectionService:GetInstanceRemovedSignal("morphed"):Connect(function(instance)
						if instance == player then
							morphedRemovedRef:Disconnect()
							morphedRemovedRef = nil
							regularSoundEffects.left:Play()
							local leftParticles = localStorage:WaitForChild("leftParticles"):Clone()
							leftParticles.CFrame = previewDummy.PrimaryPart.CFrame
							leftParticles.Parent = currentMap
							leftParticles.left:Emit(25)
							debrisService:AddItem(leftParticles, 15)
							previewDummy:Destroy()
						end
					end)
					timerChangedRef = selectionTimer:GetPropertyChangedSignal("Value"):Connect(function()
						-- time over: every preview runs away from the camera
						if gamemode.Value ~= "teamVsTeam" and selectionTimer.Value <= 0 then
							if collectionService:HasTag(player, "exe") then
								if collectionService:HasTag(player, "sonicexe") then
									runAnimation:Play(0.1, nil, 3)
								else
									runAnimation:Play(0.1, nil, 2.3)
								end
								tweenService:Create(humanoidRootPart, runTweenInfo, {
									CFrame = humanoidRootPart.CFrame + humanoidRootPart.CFrame.LookVector * 90
								}):Play()
							else
								runAnimation:Play(0.1, nil, 1.2)
								tweenService:Create(humanoidRootPart, runTweenInfo, {
									CFrame = humanoidRootPart.CFrame + humanoidRootPart.CFrame.LookVector * 60
								}):Play()
							end
							walkAnimation:Stop(0.1)
						end
					end)
					destroyingRef = previewDummy.Destroying:Connect(function()
						destroyingRef:Disconnect()
						destroyingRef = nil
						if runTweenChangedRef ~= nil then
							runTweenChangedRef:Disconnect()
							runTweenChangedRef = nil
						end
						if morphedRemovedRef ~= nil then
							morphedRemovedRef:Disconnect()
							morphedRemovedRef = nil
						end
						timerChangedRef:Disconnect()
						timerChangedRef = nil
					end)
				end
			end
		end
	end
	-- locks the select button while somebody alive already plays the selected character
	local function checkCharacterStatus()
		if #collectionService:GetTagged(selectableNames[selectedIndex]) > 0 then
			selectButton.locked.Visible = true
			return
		else
			selectButton.locked.Visible = false
			return
		end
	end
	-- actionName: "next" / "previous" / "default" (the ContextActionService name); inputState: the
	-- input state of the bound action
	local function setSelectionCharacter(actionName, inputState)
		-- [PRIORITY FIX] pcall makes sure the debounce is released when something errors
		local success, err = pcall(function()
			if (actionName == "next" or actionName == "previous" or actionName == "default") and inputState == Enum.UserInputState.Begin and selectionDebounce == false then
				selectionDebounce = true

				if characterAddedConn then characterAddedConn:Disconnect(); characterAddedConn = nil end
				if characterRemovedConn then characterRemovedConn:Disconnect(); characterRemovedConn = nil end

				if actionName == "next" or actionName == "previous" then
					if (actionName == "next" and nextButton.Visible == true or actionName == "previous" and previousButton.Visible == true) and buttons.Visible == true then
						regularSoundEffects.buttonClick:Play()
					end
					if actionName == "next" then
						nextButtonTween:Play()
					else
						previousButtonTween:Play()
					end
				end
				if actionName == "next" then
					selectedIndex = selectedIndex + 1
				elseif actionName == "previous" then
					selectedIndex = selectedIndex - 1
				end

				-- [S69 · LISTA CIRCULAR] Owner request: pressing PREVIOUS (A / left) on the FIRST
				-- entry of the list (tails) jumps to the LAST one (dante) and pressing NEXT on the
				-- last one jumps back to the first. Before, math.clamp kept the index stuck at
				-- both ends and the arrow of that end was hidden (on mobile there was no way
				-- round). The list is a ring now and both arrows stay visible; a one-entry list
				-- keeps the old look (nothing to cycle).
				local listLength = #selectableNames
				if listLength > 1 then
					if selectedIndex < 1 then
						selectedIndex = listLength
					elseif selectedIndex > listLength then
						selectedIndex = 1
					end
					previousButton.Visible = true
					nextButton.Visible = true
				else
					selectedIndex = 1
					previousButton.Visible = false
					nextButton.Visible = false
				end
				selectButton.Text = string.upper(selectableNames[selectedIndex])
				selectButton.shadow.Text = string.upper(selectableNames[selectedIndex])

				characterAddedConn = collectionService:GetInstanceAddedSignal(selectableNames[selectedIndex])
					:Connect(checkCharacterStatus)
				characterRemovedConn = collectionService:GetInstanceRemovedSignal(selectableNames[selectedIndex])
					:Connect(checkCharacterStatus)

				checkCharacterStatus()

				task.delay(0.1, function()
					selectionDebounce = false
				end)
			end
		end)

		-- safety fallback: if there was an error, release the debounce
		if not success then
			warn("[SELECTION ERROR]:", err)
			selectionDebounce = false
		end
	end
	-- button: one of the three selection buttons; its shadow label turns yellow while hovered
	local function setButtonFeedback(button)
		local mouseEnterConnection = nil
		local mouseLeaveConnection = nil
		local hovering = false
		mouseEnterConnection = button.MouseEnter:Connect(function()
			if hovering == false then
				hovering = true
				button.shadow.TextColor3 = Color3.fromRGB(255, 255, 0)
			end
		end)
		mouseLeaveConnection = button.MouseLeave:Connect(function()
			if hovering == true then
				hovering = false
				button.shadow.TextColor3 = Color3.fromRGB(255, 255, 255)
			end
		end)
	end
	-- bound to the "select" action and to the select button; asks the server for the character
	local function selectCharacter(actionName, inputState)
		if actionName == "select" and inputState == Enum.UserInputState.Begin
			and not collectionService:HasTag(character, "morphed") then
			if #collectionService:GetTagged(string.lower(selectButton.Text)) <= 0 then
				buttons.Visible = false
				binds.Visible = false
				morphs:FireServer(string.lower(selectButton.Text))
				return
			end
		end
	end

	-- runs whenever the Visible property of the screen changes and once at the start: builds the
	-- whole selection screen while it is visible, tears it down when it is hidden
	function selection.setSelectionScreenState()
		contextActionService:UnbindAction("next")
		contextActionService:UnbindAction("previous")
		contextActionService:UnbindAction("select")

		for _, previewDummy in pairs(previewDummies) do
			previewDummy:Destroy()
		end

		table.clear(previewDummies)

		if screen.Visible == true then
			-- the key binds are only shown outside mobile, with the icons of the active device
			if statsFolder:GetAttribute("currentActiveDevice") ~= "mobile" then
				binds.Visible = true

				if statsFolder:GetAttribute("currentActiveDevice") == "computer" then
					nextBind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "D")
					previousBind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "A")
					selectBind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "space")
					selectBind.bind.Size = UDim2.new(0.46, 0, 1, 0)
					selectBind.bind.Position = UDim2.new(1.077, 0, 0, 0)
				elseif statsFolder:GetAttribute("currentActiveDevice") == "xbox" then
					nextBind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonRT")
					previousBind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonLT")
					selectBind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonX")
				elseif statsFolder:GetAttribute("currentActiveDevice") == "playstation" then
					nextBind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonR2")
					previousBind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonL2")
					selectBind.bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", "ButtonSquare")
				end
			end

			-- to adjust the movement of the selection floor.
			if gamemode.Value ~= "teamVsTeam" then
				floorAnimation:Stop()

				floorAnimation:Play(0, nil, 0.3)

				floorAnimation.TimePosition = 30
			end

			-- the props of the current map are cloned into the intro and welded to the floor
			local mapFolder = currentMap:FindFirstChildOfClass("Folder")
			local success, mapProps = pcall(function()
				return selectionProps[mapFolder.Name]:Clone()
			end)

			if success then
				mapProps.Parent = selectionIntro.props
				for _, propChild in pairs(mapProps:GetChildren()) do
					if propChild.ClassName == "Folder" then
						for _, folderChild in pairs(propChild:GetChildren()) do
							if folderChild.ClassName == "Model" then
								local weld = Instance.new("WeldConstraint")
								weld.Part0 = folderChild.PrimaryPart
								weld.Part1 = floorPart
								weld.Parent = folderChild
							elseif folderChild.ClassName == "Part" or folderChild.ClassName == "MeshPart" then
								local weld = Instance.new("WeldConstraint")
								weld.Part0 = folderChild
								weld.Part1 = floorPart
								weld.Parent = folderChild
							end
						end
					elseif propChild.ClassName == "Model" then
						local weld = Instance.new("WeldConstraint")
						weld.Part0 = propChild.PrimaryPart
						weld.Part1 = floorPart
						weld.Parent = propChild
					elseif propChild.ClassName == "Part" or propChild.ClassName == "MeshPart" then
						local weld = Instance.new("WeldConstraint")
						weld.Part0 = propChild
						weld.Part1 = floorPart
						weld.Parent = propChild
					end
				end
				-- the floor takes the material of the current map
				if mapFolder.Name == "hill" then
					floorPart.Color = Color3.fromRGB(226, 155, 64)
					floorPart.Material = Enum.Material.Grass
					floorPart.MaterialVariant = "blankGhzGrass"
				elseif mapFolder.Name == "you can't run" then
					floorPart.Color = Color3.fromRGB(248, 248, 248)
					floorPart.Material = Enum.Material.DiamondPlate
					floorPart.MaterialVariant = "metalFloor"
				elseif mapFolder.Name == "hide and seek" then
					floorPart.Color = Color3.fromRGB(130, 130, 42)
					floorPart.Material = Enum.Material.Grass
					floorPart.MaterialVariant = "grass"
				elseif mapFolder.Name == "hide and seek act 2" then
					floorPart.Color = Color3.fromRGB(91, 93, 105)
					floorPart.Material = Enum.Material.Cobblestone
					floorPart.MaterialVariant = "stone"
				elseif mapFolder.Name == "..." then
					floorPart.Color = Color3.fromRGB(163, 162, 165)
					floorPart.Material = Enum.Material.Marble
					floorPart.MaterialVariant = "tileFloor"
				elseif mapFolder.Name == "base" then
					floorPart.Color = Color3.fromRGB(248, 248, 248)
					floorPart.Material = Enum.Material.Metal
					floorPart.MaterialVariant = "metalGrid"
				elseif mapFolder.Name == "kind and fair" then
					floorPart.Color = Color3.fromRGB(177, 167, 255)
					floorPart.Material = Enum.Material.Pavement
					floorPart.MaterialVariant = ""
				elseif mapFolder.Name == "not perfect" then
					floorPart.Color = Color3.fromRGB(255, 102, 204)
					floorPart.Material = Enum.Material.Metal
					floorPart.MaterialVariant = "metalBlock"
				end
			end

			screenEffects.createStatic("selectionStaticTransition", Color3.fromRGB(150, 0, 0), 0, nil, 2)
			task.delay(0.25, function()
				screenEffects.removeStatic("selectionStaticTransition")
			end)
			selectClickConnection = selectButton.MouseButton1Click:Connect(function()
				selectCharacter("select", Enum.UserInputState.Begin)
			end)

			-- [PRIORITY FIX] a HIGH priority (3000) is used to override the movement controls
			contextActionService:BindActionAtPriority("select", selectCharacter, false, 3000, Enum.KeyCode.Space, Enum.KeyCode.ButtonX)

			-- the parallax image loops from left to right
			parallaxLoopConnection = parallaxTween.Changed:Connect(function()
				if parallaxTween.PlaybackState == Enum.PlaybackState.Completed then
					parallax.Position = UDim2.new(0, 0, 0, 0)
					parallaxTween:Play()
				end
			end)
			parallax.Position = UDim2.new(0, 0, 0, 0)
			parallaxTween:Play()
			-- the borders of the character boxes blink
			borderBlinkConnection = runService.RenderStepped:Connect(function()
				if borderBlinkBusy == false then
					borderBlinkBusy = true
					for _, screenEntry in pairs(screenList:GetChildren()) do
						screenEntry.box.border.Visible = false
					end
					task.wait(0.5)
					for _, screenEntry in pairs(screenList:GetChildren()) do
						screenEntry.box.border.Visible = true
					end
					task.wait(0.5)
					borderBlinkBusy = false
				end
			end)
			-- a "selectionError" child in the character brings the buttons back
			selectionErrorConnection = character.ChildAdded:Connect(function(child)
				if child.Name == "selectionError" then
					buttons.Visible = true
					binds.Visible = true
				end
			end)

			-- survivors pick among the survivors, EXEs among the EXEs
			if not collectionService:HasTag(character, "exe") then
				selectableNames = survivorNames
			else
				selectableNames = exeNames
			end

			setSelectionCharacter("default", Enum.UserInputState.Begin)

			nextClickConnection = nextButton.MouseButton1Click:Connect(function()
				setSelectionCharacter("next", Enum.UserInputState.Begin)
			end)

			-- [PRIORITY FIX] high priority for Next
			contextActionService:BindActionAtPriority("next", setSelectionCharacter, false, 3000, Enum.KeyCode.D, Enum.KeyCode.ButtonR2, Enum.KeyCode.Right)

			previousClickConnection = previousButton.MouseButton1Click:Connect(function()
				setSelectionCharacter("previous", Enum.UserInputState.Begin)
			end)

			-- [PRIORITY FIX] high priority for Previous
			contextActionService:BindActionAtPriority("previous", setSelectionCharacter, false, 3000, Enum.KeyCode.A, Enum.KeyCode.ButtonL2, Enum.KeyCode.Left)

			-- with three or more characters in the list the solo selection ambience is played first
			local currentMapName = enviromentModule.findCurrentMap()

			if #screenList:GetChildren() <= 2 then
				enviromentModule.requestEnviroment(currentMapName, "soloSelection")

				enviromentModule.requestEnviroment(currentMapName, "selection")
			else
				enviromentModule.requestEnviroment(currentMapName, "selection")
			end

			-- the static image cycles through its frames
			local staticCycleBusy = false
			local staticImageIndex = 1
			staticCycleConnection = runService.RenderStepped:Connect(function()
				if staticCycleBusy == false then
					staticCycleBusy = true
					if staticImageIndex + 1 <= #staticImageIds then
						staticImageIndex = staticImageIndex + 1
					else
						staticImageIndex = 1
					end
					staticImage.Image = "rbxassetid://" .. staticImageIds[staticImageIndex]
					task.wait(0.05)
					staticCycleBusy = false
				end
			end)

			for _, morphedPlayer in pairs(collectionService:GetTagged("morphed")) do
				setSelectionDummy(morphedPlayer)
			end
			morphedAddedConnection = collectionService:GetInstanceAddedSignal("morphed"):Connect(function(morphedPlayer)
				setSelectionDummy(morphedPlayer)
				regularSoundEffects.select:Play()
			end)

			return
		else
			selectionIntro.props:ClearAllChildren()
			currentCamera.CameraType = Enum.CameraType.Custom

			contextActionService:UnbindAction("next")
			contextActionService:UnbindAction("previous")
			contextActionService:UnbindAction("select")

			disconnectStuff({
				nextClickConnection,
				previousClickConnection,
				selectClickConnection,
				selectionErrorConnection,
				staticCycleConnection,
				morphedAddedConnection,
				borderBlinkConnection,
				parallaxLoopConnection
			})

			binds.Visible = false

			floorAnimation:Stop()

			return
		end
	end

	-- fade to red with the laugh of the EXE, hide the screen, then bring the HUD back
	local function setSelectionTransition()
		timer.Visible = false

		local currentMapName = enviromentModule.findCurrentMap()

		enviromentModule.requestEnviroment(currentMapName, "mute")

		transition.BackgroundTransparency = 1

		transitionTween = tweenService:Create(transition, transitionTweenInfo, {
			BackgroundTransparency = 0
		})

		transitionTween:Play()

		if #collectionService:GetTagged("sonicexe") > 0 then
			regularSoundEffects.laugh.SoundId = laughSoundIds.sonicexe
		elseif #collectionService:GetTagged("kolossos") > 0 then
			regularSoundEffects.laugh.SoundId = laughSoundIds.kolossos
		elseif #collectionService:GetTagged("tailsdoll") > 0 then
			regularSoundEffects.laugh.SoundId = laughSoundIds.tailsdoll
		end

		regularSoundEffects.laugh:Play()

		task.delay(4, function()
			screen.Visible = false

			transitionTween = tweenService:Create(transition, transitionTweenInfo, {
				BackgroundTransparency = 1
			})

			transitionTween:Play()

			local currentMapName = enviromentModule.findCurrentMap()

			enviromentModule.requestEnviroment(currentMapName, "regular")

			task.delay(3, function()
				healthbarsHud.Visible = true
			end)

			abilitiesHud.Visible = true

			hud.timer.Visible = true

			hud.message.Visible = false

			task.wait(2)

			timer.Visible = true

			selectionHud.Visible = false
		end)
	end

	setButtonFeedback(nextButton)

	setButtonFeedback(previousButton)

	setButtonFeedback(selectButton)

	makeSelectionTimerWork()

	-- shows the screen, sets the selection camera and waits for the "selecting" tag to go away
	local function enableSelectionScreen()
		selectionHud.Visible = true

		screen.Visible = true

		cameraLoop.setCameraLoop(currentCamera, humanoid, screen, selectionIntro, currentMap, runService, tweenService,
			screenEffects)

		-- team 2 (and only team 2) gets camera2; everybody else gets camera1 or camera3
		if collectionService:HasTag(character, "team1") or not collectionService:HasTag(character, "team2") then
			local camerasList = {"camera1", "camera3"}
			local randomCam = camerasList[math.random(1, #camerasList)]

			cameraLoop.setSelectionCamera(randomCam)
		else
			cameraLoop.setSelectionCamera("camera2")
		end

		if gamemode.Value ~= "" then
			gamemodeLabel.Text = gamemode.Value
			gamemodeLabel.shadow.Text = gamemode.Value
			gamemodeLabel.Visible = true
		else
			gamemodeLabel.Visible = false
		end

		local selectingRemovedConnection = nil

		selectingRemovedConnection = collectionService:GetInstanceRemovedSignal("selecting"):Connect(function(player)
			if player == character then
				selectingRemovedConnection:Disconnect()
				selectingRemovedConnection = nil
				setSelectionTransition()
			end
		end)
	end

	selectingAddedConnection = collectionService:GetInstanceAddedSignal("selecting"):Connect(function(player)
		if player == character then
			enableSelectionScreen()
		end
	end)

	if collectionService:HasTag(character, "selecting") then
		enableSelectionScreen()
	end

	screenVisibleConnection = screen:GetPropertyChangedSignal("Visible"):Connect(selection.setSelectionScreenState)

	selection.setSelectionScreenState()

	diedConnection = humanoid.Died:Connect(function()
		floorAnimation:Stop()

		contextActionService:UnbindAction("next")
		contextActionService:UnbindAction("previous")
		contextActionService:UnbindAction("select")

		-- [CRITICAL FIX] disconnect the manual connections that ContextActionService does not clean up
		disconnectStuff({
			nextClickConnection, -- Next click
			previousClickConnection, -- Previous click
			selectClickConnection, -- Select click
			selectionErrorConnection, -- character ChildAdded connection
			staticCycleConnection, -- RenderStepped (static image)
			morphedAddedConnection, -- "morphed" added signal
			borderBlinkConnection, -- RenderStepped (borders)
			parallaxLoopConnection, -- tween completion
			characterAddedConn, -- cleanup of the new connection
			characterRemovedConn -- cleanup of the new connection
		})

		for _, previewDummy in pairs(previewDummies) do
			previewDummy:Destroy()
		end

		table.clear(previewDummies)
	end)
end

return selection
