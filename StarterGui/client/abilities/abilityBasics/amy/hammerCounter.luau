--[[
    AMY ROSE · HAMMER COUNTER  (client side)

    Defensive stance for Amy ("Outcoming Memories" style): the server is asked for her
    iframes (hammerCounterStart) and a Stepped loop looks for a living EXE or minion within
    14 studs for at most 3 seconds. The first one found triggers the counter hit
    (hammerCounterHit with that model). The stance ends by timeout (hammerCounterEnd), when the
    hammer attack slot is disabled from outside, or through cancelHammerCounter. It reuses the
    hammer attack cooldown.

    NOTE: no module requires this file at the moment (hammerAttack.luau has its own counter for
    Prime / Spectr Amy), so the arguments below are read from the function bodies and could not
    be verified at runtime.

    setHammerCounter(...) arguments (from usage):
      character        Model        Amy's model (HumanoidRootPart is the centre of the detection, excluded from it)
      cooldowns        Folder       displayPlayers.<player>.cooldowns ("amyHammerAttackCooldown")
      accessories      Instance     excluded from the detection together with Amy (her accessories)
      slots            table        { hammerAttack = { regularSlot, mobileSlot }, ... } (refreshed through updateAbilityTable)
      animations       table        animation tracks (hammerCounterStart / hammerCounterLoop / hammerCounterHit)
      abilitiesRemote  RemoteEvent  remotes.abilities (FireServer "hammerCounterStart" / "hammerCounterHit" / "hammerCounterEnd")
      (unused)
      shortcuts        table        abilities/shortcuts (cooldowns)
]]
local hammerCounter = {}

-- cleanup handles
local detectionConnection = nil
local enabledConnection = nil
local durationThread = nil

function hammerCounter.setHammerCounter(character, cooldowns, accessories, slots, animations, abilitiesRemote, _, shortcuts)
	-- hammerThrow calls this with the rebuilt slot table
	function hammerCounter.updateAbilityTable(newSlots)
		slots = newSlots
	end

	-- the animation tracks come from init: hammerCounterStart, hammerCounterLoop, hammerCounterHit

	function hammerCounter.hammerCounter(inputState) -- inputState = UserInputState of the bound action
		-- input + cooldown check (the hammer attack cooldown is reused for balance)
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "amyHammerAttackCooldown") == false
			and slots.hammerThrow[1]:GetAttribute("active") == false
			and slots.hammerSpin[1]:GetAttribute("active") == false then
			hammerCounter.callHammerCounter()
		end
	end

	function hammerCounter.callHammerCounter()
		-- preventive cleanup
		hammerCounter.cleanup()

		slots.hammerAttack[1]:SetAttribute("active", true)

		-- 1. play the wind-up animation, then chain the loop
		if animations.hammerCounterStart then
			animations.hammerCounterStart:Play(0.1)

			-- chain the loop once the wind-up is over
			task.delay(animations.hammerCounterStart.Length * 0.9, function()
				if slots.hammerAttack[1]:GetAttribute("active") then
					if animations.hammerCounterLoop then
						animations.hammerCounterLoop:Play(0.1)
					end
				end
			end)
		elseif animations.hammerCounterLoop then
			animations.hammerCounterLoop:Play(0.1)
		end

		-- 2. tell the server (iframes / defence)
		abilitiesRemote:FireServer("hammerCounterStart")

		-- 3. enemy detection (counter logic); the stance lasts 3 seconds at most
		local startTime = tick()
		local maxDuration = 3
		local _hitDetected = false -- kept from the original detection loop, no longer read

		detectionConnection = game:GetService("RunService").Stepped:Connect(function()
			-- time check
			if tick() - startTime >= maxDuration then
				hammerCounter.finishCounter(false) -- nobody was hit (timeout)
				return
			end

			-- look for a close EXE
			local detectionRadius = 14
			local myRoot = character:FindFirstChild("HumanoidRootPart")

			if myRoot then
				local overlapParams = OverlapParams.new()
				overlapParams.FilterType = Enum.RaycastFilterType.Exclude
				overlapParams.FilterDescendantsInstances = {character, accessories} -- Amy and her accessories are ignored

				local parts = workspace:GetPartBoundsInRadius(myRoot.Position, detectionRadius, overlapParams)

				for _, part in ipairs(parts) do
					local model = part.Parent
					if model and model:IsA("Model") then
						-- only an EXE or minion that is alive and not stunned counts
						if (model:HasTag("exe") or model:HasTag("minion")) and not model:HasTag("dead") and not model:HasTag("stunned") then
							-- full circle detection, there is no line of sight or angle check
							hammerCounter.triggerHit(model)
							return
						end
					end
				end
			end
		end)

		-- react to the ability being disabled from outside
		enabledConnection = slots.hammerAttack[1]:GetAttributeChangedSignal("enabled"):Connect(function()
			if slots.hammerAttack[1]:GetAttribute("enabled") == false then
				hammerCounter.cancelHammerCounter()
			end
		end)
	end

	function hammerCounter.triggerHit(target)
		hammerCounter.cleanup() -- stop the detection and the loops

		-- play the hit animation
		if animations.hammerCounterLoop then animations.hammerCounterLoop:Stop(0.1) end
		if animations.hammerCounterStart then animations.hammerCounterStart:Stop(0.1) end

		if animations.hammerCounterHit then
			animations.hammerCounterHit:Play(0.05)
		end

		-- tell the server which model was hit
		abilitiesRemote:FireServer("hammerCounterHit", target)

		-- cooldown and final cleanup
		shortcuts.secureLocalCooldowns(cooldowns, "amyHammerAttackCooldown")

		-- wait for the hit animation, then release the slot
		task.delay(0.8, function()
			slots.hammerAttack[1]:SetAttribute("active", false)
		end)
	end

	function hammerCounter.finishCounter(wasHit)
		hammerCounter.cleanup()

		if animations.hammerCounterLoop then animations.hammerCounterLoop:Stop(0.2) end
		if animations.hammerCounterStart then animations.hammerCounterStart:Stop(0.2) end

		abilitiesRemote:FireServer("hammerCounterEnd")

		if not wasHit then
			-- nobody was hit: apply the normal cooldown
			shortcuts.secureLocalCooldowns(cooldowns, "amyHammerAttackCooldown")
			slots.hammerAttack[1]:SetAttribute("active", false)
		end
	end

	function hammerCounter.cancelHammerCounter()
		hammerCounter.cleanup()

		if animations.hammerCounterStart then animations.hammerCounterStart:Stop(0.1) end
		if animations.hammerCounterLoop then animations.hammerCounterLoop:Stop(0.1) end
		if animations.hammerCounterHit then animations.hammerCounterHit:Stop(0.1) end

		abilitiesRemote:FireServer("hammerCounterEnd")

		if slots and slots.hammerAttack and slots.hammerAttack[1] then
			slots.hammerAttack[1]:SetAttribute("active", false)
		end
	end

	function hammerCounter.cleanup()
		if detectionConnection then
			detectionConnection:Disconnect()
			detectionConnection = nil
		end
		if enabledConnection then
			enabledConnection:Disconnect()
			enabledConnection = nil
		end
		if durationThread then
			task.cancel(durationThread)
			durationThread = nil
		end
	end
end

return hammerCounter