--[[
    ANIMATOR · UPDATE ANIMATIONS  (client side)

    Chooses which main animation (idle / walk / run / sprint / fall / climb) of the local
    character plays, from the humanoid state and the stats attributes. animator/init.luau calls
    setAnimationUpdater once after the morph (again when the character's form changes) and
    updateAnimations from every movement-related signal; the module itself calls
    updateAnimations when the "injured" / "invisible" tags of the character change.

    setAnimationUpdater(...) arguments (from the real call site in animator/init.luau):
      dataStorage          module       client dataStorage (stopAnimations)
      stats                Instance     PlayerGui.stats (attribute store: currentSpeed, isDowned,
                                         isDead, isRunning, canRun)
      collectionService    CollectionService ("injured", "invisible" and "alive" tags)
      character            Model        the local player's character
      humanoid             Humanoid     FloorMaterial / WalkSpeed / MoveDirection / GetState
      mainAnimations       table        animationTables "mainAnimations" table of the current form
      chara3               number       charAssets[3] (characters.<name>[3], named as in init.luau):
                                         walk animation speed = currentSpeed / this value; re-passed to
                                         updateAnimations as its walkReferenceSpeed
      chara2               number       charAssets[2] (characters.<name>[2]): run reference speed,
                                         re-passed to updateAnimations as its runReferenceSpeed

    updateAnimations(...) arguments (from the real call site in animator/init.luau):
      speedModifier        string       "" or "-": prefixed to the calculated animation speed
      walkReferenceSpeed   number       charAssets[3]
      runReferenceSpeed    number       charAssets[2]
      sprintReferenceSpeed number       charAssets[4]; nil in the module's own calls
                                         updateAnimations("", chara3, chara2), where the sprint
                                         branch only prints a warning

    playIdle() is exported too but has no caller outside this module.
]]
local updateAnimations = {}
function updateAnimations.setAnimationUpdater(dataStorage, stats, collectionService, character, humanoid, mainAnimations, chara3, chara2)
	local groundAnimations = {
		mainAnimations.walk,
		mainAnimations.injuredWalk,
		mainAnimations.invisibleWalk,
		mainAnimations.run,
		mainAnimations.injuredRun,
		mainAnimations.invisibleRun,
		mainAnimations.sprint
	}
	local groundAndFallAnimations = {
		mainAnimations.walk,
		mainAnimations.injuredWalk,
		mainAnimations.invisibleWalk,
		mainAnimations.run,
		mainAnimations.injuredRun,
		mainAnimations.invisibleRun,
		mainAnimations.sprint,
		mainAnimations.fall
	}
	local injuredAddedConnection = nil
	local invisibleAddedConnection = nil
	local function syncAnimation(animationTrack, speedModifier, referenceSpeed, animationsToStop)
		if referenceSpeed == nil or referenceSpeed == 0 then
			-- message text kept exactly as in the original (it still names the decompiled parameter)
			warn("[syncAnimation] called with invalid v15 value:", referenceSpeed)
			return
		end
		local speedFactor = stats:GetAttribute("currentSpeed")
		if typeof(speedFactor) ~= "number" then
			warn("[syncAnimation]: currentSpeed attribute is not a number:", speedFactor)
			speedFactor = 1
		end
		local calculatedSpeed = speedModifier .. stats:GetAttribute("currentSpeed") / referenceSpeed
		if not animationTrack.IsPlaying then
			dataStorage.stopAnimations(animationsToStop, 0.2)
			animationTrack:Play(0.2, nil, calculatedSpeed)
		else
			animationTrack:AdjustSpeed(calculatedSpeed)
		end
	end
	function updateAnimations.playIdle()
		if collectionService:HasTag(character, "invisible") then
			dataStorage.stopAnimations({
				mainAnimations.idle,
				mainAnimations.injuredIdle
			}, 0.2)
			if not mainAnimations.invisibleIdle.IsPlaying then
				mainAnimations.invisibleIdle:Play(0.2)
				return
			end
		elseif collectionService:HasTag(character, "injured") then
			dataStorage.stopAnimations({
				mainAnimations.idle,
				mainAnimations.invisibleIdle
			}, 0.2)
			if not mainAnimations.injuredIdle.IsPlaying then
				mainAnimations.injuredIdle:Play(0.2)
				return
			end
		else
			-- kept from the original: injuredIdle is not in this list (invisibleIdle is listed twice)
			dataStorage.stopAnimations({
				mainAnimations.invisibleIdle,
				mainAnimations.invisibleIdle
			}, 0.2)
			if not mainAnimations.idle.IsPlaying then
				mainAnimations.idle:Play(0.2)
			end
		end
	end
	function updateAnimations.updateAnimations(speedModifier, walkReferenceSpeed, runReferenceSpeed, sprintReferenceSpeed)
		if not mainAnimations.climb.IsPlaying then
			if humanoid.FloorMaterial == Enum.Material.Air then
				if not mainAnimations.fall.IsPlaying then
					mainAnimations.fall:Play(0.2, nil, 1)
				end
				dataStorage.stopAnimations(groundAnimations, 0.2)
			elseif humanoid.FloorMaterial ~= Enum.Material.Air then
				mainAnimations.fall:Stop(0.2)
			end
			if humanoid.WalkSpeed > 0 and humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
				if stats:GetAttribute("isDowned") == false and stats:GetAttribute("isDead") == false then
					if humanoid.FloorMaterial ~= Enum.Material.Air then
						if humanoid.WalkSpeed >= 40 and collectionService:HasTag(character, "alive") then
							syncAnimation(mainAnimations.sprint, speedModifier, sprintReferenceSpeed, groundAndFallAnimations)
							return
						elseif stats:GetAttribute("isRunning") == false or stats:GetAttribute("canRun") == false then
							if collectionService:HasTag(character, "invisible") then
								syncAnimation(mainAnimations.invisibleWalk, speedModifier, walkReferenceSpeed, groundAndFallAnimations)
								return
							elseif collectionService:HasTag(character, "injured") then
								syncAnimation(mainAnimations.injuredWalk, speedModifier, walkReferenceSpeed, groundAndFallAnimations)
								return
							else
								syncAnimation(mainAnimations.walk, speedModifier, walkReferenceSpeed, groundAndFallAnimations)
								return
							end
						elseif stats:GetAttribute("isRunning") == true and stats:GetAttribute("canRun") == true then
							if collectionService:HasTag(character, "invisible") then
								syncAnimation(mainAnimations.invisibleRun, speedModifier, runReferenceSpeed, groundAndFallAnimations)
								return
							elseif collectionService:HasTag(character, "injured") then
								syncAnimation(mainAnimations.injuredRun, speedModifier, runReferenceSpeed, groundAndFallAnimations)
								return
							else
								syncAnimation(mainAnimations.run, speedModifier, runReferenceSpeed, groundAndFallAnimations)
								return
							end
						end
					end
				elseif stats:GetAttribute("isDowned") == true or stats:GetAttribute("isDead") == true then
					dataStorage.stopAnimations(groundAnimations, 0.2)
					return
				end
			elseif humanoid.MoveDirection == Vector3.new(0, 0, 0, 0) or humanoid.WalkSpeed <= 0 then
				dataStorage.stopAnimations(groundAnimations, 0.2)
				updateAnimations.playIdle()
				return
			end
		elseif humanoid:GetState() ~= Enum.HumanoidStateType.Climbing and mainAnimations.climb.IsPlaying then
			dataStorage.stopAnimations({
				mainAnimations.climb
			}, 0.2)
			if collectionService:HasTag(character, "invisible") then
				mainAnimations.invisibleIdle:Play(0.2)
				return
			else
				mainAnimations.idle:Play(0.2)
			end
		end
	end
	injuredAddedConnection = collectionService:GetInstanceAddedSignal("injured"):Connect(function(addedCharacter)
		if addedCharacter == character then
			updateAnimations.playIdle()
			-- three arguments only: sprintReferenceSpeed is nil inside this call
			updateAnimations.updateAnimations("", chara3, chara2)
			local injuredRemovedConnection = nil
			do
				-- decompiler artifact (kept): the callback closes over a block-local copy of the variable
				local injuredRemovedConnectionCopy = injuredRemovedConnection
				injuredRemovedConnectionCopy = collectionService:GetInstanceRemovedSignal("injured"):Connect(function(removedCharacter)
					if removedCharacter == character then
						updateAnimations.updateAnimations("", chara3, chara2)
						updateAnimations.playIdle()
						injuredRemovedConnectionCopy:Disconnect()
						injuredRemovedConnectionCopy = nil
					end
				end)
			end
		end
	end)
	invisibleAddedConnection = collectionService:GetInstanceAddedSignal("invisible"):Connect(function(addedCharacter)
		if addedCharacter == character then
			updateAnimations.playIdle()
			-- three arguments only: sprintReferenceSpeed is nil inside this call
			updateAnimations.updateAnimations("", chara3, chara2)
			local invisibleRemovedConnection = nil
			do
				-- decompiler artifact (kept): the callback closes over a block-local copy of the variable
				local invisibleRemovedConnectionCopy = invisibleRemovedConnection
				invisibleRemovedConnectionCopy = collectionService:GetInstanceRemovedSignal("invisible"):Connect(function(removedCharacter)
					if removedCharacter == character then
						updateAnimations.updateAnimations("", chara3, chara2)
						updateAnimations.playIdle()
						invisibleRemovedConnectionCopy:Disconnect()
						invisibleRemovedConnectionCopy = nil
					end
				end)
			end
		end
	end)
end
return updateAnimations
