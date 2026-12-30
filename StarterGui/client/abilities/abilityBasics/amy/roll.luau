--[[
    AMY ROSE · ROLL  (client side)

    Amy's dodge roll: a LinearVelocity "rollBoost" throws her forward while an AlignOrientation
    "rollOrientation" keeps her upright and the roll animation plays. The input only starts the
    roll on the ground. Cancelling, the roll velocity being destroyed or the slot being disabled
    all clean up and tell the server "cancelRoll".

    setRoll(...) arguments (verified at runtime):
      humanoid          Humanoid      FloorMaterial (air check)
      hrp               Part          HumanoidRootPart (velocity / orientation attach here, "land" sound)
      torsoPart         Part          character.torso.torso (not used)
      runService        RunService    Stepped (decelerates the roll)
      cooldowns         Folder        displayPlayers.<player>.cooldowns
      abilitiesRemote   RemoteEvent   remotes.abilities (FireServer "roll" / "cancelRoll")
      slots             table         { roll = { regularSlot, mobileSlot }, ... } (refreshed through updateAbilityTable)
      animations        table         animation tracks (roll)
      shortcuts         table         abilities/shortcuts (cooldowns, disconnectStuff)
]]
local roll = {}

function roll.setRoll(humanoid, hrp, _, runService, cooldowns, abilitiesRemote, slots, animations, shortcuts)
	-- hammerThrow calls this with the rebuilt slot table
	function roll.updateAbilityTable(newSlots)
		slots = newSlots
	end

	function roll.roll(inputState) -- inputState = UserInputState of the bound action
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "amyRollCooldown") == false
			and humanoid.FloorMaterial ~= Enum.Material.Air then
			roll.callRoll()
			shortcuts.secureLocalCooldowns(cooldowns, "amyRollCooldown")
			abilitiesRemote:FireServer("roll")
		end
	end

	function roll.callRoll()
		if slots.roll ~= nil and slots.roll[1] ~= nil and humanoid.FloorMaterial ~= Enum.Material.Air then
			slots.roll[1]:SetAttribute("active", true)
			animations.roll:Play(0.1, nil, 1.1)
			local rollVelocity = Instance.new("LinearVelocity")
			local hrpAttachment = hrp:FindFirstChildOfClass("Attachment")
			local rollOrientation = Instance.new("AlignOrientation")
			-- the connections are declared up front because the callbacks below disconnect each other
			local decelerating = false
			local enabledConnection = nil
			local soundConnection = nil
			local boostConnection = nil
			local destroyConnection = nil
			local steppedConnection = nil
			rollVelocity.Name = "rollBoost"
			rollVelocity.Attachment0 = hrp:FindFirstChildOfClass("Attachment")
			rollVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			-- solid horizontal force and nothing on Y so gravity still acts
			rollVelocity.MaxAxesForce = Vector3.new(40000, 0, 40000)

			rollOrientation.Name = "rollOrientation"
			rollOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
			rollOrientation.RigidityEnabled = true

			-- the slot being disabled (stun, death, ...) ends the roll
			enabledConnection = slots.roll[1]:GetAttributeChangedSignal("enabled"):Connect(function()
				if slots.roll[1]:GetAttribute("enabled") == false then
					rollVelocity:Destroy()
					rollOrientation:Destroy()
				end
			end)
			soundConnection = animations.roll:GetMarkerReachedSignal("sound"):Connect(function()
				hrp.land:Play()
				shortcuts.disconnectStuff({
					soundConnection
				})
			end)
			boostConnection = animations.roll:GetMarkerReachedSignal("boost"):Connect(function()
				rollVelocity.Parent = hrp

				-- flatten the direction so the roll never lifts Amy off the ground
				local lookDirection = hrp.CFrame.LookVector
				local flatDirection = Vector3.new(lookDirection.X, 0, lookDirection.Z).Unit
				rollVelocity.VectorVelocity = flatDirection * 60

				hrpAttachment.Orientation = -hrp.Orientation
				rollOrientation.Attachment0 = hrpAttachment
				rollOrientation.Parent = hrp
				shortcuts.disconnectStuff({
					boostConnection
				})
				steppedConnection = runService.Stepped:Connect(function()
					if decelerating == false then
						decelerating = true
						-- keep Y at 0 while slowing down
						local currentVelocity = rollVelocity.VectorVelocity
						rollVelocity.VectorVelocity = Vector3.new(currentVelocity.X * 0.85, 0, currentVelocity.Z * 0.85)
						task.wait(0.2)
						decelerating = false
					end
				end)
			end)
			destroyConnection = rollVelocity.Destroying:Connect(function()
				abilitiesRemote:FireServer("cancelRoll")
				shortcuts.disconnectStuff({
					destroyConnection,
					enabledConnection,
					steppedConnection,
					soundConnection,
					boostConnection
				})
				if slots.roll ~= nil and slots.roll[1] ~= nil then
					slots.roll[1]:SetAttribute("active", false)
				end
				animations.roll:Stop(0.2)
			end)
			task.delay(1, function()
				if rollOrientation then rollOrientation:Destroy() end
				if rollVelocity then rollVelocity:Destroy() end
			end)
			return
		else
			roll.cancelRoll()
			return
		end
	end

	function roll.cancelRoll()
		abilitiesRemote:FireServer("cancelRoll")
		if hrp:FindFirstChild("rollBoost") then
			hrp.rollBoost:Destroy()
		end
		if hrp:FindFirstChild("rollOrientation") then
			hrp.rollOrientation:Destroy()
		end
	end
end

return roll
