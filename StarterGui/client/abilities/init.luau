--[[
    ABILITIES · ability framework entry  (client side)

    setAbilities(...) is called once by the client init script with the whole client context.
    It waits until the local character is tagged "morphed", then
      1. builds the per-character HUD slots (createAbility / setupAbilitySlot),
      2. installs the shared mechanics (extras) and the cooldown icon listeners,
      3. hands everything to the abilityBasics router, which wires the character's kit.
    createAbility(abilityName, pcKey, xboxKey, iconName, bindToMouse, customHandler, syncTextToMobile,
                  usableWhile, mobileFlag) returns { pcSlot, mobileSlot }; [1] is the PC slot.

    setAbilities(...) arguments (verified at runtime):
      pos  name                    type          meaning
       1   currentCamera           Camera        abilities only fire while its CameraSubject is the humanoid
       2   localPlayer             Player
       3   character               Model
       4   humanoidRootPart        Part
       5   humanoid                Humanoid
       6   stats                   Folder        PlayerGui.stats (currentActiveDevice, isDead, isDowned)
       7   displayPlayers          Folder        ReplicatedStorage.displayPlayers
       8   abilitiesScript         ModuleScript  this script (handed on to the router)
       9   userInputService        UserInputService
      10   debris                   Debris
      11   runService               RunService
      12   collectionService        CollectionService ("morphed" / "stunned" tags)
      13   tweenService             TweenService
      14   contextActionService     ContextActionService (ability binds, priority 2001)
      15   dataStorage              table         client data module (icons, bind icons, slot positions)
      16   mobileButtons            table         mobileButtons module (createMobileButton)
      17   clientReplication        ModuleScript  secondary/clientReplication folder
      18   abilitiesGui             ScreenGui     hud.abilities (abilitiesScreen.regular / .mobile / .abilityTemplate)
      19   selection                Folder        hud.selection (ability HUD hidden while visible)
      20   intro                    Folder        hud.intro
      21   hud                      Folder        hud
      22   secondaryHud             Folder        hud.secondaryHud
      23   mouse                    Mouse         (Button1 binds)
      24   abilitiesRemote          RemoteEvent   remotes.abilities
      25   hitRegRemote             RemoteEvent   remotes.hitReg
      26   actionsRemote            RemoteEvent   remotes.actions
      27   abilityCooldownsRemote   RemoteEvent   remotes.abilityCooldowns
      28   localStorage             Folder        PlayerGui.localStorage
      29   camera                   table         camera module
      30   animator                 table         animator module
      31   regularSoundEffects      Folder
      32   enviromentSoundEffects   Folder
      33   screenEffects            table         screenEffects module
      34   enviroment               table         enviroment module
      35   currentSound             Instance      current sound folder
      36   particlesStorage         Instance      particle storage
      37   currentMap               Folder        hud.currentMap
      38   lighting                 Lighting
      39   crosshair                table         crosshair module
      40   playerGui                PlayerGui
      41   debugMode                BoolValue     settingsDisplay.debugMode ("round active" shows the HUD)
      42   indicators               Folder        hud.indicators
]]
local abilities = {}

function abilities.setAbilities(currentCamera, localPlayer, character, humanoidRootPart, humanoid, stats, displayPlayers, abilitiesScript, userInputService, debris, runService, collectionService, tweenService, contextActionService, dataStorage, mobileButtons, clientReplication, abilitiesGui, selection, intro, hud, secondaryHud, mouse, abilitiesRemote, hitRegRemote, actionsRemote, abilityCooldownsRemote, localStorage, camera, animator, regularSoundEffects, enviromentSoundEffects, screenEffects, enviroment, currentSound, particlesStorage, currentMap, lighting, crosshair, playerGui, debugMode, indicators)
	local abilitiesScreen = abilitiesGui:WaitForChild("abilitiesScreen")
	local regularFrame = abilitiesScreen:WaitForChild("regular")
	local abilityTemplate = abilitiesScreen:WaitForChild("abilityTemplate")
	local mobileFrame = abilitiesScreen:WaitForChild("mobile")
	local _ = abilitiesScreen:WaitForChild("templateButton")
	local abilityBasicsFolder = script.abilityBasics
	local activeDevice = stats:GetAttribute("currentActiveDevice") -- "computer", "mobile", "xbox"
	local bindPressTweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local abilityBasics = require(abilityBasicsFolder) -- level 2: character router
	local shortcuts = require(script.shortcuts)
	local extras = require(script.extras)
	local gamepadButtons = {
		"ButtonR1",
		"ButtonR2",
		"ButtonL1",
		"ButtonL2"
	}

	-- declared before the connection so the handler can disconnect itself
	local morphedConnection
	morphedConnection = collectionService:GetInstanceAddedSignal("morphed"):Connect(function(instance)
		if instance == character then
			local characterClass = dataStorage.findCurrentCharacter(character, collectionService)
			local playerFolder = displayPlayers:FindFirstChild(character.Name) -- the player's folder in displayPlayers

			-- [DANTE] PursuitCore's proxy rigs (Dante) do not carry the TD dummy folders
			-- (arm1/arm2/head/torso): these WaitForChild calls hung FOREVER with Dante and
			-- createAbility was never defined (same class of hang as S42 in playerSounds).
			-- He only has leg1/leg2 (S42 compatibility). Every other character keeps its
			-- original waits untouched.
			local bodyParts
			-- [THE KIT · S74] same class of proxy rig (TheKitRig): same branch, no dummy folders either.
			if characterClass == "dante" or collectionService:HasTag(character, "dante") or character:FindFirstChild("DanteRig") ~= nil
				or characterClass == "thekit" or collectionService:HasTag(character, "thekit") or character:FindFirstChild("TheKitRig") ~= nil then
				bodyParts = {
					arm1 = nil,
					arm2 = nil,
					leg1 = character:WaitForChild("leg1"),
					leg2 = character:WaitForChild("leg2"),
					head = nil,
					torso = nil
				}
			else
				bodyParts = {
					arm1 = character:WaitForChild("arm1"),
					arm2 = character:WaitForChild("arm2"),
					leg1 = character:WaitForChild("leg1"),
					leg2 = character:WaitForChild("leg2"),
					head = character:WaitForChild("head"),
					torso = character:WaitForChild("torso")
				}
			end

			morphedConnection:Disconnect()
			morphedConnection = nil

			if debugMode.Value == true then
				abilitiesGui.Visible = true -- show the HUD while the round is active
			end

			-- Unused helper kept from the original build (never called).
			local function _()
				local escapedConnection = nil
				escapedConnection = playerFolder.ChildAdded:Connect(function(child)
					if child.Name == "escaped" then
						escapedConnection:Disconnect()
						escapedConnection = nil
						abilitiesGui.Visible = false
					end
				end)
			end

			-- hide the ability HUD as soon as the player escapes (folder may not exist yet)
			if playerFolder ~= nil then
				-- declared before the connection so the handler can disconnect itself
				local escapedConnection
				escapedConnection = playerFolder.ChildAdded:Connect(function(child)
					if child.Name == "escaped" then
						escapedConnection:Disconnect()
						escapedConnection = nil
						abilitiesGui.Visible = false
					end
				end)
			else
				local playerFolderConnection
				playerFolderConnection = displayPlayers.ChildAdded:Connect(function(child)
					if child.Name == localPlayer.Name then
						playerFolderConnection:Disconnect()
						playerFolderConnection = nil
						playerFolder = child
						local escapedConnection
						escapedConnection = playerFolder.ChildAdded:Connect(function(escaped)
							if escaped.Name == "escaped" then
								escapedConnection:Disconnect()
								escapedConnection = nil
								abilitiesGui.Visible = false
							end
						end)
					end
				end)
			end

			extras.setExtras(character, humanoid, stats, displayPlayers, require(script), dataStorage, animator, shortcuts, mobileButtons, contextActionService, collectionService, tweenService, abilitiesScreen, abilitiesRemote, secondaryHud)
			extras.setMinionAttackAbility()
			extras.setSlashBleedout()
			extras.checkForFrameVisibility()

			-- abilityName is the slot's key: bind action name, HUD text and the kit module / function name
			function abilities.createAbility(abilityName, pcKey, xboxKey, iconName, bindToMouse, customHandler, syncTextToMobile, usableWhile, mobileFlag)
				local playerDisplayFolder = displayPlayers:WaitForChild(localPlayer.Name) -- the local player's display folder
				local _ = playerDisplayFolder:WaitForChild("cooldowns")
				local deviceKey = pcKey -- the key of the active device (changes with the device)
				local playstationBindLabel = userInputService:GetStringForKeyCode(xboxKey)
				local bindIconName = deviceKey -- the name looked up in the bind icons
				local pcSlot = abilityTemplate:Clone() -- PC UI
				local icon = pcSlot.icon
				local chargingFrame = pcSlot.charging
				local cooldownFrame = pcSlot.cooldown
				local currentCooldownLabel = cooldownFrame.currentCooldown
				local bind = pcSlot.bind
				local dualBind = pcSlot.dualBind
				local abilityTextLabel = pcSlot.abilityText
				local abilityNameLabel = pcSlot.abilityName

				-- [MOBILE FIX] count the Frames (not the ImageButtons) so the button index is right
				local mobileVisibleCount = 0
				for _, child in ipairs(mobileFrame:GetChildren()) do
					if child:IsA("Frame") and child.Name ~= "templateButton" and not child:GetAttribute("IsDummy") then
						mobileVisibleCount = mobileVisibleCount + 1
					end
				end

				local mobileSlot = mobileButtons.createMobileButton(abilityName, iconName, tostring("button" .. (mobileVisibleCount + 1)), true, mobileFrame, true, mobileFlag)
				local mobileChargingFrame = mobileSlot.charging
				local mobileCooldownFrame = mobileSlot.cooldown
				local mobileCooldownLabel = mobileCooldownFrame.currentCooldown
				local mobileButtonImage = mobileSlot.button
				local mobileMessage = mobileButtonImage.message

				local deviceChangedConnection = nil
				local textSyncConnection = nil
				local visibleSyncConnection = nil
				local colorSyncConnection = nil
				local cooldownSyncConnection = nil
				local diedConnection = nil
				local destroyingConnection = nil
				local bindPressTween = nil

				-- bind icon of the active device + which slot set (PC / mobile) is shown
				local function updateBindIcon()
					if activeDevice == "computer" then
						deviceKey = pcKey
						bindIconName = deviceKey
					elseif activeDevice == "xbox" then
						deviceKey = xboxKey
						if table.find(gamepadButtons, (tostring(deviceKey))) == nil then
							bindIconName = deviceKey
						else
							local xboxLabel = "Button"
							if tostring(deviceKey) == "ButtonL1" then
								xboxLabel = "ButtonLB"
							elseif tostring(deviceKey) == "ButtonL2" then
								xboxLabel = "ButtonLT"
							elseif tostring(deviceKey) == "ButtonR1" then
								xboxLabel = "ButtonRB"
							elseif tostring(deviceKey) == "ButtonR2" then
								xboxLabel = "ButtonRT"
							end
							bindIconName = xboxLabel
						end
					elseif activeDevice == "playstation" then
						deviceKey = playstationBindLabel
						bindIconName = deviceKey
					end
					if activeDevice == "mobile" then
						abilitiesScreen.mobile.Visible = true
						abilitiesScreen.regular.Visible = false
					else
						abilitiesScreen.regular.Visible = true
						abilitiesScreen.mobile.Visible = false
					end
					bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", bindIconName)
				end

				deviceChangedConnection = stats:GetAttributeChangedSignal("currentActiveDevice"):Connect(function()
					activeDevice = stats:GetAttribute("currentActiveDevice")
					updateBindIcon()
				end)
				updateBindIcon()

				pcSlot.Name = abilityName
				bind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", bindIconName)
				pcSlot.blood.Rotation = math.random(0, 360)
				mobileSlot.abilityName.Visible = true
				mobileSlot.abilityName.Text = string.upper(abilityName)
				pcSlot.Visible = true
				abilityNameLabel.Text = abilityName
				pcSlot.Parent = regularFrame

				-- [PC POSITION FIX] count after parenting; the template itself is skipped
				local regularVisibleCount = 0
				for _, child in ipairs(regularFrame:GetChildren()) do
					if child:IsA("Frame") and child.Name ~= "abilityTemplate" and not child:GetAttribute("IsDummy") then
						regularVisibleCount = regularVisibleCount + 1
					end
				end
				pcSlot.Size = dataStorage.requestAsset("abilityPositions", regularVisibleCount, 1)
				pcSlot.Position = dataStorage.requestAsset("abilityPositions", regularVisibleCount, 2)
				icon.Image = "rbxassetid://" .. dataStorage.requestAsset("abilityIcons", iconName)

				-- keep the mobile button in sync with the PC slot
				if syncTextToMobile == true then
					textSyncConnection = abilityTextLabel:GetPropertyChangedSignal("Text"):Connect(function()
						mobileMessage.Text = abilityTextLabel.Text
					end)
				end

				visibleSyncConnection = pcSlot:GetPropertyChangedSignal("Visible"):Connect(function()
					mobileSlot.Visible = pcSlot.Visible
				end)
				colorSyncConnection = icon:GetPropertyChangedSignal("ImageColor3"):Connect(function()
					mobileButtonImage.ImageColor3 = icon.ImageColor3
				end)
				chargingFrame:GetPropertyChangedSignal("Visible"):Connect(function()
					if chargingFrame.Visible == true then
						mobileChargingFrame.Visible = true
						mobileChargingFrame.text.Text = chargingFrame.text.Text
						local chargingTextConnection = nil
						local chargingHiddenConnection = nil
						chargingTextConnection = chargingFrame.text:GetPropertyChangedSignal("Text"):Connect(function()
							mobileChargingFrame.text.Text = chargingFrame.text.Text
						end)
						chargingHiddenConnection = chargingFrame:GetPropertyChangedSignal("Visible"):Connect(function()
							-- own alias of the same frame: the linter must not carry the outer "Visible == true" result in here
							local frame = chargingFrame
							if frame.Visible == false then
								mobileChargingFrame.Visible = false
								chargingTextConnection:Disconnect()
								chargingTextConnection = nil
								chargingHiddenConnection:Disconnect()
								chargingHiddenConnection = nil
							end
						end)
						return
					else
						mobileChargingFrame.Visible = false
						return
					end
				end)
				cooldownSyncConnection = cooldownFrame:GetPropertyChangedSignal("Visible"):Connect(function()
					if cooldownFrame.Visible == true then
						mobileCooldownFrame.Visible = true
						mobileCooldownLabel.Text = currentCooldownLabel.Text
						local cooldownTextConnection = nil
						local cooldownHiddenConnection = nil
						cooldownTextConnection = currentCooldownLabel:GetPropertyChangedSignal("Text"):Connect(function()
							mobileCooldownLabel.Text = currentCooldownLabel.Text
						end)
						cooldownHiddenConnection = cooldownFrame:GetPropertyChangedSignal("Visible"):Connect(function()
							-- own alias of the same frame: the linter must not carry the outer "Visible == true" result in here
							local frame = cooldownFrame
							if frame.Visible == false then
								mobileCooldownFrame.Visible = false
								cooldownTextConnection:Disconnect()
								cooldownTextConnection = nil
								cooldownHiddenConnection:Disconnect()
								cooldownHiddenConnection = nil
							end
						end)
					end
				end)

				-- the slot's input handler: bound to the ability name and called by the mouse / mobile buttons
				local function slotInputHandler(actionName, state)
					if actionName == abilityName
						and abilitiesGui.Visible == true
						and (state == Enum.UserInputState.Begin or state == Enum.UserInputState.End)
						and currentCamera.CameraSubject == humanoid then

						local mappedClass = characterClass
						if mappedClass == "amyrosefrontier" or mappedClass == "maria" or mappedClass == "amyspectr" then
							mappedClass = "amy"
						elseif mappedClass == "sallytrue" or mappedClass == "sallyspect" then
							mappedClass = "sally"
						elseif mappedClass == "fiona" then
							mappedClass = "rouge"
						elseif mappedClass == "whisper" then
							mappedClass = "silver"
						elseif mappedClass == "tangle" then
							mappedClass = "silver"
						elseif mappedClass == "lilac" then
							mappedClass = "shadow"
						end

						local kitFolder = abilityBasicsFolder:FindFirstChild(mappedClass)
						local usableWhileGrabbed = usableWhile -- same value under a second name: keeps the linter from narrowing usableWhile to "stunned"
						if stats:GetAttribute("isDead") == false
							and stats:GetAttribute("isDowned") == false
							and (not collectionService:HasTag(character, "stunned") or usableWhile == "stunned")
							and pcSlot:GetAttribute("enabled") == true
							and selection.Visible == false
							and intro.Visible == false
							and (playerDisplayFolder ~= nil and playerDisplayFolder:FindFirstChild("grabbed") == nil or playerDisplayFolder == nil or usableWhileGrabbed == "grabbed")
							and (playerDisplayFolder ~= nil and playerDisplayFolder:FindFirstChild("escaped") == nil or playerDisplayFolder == nil) then

							-- no native module for this slot: a custom loadout spell handles it
							if not kitFolder or not kitFolder:FindFirstChild(abilityName) then
								if _G.CastCustomLoadoutSpell then
									_G.CastCustomLoadoutSpell(abilityName, state)
								end
								return
							end
							if customHandler == nil then
								-- native ability: the module must export <ability name>(state)
								local abilityModule = require(kitFolder[abilityName])
								if abilityModule and type(abilityModule[abilityName]) == "function" then
									abilityModule[abilityName](state)
								elseif abilityModule then
									-- [FIX SALLY] diagnosis: the native module loaded but its activation
									-- function does not exist (incomplete wiring by setXVariables).
									-- This used to fail silently and the native abilities "did not work".
									warn("[Abilities] Nativa sin cablear: " .. tostring(abilityName))
								end
							elseif customHandler ~= nil and customHandler ~= "empty" then
								customHandler(actionName, state)
							end
						end

						-- press feedback on the bind icon (the dual bind icon wins when shown)
						local pressedBind = bind
						if dualBind.Visible == true then
							pressedBind = dualBind
						end
						if state == Enum.UserInputState.Begin then
							bindPressTween = tweenService:Create(pressedBind, bindPressTweenInfo, {
								Size = UDim2.new(0.49, 0, 0.5, 0),
								Position = UDim2.new(0.27, 0, 0.9, 0)
							})
						elseif state == Enum.UserInputState.End then
							bindPressTween = tweenService:Create(pressedBind, bindPressTweenInfo, {
								Size = UDim2.new(0.32, 0, 0.33, 0),
								Position = UDim2.new(0.35, 0, 1, 0)
							})
						end
						bindPressTween:Play()
					end
				end

				-- dual bind: the mouse button 1 triggers the ability as well
				if bindToMouse == true and userInputService.KeyboardEnabled then
					mouse.Button1Down:Connect(function()
						if not userInputService.TouchEnabled then
							slotInputHandler(abilityName, Enum.UserInputState.Begin)
						end
					end)
					mouse.Button1Up:Connect(function()
						if not userInputService.TouchEnabled then
							slotInputHandler(abilityName, Enum.UserInputState.End)
						end
					end)
					bind.Visible = false
					dualBind.Visible = true
					dualBind.firstBind.Image = "rbxassetid://" .. dataStorage.requestAsset("bindIcons", pcKey)
				end

				mobileSlot.button.MouseButton1Down:Connect(function()
					slotInputHandler(abilityName, Enum.UserInputState.Begin)
				end)
				mobileSlot.button.MouseButton1Up:Connect(function()
					slotInputHandler(abilityName, Enum.UserInputState.End)
				end)

				contextActionService:BindActionAtPriority(abilityName, slotInputHandler, false, 2001, Enum.KeyCode[pcKey], Enum.KeyCode[xboxKey])

				diedConnection = humanoid.Died:Connect(function()
					if diedConnection then
					diedConnection:Disconnect()
					diedConnection = nil
				end
					if pcSlot then pcSlot:Destroy() end
				end)

				destroyingConnection = pcSlot.Destroying:Connect(function()
					contextActionService:UnbindAction(abilityName)
					if destroyingConnection then
					destroyingConnection:Disconnect()
					destroyingConnection = nil
				end
					if mobileSlot then mobileSlot:Destroy() end
					bindPressTween = nil
					if textSyncConnection then
					textSyncConnection:Disconnect()
					textSyncConnection = nil
				end
					if visibleSyncConnection then
					visibleSyncConnection:Disconnect()
				end
					if colorSyncConnection then
					colorSyncConnection:Disconnect()
					colorSyncConnection = nil
				end
					if cooldownSyncConnection then
					cooldownSyncConnection:Disconnect()
					cooldownSyncConnection = nil
				end
					if deviceChangedConnection then
					deviceChangedConnection:Disconnect()
					deviceChangedConnection = nil
				end
				end)
				return {
					pcSlot,
					mobileSlot
				}
			end

			-- cloud loadout (custom loadout spells), fetched once per morph
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			local remotesFolder = ReplicatedStorage:WaitForChild("remotes")
			local getConfigFunc = remotesFolder:WaitForChild("GetGUIConfigs", 5)

			local cloudData = {}
			if getConfigFunc then
				pcall(function()
					cloudData = getConfigFunc:InvokeServer() or {}
				end)
			end
			abilities.cloudData = cloudData

			local SKILL_ICONS_MAP = {
				speedBoost = "creamSpeedBoost",
				overheal = "creamOverheal",
				shield = "sallyShield",
				shieldShare = "sallyShieldShare",
				switchShields = "sallyShieldSwitch",
				punch = "knucklesPunch",
				block = "knucklesBlock",
				zapper = "eggmanZapper",
				jetpack = "eggmanJetpack",
				turret = "eggmanTurret",
				sensors = "rougeSensors",
				slide = "rougeSlide",
				flashbang = "rougeFlashbang",
				remoteTrap = "rougeRemoteTrap",
				grapple = "metalsonicGrapple",
				push = "metalsonicPush",
				selfDestruct = "metalSonicSelfDestruct",
				orb = "silverOrb",
				barrier = "silverBarrier",
				speedRadius = "silverSpeedRadius",
				fireTornado = "blazeFireTornado",
				heatWave = "blazeHeatWave",
				dropDash = "sonicDropDash",
				peelOut = "sonicPeelOut",
				grab = "vanillaGrab",
				armCannon = "tailsArmCannon",
				homingAttack = "shadowHomingAttack",
				fly = "tailsFly",
				ringBlade = "knucklesPunch",
			}

			-- placeholder mobile button (tagged IsDummy) so the mobile layout keeps the slot's position
			local function createFakeMobileButton(name)
				local frame = Instance.new("Frame")
				frame.Name = name
				frame.Visible = false
				frame:SetAttribute("IsDummy", true)
				frame.Parent = mobileFrame

				local disabled = Instance.new("Frame")
				disabled.Name = "disabled"
				disabled.Parent = frame

				local btn = Instance.new("TextButton")
				btn.Name = "button"
				btn.Parent = frame

				local msg = Instance.new("TextLabel")
				msg.Name = "message"
				msg.Parent = btn

				local chg = Instance.new("Frame")
				chg.Name = "charging"
				chg.Parent = frame
				local txt = Instance.new("TextLabel")
				txt.Name = "text"
				txt.Parent = chg

				local cd = Instance.new("Frame")
				cd.Name = "cooldown"
				cd.Parent = frame
				local cur = Instance.new("TextLabel")
				cur.Name = "currentCooldown"
				cur.Parent = cd

				local bld = Instance.new("ImageLabel")
				bld.Name = "blood"
				bld.Parent = frame

				return frame
			end

			-- One loadout slot: the native ability, a filler ("dummy") slot, or a custom loadout spell.
			function abilities.setupAbilitySlot(charName, slotKey, defaultName, keybindPC, keybindXbox, defaultIcon, isDualBind)
				local equipName = cloudData["Loadout_" .. charName .. "_" .. slotKey] or "Nativa"

				if equipName == "Nativa" then
					if string.find(defaultName, "dummy") then
						-- filler slot: a disabled dummy with the safe structure, tagged IsDummy
						local dummy = abilityTemplate:Clone()
						dummy.Name = defaultName
						dummy.Visible = false
						dummy:SetAttribute("enabled", false)
						dummy:SetAttribute("IsDummy", true)
						dummy.Parent = regularFrame

						createFakeMobileButton(defaultName)
					else
						-- the original ability: create it fully
						abilities.createAbility(defaultName, keybindPC, keybindXbox, defaultIcon, isDualBind or false, nil, true)
					end
				else
					local matchedIcon = SKILL_ICONS_MAP[equipName] or equipName
					if not dataStorage.requestAsset("abilityIcons", matchedIcon) then
						matchedIcon = defaultIcon
					end

					abilities.createAbility(equipName, keybindPC, keybindXbox, matchedIcon, false, function(actionName, inputState)
						if _G.CastCustomLoadoutSpell then
							_G.CastCustomLoadoutSpell(equipName, inputState)
						end
					end, true)

					if not string.find(defaultName, "dummy") then
						-- keep the native scripts from yielding forever when the ability was replaced
						local dummy = abilityTemplate:Clone()
						dummy.Name = defaultName
						dummy.Visible = false
						dummy:SetAttribute("enabled", false)
						dummy:SetAttribute("IsDummy", true)
						dummy.Parent = regularFrame

						createFakeMobileButton(defaultName)
					end
				end
			end

			local COOLDOWN_TO_ABILITY = {
				creamSpeedBoostCooldown = "speedBoost",
				creamOverhealCooldown = "overheal",
				sallyShieldCooldown = "shield",
				sallyShieldShareCooldown = "shieldShare",
				sallySwitchShieldsCooldown = "switchShields",
				knucklesPunchCooldown = "punch",
				knucklesBlockCooldown = "block",
				eggmanZapperCooldown = "zapper",
				eggmanJetpackCooldown = "jetpack",
				eggmanTurretCooldown = "turret",
				rougeSensorCooldown = "sensors",
				rougeSlideCooldown = "slide",
				rougeFlashbangCooldown = "flashbang",
				rougeRemoteTrapCooldown = "remoteTrap",
				metalsonicGrappleCooldown = "grapple",
				metalsonicPushCooldown = "push",
				metalsonicSelfDestructCooldown = "selfDestruct",
				silverOrbCooldown = "orb",
				silverBarrierCooldown = "barrier",
				silverSpeedRadiusCooldown = "speedRadius",
				blazeFireTornadoCooldown = "fireTornado",
				blazeHeatWaveCooldown = "heatWave",
				sonicDropDashCooldown = "dropDash",
				sonicPeelOutCooldown = "peelOut",
				vanillaGrabCooldown = "grab",
				tailsArmCannonCooldown = "armCannon",
				shadowHomingAttackCooldown = "homingAttack",
				tailsdollFlyCooldown = "fly",
				amyHammerAttackCooldown = "hammerAttack",
				amyHammerSpinCooldown = "hammerSpin",
				amyHammerThrowCooldown = "hammerThrow",
				amyBoostCooldown = "amyBoost",
				lilacCaosSpearCooldown = "caosSpear",
				lilacCaosBlastCooldown = "caosBlast",
				thiefSlashCounterCooldown = "slashCounter",
				sallyRingBladeCooldown = "ringBlade",
				thiefSpinSlashCooldown = "spinSlash",
				thiefGrandSlamCooldown = "grandSlam",
				-- [DANTE]
				danteQuickSwingCooldown = "quickSwing",
				danteWingbeatCooldown = "wingbeat",
				-- [THE KIT · S74]
				thekitPistolCooldown = "pistol",
				thekitChargeUpCooldown = "chargeUp",
				-- [THE KIT · S76]
				thekitSaveCooldown = "save"
			}
			local playerDisplayFolder = displayPlayers:WaitForChild(localPlayer.Name)
			local cooldownsFolder = playerDisplayFolder:WaitForChild("cooldowns")

			-- a cooldown value appearing in the scoreboard folder tints the matching slot red
			cooldownsFolder.ChildAdded:Connect(function(cooldownValue)
				if cooldownValue:IsA("NumberValue") then
					local cleanName = COOLDOWN_TO_ABILITY[cooldownValue.Name] or cooldownValue.Name

					local btn = regularFrame:FindFirstChild(cleanName)
					if btn and btn:IsA("Frame") then
						local icon = btn:FindFirstChild("icon")
						local cooldown = btn:FindFirstChild("cooldown")
						local currentCooldown = cooldown and cooldown:FindFirstChild("currentCooldown")
						local blood = btn:FindFirstChild("blood")

						if cooldown and currentCooldown and icon then
							cooldown.Visible = true
							icon.ImageColor3 = Color3.fromRGB(255, 0, 0)
							if blood then
								blood.ImageColor3 = Color3.fromRGB(255, 0, 0)
							end

							local tween = tweenService:Create(icon, TweenInfo.new(cooldownValue.Value, Enum.EasingStyle.Linear), {
								ImageColor3 = Color3.fromRGB(255, 255, 255)
							})
							tween:Play()

							local changeConn = cooldownValue:GetPropertyChangedSignal("Value"):Connect(function()
								currentCooldown.Text = tostring(math.ceil(cooldownValue.Value))
							end)

							local destConn
							destConn = cooldownValue.Destroying:Connect(function()
								if changeConn then
								changeConn:Disconnect()
								changeConn = nil
							end
								if destConn then
								destConn:Disconnect()
								destConn = nil
							end
								cooldown.Visible = false
								icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
								if blood then
								blood.ImageColor3 = Color3.fromRGB(0, 0, 0)
							end
							end)
						end
					end
				end
			end)

			-- the slot layout of every character
			if characterClass == "sonicexe" then
				abilities.createAbility("attack", "F", "ButtonR2", "sonicExeAttack", true, nil, true)
				abilities.createAbility("teleport", "X", "ButtonB", "sonicExeTeleport", false, nil, true)
				abilities.createAbility("invisibility", "E", "ButtonX", "sonicExeInvisibility", false, nil, true)
				abilities.createAbility("chargeChoke", "Q", "ButtonY", "sonicExeChargeChoke", false, nil, true)
				abilities.createAbility("decoy", "C", "ButtonL1", "sonicExeDecoy", false, nil, true)
				abilities.createAbility("spindash", "R", "ButtonR1", "sonicExeSpindash", false, nil, true)

			elseif characterClass == "kolossos" then
				abilities.createAbility("attack", "F", "ButtonR2", "sonicExeAttack", true, nil, true)
				abilities.createAbility("grab", "X", "ButtonR1", "kolossosGrab", false, nil, true)
				abilities.createAbility("charge", "E", "ButtonX", "kolossosCharge", false, nil, true)
				abilities.createAbility("laugh", "Q", "ButtonY", "sonicExeLaugh", false, nil, true)
				abilities.createAbility("block", "C", "ButtonL1", "knucklesBlock", false, nil, true, "stunned")
				abilities.createAbility("indicator", "R", "ButtonB", "kolossosIndicator", false, nil, true)

			elseif characterClass == "tailsdoll" then
				abilities.createAbility("attack", "F", "ButtonR2", "sonicExeAttack", true, nil, true)
				abilities.createAbility("fly", "E", "ButtonX", "tailsDollFly", false, nil, true)
				abilities.createAbility("indicator", "R", "ButtonB", "kolossosIndicator", false, nil, true)
				-- [TD-TORTURE] the laugh slot (Q) is now Mental Torture. To restore the laugh:
				-- abilities.createAbility("laugh", "Q", "ButtonY", "sonicExeLaugh", false, nil, true)
				abilities.createAbility("torture", "Q", "ButtonY", "sonicExeLaugh", false, nil, true)
				abilities.createAbility("trap", "C", "ButtonL1", "tailsDollTrap", false, nil, true, "stunned")
				abilities.createAbility("slash", "X", "ButtonR1", "tailsDollSlash", false, nil, true)

			elseif characterClass == "tails" then
				abilities.createAbility("armCannon", "F", "ButtonR2", "tailsArmCannon", false, nil, true)
				abilities.createAbility("glide", "E", "ButtonX", "tailsGlide", false, nil, true)

			elseif characterClass == "knuckles" then
				abilities.setupAbilitySlot("knuckles", "Slot1", "punch", "F", "ButtonR2", "knucklesPunch")
				abilities.setupAbilitySlot("knuckles", "Slot2", "block", "E", "ButtonX", "knucklesBlock")
				abilities.setupAbilitySlot("knuckles", "Slot3", "dummy3", "Q", "ButtonB", "knucklesPunch")
				abilities.setupAbilitySlot("knuckles", "Slot4", "dummy4", "C", "ButtonL1", "knucklesPunch")

			elseif characterClass == "eggman" then
				abilities.setupAbilitySlot("eggman", "Slot1", "zapper", "F", "ButtonR2", "eggmanZapper")
				abilities.setupAbilitySlot("eggman", "Slot2", "jetpack", "E", "ButtonX", "eggmanJetpack")
				abilities.createAbility("turret", "Q", "ButtonB", "eggmanTurret", false, nil, true)

			elseif characterClass == "amylegacy" then
				-- [AMY LEGACY TD 1.0] hammer punch (F) + Amy speed (C), inherited from Amy at the
				-- owner's request. Spin (E) removed, throw (Q) not designed yet. To bring one back:
				-- create its button here again + its slot in dataStorage
				-- (amylegacyHammerSpin / Throw / ThrowLoop).
				abilities.createAbility("hammerAttack", "F", "ButtonR2", "amyHammerAttack", false, nil, true)
				abilities.createAbility("amyBoost", "C", "ButtonL1", "amySpeedBoost", false, nil, true)
			elseif characterClass == "amy" or characterClass == "amyrosefrontier" or characterClass == "amyspectr" then
				local _actualCharKey = "amy" -- unused in the original build as well (the sally branch uses its own)
				abilities.createAbility("hammerSpin", "E", "ButtonX", "amyHammerSpin", false, nil, true)
				abilities.createAbility("hammerAttack", "F", "ButtonR2", "amyHammerAttack", false, nil, true)
				abilities.createAbility("hammerThrow", "Q", "ButtonB", "amyHammerThrow", false, nil, true)
				abilities.createAbility("amyBoost", "C", "ButtonL1", "amySpeedBoost", false, nil, true)

			elseif characterClass == "cream" then
				abilities.setupAbilitySlot("cream", "Slot1", "speedBoost", "F", "ButtonR2", "creamSpeedBoost")
				abilities.setupAbilitySlot("cream", "Slot2", "overheal", "E", "ButtonX", "creamOverheal")
				abilities.setupAbilitySlot("cream", "Slot3", "dummy3", "Q", "ButtonB", "creamSpeedBoost")
				abilities.setupAbilitySlot("cream", "Slot4", "dummy4", "C", "ButtonL1", "creamSpeedBoost")

			elseif characterClass == "sally" or characterClass == "sallytrue" or characterClass == "sallyspect" then
				-- [SALLY SPECTER FIX] the tactical slots read the loadout keys of the REAL class. The
				-- loadout menu (CharacterLoadoutGUI) saves Loadout_sallyspect_Slot3 / Slot4, but this
				-- branch always read Loadout_sally_Slot3 / Slot4, so whatever was equipped on Sally
				-- Specter's [C] / [X] was ignored and the slots fell back to sensors / slide.
				-- sallytrue has no menu entry of its own: it keeps Sally's keys as before.
				local actualCharKey = (characterClass == "sallyspect") and "sallyspect" or "sally"
				-- Shield (F), Switch Shield (E) and Share Shield (Q) are purely NATIVE abilities
				abilities.createAbility("shield", "F", "ButtonR2", "sallyShield", false, nil, true)
				abilities.createAbility("switchShields", "E", "ButtonB", "sallyShieldSwitch", false, nil, true)
				abilities.createAbility("shieldShare", "Q", "ButtonR1", "sallyShieldShare", false, nil, true)

				-- "ButtonLB" replaced by "ButtonL1" to fix the base game's typo
				abilities.setupAbilitySlot(actualCharKey, "Slot3", "sensors", "C", "ButtonL1", "rougeSensors")
				abilities.setupAbilitySlot(actualCharKey, "Slot4", "slide", "X", "ButtonX", "rougeSlide")

			elseif characterClass == "shadow" then
				abilities.setupAbilitySlot("shadow", "Slot1", "boost", "F", "ButtonX", "shadowBoost")
				abilities.setupAbilitySlot("shadow", "Slot2", "homingAttack", "E", "ButtonR1", "shadowHomingAttack")

			elseif characterClass == "rouge" then
				abilities.setupAbilitySlot("rouge", "Slot1", "sensors", "F", "ButtonR2", "rougeSensors")
				abilities.setupAbilitySlot("rouge", "Slot2", "slide", "E", "ButtonR1", "rougeSlide")
				abilities.setupAbilitySlot("rouge", "Slot3", "flashbang", "Q", "ButtonB", "rougeFlashbang")
				abilities.setupAbilitySlot("rouge", "Slot4", "remoteTrap", "X", "ButtonX", "rougeRemoteTrap")

			elseif characterClass == "metalsonic" then
				abilities.setupAbilitySlot("metalsonic", "Slot1", "grapple", "F", "ButtonR2", "metalsonicGrapple")
				abilities.setupAbilitySlot("metalsonic", "Slot2", "push", "E", "ButtonX", "metalsonicPush")
				abilities.createAbility("selfDestruct", "Q", "ButtonB", "metalSonicSelfDestruct", false, nil, true)
				abilities.setupAbilitySlot("metalsonic", "Slot3", "dummy3", "C", "ButtonL1", "metalsonicGrapple")
				abilities.setupAbilitySlot("metalsonic", "Slot4", "dummy4", "X", "ButtonR1", "metalsonicGrapple")

			elseif characterClass == "sonic" then
				abilities.setupAbilitySlot("sonic", "Slot1", "dropDash", "F", "ButtonR2", "amyDropDash")
				abilities.setupAbilitySlot("sonic", "Slot2", "peelOut", "E", "ButtonX", "shadowBoost", false)

			elseif characterClass == "vanilla" then
				local equip1 = cloudData["Loadout_vanilla_Slot1"] or "Nativa"
				if equip1 == "Nativa" then
					abilities.createAbility("grab", "F", "ButtonR2", "vanillaGrab", false, nil, true)
				else
					abilities.setupAbilitySlot("vanilla", "Slot1", "grab", "F", "ButtonR2", "vanillaGrab")
				end

				abilities.setupAbilitySlot("vanilla", "Slot2", "dummy2", "E", "ButtonX", "vanillaGrab")
				abilities.setupAbilitySlot("vanilla", "Slot3", "dummy3", "Q", "ButtonB", "vanillaGrab")
				abilities.setupAbilitySlot("vanilla", "Slot4", "dummy4", "C", "ButtonL1", "vanillaGrab")
				abilities.setupAbilitySlot("vanilla", "Slot5", "dummy5", "X", "ButtonR1", "vanillaGrab")

			elseif characterClass == "fiona" then
				-- [FIONA] custom ability system (no native abilities)
				abilities.setupAbilitySlot("fiona", "Slot1", "dummy1", "F", "ButtonR2", "rougeSensors")
				abilities.setupAbilitySlot("fiona", "Slot2", "dummy2", "E", "ButtonX", "rougeSlide")
				abilities.setupAbilitySlot("fiona", "Slot3", "dummy3", "Q", "ButtonB", "rougeFlashbang")
				abilities.setupAbilitySlot("fiona", "Slot4", "dummy4", "X", "ButtonR1", "rougeRemoteTrap")

			elseif characterClass == "maria" then
				-- [MARIA] custom ability system - 4 slots (no hammer)
				abilities.setupAbilitySlot("maria", "Slot1", "placeholder1", "F", "ButtonR2", "mariaAbility1")
				abilities.setupAbilitySlot("maria", "Slot2", "placeholder2", "E", "ButtonX", "mariaAbility2")
				abilities.setupAbilitySlot("maria", "Slot3", "placeholder3", "Q", "ButtonB", "mariaAbility3")
				abilities.setupAbilitySlot("maria", "Slot4", "placeholder4", "C", "ButtonL1", "mariaAbility4")

			elseif characterClass == "whisper" then
				-- [WHISPER] custom ability system - 4 slots (based on Silver)
				abilities.setupAbilitySlot("whisper", "Slot1", "placeholder1", "F", "ButtonR2", "whisperAbility1")
				abilities.setupAbilitySlot("whisper", "Slot2", "placeholder2", "E", "ButtonX", "whisperAbility2")
				abilities.setupAbilitySlot("whisper", "Slot3", "placeholder3", "Q", "ButtonB", "whisperAbility3")
				abilities.setupAbilitySlot("whisper", "Slot4", "placeholder4", "C", "ButtonL1", "whisperAbility4")

			elseif characterClass == "tangle" then
				-- [TANGLE] custom ability system - 4 slots (based on Silver)
				abilities.setupAbilitySlot("tangle", "Slot1", "placeholder1", "F", "ButtonR2", "tangleAbility1")
				abilities.setupAbilitySlot("tangle", "Slot2", "placeholder2", "E", "ButtonX", "tangleAbility2")
				abilities.setupAbilitySlot("tangle", "Slot3", "placeholder3", "Q", "ButtonB", "tangleAbility3")
				abilities.setupAbilitySlot("tangle", "Slot4", "placeholder4", "C", "ButtonL1", "tangleAbility4")

			elseif characterClass == "silver" then
				abilities.setupAbilitySlot("silver", "Slot1", "speedRadius", "F", "ButtonX", "silverSpeedRadius")
				abilities.setupAbilitySlot("silver", "Slot2", "orb", "E", "ButtonR2", "silverOrb")
				abilities.createAbility("barrier", "Q", "ButtonR1", "silverBarrier", false, nil, true)

			elseif characterClass == "lilac" then
				abilities.setupAbilitySlot("lilac", "Slot1", "boost", "F", "ButtonX", "shadowBoost")
				abilities.setupAbilitySlot("lilac", "Slot2", "homingAttack", "E", "ButtonR1", "shadowHomingAttack")
				abilities.setupAbilitySlot("lilac", "Slot3", "dummy3", "Q", "ButtonB", "shadowBoost")
				abilities.setupAbilitySlot("lilac", "Slot4", "dummy4", "C", "ButtonL1", "shadowBoost")

			elseif characterClass == "dante" then
				-- [DANTE] keys of the original (E = Quick Swing, Q = Wingbeat). Native slots: the
				-- customisation system (key L) fills them on top without further changes.
				abilities.setupAbilitySlot("dante", "Slot1", "quickSwing", "E", "ButtonX", "danteQuickSwing")
				abilities.setupAbilitySlot("dante", "Slot2", "wingbeat", "Q", "ButtonB", "danteWingbeat")

			elseif characterClass == "thekit" then
				-- [THE KIT · S74] keys of the original (F = Pistol, held; Q = Charge Up). Native slots: the
				-- customisation system (key L) fills them on top without further changes.
				-- [S77] dual bind: mantener el CLICK IZQUIERDO tambien dispara la Pistola (mismo boton: mantener = disparar)
				abilities.setupAbilitySlot("thekit", "Slot1", "pistol", "F", "ButtonR2", "thekitPistol", true)
				abilities.setupAbilitySlot("thekit", "Slot2", "chargeUp", "Q", "ButtonB", "thekitChargeUp")
				-- [THE KIT · S76] habilidad beta Save & Load (E = guardar el punto; ESPACIO al morir = cargar)
				abilities.setupAbilitySlot("thekit", "Slot3", "save", "E", "ButtonX", "thekitSave")

			elseif characterClass == "blaze" then
				abilities.setupAbilitySlot("blaze", "Slot1", "fireTornado", "F", "ButtonR2", "blazeFireTornado")
				abilities.setupAbilitySlot("blaze", "Slot2", "heatWave", "E", "ButtonX", "blazeHeatWave")
			end

			abilityBasics.setAbilityBasics(script, displayPlayers, stats, abilitiesScript, characterClass, currentCamera, character, humanoid, humanoidRootPart, bodyParts, dataStorage, mobileButtons, clientReplication, enviroment, script, mouse, debris, userInputService, runService, contextActionService, collectionService, tweenService, hud, secondaryHud, abilitiesRemote, abilitiesGui, hitRegRemote, actionsRemote, abilityCooldownsRemote, localStorage, camera, animator, regularSoundEffects, enviromentSoundEffects, screenEffects, currentSound, particlesStorage, currentMap, lighting, crosshair, playerGui, debugMode)
		end
	end)
end

return abilities
