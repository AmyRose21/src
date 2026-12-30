--[[
    BLAZE THE CAT · FIRE TORNADO  (client side)

    Wired by blaze/init.luau. Pressing the slot (outside the cooldown and while the heat
    wave is not active) locks movement for a 0.5 s charge, then launches Blaze forward
    with a LinearVelocity ("fireTornadoBoost") for 3 s: the velocity follows her move
    direction and shrinks by 5 % every 0.1 s. While the boost lives, every RenderStepped
    frame collects the "collision" parts inside torso.fireTornadoHitbox and reports each
    model not yet reported (tagged "exe") to the hit registration remote; a model leaves
    the reported list again 0.35 s later.

    setFireTornado(...) arguments (from the call in blaze/init.luau):
      currentCamera        Camera             Workspace.CurrentCamera (not used here)
      character            Model              the local player's character (torso.fireTornadoHitbox; own parts are ignored)
      humanoid             Humanoid           character.Humanoid (MoveDirection, AutoRotate)
      humanoidRootPart     Part               character.HumanoidRootPart (the boost lives here)
      cooldowns            Folder             displayPlayers.<player>.cooldowns (local cooldown values)
      stats                Folder             PlayerGui.stats (canMove / canJump / muteFootstepSounds)
      tweenService         TweenService       (not used here)
      runService           RunService         (RenderStepped)
      debris               Debris             destroys the boost after 3 s
      collectionService    CollectionService  ("exe" / "spinning" tags)
      slots                table              { fireTornado = { regularSlot, mobileSlot }, heatWave = {...} }
      abilitiesRemote      RemoteEvent        remotes.abilities (FireServer "chargeFireTornado" / "fireTornado" / "cancelFireTornado")
      animations           table              { fireTornado = AnimationTrack, fireTornadoCharge = AnimationTrack }
      shortcuts            module             abilities/shortcuts (checkForCooldowns / secureLocalCooldowns)
      hitRegRemote         RemoteEvent        remotes.hitReg (FireServer with the hit model)
]]
local fireTornado = {}

function fireTornado.setFireTornado(_, character, humanoid, humanoidRootPart, cooldowns, stats, _, runService, debris, collectionService, slots, abilitiesRemote, animations, shortcuts, hitRegRemote)
	local fireTornadoHitbox = character.torso.fireTornadoHitbox
	local _spinningRemovedConnection = nil
	local hitTargets = {}

	function fireTornado.fireTornado(inputState)
		if inputState == Enum.UserInputState.Begin
			and slots.heatWave[1]:GetAttribute("active") == false
			and shortcuts.checkForCooldowns(cooldowns, "blazeFireTornadoCooldown") == false then
			shortcuts.secureLocalCooldowns(cooldowns, "blazeFireTornadoCooldown")
			fireTornado.callFireTornado()
		end
	end

	function fireTornado.callFireTornado()
		slots.fireTornado[1]:SetAttribute("active", true)
		animations.fireTornadoCharge:Play(0.2)
		abilitiesRemote:FireServer("chargeFireTornado")
		stats:SetAttribute("canMove", false)
		stats:SetAttribute("canJump", false)
		stats:SetAttribute("muteFootstepSounds", true)
		task.delay(0.5, function()
			if slots.fireTornado[1]:GetAttribute("active") == true then
				local tornadoVelocity = Instance.new("LinearVelocity")
				local decayBusy = false
				local tornadoSpeed = 125
				local lookDirection = humanoidRootPart.CFrame.LookVector
				local hitboxConnection = nil
				local steeringConnection = nil
				local destroyingConnection = nil
				stats:SetAttribute("canMove", true)
				animations.fireTornado:Play(0.1, nil, 1.3)
				animations.fireTornadoCharge:Stop(0.1)
				abilitiesRemote:FireServer("fireTornado")
				humanoid.AutoRotate = false
				tornadoVelocity.Name = "fireTornadoBoost"
				tornadoVelocity.Attachment0 = humanoidRootPart:FindFirstChildOfClass("Attachment")
				tornadoVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
				tornadoVelocity.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
				tornadoVelocity.VectorVelocity = humanoidRootPart.CFrame.LookVector * tornadoSpeed
				tornadoVelocity.Parent = humanoidRootPart
				hitboxConnection = runService.RenderStepped:Connect(function()
					local partsInHitbox = workspace:GetPartsInPart(fireTornadoHitbox)
					for _, part in pairs(partsInHitbox) do
						if part:IsDescendantOf(character) == false and part.Name == "collision" then
							local exeModel = part.Parent.Parent
							local hitIndex = table.find(hitTargets, exeModel)
							if exeModel ~= nil and collectionService:HasTag(exeModel, "exe") and hitIndex == nil then
								table.insert(hitTargets, exeModel)
								hitRegRemote:FireServer(exeModel)
								task.delay(0.35, function()
									for index, hitTarget in pairs(hitTargets) do
										if hitTarget == exeModel then
											table.remove(hitTargets, index)
										end
									end
								end)
							end
						end
					end
				end)
				steeringConnection = runService.RenderStepped:Connect(function()
					if humanoid.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
						tornadoVelocity.VectorVelocity = humanoid.MoveDirection * tornadoSpeed
						lookDirection = humanoid.MoveDirection
					else
						tornadoVelocity.VectorVelocity = lookDirection * tornadoSpeed
					end
					if decayBusy == false then
						decayBusy = true
						tornadoSpeed = tornadoSpeed * 0.95
						task.wait(0.1)
						decayBusy = false
					end
				end)
				destroyingConnection = tornadoVelocity.Destroying:Connect(function()
					destroyingConnection:Disconnect()
					destroyingConnection = nil
					hitboxConnection:Disconnect()
					hitboxConnection = nil
					steeringConnection:Disconnect()
					steeringConnection = nil
					stats:SetAttribute("canJump", true)
					animations.fireTornado:Stop(0.1)
					fireTornado.cancelFireTornado()
				end)
				debris:AddItem(tornadoVelocity, 3)
				return
			else
				fireTornado.cancelFireTornado()
				return
			end
		end)
	end

	function fireTornado.cancelFireTornado()
		abilitiesRemote:FireServer("cancelFireTornado")
		humanoid.AutoRotate = true
		animations.fireTornado:Stop(0.2)
		animations.fireTornadoCharge:Stop(0.2)
		stats:SetAttribute("muteFootstepSounds", false)
		slots.fireTornado[1]:SetAttribute("active", false)
		if humanoidRootPart:FindFirstChild("fireTornadoBoost") then
			humanoidRootPart.fireTornadoBoost:Destroy()
		end
	end
	_spinningRemovedConnection = collectionService:GetInstanceRemovedSignal("spinning"):Connect(function(removedInstance)
		if removedInstance == character then
			fireTornado.cancelFireTornado()
		end
	end)
end

return fireTornado
