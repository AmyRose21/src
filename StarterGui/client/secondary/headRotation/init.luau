--[[
    HEAD ROTATION  (client side)

    Makes the local character's head follow the camera. Once the character is tagged
    "morphed", three RunService.Stepped loops run: one picks the look up / down / left /
    right animation from the camera direction (or from a look target set through lookHere),
    one tweens the head joint's C0 towards that direction (skipped while jumping, falling
    or crawling) and one replicates the current C0 to the server through remotes.headRotation.
    replicateOtherHeadRotations applies the C0 the server sends for every other character.
    init.client.luau calls both setters once at startup; animator/init.luau feeds
    updateAnimations and secondary/expressions.luau uses lookHere / stopLooking.
    requestDefaultC0 is exported but no client module calls it.

    setHeadRotation(...) arguments (from init.client.luau):
      humanoidAnimator     Animator       character.Humanoid.Animator (the look animations play on it)
      stats                Folder         PlayerGui.stats (attributes: isDead / isDowned / enableHeadRotation)
      character            Model          the local player's character (head / torso; the "morphed" tag starts the loops)
      currentCamera        Camera         workspace.CurrentCamera (its CFrame gives the look direction)
      humanoidRootPart     Part           character.HumanoidRootPart (the direction is taken in its object space)
      runService           RunService     Stepped
      collectionService    CollectionService (GetInstanceAddedSignal "morphed")
      headRotationRemote   RemoteEvent    remotes.headRotation (FireServer C0)
      tweenService         TweenService
      dataStorage          module         client dataStorage (createAnimation)
    replicateOtherHeadRotations(...) arguments (from init.client.luau):
      headRotationRemote   RemoteEvent    remotes.headRotation (OnClientEvent: character, C0)
      character            Model          the local player's character (its own rotations are ignored)
      tweenService         TweenService
    updateAnimations(mainAnimations, downedAnimations) (from animator/init.luau):
      mainAnimations       table          main AnimationTracks (jump / fall / run / injuredRun / exeRun / sprint ...)
      downedAnimations     table          downed AnimationTracks (downedMove)
]]
local headRotation = {}

function headRotation.setHeadRotation(humanoidAnimator, stats, character, currentCamera, humanoidRootPart, runService, collectionService, headRotationRemote, tweenService, dataStorage)
	local lookTarget = nil
	local lookAnimationBusy = false
	local rotationBusy = false
	local replicationBusy = false
	local mainAnimations = nil
	local downedAnimations = nil
	local morphedAddedConnection = nil
	local lookAnimationConnection = nil
	local headTween = nil
	local headRotationConnection = nil
	local replicationConnection = nil
	local shortcuts = require(script.shortcuts)
	shortcuts.setShortcuts()
	local lookSettings = {
		yMultiplier = 0.3,
		runningRotationPenalty = 0.6,
		sprintRotationPenalty = 0.9,
		downedRotationPenalty = 0.7,
		lookingUp = 0.4,
		lookingDown = -0.4,
		lookingRight = 0.4,
		lookingLeft = -0.4,
		rotationCooldown = 0.15
	}
	local lookAnimations = {
		playLookUp = dataStorage.createAnimation(97635494953252, humanoidAnimator),
		playLookDown = dataStorage.createAnimation(133942113675965, humanoidAnimator),
		playLookRight = dataStorage.createAnimation(84025931354221, humanoidAnimator),
		playLookLeft = dataStorage.createAnimation(74191668981239, humanoidAnimator)
	}

	function headRotation.updateAnimations(newMainAnimations, newDownedAnimations)
		mainAnimations = newMainAnimations
		downedAnimations = newDownedAnimations
	end

	function headRotation.stopLooking()
		lookTarget = nil
	end

	function headRotation.lookHere(target)
		if lookTarget == nil then
			lookTarget = target
		end
	end

	function headRotation.checkAnimations(animations)
		local anyPlaying = false
		for _, track in pairs(animations) do
			if anyPlaying == false and track.IsPlaying then
				anyPlaying = true
			end
		end
		return anyPlaying
	end

	morphedAddedConnection = collectionService:GetInstanceAddedSignal("morphed"):Connect(function(instance)
		if instance == character then
			morphedAddedConnection:Disconnect()
			morphedAddedConnection = nil
			local torso = character:WaitForChild("torso")
			local head = character:WaitForChild("head")
			local headWaitedAgain = character:WaitForChild("head") -- second WaitForChild of the original; its result is never read
			local headJoint = torso:FindFirstChild("main") and torso.main:FindFirstChild("head")

			if not headJoint then
				-- Plan B: look in the new hierarchy (torso > neck > head) (translated from Spanish)
				local neckPart = torso:FindFirstChild("neck")
				if neckPart then
					headJoint = neckPart:FindFirstChild("head")
				end
			end

			if not headJoint then
				-- Plan C: look recursively for any Motor6D named "head" (translated from Spanish)
				headJoint = torso:FindFirstChild("head", true) or character:FindFirstChild("head", true)
			end

			if not headJoint then
				-- Fallback with a timeout so the script does not freeze if the character has no head (translated from Spanish)
				headJoint = torso:WaitForChild("main", 5) and torso.main:WaitForChild("head", 5)
			end
			local headTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
			local defaultC0 = headJoint.C0
			local defaultC0Y = defaultC0.Y
			local newCFrame = CFrame.new
			local angles = CFrame.Angles
			local asin = math.asin

			function headRotation.requestDefaultC0()
				return defaultC0
			end

			lookAnimationConnection = runService.Stepped:Connect(function()
				if lookAnimationBusy == false then
					lookAnimationBusy = true
					local lookVector = nil
					if lookTarget == nil then
						lookVector = humanoidRootPart.CFrame:ToObjectSpace(currentCamera.CFrame).LookVector
					else
						local lookCFrame = CFrame.lookAt(head.head.Position, lookTarget.Position)
						lookVector = humanoidRootPart.CFrame:ToObjectSpace(lookCFrame).LookVector
					end
					if lookVector.X >= lookSettings.lookingRight then
						shortcuts.playLookAnimation(lookAnimations.playLookRight, {
							lookAnimations.playLookLeft
						})
					elseif lookVector.X <= lookSettings.lookingLeft then
						shortcuts.playLookAnimation(lookAnimations.playLookLeft, {
							lookAnimations.playLookRight
						})
					elseif lookVector.X > lookSettings.lookingLeft and lookVector.X < lookSettings.lookingRight then
						shortcuts.playLookAnimation(nil, {
							lookAnimations.playLookRight,
							lookAnimations.playLookLeft
						})
					end
					-- [AMY LEGACY TD 1.0] The look up / down animations belong to the modern rigs; on the legacy rig they
					-- would tilt the head the wrong way (the same inverted pitch problem). They are not played on legacy
					-- (the head still follows the camera through the C0 system below, already fixed). Look left / right
					-- stay: the horizontal axis works fine on legacy. (translated from Spanish)
					local isLegacyLook = character.Name == "amylegacy" or character:HasTag("amylegacy") or string.find(string.lower(character.Name), "legacy") ~= nil
					if isLegacyLook then
						shortcuts.playLookAnimation(nil, {
							lookAnimations.playLookUp,
							lookAnimations.playLookDown
						})
					elseif lookVector.Y >= lookSettings.lookingUp then
						shortcuts.playLookAnimation(lookAnimations.playLookUp, {
							lookAnimations.playLookDown
						})
					elseif lookVector.Y <= lookSettings.lookingDown then
						shortcuts.playLookAnimation(lookAnimations.playLookDown, {
							lookAnimations.playLookUp
						})
					elseif lookVector.Y < lookSettings.lookingUp and lookVector.Y > lookSettings.lookingDown then
						shortcuts.playLookAnimation(nil, {
							lookAnimations.playLookUp,
							lookAnimations.playLookDown
						})
					end
					task.wait(0.2)
					lookAnimationBusy = false
				end
			end)
			headRotationConnection = runService.Stepped:Connect(function()
				if rotationBusy == false and mainAnimations ~= nil and downedAnimations ~= nil then
					rotationBusy = true
					local currentC0 = headJoint.C0
					-- [AMY LEGACY TD 1.0] The legacy rig has its head joint oriented the opposite way to the modern rigs
					-- (its "head" Motor6D in torso/main/head has C0/C1 without rotation): the same pitch that raises the
					-- head on the modern rigs lowered it on Legacy (camera up -> head down and vice versa). ONLY the pitch
					-- is inverted (the Y axis of the LookVector); the left / right turn (X axis) uses the rig's Y axis,
					-- which is NOT inverted, and is left as is. (translated from Spanish)
					local isLegacyHead = character.Name == "amylegacy" or character:HasTag("amylegacy") or string.find(string.lower(character.Name), "legacy") ~= nil
					local pitchSign = -1
					if isLegacyHead then
						pitchSign = 1
					end
					if headJoint ~= nil
						and stats:GetAttribute("isDead") == false
						and headRotation.checkAnimations({
							mainAnimations.jump,
							mainAnimations.fall,
							downedAnimations.downedMove
						}) == false then
						local targetC0 = currentC0
						if lookTarget == nil and stats:GetAttribute("enableHeadRotation") == true then
							local lookVector = humanoidRootPart.CFrame:ToObjectSpace(currentCamera.CFrame).LookVector
							if mainAnimations.run.IsPlaying or mainAnimations.injuredRun.IsPlaying or mainAnimations.exeRun.IsPlaying then
								lookVector = lookVector * lookSettings.runningRotationPenalty
							elseif stats:GetAttribute("isDowned") == true then
								lookVector = lookVector * lookSettings.downedRotationPenalty
							elseif mainAnimations.sprint.IsPlaying then
								lookVector = lookVector * lookSettings.sprintRotationPenalty
							end
							targetC0 = newCFrame(0, defaultC0Y, 0) * angles(0, -asin(lookVector.X), 0) * angles(asin(pitchSign * lookVector.Y * lookSettings.yMultiplier), 0, 0)
						elseif lookTarget ~= nil and stats:GetAttribute("enableHeadRotation") == true then
							local lookCFrame = CFrame.lookAt(humanoidRootPart.Position, lookTarget.Position)
							local lookVector = humanoidRootPart.CFrame:ToObjectSpace(lookCFrame).LookVector
							local lookC0 = newCFrame(0, defaultC0Y, 0) * angles(0, -asin(lookVector.X), 0) * angles(asin(pitchSign * lookVector.Y * 0.3), 0, 0)
							angles(0, 0, 0)
							targetC0 = lookC0
						elseif stats:GetAttribute("enableHeadRotation") == false then
							targetC0 = defaultC0
						end
						if headTween ~= nil then
							headTween:Cancel()
						end
						headTween = tweenService:Create(headJoint, headTweenInfo, {
							C0 = targetC0
						})
						headTween:Play()
					else
						headTween = tweenService:Create(headJoint, headTweenInfo, {
							C0 = defaultC0
						})
						headTween:Play()
					end
					task.wait(0.1)
					rotationBusy = false
				end
			end)
			replicationConnection = runService.Stepped:Connect(function()
				if replicationBusy == false then
					replicationBusy = true
					headRotationRemote:FireServer(headJoint.C0)
					task.wait(lookSettings.rotationCooldown)
					replicationBusy = false
				end
			end)
		end
	end)
end

function headRotation.replicateOtherHeadRotations(headRotationRemote, character, tweenService)
	local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local rotationReceivedConnection = nil
	rotationReceivedConnection = headRotationRemote.OnClientEvent:Connect(function(otherCharacter, headC0)
		if otherCharacter ~= nil
			and otherCharacter ~= character
			and otherCharacter:FindFirstChild("torso")
			and otherCharacter.torso:FindFirstChild("main")
			and otherCharacter.torso.main:FindFirstChild("head") then
			local headJoint = otherCharacter.torso.main.head
			tweenService:Create(headJoint, tweenInfo, {
				C0 = headC0
			}):Play()
		end
	end)
end

return headRotation
