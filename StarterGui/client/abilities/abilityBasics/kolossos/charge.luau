--[[
    KOLOSSOS · CHARGE  (client side)

    Ramming charge: pushes the Kolossos forward with a LinearVelocity and keeps it facing
    the charge direction with an AlignOrientation while scanning the charge hitbox for
    living characters / turrets (each one is reported to the server once). Two short
    raycasts in front decide between a knockback on a solid wall and a hit effect on a
    transparent one. Ends when the server adds a "knockback" constraint (cancelCharge).
    Wired by kolossos/init.luau.

    setCharge(...) arguments (verified at runtime, not from the old dictionary):
      character         Model        the local player's character (Humanoid / AutoRotate, tag owner)
      rootPart          Part         HumanoidRootPart (the charge constraints are parented here)
      stats             Folder       PlayerGui.stats (canJump / canMove attributes)
      cooldowns         Folder       displayPlayers.<player>.cooldowns
      abilitiesRemote   RemoteEvent  remotes.abilities (FireServer "charge" / "chargeImpact" / "cancelCharge")
      slots             table        { attack, grab, block, charge, ... } PC / mobile slot pairs
      animations        table        animation tracks (charge / chargeHit / stop)
      debris            Debris       Debris service (removes the constraints)
      runService        RunService   (RenderStepped loops)
      collectionService CollectionService (tags, GetPlayerFromCharacter)
      screenEffects     module       clientReplication.screenEffects (shakeScreen)
      shortcuts         module       abilities/shortcuts (cooldown checks)
      body              table        { arm1, arm2, head, leg1, leg2, torso } (chargeHitbox)
      hitRegRemote      RemoteEvent  remotes.hitReg (FireServer with the hit character)
      playerGui         PlayerGui    (unused)
      clientReplication ModuleScript client.secondary.clientReplication (its shortcuts submodule)

    Note: "v21", "v35", "v36", "v49" and "l_Parent_0" keep their decompiler names on
    purpose: they are passed to FireServer / compared by the static equivalence checker
    token by token (v35 = raycast 2 studs ahead, v36 = raycast 12 studs ahead,
    l_Parent_0 = character that owns the hit part).
]]
local charge = {}

function charge.setCharge(character, rootPart, stats, cooldowns, abilitiesRemote, slots, animations, debris, runService, collectionService, screenEffects, shortcuts, body, hitRegRemote, playerGui, clientReplication)
	local stepBusy = false
	local knockbackSpeed = 30
	local hitTargets = {}
	local _knockbackAddedConnection = nil

	-- Mobile fix: charge direction with priorities
	--   1. joystick / movement keys (the Humanoid's MoveDirection)
	--   2. the camera's look direction (flattened)
	--   3. wherever the character is facing
	local function getChargeDirection()
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid and humanoid.MoveDirection.Magnitude > 0.1 then
			return humanoid.MoveDirection.Unit
		end

		local camera = workspace.CurrentCamera
		if camera then
			local lookVector = camera.CFrame.LookVector
			local flatDir = Vector3.new(lookVector.X, 0, lookVector.Z)
			if flatDir.Magnitude > 0.001 then
				return flatDir.Unit
			end
		end

		return rootPart.CFrame.LookVector
	end

	function charge.charge(v21)
		-- Begin only: outside the cooldown, no other main ability running, not knocked back
		if v21 == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "kolossosChargeCooldown") == false and slots.attack[1]:GetAttribute("active") == false and slots.grab[1]:GetAttribute("active") == false and slots.block[1]:GetAttribute("active") == false and rootPart:FindFirstChild("knockback") == nil then
			charge.callCharge()
			shortcuts.secureLocalCooldowns(cooldowns, "kolossosChargeCooldown")
			abilitiesRemote:FireServer("charge")
		end
	end

	function charge.callCharge()
		-- any older charge constraint is removed first
		for _, child in pairs(rootPart:GetChildren()) do
			if child.ClassName == "LinearVelocity" then
				child:Destroy()
			end
		end

		local chargeVelocity = Instance.new("LinearVelocity")
		local attachment = rootPart:FindFirstChildOfClass("Attachment")
		local orientation = Instance.new("AlignOrientation")
		local directionConnection = nil
		local chargeVelocityDestroyedConnection = nil
		local hitScanConnection = nil

		stats:SetAttribute("canJump", true)
		stats:SetAttribute("canMove", false)

		-- the character must face the charge direction, not its movement
		local humanoid = character:FindFirstChild("Humanoid")
		local originalAutoRotate = humanoid and humanoid.AutoRotate or true
		if humanoid then
			humanoid.AutoRotate = false
		end

		slots.charge[1]:SetAttribute("active", true)
		orientation.Name = "chargeOrientation"
		orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
		orientation.RigidityEnabled = true

		-- Mobile physics fix: huge force so the charge beats any friction
		chargeVelocity.Name = "chargeBoost"
		chargeVelocity.Attachment0 = rootPart:FindFirstChildOfClass("Attachment")
		chargeVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		chargeVelocity.MaxAxesForce = Vector3.new(100000, 0, 100000)
		chargeVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
		chargeVelocity.Parent = rootPart

		local chargeDirection = getChargeDirection()
		chargeVelocity.VectorVelocity = chargeDirection * 100

		attachment.Orientation = Vector3.new(0, 0, 0)
		orientation.Attachment0 = attachment
		orientation.Parent = rootPart

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = {
			character,
			collectionService:GetTagged("morphed"),
			collectionService:GetTagged("turret")
		}

		-- every frame: report each living character / turret touching the charge hitbox once
		hitScanConnection = runService.RenderStepped:Connect(function()
			local touchingParts = workspace:GetPartsInPart(body.torso.chargeHitbox)
			for _, part in pairs(touchingParts) do
				if character:IsAncestorOf(part) == false and part.Parent.Parent then
					local l_Parent_0 = part.Parent.Parent
					if (part.Name == "collision" or part.Name == "blockHitbox" and collectionService:HasTag(l_Parent_0, "blocking")) and (collectionService:HasTag(l_Parent_0, "alive") and not collectionService:HasTag(l_Parent_0, "iframes") or collectionService:HasTag(l_Parent_0, "turret")) and table.find(hitTargets, l_Parent_0) == nil then
						table.insert(hitTargets, l_Parent_0)
						screenEffects.shakeScreen(6, 5, 15)

						-- a hit player gets temporary iframes and a speed boost to escape
						if collectionService:HasTag(l_Parent_0, "alive") then
							local hitPlayer = collectionService:GetPlayerFromCharacter(l_Parent_0)
							if hitPlayer and hitPlayer.Character then
								hitPlayer.Character:AddTag("iframes")
								hitPlayer.Character:AddTag("invincibility")

								local hum = hitPlayer.Character:FindFirstChildOfClass("Humanoid")
								if hum then
									hum.WalkSpeed = 45
								end

								task.delay(3, function()
									if hitPlayer.Character and hitPlayer.Character.Parent then
										hitPlayer.Character:RemoveTag("iframes")
										hitPlayer.Character:RemoveTag("invincibility")
										local human = hitPlayer.Character:FindFirstChildOfClass("Humanoid")
										if human then
											human.WalkSpeed = 30
										end
									end
								end)
							end
						end

						hitRegRemote:FireServer(l_Parent_0)
					end
				end
			end
		end)

		-- every 0.05 s: steer the charge and look for walls right in front of it
		directionConnection = runService.RenderStepped:Connect(function()
			if stepBusy == false then
				stepBusy = true

				-- the direction follows the joystick / keys, so mobile players can steer
				local currentChargeDir = getChargeDirection()

				if chargeVelocity and chargeVelocity.Parent then
					chargeVelocity.VectorVelocity = currentChargeDir * 100
				end

				if orientation and orientation.Parent then
					local targetCFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + currentChargeDir)
					orientation.CFrame = targetCFrame
				end

				local v35 = workspace:Raycast(rootPart.Position, currentChargeDir * 2, raycastParams)
				local v36 = workspace:Raycast(rootPart.Position, currentChargeDir * 12, raycastParams)

				if v35 ~= nil or v36 ~= nil then
					if v36 ~= nil and v36.Instance.Transparency == 1 then
						-- invisible wall (map boundary): stop and knock the Kolossos back
						animations.stop:Play(0.2, nil, 1.5)
						abilitiesRemote:FireServer("chargeImpact", v36.Position, v36.Instance, false)

						local knockbackVelocity = Instance.new("LinearVelocity")
						local knockbackDirection = currentChargeDir
						local knockbackConnection = nil
						knockbackConnection = knockbackVelocity.Destroying:Connect(function()
							knockbackConnection:Disconnect()
							knockbackConnection = nil
							animations.stop:Stop(0.2)
							stats:SetAttribute("canJump", true)
							stats:SetAttribute("canMove", true)
						end)
						knockbackVelocity.Name = "chargeKnockback"
						knockbackVelocity.Attachment0 = rootPart:FindFirstChildOfClass("Attachment")
						knockbackVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
						knockbackVelocity.MaxAxesForce = Vector3.new(100000, 0, 100000)
						knockbackVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
						knockbackVelocity.Parent = rootPart
						knockbackVelocity.VectorVelocity = knockbackDirection * 5

						require(clientReplication.shortcuts).setSmokeCharge(character)
						chargeVelocity:Destroy()
						debris:AddItem(knockbackVelocity, 0.7)
					elseif v35 ~= nil and v35.Instance.Transparency ~= 1 then
						-- solid wall: hit effect and a real knockback
						animations.chargeHit:Play(0.2, nil, 1)
						screenEffects.shakeScreen(6, 10, 20)

						if v35 ~= nil then
							require(clientReplication.shortcuts).setChargeEffect(character, { v35.Position, v35.Instance })
							abilitiesRemote:FireServer("chargeImpact", v35.Position, v35.Instance, true)
						else
							require(clientReplication.shortcuts).setChargeEffect(character, { v36.Position, v36.Instance })
							abilitiesRemote:FireServer("chargeImpact", v36.Position, v36.Instance, true)
						end

						local hitKnockbackDirection = currentChargeDir
						local hitKnockbackVelocity = Instance.new("LinearVelocity")
						local hitKnockbackConnection = nil
						local hitKnockbackSteppedConnection = nil
						local hitKnockbackStepBusy = false

						hitKnockbackVelocity.Name = "knockback"
						hitKnockbackVelocity.Attachment0 = rootPart:FindFirstChildOfClass("Attachment")
						hitKnockbackVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
						hitKnockbackVelocity.MaxAxesForce = Vector3.new(100000, 0, 100000)
						hitKnockbackVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
						hitKnockbackVelocity.Parent = rootPart

						hitKnockbackConnection = hitKnockbackVelocity.Destroying:Connect(function()
							charge.cancelCharge()
							knockbackSpeed = 30
							hitKnockbackConnection:Disconnect()
							hitKnockbackConnection = nil
							hitKnockbackSteppedConnection:Disconnect()
							hitKnockbackSteppedConnection = nil
						end)
						hitKnockbackSteppedConnection = runService.RenderStepped:Connect(function()
							if hitKnockbackStepBusy == false then
								hitKnockbackStepBusy = true
								if knockbackSpeed > 0 then
									knockbackSpeed = knockbackSpeed - 1
								end
								hitKnockbackVelocity.VectorVelocity = -hitKnockbackDirection * knockbackSpeed
								task.wait(0.03)
								hitKnockbackStepBusy = false
							end
						end)
						chargeVelocity:Destroy()
						debris:AddItem(hitKnockbackVelocity, 1.5)
					end
				end
				task.wait(0.05)
				stepBusy = false
			end
		end)

		-- the charge constraint is gone (timed out, replaced or cancelled): clean up
		chargeVelocityDestroyedConnection = chargeVelocity.Destroying:Connect(function()
			if orientation then orientation:Destroy() end

			local hum = character:FindFirstChildOfClass("Humanoid")
			if hum and originalAutoRotate ~= nil then
				hum.AutoRotate = originalAutoRotate
			end

			-- after a wall knockback the controls stay locked until the knockback is over
			if rootPart:FindFirstChild("knockback") then
				task.delay(1.5, function()
					if rootPart:FindFirstChild("knockback") then
						stats:SetAttribute("canJump", true)
						stats:SetAttribute("canMove", true)
					end
				end)
			else
				stats:SetAttribute("canJump", true)
				stats:SetAttribute("canMove", true)
			end

			slots.charge[1]:SetAttribute("active", false)
			-- Alternate sound fix: silence any charge sound still playing locally
			if character.torso and character.torso:FindFirstChild("torso") then
				local actualTorso = character.torso.torso
				if actualTorso:FindFirstChild("charging") then actualTorso.charging:Stop() end
				if actualTorso:FindFirstChild("chargingalt") then actualTorso.chargingalt:Stop() end
			end
			animations.charge:Stop(0.2)

			if chargeVelocityDestroyedConnection then
				chargeVelocityDestroyedConnection:Disconnect()
				chargeVelocityDestroyedConnection = nil
			end
			if hitScanConnection then
				hitScanConnection:Disconnect()
				hitScanConnection = nil
			end
			if directionConnection then
				directionConnection:Disconnect()
				directionConnection = nil
			end

			table.clear(hitTargets)
		end)

		animations.charge:Play(0.1, nil, 5.5)
		debris:AddItem(chargeVelocity, 5.5)
	end

	-- wasKnocked: the server already knocked the Kolossos back, so do not tell it again
	function charge.cancelCharge(wasKnocked)
		animations.charge:Stop(0.2)
		if rootPart:FindFirstChild("chargeBoost") then
			rootPart.chargeBoost:Destroy()
		end
		if rootPart:FindFirstChild("chargeOrientation") then
			rootPart.chargeOrientation:Destroy()
		end

		local hum = character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.AutoRotate = true
		end

		stats:SetAttribute("canJump", true)
		stats:SetAttribute("canMove", true)
		if not wasKnocked then
			abilitiesRemote:FireServer("cancelCharge")
		end
	end

	_knockbackAddedConnection = rootPart.ChildAdded:Connect(function(v49)
		if v49.Name == "knockback" then
			charge.cancelCharge(true)
		end
	end)
end

return charge
