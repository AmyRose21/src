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

	-- [SESION 17 — PURSUITCORE] Tips de Dante (arregla intro:180: requestTips
	-- devolvia nil y #tips explotaba). Fiels a su kit de CharacterDescriptions:
	-- Quick Swing (stun 1s, cd 22), Wingbeat (salto en dir. de camara, acierto
	-- al asesino => -10s de cd, stun 1.5) y LMS "Double all stun times".
	dante = {
		"Quick Swing stuns the killer for 1 second — your best tool to break a chase.",
		"Wingbeat leaps in your camera direction: hitting the killer with it refunds 10 seconds of its cooldown.",
		"As Last Man Standing, Dante doubles ALL stun times: coordinate stuns with your team to lock the killer down."
	}
}

function shortcuts.requestTips(v2)
    if tips[v2] then
        return tips[v2]
    end
    -- [SESION 17] Personajes sin tips dedicados (vanilla, fiona, maria, whisper,
    -- tangle, sallyspect, lilac y cualquier futuro) devolvian nil y el intro
    -- explotaba en la linea 180 (#tips sobre nil) — mismo error rojo que tenia
    -- dante. Tips genericos de estrategia en vez de nil.
    return {
        "Stick with your team: lone survivors are the killer's favorite prey.",
        "Stun the killer and RUN: never greed for an extra hit.",
        "Use the environment (ladders, water, tight corners) to break the chase."
    }
end

return shortcuts