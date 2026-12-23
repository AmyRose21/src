-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: METAL SONIC
    
    v0  : Character (Model)
    v1  : Hitbox (Posible)
    v3  : HumanoidRootPart
    v4  : GUI/HUD
    v5  : AbilityRemote (FireServer)
    v6  : RunService
    v7  : SoundEffects
    v8  : Debris
    v9  : CollectionService
    v11 : UserInputService
    v12 : Player
    v13 : Stats (Atributos)
    v14 : ShortcutsModule
    v17 : DataStorage (Animaciones)
    v18 : CooldownsModule
    v21 : DisplayPlayers
]]

return {
    setMetalSonicVariables = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, _) --[[ Line: 3 ]] --[[ Name: setMetalSonicVariables ]]
        local l_abilitiesScreen_0 = v15.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile
        local v29 = {
            grapple = {
                l_regular_0:WaitForChild("grapple"), 
                l_mobile_0:WaitForChild("grapple")
            }, 
            push = {
                l_regular_0:WaitForChild("push"), 
                l_mobile_0:WaitForChild("push")
            }, 
            selfDestruct = {
                l_regular_0:WaitForChild("selfDestruct"), 
                l_mobile_0:WaitForChild("selfDestruct")
            }
        }
        local v30 = {
            push = v17.createAnimation(v17.requestAsset("abilityAnimations", "metalsonicPush")), 
            grapple = v17.createAnimation(v17.requestAsset("abilityAnimations", "tailsCannonShoot")), 
            grappleStruggle = v17.createAnimation(129905384227419), 
            grappleIdle = v17.createAnimation(v17.requestAsset("abilityAnimations", "metalSonicGrappleIdle"))
        }
        local v31 = {
            {
                "grapple", 
                "metalsonicGrappleCooldown"
            }, 
            {
                "push", 
                "metalsonicPushCooldown"
            }, 
            {
                "selfDestruct", 
                "metalsonicSelfDestructCooldown"
            }
        }
        local v32 = v21:WaitForChild(v12.Name)
        local _ = v32:WaitForChild("health")
        local l_blood_0 = v32:WaitForChild("blood")
        local l_cooldowns_0 = v32:WaitForChild("cooldowns")
        local v36 = require(script.grapple)
        local v37 = require(script.push)
        local v38 = require(script.selfDestruct)
        v36.setGrapple(l_cooldowns_0, v0, v12, v14, v13, v3, v4, v5, v6, v9, v10, v8, v11, v18, v17, v19, v16, v20, v30, v29, v22, v23, v24, v32)
        v37.setPush(v12, v3, l_cooldowns_0, v13, v14, v11, v8, v7, v30, v29, v5, v18, v1, v2, v0)
        v38.setSelfDestruct(v12, v29, v8, l_blood_0, v5)
        v18.setAbilityCooldowns(v32, l_cooldowns_0, v29, v31, script, nil)
    end
}