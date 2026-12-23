local module = {}

local dataStorage = {}
function module.setDataStorage()
	dataStorage = {
		speedsBoosts = {
			defaultWalkSpeed = {
				10, 
				nil
            },
            
			defaultRunningSpeed = {
				30, 
				nil
            }, 
			
			sallyTrueRunningSpeed = {
				40.5, -- Velocidad (10% menos que Exe)
				"sallytrue" -- EL TAG EXACTO DEL PERSONAJE
			},
			
			sonicExeRunningSpeed = {
				45, 
				"sonicexe"
            }, 
            
			kolossosRunningSpeed = {
				41, 
				"kolossos"
            }, 
            
			tailsdollRunningSpeed = {
				43, 
				"tailsdoll"
            }, 
            
			exeMinionRunningSpeed = {
				39, 
				"exe"
            }, 
            
			shotRunningSpeed = {
				34, 
				"shot"
            }, 
            
			ringBoostedRunningSpeed = {
				37, 
				"hallucinating"
            }, 
            
			creamBoostedRunningSpeed = {
				52, 
				"speedBoostEnabled"
            }, 
            
			boostedRunningSpeed = {
				38, 
				"boostedSpeedEnabled"
            }, 
			
			-- [NUEVO] SPELL THIEF VELOCIDADES
			thiefSpeedPhase1 = {
				52,
				"thiefSpeedPhase1"
			},
			thiefSpeedPhase2 = {
				38,
				"thiefSpeedPhase2"
			},
			
			eggmanJetpackRunningSpeed = {
				104, 
				"eggmanJetpackBoost"
            },
            
			glideRunningSpeed = {
				32, 
				"gliding"
            }, 
            
			speedRadiusBoostRunningSpeed = {
				38, 
				"speedRadiusBoost"
            }, 
            
			speedRadiusRunningSpeed = {
				35, 
				"speedRadius"
            }, 
            
			chargedHeatWaveRunningSpeed = {
				36, 
				"heatWaveCharged"
            }, 
            
			shieldBoostedRunningSpeed = {
				40, 
				"shieldBoost"
            }, 
            
			revivedRunningSpeed = {
				53, 
				"revivedBoost"
            }, 
            
			invisibleRunningSpeed = {
				79, 
				"invisible"
            }, 
            
			bleedoutRunningSpeed = {
				20, 
				"slashBleedout"
            }, 
            
			blockingRunningSpeed = {
				22, 
				"blocking"
            }, 
            
			chargingCannonRunningSpeed = {
				23, 
				"chargingCannon"
            }, 
            
			teammateBoost = {
				38, 
				"teammateBoost"
            }, 
            
			underwaterRunningSpeed = {
				22, 
				nil
			}
		}, 
	}
end

function module.requestAsset(asset, v14, v15, v16)
	if not dataStorage or not asset then
		return nil
	end

	local current = dataStorage[asset]
	if not current then
		return nil
	end

	if v14 then
		current = current[v14]
		if not current then
			return nil
		end
	else
		return current
	end

	if v15 then
		current = current[v15]
		if not current then
			return nil
		end
	else
		return current
	end

	if v16 then
		current = current[v16]
		return current
	else
		return current
	end
end

task.spawn(function()
	module.setDataStorage()
end)

return module