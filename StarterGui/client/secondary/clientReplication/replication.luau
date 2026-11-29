-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

-- [FIX] Variable externa al scope de la función para rastrear la conexión
local currentConnection = nil

return {
	["setReliableClientReplication"] = function(u1, u2, u3, u4, p5) --[[Function name: setReliableClientReplication, line 3]]
		
		-- [FIX] Limpieza preventiva: Si ya existe una conexión escuchando, mátala.
		if currentConnection then
			currentConnection:Disconnect()
			currentConnection = nil
		end

		-- [FIX] Asignamos la nueva conexión a la variable de rastreo
		currentConnection = p5.OnClientEvent:Connect(function(p6, p7, p8) --[[Anonymous function at line 9]]
            --[[
            Upvalues:
                [1] = u3
                [2] = u1
                [3] = u2
                [4] = u4
            --]]
			if p6 == "positionShake" and p7 ~= nil then
				u3.positionShake(p7)
				return
			elseif p6 == "setBloodStains" then
				u3.setBloodStains(p7)
				return
			elseif p6 == "hemorrhage" and p7 ~= nil then
				u3.startHemorrhage(p7)
				return
			elseif p6 == "playSound" and (p7 ~= nil and p8 ~= nil) then
				u3.setSoundState("play", p7, p8)
				return
			elseif p6 == "stopSound" and (p7 ~= nil and p8 ~= nil) then
				u3.setSoundState("stop", p7, p8)
				return
			elseif p6 == "moveObject" and (p7 ~= nil and p8 ~= nil) then
				u3.moveObject(p7, p8)
				return
			--[FIX LASER REPLICA] Receptor seguro
			elseif p6 == "syncTailsBeam" and p7 ~= nil and p7 ~= u1 then
				u3.syncTailsBeam(p7, p8)
				return
			elseif p6 == "escapedTransition" then
				u3.setEscapedTransition()
				return
			elseif p6 == "setHurtFrame" then
				u3.setHurtFrame()
				return
			elseif p6 == "shakeScreen" then
				u3.shakeScreen(5, 1, 5)
				return
			elseif p6 == "exitRingEffect" and p7 ~= nil then
				u3.exitRingEffect(p7)
				return
			elseif p6 == "ringFlicker" and p7 ~= nil then
				u3.flickRing(p7)
				return
			elseif p6 == "gamemodeMessage" and p7 ~= nil then
				u3.setGamemodeMessage(p7)
				return
			elseif p6 == "savedSomeone" and p7 ~= nil then
				u3.setSaveNotification(p7, "savedSomeone")
				return
			elseif p6 == "savedBy" and p7 ~= nil then
				u3.setSaveNotification(p7, "savedBy")
				return
			elseif p6 == "revivedBy" and p7 ~= nil then
				u3.setSaveNotification(p7, "revivedBy")
				return
			elseif p6 == "setSpeedRadiusParticles" and p7 ~= nil then
				u3.setSpeedRadiusParticles(p7)
				return
			elseif p6 == "setBarrier" and p7 ~= nil then
				u3.setBarrier(p7)
				return
			elseif p6 == "shoeEffectsState" and p7 ~= nil then
				u3.setShoeEffectsState(p7, p8)
				return
			elseif p6 == "forcedLandingParticles" and (p7 ~= nil and p7 ~= u1) then
				u3.setForcedLandingParticles(p7)
				return
			elseif p6 == "setHomingAttack" and p7 ~= nil then
				u3.setHomingAttack(p7)
				return
			elseif p6 == "stopHomingAttack" and p7 ~= nil then
				u3.stopHomingAttack(p7)
				return
			elseif p6 == "EMPscreen" and p7 ~= nil then
				u3.setEMPscreen(p7)
				return
			elseif p6 == "EMPeffect" and p7 ~= nil then
				u3.setEMPeffect(p7)
				return
			elseif p6 == "grappleProjectile" and (p7 ~= nil and (p7 ~= u1 and p8 ~= nil)) then
				u3.setGrappleProjectile(p7, p8[1], p8[2], p8[3], false, false)
				return
			elseif p6 == "setChargeSpindashEffect" and p7 ~= nil then
				u3.setChargeSpindashEffect(p7)
				return
			elseif p6 == "setSpindash" and p7 ~= nil then
				u3.setSpindash(p7)
				return
			elseif p6 == "stopSpindash" and p7 ~= nil then
				u3.stopSpindash(p7)
				return
			elseif p6 == "charged" then
				u3.chargedPlayer()
				return
			elseif p6 == "chargeEffect" and (p7 ~= u1 and p8 ~= nil) then
				u3.setChargeEffect(p7, p8)
				return
			elseif p6 == "chargeSmokeEffect" and p7 ~= u1 then
				u3.setSmokeCharge(p7)
				return
			elseif p6 == "jetpackParticles" and p7 ~= nil then
				u3.setJetpackParticles(p7)
				return
			elseif p6 == "chargeJetpack" and p7 ~= nil then
				u3.chargeJetpackParticles(p7)
				return
			elseif p6 == "stopJetpackParticles" and p7 ~= nil then
				u3.stopJetpackParticles(p7)
				return
			elseif p6 == "tweenProjectilePosition" and p8 ~= nil then
				u3.tweenProjectilePosition(p8[1], p8[2], p8[3], p8[4], p8[5])
				return
			elseif p6 == "hammerProjectileImpact" and p8 ~= nil then
				u3.setHammerProjectileImpact(p8)
				return
			elseif p6 == "startUpOrbParticles" and (p7 ~= nil and p7 ~= u1) then
				u3.setOrbStartUpParticles(p7)
				return
			elseif p6 == "setOrbProjectileEffects" then
				u3.setOrbProjectileEffects()
				return
			elseif p6 == "orbProjectileImpact" then
				u3.setOrbProjectileImpact(p8)
				return
			elseif p6 == "bloodyHitParticles" and p7 ~= nil then
				u3.bloodyHitParticles(p7)
				return
			elseif p6 == "regularHitParticles" and p7 ~= nil then
				u3.regularHitParticles(p7)
				return
			elseif p6 == "electricHitParticles" and p7 ~= nil then
				u3.electricHitParticles(p7)
				return
			elseif p6 == "hitAnimation" and p7 == u1 then
				u3.playHitAnimation()
				return
				elseif p6 == "evadeAnimation" and p7 ~= nil then
				u3.playEvadeAnimation(p7)
				return
			elseif p6 == "hardBlock" and p7 == u1 then
				u3.playHardBlockAnimation()
				return
			elseif p6 == "setFireTornadoParticles" and p7 ~= nil then
				u3.setFireTornadoParticles(p7)
				return
			elseif p6 == "setHeatWaveParticles" and p7 ~= nil then
				u3.setHeatWaveParticles(p7)
				return
			elseif p6 == "setHeatWavePunchParticles" and p7 ~= nil then
				u3.setHeatWavePunchParticles(p7)
				return
			elseif p6 == "setHeatWaveTarget" and (p7 ~= nil and p8 ~= nil) then
				u3.setHeatWaveTarget(p7, p8)
				return
			elseif p6 == "metalSonicFire" and p7 ~= nil then
				u3.setMetalSonicFireState(p7, true)
				return
			elseif p6 == "stopMetalSonicFire" and p7 ~= nil then
				u3.setMetalSonicFireState(p7, false)
				return
			elseif p6 == "healing" and p7 ~= nil then
				u3.healingParticles(p7)
				return
			elseif p6 == "stoppedHealing" and p7 ~= nil then
				u3.stopHealingParticles(p7)
				return
			elseif p6 == "healed" and (p7 ~= nil and u2:FindFirstChild(p7.Name)) then
				u3.healedParticles(p7)
			elseif p6 == "activateAmyBoostGhost" and p7 ~= nil then
				u3.activateAmyBoostGhost(p7)
				return
			elseif p6 == "deactivateAmyBoostGhost" and p7 ~= nil then
				u3.deactivateAmyBoostGhost(p7)
				return
				-- [NUEVO HOOK PARA SILVER]
			elseif p6 == "silverThrow" and p7 ~= nil then
				u3.setSilverThrowVelocity(p7) 
				return
				elseif p6 == "setPeelOutEffects" and p7 ~= nil then
				u3.setPeelOutEffects(p7, p8)
				return
			elseif p6 == "shield" or (p6 == "waterShield" or p6 == "fireShield") then
				if p7 ~= nil and (p8 ~= nil and u2:FindFirstChild(p7.Name)) then
					u3.createShield(p7, p6, p8)
					return
				end
				
			else
				if p6 == "doShieldActionEffect" and (p7 ~= nil and p8 ~= nil) then
					u3.doShieldActionEffect(p7, p8)
					return
				end
				if p6 == "cancel shield" and (p7 ~= nil and (p8 ~= nil and u2:FindFirstChild(p7.Name))) then
			-- [SOLUCIÓN DE INVERSIÓN] Se cambió p8[1], p8[2] por p8[2], p8[1] para respetar el orden (objetivo, sally_creador, nombre_escudo)
				u3.removeShield(p7, p8[2], p8[1])
				return
					end
				if p6 == "cannonParticles" and p7 ~= nil then
					u3.setCannonStartupParticles(p7)
					return
				end
				if p6 == "chargedCannonParticles" and p7 ~= nil then
					u3.setCannonChargedParticles(p7)
					return
				end
				if p6 == "stopCannonParticles" and p7 ~= nil then
					u3.stopCannonParticles(p7)
					return
				end
				if p6 == "armCannonAboutToShoot" and (p7 ~= nil and p7 ~= u1) then
					u3.setArmCannonAboutToShootParticles(p7)
					return
				end
				if p6 == "cannonLaser" and (p7 ~= u1 and p8 ~= nil) then
					u3.setCannonLaser(p7, p8[1], p8[2], p8[3], false, false, p8[4])
					return
				end
				if p6 == "chargingZapperParticles" and p7 ~= nil then
					u3.setZapperChargingParticles(p7)
					return
				end
				if p6 == "chargedZapperParticles" and p7 ~= nil then
					u3.setZapperChargedParticles(p7)
					return
				end
				if p6 == "stopZapperParticles" and p7 ~= nil then
					u3.stopZapperParticles(p7)
					return
				end
				if p6 == "zapperLaser" and (p7 ~= u1 and p8 ~= nil) then
					u3.setZapperLaser(p7, p8[1], p8[2], p8[3], false, false, p8[4])
					return
				end
				if p6 == "replicateSelfDestructEffects" and p7 ~= nil then
					u3.setSelfDestructEffects(p7)
					return
				end
				if p6 == "blinded" then
					u3.blindPlayer()
					return
				end
				if p6 == "dazed" then
					u3.dazePlayer()
					return
				end
				if p6 == "zapperStun" and p7 ~= nil then
					u3.electrocutePlayer(p7, true)
					return
				end
				if p6 == "tweenFlashbangPosition" and (p8 ~= nil and p8[1] ~= nil) then
					u3.tweenFlashbangPosition(p8[1], p8[2], p8[3])
					return
				end
				if p6 == "shootTurret" and p7 ~= nil then
					u3.shootTurret(p7)
					return
				end
				if p6 == "repairTurret" and p7 ~= nil then
					u3.repairTurret(p7)
					return
				end
				if p6 == "damageTurret" and p7 ~= nil then
					u3.damageTurret(p7)
					return
				end
				if p6 == "explodeTurret" and p7 ~= nil then
					u3.explodeTurret(p7)
					return
				end
				if p6 == "knockback" and (p7 == u1 and p8 ~= nil) then
					u3.createKnockback(p8[1], p8[2], p8[3])
					return
				end
				if p6 == "setHallucinations" then
			u4.createStatic("hallucinationsStatic", Color3.fromRGB(255, 0, 0), 0.85)
			return
		end
		if p6 == "removeHallucinations" then
			u4.removeStatic("hallucinationsStatic")
		end
		
		-- [AQUÍ EMPIEZA LO NUEVO] Recibir el Truco de Dios
		if p6 == "godsTrickeryEffect" then
			local CollectionService = game:GetService("CollectionService")
			-- Verificamos que el jugador de esta pantalla NO sea el EXE
			if u1 and not CollectionService:HasTag(u1, "exe") then
				-- Ejecutamos la función de pantalla negra y temblor (la del Paso 3)
				u4.playGodsTrickery()
			end
		end
		-- [AQUÍ TERMINA LO NUEVO]

	end
end)
end
}