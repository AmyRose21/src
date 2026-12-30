--[[
    ANIMATOR · ANIMATION TABLES  (client side)

    Builds every animation track of the current character, grouped in six tables. The
    animator module (animator/init.luau) calls setAnimationTables(dataStorage, animations,
    animator) once the character is morphed and reads the tables back by name with
    requestAnimationTable("mainAnimations" | "superAnimations" | "carryAnimations" |
    "otherAnimations" | "downedAnimations" | "secondaryAnimations").

    setAnimationTables(...) arguments (from the real call site in animator/init.luau):
      dataStorage          module    client dataStorage (createAnimation(animationId, animationLoader))
      subAnimationsAssets  table     dataStorage.requestAsset("animations", currentCharacter): id lists per animation state
      animator             Animator  character.Humanoid.Animator (loads every track)

    Spanish comments of the original file were translated to English.
]]
local module = {}

-- Super form animation ids
local SUPER_IDS = {
	idle = 101083175667456, -- your idle id
	walk = 120291453234822, -- your Super Walk id
	run = 121148605182270, -- your Super Run id
	sprint = 121148605182270, -- the run id is reused for sprint
	jump = 103857736454957, -- if you have one, change it here
	fall = 86677471767554, -- if you have one, change it here
	land = 123297577549073
}

local CARRY_IDS = {
	idle = 119185969919602,
	walk = 111512499388314,
	run = 77939623676467,
	peelOut = 104020614200355 -- [ADDED]: special Peel Out animation while carrying Amy
}

function module.setAnimationTables(dataStorage, subAnimationsAssets, animator)
	-- animation table
	local animationStorage = {
		-- main character animations
		mainAnimations = {
			-- movement animations
			idle = dataStorage.createAnimation(subAnimationsAssets.idle[1], animator),
			walk = dataStorage.createAnimation(subAnimationsAssets.walk[1], animator),
			run = dataStorage.createAnimation(subAnimationsAssets.run[1], animator),
			sprint = dataStorage.createAnimation(subAnimationsAssets.run[2], animator),
			jump = dataStorage.createAnimation(subAnimationsAssets.jump[1], animator),
			fall = dataStorage.createAnimation(subAnimationsAssets.fall[1], animator),

			-- [S46 DANTE] Convention 0 = "no landing animation of its own" (the same one
			-- SUPER_IDS already uses above): the dante entry has land = 0; without this
			-- guard the landing track would be left dead (id 0) and everything that touches
			-- it (stopAllLandingAnimations, whenLanded) would blow up. 0 -> the game's generic one.
			land = dataStorage.createAnimation((subAnimationsAssets.land[1] ~= 0 and subAnimationsAssets.land[1]) or 123297577549073, animator),

			climb = dataStorage.createAnimation(98541916500022, animator),
			softLand = dataStorage.createAnimation(109367492159754, animator),
			movingLand = dataStorage.createAnimation(83557258328313, animator),

			injuredIdle = dataStorage.createAnimation(subAnimationsAssets.idle[2], animator),
			injuredWalk = dataStorage.createAnimation(subAnimationsAssets.walk[2], animator),
			injuredRun = dataStorage.createAnimation(subAnimationsAssets.run[3], animator),

			-- exe animations
			exeIdle = dataStorage.createAnimation(subAnimationsAssets.idle[3], animator),
			exeWalk = dataStorage.createAnimation(subAnimationsAssets.walk[3], animator),
			exeRun = dataStorage.createAnimation(subAnimationsAssets.run[4], animator),

			-- invisible animations
			invisibleIdle = dataStorage.createAnimation(101083175667456, animator),
			invisibleWalk = dataStorage.createAnimation(107892465816770, animator),
			invisibleRun = dataStorage.createAnimation(134938414345603, animator)
		},

		-- FIX: all the missing animations are added
		superAnimations = {
			idle = dataStorage.createAnimation(SUPER_IDS.idle, animator),
			walk = dataStorage.createAnimation(SUPER_IDS.walk, animator),
			run = dataStorage.createAnimation(SUPER_IDS.run, animator),
			sprint = dataStorage.createAnimation(SUPER_IDS.sprint, animator),
			jump = dataStorage.createAnimation(SUPER_IDS.jump ~= 0 and SUPER_IDS.jump or subAnimationsAssets.jump[1], animator),
			fall = dataStorage.createAnimation(SUPER_IDS.fall ~= 0 and SUPER_IDS.fall or subAnimationsAssets.fall[1], animator),
			land = dataStorage.createAnimation(SUPER_IDS.land ~= 0 and SUPER_IDS.land or subAnimationsAssets.land[1], animator),
			climb = dataStorage.createAnimation(86118671086326, animator),
			softLand = dataStorage.createAnimation(109367492159754, animator),
			movingLand = dataStorage.createAnimation(83557258328313, animator),

			-- The Super animations are reused for the states that were missing
			injuredIdle = dataStorage.createAnimation(SUPER_IDS.idle, animator),
			injuredWalk = dataStorage.createAnimation(SUPER_IDS.walk, animator),
			injuredRun = dataStorage.createAnimation(SUPER_IDS.run, animator),
			exeIdle = dataStorage.createAnimation(SUPER_IDS.idle, animator),
			exeWalk = dataStorage.createAnimation(SUPER_IDS.walk, animator),
			exeRun = dataStorage.createAnimation(SUPER_IDS.run, animator),
			invisibleIdle = dataStorage.createAnimation(SUPER_IDS.idle, animator),
			invisibleWalk = dataStorage.createAnimation(SUPER_IDS.walk, animator),
			invisibleRun = dataStorage.createAnimation(SUPER_IDS.run, animator)
		},

		carryAnimations = {
			idle = dataStorage.createAnimation(CARRY_IDS.idle, animator),
			walk = dataStorage.createAnimation(CARRY_IDS.walk, animator),
			run = dataStorage.createAnimation(CARRY_IDS.run, animator),
			sprint = dataStorage.createAnimation(CARRY_IDS.run, animator),
			peelOutRun = dataStorage.createAnimation(CARRY_IDS.peelOut, animator), -- [ADDED]
			jump = dataStorage.createAnimation(subAnimationsAssets.jump[1], animator),
			fall = dataStorage.createAnimation(subAnimationsAssets.fall[1], animator),

			-- [S46 DANTE] Same land = 0 guard as mainAnimations
			land = dataStorage.createAnimation((subAnimationsAssets.land[1] ~= 0 and subAnimationsAssets.land[1]) or 123297577549073, animator),
			climb = dataStorage.createAnimation(98541916500022, animator),
			softLand = dataStorage.createAnimation(109367492159754, animator),
			movingLand = dataStorage.createAnimation(83557258328313, animator),

			injuredIdle = dataStorage.createAnimation(CARRY_IDS.idle, animator),
			injuredWalk = dataStorage.createAnimation(CARRY_IDS.walk, animator),
			injuredRun = dataStorage.createAnimation(CARRY_IDS.run, animator),
			exeIdle = dataStorage.createAnimation(CARRY_IDS.idle, animator),
			exeWalk = dataStorage.createAnimation(CARRY_IDS.walk, animator),
			exeRun = dataStorage.createAnimation(CARRY_IDS.run, animator),
			invisibleIdle = dataStorage.createAnimation(101083175667456, animator),
			invisibleWalk = dataStorage.createAnimation(107892465816770, animator),
			invisibleRun = dataStorage.createAnimation(134938414345603, animator)
		},

		-- other character animations
		otherAnimations = {
			-- damaged animations
			grabbed = dataStorage.createAnimation(subAnimationsAssets.grabbed[1], animator),
			hit = dataStorage.createAnimation(136994526218348, animator),
			bleedout = dataStorage.createAnimation(123823807463703, animator),
			hardBlock = dataStorage.createAnimation(70726412475355, animator),
			wakeUp = dataStorage.createAnimation(85994437116473, animator),
			hallucinating = dataStorage.createAnimation(subAnimationsAssets.hallucinating[1], animator),

			-- [NEW] Evade animations (replace with your ids)
			evade1 = dataStorage.createAnimation(98140957117826, animator),
			evade2 = dataStorage.createAnimation(138544403729240, animator),

			-- metal animations
			pushed = dataStorage.createAnimation(82644206195896, animator),
			metalPushed = dataStorage.createAnimation(104708347226899, animator)
		},

		-- downed character animations
		downedAnimations = {
			downedIdle = dataStorage.createAnimation(subAnimationsAssets.downed[1], animator),
			downedMove = dataStorage.createAnimation(subAnimationsAssets.downed[2], animator)
		},

		-- secondary character animations
		secondaryAnimations = {
			stunned = dataStorage.createAnimation(subAnimationsAssets.stunned[1], animator),
			dead = dataStorage.createAnimation(subAnimationsAssets.dead[1], animator),
			springBoost = dataStorage.createAnimation(115367401064228, animator)
		}
	}

	function module.requestAnimationTable(animationTableName)
		return animationStorage[animationTableName]
	end
end

return module
