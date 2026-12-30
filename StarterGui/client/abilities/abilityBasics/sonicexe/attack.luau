--[[
    SONIC.EXE · ATTACK  (client side)

    The EXE's held claw attack. Pressing the key (outside cooldown, not grappled and with
    nothing else running) starts the swing, locks jumping and tells the server with
    FireServer("attack"). Holding the key past the animation's "charged" marker speeds the
    swing up one step per 0.1 s (up to 5 steps). Releasing it stops the charge, syncs the
    arm hitboxes with the animation and sends the EXE into a lunge towards its move
    direction; a knockback or a stun ends the lunge and stops the swing.

    setAttack(...) arguments (verified at runtime, not from the old dictionary):
      torso                Part          bodyParts.torso.torso (its "swing" sound follows the animation)
      character            Model         local player's character
      humanoid             Humanoid      character.Humanoid (MoveDirection / FloorMaterial)
      humanoidRootPart     Part          character.HumanoidRootPart (lunge / knockback holders)
      collectionService    CollectionService
      runService           RunService    Stepped (charge timer / lunge velocity)
      stats                Folder        PlayerGui.stats (canJump / isRunning attributes)
      cooldowns            Folder        displayPlayers.<player>.cooldowns (local cooldown values)
      abilitiesRemote      RemoteEvent   remotes.abilities (FireServer "attack" / "cancelAttack")
      slots                table         { attack = { regularSlot, mobileSlot }, ... }
      animations           table         { attack = AnimationTrack, ... }
      hitboxes             table         { mainHitbox, secondaryHitbox } hitbox registry
      shortcuts            module        abilities/shortcuts (cooldowns / linkSwingToAnimation / syncHitboxes / disconnectStuff)
      animatorModule       module        client animator (stopJumpingAnimation / stopAllLandingAnimations)
      bodyParts            table         { arm1, arm2, leg1, leg2, head, torso } (arm hitboxes)
]]
local attack = {}

-- the local player's display folder holds the "grappled" state checked before every attack
local localPlayer = game.Players.LocalPlayer
local replicatedStorage = game:GetService("ReplicatedStorage")
local displayPlayers = replicatedStorage:WaitForChild("displayPlayers")

function attack.setAttack(torso, character, humanoid, humanoidRootPart, collectionService, runService, stats, cooldowns, abilitiesRemote, slots, animations, hitboxes, shortcuts, animatorModule, bodyParts)
	shortcuts.linkSwingToAnimation(animations.attack, torso.swing)
	local displayFolder = displayPlayers:FindFirstChild(localPlayer.Name)
	local isStepping = false -- one charge step is in progress (throttle)
	local chargeLevel = 0 -- charge steps done so far (also the minimum lunge level)
	local isSlowedDown = false -- the swing's "end" marker was reached: the lunge starts slower
	local isAttacking = false
	local hitboxList = {} -- hitboxes handed to shortcuts.syncHitboxes
	local chargeSteppedConn = nil
	local chargedMarkerConn = nil

	-- both slots announce that the attack is a held key
	local abilityName = slots.attack[1].abilityName
	abilityName.Text = abilityName.Text .. " (HOLD)"
	abilityName = slots.attack[2].abilityName
	abilityName.Text = abilityName.Text .. " (HOLD)"

	-- Defined but never called in this build (kept 1:1 from the original): removes the
	-- lunge mover, or its slowed-down remainder.
	local function _destroyLunge()
		if humanoidRootPart:FindFirstChild("lunge") then
			humanoidRootPart.lunge:Destroy()
			return
		else
			if humanoidRootPart:FindFirstChild("lungeSlowdown") then
				humanoidRootPart.lungeSlowdown:Destroy()
			end
			return
		end
	end

	-- a knockback child on the root ends the lunge and stops the swing
	humanoidRootPart.ChildAdded:Connect(function(child)
		if child.Name == "knockback" then
			if humanoidRootPart:FindFirstChild("lunge") then
				humanoidRootPart.lunge:Destroy()
			elseif humanoidRootPart:FindFirstChild("lungeSlowdown") then
				humanoidRootPart.lungeSlowdown:Destroy()
			end
			animations.attack:Stop(0.1)
		end
	end)

	-- being stunned does the same
	collectionService:GetInstanceAddedSignal("stunned"):Connect(function(taggedInstance)
		if taggedInstance == character then
			if humanoidRootPart:FindFirstChild("lunge") then
				humanoidRootPart.lunge:Destroy()
			elseif humanoidRootPart:FindFirstChild("lungeSlowdown") then
				humanoidRootPart.lungeSlowdown:Destroy()
			end
			animations.attack:Stop(0.1)
		end
	end)

	-- inputState = the input state of the bound key
	function attack.attack(inputState)
		if inputState == Enum.UserInputState.Begin
		and shortcuts.checkForCooldowns(cooldowns, "sonicExeAttackCooldown") == false
		and not displayFolder:FindFirstChild("grappled") then
			-- only from a clean state: no swing playing, no other ability active, no hit / knockback
			if isAttacking == false
			and not animations.attack.IsPlaying
			and not collectionService:HasTag(character, "canHit")
			and humanoidRootPart:FindFirstChild("knockback") == nil
			and slots.invisibility[1]:GetAttribute("active") == false
			and slots.spindash[1]:GetAttribute("active") == false then
				if humanoidRootPart:FindFirstChild("lunge") then
					humanoidRootPart.lunge:Destroy()
				elseif humanoidRootPart:FindFirstChild("lungeSlowdown") then
					humanoidRootPart.lungeSlowdown:Destroy()
				end
				shortcuts.secureLocalCooldowns(cooldowns, "sonicExeAttackCooldown")
				abilitiesRemote:FireServer("attack")
				chargeLevel = 0
				isSlowedDown = false
				slots.attack[1]:SetAttribute("active", true)
				animatorModule.stopJumpingAnimation()
				animatorModule.stopAllLandingAnimations()
				isAttacking = true
				table.clear(hitboxList)
				animations.attack:Play(0.1, nil, 2)
				stats:SetAttribute("canJump", false)
				local stoppedConn
				local endMarkerConn
				local enabledConn
				local canHitRemovedConn

				-- the swing ending (also after cancelAttack) restores jumping and unhooks everything
				stoppedConn = animations.attack.Stopped:Connect(function()
					stats:SetAttribute("canJump", true)
					attack.cancelAttack()
					slots.attack[1]:SetAttribute("active", false)
					isAttacking = false
					shortcuts.disconnectStuff({
						stoppedConn,
						endMarkerConn,
						enabledConn,
						chargedMarkerConn,
						canHitRemovedConn
					})
				end)

				-- once the swing's "end" marker is reached, a later lunge starts in its slowed-down form
				endMarkerConn = animations.attack:GetMarkerReachedSignal("end"):Connect(function()
					task.delay(0.05, function()
						if humanoidRootPart:FindFirstChild("lunge") then
							humanoidRootPart.lunge.Name = "lungeSlowdown"
						end
						isSlowedDown = true
					end)
				end)

				-- disabling the slot stops the swing
				enabledConn = slots.attack[1]:GetAttributeChangedSignal("enabled"):Connect(function()
					if slots.attack[1]:GetAttribute("enabled") == false then
						animations.attack:Stop(0.1)
					end
				end)

				-- holding the key past the "charged" marker speeds the swing up step by step;
				-- the fifth step releases the key on its own
				chargedMarkerConn = animations.attack:GetMarkerReachedSignal("charged"):Connect(function()
					animations.attack:AdjustSpeed(0)
					chargeSteppedConn = runService.Stepped:Connect(function()
						-- local copy of the flag (same value: nothing runs in between); reading the
						-- captured variable directly makes the type checker narrow it to a constant
						local isAttackingNow = isAttacking
						if isStepping == false and isAttackingNow == true then
							isStepping = true
							if chargeLevel < 5 then
								chargeLevel = chargeLevel + 1
							else
								attack.attack(Enum.UserInputState.End)
							end
							task.wait(0.1)
							isStepping = false
							return
						else
							if isAttacking == false then
								shortcuts.disconnectStuff({
									chargeSteppedConn
								})
							end
							return
						end
					end)
				end)

				-- a successful hit (the "canHit" tag leaving the character) ends the active state
				canHitRemovedConn = collectionService:GetInstanceRemovedSignal("canHit"):Connect(function(untaggedInstance)
					if untaggedInstance == character then
						slots.attack[1]:SetAttribute("active", false)
					end
				end)
				return
			end
		elseif inputState == Enum.UserInputState.End and isAttacking == true then
			-- releasing the key: end the charge and lunge forwards
			animatorModule.stopJumpingAnimation()
			animatorModule.stopAllLandingAnimations()
			isAttacking = false
			shortcuts.disconnectStuff({
				chargedMarkerConn,
				chargeSteppedConn
			})
			shortcuts.syncHitboxes(animations.attack, {
				bodyParts.arm1.hitbox,
				bodyParts.arm2.hitbox
			}, hitboxList, hitboxes, true)
			animations.attack:AdjustSpeed(1)
			if not collectionService:HasTag(character, "stunned") and humanoidRootPart:FindFirstChild("knocked") == nil and chargeLevel >= 0.2 then
				local lungeConn
				local lungeThrottled = false -- one speed-up step in progress (throttle)
				local lungeSpeed = 19
				local lunge = Instance.new("LinearVelocity")
				lunge.Name = "lunge"
				lunge.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
				lunge.ForceLimitMode = Enum.ForceLimitMode.PerAxis
				lunge.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
				lunge.Parent = humanoidRootPart

				-- every physics step: push the EXE along its move direction. In the slowed-down
				-- phase the speed ramps 19 -> 45; a running EXE lunges harder, an "shot" one softer.
				lungeConn = runService.Stepped:Connect(function()
					if isSlowedDown == true then
						if lungeThrottled == false then
							lungeThrottled = true
							if lungeSpeed < 45 then
								lungeSpeed = lungeSpeed + 1
							end
							task.wait(0.02)
							lungeThrottled = false
						end
						if stats:GetAttribute("isRunning") == true then
							lunge.VectorVelocity = humanoid.MoveDirection * lungeSpeed
							if collectionService:HasTag(character, "shot") then
								lunge.VectorVelocity = lunge.VectorVelocity * 0.75
								return
							end
						else
							lunge.VectorVelocity = humanoid.MoveDirection * 15
							return
						end
					elseif humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) and stats:GetAttribute("isRunning") == true and humanoid.FloorMaterial ~= Enum.Material.Air then
						if collectionService:HasTag(character, "shot") then
							lunge.VectorVelocity = humanoid.MoveDirection * 56
							return
						else
							lunge.VectorVelocity = humanoid.MoveDirection * 63
							return
						end
					elseif humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) and stats:GetAttribute("isRunning") == true and humanoid.FloorMaterial == Enum.Material.Air then
						lunge.VectorVelocity = humanoid.MoveDirection * 40
						return
					else
						lunge.VectorVelocity = humanoid.MoveDirection * 15
					end
				end)

				-- the lunge starts at full speed right away (softer when the EXE has been shot)
				if humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) and stats:GetAttribute("isRunning") == true then
					if collectionService:HasTag(character, "shot") then
						lunge.VectorVelocity = humanoid.MoveDirection * 56
					else
						lunge.VectorVelocity = humanoid.MoveDirection * 63
					end
				end

				-- the lunge ends by itself after 3 s
				task.delay(3, function()
					if lunge ~= nil then
						lunge:Destroy()
					end
					shortcuts.disconnectStuff({
						lungeConn
					})
				end)
			end
			table.clear(hitboxList)
		end
	end

	function attack.cancelAttack()
		abilitiesRemote:FireServer("cancelAttack")
		animations.attack:Stop(0.1)
	end
end

return attack
