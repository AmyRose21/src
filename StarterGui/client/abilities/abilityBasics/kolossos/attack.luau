--[[
    KOLOSSOS · ATTACK  (client side)

    Charged punch: press to start the swing, hold to charge it (the animation is frozen on
    the "charged" marker and released with a second press), release to lunge forward.
    The arm hitboxes are synced to the animation markers and the server is told
    "attack" / "cancelAttack". Wired by kolossos/init.luau.

    setAttack(...) arguments (verified at runtime, not from the old dictionary):
      torso            Part        body.torso.torso (its "swing" sound plays on the swoosh marker)
      character        Model       the local player's character
      humanoid         Humanoid    the character's Humanoid (MoveDirection / FloorMaterial of the lunge)
      rootPart         Part        HumanoidRootPart (the lunge / knockback constraints live here)
      collectionService CollectionService (stunned / canHit tags)
      runService       RunService   (Stepped loops of the charge and the lunge)
      stats            Folder      PlayerGui.stats (canJump / isRunning attributes)
      cooldowns        Folder      displayPlayers.<player>.cooldowns
      abilitiesRemote  RemoteEvent remotes.abilities
      slots            table       { attack = { regularSlot, mobileSlot }, ... }
      animations       table       animation tracks (attack / grab)
      hitboxes         table       { mainHitbox, secondaryHitbox } (syncHitboxes bookkeeping)
      shortcuts        module      abilities/shortcuts
      animator         module      animator module (stop jumping / landing animations)
      body             table       { arm1, arm2, head, leg1, leg2, torso } (hitbox parts)

    Note: "v27", "v28" and "v33" (input state / signal instances) keep their decompiler
    names on purpose -- the static equivalence checker compares free identifiers token by
    token.
]]
local attack = {}

-- Variables
local localPlayer = game.Players.LocalPlayer
local replicatedStorage = game:GetService("ReplicatedStorage")
local displayPlayers = replicatedStorage:WaitForChild("displayPlayers")

function attack.setAttack(torso, character, humanoid, rootPart, collectionService, runService, stats, cooldowns, abilitiesRemote, slots, animations, hitboxes, shortcuts, animator, body)
	shortcuts.linkSwingToAnimation(animations.attack, torso.swing)
	local displayFolder = displayPlayers:FindFirstChild(localPlayer.Name)
	local chargeBusy = false
	local chargeTicks = 0
	local endMarkerReached = false
	local attackActive = false
	local hitboxConnections = {}
	local chargeConnection = nil
	local chargedMarkerConnection = nil
	local _rootPartChildAddedConnection = nil
	local _stunnedAddedConnection = nil

	-- a knockback landing on the root part stops the swing animation
	_rootPartChildAddedConnection = rootPart.ChildAdded:Connect(function(child)
		if child.Name == "knockback" then
			if rootPart:FindFirstChild("lunge") then
				rootPart.lunge:Destroy()
			elseif rootPart:FindFirstChild("lungeSlowdown") then
				rootPart.lungeSlowdown:Destroy()
			end
			animations.attack:Stop(0.1)
		end
	end)

	-- getting stunned does the same
	_stunnedAddedConnection = collectionService:GetInstanceAddedSignal("stunned"):Connect(function(v27)
		if v27 == character then
			if rootPart:FindFirstChild("lunge") then
				rootPart.lunge:Destroy()
			elseif rootPart:FindFirstChild("lungeSlowdown") then
				rootPart.lungeSlowdown:Destroy()
			end
			animations.attack:Stop(0.1)
		end
	end)

	function attack.attack(v28)
		-- Begin: start the swing when idle, not grabbed / hit / knocked back and no other main ability runs
		if v28 == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "kolossosAttackCooldown") == false and not displayFolder:FindFirstChild("grappled") then
			if attackActive == false and not animations.attack.IsPlaying and not collectionService:HasTag(character, "canHit") and rootPart:FindFirstChild("knockback") == nil and slots.grab[1]:GetAttribute("active") == false and slots.charge[1]:GetAttribute("active") == false and slots.block[1]:GetAttribute("active") == false then
				if rootPart:FindFirstChild("lunge") then
					rootPart.lunge:Destroy()
				elseif rootPart:FindFirstChild("lungeSlowdown") then
					rootPart.lungeSlowdown:Destroy()
				end
				shortcuts.secureLocalCooldowns(cooldowns, "kolossosAttackCooldown")
				abilitiesRemote:FireServer("attack")
				chargeTicks = 0
				endMarkerReached = false
				slots.attack[1]:SetAttribute("active", true)
				animator.stopJumpingAnimation()
				animator.stopAllLandingAnimations()
				attackActive = true
				table.clear(hitboxConnections)
				animations.attack:Play(0.1, nil, 1.5)
				stats:SetAttribute("canJump", false)
				animations.grab:Stop(0.1)
				local stoppedConnection = nil
				local endMarkerConnection = nil
				local enabledConnection = nil
				local canHitRemovedConnection = nil
				stoppedConnection = animations.attack.Stopped:Connect(function()
					stats:SetAttribute("canJump", true)
					attack.cancelAttack()
					slots.attack[1]:SetAttribute("active", false)
					attackActive = false
					shortcuts.disconnectStuff({
						stoppedConnection,
						endMarkerConnection,
						enabledConnection,
						chargedMarkerConnection,
						canHitRemovedConnection
					})
				end)
				-- shortly after the "end" marker the lunge becomes a slowdown
				endMarkerConnection = animations.attack:GetMarkerReachedSignal("end"):Connect(function()
					task.delay(0.05, function()
						if rootPart:FindFirstChild("lunge") then
							rootPart.lunge.Name = "lungeSlowdown"
						end
						endMarkerReached = true
					end)
				end)
				enabledConnection = slots.attack[1]:GetAttributeChangedSignal("enabled"):Connect(function()
					if slots.attack[1]:GetAttribute("enabled") == false then
						animations.attack:Stop(0.1)
					end
				end)
				-- "charged" marker: freeze the animation; every 0.1 s check whether the
				-- player pressed again (that releases the charged punch)
				chargedMarkerConnection = animations.attack:GetMarkerReachedSignal("charged"):Connect(function()
					animations.attack:AdjustSpeed(0)
					chargeConnection = runService.Stepped:Connect(function()
						if chargeBusy == false and attackActive == true then
							chargeBusy = true
							if chargeTicks < 0 then
								chargeTicks = chargeTicks + 1
							else
								attack.attack(Enum.UserInputState.End)
							end
							task.wait(0.1)
							chargeBusy = false
							return
						else
							if attackActive == false then
								shortcuts.disconnectStuff({
									chargeConnection
								})
							end
							return
						end
					end)
				end)
				canHitRemovedConnection = collectionService:GetInstanceRemovedSignal("canHit"):Connect(function(v33)
					if v33 == character then
						slots.attack[1]:SetAttribute("active", false)
					end
				end)
				return
			end
		elseif v28 == Enum.UserInputState.End and attackActive == true then
			-- End: release the punch and lunge forward (unless stunned / knocked)
			animator.stopJumpingAnimation()
			animator.stopAllLandingAnimations()
			attackActive = false
			shortcuts.disconnectStuff({
				chargedMarkerConnection,
				chargeConnection
			})
			shortcuts.syncHitboxes(animations.attack, {
				body.arm1.hitbox,
				body.arm2.hitbox
			}, hitboxConnections, hitboxes, true)
			animations.attack:AdjustSpeed(1)
			if not collectionService:HasTag(character, "stunned") and rootPart:FindFirstChild("knocked") == nil then
				local lungeConnection = nil
				local lungeBusy = false
				local lungeSpeed = 20
				if rootPart:FindFirstChild("lunge") then
					rootPart.lunge:Destroy()
				end
				local lungeVelocity = Instance.new("LinearVelocity")
				lungeVelocity.Name = "lunge"
				lungeVelocity.Attachment0 = rootPart:FindFirstChildOfClass("Attachment")
				lungeVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
				lungeVelocity.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
				lungeVelocity.Parent = rootPart
				lungeConnection = runService.Stepped:Connect(function()
					-- after the "end" marker the lunge accelerates up to 40, capped by a small wait
					if endMarkerReached == true then
						if lungeBusy == false then
							lungeBusy = true
							if lungeSpeed < 40 then
								lungeSpeed = lungeSpeed + 1
							end
							task.wait(0.02)
							lungeBusy = false
						end
						if stats:GetAttribute("isRunning") == true then
							lungeVelocity.VectorVelocity = humanoid.MoveDirection * lungeSpeed
							if collectionService:HasTag(character, "shot") then
								lungeVelocity.VectorVelocity = lungeVelocity.VectorVelocity * 0.75
								return
							end
						else
							lungeVelocity.VectorVelocity = humanoid.MoveDirection * 15
							return
						end
					elseif humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) and stats:GetAttribute("isRunning") == true and humanoid.FloorMaterial ~= Enum.Material.Air then
						if collectionService:HasTag(character, "shot") then
							lungeVelocity.VectorVelocity = humanoid.MoveDirection * 60
							return
						else
							lungeVelocity.VectorVelocity = humanoid.MoveDirection * 67
							return
						end
					elseif humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) and stats:GetAttribute("isRunning") == true and humanoid.FloorMaterial == Enum.Material.Air then
						lungeVelocity.VectorVelocity = humanoid.MoveDirection * 35
						return
					else
						lungeVelocity.VectorVelocity = humanoid.MoveDirection * 15
					end
				end)
				-- initial push (running: full speed)
				if humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) and stats:GetAttribute("isRunning") == true then
					if collectionService:HasTag(character, "shot") then
						lungeVelocity.VectorVelocity = humanoid.MoveDirection * 60
					else
						lungeVelocity.VectorVelocity = humanoid.MoveDirection * 67
					end
				end
				task.delay(3, function()
					if lungeVelocity ~= nil then
						lungeVelocity:Destroy()
					end
					shortcuts.disconnectStuff({
						lungeConnection
					})
				end)
			end
			table.clear(hitboxConnections)
		end
	end

	function attack.cancelAttack()
		abilitiesRemote:FireServer("cancelAttack")
		animations.attack:Stop(0.1)
	end
end

return attack
