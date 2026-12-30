--[[
    ROUGE THE BAT · REMOTE TRAP  (client side)

    Wired by rouge/init.luau. Pressing the slot while grounded and with no live trap plays
    the "sensor" placement animation; when its "placed" marker is reached the trap position
    (a short downward ray, re-checked at that moment) is sent to the server and the local
    cooldown is applied. The slot shows "active" for one second after a successful
    placement.

    setRemoteTrap(...) arguments (from the call in rouge/init.luau):
      abilitiesScript       ModuleScript        the abilities script (not used here)
      cooldowns             Folder              displayPlayers.<player>.cooldowns (local cooldown values)
      stats                 Folder              PlayerGui.stats (canMove / canJump attributes)
      humanoid              Humanoid            character.Humanoid (FloorMaterial)
      character             Model               the local player's character (its Name builds the trap tag)
      humanoidRootPart      Part                character.HumanoidRootPart (origin of the ground ray)
      contextActionService  ContextActionService (not used here)
      collectionService     CollectionService   ("morphed" tag list, "'s remote trap" tag count)
      animations            table               { sensor = AnimationTrack } (placement animation)
      slots                 table               { remoteTrap = { regularSlot, mobileSlot } }
      abilitiesRemote       RemoteEvent         remotes.abilities (FireServer "remoteTrap")
      shortcuts             module              abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)

    Spanish comments of the decompiled file were translated to English.
]]
local remoteTrap = {}

function remoteTrap.setRemoteTrap(_, cooldowns, stats, humanoid, character, humanoidRootPart, _, collectionService, animations, slots, abilitiesRemote, shortcuts)
	-- We clear the references to old detonation buttons that will no longer be used
	slots.remoteTrap[1].abilityText.Text = ""

	function remoteTrap.remoteTrap(inputState)
		if inputState == Enum.UserInputState.Begin and not animations.sensor.IsPlaying then
			remoteTrap.callRemoteTrap()
		end
	end

	function remoteTrap.deactivateRemoteTrap()
		-- Empty function or simple cleanup, kept for compatibility
	end

	function remoteTrap.callRemoteTrap()
		-- Check whether traps are already active (maximum 1, or whatever the game allows; here it seems to be per tag)
		if #collectionService:GetTagged(character.Name .. "'s remote trap") <= 0
			and humanoid.FloorMaterial ~= Enum.Material.Air then
			if shortcuts.checkForCooldowns(cooldowns, "rougeRemoteTrapCooldown") == false then

				-- Raycast to place the trap on the ground
				local raycastParams = RaycastParams.new()
				raycastParams.FilterType = Enum.RaycastFilterType.Exclude
				raycastParams.FilterDescendantsInstances = {
					character,
					collectionService:GetTagged("morphed")
				}

				local groundHit = workspace:Raycast(humanoidRootPart.Position, Vector3.new(0, -5, 0, 0), raycastParams)

				if groundHit ~= nil then
					-- Placement animation
					local stoppedConnection = nil

					stoppedConnection = animations.sensor.Stopped:Connect(function()
						stoppedConnection:Disconnect()
						stoppedConnection = nil
						stats:SetAttribute("canMove", true)
						stats:SetAttribute("canJump", true)
					end)

					stats:SetAttribute("canMove", false)
					stats:SetAttribute("canJump", false)

					-- Connect an animation marker to send the event to the server
					local placedConnection = nil
					placedConnection = animations.sensor:GetMarkerReachedSignal("placed"):Connect(function()
						placedConnection:Disconnect()
						placedConnection = nil

						-- Re-check the ground in case the player moved
						raycastParams.FilterDescendantsInstances = {
							character,
							collectionService:GetTagged("morphed")
						}
						local groundHitNow = workspace:Raycast(humanoidRootPart.Position, Vector3.new(0, -5, 0, 0), raycastParams)

						if groundHitNow ~= nil then
							abilitiesRemote:FireServer("remoteTrap", groundHitNow.Position)
						else
							-- Fallback to the original position
							abilitiesRemote:FireServer("remoteTrap", groundHit.Position)
						end

						-- Apply the local cooldown immediately (simulated success)
						shortcuts.secureLocalCooldowns(cooldowns, "rougeRemoteTrapCooldown")
					end)

					animations.sensor:Play(0.2)

					-- UI feedback: show "ACTIVE" briefly
					slots.remoteTrap[1]:SetAttribute("active", true)
					task.delay(1, function()
						slots.remoteTrap[1]:SetAttribute("active", false)
					end)

					return
				end
			else
				return
			end
		else
			-- If a trap already exists, maybe destroy the previous one?
			-- For now we do nothing, or we could trigger deactivate.
			return
		end
	end

	function remoteTrap.cancelRemoteTrap()
		animations.sensor:Stop(0.2)
		stats:SetAttribute("canMove", true)
		stats:SetAttribute("canJump", true)
	end
end

return remoteTrap
