--!strict
--@gameripper665
--[[
    intro.shortcuts.Lua
    This module holds tips used for the intro screen.
]]

local shortcuts = {}
local tips = {
    sonicexe = {
        "Spindash can be used to hit multiple survivors at once several times", 
        "Use decoys while invisible to trick survivors", 
        "Sonic.EXE is the only exe that can hold his attack to time hits better"
    }, 
    
    kolossos = {
        "Kolossos can use his block ability while stunned", 
        "Charge can both be used as mobility and damage", 
        "Use grab on lone survivors to get them downed or even killed"
    }, 
    
    tailsdoll = {
        "Use your trap while stunned to damage any close ranged stunner trying to stun chain you", 
        "Tails doll is the only exe that cannot use ladders. Use your fly ability wisely", 
        "Tails doll does not make any sound while moving, use that to your advantage"
    }, 
    
    tails = {
        "The arm cannon has some slight delay when shooting. Time your shots!", 
        "Tails is able to assist eggman on repairing his turrets", 
        "Gliding gives Tails a slight speed boost"
    }, 
    
    knuckles = {
        "Knuckles can block spindash and charge hits, not only regular attacks", 
        "Punch can be easily baited, do not fall for the exe's tricks!", 
        "Knuckles is the stunner with the lowest cooldowns in the game"
    }, 
    
    eggman = {
        "One turret is enough to slowdown any exe nearby", 
        "The turret slowdown does NOT stack", 
        "Spread your turrets around the map. The more ground covered the better", 
        "Charge your jetpack ahead of time to get away from exes before a chase starts"
    }, 
    
    amy = {
        "Hammer Attack is now a defensive Counter Stance. Time your hits carefully!", 
        "Don't be afraid to throw your hammer! It will magically return to you if it falls off the map.", 
        "Hammer spin can hit multiple targets", 
        "Amy is the most versatile stunner in the game"
    }, 
	
	amylegacy = {
        "Hammer Attack is now a defensive Counter Stance. Time your hits carefully!", 
        "Don't be afraid to throw your hammer! It will magically return to you if it falls off the map.", 
        "Hammer spin can hit multiple targets", 
        "Amy is the most versatile stunner in the game"
    },
	
	amyrosefrontier = {
        "Amy Prime is a unique variant with extreme combat potential.",
        "Your Super Form will grant you flight and an aura of immense power.",
        "Use your defensive stance and Drop Dash to outmaneuver the Exe.",
        "Watch your Fear Meter to avoid being overwhelmed by panic!"
    },
    
    cream = {
        "Cream cannot cancel her overheal, use it on safe spots!", 
        "Use your speed boost while healing to dodge attacks", 
        "While healing your location will be revealed to all of your teammates"
    }, 
    
    sally = {
        "Each shield has a special effect, use them accordingly", 
        "Elemental shields do not give speed when they break meanwhile the regular shield does", 
        "The greater the fall the harder you can bounce off the ground with the water shield"
    }, 
    
    shadow = {
        "The boost knockback will only affect exes that ARE touching the ground", 
        "You can use both of your abilities as mobility or offense", 
        "Boost can push multiple exes at once"
    }, 
    
    rouge = {
        "Rouge can place sensors near turrets/traps to indicate them to the entire team", 
        "Remote traps have some delay when activating them, think ahead of time!", 
        "Flashbangs can be thrown from decent heights, use that to your advantage"
    }, 
    
    metalsonic = {
        "The grapple has a short range, stick close to the exes to land it!", 
        "Metal sonic cannot jump while pushing", 
        "Pushing while using self-destruct will force the exe into being in the blast radius"
    }, 
    
    silver = {
        "The Orb now uses Psychokinesis to grab and hold the Exe in place!",  
        "Speed radius will give Silver a small speed boost, and a greater one to teammates nearby", 
        "Barrier can hinder and/or cancel charge and spindash attacks"
    }, 
    
    blaze = {
        "All of Blaze's abilities can hit multiple exes at once", 
        "Firespin can push the same exe multiple times"
    },

    -- [NUEVO] Agregamos los consejos para Sonic Survivor
	sonic = {
		"Drop Dash lets you damage enemies and gain a burst of speed upon landing.",
		"Peel Out grants extreme speed, but you are vulnerable while charging it.",
		"Sonic is the fastest survivor; use your momentum to outrun the Exes."
	},
	amyspectr = {
		"Amy Spectr uses her ghostly hammer to strike enemies from afar.",
		"Hammer spin can hit multiple targets.",
		"Don't be afraid to throw your hammer! It will magically return to you if it falls off the map.",
		"Amy is the most versatile stunner in the game."
	},
	-- [SESION 17 — PURSUITCORE] Tips de Dante para la pantalla de intro.
	-- Antes a Dante le faltaba la entrada: requestTips("dante") devolvia nil
	-- y el intro fallaba al intentar leer tips inexistentes (el famoso error
	-- rojo del intro). Fieles al moveset de origen: Quick Swing / Wingbeat /
	-- Last Man Surge (LMS).
	dante = {
		"Quick Swing is fast and cheap: use it to interrupt an exe mid-attack.",
		"Wingbeat launches Dante into the air — it can save you from grabs and dives.",
		"Last Man Surge activates when you're the last survivor standing: fight harder."
	}
}

-- [SESION 20 — MUNDO B] merge: tips del resto del mundo B desde el registro
-- central pursuitWorld (entry.tips por personaje). Sin el modulo o sin tips
-- propios: el intro ya sabe saltar personajes sin entrada en tips.
do
	local okw, worldModule = pcall(function()
		-- [SESION 20b] ReplicatedStorage primero: ServerScriptService no se
		-- replica al cliente. El host auto-publica pursuitWorld a RS al arrancar.
		local rs = game:GetService("ReplicatedStorage")
		local w = rs:FindFirstChild("pursuitWorld")
		if w and w:IsA("ModuleScript") then return require(w) end
		local sss = game:GetService("ServerScriptService")
		local gameFolder = sss:FindFirstChild("game")
		if not gameFolder then return nil end
		local misc = gameFolder:FindFirstChild("misc")
		if not misc then return nil end
		local bridgeFolder = misc:FindFirstChild("pursuitBridge")
		if bridgeFolder and bridgeFolder:IsA("Folder") then
			local w2 = bridgeFolder:FindFirstChild("pursuitWorld")
			if w2 and w2:IsA("ModuleScript") then return require(w2) end
		end
		return nil
	end)
	if okw and type(worldModule) == "table" and worldModule.REGISTRY then
		for name, entry in pairs(worldModule.REGISTRY) do
			if tips[name] == nil and type(entry) == "table" and type(entry.tips) == "table" then
				tips[name] = entry.tips
			end
		end
	end
end

function shortcuts.requestTips(v2)
    return tips[v2]
end

return shortcuts