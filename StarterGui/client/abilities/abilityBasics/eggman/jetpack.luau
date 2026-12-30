--[[
    EGGMAN · JETPACK  (client side)

    Wires Eggman's jetpack. The "jetpack" action asks the server to start the jetpack
    (the ability slot is marked active and that mark is cleared again 4 seconds later).
    While the server's "jetpackTimer" value exists in the player's display folder its
    number is shown on the slot; when the timer is destroyed the slot is deactivated
    again. Set up once by eggman/init.luau (setJetpack).

    setJetpack(...) arguments (from the real call site in eggman/init.luau):
      humanoid             Humanoid       character.Humanoid (Died unbinds the "useJetpack" action)
      _                    Folder         bodyParts.torso (not used here)
      _                    Part           character.HumanoidRootPart (not used here)
      _                    Debris         (not used here)
      contextActionService ContextActionService (UnbindAction)
      _                    UserInputService (not used here)
      _                    TweenService   (not used here)
      _                    RunService     (not used here)
      cooldowns            Folder         displayPlayers.<player>.cooldowns (local cooldown values)
      _                    Folder         PlayerGui.stats (not used here)
      abilitiesRemote      RemoteEvent    remotes.abilities (FireServer "jetpack")
      slots                table          { turret, jetpack, zapper } = { regularSlot, mobileSlot }
      animations           table          the kit's animation tracks (turretPlaced is checked here)
      shortcuts            module         abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
      secondaryHud         Folder         hud.secondaryHud (its bar / bind children are only waited for here)
      displayFolder        Folder         displayPlayers.<player> (its "jetpackTimer" child drives the slot text)
      _                    module         client dataStorage (not used here)
      _                    module         client mobileButtons (not used here)
]]
local jetpack = {}

function jetpack.setJetpack(humanoid, _, _, _, contextActionService, _, _, _, cooldowns, _, abilitiesRemote, slots, animations, shortcuts, secondaryHud, displayFolder, _, _)
	local bar = secondaryHud:WaitForChild("bar")
	-- WaitForChild yields, so the statement stays although bind is never read
	local bind = bar:WaitForChild("bind")
	-- The slots below are declared but never read by the original. They are kept (as `_`)
	-- so the order and number of local declarations stays identical to the decompiled file.
	local _ = bar.stains
	local _ = bar.bar.charge
	local _ = TweenInfo.new(0.03, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
	local _ = nil
	-- never set to true anywhere in the original, so the timer's destruction always cancels the jetpack
	local cancelSuppressed = false
	local _ = 0
	local _ = false
	local _ = nil
	local childAddedConnection = nil
	local _ = nil
	local _ = nil
	local diedConnection = nil

	-- Begin only: legal while the turret is idle and not being placed, and outside the cooldown
	function jetpack.jetpack(inputState)
		if inputState == Enum.UserInputState.Begin and shortcuts.checkForCooldowns(cooldowns, "eggmanJetpackCooldown") == false and slots.turret[1]:GetAttribute("active") == false and not animations.turretPlaced.IsPlaying then
			shortcuts.secureLocalCooldowns(cooldowns, "eggmanJetpackCooldown")
			jetpack.callJetpack()
		end
	end

	function jetpack.callJetpack()
		slots.jetpack[1]:SetAttribute("active", true)
		abilitiesRemote:FireServer("jetpack")

		task.delay(4, function()
			slots.jetpack[1]:SetAttribute("active", false)
		end)
	end

	function jetpack.useJetpack() end

	function jetpack.cancelJetpack()
		slots.jetpack[1]:SetAttribute("active", false)
	end

	childAddedConnection = displayFolder.ChildAdded:Connect(function(jetpackTimer)
		if jetpackTimer.Name == "jetpackTimer" and jetpackTimer.Parent ~= nil then
			local valueConnectionRegister = nil
			local destroyingConnectionRegister = nil
			slots.jetpack[1].abilityText.Text = jetpackTimer.Value
			valueConnectionRegister = jetpackTimer:GetPropertyChangedSignal("Value"):Connect(function()
				slots.jetpack[1].abilityText.Text = jetpackTimer.Value
			end)
			-- the decompiler split each connection variable into an outer register and the copy the
			-- Destroying callback closes over; both halves are kept
			local valueConnection, destroyingConnection = valueConnectionRegister, destroyingConnectionRegister
			destroyingConnection = jetpackTimer.Destroying:Connect(function()
				destroyingConnection:Disconnect()
				destroyingConnection = nil
				valueConnection:Disconnect()
				valueConnection = nil
				if cancelSuppressed == false then
					jetpack.cancelJetpack()
				end
				slots.jetpack[1].abilityText.Text = ""
			end)
		end
	end)

	diedConnection = humanoid.Died:Connect(function()
		contextActionService:UnbindAction("useJetpack")
	end)
end
return jetpack
