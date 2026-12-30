--[[
    ANIMATOR · SHORTCUTS  (client side)

    Animation state machines for the local character, driven by stats attributes, children of
    the player's display folder and CollectionService tags. animator/init.luau calls
    setShortcuts once, right after the character morphs, and then the exported functions below
    (all defined inside setShortcuts, so they only exist after it ran).

    setShortcuts(...) arguments (from the real call site in animator/init.luau):
      character          Model         the local player's character
      humanoid           Humanoid      character.Humanoid (CameraOffset / WalkSpeed tweens)
      stats              Instance      PlayerGui.stats (attribute store)
      dataStorage        module        client dataStorage (requestAsset / createAnimation)
      mainAnimations     table         animationTables "mainAnimations" table of the current form
      tweenService       TweenService
      collectionService  CollectionService

    Exported functions, with the arguments animator/init.luau passes:
      setPlayerOffset(currentCharacterName)        characters.<name>[1] is the camera height offset
                                                  (also defines setDefaultOffset, called by downed.luau,
                                                  continue.luau and animator/init.luau, and the unused
                                                  getDefaultOffset)
      setPushedAnimator(display, hrp, otherAnimations)
      setDownedAnimator(otherAnimations, downedAnimations, downed, runService, display)
      setGrabbedAnimations(display, otherAnimations)
      setHallucinationsAnimation(otherAnimations)
      setDeathAnimations(secondaryAnimations, otherAnimations, hrp)
      setAmyHammerAnimations(downedAnimations)
      setStunnedAnimations(secondaryAnimations)
      setPushedAnimation(hrp, otherAnimations)
      setSpringBoostAnimations(hrp, secondaryAnimations)
      (display = displayPlayers.<player>; its children "pushed", "grappled", "Pickup" and "grabbed"
      drive the pushed / grabbed animators)
]]
local shortcuts = {}

function shortcuts.setShortcuts(character, humanoid, stats, dataStorage, mainAnimations, tweenService, collectionService)

	-- ==========================================
	-- 1. CAMERA OFFSET
	-- ==========================================
	function shortcuts.setPlayerOffset(characterName)
		local offsetValue = dataStorage.requestAsset("characters", characterName)[1]
		stats:SetAttribute("playerOffset", offsetValue)
		humanoid.CameraOffset = Vector3.new(0, offsetValue, 0)

		local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		stats:GetAttributeChangedSignal("playerOffset"):Connect(function()
			tweenService:Create(humanoid, tweenInfo, {
				CameraOffset = Vector3.new(0, stats:GetAttribute("playerOffset"), 0)
			}):Play()
		end)

		shortcuts.setDefaultOffset = function() 
			stats:SetAttribute("playerOffset", offsetValue) 
		end

		shortcuts.getDefaultOffset = function() 
			return offsetValue 
		end
	end

	-- ==========================================
	-- 2. PUSHED / GRAPPLED ANIMATOR
	-- ==========================================
	function shortcuts.setPushedAnimator(displayFolder, hrp, otherAnimations)
		displayFolder.ChildAdded:Connect(function(child)
			if (child.Name == "pushed" or child.Name == "grappled") and child.Parent == displayFolder then
				otherAnimations.metalPushed:Play(0.2)

				-- Desactivar físicas de movimiento activas
				for _, vel in pairs(hrp:GetChildren()) do
					if vel:IsA("LinearVelocity") and vel.Name ~= "knockback" then
						vel.Enabled = false
					end
				end

				humanoid.AutoRotate = false
				stats:SetAttribute("canMove", false)

				local connections = {}

				-- Si se añaden nuevas fuerzas mientras está empujado, apagarlas
				table.insert(connections, hrp.ChildAdded:Connect(function(newChild)
					if newChild:IsA("LinearVelocity") and newChild.Name ~= "knockback" then
						newChild.Enabled = false
					end
				end))

				-- Limpieza cuando termina el estado
				table.insert(connections, child.Destroying:Connect(function()
					for _, conn in ipairs(connections) do conn:Disconnect() end

					otherAnimations.metalPushed:Stop(0.2)
					humanoid.AutoRotate = true
					stats:SetAttribute("canMove", true)

					for _, vel in pairs(hrp:GetChildren()) do
						if vel:IsA("LinearVelocity") and not vel.Enabled then
							vel.Enabled = true
						end
					end
				end))

			elseif child.Name == "Pickup" and child.Parent == displayFolder then
				local amyAnimator = humanoid:FindFirstChild("Animator")
				local carryTrack = nil

				if amyAnimator then
					local carryAnim = Instance.new("Animation")
					carryAnim.AnimationId = "rbxassetid://129980338891822" -- Pose Nupcial Amy
					carryTrack = amyAnimator:LoadAnimation(carryAnim)
					carryTrack.Priority = Enum.AnimationPriority.Action4
					carryTrack:Play(0.1)
				end

				local endConn
				endConn = child.Destroying:Connect(function()
					if endConn then endConn:Disconnect() end
					if carryTrack then carryTrack:Stop(0.2) end
				end)
			end
		end)
	end

	-- ==========================================
	-- 3. DOWNED ANIMATOR
	-- ==========================================
	function shortcuts.setDownedAnimator(otherAnimations, downedAnimations, downedModule, runService, displayFolder)
		local speedTween
		local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)

		local function tweenWalkingSpeed(speedTarget)
			speedTween = tweenService:Create(humanoid, tweenInfo, {WalkSpeed = speedTarget})
			speedTween:Play()
		end

		local function handleDownedState()
			if stats:GetAttribute("isDowned") == true then
				downedAnimations.downedIdle:Play(0.2)

				local connections = {}
				local isSpeedBoosted = false
				local isMoving = false

				-- Bucle de arrastre/boost
				table.insert(connections, runService.Stepped:Connect(function()
					if not isSpeedBoosted and downedModule.requestBoosted() then
						isSpeedBoosted = true
						if downedAnimations.downedMove.IsPlaying and math.round(downedAnimations.downedMove.Speed) ~= 2 then
							downedAnimations.downedMove:AdjustSpeed(2)
							tweenWalkingSpeed(5)
						end
						task.wait(0.3)
						if downedAnimations.downedMove.IsPlaying and math.round(downedAnimations.downedMove.Speed) == 2 then
							downedAnimations.downedMove:AdjustSpeed(0.7)
							tweenWalkingSpeed(3)
						end
						downedModule.setBoostedStatus(false)
						isSpeedBoosted = false
					end
				end))

				-- Cleanup al terminar Idle
				table.insert(connections, downedAnimations.downedIdle.Changed:Connect(function()
					if not downedAnimations.downedIdle.IsPlaying then
						if speedTween then speedTween:Cancel() speedTween = nil end
						otherAnimations.wakeUp:Play(0.1, nil, 0.8)
						for _, conn in ipairs(connections) do conn:Disconnect() end
						downedAnimations.downedMove:Stop(0.2)
					end
				end))

				-- Check de movimiento
				table.insert(connections, humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(function()
					if not downedAnimations.downedMove.IsPlaying and humanoid.MoveDirection.Magnitude > 0 then
						if not displayFolder:FindFirstChild("grabbed") then
							downedAnimations.downedMove:Play(0.2, nil, 0.7)
						end
					elseif downedAnimations.downedMove.IsPlaying and humanoid.MoveDirection.Magnitude == 0 then
						downedAnimations.downedMove:Stop(0.2)
					end
				end))

				-- Sincronizar pasos
				table.insert(connections, downedAnimations.downedMove:GetMarkerReachedSignal("move"):Connect(function()
					isMoving = true
					tweenWalkingSpeed(downedModule.requestBoosted() and 5 or 3)
				end))

				table.insert(connections, downedAnimations.downedMove:GetMarkerReachedSignal("end"):Connect(function()
					isMoving = false
					tweenWalkingSpeed(0)
				end))
			else
				downedAnimations.downedIdle:Stop(0.2)
			end
		end

		stats:GetAttributeChangedSignal("isDowned"):Connect(handleDownedState)
	end

	-- ==========================================
	-- 4. SIMPLE ANIMATORS (Grabbed, Hallucinations, Death, Stun, Spring)
	-- ==========================================
	function shortcuts.setGrabbedAnimations(displayFolder, otherAnimations)
		displayFolder.ChildAdded:Connect(function(child)
			if child.Name == "grabbed" then
				otherAnimations.grabbed:Play(0.2)
				local endConn
				endConn = child.Destroying:Connect(function()
					if endConn then endConn:Disconnect() end
					otherAnimations.grabbed:Stop(0.2)
				end)
			end
		end)
	end

	function shortcuts.setHallucinationsAnimation(otherAnimations)
		collectionService:GetInstanceAddedSignal("hallucinating"):Connect(function(playerChar)
			if playerChar == character then
				stats:SetAttribute("enableHeadRotation", false)
				otherAnimations.hallucinating:Play(0.2, nil, 1.2)

				local connections = {}
				table.insert(connections, otherAnimations.hallucinating:GetMarkerReachedSignal("end"):Connect(function()
					if collectionService:HasTag(character, "hallucinating") and otherAnimations.hallucinating.IsPlaying then
						otherAnimations.hallucinating.TimePosition = otherAnimations.hallucinating:GetTimeOfKeyframe("reset")
					end
				end))

				table.insert(connections, collectionService:GetInstanceRemovedSignal("hallucinating"):Connect(function(removedChar)
					if removedChar == character then
						stats:SetAttribute("enableHeadRotation", true)
						otherAnimations.hallucinating:Stop(0.2)
						for _, conn in ipairs(connections) do conn:Disconnect() end
					end
				end))
			end
		end)
	end

	function shortcuts.setDeathAnimations(secondaryAnims, otherAnims, hrp)
		stats:GetAttributeChangedSignal("isDead"):Connect(function()
			if stats:GetAttribute("isDead") == true then
				if not secondaryAnims.dead.IsPlaying then
					local connections = {}
					table.insert(connections, secondaryAnims.dead:GetMarkerReachedSignal("pause"):Connect(function()
						secondaryAnims.dead:AdjustSpeed(0)
					end))

					table.insert(connections, secondaryAnims.dead:GetMarkerReachedSignal("softSound"):Connect(function()
						if hrp:FindFirstChild("softSound") then
							hrp.softSound.PlaybackSpeed = math.random(90, 110) / 100
							hrp.softSound:Play()
						end
					end))

					table.insert(connections, secondaryAnims.dead:GetMarkerReachedSignal("hardSound"):Connect(function()
						if hrp:FindFirstChild("hardSound") then
							hrp.hardSound.PlaybackSpeed = math.random(90, 110) / 100
							hrp.hardSound:Play()
						end
					end))

					table.insert(connections, secondaryAnims.dead.Changed:Connect(function()
						if not secondaryAnims.dead.IsPlaying then
							for _, conn in ipairs(connections) do conn:Disconnect() end
						end
					end))

					secondaryAnims.dead:Play(0.2)
				end
			else
				if secondaryAnims.dead.IsPlaying then
					otherAnims.wakeUp:Play(0.1, nil, 0.8)
					secondaryAnims.dead:Stop(0.2)
				end
			end
		end)
	end

	function shortcuts.setStunnedAnimations(secondaryAnims)
		collectionService:GetInstanceAddedSignal("stunned"):Connect(function(stunnedChar)
			if stunnedChar == character then
				secondaryAnims.stunned:Play(0.2)
				stats:SetAttribute("isStunned", true)

				local removeConn
				removeConn = collectionService:GetInstanceRemovedSignal("stunned"):Connect(function(removedChar)
					if removedChar == character then
						if removeConn then removeConn:Disconnect() end
						stats:SetAttribute("isStunned", false)
						secondaryAnims.stunned:Stop(0.2)
					end
				end)
			end
		end)
	end

	function shortcuts.setPushedAnimation(hrp, otherAnims)
		hrp.ChildAdded:Connect(function(child)
			if child.Name == "knockback" then
				otherAnims.pushed:Play(0.3)
				local endConn
				endConn = child.Destroying:Connect(function()
					if endConn then endConn:Disconnect() end
					otherAnims.pushed:Stop(0.2)
				end)
			end
		end)
	end

	function shortcuts.setSpringBoostAnimations(hrp, secondaryAnims)
		hrp.ChildAdded:Connect(function(child)
			if child.Name == "springBoost" then secondaryAnims.springBoost:Play(0.2) end
		end)
		hrp.ChildRemoved:Connect(function(child)
			if child.Name == "springBoost" then secondaryAnims.springBoost:Stop(0.2) end
		end)
	end

	-- ==========================================
	-- 5. AMY HAMMER ANIMATIONS (INCLUYE SPECTR)
	-- ==========================================
	function shortcuts.setAmyHammerAnimations(downedAnimations)
		if collectionService:HasTag(character, "amy") or collectionService:HasTag(character, "amyrosefrontier") or collectionService:HasTag(character, "amyspectr") then

			local isSpectr = collectionService:HasTag(character, "amyspectr")

			-- IDs de Animaciones (Amy Spectr vs Amy Normal)
			local hammerIdle   = dataStorage.createAnimation(isSpectr and 91754149272709 or 74734988597151) 
			local hammerWalk   = dataStorage.createAnimation(isSpectr and 102334941766856 or 121641223778582)
			local hammerRun    = dataStorage.createAnimation(isSpectr and 139963025362458 or 105132798032513) 
			local hammerSprint = dataStorage.createAnimation(isSpectr and 77692258373839 or 118502482099031) -- [AÑADIDO] Animación de SPRINT
			local hammerFall   = dataStorage.createAnimation(isSpectr and 94327793908039 or 114909988641593) 

			-- Prioridades absolutas para que nada las sobreescriba
			if hammerIdle   then hammerIdle.Priority = Enum.AnimationPriority.Action end 
			if hammerWalk   then hammerWalk.Priority = Enum.AnimationPriority.Action end
			if hammerRun    then hammerRun.Priority = Enum.AnimationPriority.Action end
			if hammerSprint then hammerSprint.Priority = Enum.AnimationPriority.Action end -- [AÑADIDO]
			if hammerFall   then hammerFall.Priority = Enum.AnimationPriority.Action end

			-- MÁQUINA DE ESTADOS
			local currentHammerState = "NONE"
			local loopConnection = nil

		local function checkToolStatus()
				if not character or not character.Parent then
					if loopConnection then loopConnection:Disconnect() end
					return
				end
				
				-- FIX: Solo cancelar animaciones si está en SuperForm real, no por ser AmyPrime
				local isSuper = character:GetAttribute("IsSuperForm") == true
				
				local myPlayer = game.Players:GetPlayerFromCharacter(character)
				local hasThrownHammer = myPlayer and #collectionService:GetTagged(myPlayer.Name .. "'s projectile") > 0
				
				local arm1 = character:FindFirstChild("arm1")
				local currentHammer = arm1 and arm1:FindFirstChild("hammer")
				
				local isDowned = downedAnimations.downedIdle.IsPlaying or downedAnimations.downedMove.IsPlaying
				local isLandingOrRolling = (mainAnimations.land.IsPlaying and mainAnimations.land.Weight > 0.01) or (mainAnimations.movingLand.IsPlaying and mainAnimations.movingLand.Weight > 0.01)
				
				if not currentHammer or isSuper or hasThrownHammer or isDowned or isLandingOrRolling then
					if currentHammerState ~= "NONE" then
						if hammerIdle.IsPlaying then hammerIdle:Stop(0.2) end
						if hammerWalk.IsPlaying then hammerWalk:Stop(0.2) end
						if hammerRun.IsPlaying then hammerRun:Stop(0.2) end
						if hammerSprint.IsPlaying then hammerSprint:Stop(0.2) end
						if hammerFall.IsPlaying then hammerFall:Stop(0.2) end
						currentHammerState = "NONE"
					end
					return
				end
				
				local targetState = "IDLE"
				if mainAnimations.jump.IsPlaying or mainAnimations.fall.IsPlaying then
					targetState = "FALL"
				elseif mainAnimations.sprint.IsPlaying then
					targetState = "SPRINT"
				elseif mainAnimations.run.IsPlaying then
					targetState = "RUN"
				elseif mainAnimations.walk.IsPlaying then
					targetState = "WALK"
				end
				
				if currentHammerState ~= targetState then
					if currentHammerState == "IDLE" then hammerIdle:Stop(0.2)
					elseif currentHammerState == "WALK" then hammerWalk:Stop(0.2)
					elseif currentHammerState == "RUN" then hammerRun:Stop(0.2)
					elseif currentHammerState == "SPRINT" then hammerSprint:Stop(0.2)
					elseif currentHammerState == "FALL" then hammerFall:Stop(0.25)
					end
					
					if targetState == "IDLE" then hammerIdle:Play(0.2)
					elseif targetState == "WALK" then hammerWalk:Play(0.2)
					elseif targetState == "RUN" then hammerRun:Play(0.2)
					elseif targetState == "SPRINT" then hammerSprint:Play(0.2)
					elseif targetState == "FALL" then hammerFall:Play(0.25)
					end
					
					currentHammerState = targetState
				end
				
				if targetState == "SPRINT" then
					local spd = mainAnimations.sprint.Speed
					hammerSprint:AdjustSpeed(spd > 0 and spd or 1)
				elseif targetState == "RUN" then
					local spd = mainAnimations.run.Speed
					hammerRun:AdjustSpeed(spd > 0 and spd or 1)
				elseif targetState == "WALK" then
					local spd = mainAnimations.walk.Speed
					hammerWalk:AdjustSpeed(spd > 0 and spd or 1)
				end
			end

		loopConnection = game:GetService("RunService").Heartbeat:Connect(checkToolStatus)

		local destroyConn
		destroyConn = character.Destroying:Connect(function()
			if destroyConn then destroyConn:Disconnect() end
			if loopConnection then loopConnection:Disconnect() end
		end)
	end
end

end

return shortcuts