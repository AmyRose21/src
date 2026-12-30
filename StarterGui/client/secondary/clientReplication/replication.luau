--[[
    RELIABLE CLIENT REPLICATION  (client side)

    Subscribes to the "replication" RemoteEvent and routes every reliable server
    message to the clientReplication shortcuts module (or, for the static effects,
    to the screen effects module). secondary/clientReplication/init.luau calls
    setReliableClientReplication once per client set-up; a second call disconnects
    the previous subscription first.

    setReliableClientReplication(...) arguments (from secondary/clientReplication/init.luau):
      character          Model        the local player's character (messages whose target is the local player only)
      displayPlayers     Folder       ReplicatedStorage.displayPlayers (player display folders, keyed by name)
      shortcuts          module       clientReplication/shortcuts (almost every message is forwarded to it)
      screenEffects      module       clientReplication/screenEffects (createStatic / removeStatic / playGodsTrickery)
      replicationRemote  RemoteEvent  remotes.replication; OnClientEvent(messageName, arg1, arg2)

    Comments were translated from Spanish.
]]

-- [FIX] connection kept at module level so a new set-up can disconnect the previous one
local currentConnection = nil

return {
	["setReliableClientReplication"] = function(character, displayPlayers, shortcuts, screenEffects, replicationRemote)
		-- [FIX] Preventive cleanup: if a connection is already listening, kill it.
		if currentConnection then
			currentConnection:Disconnect()
			currentConnection = nil
		end

		-- [FIX] Store the new connection in the tracking variable
		currentConnection = replicationRemote.OnClientEvent:Connect(function(messageName, arg1, arg2)
			if messageName == "positionShake" and arg1 ~= nil then
				shortcuts.positionShake(arg1)
				return
			elseif messageName == "setBloodStains" then
				shortcuts.setBloodStains(arg1)
				return
			elseif messageName == "hemorrhage" and arg1 ~= nil then
				shortcuts.startHemorrhage(arg1)
				return
			elseif messageName == "playSound" and (arg1 ~= nil and arg2 ~= nil) then
				shortcuts.setSoundState("play", arg1, arg2)
				return
			elseif messageName == "stopSound" and (arg1 ~= nil and arg2 ~= nil) then
				shortcuts.setSoundState("stop", arg1, arg2)
				return
			elseif messageName == "moveObject" and (arg1 ~= nil and arg2 ~= nil) then
				shortcuts.moveObject(arg1, arg2)
				return
			-- [LASER REPLICA FIX] Safe receiver
			elseif messageName == "syncTailsBeam" and arg1 ~= nil and arg1 ~= character then
				shortcuts.syncTailsBeam(arg1, arg2)
				return
			elseif messageName == "escapedTransition" then
				shortcuts.setEscapedTransition()
				return
			elseif messageName == "setHurtFrame" then
				shortcuts.setHurtFrame()
				return
			elseif messageName == "shakeScreen" then
				shortcuts.shakeScreen(5, 1, 5)
				return
			elseif messageName == "exitRingEffect" and arg1 ~= nil then
				shortcuts.exitRingEffect(arg1)
				return
			elseif messageName == "ringFlicker" and arg1 ~= nil then
				shortcuts.flickRing(arg1)
				return
			elseif messageName == "gamemodeMessage" and arg1 ~= nil then
				shortcuts.setGamemodeMessage(arg1)
				return
			elseif messageName == "savedSomeone" and arg1 ~= nil then
				shortcuts.setSaveNotification(arg1, "savedSomeone")
				return
			elseif messageName == "savedBy" and arg1 ~= nil then
				shortcuts.setSaveNotification(arg1, "savedBy")
				return
			elseif messageName == "revivedBy" and arg1 ~= nil then
				shortcuts.setSaveNotification(arg1, "revivedBy")
				return
			elseif messageName == "setSpeedRadiusParticles" and arg1 ~= nil then
				shortcuts.setSpeedRadiusParticles(arg1)
				return
			elseif messageName == "setBarrier" and arg1 ~= nil then
				shortcuts.setBarrier(arg1)
				return
			elseif messageName == "shoeEffectsState" and arg1 ~= nil then
				shortcuts.setShoeEffectsState(arg1, arg2)
				return
			elseif messageName == "forcedLandingParticles" and (arg1 ~= nil and arg1 ~= character) then
				shortcuts.setForcedLandingParticles(arg1)
				return
			elseif messageName == "setHomingAttack" and arg1 ~= nil then
				shortcuts.setHomingAttack(arg1)
				return
			elseif messageName == "stopHomingAttack" and arg1 ~= nil then
				shortcuts.stopHomingAttack(arg1)
				return
			elseif messageName == "EMPscreen" and arg1 ~= nil then
				shortcuts.setEMPscreen(arg1)
				return
			elseif messageName == "EMPeffect" and arg1 ~= nil then
				shortcuts.setEMPeffect(arg1)
				return
			elseif messageName == "grappleProjectile" and (arg1 ~= nil and (arg1 ~= character and arg2 ~= nil)) then
				shortcuts.setGrappleProjectile(arg1, arg2[1], arg2[2], arg2[3], false, false)
				return
			elseif messageName == "setChargeSpindashEffect" and arg1 ~= nil then
				shortcuts.setChargeSpindashEffect(arg1)
				return
			elseif messageName == "setSpindash" and arg1 ~= nil then
				shortcuts.setSpindash(arg1)
				return
			elseif messageName == "stopSpindash" and arg1 ~= nil then
				shortcuts.stopSpindash(arg1)
				return
			elseif messageName == "charged" then
				shortcuts.chargedPlayer()
				return
			elseif messageName == "chargeEffect" and (arg1 ~= character and arg2 ~= nil) then
				shortcuts.setChargeEffect(arg1, arg2)
				return
			elseif messageName == "chargeSmokeEffect" and arg1 ~= character then
				shortcuts.setSmokeCharge(arg1)
				return
			elseif messageName == "jetpackParticles" and arg1 ~= nil then
				shortcuts.setJetpackParticles(arg1)
				return
			elseif messageName == "chargeJetpack" and arg1 ~= nil then
				shortcuts.chargeJetpackParticles(arg1)
				return
			elseif messageName == "stopJetpackParticles" and arg1 ~= nil then
				shortcuts.stopJetpackParticles(arg1)
				return
			elseif messageName == "tweenProjectilePosition" and arg2 ~= nil then
				shortcuts.tweenProjectilePosition(arg2[1], arg2[2], arg2[3], arg2[4], arg2[5])
				return
			elseif messageName == "hammerProjectileImpact" and arg2 ~= nil then
				shortcuts.setHammerProjectileImpact(arg2)
				return
			elseif messageName == "startUpOrbParticles" and (arg1 ~= nil and arg1 ~= character) then
				shortcuts.setOrbStartUpParticles(arg1)
				return
			elseif messageName == "setOrbProjectileEffects" then
				shortcuts.setOrbProjectileEffects()
				return
			elseif messageName == "orbProjectileImpact" then
				shortcuts.setOrbProjectileImpact(arg2)
				return
			elseif messageName == "bloodyHitParticles" and arg1 ~= nil then
				shortcuts.bloodyHitParticles(arg1)
				return
			elseif messageName == "regularHitParticles" and arg1 ~= nil then
				shortcuts.regularHitParticles(arg1)
				return
			elseif messageName == "electricHitParticles" and arg1 ~= nil then
				shortcuts.electricHitParticles(arg1)
				return
			elseif messageName == "hitAnimation" and arg1 == character then
				shortcuts.playHitAnimation()
				return
			elseif messageName == "evadeAnimation" and arg1 ~= nil then
				shortcuts.playEvadeAnimation(arg1)
				return
			elseif messageName == "hardBlock" and arg1 == character then
				shortcuts.playHardBlockAnimation()
				return
			elseif messageName == "setFireTornadoParticles" and arg1 ~= nil then
				shortcuts.setFireTornadoParticles(arg1)
				return
			elseif messageName == "setHeatWaveParticles" and arg1 ~= nil then
				shortcuts.setHeatWaveParticles(arg1)
				return
			elseif messageName == "setHeatWavePunchParticles" and arg1 ~= nil then
				shortcuts.setHeatWavePunchParticles(arg1)
				return
			elseif messageName == "setHeatWaveTarget" and (arg1 ~= nil and arg2 ~= nil) then
				shortcuts.setHeatWaveTarget(arg1, arg2)
				return
			elseif messageName == "metalSonicFire" and arg1 ~= nil then
				shortcuts.setMetalSonicFireState(arg1, true)
				return
			elseif messageName == "stopMetalSonicFire" and arg1 ~= nil then
				shortcuts.setMetalSonicFireState(arg1, false)
				return
			elseif messageName == "healing" and arg1 ~= nil then
				shortcuts.healingParticles(arg1)
				return
			elseif messageName == "stoppedHealing" and arg1 ~= nil then
				shortcuts.stopHealingParticles(arg1)
				return
			elseif messageName == "healed" and (arg1 ~= nil and displayPlayers:FindFirstChild(arg1.Name)) then
				shortcuts.healedParticles(arg1)
			elseif messageName == "activateAmyBoostGhost" and arg1 ~= nil then
				shortcuts.activateAmyBoostGhost(arg1)
				return
			elseif messageName == "deactivateAmyBoostGhost" and arg1 ~= nil then
				shortcuts.deactivateAmyBoostGhost(arg1)
				return
			-- [NEW HOOK FOR SILVER]
			elseif messageName == "silverThrow" and arg1 ~= nil then
				shortcuts.setSilverThrowVelocity(arg1)
				return
			elseif messageName == "setPeelOutEffects" and arg1 ~= nil then
				shortcuts.setPeelOutEffects(arg1, arg2)
				return
			elseif messageName == "shield" or (messageName == "waterShield" or messageName == "fireShield") then
				if arg1 ~= nil and (arg2 ~= nil and displayPlayers:FindFirstChild(arg1.Name)) then
					shortcuts.createShield(arg1, messageName, arg2)
					return
				end
			else
				if messageName == "doShieldActionEffect" and (arg1 ~= nil and arg2 ~= nil) then
					shortcuts.doShieldActionEffect(arg1, arg2)
					return
				end
				if messageName == "cancel shield" and (arg1 ~= nil and (arg2 ~= nil and displayPlayers:FindFirstChild(arg1.Name))) then
					-- [INVERSION FIX] arg2[1], arg2[2] were swapped for arg2[2], arg2[1] to respect the order
					-- (target, sally_creator, shield_name)
					shortcuts.removeShield(arg1, arg2[2], arg2[1])
					return
				end
				if messageName == "cannonParticles" and arg1 ~= nil then
					shortcuts.setCannonStartupParticles(arg1)
					return
				end
				if messageName == "chargedCannonParticles" and arg1 ~= nil then
					shortcuts.setCannonChargedParticles(arg1)
					return
				end
				if messageName == "stopCannonParticles" and arg1 ~= nil then
					shortcuts.stopCannonParticles(arg1)
					return
				end
				if messageName == "armCannonAboutToShoot" and (arg1 ~= nil and arg1 ~= character) then
					shortcuts.setArmCannonAboutToShootParticles(arg1)
					return
				end
				if messageName == "cannonLaser" and (arg1 ~= character and arg2 ~= nil) then
					shortcuts.setCannonLaser(arg1, arg2[1], arg2[2], arg2[3], false, false, arg2[4])
					return
				end
				if messageName == "chargingZapperParticles" and arg1 ~= nil then
					shortcuts.setZapperChargingParticles(arg1)
					return
				end
				if messageName == "chargedZapperParticles" and arg1 ~= nil then
					shortcuts.setZapperChargedParticles(arg1)
					return
				end
				if messageName == "stopZapperParticles" and arg1 ~= nil then
					shortcuts.stopZapperParticles(arg1)
					return
				end
				if messageName == "zapperLaser" and (arg1 ~= character and arg2 ~= nil) then
					shortcuts.setZapperLaser(arg1, arg2[1], arg2[2], arg2[3], false, false, arg2[4])
					return
				end
				if messageName == "replicateSelfDestructEffects" and arg1 ~= nil then
					shortcuts.setSelfDestructEffects(arg1)
					return
				end
				if messageName == "blinded" then
					shortcuts.blindPlayer()
					return
				end
				if messageName == "dazed" then
					shortcuts.dazePlayer()
					return
				end
				if messageName == "zapperStun" and arg1 ~= nil then
					shortcuts.electrocutePlayer(arg1, true)
					return
				end
				if messageName == "tweenFlashbangPosition" and (arg2 ~= nil and arg2[1] ~= nil) then
					shortcuts.tweenFlashbangPosition(arg2[1], arg2[2], arg2[3])
					return
				end
				if messageName == "shootTurret" and arg1 ~= nil then
					shortcuts.shootTurret(arg1)
					return
				end
				if messageName == "repairTurret" and arg1 ~= nil then
					shortcuts.repairTurret(arg1)
					return
				end
				if messageName == "damageTurret" and arg1 ~= nil then
					shortcuts.damageTurret(arg1)
					return
				end
				if messageName == "explodeTurret" and arg1 ~= nil then
					shortcuts.explodeTurret(arg1)
					return
				end
				if messageName == "knockback" and (arg1 == character and arg2 ~= nil) then
					shortcuts.createKnockback(arg2[1], arg2[2], arg2[3])
					return
				end
				if messageName == "setHallucinations" then
					screenEffects.createStatic("hallucinationsStatic", Color3.fromRGB(255, 0, 0), 0.85)
					return
				end
				if messageName == "removeHallucinations" then
					screenEffects.removeStatic("hallucinationsStatic")
				end

				-- [NEW CODE STARTS HERE] Receive the Trick of God
				if messageName == "godsTrickeryEffect" then
					local CollectionService = game:GetService("CollectionService")
					-- Make sure the player of this screen is NOT the EXE
					if character and not CollectionService:HasTag(character, "exe") then
						-- Run the black screen + shake function (the one from Step 3)
						screenEffects.playGodsTrickery()
					end
				end
				-- [NEW CODE ENDS HERE]
			end
		end)
	end
}
