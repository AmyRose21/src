--[[
    CLIENT REPLICATION · SHORTCUTS  (client side)

    Every effect the server replicates to this client is played here. secondary/clientReplication/
    init.luau calls setShortcuts(...) once with the framework objects; that call defines the other
    81 functions of the module as closures over them (until then the module table only holds
    setShortcuts). replication.luau maps the reliable "replication" RemoteEvent onto these
    functions, unreliableReplication.luau maps the unreliable one, and a few ability modules call
    them directly through require(clientReplication.shortcuts).

    Naming: `character` is always the local player's character (argument 3 of setShortcuts). The
    character an effect is played on is `targetCharacter` (the replication events pass it first).
    Comments that were Spanish in the decompiled file were translated to English.
    The decompiler's `do ... end` blocks that copy a variable into a block local are kept as they
    are: the callbacks inside close over the block-local copy (`...Copy`), never over the original.
    TweenInfo values that the decompiled file creates but never reads are kept as `local _`.

    setShortcuts(...) arguments (from secondary/clientReplication/init.luau):
      dataStorage           module        client dataStorage (requestAsset)
      displayStats          Folder        ReplicatedStorage.displayStats (adminSettings.fakeUsername)
      character             Model         local player's character
      humanoidRootPart      BasePart      character.HumanoidRootPart (force constraints, distances)
      humanoid              Humanoid      character.Humanoid (FloorMaterial, MoveDirection)
      donations             Instance      workspace.game.donations (screen static only)
      exeList               Instance      workspace.game.exeList (hands + screen static)
      rules                 Instance      workspace.game.rules (screen static only)
      credits               Instance      workspace.game.credits (screen static only)
      mapList               Instance      workspace.game.mapList (screen static only)
      characterInfo         Instance      workspace.game.characterInfo (screen static only)
      stats                 Folder        PlayerGui.stats (isRunning / canRun attributes)
      settings              Instance      displayStats.<player>.settings (goreAndBlood)
      displayPlayers        Folder        ReplicatedStorage.displayPlayers (shieldHealth per player)
      animator              Animator      per init.luau the character's Animator instance; this module
                                          calls animator.requestHitAnimation() / requestPushedAnimation()
                                          on it, i.e. it expects the client animator ModuleScript
                                          (role not verified, see report)
      screenEffects         module        clientReplication.screenEffects
      collectionService     CollectionService
      debris                Debris
      soundService          SoundService  (soundEffects SoundGroup)
      runService            RunService
      tweenService          TweenService
      spectateHud           Instance      hud.spectate
      localStorage          Folder        ReplicatedStorage.localStorage (effect prefabs)
      particlesStorage      Folder        localStorage.particlesStorage (effect prefabs)
      currentMap            Folder        workspace.game.currentMap (parent of world effects)
      blur                  BlurEffect    Lighting.blur
      colorCorrection       ColorCorrectionEffect  Lighting.colorCorrection
      gameOverSetting       BoolValue     settingsDisplay.gameOver
      secondaryHud          Instance      hud.secondaryHud (saved / revived notification)
      regularSoundEffects   Folder        SoundService.soundEffects.regularSoundEffects
      gamemodeMessage       Instance      hud.gamemodeMessage
      abilitiesRemote       RemoteEvent   remotes.abilities (FireServer "doShieldActionEffect")

    Other exported functions (all defined by setShortcuts; `targetCharacter` = the character the
    effect is played on; shakeScreen(shakes, minAngle, maxAngle) tilts the camera once per 0.05 s
    for `shakes` times by random(-minAngle, maxAngle) / 360 radians, see screenEffects.shakeScreen):
      HUD:            setGamemodeMessage(message) · setSaveNotification(player, kind) ·
                      setEscapedTransition() · setHurtFrame() · shakeScreen(shakes, minAngle, maxAngle)
                      blindPlayer() · dazePlayer() · electrocutePlayer(targetCharacter, strong)
      helpers:        getRotationBetween(fromVector, toVector) · positionShake(position) ·
                      moveObject(model, targetCFrame) · chargedPlayer() · setSoundState(state,
                      ancestor, targetSound) · tweenProjectilePosition(part, position, lookAt, duration,
                      targetCFrame) · createKnockback(velocity, duration, decay)
                      activateAmyBoostGhost(targetCharacter) · deactivateAmyBoostGhost(targetCharacter)
                      setPeelOutEffects(targetCharacter, state) · setSilverThrowVelocity(velocity)
      exe list:       setExeListHands(model) · setPhysicalScreenStatic(model) ·
                      setBloodStains(targetCharacter) · startHemorrhage(targetCharacter)
      speed / boost:  setSpeedRadiusParticles(targetCharacter) · setChargeEffect(targetCharacter,
                      { position, parent }) · setSmokeCharge(targetCharacter) ·
                      setForcedLandingParticles(targetCharacter) · exitRingEffect(model) ·
                      flickRing(model) · setChargeSpindashEffect(targetCharacter) ·
                      setSpindash(targetCharacter) · stopSpindash(targetCharacter) ·
                      syncTailsBeam(targetCharacter, targetPos)
      attacks:        setBarrier(barrier) · setHomingAttack(targetCharacter) ·
                      stopHomingAttack(targetCharacter) · setMetalSonicFireState(targetCharacter,
                      enabled) · setShoeEffectsState(targetCharacter, enabled) ·
                      setJetpackParticles / chargeJetpackParticles / stopJetpackParticles
                      (targetCharacter) · setHammerProjectileImpact(part) ·
                      setOrbStartUpParticles(targetCharacter, force) · setOrbProjectileEffects() ·
                      setOrbProjectileImpact(orb) · bloodyHitParticles(targetCharacter) ·
                      regularHitParticles(targetCharacter) · playHitAnimation() ·
                      playHardBlockAnimation() · playEvadeAnimation(targetCharacter) ·
                      setFireTornadoParticles(targetCharacter) · setHeatWaveParticles(targetCharacter) ·
                      setHeatWavePunchParticles(targetCharacter) · setHeatWaveTarget(targetCharacter,
                      projectile) · setSelfDestructEffects(targetCharacter)
      healing:        healingParticles(targetCharacter) · stopHealingParticles(targetCharacter) ·
                      healedParticles(targetCharacter)
      shields:        createShield(targetCharacter, shieldName, casterCharacter) ·
                      doShieldAction(targetCharacter, shieldName) ·
                      doShieldActionEffect(targetCharacter, shieldName) ·
                      removeShield(targetCharacter, casterCharacter, shieldName)
      lasers:         setLaser(origin, thickness, color, targetPosition, length, targetCharacter,
                      fadeDelay, invisible, returnPart) · setCannonLaser(shooter, targetPosition,
                      length, targetCharacter, returnPart, instant, forceSound) ·
                      setZapperLaser(same as setCannonLaser) · setGrappleProjectile(shooter,
                      targetPosition, length, targetCharacter, returnPart, instant)
                      cannon: setCannonStartupParticles / setCannonChargedParticles /
                      stopCannonParticles / setArmCannonAboutToShootParticles (targetCharacter)
                      zapper: setZapperChargingParticles / setZapperChargedParticles /
                      stopZapperParticles (targetCharacter)
      turrets:        shootTurret(turret) · repairTurret(turret) · damageTurret(turret) ·
                      explodeTurret(turret) · tweenFlashbangPosition(flashbang, targetCFrame, speed)
      water:          replicateWaterSplashEffect(cframe) · replicateWaterRippleEffect(targetCharacter)
                      · replicateMoveWaterEffect(targetCharacter)
]]
local module = {}
local activeBoostGhosts = {}
local TweenServ = game:GetService("TweenService") -- never read
local DebrisServ = game:GetService("Debris") -- never read
local peelOutLoops = {}

function module.setShortcuts(dataStorage, displayStats, character, humanoidRootPart, humanoid, donations, exeList, rules, credits, mapList, characterInfo, stats, settings, displayPlayers, animator, screenEffects, collectionService, debris, soundService, runService, tweenService, spectateHud, localStorage, particlesStorage, currentMap, blur, colorCorrection, gameOverSetting, secondaryHud, regularSoundEffects, gamemodeMessage, abilitiesRemote)
	local bloodVisualCooldowns = {}

	local savedLabel = secondaryHud.saved
	local savedTextLabel = savedLabel.text
	local projectileTweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local laserTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local _ = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local _ = TweenInfo.new(0.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local chargingColorTweenInfo = TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local lightBrightnessTweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local debuffRestoreTweenInfo = TweenInfo.new(3.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local dazeRestoreTweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local bloodSplatTweenInfo = TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false)
	local healedFlashTweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	local textFadeTweenInfo = TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	local _ = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	local barrierTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	local moveObjectTweenInfo = TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
	local flickRingTweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, math.huge, true, 0)
	local _ = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true, 0)
	local savedLabelFadeTween = tweenService:Create(savedLabel, textFadeTweenInfo, { TextTransparency = 1 })
	local savedStrokeFadeTween = tweenService:Create(savedLabel.stroke, textFadeTweenInfo, { Transparency = 1 })
	local savedTextFadeTween = tweenService:Create(savedTextLabel, textFadeTweenInfo, { TextTransparency = 1 })
	local savedTextStrokeFadeTween = tweenService:Create(savedTextLabel.stroke, textFadeTweenInfo, { Transparency = 1 })
	local gamemodeMessageFadeTween = tweenService:Create(gamemodeMessage, textFadeTweenInfo, { TextTransparency = 1 })

	local gamemodeMessageStrokeFadeTween = nil
	local strokeChild = gamemodeMessage:FindFirstChild("stroke") or gamemodeMessage:FindFirstChildOfClass("UIStroke")
	if strokeChild then
		gamemodeMessageStrokeFadeTween = tweenService:Create(strokeChild, textFadeTweenInfo, { Transparency = 1 })
	end

	local staticDecals = {
		5232079380,
		5232079610,
		5232079894,
		5232086852
	}
	local staticImages = {
		{ 236543215, 0 },
		{ 236543215, 180 },
		{ 236777652, 0 },
		{ 236777652, 180 }
	}
	local chargeHitSounds = {
		109094622253199,
		78329062337604,
		108724965974499,
		97360955145998
	}

	-- the CFrame rotation that maps fromVector onto toVector (the dot product is computed, never read)
	function module.getRotationBetween(fromVector, toVector)
		local _ = fromVector:Dot(toVector)
		local crossProduct = fromVector:Cross(toVector)
		return CFrame.Angles(crossProduct.X, crossProduct.Y, crossProduct.Z)
	end

	-- camera shake whose strength falls with the distance between position and the local root part
	function module.positionShake(position)
		local distance = (position - humanoidRootPart.Position).Magnitude
		if distance <= 40 then
			module.shakeScreen(8, 12, 22)
			return
		elseif distance <= 75 then
			module.shakeScreen(8, 7, 12)
			return
		else
			if distance <= 120 then
				module.shakeScreen(8, 5, 9)
			end
			return
		end
	end

	-- tweens the model's PrimaryPart to targetCFrame (2 s, Sine)
	function module.moveObject(model, targetCFrame)
		if model ~= nil and model.PrimaryPart ~= nil then
			tweenService:Create(model.PrimaryPart, moveObjectTweenInfo, {
				CFrame = targetCFrame
			}):Play()
		end
	end

	-- the two "hand" images of an exe list screen keep twitching while the connection lives
	function module.setExeListHands(exeListModel)
		local gui = exeListModel:WaitForChild("gui")
		local hand1 = gui:WaitForChild("hand1")
		local hand2 = gui:WaitForChild("hand2")
		local hand1BasePosition = hand1.Position
		local hand2BasePosition = hand2.Position
		local handTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
		local hand1Tween = nil
		local hand2Tween = nil
		local renderSteppedConnection = nil -- never read: the loop runs as long as the connection exists
		local twitching = false
		renderSteppedConnection = runService.RenderStepped:Connect(function()
			if twitching == false then
				twitching = true
				local hand1OffsetX = math.random(-10, 10) / 1000
				local hand1OffsetY = math.random(-5, 5) / 1000
				local hand2OffsetX = math.random(-10, 10) / 1000
				local hand2OffsetY = math.random(-5, 5) / 1000
				local hand1TargetPosition = UDim2.new(hand1BasePosition.X.Scale + hand1OffsetX, 0, hand1BasePosition.Y.Scale + hand1OffsetY, 0)
				local hand2TargetPosition = UDim2.new(hand2BasePosition.X.Scale + hand2OffsetX, 0, hand2BasePosition.Y.Scale + hand2OffsetY, 0)
				hand1Tween = tweenService:Create(hand1, handTweenInfo, {
					Rotation = math.random(-45, 45),
					Position = hand1TargetPosition
				})
				hand2Tween = tweenService:Create(hand2, handTweenInfo, {
					Rotation = math.random(-45, 45),
					Position = hand2TargetPosition
				})
				hand1Tween:Play()
				hand2Tween:Play()
				task.wait(0.08)
				twitching = false
			end
		end)
	end

	-- cycles the "static" texture of a list screen every 0.05 s and blinks its border every cycle
	function module.setPhysicalScreenStatic(model)
		if not model then return end

		-- [FIX] spawned so that a map without a border cannot block the main script
		task.spawn(function()
			local staticSurface = model:FindFirstChild("gui") and model.gui:FindFirstChild("static") or model:WaitForChild("static", 5)
			local border = model:WaitForChild("border", 5)
			local _ = model:WaitForChild("light", 5) -- only waits (up to 5 s); the value is never read

			if not border or not staticSurface then return end

			local busy = false
			local frameIndex = 1
			local renderSteppedConnection = nil -- never read: the loop runs as long as the connection exists
			renderSteppedConnection = runService.RenderStepped:Connect(function()
				if busy == false then
					busy = true
					if frameIndex + 1 <= #staticDecals then
						frameIndex = frameIndex + 1
					else
						frameIndex = 1
						if border.Transparency == 1 then
							border.Transparency = 0
						else
							border.Transparency = 1
						end
					end
					if staticSurface then
						local success1, _ = pcall(function() return staticSurface.Texture end)
						local success2, _ = pcall(function() return staticSurface.Image end)
						if success1 then
							staticSurface.Texture = "rbxassetid://" .. staticDecals[frameIndex]
						elseif success2 then
							staticSurface.Image = "rbxassetid://" .. staticImages[frameIndex][1]
							staticSurface.Rotation = staticImages[frameIndex][2]
						end
					end
					task.wait(0.05)
					busy = false
				end
			end)
		end)
	end
	module.setExeListHands(exeList)
	module.setPhysicalScreenStatic(exeList)
	module.setPhysicalScreenStatic(rules)
	module.setPhysicalScreenStatic(credits)
	module.setPhysicalScreenStatic(mapList)
	module.setPhysicalScreenStatic(donations)
	module.setPhysicalScreenStatic(characterInfo)

	-- blood stain on the screen plus a small shake (only while gore and blood are enabled)
	function module.setBloodStains(targetCharacter)
		if settings.goreAndBlood.Value == true then
			screenEffects.setScreenBloodStain(targetCharacter)
			screenEffects.shakeController()
			module.shakeScreen(4, 2, 5)
		end
	end

	-- bleeding particles on a "slashBleedout" character until its tag is removed
	function module.startHemorrhage(targetCharacter)
		if collectionService:HasTag(targetCharacter, "slashBleedout") then
			local torsoMain = targetCharacter:WaitForChild("torso"):WaitForChild("main")
			local hemorrhageEffect = particlesStorage:WaitForChild("hemorrhage"):Clone()
			local hemorrhageConnection = nil
			hemorrhageEffect.Parent = torsoMain
			for _, child in pairs(hemorrhageEffect:GetChildren()) do
				if child.ClassName == "ParticleEmitter" then
					child.Enabled = true
				end
			end
			-- decompiler artifact (kept): the callbacks below close over block-local copies of the
			-- connection variables declared above (see the header)
			do
				local hemorrhageConnectionCopy = hemorrhageConnection
				hemorrhageConnectionCopy = collectionService:GetInstanceRemovedSignal("slashBleedout"):Connect(function(removedInstance)
					if removedInstance == targetCharacter then
						hemorrhageConnectionCopy:Disconnect()
						hemorrhageConnectionCopy = nil
						for _, particleChild in pairs(hemorrhageEffect:GetChildren()) do
							if particleChild.ClassName == "ParticleEmitter" then
								particleChild.Enabled = false
							end
						end
						task.delay(2, function()
							hemorrhageEffect:Destroy()
						end)
					end
				end)
			end
		end
	end

	-- shows the gamemode message for 4 s (heartbeat sound), then fades it out over 1 s
	function module.setGamemodeMessage(messageText)
		gamemodeMessage.TextTransparency = 0
		local strokeChild = gamemodeMessage:FindFirstChild("stroke") or gamemodeMessage:FindFirstChildOfClass("UIStroke")
		if strokeChild then
			strokeChild.Transparency = 0
		end
		gamemodeMessage.Text = messageText
		gamemodeMessage.Visible = true
		regularSoundEffects.heartbeat:Play()
		task.delay(4, function()
			gamemodeMessageFadeTween:Play()
			if gamemodeMessageStrokeFadeTween then gamemodeMessageStrokeFadeTween:Play() end
			task.delay(1, function()
				gamemodeMessage.Visible = false
			end)
		end)
	end

	-- "SAVED BY <name>" / "SAVED <name>" / "REVIVED BY <name>" notification. The name is the
	-- player's name, or the survivor character's name during a blackout, or the fake username
	-- from the player's admin settings
	function module.setSaveNotification(player, notificationKind)
		local characterModel = workspace:WaitForChild(player.Name)
		local displayName = player.Name
		local playerStatsFolder = displayStats:FindFirstChild(player.Name)
		if #collectionService:GetTagged("blackout") > 0 then
			local survivorNames = dataStorage.requestAsset("characters", "survivors")
			for _, survivorName in pairs(survivorNames) do
				if collectionService:HasTag(characterModel, survivorName) then
					displayName = survivorName
				end
			end
		end
		if playerStatsFolder ~= nil then
			local adminSettings = playerStatsFolder:FindFirstChild("adminSettings")
			if adminSettings ~= nil then
				local fakeUsername = adminSettings:WaitForChild("fakeUsername")
				if fakeUsername.Value ~= "" then
					displayName = fakeUsername.Value
				end
			end
		end
		if notificationKind == "savedBy" then
			savedLabel.Text = "SAVED BY "
			savedTextLabel.Text = displayName
		elseif notificationKind == "savedSomeone" then
			savedLabel.Text = "SAVED "
			savedTextLabel.Text = displayName
		elseif notificationKind == "revivedBy" then
			savedLabel.Text = "REVIVED BY "
			savedTextLabel.Text = displayName
		end
		if notificationKind ~= "revivedBy" then
			task.delay(0.3, function()
				regularSoundEffects.saved:Play()
			end)
		end
		savedLabel.TextTransparency = 0
		savedLabel.stroke.Transparency = 0
		savedTextLabel.TextTransparency = 0
		savedTextLabel.stroke.Transparency = 0
		savedLabel.Visible = true
		task.delay(4, function()
			savedLabelFadeTween:Play()
			savedTextFadeTween:Play()
			savedStrokeFadeTween:Play()
			savedTextStrokeFadeTween:Play()
			task.delay(1, function()
				savedLabel.Visible = false
			end)
		end)
	end

	-- speed radius aura (native on Silver, cloned from the "silver dummy" for a SpellThief) plus a
	-- ring under every ally tagged "speedRadiusBoost"; everything is removed when the caster's
	-- "speedRadius" tag goes away
	function module.setSpeedRadiusParticles(targetCharacter)
		if collectionService:HasTag(targetCharacter, "speedRadius") then
			local torsoFolder = targetCharacter:FindFirstChild("torso")
			local arm1 = targetCharacter:FindFirstChild("arm1")
			local arm2 = targetCharacter:FindFirstChild("arm2")

			-- safe access to the collision part and the hands of the character
			local collision = torsoFolder and torsoFolder:FindFirstChild("collision")
			local hand = arm1 and arm1:FindFirstChild("hand")
			if hand and hand:FindFirstChild("hand") then hand = hand.hand end
			local hand2 = arm2 and arm2:FindFirstChild("hand")
			if hand2 and hand2:FindFirstChild("hand2") then hand2 = hand2.hand2 end

			-- table holding the effects we clone for the SpellThief
			local clonedEffects = {}

			-- the Silver dummy in ReplicatedStorage (reachable by clients)
			local rsDummies = game:GetService("ReplicatedStorage"):FindFirstChild("dummies")
			local selectionDummies = rsDummies and rsDummies:FindFirstChild("selection")
			local silverDummy = selectionDummies and selectionDummies:FindFirstChild("silver dummy")

			-- 1. Torso effects (Collision -> particles -> speedRadius)
			if collision then
				local particlesAtt = collision:FindFirstChild("particles")
				local speedRadiusPE = particlesAtt and particlesAtt:FindFirstChild("speedRadius")

				if speedRadiusPE then
					-- native Silver
					speedRadiusPE.Enabled = true
				elseif silverDummy then
					-- SpellThief: clone the green aura particles
					local s_col = silverDummy:FindFirstChild("torso") and silverDummy.torso:FindFirstChild("collision")
					local s_part = s_col and s_col:FindFirstChild("particles")
					local s_sr = s_part and s_part:FindFirstChild("speedRadius")
					if s_sr then
						local myAtt = collision:FindFirstChild("Thief_SpeedRadiusAtt")
						if not myAtt then
							myAtt = Instance.new("Attachment")
							myAtt.Name = "Thief_SpeedRadiusAtt"
							myAtt.Parent = collision
							table.insert(clonedEffects, myAtt)
						end
						local clonePE = s_sr:Clone()
						clonePE.Enabled = true
						clonePE.Parent = myAtt
						table.insert(clonedEffects, clonePE)
					end
				end
			end

			-- 2. Hand effects (handNeon and hand2Neon)
			local function handleHandParticles(myHand, dummyArmName, neonName)
				if not myHand then return end
				local nativeNeon = myHand:FindFirstChild(neonName)
				if nativeNeon then
					-- native Silver
					if nativeNeon:FindFirstChild("sparks") then nativeNeon.sparks.Enabled = true end
					if nativeNeon:FindFirstChild("handSparks") then nativeNeon.handSparks:Emit(25) end
				elseif silverDummy then
					-- SpellThief: look in the dummy and clone the emitters straight onto the current hands
					local s_arm = silverDummy:FindFirstChild(dummyArmName)
					local s_neon = s_arm and s_arm:FindFirstChild(neonName, true)
					if s_neon then
						for _, p in ipairs(s_neon:GetChildren()) do
							if p:IsA("ParticleEmitter") then
								local pClone = p:Clone()
								if pClone.Name == "handSparks" then
									pClone:Emit(25)
									pClone.Enabled = false -- it is only a burst (emit), not continuous
								else
									pClone.Enabled = true
								end
								pClone.Parent = myHand
								table.insert(clonedEffects, pClone)
							end
						end
					end
				end
			end

			handleHandParticles(hand, "arm1", "handNeon")
			handleHandParticles(hand2, "arm2", "hand2Neon")

			local boostAddedConnection = nil
			local boostRemovedConnection = nil
			local speedRadiusRemovedConnection = nil

			-- refresh the allies that ALREADY have the buff when it is cast
			for _, boostedCharacter in pairs(collectionService:GetTagged("speedRadiusBoost")) do
				local boostedRootPart = boostedCharacter:FindFirstChild("HumanoidRootPart")
				if boostedRootPart and not boostedRootPart:FindFirstChild("speedRadius") then
					local radiusClone = particlesStorage.speedRadius:Clone()
					radiusClone.speedRadius.Enabled = true
					radiusClone.Parent = boostedRootPart
				end
			end

			-- add the ring to whoever gets close (is tagged)
			boostAddedConnection = collectionService:GetInstanceAddedSignal("speedRadiusBoost"):Connect(function(addedCharacter)
				local addedRootPart = addedCharacter:FindFirstChild("HumanoidRootPart")
				if addedRootPart and not addedRootPart:FindFirstChild("speedRadius") then
					local radiusClone = particlesStorage.speedRadius:Clone()
					radiusClone.speedRadius.Enabled = true
					radiusClone.Parent = addedRootPart
				end
			end)

			-- remove the ring from whoever moves away (loses the tag)
			boostRemovedConnection = collectionService:GetInstanceRemovedSignal("speedRadiusBoost"):Connect(function(removedCharacter)
				local removedRootPart = removedCharacter:FindFirstChild("HumanoidRootPart")
				if removedRootPart and removedRootPart:FindFirstChild("speedRadius") then
					removedRootPart.speedRadius.speedRadius.Enabled = false
					task.delay(1, function()
						if removedRootPart:FindFirstChild("speedRadius") then
							removedRootPart.speedRadius:Destroy()
						end
					end)
				end
			end)

			-- deactivation (end of the ability)
			do
				local boostAddedConnectionCopy, boostRemovedConnectionCopy, speedRadiusRemovedConnectionCopy =
					boostAddedConnection, boostRemovedConnection, speedRadiusRemovedConnection
				speedRadiusRemovedConnectionCopy = collectionService:GetInstanceRemovedSignal("speedRadius"):Connect(function(removedCharacter)
					if removedCharacter == targetCharacter then
						speedRadiusRemovedConnectionCopy:Disconnect()
						speedRadiusRemovedConnectionCopy = nil
						boostAddedConnectionCopy:Disconnect()
						boostAddedConnectionCopy = nil
						boostRemovedConnectionCopy:Disconnect()
						boostRemovedConnectionCopy = nil

						-- 1. ally cleanup
						for _, morphedCharacter in pairs(collectionService:GetTagged("morphed")) do
							local morphedRootPart = morphedCharacter:FindFirstChild("HumanoidRootPart")
							if morphedRootPart and morphedRootPart:FindFirstChild("speedRadius") then
								local speedRadiusModel = morphedRootPart.speedRadius
								speedRadiusModel.speedRadius.Enabled = false
								task.delay(1, function()
									if speedRadiusModel ~= nil then
										speedRadiusModel:Destroy()
									end
								end)
							end
						end

						-- 2. SpellThief cleanup (cloned effects)
						for _, effect in ipairs(clonedEffects) do
							if effect and effect.Parent then
								if effect:IsA("ParticleEmitter") then
									effect.Enabled = false
								end
								task.delay(1, function()
									if effect and effect.Parent then effect:Destroy() end
								end)
							end
						end

						-- 3. native Silver cleanup
						if collision and collision:FindFirstChild("particles") and collision.particles:FindFirstChild("speedRadius") then
							collision.particles.speedRadius.Enabled = false
						end
						if hand and hand:FindFirstChild("handNeon") then
							hand.handNeon.sparks.Enabled = false
						end
						if hand2 and hand2:FindFirstChild("hand2Neon") then
							hand2.hand2Neon.sparks.Enabled = false
						end
					end
				end)
			end
		end
	end

	-- a "barrier" part grows from 0 to its size, turns transparent when tagged "destroyedBarrier"
	-- and shrinks away when its "barrier" tag is removed; all connections end with the part
	function module.setBarrier(barrier)
		if collectionService:HasTag(barrier, 'Blehhh') then
			return
		end
		if collectionService:HasTag(barrier, "barrier") then
			barrier:AddTag('Blehhh');
			local originalSize = barrier.Size
			warn(originalSize)
			local destroyedBarrierConnection = nil
			local barrierRemovedConnection = nil
			local barrierDestroyingConnection = nil
			barrier.Transparency = 0
			barrier.particles.sparks:Emit(30)
			barrier.Size = Vector3.new(0, 0, 0, 0)
			tweenService:Create(barrier, barrierTweenInfo, {
				Size = originalSize
			}):Play()
			destroyedBarrierConnection = collectionService:GetInstanceAddedSignal("destroyedBarrier"):Connect(function(destroyedBarrier)
				if destroyedBarrier == barrier then
					barrier.particles.sparks:Emit(30)
					barrier.Transparency = 1
					barrier.CanCollide = false
				end
			end)
			barrierRemovedConnection = collectionService:GetInstanceRemovedSignal("barrier"):Connect(function(removedBarrier)
				if removedBarrier == barrier then
					barrier.particles.removed:Emit(15)
					tweenService:Create(barrier, barrierTweenInfo, {
						Size = Vector3.new(0, 0, 0, 0)
					}):Play()
				end
			end)
			do
				local destroyedBarrierConnectionCopy, barrierRemovedConnectionCopy, barrierDestroyingConnectionCopy =
					destroyedBarrierConnection, barrierRemovedConnection, barrierDestroyingConnection
				barrierDestroyingConnectionCopy = barrier.Destroying:Connect(function()
					barrierDestroyingConnectionCopy:Disconnect()
					barrierDestroyingConnectionCopy = nil
					destroyedBarrierConnectionCopy:Disconnect()
					destroyedBarrierConnectionCopy = nil
					barrierRemovedConnectionCopy:Disconnect()
					barrierRemovedConnectionCopy = nil
				end)
			end
		end
	end

	-- Shadow's homing attack: shoe sparks burst and the shoe fire stays on
	function module.setHomingAttack(targetCharacter)
		local leg1 = targetCharacter:WaitForChild("leg1")
		local leg2 = targetCharacter:WaitForChild("leg2")
		leg1.shoe.effect1.sparks:Emit(30)
		leg1.shoe.effect1.fire.Enabled = true
		leg2.shoe.effect2.sparks:Emit(30)
		leg2.shoe.effect2.fire.Enabled = true
	end

	function module.stopHomingAttack(targetCharacter)
		local leg1 = targetCharacter:WaitForChild("leg1")
		local leg2 = targetCharacter:WaitForChild("leg2")
		leg1.shoe.effect1.fire.Enabled = false
		leg2.shoe.effect2.fire.Enabled = false
	end

	-- Metal Sonic's back fire: enabled keeps the flames on (locked to the part, light on)
	function module.setMetalSonicFireState(targetCharacter, enabled)
		local backParticles = targetCharacter:WaitForChild("torso"):WaitForChild("back"):WaitForChild("particles")
		if enabled == true then
			backParticles.sparks:Emit(25)
			backParticles.fire.LockedToPart = true
			backParticles.fire_B.LockedToPart = true
			backParticles.light.Enabled = true
		else
			backParticles.fire.LockedToPart = false
			backParticles.fire_B.LockedToPart = false
			backParticles.light.Enabled = false
		end
		backParticles.fire.Enabled = enabled
		backParticles.fire_B.Enabled = enabled
	end

	-- smoke burst and strikes at hitInfo = { position, parent }; the local player is shaken by the
	-- distance to it when the charge belongs to someone else and they are not being boosted
	-- (no chargedBoost constraint); a random charge hit sound is picked 2 s later
	function module.setChargeEffect(targetCharacter, hitInfo)
		local smokeAttachment = particlesStorage.smoke_2:Clone()
		smokeAttachment.Parent = hitInfo[2]
		smokeAttachment.WorldPosition = hitInfo[1]
		smokeAttachment.smoke:Emit(20)
		local hitAttachment = particlesStorage.hit:Clone()
		hitAttachment.Parent = hitInfo[2]
		hitAttachment.WorldPosition = hitInfo[1]
		hitAttachment.strikes:Emit(50)
		debris:AddItem(smokeAttachment, 2)
		debris:AddItem(hitAttachment, 2)
		if targetCharacter ~= character and humanoidRootPart:FindFirstChild("chargedBoost") == nil then
			local distance = (humanoidRootPart.Position - hitInfo[1]).Magnitude
			if distance <= 25 then
				module.shakeScreen(6, 10, 20)
			elseif distance <= 50 then
				module.shakeScreen(6, 5, 10)
			elseif distance <= 75 then
				module.shakeScreen(6, 3, 7)
			end
		end
		task.delay(2, function()
			local torsoPart = targetCharacter:WaitForChild("torso"):WaitForChild("torso")
			local soundIndex = math.random(1, #chargeHitSounds)
			torsoPart.chargeHit.SoundId = "rbxassetid://" .. chargeHitSounds[soundIndex]
		end)
	end

	-- 1.5 s of smoke under the character's root part
	function module.setSmokeCharge(targetCharacter)
		local rootPart = targetCharacter:WaitForChild("HumanoidRootPart")
		local smokeAttachment = particlesStorage.smoke_2:Clone()
		smokeAttachment.Parent = rootPart
		smokeAttachment.WorldPosition = rootPart.Position - Vector3.new(0, 5, 0, 0)
		smokeAttachment.smoke.Enabled = true
		task.delay(1, function()
			smokeAttachment.smoke.Enabled = false
		end)
		debris:AddItem(smokeAttachment, 1.5)
	end

	-- 50 sparkles from the ring of a model that has one
	function module.exitRingEffect(model)
		if not model then return end

		-- [FIX] WaitForChild with a 3 second timeout to avoid infinite blocking
		local ring = model:WaitForChild("ring", 3)
		if not ring then return end

		local attachment = ring:WaitForChild("attachment", 3)
		if not attachment then return end

		local sparkles = attachment:FindFirstChild("sparkles") -- FindFirstChild is better here
		if sparkles then
			sparkles:Emit(50)
		end
	end

	-- the ring flickers (transparency tween that repeats forever) until it becomes fully
	-- transparent or its model is destroyed; the highlight follows the ring's transparency
	function module.flickRing(model)
		local ring = model:WaitForChild("ring")
		local highlight = model:FindFirstChildOfClass("Highlight")
		local transparencyTween = tweenService:Create(ring, flickRingTweenInfo, {
			Transparency = 0.9
		})
		local transparencyConnection = nil
		local destroyingConnection = nil
		transparencyTween:Play()
		transparencyConnection = ring:GetPropertyChangedSignal("Transparency"):Connect(function()
			highlight.OutlineTransparency = ring.Transparency
			highlight.FillTransparency = ring.Transparency
			if ring.Transparency == 1 then
				transparencyConnection:Disconnect()
				transparencyConnection = nil
				transparencyTween:Cancel()
			end
		end)
		destroyingConnection = model.Destroying:Connect(function()
			destroyingConnection:Disconnect()
			destroyingConnection = nil
			if transparencyConnection ~= nil then
				transparencyConnection:Disconnect()
				transparencyConnection = nil
			end
		end)
	end

	-- fire and sparks of both shoe effects on or off
	function module.setShoeEffectsState(targetCharacter, enabled)
		local leg1 = targetCharacter:WaitForChild("leg1")
		local leg2 = targetCharacter:WaitForChild("leg2")
		local shoe1 = leg1:WaitForChild("shoe")
		local shoe2 = leg2:WaitForChild("shoe")
		local effect1 = shoe1:WaitForChild("effect1")
		local effect2 = shoe2:WaitForChild("effect2")
		effect1.fire.Enabled = enabled
		effect1.sparks.Enabled = enabled
		effect2.fire.Enabled = enabled
		effect2.sparks.Enabled = enabled
	end

	-- landing shock wave on the ground under the character; the local player is shaken by distance
	-- (always when landing themselves)
	function module.setForcedLandingParticles(targetCharacter)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = {
			collectionService:GetTagged("morphed")
		}
		local rootPart = targetCharacter:WaitForChild("HumanoidRootPart")
		local groundHit = workspace:Raycast(rootPart.Position, Vector3.new(0, -20, 0, 0), raycastParams)
		if character == targetCharacter then
			module.shakeScreen(4, 10, 20)
		else
			local distance = (humanoidRootPart.Position - rootPart.Position).Magnitude
			if distance <= 20 then
				module.shakeScreen(6, 10, 20)
			elseif distance <= 40 then
				module.shakeScreen(6, 5, 10)
			elseif distance <= 60 then
				module.shakeScreen(6, 3, 7)
			end
		end
		if groundHit ~= nil then
			local boostEffect = localStorage:WaitForChild("boostEffect"):Clone()
			boostEffect.Parent = workspace
			boostEffect.Position = groundHit.Position
			boostEffect.glow.Enabled = true
			boostEffect.specks:Emit(30)
			boostEffect.effect:Emit(20)
			boostEffect.attachment.shockwave:Emit(2)
			task.delay(1, function()
				boostEffect.glow.Enabled = false
			end)
			debris:AddItem(boostEffect, 2)
		end
	end

	-- 0.1 s upward push on the local root part plus a shake
	function module.chargedPlayer()
		local boostVelocity = Instance.new("LinearVelocity")
		boostVelocity.Name = "chargedBoost"
		boostVelocity.VectorVelocity = Vector3.new(0, 50, 0, 0)
		boostVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
		boostVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		boostVelocity.MaxAxesForce = Vector3.new(0, 20000, 0, 0)
		boostVelocity.Parent = humanoidRootPart
		module.shakeScreen(4, 10, 20)
		debris:AddItem(boostVelocity, 0.1)
	end

	-- plays or stops a sound that lives under ancestor, putting it in the soundEffects group
	function module.setSoundState(state, ancestor, targetSound)
		if ancestor:IsAncestorOf(targetSound) == true then
			targetSound.SoundGroup = soundService.soundEffects
			if state == "play" then
				targetSound:Play()
				return
			elseif state == "stop" then
				targetSound:Stop()
			end
		end
	end

	-- white transition when the local player escapes; the spectate HUD shows unless the game is over
	function module.setEscapedTransition()
		screenEffects.setTransition(1, Color3.fromRGB(255, 255, 255))
		if gameOverSetting.Value == false then
			spectateHud.Visible = true
		end
	end

	function module.setHurtFrame()
		screenEffects.createHurtEffect(Color3.fromRGB(255, 255, 255), 0.5)
		module.shakeScreen(4, 1, 3)
		screenEffects.shakeController()
	end

	function module.shakeScreen(shakes, minAngle, maxAngle)
		screenEffects.shakeScreen(shakes, minAngle, maxAngle)
		screenEffects.shakeController()
	end

	-- jetpack burst (light, fire, specks and smoke) that ends after 0.5 s
	function module.setJetpackParticles(targetCharacter)
		local middle = targetCharacter:WaitForChild("middle")
		local hole1 = targetCharacter["1"]:WaitForChild("hole")
		local hole2 = targetCharacter["2"]:WaitForChild("hole")
		local hole1Attachment = hole1:WaitForChild("holeAttachment")
		local hole2Attachment = hole2:WaitForChild("holeAttachment")
		middle.light.Enabled = true
		hole1Attachment.fire.Enabled = true
		hole2Attachment.fire.Enabled = true
		hole1Attachment.specks:Emit(30)
		hole2Attachment.specks:Emit(30)
		hole1Attachment.smoke:Emit(15)
		hole2Attachment.smoke:Emit(15)
		task.delay(0.5, function()
			middle.light.Enabled = false
			hole1Attachment.fire.Enabled = false
			hole2Attachment.fire.Enabled = false
		end)
	end

	function module.chargeJetpackParticles(targetCharacter)
		local hole1 = targetCharacter["1"]:WaitForChild("hole")
		local hole2 = targetCharacter["2"]:WaitForChild("hole")
		local hole1Attachment = hole1:WaitForChild("holeAttachment")
		local hole2Attachment = hole2:WaitForChild("holeAttachment")
		hole1Attachment.smoke:Emit(2)
		hole2Attachment.smoke:Emit(2)
		hole1Attachment.specks.Enabled = true
		hole2Attachment.specks.Enabled = true
	end

	function module.stopJetpackParticles(targetCharacter)
		local hole1 = targetCharacter["1"]:WaitForChild("hole")
		local hole2 = targetCharacter["2"]:WaitForChild("hole")
		local hole1Attachment = hole1:WaitForChild("holeAttachment")
		local hole2Attachment = hole2:WaitForChild("holeAttachment")
		hole1Attachment.fire.Enabled = false
		hole2Attachment.fire.Enabled = false
		hole1Attachment.specks.Enabled = false
		hole2Attachment.specks.Enabled = false
	end

	-- tweens a part's CFrame: straight to position (or the given targetCFrame), or looking at
	-- lookAt; with a duration a Bounce tween is used (Linear for a "heatWave" part)
	function module.tweenProjectilePosition(part, position, lookAt, duration, targetCFrame)
		if part ~= nil then
			local goalCFrame = targetCFrame or CFrame.new(position)
			if lookAt ~= nil and targetCFrame == nil then
				goalCFrame = CFrame.new(position, lookAt)
			end
			if duration == nil then
				tweenService:Create(part, projectileTweenInfo, {
					CFrame = goalCFrame
				}):Play()
				return
			else
				local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out, 0, false, 0)
				if part.Name == "heatWave" then
					tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
				end
				tweenService:Create(part, tweenInfo, {
					CFrame = goalCFrame
				}):Play()
			end
		end
	end

	-- impact sound and strikes on a part
	function module.setHammerProjectileImpact(part)
		local impactSound = Instance.new("Sound")
		local hitAttachment = particlesStorage.hit:Clone()
		impactSound.Name = "impact"
		impactSound.SoundId = "rbxassetid://9113225979"
		impactSound.Volume = 1
		impactSound.Parent = part
		impactSound:Play()
		hitAttachment.Parent = part
		hitAttachment.WorldPosition = part.Position
		hitAttachment.strikes:Emit(15)
		debris:AddItem(impactSound, 2)
		debris:AddItem(hitAttachment, 2)
	end

	-- orb charge particles on the character's second hand while it is tagged "chargingOrb"
	-- (or when force is true); they switch off as soon as the charge emitter is disabled
	function module.setOrbStartUpParticles(targetCharacter, force)
		if collectionService:HasTag(targetCharacter, "chargingOrb") or force == true then
			local middle = targetCharacter:WaitForChild("arm2"):WaitForChild("hand"):WaitForChild("hand2"):WaitForChild("middle")
			middle.charge:Emit(10)
			middle.charge.Enabled = true
			middle.core.Enabled = true
			middle.charge.Transparency = NumberSequence.new(0, 0)
			middle.core.Transparency = NumberSequence.new(0, 0)
			local enabledConnection = nil
			local chargingOrbRemovedConnection = nil
			do
				local enabledConnectionCopy, chargingOrbRemovedConnectionCopy = enabledConnection, chargingOrbRemovedConnection
				enabledConnectionCopy = middle.charge:GetPropertyChangedSignal("Enabled"):Connect(function()
					if middle.charge.Enabled == false then
						enabledConnectionCopy:Disconnect()
						enabledConnectionCopy = nil
						chargingOrbRemovedConnectionCopy:Disconnect()
						chargingOrbRemovedConnectionCopy = nil
						middle.charge.Enabled = false
						middle.core.Enabled = false
						middle.charge.Transparency = NumberSequence.new(1, 1)
						middle.core.Transparency = NumberSequence.new(1, 1)
					end
				end)
				chargingOrbRemovedConnectionCopy = collectionService:GetInstanceRemovedSignal("chargingOrb"):Connect(function(removedCharacter)
					if removedCharacter == targetCharacter then
						middle.charge.Enabled = false
					end
				end)
			end
		end
	end

	-- every tagged "orb" part without one gets the beam prefab and an end attachment
	function module.setOrbProjectileEffects(_)
		for _, orb in pairs(collectionService:GetTagged("orb")) do
			if orb:FindFirstChild("endAttachment") == nil then
				local projectileClone = particlesStorage:WaitForChild("orbProjectile"):Clone()
				local endAttachment = Instance.new("Attachment")
				endAttachment.Name = "endAttachment"
				projectileClone.Parent = orb
				endAttachment.Parent = orb
				endAttachment.Position = Vector3.new(0, 0, 12, 0)
				projectileClone.beam.Attachment1 = endAttachment
			end
		end
	end

	-- orb impact: the orb (first tagged one when nil) turns invisible, its beam is destroyed,
	-- impact sparks / wave / sound play and the local player is shaken by distance
	function module.setOrbProjectileImpact(orb)
		if orb == nil then
			orb = collectionService:GetTagged("orb")[1]
		end
		local orbProjectile = orb and orb:FindFirstChild("orbProjectile")
		local distance = (humanoidRootPart.Position - orb.Position).Magnitude
		orb.Transparency = 1
		if orbProjectile then
			orbProjectile:Destroy()
		end
		local impactSound = Instance.new("Sound")
		impactSound.Volume = 1
		impactSound.SoundId = "rbxassetid://85711612191029"
		impactSound.Parent = orb
		impactSound:Play()
		local impactAttachment = particlesStorage.orbImpact:Clone()
		impactAttachment.Parent = orb
		impactAttachment.WorldPosition = orb.Position
		impactAttachment.sparks:Emit(30)
		impactAttachment.wave:Emit(5)
		if distance <= 25 then
			module.shakeScreen(5, 8, 16)
			return
		elseif distance <= 50 then
			module.shakeScreen(5, 4, 8)
			return
		else
			if distance <= 75 then
				module.shakeScreen(5, 2, 4)
			end
			return
		end
	end

	-- blood burst on a character (at most every 1.25 s per character, only with gore and blood
	-- enabled): one attachment on the torso plus one drop that falls, lands on an anchored map
	-- part and grows a splat there
	function module.bloodyHitParticles(targetCharacter)
		if bloodVisualCooldowns[targetCharacter] and (tick() - bloodVisualCooldowns[targetCharacter] < 1.25) then
			return
		end

		bloodVisualCooldowns[targetCharacter] = tick()

		if settings.goreAndBlood.Value == true then
			local _ = targetCharacter:WaitForChild("HumanoidRootPart") -- only waits; the value is never read
			local torsoPart = targetCharacter:WaitForChild("torso"):WaitForChild("torso")
			local bloodAttachment = particlesStorage:WaitForChild("blood"):Clone()
			local bloodDrops = {}
			if collectionService:HasTag(targetCharacter, "metalsonic") then
				bloodAttachment.blood.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0))
				bloodAttachment.blood_2.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0))
			end
			-- spawns one drop that falls until it hits a valid surface
			local function spawnBloodDrop()
				local bloodDrop = localStorage.bloodPart:Clone()
				bloodDrop.Velocity = Vector3.new(math.random(-10, 10), 0, math.random(-10, 10))
				bloodDrop.CFrame = targetCharacter:GetPivot()
				bloodDrop.Parent = currentMap
				table.insert(bloodDrops, bloodDrop)
				local dropConnection = nil
				local dropBusy = false
				dropConnection = runService.RenderStepped:Connect(function()
					if dropBusy == false then
						dropBusy = true
						-- FIX START: force gravity and a strict raycast check
						bloodDrop.Velocity = bloodDrop.Velocity - Vector3.new(0, 1.5, 0)

						local raycastParams = RaycastParams.new()
						raycastParams.FilterType = Enum.RaycastFilterType.Exclude
						raycastParams.FilterDescendantsInstances = {
							character,
							targetCharacter,
							collectionService:GetTagged("morphed"),
							bloodDrops
						}

						-- raycast downwards from the drop
						local groundHit = workspace:Raycast(bloodDrop.Position, Vector3.new(0, -4, 0), raycastParams)

						local isValidSurface = false
						if groundHit ~= nil then
							local hitPart = groundHit.Instance

							-- only let the blood land when the part is ANCHORED (part of the map)
							-- and visible and solid; this ignores players, moving hitboxes and accessories
							if hitPart.Anchored == true
								and hitPart.CanCollide == true
								and hitPart.Transparency < 1
								and hitPart.Name ~= "HumanoidRootPart" then
								isValidSurface = true
							end
						end

						if isValidSurface then
							local splat = localStorage.blood:Clone()
							local sizeScale = math.random(2, 5) / 10
							local splatSize = Vector3.new((splat.Size.X + math.random(0, 25) / 10) * sizeScale, splat.Size.Y, (splat.Size.Z + math.random(0, 25) / 10) * sizeScale)
							local rotation = module.getRotationBetween(splat.CFrame.UpVector, groundHit.Normal)
							local splatTween = tweenService:Create(splat, bloodSplatTweenInfo, {
								Size = splatSize
							})
							if collectionService:HasTag(targetCharacter, "metalsonic") then
								splat.Color = Color3.fromRGB(0, 0, 0)
							end
							splat.splat.PlaybackSpeed = math.random(80, 120) / 100
							splat.splat:Play()
							splat.bloodAttachment.blood:Emit(10)
							splat.Size = Vector3.new(0, 0, 0, 0)
							splat.Position = groundHit.Position
							splat.CFrame = splat.CFrame * rotation
							splat.Parent = currentMap
							splatTween:Play()
							dropConnection:Disconnect()
							dropConnection = nil
						end
						-- FIX END
						task.wait(0.1)
						dropBusy = false
					end
				end)
				debris:AddItem(bloodDrop, 3)
			end
			spawnBloodDrop()
			spawnBloodDrop = nil
			bloodAttachment.Parent = torsoPart
			bloodAttachment.WorldCFrame = torsoPart.CFrame
			bloodAttachment.blood:Emit(12)
			bloodAttachment.blood_2:Emit(100)
			debris:AddItem(bloodAttachment, 3)
		end
	end

	-- hit sparks on the character's torso (root part as a fallback), so decoys, clones and skins
	-- are supported as well
	function module.regularHitParticles(targetCharacter)
		if not targetCharacter then return end

		local torsoFolder = targetCharacter:FindFirstChild("torso")
		local hitPart = (torsoFolder and torsoFolder:FindFirstChild("torso")) or targetCharacter:FindFirstChild("HumanoidRootPart")
		if not hitPart then return end

		local hitAsset = particlesStorage:FindFirstChild("hit")
		if not hitAsset then return end

		local hitAttachment = hitAsset:Clone()
		hitAttachment.Parent = hitPart
		hitAttachment.WorldCFrame = hitPart.CFrame

		if hitAttachment:FindFirstChild("strikes") then
			hitAttachment.strikes:Emit(10)
		end
		debris:AddItem(hitAttachment, 3)
	end

	function module.playHitAnimation()
		animator.requestHitAnimation():Play(0.2)
	end

	function module.playHardBlockAnimation()
		local animatorModule = require(script.Parent.Parent.Parent:WaitForChild("animator"))
		if animatorModule and animatorModule.requestHardBlockAnimation then
			animatorModule.requestHardBlockAnimation():Play(0.2, nil, 0.8)
		end
	end

	-- [NEW] corrected evade ghost logic: a neon blue copy of every visible body part is left
	-- behind and fades out in 0.5 s; the evade animation only plays for the local character
	function module.playEvadeAnimation(targetCharacter)
		if not targetCharacter then return end

		-- 1. capture the EXACT pose by creating the clone in the same frame
		local ghostFolder = Instance.new("Folder")
		ghostFolder.Name = "EvadeGhost_" .. targetCharacter.Name
		ghostFolder.Parent = workspace.CurrentCamera

		for _, part in ipairs(targetCharacter:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 1 then
				local wasArchivable = part.Archivable
				part.Archivable = true
				local clone = part:Clone()
				part.Archivable = wasArchivable

				if clone then
					-- remove scripts, physics and particles, keeping only the visual mesh
					for _, child in ipairs(clone:GetChildren()) do
						if not child:IsA("DataModelMesh") and not child:IsA("Decal") and not child:IsA("Texture") then
							child:Destroy()
						end
					end

					clone.Anchored = true
					clone.CanCollide = false
					clone.CanTouch = false
					clone.CanQuery = false
					clone.Massless = true
					clone.CFrame = part.CFrame

					-- evade energy look (neon light blue)
					clone.Color = Color3.fromRGB(0, 150, 255)
					clone.Material = Enum.Material.Neon
					clone.Transparency = 0.3

					if clone:IsA("MeshPart") then
						clone.TextureID = ""
					end

					clone.Parent = ghostFolder

					game:GetService("TweenService"):Create(clone, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Transparency = 1}):Play()

					local decal = clone:FindFirstChildOfClass("Decal")
					if decal then
						game:GetService("TweenService"):Create(decal, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Transparency = 1}):Play()
					end
				end
			end
		end
		game:GetService("Debris"):AddItem(ghostFolder, 0.6)

		-- 2. play the animation ONLY for our own local character
		if targetCharacter == character then
			local animatorModule = require(script.Parent.Parent.Parent:WaitForChild("animator"))
			if animatorModule and animatorModule.playEvadeAnimation then
				animatorModule.playEvadeAnimation()
			end
		end
	end

	-- fire tornado of a "spinning" / "thiefSpinning" character: emitter bursts on its collision
	-- part plus an upright tornado mesh under the root part; both end when the tag is removed
	function module.setFireTornadoParticles(targetCharacter)
		if collectionService:HasTag(targetCharacter, "spinning") or collectionService:HasTag(targetCharacter, "thiefSpinning") then -- [FIX ISOLATION]
			local torsoFolder = targetCharacter:FindFirstChild("torso")
			local collision = torsoFolder and torsoFolder:FindFirstChild("collision")
			local hrp = targetCharacter:FindFirstChild("HumanoidRootPart")

			if collision then
				-- safe WaitForChild (2 s timeout)
				local specks = collision:WaitForChild("specks", 2)
				local fire = collision:WaitForChild("fire", 2)
				local spikes = collision:WaitForChild("spikes", 2)

				if specks and specks:IsA("ParticleEmitter") then specks:Emit(50) end
				if fire and fire:IsA("ParticleEmitter") then fire.Enabled = true end
				if spikes and spikes:IsA("ParticleEmitter") then spikes.Enabled = true end
			end

			-- [NEW] firm anti-tilt visual: fire tornado mesh
			local visualMeshConn = nil
			local meshClone = nil

			if hrp and torsoFolder and torsoFolder:FindFirstChild("torso") then
				local actualTorso = torsoFolder.torso
				local localStorageFolder = game:GetService("ReplicatedStorage"):FindFirstChild("localStorage")
				local tornadoPrefab = localStorageFolder and localStorageFolder:FindFirstChild("fireTornado")

				if tornadoPrefab then
					meshClone = tornadoPrefab:Clone()
					meshClone.Name = "FirmFireTornadoVisual"
					meshClone.Anchored = true -- isolating its physics avoids ghost weight
					meshClone.CanCollide = false
					meshClone.CanTouch = false
					meshClone.CanQuery = false
					meshClone.Massless = true
					meshClone.Parent = hrp -- the clean relationship is kept

					-- free camera render (tilt locked, strict copy of the torso's animated yaw)
					visualMeshConn = game:GetService("RunService").RenderStepped:Connect(function()
						if not meshClone or not meshClone.Parent or not actualTorso or not hrp.Parent then
							if visualMeshConn then visualMeshConn:Disconnect() end
							return
						end

						-- catch the pure frontal orientation ((1, 0, 1) removes any diagonal tilt and drops)
						local flatLook = actualTorso.CFrame.LookVector * Vector3.new(1, 0, 1)
						if flatLook.Magnitude > 0.001 then
							flatLook = flatLook.Unit
							meshClone.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flatLook)
						else
							-- natural fallback
							meshClone.CFrame = CFrame.new(hrp.Position)
						end
					end)
				end
			end

			local tornadoTagRemovedConnection = nil
			do
				local tornadoTagRemovedConnectionCopy = tornadoTagRemovedConnection

				local function cleanupTornadoParticles(removedChar)
					if removedChar == targetCharacter then
						if tornadoTagRemovedConnectionCopy then tornadoTagRemovedConnectionCopy:Disconnect() tornadoTagRemovedConnectionCopy = nil end

						-- stop the visual fix injection
						if visualMeshConn then visualMeshConn:Disconnect() visualMeshConn = nil end
						if meshClone then meshClone:Destroy() end

						if collision then
							local fire = collision:FindFirstChild("fire")
							local spikes = collision:FindFirstChild("spikes")
							if fire and fire:IsA("ParticleEmitter") then fire.Enabled = false end
							if spikes and spikes:IsA("ParticleEmitter") then spikes.Enabled = false end
						end
					end
				end

				if collectionService:HasTag(targetCharacter, "spinning") then
					tornadoTagRemovedConnectionCopy = collectionService:GetInstanceRemovedSignal("spinning"):Connect(cleanupTornadoParticles)
				else
					tornadoTagRemovedConnectionCopy = collectionService:GetInstanceRemovedSignal("thiefSpinning"):Connect(cleanupTornadoParticles)
				end
			end
		end
	end

	-- Blaze's heat wave: specks burst and fire on both hands for 1 s
	function module.setHeatWaveParticles(targetCharacter)
		local arm1 = targetCharacter.arm1
		local arm2 = targetCharacter.arm2
		local hand = arm1.hand.hand
		local hand2 = arm2.hand.hand2
		hand.specks:Emit(30)
		hand.fire.Enabled = true
		hand2.specks:Emit(30)
		hand2.fire.Enabled = true
		task.delay(1, function()
			hand.fire.Enabled = false
			hand2.fire.Enabled = false
		end)
	end

	-- heat wave punch: a smoke puff on the first hand; when the fist ray hits the ground, the
	-- impact model copies the hit material and 3-5 debris pieces fly up
	function module.setHeatWavePunchParticles(targetCharacter)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = {
			character,
			collectionService:GetTagged("morphed")
		}
		local arm1 = targetCharacter.arm1
		local arm2 = targetCharacter.arm2
		local hand = arm1.hand.hand
		local hand2 = arm2.hand.hand2
		local groundHit = workspace:Raycast(hand.Position + Vector3.new(0, 2, 0, 0), Vector3.new(0, -5, 0, 0), raycastParams)
		local smokeAttachment = particlesStorage.smoke_2:Clone()
		if groundHit ~= nil then
			local impactModel = localStorage.impact:Clone()
			local hitInstance = groundHit.Instance
			impactModel.Parent = currentMap
			impactModel:PivotTo(CFrame.new(groundHit.Position))
			impactModel.CFrame = impactModel.CFrame * CFrame.Angles(1.5707963267948966, 0, 0)
			impactModel.Position = impactModel.Position + Vector3.new(0, 0.5, 0, 0)
			impactModel.Material = groundHit.Material
			impactModel.Color = groundHit.Instance.Color
			impactModel.MaterialVariant = tostring(hitInstance.MaterialVariant)
			for _ = math.random(3, 5), 0, -1 do
				local debrisPiece = localStorage.stuff:Clone()
				debrisPiece.Material = groundHit.Material
				debrisPiece.Color = groundHit.Instance.Color
				debrisPiece.MaterialVariant = tostring(hitInstance.MaterialVariant)
				debrisPiece.Parent = currentMap
				debrisPiece:PivotTo(CFrame.new(impactModel.Position))
				debrisPiece.Orientation = Vector3.new(math.random(-360, 360), math.random(-360, 360), math.random(-360, 360))
				debrisPiece.Velocity = Vector3.new(math.random(-20, 20), 50, math.random(-20, 20))
			end
		end
		hand.fire.Enabled = false
		hand2.fire.Enabled = false
		smokeAttachment.Parent = hand
		smokeAttachment.smoke:Emit(30)
		debris:AddItem(smokeAttachment, 2)
	end

	-- the heat wave attachment is put on the hit character; the local player, when hit, is pushed
	-- towards the projectile (re-aimed every Heartbeat while it lives) and plays the pushed
	-- animation (its track is requested from the animator on every call). Everything is undone
	-- when the projectile is destroyed
	function module.setHeatWaveTarget(targetCharacter, projectile)
		local rootPart = targetCharacter:WaitForChild("HumanoidRootPart")
		local pushVelocity = Instance.new("LinearVelocity")
		local heatWaveAttachment = particlesStorage.heatWave:Clone()
		local pushedTrack = animator.requestPushedAnimation()
		local heartbeatConnection = nil
		local destroyingConnection = nil
		if targetCharacter == character then
			local projectileAttachment = projectile:WaitForChild("attachment")
			local aimCFrame = CFrame.new(humanoidRootPart.Position, projectileAttachment.WorldPosition)
			local aimBusy = false
			pushVelocity.Name = "knocked"
			pushVelocity.VectorVelocity = aimCFrame.LookVector * 50
			pushVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
			pushVelocity.MaxForce = 65000
			pushVelocity.Parent = humanoidRootPart
			pushedTrack:Play(0.2)
			do
				local aimCFrameCopy, aimBusyCopy = aimCFrame, aimBusy
				heartbeatConnection = runService.Heartbeat:Connect(function()
					if aimBusyCopy == false then
						aimBusyCopy = true
						aimCFrameCopy = CFrame.new(humanoidRootPart.Position,
							(Vector3.new(projectileAttachment.WorldPosition.X, humanoidRootPart.Position.Y, projectileAttachment.WorldPosition.Z)))
						pushVelocity.VectorVelocity = aimCFrameCopy.LookVector * 50
						task.wait(0.1)
						aimBusyCopy = false
					end
				end)
			end
		end
		heatWaveAttachment.heatWave.Enabled = true
		heatWaveAttachment.fire.Enabled = true
		heatWaveAttachment.Parent = rootPart
		destroyingConnection = projectile.Destroying:Connect(function()
			destroyingConnection:Disconnect()
			destroyingConnection = nil
			if heartbeatConnection ~= nil then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end
			pushVelocity:Destroy()
			if targetCharacter == character then
				pushedTrack:Stop(0.2)
			end
			heatWaveAttachment.heatWave.Enabled = false
			heatWaveAttachment.fire.Enabled = false
			task.delay(1, function()
				heatWaveAttachment:Destroy()
			end)
		end)
	end

	function module.healingParticles(targetCharacter)
		local rootPart = targetCharacter:WaitForChild("HumanoidRootPart")
		local torsoPart = targetCharacter:WaitForChild("torso"):WaitForChild("torso")
		if torsoPart:FindFirstChild("healingParticles") == nil then
			local healingAttachment = particlesStorage:WaitForChild("healing"):Clone()
			healingAttachment.Name = "healingParticles"
			healingAttachment.Parent = torsoPart
			healingAttachment.WorldCFrame = torsoPart.CFrame + rootPart.CFrame.LookVector * 1
			healingAttachment.light.Enabled = true
			healingAttachment.sparkles.Enabled = true
			healingAttachment.circles.Enabled = true
		end
	end

	function module.stopHealingParticles(targetCharacter)
		local healingAttachment = targetCharacter:WaitForChild("torso"):WaitForChild("torso"):FindFirstChildOfClass("Attachment")
		if healingAttachment ~= nil and healingAttachment.Name == "healingParticles" then
			healingAttachment.light.Enabled = false
			healingAttachment.sparkles.Enabled = false
			healingAttachment.circles.Enabled = false
			debris:AddItem(healingAttachment, 2)
			return
		else
			return
		end
	end

	-- burst of healed particles on the torso; the local player additionally gets a green border
	-- image and a 0.5 s flash of blur and colour correction
	function module.healedParticles(targetCharacter)
		local torsoFolder = targetCharacter:FindFirstChild("torso")
		if not torsoFolder then return end
		local actualTorso = torsoFolder:FindFirstChild("torso")
		if not actualTorso then return end

		local healedTemplate = particlesStorage:FindFirstChild("healed")
		if not healedTemplate then return end

		local healedAttachment = healedTemplate:Clone()
		healedAttachment.Parent = actualTorso

		-- [FIX] FindFirstChild so a missing particle cannot crash the effect
		if healedAttachment:FindFirstChild("healingWave1") then healedAttachment.healingWave1:Emit(5) end
		if healedAttachment:FindFirstChild("healingWave2") then healedAttachment.healingWave2:Emit(5) end
		if healedAttachment:FindFirstChild("sparks") then healedAttachment.sparks:Emit(30) end
		if healedAttachment:FindFirstChild("starSparks") then healedAttachment.starSparks:Emit(20) end
		if healedAttachment:FindFirstChild("soundEffect") then healedAttachment.soundEffect:Play() end

		debris:AddItem(healedAttachment, 3)

		if targetCharacter == character then
			screenEffects.createImage("healedBorder", "rbxassetid://15902674337", Color3.fromRGB(0, 255, 0), 0, false)
			local blurSizeTween = tweenService:Create(blur, healedFlashTweenInfo, {
				Size = blur.Size
			})
			local tintTween = tweenService:Create(colorCorrection, healedFlashTweenInfo, {
				TintColor = colorCorrection.TintColor
			})
			blur.Size = 0
			colorCorrection.TintColor = Color3.fromRGB(255, 255, 255)
			blurSizeTween:Play()
			tintTween:Play()
			screenEffects.removeImage("healedBorder", true, true)
		end
	end

	-- shield bubble attachment on a character that has a shieldHealth value in displayPlayers;
	-- every change of the value plays the stun sound (plus the damaged sound and a burst while
	-- it is above 0) and destroying the value ends the connections. The device screen of the
	-- caster turns green
	function module.createShield(targetCharacter, shieldName, casterCharacter)
		local playerFolder = displayPlayers[targetCharacter.Name]
		if playerFolder and playerFolder:FindFirstChild("shieldHealth") then
			local shieldHealth = playerFolder.shieldHealth
			local torsoFolder = targetCharacter:FindFirstChild("torso")
			local torsoPart = torsoFolder and torsoFolder:FindFirstChild("torso")
			if not torsoPart then return end -- no torso: cancelled

			local shieldAttachment = particlesStorage:WaitForChild(shieldName):Clone()

			-- [FIX] no WaitForChild on 'device': a character (like Sally Spectr) may not have one
			local device = nil
			local arm1 = casterCharacter:FindFirstChild("arm1")
			if arm1 then
				device = arm1:FindFirstChild("device")
			end

			local healthChangedConnection = nil
			local destroyingConnection = nil
			healthChangedConnection = shieldHealth:GetPropertyChangedSignal("Value"):Connect(function()
				if shieldHealth.Value > 0 then
					shieldAttachment.damaged:Play()
					shieldAttachment.brokenParticles:Emit(30)
				end
				shieldAttachment.stun:Play()
			end)
			do
				local healthChangedConnectionCopy, destroyingConnectionCopy = healthChangedConnection, destroyingConnection
				destroyingConnectionCopy = shieldHealth.Destroying:Connect(function()
					destroyingConnectionCopy:Disconnect()
					destroyingConnectionCopy = nil
					healthChangedConnectionCopy:Disconnect()
					healthChangedConnectionCopy = nil
				end)
				if device and device:FindFirstChild("screen") then
					device.screen.Color = Color3.fromRGB(0, 255, 0)
				end
				shieldAttachment.Parent = torsoPart
				if shieldAttachment:FindFirstChild("brokenParticles") then
					shieldAttachment.brokenParticles.Enabled = false
				end
				shieldAttachment.bubble.Enabled = true
				if shieldAttachment:FindFirstChild("secondaryBubble") then
					shieldAttachment.secondaryBubble.Enabled = true
				end
				shieldAttachment.enabled:Play()
				shieldAttachment.used:Play()
			end
		end
	end

	-- special action of the local player's shield while in the air: the water shield dives down
	-- (165 studs/s) and bounces off the ground (60 % higher when landing on an EXE), the fire
	-- shield dashes forward; the server is told through "doShieldActionEffect"
	function module.doShieldAction(targetCharacter, shieldName)
		local _ = targetCharacter:WaitForChild("torso"):WaitForChild("torso"):WaitForChild(shieldName) -- only waits; never read
		if shieldName == "waterShield" then
			if targetCharacter == character and humanoid.FloorMaterial == Enum.Material.Air then
				local boostVelocity = Instance.new("LinearVelocity")
				local floorMaterialConnection = nil
				boostVelocity.Name = "waterShieldBoost"
				boostVelocity.VectorVelocity = Vector3.new(0, -165, 0, 0)
				boostVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
				boostVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
				boostVelocity.MaxAxesForce = Vector3.new(0, 20000, 0, 0)
				boostVelocity.Parent = humanoidRootPart
				floorMaterialConnection = humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
					if humanoid.FloorMaterial ~= Enum.Material.Air then
						floorMaterialConnection:Disconnect()
						floorMaterialConnection = nil
						module.doShieldActionEffect(targetCharacter, "waterShield")
						abilitiesRemote:FireServer("doShieldActionEffect")

						-- [MODIFICATION] detect a landing on an EXE to power up the bounce
						local bounceMultiplier = 1
						local rayParams = RaycastParams.new()
						rayParams.FilterDescendantsInstances = {targetCharacter} -- ignore the player
						rayParams.FilterType = Enum.RaycastFilterType.Exclude

						-- ray straight down to see what we are standing on
						local hitResult = workspace:Raycast(humanoidRootPart.Position, Vector3.new(0, -6, 0), rayParams)

						if hitResult and hitResult.Instance then
							local hitModel = hitResult.Instance:FindFirstAncestorOfClass("Model")
							if hitModel and hitModel:HasTag("exe") then
								-- confirmed landing on the Exe: bounce 60 % higher
								bounceMultiplier = 1.6
							end
						end

						local upwardSpeed = math.abs(humanoidRootPart.AssemblyLinearVelocity.Y)
						-- apply the multiplier to the bounce
						boostVelocity.VectorVelocity = Vector3.new(0, upwardSpeed * 0.36 * bounceMultiplier, 0)

						task.delay(0.5, function()
							boostVelocity:Destroy()
						end)
					end
				end)
				return
			end
		elseif shieldName == "fireShield" and targetCharacter == character and humanoid.FloorMaterial == Enum.Material.Air then
			local dashVelocity = Instance.new("LinearVelocity")
			dashVelocity.Name = "linearVelocity"
			dashVelocity.VectorVelocity = humanoidRootPart.CFrame.LookVector * 150
			dashVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
			dashVelocity.MaxForce = 20000
			dashVelocity.Parent = humanoidRootPart
			module.doShieldActionEffect(targetCharacter, "fireShield")
			abilitiesRemote:FireServer("doShieldActionEffect")
			debris:AddItem(dashVelocity, 0.25)
		end
	end

	-- squashes the bubble of a shield attachment from 40 % to 0 over a few frames; plays the
	-- bounce (water) or boost sound and a burst (fire)
	function module.doShieldActionEffect(targetCharacter, shieldName)
		local shieldAttachment = targetCharacter:WaitForChild("torso"):WaitForChild("torso"):WaitForChild(shieldName)
		local bubble = shieldAttachment:FindFirstChild("bubble")
		if bubble ~= nil then
			local squash = 40
			local squashBusy = false
			local renderSteppedConnection = nil
			if shieldName == "waterShield" then
				shieldAttachment.bounce:Play()
			elseif shieldName == "fireShield" then
				shieldAttachment.boost:Play()
				shieldAttachment.brokenParticles:Emit(20)
			end
			bubble.Squash = NumberSequence.new(-squash / 100, -squash / 100)
			do
				local squashCopy, squashBusyCopy, renderSteppedConnectionCopy = squash, squashBusy, renderSteppedConnection
				renderSteppedConnectionCopy = runService.RenderStepped:Connect(function()
					if squashBusyCopy == false then
						squashBusyCopy = true
						if squashCopy > 5 then
							squashCopy = squashCopy - 5
						else
							squashCopy = 0
							renderSteppedConnectionCopy:Disconnect()
							renderSteppedConnectionCopy = nil
						end
						if bubble ~= nil then
							bubble.Squash = NumberSequence.new(-squashCopy / 100, -squashCopy / 100)
						end
						task.wait(0.05)
						squashBusyCopy = false
					end
				end)
			end
		end
	end

	-- removes a shield from a character: the caster's device screen turns red, the loop sound
	-- stops, the bubbles are destroyed and the broken sounds / particles play
	function module.removeShield(targetCharacter, casterCharacter, shieldName)
		local _ = displayPlayers[targetCharacter.Name] -- never read
		local torsoMesh = targetCharacter:WaitForChild("torso", 5) and targetCharacter.torso:WaitForChild("torso", 5)
		if not torsoMesh then return end

		local shieldAttachment = torsoMesh:FindFirstChild(shieldName) -- FindFirstChild avoids infinite yields

		if casterCharacter and casterCharacter:FindFirstChild("arm1") and casterCharacter.arm1:FindFirstChild("device") then
			casterCharacter.arm1.device.screen.Color = Color3.fromRGB(255, 89, 89)
		end

		if shieldAttachment then
			-- stop the continuous sound loop
			if shieldAttachment:FindFirstChild("enabled") then
				shieldAttachment.enabled:Stop()
			end

			-- destroy / switch off the visual bubbles immediately
			if shieldAttachment:FindFirstChild("bubble") then shieldAttachment.bubble:Destroy() end
			if shieldAttachment:FindFirstChild("secondaryBubble") then shieldAttachment.secondaryBubble:Destroy() end

			-- move the breaking sounds to the torso so they finish playing
			if shieldAttachment:FindFirstChild("broken") then
				local sfx = shieldAttachment.broken
				sfx.Parent = torsoMesh
				sfx:Play()
				task.delay(3, function() if sfx then sfx:Destroy() end end)
			end
			if shieldAttachment:FindFirstChild("brokenB") then
				local sfxB = shieldAttachment.brokenB
				sfxB.Parent = torsoMesh
				sfxB:Play()
				task.delay(3, function() if sfxB then sfxB:Destroy() end end)
			end

			-- emit the burst particles
			if shieldAttachment:FindFirstChild("brokenParticles") then
				shieldAttachment.brokenParticles.Enabled = true
				shieldAttachment.brokenParticles:Emit(50)
			end

			-- destroy the local attachment safely after emitting
			task.delay(0.5, function()
				if shieldAttachment and shieldAttachment.Parent then
					shieldAttachment:Destroy()
				end
			end)
		end
	end

	-- arm cannon charging: the neon parts turn yellow (3 s) and the arcs / charging emitters start
	function module.setCannonStartupParticles(targetCharacter)
		local cannonMain = targetCharacter:WaitForChild("cannonMain")
		local neon1 = targetCharacter:WaitForChild("neon1")
		local position = cannonMain:WaitForChild("position")
		local colorTween = tweenService:Create(targetCharacter.neon1, chargingColorTweenInfo, {
			Color = Color3.fromRGB(248, 217, 109)
		})
		local colorConnection = nil
		colorConnection = neon1:GetPropertyChangedSignal("Color"):Connect(function()
			if neon1.Color == Color3.fromRGB(0, 0, 0) then
				colorConnection:Disconnect()
				colorConnection = nil
				colorTween:Cancel()
				colorTween = nil
			end
		end)
		colorTween:Play()
		position.arcs.Enabled = true
		position.charging.Enabled = true
	end

	function module.setCannonChargedParticles(targetCharacter)
		local position = targetCharacter:WaitForChild("cannonMain"):WaitForChild("position")
		position.arcs.Enabled = false
		position.charging.Enabled = false
		position.charged.Enabled = true
		position.charged:Emit(20)
	end

	function module.stopCannonParticles(targetCharacter)
		local cannonMain = targetCharacter:WaitForChild("cannonMain")
		local neon1 = targetCharacter:WaitForChild("neon1")
		local position = cannonMain:WaitForChild("position")
		neon1.Color = Color3.fromRGB(0, 0, 0)
		position.arcs.Enabled = false
		position.charging.Enabled = false
		position.charged.Enabled = false
	end

	function module.setArmCannonAboutToShootParticles(targetCharacter)
		local torsoPart = targetCharacter:WaitForChild("torso"):WaitForChild("torso")
		targetCharacter:WaitForChild("arm1"):WaitForChild("armCannon"):WaitForChild("cannonMain"):WaitForChild("position").aboutToShoot:Emit(20)
		torsoPart.cannonAboutToShoot:Play()
	end

	-- laser beam part from origin to targetPosition (aimed at targetCharacter's root part when it
	-- is at least 5 studs away); with invisible == false the beam stays visible and then tweens
	-- to flat (Size.Y = 0) and transparency 1 after fadeDelay, otherwise it is created transparent;
	-- returnPart hands the part back instead of adding it to Debris
	function module.setLaser(origin, thickness, color, targetPosition, length, targetCharacter, fadeDelay, invisible, returnPart)
		local laserPart = localStorage.laser:Clone()
		local targetRootPart = targetCharacter and targetCharacter:WaitForChild("HumanoidRootPart")
		local targetDistance = targetRootPart and (targetPosition - targetRootPart.Position).Magnitude
		if length > 1000 then
			length = 1000
		end
		if targetDistance ~= nil and targetDistance >= 5 then
			targetPosition = targetRootPart.Position + Vector3.new(math.random(-1, 1), math.random(-1, 1), math.random(-1, 1))
		end
		laserPart.Color = color
		laserPart.Size = Vector3.new(thickness, thickness, length)
		laserPart.CFrame = CFrame.new(origin, targetPosition) * CFrame.new(0, 0, -length / 2)
		laserPart.Parent = currentMap
		if invisible == false then
			local transparencyTween = tweenService:Create(laserPart, laserTweenInfo, {
				Transparency = 1
			})
			local sizeTween = tweenService:Create(laserPart, laserTweenInfo, {
				Size = Vector3.new(laserPart.Size.X, 0, laserPart.Size.Z)
			})
			task.delay(fadeDelay, function()
				sizeTween:Play()
				transparencyTween:Play()
			end)
		else
			laserPart.Transparency = 1
		end
		if returnPart == true then
			return laserPart
		else
			debris:AddItem(laserPart, 3)
			return
		end
	end

	-- Tails' arm cannon laser: unless instant, the hit plays sparks, strikes, a sound and a light
	-- flash on the cannon; a hit sound is attached to the target (skipped on stunned targets
	-- unless forceSound is true)
	function module.setCannonLaser(shooter, targetPosition, length, targetCharacter, returnLaser, instant, forceSound)
		local cannonMain = shooter:WaitForChild("arm1"):WaitForChild("armCannon"):WaitForChild("cannonMain")
		local position = cannonMain:WaitForChild("position")
		local cannonEffect = particlesStorage.cannonEffect:Clone()
		local holderPart = particlesStorage.part:Clone()
		local laserPart = module.setLaser(position.WorldPosition, 0.4, Color3.fromRGB(255, 255, 150), targetPosition, length, targetCharacter, 0, instant, true)
		local brightnessTween = tweenService:Create(cannonMain.light, lightBrightnessTweenInfo, {
			Brightness = 0
		})
		holderPart.Parent = currentMap
		holderPart.Position = targetPosition
		cannonEffect.Parent = holderPart
		cannonEffect.WorldPosition = targetPosition
		if instant ~= true then
			if targetCharacter ~= nil and targetCharacter ~= character and (targetPosition - targetCharacter.PrimaryPart.Position).Magnitude >= 5 then
				targetPosition = targetCharacter.PrimaryPart.Position
			end
			if targetCharacter ~= nil and (forceSound == true or not collectionService:HasTag(targetCharacter, "stunned")) then
				local hitSound = Instance.new("Sound")
				hitSound.SoundId = "rbxassetid://" .. 8421058187
				hitSound.Volume = 2
				hitSound.PlaybackSpeed = 1.8
				hitSound.RollOffMinDistance = 150
				hitSound.Parent = targetCharacter.PrimaryPart
				task.delay(0.5, function()
					hitSound:Play()
				end)
				debris:AddItem(hitSound, 1)
			end
			cannonEffect.sparks:Emit(1)
			cannonEffect.strikes:Emit(10)
			cannonEffect.soundEffect:Play()
			cannonMain.light.Brightness = 4
			cannonMain.light.Enabled = true
			brightnessTween:Play()
			task.delay(0.5, function()
				brightnessTween:Cancel()
				brightnessTween = nil
				cannonMain.light.Enabled = false
			end)
			cannonMain.position.smoke.Enabled = true
			task.delay(0.7, function()
				cannonMain.position.smoke.Enabled = false
			end)
		end
		debris:AddItem(cannonEffect, 5)
		if returnLaser == true then
			return laserPart
		else
			return
		end
	end

	-- zapper charging: every part of the "color" folder tweens to cyan (3 s) until its colour
	-- is set to black or cyan by something else
	function module.setZapperChargingParticles(targetCharacter)
		local colorFolder = targetCharacter:WaitForChild("color")
		local blackColor = Color3.fromRGB(0, 0, 0)
		local cyanColor = Color3.fromRGB(0, 255, 255)
		for _, part in pairs(colorFolder:GetChildren()) do
			local colorTween = tweenService:Create(part, chargingColorTweenInfo, {
				Color = cyanColor
			})
			local colorConnection = nil
			do
				local colorTweenCopy, colorConnectionCopy = colorTween, colorConnection
				colorConnectionCopy = part:GetPropertyChangedSignal("Color"):Connect(function()
					if part.Color == blackColor or part.Color == cyanColor then
						colorTweenCopy:Cancel()
						colorTweenCopy = nil
						colorConnectionCopy:Disconnect()
						colorConnectionCopy = nil
					end
				end)
				colorTweenCopy:Play()
			end
		end
	end

	function module.setZapperChargedParticles(targetCharacter)
		local position = targetCharacter:WaitForChild("barrel"):WaitForChild("position")
		position.charged.Enabled = true
		position.smallSparks.Enabled = false
		position.smallSparks:Emit(30)
	end

	function module.stopZapperParticles(targetCharacter)
		local position = targetCharacter:WaitForChild("barrel"):WaitForChild("position")
		local colorFolder = targetCharacter:WaitForChild("color")
		position.charged.Enabled = false
		position.smallSparks.Enabled = false
		for _, part in pairs(colorFolder:GetChildren()) do
			part.Color = Color3.fromRGB(0, 0, 0)
		end
	end

	-- Eggman's zapper laser (same contract as setCannonLaser)
	function module.setZapperLaser(shooter, targetPosition, length, targetCharacter, returnLaser, instant, forceSound)
		local barrel = shooter:WaitForChild("arm1"):WaitForChild("zapper").barrel
		local position = barrel.position
		local zapperEffect = particlesStorage.zapperEffect:Clone()
		local holderPart = particlesStorage.part:Clone()
		local laserPart = module.setLaser(position.WorldPosition, 0.1, Color3.fromRGB(150, 255, 255), targetPosition, length, targetCharacter, 0, instant, true)
		local brightnessTween = tweenService:Create(barrel.light, lightBrightnessTweenInfo, {
			Brightness = 0
		})
		holderPart.Parent = currentMap
		holderPart.Position = targetPosition
		zapperEffect.Parent = holderPart
		zapperEffect.WorldPosition = targetPosition
		if instant ~= true then
			if targetCharacter ~= nil and targetCharacter ~= character and (targetPosition - targetCharacter.PrimaryPart.Position).Magnitude >= 5 then
				targetPosition = targetCharacter.PrimaryPart.Position
			end
			if targetCharacter ~= nil and (forceSound == true or not collectionService:HasTag(targetCharacter, "stunned")) then
				local hitSound = Instance.new("Sound")
				hitSound.SoundId = "rbxassetid://" .. 8421058187
				hitSound.Volume = 2
				hitSound.PlaybackSpeed = 1.8
				hitSound.RollOffMinDistance = 150
				hitSound.Parent = targetCharacter.PrimaryPart
				task.delay(0.5, function()
					hitSound:Play()
				end)
				debris:AddItem(hitSound, 1)
			end
			barrel.light.Brightness = 4
			barrel.light.Enabled = true
			brightnessTween:Play()
			position.electricity:Emit(10)
			position.sparks:Emit(25)
			task.delay(0.5, function()
				brightnessTween:Cancel()
				brightnessTween = nil
				if barrel then
					if barrel:FindFirstChild("light") then
						barrel.light.Enabled = false
					end
				end
			end)
			zapperEffect.sparks:Emit(1)
			zapperEffect.strikes:Emit(10)
			zapperEffect.soundEffect:Play()
		end
		debris:AddItem(zapperEffect, 5)
		if returnLaser == true then
			return laserPart
		else
			return
		end
	end

	function module.setSelfDestructEffects(targetCharacter)
		local explosionAttachment = targetCharacter:WaitForChild("torso"):WaitForChild("torso"):WaitForChild("explosionAttachment")
		explosionAttachment.explosion1:Emit(30)
		explosionAttachment.explosion4:Emit(50)
		explosionAttachment.explosion5:Emit(3)
		explosionAttachment.explosion2.Enabled = true
		explosionAttachment.explosion3.Enabled = true
		explosionAttachment.explosion4.Enabled = true
		task.delay(0.3, function()
			explosionAttachment.explosion2.Enabled = false
			explosionAttachment.explosion3.Enabled = false
			explosionAttachment.explosion4.Enabled = false
		end)
	end

	-- Metal Sonic's grapple: a laser from the shooter's grapple structure that follows the
	-- target's root part every frame until the laser part is destroyed; unless instant, the hit
	-- plays sparks / a hit sound (not on stunned targets) and smoke on the structure
	function module.setGrappleProjectile(shooter, targetPosition, length, targetCharacter, returnLaser, instant)
		local structure = shooter:WaitForChild("arm1"):WaitForChild("grapple"):WaitForChild("structure")
		local position = structure:WaitForChild("position")
		local light = structure:WaitForChild("light")
		local cannonEffect = particlesStorage.cannonEffect:Clone()
		local holderPart = particlesStorage.part:Clone()
		local brightnessTween = tweenService:Create(light, lightBrightnessTweenInfo, {
			Brightness = 0
		})
		local targetRootPart = targetCharacter ~= nil and targetCharacter:FindFirstChild("HumanoidRootPart") or nil
		local shooterRootPart = shooter:FindFirstChild("HumanoidRootPart")
		local laserPart = module.setLaser(position.WorldPosition, 0.15, Color3.fromRGB(0, 0, 0), targetPosition, length, targetCharacter, 1, instant, true)
		local _ = position.WorldPosition -- never read
		local _ = targetPosition -- never read
		local destroyingConnection = nil
		local renderSteppedConnection = nil
		holderPart.Parent = currentMap
		holderPart.Position = targetPosition
		cannonEffect.Parent = holderPart
		cannonEffect.WorldPosition = targetPosition
		light.Brightness = 4
		light.Enabled = true
		brightnessTween:Play()
		destroyingConnection = laserPart.Destroying:Connect(function()
			destroyingConnection:Disconnect()
			destroyingConnection = nil
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end)
		renderSteppedConnection = runService.RenderStepped:Connect(function()
			if targetRootPart ~= nil and shooterRootPart ~= nil then
				targetPosition = shooterRootPart.Position
				length = (targetRootPart.Position - shooterRootPart.Position).Magnitude
				laserPart.Size = Vector3.new(0.15, 0.15, length)
				laserPart.CFrame = CFrame.new(position.WorldPosition, targetRootPart.Position) * CFrame.new(0, 0, -length / 2)
			end
		end)
		if instant ~= true then
			if targetCharacter ~= nil and targetCharacter ~= character and (targetPosition - targetRootPart.Position).Magnitude >= 3 then
				targetPosition = targetRootPart.Position
			end
			if targetCharacter ~= nil and not collectionService:HasTag(targetCharacter, "stunned") then
				local hitSound = Instance.new("Sound")
				hitSound.SoundId = "rbxassetid://" .. 8421058187
				hitSound.Volume = 2
				hitSound.PlaybackSpeed = 1.8
				hitSound.RollOffMinDistance = 150
				hitSound.Parent = targetCharacter.PrimaryPart
				task.delay(0.5, function()
					hitSound:Play()
				end)
				debris:AddItem(hitSound, 1)
			end
			position.smoke.Enabled = true
			task.delay(0.3, function()
				position.smoke.Enabled = false
			end)
		end
		position.electricity:Emit(7)
		position.smoke:Emit(5)
		position.specks:Emit(12)
		debris:AddItem(cannonEffect, 5)
		if returnLaser == true then
			return laserPart
		else
			return
		end
	end

	-- charge frames of a spindash (not stunned / knocked): the frames cycle once per frame while
	-- the spindash part is visible; being stunned or knocked hides it, which ends everything
	function module.setChargeSpindashEffect(targetCharacter)
		if not collectionService:HasTag(targetCharacter, "stunned") and not collectionService:HasTag(targetCharacter, "knocked") then
			local torsoFolder = targetCharacter.torso
			local spindash = torsoFolder:WaitForChild("spindash")
			local spindashHitbox = torsoFolder:WaitForChild("spindashHitbox")
			local chargeFrames = torsoFolder:WaitForChild("spindashChargeFrames")
			local spindashEffects = spindashHitbox:WaitForChild("spindashEffects")
			local transparencyConnection = nil
			local stunnedConnection = nil
			local knockedConnection = nil
			local renderSteppedConnection = nil
			local frameIndex = 1
			local busy = false
			-- shows charge frame `frameNumber` (0 = none) at half transparency, all others hidden
			local function showFrame(frameNumber)
				for _, frame in pairs(chargeFrames:GetChildren()) do
					if frame.Name == "frame" .. frameNumber then
						frame.Transparency = 0.5
					else
						frame.Transparency = 1
					end
				end
			end
			spindashEffects.smoke.Enabled = true
			transparencyConnection = spindash:GetPropertyChangedSignal("Transparency"):Connect(function()
				if spindash.Transparency ~= 0 then
					spindashEffects.smoke.Enabled = false
					transparencyConnection:Disconnect()
					transparencyConnection = nil
					stunnedConnection:Disconnect()
					stunnedConnection = nil
					knockedConnection:Disconnect()
					knockedConnection = nil
					renderSteppedConnection:Disconnect()
					renderSteppedConnection = nil
					showFrame(0)
					showFrame = nil
				end
			end)
			stunnedConnection = collectionService:GetInstanceAddedSignal("stunned"):Connect(function(stunnedCharacter)
				if stunnedCharacter == targetCharacter then
					spindash.Transparency = 1.1
				end
			end)
			knockedConnection = collectionService:GetInstanceAddedSignal("knocked"):Connect(function(knockedCharacter)
				if knockedCharacter == targetCharacter then
					spindash.Transparency = 1.1
				end
			end)
			renderSteppedConnection = runService.RenderStepped:Connect(function()
				if busy == false then
					busy = true
					if chargeFrames:FindFirstChild("frame" .. frameIndex + 1) then
						frameIndex = frameIndex + 1
					else
						frameIndex = 1
					end
					showFrame(frameIndex)
					task.wait(0)
					busy = false
				end
			end)
			return
		else
			return
		end
	end

	function module.setSpindash(targetCharacter)
		targetCharacter.torso:WaitForChild("spindash").Transparency = 0.5
	end

	function module.stopSpindash(targetCharacter)
		targetCharacter.torso:WaitForChild("spindash").Transparency = 1
	end

	-- blind debuff on the local player: the colour correction brightness drops to -2.5 and tweens
	-- back over 3.5 s; for 4 s a velocity constraint drives the root part at MoveDirection * 12
	-- (or * 18 and more, growing every 0.1 s, while running)
	function module.blindPlayer()
		local originalBrightness = colorCorrection.Brightness
		local brightnessTween = tweenService:Create(colorCorrection, debuffRestoreTweenInfo, {
			Brightness = originalBrightness
		})
		colorCorrection.Brightness = -2.5
		brightnessTween:Play()
		local blindVelocity = Instance.new("LinearVelocity")
		blindVelocity.Name = "blindDebuff"
		blindVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
		blindVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		blindVelocity.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
		blindVelocity.Parent = humanoidRootPart
		local busy = false
		local speed = 18
		local destroyingConnection = nil
		local steppedConnection = nil
		destroyingConnection = blindVelocity.Destroying:Connect(function()
			destroyingConnection:Disconnect()
			destroyingConnection = nil
			steppedConnection:Disconnect()
			steppedConnection = nil
		end)
		steppedConnection = runService.Stepped:Connect(function()
			if busy == false then
				busy = true
				speed = speed + 1
				if not collectionService:HasTag(character, "stunned") then
					if stats:GetAttribute("isRunning") == false or stats:GetAttribute("canRun") == false then
						blindVelocity.VectorVelocity = humanoid.MoveDirection * 12
					elseif stats:GetAttribute("isRunning") == true then
						blindVelocity.VectorVelocity = humanoid.MoveDirection * speed
					end
				end
				task.wait(0.1)
				busy = false
			end
		end)
		debris:AddItem(blindVelocity, 4)
	end

	local activeTailsBeams = {}

	-- keeps one continuous beam part (plus lights and a fire sound) on the shooter's cannon,
	-- re-aimed at targetPos every frame; a beam whose owner stops updating for 0.5 s is removed
	function module.syncTailsBeam(targetCharacter, targetPos)
		if not targetCharacter or not targetPos then return end
		local arm1 = targetCharacter:FindFirstChild("arm1")
		local cannonMain = arm1 and arm1:FindFirstChild("armCannon") and arm1.armCannon:FindFirstChild("cannonMain")
		if not cannonMain then return end

		local beamData = activeTailsBeams[targetCharacter]
		if not beamData then
			local beamPart = Instance.new("Part")
			beamPart.Name = "ContinuousBeam_" .. targetCharacter.Name
			beamPart.Color = Color3.fromRGB(255, 255, 150)
			beamPart.Material = Enum.Material.Neon
			beamPart.Anchored = true
			beamPart.CanCollide = false
			beamPart.CanTouch = false
			beamPart.CanQuery = false
			beamPart.Parent = workspace

			local light = Instance.new("PointLight")
			light.Color = Color3.fromRGB(255, 255, 150)
			light.Range = 25
			light.Brightness = 4
			light.Parent = cannonMain

			-- [NEW] light at the impact point
			local impactLightPart = Instance.new("Part")
			impactLightPart.Name = "ImpactLight_" .. targetCharacter.Name
			impactLightPart.Transparency = 1
			impactLightPart.Anchored = true
			impactLightPart.CanCollide = false
			impactLightPart.CanQuery = false
			impactLightPart.Size = Vector3.new(1,1,1)
			impactLightPart.Parent = workspace

			local impactLight = Instance.new("PointLight")
			impactLight.Color = Color3.fromRGB(255, 255, 150)
			impactLight.Range = 15
			impactLight.Brightness = 3
			impactLight.Parent = impactLightPart

			local fireSound = Instance.new("Sound")
			fireSound.SoundId = "rbxassetid://8421058187"
			fireSound.Volume = 2
			fireSound.Looped = false
			fireSound.Parent = cannonMain
			fireSound:Play()

			beamData = {
				part = beamPart,
				light = light,
				sound = fireSound,
				impactLightPart = impactLightPart,
				targetPos = targetPos,
				lastUpdate = tick(),
				connection = nil
			}
			activeTailsBeams[targetCharacter] = beamData

			-- [GLOBAL FIX] keeps the beam glued to the cannon at 60 fps
			beamData.connection = game:GetService("RunService").RenderStepped:Connect(function()
				-- limit widened to 0.5 s to ignore network drops
				if not targetCharacter.Parent or not cannonMain.Parent or tick() - beamData.lastUpdate > 0.5 then
					if beamData.connection then beamData.connection:Disconnect() end
					if beamData.part then beamData.part:Destroy() end
					if beamData.light then beamData.light:Destroy() end
					if beamData.sound then beamData.sound:Destroy() end
					if beamData.impactLightPart then beamData.impactLightPart:Destroy() end
					activeTailsBeams[targetCharacter] = nil
					return
				end

				local dist = (beamData.targetPos - cannonMain.Position).Magnitude
				beamData.part.Size = Vector3.new(0.6, 0.6, dist)
				beamData.part.CFrame = CFrame.lookAt(cannonMain.Position, beamData.targetPos) * CFrame.new(0, 0, -dist / 2)

				if beamData.impactLightPart then
					beamData.impactLightPart.Position = beamData.targetPos
				end
			end)
		end

		beamData.targetPos = targetPos
		beamData.lastUpdate = tick()
	end

	-- daze debuff on the local player: the colour correction and the blur (set to 20 first for
	-- the shock) tween back to normal over 1 s, with a safety reset 1.1 s later
	function module.dazePlayer()
		-- [CRITICAL FIX] restore the brightness
		-- the ColorCorrection is used to bring the light back to normal
		local restoreBrightness = tweenService:Create(colorCorrection, dazeRestoreTweenInfo, {
			Brightness = 0
		})
		restoreBrightness:Play()

		-- [CRITICAL FIX] restore the blur
		-- the destination is forced to 0 so the player regains sharpness.
		-- the initial impact is raised to 20 for the "shock" effect before it fades
		blur.Size = 20

		local restoreBlur = tweenService:Create(blur, dazeRestoreTweenInfo, {
			Size = 0
		})
		restoreBlur:Play()

		-- safety net: make sure everything is clean after the tween time (about 1 s)
		task.delay(1.1, function()
			if blur then blur.Size = 0 end
			if colorCorrection then colorCorrection.Brightness = 0 end
		end)
	end

	-- electrocution on a character: a shock attachment plus a velocity constraint on its root
	-- part (kept 3 s when strong, else 4 s; its speed starts at 10 / 8 and grows every 0.1 s,
	-- 12 when the local player is not running); the local player is desaturated and blurred
	-- meanwhile, and any "lunge" constraint on the local root part is disabled
	function module.electrocutePlayer(targetCharacter, strong)
		local rootPart = targetCharacter:WaitForChild("HumanoidRootPart")
		local blurSize = blur.Size
		local saturation = colorCorrection.Saturation
		local shockVelocity = Instance.new("LinearVelocity")
		local electricityAttachment = particlesStorage.electricity:Clone()
		local duration = 4
		local busy = false
		local speed = 8
		local blurSizeTween = tweenService:Create(blur, debuffRestoreTweenInfo, {
			Size = blurSize
		})
		local saturationTween = tweenService:Create(colorCorrection, debuffRestoreTweenInfo, {
			Saturation = saturation
		})
		local childAddedConnection = nil
		local destroyingConnection = nil
		local steppedConnection = nil
		if strong == true then
			duration = 3
			speed = 10
		end
		if character == targetCharacter then
			colorCorrection.Saturation = -1
			blur.Size = 10
			blurSizeTween:Play()
			saturationTween:Play()
		end
		electricityAttachment.Parent = rootPart
		electricityAttachment.Enabled = true
		electricityAttachment:Emit(40)
		shockVelocity.Name = "electricDebuff"
		shockVelocity.Attachment0 = rootPart:FindFirstChildOfClass("Attachment")
		shockVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		shockVelocity.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
		shockVelocity.Parent = rootPart
		childAddedConnection = humanoidRootPart.ChildAdded:Connect(function(addedChild)
			if addedChild.Name == "lunge" or addedChild.Name == "lungeSlowdown" then
				addedChild.Enabled = false
			end
		end)
		for _, child in pairs(humanoidRootPart:GetChildren()) do
			if child.Name == "lunge" or child.Name == "lungeSlowdown" then
				child.Enabled = false
			end
		end
		destroyingConnection = shockVelocity.Destroying:Connect(function()
			destroyingConnection:Disconnect()
			destroyingConnection = nil
			steppedConnection:Disconnect()
			steppedConnection = nil
			childAddedConnection:Disconnect()
			childAddedConnection = nil
			for _, child in pairs(humanoidRootPart:GetChildren()) do
				if child.Name == "lunge" or child.Name == "lungeSlowdown" then
					child.Enabled = true
				end
			end
			electricityAttachment.Enabled = false
			task.delay(1, function()
				electricityAttachment:Destroy()
			end)
		end)
		steppedConnection = runService.Stepped:Connect(function()
			if busy == false then
				busy = true
				speed = speed + 1
				if not collectionService:HasTag(character, "stunned") then
					if stats:GetAttribute("isRunning") == false or stats:GetAttribute("canRun") == false then
						shockVelocity.VectorVelocity = humanoid.MoveDirection * 12
					elseif stats:GetAttribute("isRunning") == true then
						shockVelocity.VectorVelocity = humanoid.MoveDirection * speed
					end
				end
				task.wait(0.08)
				busy = false
			end
		end)
		debris:AddItem(shockVelocity, duration)
	end

	-- tweens a flashbang's neon part to targetCFrame rotated 90 degrees around X over speed / 50 s
	function module.tweenFlashbangPosition(flashbang, targetCFrame, speed)
		local tweenInfo = TweenInfo.new(speed / 50, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
		tweenService:Create(flashbang.neon, tweenInfo, {
			CFrame = targetCFrame * CFrame.Angles(1.5707963267948966, 0, 0)
		}):Play()
	end

	function module.shootTurret(turret)
		local attachment = turret:WaitForChild("hole").attachment
		attachment.strike:Emit(3)
		attachment.sparks:Emit(8)
	end

	function module.repairTurret(turret)
		turret:WaitForChild("base").electricity:Emit(2)
	end

	function module.damageTurret(turret)
		local base = turret.base
		base.damaged:Play()
		base.repaired:Play()
		base.smoke:Emit(3)
		base.electricity:Emit(5)
	end

	-- a destroyed turret: explosion burst, fire and smoke for 10 s, rusty mesh parts
	function module.explodeTurret(turret)
		local base = turret:WaitForChild("base")
		base.shot:Destroy()
		base.destroyed:Play()
		base.fireSound:Play()
		base.attachment.explosion:Emit(10)
		base.attachment.specks:Emit(30)
		base.electricity:Emit(12)
		base.fire.Enabled = true
		base.smoke.Enabled = true
		task.delay(10, function()
			pcall(function()
				if base.fireSound then
					base.fireSound:Stop();
				end
				if base.fire then
					base.fire.Enabled = false
				end
				if base.smoke then
					base.smoke.Enabled = false
				end
			end)
		end)
		for _, descendant in pairs(turret:GetDescendants()) do
			if descendant.ClassName == "MeshPart" then
				descendant.Material = Enum.Material.CorrodedMetal
				descendant.MaterialVariant = "rustyMetal"
			end
		end
	end

	-- replaces every velocity constraint on the local root part with a knockback (velocity for
	-- duration seconds, multiplied by decay every 0.1 s up to 9 times) that keeps the character upright
	function module.createKnockback(velocity, duration, decay)
		for _, child in pairs(humanoidRootPart:GetChildren()) do
			if child.ClassName == "LinearVelocity" then
				child:Destroy()
			end
		end
		local knockbackVelocity = Instance.new("LinearVelocity")
		knockbackVelocity.Name = "knockback"
		knockbackVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
		knockbackVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		knockbackVelocity.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
		knockbackVelocity.VectorVelocity = velocity
		knockbackVelocity.Parent = humanoidRootPart
		local attachment = humanoidRootPart:FindFirstChildOfClass("Attachment")
		local orientation = Instance.new("AlignOrientation")
		orientation.Name = "knockbackOrientation"
		orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
		orientation.RigidityEnabled = true

		-- [ROTATION FIX]
		attachment.Orientation = Vector3.new(0, 0, 0) -- reset in case another script left it corrupted
		orientation.CFrame = humanoidRootPart.CFrame.Rotation

		orientation.Attachment0 = attachment
		orientation.Parent = humanoidRootPart
		task.delay(duration, function()
			knockbackVelocity:Destroy()
			orientation:Destroy()
		end)
		local tickCount = 0
		local busy = false
		local heartbeatConnection = nil
		heartbeatConnection = runService.Heartbeat:Connect(function()
			if busy == false then
				busy = true
				tickCount = tickCount + 1
				if knockbackVelocity ~= nil then
					local velocityCopy = knockbackVelocity
					velocityCopy.VectorVelocity = velocityCopy.VectorVelocity * decay
				end
				if tickCount >= 9 then
					heartbeatConnection:Disconnect()
					heartbeatConnection = nil
				end
				task.wait(0.1)
				busy = false
			end
		end)
	end

	-- water splash (sound + splash particles) at a CFrame, 2 s
	function module.replicateWaterSplashEffect(cframe)
		local waterEffect = localStorage.water:Clone()
		waterEffect.CFrame = cframe
		waterEffect.Parent = workspace
		waterEffect.hardFall:Play()
		waterEffect.splash:Emit(15)
		debris:AddItem(waterEffect, 2)
	end

	-- water ripple on the ground under a character (one ripple attachment per character name)
	function module.replicateWaterRippleEffect(targetCharacter)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = {
			targetCharacter,
			collectionService:GetTagged("morphed")
		}
		local groundHit = workspace:Raycast(targetCharacter.PrimaryPart.Position + Vector3.new(0, 5, 0, 0), Vector3.new(-0, -10, -0, -0), raycastParams)
		if groundHit ~= nil then
			local rippleAttachment = nil
			if groundHit.Instance:FindFirstChild(targetCharacter.Name .. "'s water ripple") == nil then
				rippleAttachment = particlesStorage.waterRipple:Clone()
				rippleAttachment.Parent = groundHit.Instance
			else
				rippleAttachment = groundHit.Instance[targetCharacter.Name .. "'s water ripple"]
			end
			rippleAttachment.WorldPosition = groundHit.Position
			rippleAttachment.ripple:Emit(2)
		end
	end

	-- small water splash on the ground under a moving character, 1 s
	function module.replicateMoveWaterEffect(targetCharacter)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = {
			targetCharacter,
			collectionService:GetTagged("morphed")
		}
		local groundHit = workspace:Raycast(targetCharacter.PrimaryPart.Position + Vector3.new(0, 5, 0), Vector3.new(-0, -10, -0), raycastParams)
		if groundHit ~= nil then
			local waterEffect = localStorage.water:Clone()
			waterEffect.Position = groundHit.Position
			waterEffect.Parent = groundHit.Instance
			waterEffect.softFall.PlaybackSpeed = math.random(80, 120) / 100
			waterEffect.softFall:Play()
			waterEffect.splash:Emit(4)
			debris:AddItem(waterEffect, 1)
		end
	end

	-- while a character is registered here and moves faster than 2 studs/s, a fading ghost copy
	-- of its parts is spawned every 0.09 s
	function module.activateAmyBoostGhost(targetCharacter)
		if not targetCharacter then return end
		if activeBoostGhosts[targetCharacter] then return end
		activeBoostGhosts[targetCharacter] = true

		task.spawn(function()
			local runService = game:GetService("RunService")
			while activeBoostGhosts[targetCharacter] and targetCharacter and targetCharacter.Parent do
				local hrp = targetCharacter:FindFirstChild("HumanoidRootPart")
				if hrp and hrp.AssemblyLinearVelocity.Magnitude > 2 then
					local ghostFolder = Instance.new("Folder")
					ghostFolder.Name = "AmySpeedGhost"
					ghostFolder.Parent = workspace.CurrentCamera

					local ghostParts = {}

					for _, part in ipairs(targetCharacter:GetDescendants()) do
						if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 1 then
							-- [OPTIMISATION 1]: skip tiny parts (details, unions, small accessories)
							-- that nobody sees in a fast ghost and that only cause lag when cloned
							if part.Size.Magnitude < 1.1 then
								continue
							end

							local wasArchivable = part.Archivable
							part.Archivable = true
							local clone = part:Clone()
							part.Archivable = wasArchivable

							if clone then
								-- remove unnecessary children (particles, effects, scripts) at once
								clone:ClearAllChildren()

								clone.Anchored = true
								clone.CanCollide = false
								clone.CanTouch = false
								clone.CanQuery = false
								clone.CFrame = part.CFrame
								clone.Transparency = 0.6
								if clone:IsA("MeshPart") then
									clone.TextureID = part.TextureID
								end
								clone.Parent = ghostFolder
								table.insert(ghostParts, clone)
							end
						end
					end

					-- [OPTIMISATION 2]: TweenService replaced by an extremely light manual fade loop.
					-- This avoids creating 200+ tween instances per second in Roblox's scheduler
					task.spawn(function()
						local duration = 0.5
						local startTime = tick()
						while tick() - startTime < duration do
							local dt = runService.RenderStepped:Wait()
							local elapsed = tick() - startTime
							local alpha = elapsed / duration
							local currentTrans = 0.6 + (alpha * 0.4)

							for i = #ghostParts, 1, -1 do
								local part = ghostParts[i]
								if part and part.Parent then
									part.Transparency = currentTrans
								else
									table.remove(ghostParts, i)
								end
							end
						end
						if ghostFolder and ghostFolder.Parent then
							ghostFolder:Destroy()
						end
					end)
				end
				task.wait(0.09) -- [OPTIMISATION 3]: balanced interval so fewer ghosts spawn per second
			end
		end)
	end

	function module.deactivateAmyBoostGhost(targetCharacter)
		if targetCharacter then
			activeBoostGhosts[targetCharacter] = nil
		end
	end

	-- Peel Out aura on a character's root part: state "charge" grows the aura over ~3 s, "dash"
	-- keeps it at full intensity, "off" removes it
	function module.setPeelOutEffects(targetCharacter, state)
		if not targetCharacter then return end

		-- previous cleanup
		if peelOutLoops[targetCharacter] then
			peelOutLoops[targetCharacter]:Disconnect()
			peelOutLoops[targetCharacter] = nil
		end

		local root = targetCharacter:FindFirstChild("HumanoidRootPart")
		if not root then return end

		-- effect references (created when missing)
		local light = root:FindFirstChild("PeelOutLight")
		local aura = root:FindFirstChild("PeelOutAura")

		if state == "off" then
			if light then light:Destroy() end
			if aura then aura:Destroy() end
			return
		end

		if not light then
			light = Instance.new("PointLight")
			light.Name = "PeelOutLight"
			light.Color = Color3.fromRGB(0, 150, 255)
			light.Range = 0
			light.Brightness = 0
			light.Parent = root
		end

		if not aura then
			aura = Instance.new("ParticleEmitter")
			aura.Name = "PeelOutAura"
			aura.Texture = "rbxassetid://243098098"
			aura.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(50, 150, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 50, 255))
			})
			aura.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 4),
				NumberSequenceKeypoint.new(1, 0)
			})
			aura.Transparency = NumberSequence.new(0.3, 1)
			aura.Lifetime = NumberRange.new(0.1, 0.3)
			aura.LightEmission = 1
			aura.LockedToPart = true -- important so that it follows the player
			aura.Parent = root
		end

		-- animation logic
		local startTime = tick()

		peelOutLoops[targetCharacter] = game:GetService("RunService").RenderStepped:Connect(function()
			if not targetCharacter.Parent or not root.Parent then
				if peelOutLoops[targetCharacter] then peelOutLoops[targetCharacter]:Disconnect() end
				return
			end

			if state == "charge" then
				-- raise the intensity for 3 seconds
				local elapsed = tick() - startTime
				local progress = math.clamp(elapsed / 2.8, 0, 1)

				aura.Rate = 150 * progress
				aura.Speed = NumberRange.new(5 * progress)
				light.Range = 25 * progress
				light.Brightness = 4 * progress

			elseif state == "dash" then
				-- constant maximum intensity
				aura.Rate = 250
				aura.Speed = NumberRange.new(10)
				aura.LockedToPart = false -- leave a trail while running
				light.Range = 25
				light.Brightness = 5
			end
		end)
	end

	-- throws the local player: every earlier velocity constraint is replaced by one with the
	-- given velocity for 0.4 s, then gravity takes over again
	function module.setSilverThrowVelocity(velocityVector)
		-- clean earlier forces to avoid conflicts
		for _, obj in pairs(humanoidRootPart:GetChildren()) do
			if obj.ClassName == "LinearVelocity" or obj.ClassName == "BodyVelocity" then
				obj:Destroy()
			end
		end

		local vel = Instance.new("LinearVelocity")
		vel.Name = "SilverThrowPhysics"
		vel.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
		vel.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		-- very high force on X/Z to beat friction, normal on Y for gravity
		vel.MaxAxesForce = Vector3.new(100000, 50000, 100000)
		vel.VectorVelocity = velocityVector
		vel.Parent = humanoidRootPart

		-- short impulse duration (enough to throw far)
		-- then it is removed so gravity and normal physics (falling) take control again
		debris:AddItem(vel, 0.4)
	end


end
return module
