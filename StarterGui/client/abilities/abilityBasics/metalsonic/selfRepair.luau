--!strict
--[[
    METAL SONIC · SELF REPAIR  (client side)  -- NOT WIRED

    Nothing requires this module: metalsonic/init.luau only wires grapple, push and
    selfDestruct (its slots table has no "selfRepair" entry) and no script calls
    setSelfRepair. The code is kept exactly as it was.

    When called, setSelfRepair creates the mobile "selfRepair" button, binds the input
    ("selfRepair": C / L1, priority 2003) and the button click to selfRepair(inputState),
    which reports "selfRepair" to the server while no "metalsonicSelfRepairCooldown" value
    exists and the grapple and push slots are inactive; "selfRepairState" from the server
    toggles the slot's "active" attribute.

    setSelfRepair(...) arguments (NO call site exists: the roles below come from the body
    and from the old parameter dictionary, which agree wherever the body reads the value):
      _                  ?              old dictionary: displayPlayers -- never read (role not verified)
      slots              table          { selfRepair, grapple, push = { regularSlot, mobileSlot } } (old dictionary: "abilities (ui)")
      abilitiesRemote    RemoteEvent     remotes.abilities (FireServer "selfRepair", OnClientEvent)
      userInputService   UserInputService (BindActionAtPriority, TouchEnabled)
      cooldowns          Folder          displayPlayers.<player>.cooldowns (old dictionary: "cooldowns folder")
      mobileButtons      module          client mobileButtons (createMobileButton)
      _                  ?              old dictionary: gui module -- never read (role not verified)

    Spanish comments of the decompiled file were translated to English.
]]
local selfRepair = {}

function selfRepair.setSelfRepair(_, slots, abilitiesRemote, userInputService, cooldowns, mobileButtons, _)
	-- Create the mobile button (the template is reused; position 3 or 4 depending on preference, a custom one is used here)
	local mobileButton = mobileButtons.createMobileButton("selfRepair", "metalsonicGrapple", "button3", false, nil, true)

	-- PC UI (third button, letter C). buttonUI is never read; the index itself stays as in the original
	local buttonUI = slots.selfRepair[1]

	-- A generic or an existing animation is reused for the client
	-- (the heavy visual logic lives on the server / replication)

	function selfRepair.selfRepair(inputState)
		if inputState == Enum.UserInputState.Begin then
			-- Check cooldowns and blocking states
			if cooldowns:FindFirstChild("metalsonicSelfRepairCooldown") == nil
				and slots.grapple[1]:GetAttribute("active") == false
				and slots.push[1]:GetAttribute("active") == false then

				abilitiesRemote:FireServer("selfRepair")
				-- No local cooldown is applied right away because the server validates health
			end
		end
	end

	-- Bind the input
	userInputService:BindActionAtPriority("selfRepair", function(_, state, _)
		selfRepair.selfRepair(state)
	end, false, 2003, Enum.KeyCode.C, Enum.KeyCode.ButtonL1)

	-- Connect the mobile button
	mobileButton.button.MouseButton1Click:Connect(function()
		selfRepair.selfRepair(Enum.UserInputState.Begin)
	end)

	-- Hide / show per device (managed by init, but visibility is ensured on mobile)
	if userInputService.TouchEnabled then
		mobileButton.Visible = true
	end

	-- [VISUAL] Listen for the event that tells when to activate the "Active" UI
	local connection
	connection = abilitiesRemote.OnClientEvent:Connect(function(action, status)
		if action == "selfRepairState" then
			if status == true then
				slots.selfRepair[1]:SetAttribute("active", true)
			else
				slots.selfRepair[1]:SetAttribute("active", false)
			end
		end
	end)
end

return selfRepair
