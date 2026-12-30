--[[
    METAL SONIC · PUSH  (client side)

    Wires the "push" ability slot. Pressing it asks the server for the push
    ("push"), widens the camera field of view with a tween and attaches a
    temporary "pushBoost" LinearVelocity to the HumanoidRootPart that launches the
    character forwards (or along its move direction) for 3 seconds. The boost
    part's destruction restores the attributes, stops the animation and removes
    the push hitbox. cancelPush() only sends "cancelPush" while the server has the
    character tagged "pushing".

    setPush(...) arguments (from the real call site in metalsonic/init.luau):
      character            Model         the local player's character (tag "pushing")
      currentCamera        Camera        workspace.CurrentCamera (field of view tween)
      cooldowns            Folder        displayPlayers.<player>.cooldowns (local cooldown values)
      humanoidRootPart     Part          character.HumanoidRootPart (the boost is parented here)
      humanoid             Humanoid      (MoveDirection drives the boost)
      debris               Debris        (AddItem removes the boost after 3 s)
      collectionService    CollectionService (HasTag "pushing")
      tweenService         TweenService  (Create for the field of view)
      animations           table         { push = Animation, ... } built by metalsonic/init.luau
      slots                table         { grapple = { regularSlot, mobileSlot }, push = {...}, ... }
      abilitiesRemote      RemoteEvent   remotes.abilities (FireServer "push" / "cancelPush")
      shortcuts            module        abilities/shortcuts (checkForCooldowns / setHitbox / disconnectStuff)
      hitboxes             table         { mainHitbox, secondaryHitbox } hitbox registry
      bodyParts            table         { arm1, arm2, leg1, leg2, head, torso } (torso.pushHitbox)
      stats                Folder        PlayerGui.stats (attributes canJump / muteFootstepSounds)
]]
local push = {}

function push.setPush(character, currentCamera, cooldowns, humanoidRootPart, humanoid, debris, collectionService, tweenService, animations, slots, abilitiesRemote, shortcuts, hitboxes, bodyParts, stats)
	local fovTween = tweenService:Create(currentCamera, TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, true, 0), {
		FieldOfView = 110
	})

	function push.push(inputState)
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "metalsonicPushCooldown") == false
			and slots.grapple[1]:GetAttribute("active") == false then
			if not collectionService:HasTag(character, "pushing") then
				abilitiesRemote:FireServer("push")
				push.callPush()
			end
		end
	end

	function push.callPush()
		stats:SetAttribute("muteFootstepSounds", true)
		fovTween:Play()
		local targetList = {}
		local pushBoost = Instance.new("LinearVelocity")
		pushBoost.Name = "pushBoost"
		pushBoost.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
		pushBoost.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		pushBoost.MaxAxesForce = Vector3.new(50000, 0, 50000, 0)
		pushBoost.Parent = humanoidRootPart
		animations.push:Play(0.2, nil, 3)
		slots.push[1]:SetAttribute("active", true)
		stats:SetAttribute("canJump", false)
		shortcuts.setHitbox(hitboxes, "mainHitbox", {
			bodyParts.torso.pushHitbox
		}, false, targetList)
		if humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
			pushBoost.VectorVelocity = humanoid.MoveDirection * 55
		else
			pushBoost.VectorVelocity = humanoidRootPart.CFrame.LookVector * 55
		end
		local boostDestroyedConnection = nil
		local moveDirectionConnection = nil
		boostDestroyedConnection = pushBoost.Destroying:Connect(function()
			stats:SetAttribute("canJump", true)
			stats:SetAttribute("muteFootstepSounds", false)
			slots.push[1]:SetAttribute("active", false)
			animations.push:Stop(0.2)
			shortcuts.disconnectStuff({
				hitboxes.mainHitbox
			})
			boostDestroyedConnection:Disconnect()
			boostDestroyedConnection = nil
			moveDirectionConnection:Disconnect()
			moveDirectionConnection = nil
		end)
		moveDirectionConnection = humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(function()
			if humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
				pushBoost.VectorVelocity = humanoid.MoveDirection * 55
				return
			else
				pushBoost.VectorVelocity = humanoidRootPart.CFrame.LookVector * 55
				return
			end
		end)
		debris:AddItem(pushBoost, 3)
	end

	function push.cancelPush()
		stats:SetAttribute("canJump", true)

		if collectionService:HasTag(character, "pushing") then
			abilitiesRemote:FireServer("cancelPush")
		end

		if humanoidRootPart:FindFirstChild("pushBoost") then
			humanoidRootPart.pushBoost:Destroy()
		end
	end
end

return push
