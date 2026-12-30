--[[
    AMY ROSE · HAMMER SPIN  (client side)

    Amy's spin attack: the spin animation plays, a hitbox follows the torso's hammerSpinHitbox
    through the shared "mainHitbox" slot and the animation's "boost" marker pushes her forward
    a little. The input only starts the spin while neither the hammer throw nor the plain hammer
    attack is active; the server hears about the start and every cancel.

    setHammerSpin(...) arguments (verified at runtime):
      hrp               Part          HumanoidRootPart (super form attributes are read on its parent = character)
      humanoid          Humanoid      AutoRotate / MoveDirection
      torsoFolder       Folder        character.torso (holds the hammerSpinHitbox part)
      stats             Folder        PlayerGui.stats (canRun / canJump locks)
      shortcuts         table         abilities/shortcuts (cooldowns, setHitbox, disconnectStuff)
      debris            Debris
      animations        table         animation tracks (hammerSpin)
      slots             table         { hammerSpin = { regularSlot, mobileSlot }, ... } (refreshed through updateAbilityTable)
      abilitiesRemote   RemoteEvent   remotes.abilities (FireServer "hammerSpin" / "cancelHammerSpin")
      hitboxes          table         { mainHitbox, secondaryHitbox } (shared hitbox connection table)
      cooldowns         Folder        displayPlayers.<player>.cooldowns
]]
local hammerSpin = {}

function hammerSpin.setHammerSpin(hrp, humanoid, torsoFolder, stats, shortcuts, debris, animations, slots, abilitiesRemote, hitboxes, cooldowns)
	-- hammerThrow calls this with the rebuilt slot table
	function hammerSpin.updateAbilityTable(newSlots)
		slots = newSlots
	end
	local hitTargets = {}
	-- the boost marker connection is never disconnected; the local is kept from the original setup
	local _boostMarkerConnection = nil

	function hammerSpin.hammerSpin(inputState)
		if inputState == Enum.UserInputState.Begin
			and shortcuts.checkForCooldowns(cooldowns, "amyHammerSpinCooldown") == false
			and slots.hammerThrow[1]:GetAttribute("active") == false
			and slots.hammerAttack[1]:GetAttribute("active") == false then
			hammerSpin.callHammerSpin()
			shortcuts.secureLocalCooldowns(cooldowns, "amyHammerSpinCooldown")
			abilitiesRemote:FireServer("hammerSpin")
		end
	end

	function hammerSpin.callHammerSpin()
		-- Super Amy keeps control of her movement while spinning
		local isSuper = hrp.Parent:GetAttribute("IsSuperForm") == true or hrp.Parent:GetAttribute("IsAmyPrime") == true

		if not isSuper then
			humanoid.AutoRotate = false
			stats:SetAttribute("canRun", false)
			stats:SetAttribute("canJump", false)
		else
			-- make sure they are enabled for Super Amy
			stats:SetAttribute("canRun", true)
			stats:SetAttribute("canJump", true)
		end

		slots.hammerSpin[1]:SetAttribute("active", true)
		animations.hammerSpin:Play(0.1, nil, 1.2)

		shortcuts.setHitbox(hitboxes, "mainHitbox", {
			torsoFolder.hammerSpinHitbox
		}, true, hitTargets)
		task.delay(1.5, function()
			-- the spin ends by itself after 1.5 s unless it was cancelled before
			if slots.hammerSpin[1]:GetAttribute("active") == true then
				hammerSpin.cancelHammerSpin()
			end
		end)
	end

	function hammerSpin.cancelHammerSpin()
		abilitiesRemote:FireServer("cancelHammerSpin")
		humanoid.AutoRotate = true
		slots.hammerSpin[1]:SetAttribute("active", false)
		animations.hammerSpin:Stop(0.3)

		-- always give the movement back when cancelling (safety net)
		stats:SetAttribute("canRun", true)
		stats:SetAttribute("canJump", true)

		shortcuts.disconnectStuff({
			hitboxes.mainHitbox
		})
	end

	-- "boost" marker of the spin animation: a short forward push
	_boostMarkerConnection = animations.hammerSpin:GetMarkerReachedSignal("boost"):Connect(function()
		local isSuper = hrp.Parent:GetAttribute("IsSuperForm") or hrp.Parent:GetAttribute("IsAmyPrime")

		-- Super Amy moves freely, so skip the forced push while she is already running
		if isSuper and humanoid.MoveDirection.Magnitude > 0.1 then
			return
		end

		local spinBoost = Instance.new("LinearVelocity")
		spinBoost.Name = "spinBoost"
		spinBoost.Attachment0 = hrp:FindFirstChildOfClass("Attachment")
		spinBoost.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		spinBoost.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
		if humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
			spinBoost.VectorVelocity = humanoid.MoveDirection * 25
		else
			spinBoost.VectorVelocity = hrp.CFrame.LookVector * 25
		end
		spinBoost.Parent = hrp
		debris:AddItem(spinBoost, 0.15)
	end)
end

return hammerSpin
