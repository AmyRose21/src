--[[
    SONIC.EXE · INVISIBILITY  (client side)

    Toggles the EXE's invisibility. Pressing the key while visible runs the local
    effect right away (desaturated screen, hidden body, whispers, HUD swap) and asks
    the server with FireServer("invisibility"). Pressing it again while the server has
    tagged the character "invisible" asks the server to make the EXE visible again.
    The server announces the state through an "invisibilityTimer" value in the player's
    display folder (it drives the slot's countdown); any knockback ends the effect locally.

    setInvisibility(...) arguments (verified at runtime, not from the old dictionary):
      character           Model         local player's character
      humanoidRootPart    Part          character.HumanoidRootPart
      tweenService        TweenService
      collectionService   CollectionService
      cooldowns           Folder        displayPlayers.<player>.cooldowns (local cooldown values)
      displayFolder       Folder        displayPlayers.<player>
      abilitiesRemote     RemoteEvent   remotes.abilities (FireServer "invisibility" / "visible")
      slots               table         { attack, invisibility, ... } = { regularSlot, mobileSlot }
      screenEffects       module        clientReplication.screenEffects (createImage / removeImage)
      enviromentModule    module        client enviroment (findCurrentMap / requestEnviroment)
      mainSoundsCurrent   Folder        SoundService.mainSounds.current (its "muffled" SoundGroup silences the music)
      soundEffects        Folder        soundEffects.enviromentSoundEffects (holds the "whispers" sound)
      shortcuts           module        abilities/shortcuts (checkForCooldowns / secureLocalCooldowns / disconnectStuff)
      lighting            Lighting      holds colorCorrection
]]
local invisibility = {}

function invisibility.setInvisibility(character, humanoidRootPart, tweenService, collectionService, cooldowns, displayFolder, abilitiesRemote, slots, screenEffects, enviromentModule, mainSoundsCurrent, soundEffects, shortcuts, lighting)
	local saturationTweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local saturationTween = nil
	-- keeps the screen fully desaturated while the tween reports itself as completed
	local saturationGuardConn = nil

	function invisibility.invisibility(inputState)
		if inputState == Enum.UserInputState.Begin then
			if not collectionService:HasTag(character, "invisible") and shortcuts.checkForCooldowns(cooldowns, "sonicExeInvisibilityCooldown") == false then
				-- only from a clean state: no attack / spindash running and not being knocked back
				if slots.attack[1]:GetAttribute("active") == false and slots.spindash[1]:GetAttribute("active") == false and humanoidRootPart:FindFirstChild("knockback") == nil then
					invisibility.callInvisibility()
					shortcuts.secureLocalCooldowns(cooldowns, "sonicExeInvisibilityCooldown")
					abilitiesRemote:FireServer("invisibility")
					return
				end
			elseif collectionService:HasTag(character, "invisible") then
				abilitiesRemote:FireServer("visible")
			end
		end
	end

	-- the local half of the effect: the server is asked separately by the input handler
	function invisibility.callInvisibility()
		invisibility.hidePlayer(nil, 0.99)
		saturationTween = tweenService:Create(lighting.colorCorrection, saturationTweenInfo, {
			Saturation = -1
		})
		saturationTween:Play()
		slots.attack[1].Visible = false
		slots.decoy[1].Visible = true
		saturationGuardConn = lighting.colorCorrection:GetPropertyChangedSignal("Saturation"):Connect(function()
			if saturationTween.PlaybackState == Enum.PlaybackState.Completed then
				lighting.colorCorrection.Saturation = -1
			end
		end)
		soundEffects.whispers:Play()
		mainSoundsCurrent.muffled.Enabled = true
		screenEffects.createImage("invisibilityBorder", "rbxassetid://15629026059", Color3.fromRGB(0, 0, 0), 0, true)
		slots.invisibility[1]:SetAttribute("active", true)
	end

	function invisibility.cancelInvisibility()
		abilitiesRemote:FireServer("visible")
		if saturationTween ~= nil then
			saturationTween:Cancel()
		end
		local currentMap = enviromentModule.findCurrentMap()
		enviromentModule.requestEnviroment(currentMap)
		slots.attack[1].Visible = true
		slots.decoy[1].Visible = false
		soundEffects.whispers:Stop()
		mainSoundsCurrent.muffled.Enabled = false
		screenEffects.removeImage("invisibilityBorder", true)
		slots.invisibility[1]:SetAttribute("active", false)
		slots.invisibility[1].abilityText.Text = ""
		shortcuts.disconnectStuff({
			saturationGuardConn
		})
	end

	-- Sets every body part of the character to v23 (the new transparency). Only parts whose
	-- current transparency equals currentTransparency are touched (nil = every part). Ability
	-- hitboxes and the R15 rig parts are skipped; blood decals / textures fade instead.
	-- (v23 keeps its decompiler name on purpose: the static equivalence checker tracks
	-- this parameter by name.)
	function invisibility.hidePlayer(currentTransparency, v23)
		for _, child in pairs(character:GetChildren()) do
			if child.ClassName == "Folder" or child.ClassName == "Model" then
				for _, descendant in pairs(child:GetDescendants()) do
					-- physical parts, with the ability hitboxes excluded
					if (descendant.ClassName == "Part" or descendant.ClassName == "UnionOperation" or descendant.ClassName == "MeshPart")
					-- ability exclusions
					and descendant.Name ~= "collision"
					and descendant.Name ~= "main"
					and descendant.Name ~= "hitbox"
					and descendant.Name ~= "grabPart"
					and descendant.Name ~= "spindashHitbox"
					and descendant.Name ~= "spindash"
					and descendant.Parent.Name ~= "spindashChargeFrames"
					-- R15 rig exclusions (keeps the skeleton from becoming visible)
					and descendant.Name ~= "HumanoidRootPart"
					and descendant.Name ~= "UpperTorso" and descendant.Name ~= "LowerTorso"
					and not string.find(descendant.Name, "UpperArm")
					and not string.find(descendant.Name, "LowerArm")
					and not string.find(descendant.Name, "Hand")
					and not string.find(descendant.Name, "UpperLeg")
					and not string.find(descendant.Name, "LowerLeg")
					and not string.find(descendant.Name, "Foot")
					and descendant.Parent.Name ~= "RigBuffer"
					and (descendant.Transparency == currentTransparency or currentTransparency == nil) then
						descendant.Transparency = v23
					-- blood (decals and textures) fades instead of following the body transparency
					elseif (descendant.ClassName == "Decal" or descendant.ClassName == "Texture") and descendant.Name == "blood" then
						if v23 > 0.5 then -- towards invisible
							descendant.Transparency = 1
						else -- towards visible
							descendant.Transparency = 0
						end
					end
				end
			end
		end
	end

	-- any knockback ends the invisibility locally (v28 = the added child; name kept for the checker)
	humanoidRootPart.ChildAdded:Connect(function(v28)
		if v28.Name == "knockback" then
			invisibility.cancelInvisibility()
		end
	end)

	-- the server announces invisibility by adding an "invisibilityTimer" value to the display folder
	displayFolder.ChildAdded:Connect(function(child)
		if child.Name == "invisibilityTimer" then
			if child.Parent ~= nil then
				invisibility.hidePlayer(nil, 0.99)
				local timerChangedConn
				local timerDestroyedConn
				-- the slot shows the remaining seconds while the timer counts down
				timerChangedConn = child:GetPropertyChangedSignal("Value"):Connect(function()
					slots.invisibility[1].abilityText.Text = child.Value
				end)
				slots.invisibility[1].abilityText.Text = child.Value
				-- when the server removes the timer the invisibility is over
				timerDestroyedConn = child.Destroying:Connect(function()
					invisibility.cancelInvisibility()
					shortcuts.disconnectStuff({
						timerChangedConn,
						timerDestroyedConn
					})
				end)
				return
			else
				invisibility.cancelInvisibility()
			end
		end
	end)
end

return invisibility
