-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: SILVER
    
    v0  : Character (Model)
    v1  : Player
    v2  : AbilityRemote (FireServer)
    v3  : HumanoidRootPart
    v4  : Camera
    v5  : Humanoid
    v6  : DisplayPlayers
    v8  : Stats (Atributos)
    v9  : ShortcutsModule
    v10 : SoundEffects
    v11 : GUI/HUD
    v12 : ShortcutsModule (Referencia duplicada o específica)
    v13 : DataStorage (Animaciones)
    v16 : MobileButtons
    v17 : CooldownsModule
]]

return {
    setSilverVariables = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21) --[[ Line: 3 ]] --[[ Name: setSilverVariables ]]
        local l_abilitiesScreen_0 = v11.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile
        local v25 = {
            orb = {
                l_regular_0:WaitForChild("orb"), 
                l_mobile_0:WaitForChild("orb")
            }, 
            speedRadius = {
                l_regular_0:WaitForChild("speedRadius"), 
                l_mobile_0:WaitForChild("speedRadius")
            }, 
            barrier = {
                l_regular_0:WaitForChild("barrier"), 
                l_mobile_0:WaitForChild("barrier")
            }
        }
        local v26 = {
            holdingOrb = v13.createAnimation(v13.requestAsset("abilityAnimations", "silverHoldingOrb")), 
            orbThrow = v13.createAnimation(v13.requestAsset("abilityAnimations", "silverOrbThrow")), 
            barrier = v13.createAnimation(v13.requestAsset("abilityAnimations", "silverBarrier")), 
            speedRadius = v13.createAnimation(v13.requestAsset("abilityAnimations", "silverSpeedRadius"))
        }
        local v27 = {
            {
                "orb", 
                "silverOrbCooldown"
            }, 
            {
                "speedRadius", 
                "silverSpeedRadiusCooldown"
            }, 
            {
                "barrier", 
                "silverBarrierCooldown"
            }
        }
        local v28 = v6:WaitForChild(v1.Name)
        local l_cooldowns_0 = v28:WaitForChild("cooldowns")
        local v30 = require(script.orb)
        local v31 = require(script.speedRadius)
        local v32 = require(script.barrier)
        v30.setOrb(v0, v4, v28, v1, v3, v5, v8, v9, v10, v12, v25, v26, v17, v18, v13, v14, v15, l_cooldowns_0, v19, v16, v20)
        v31.setSpeedRadius(v1, l_cooldowns_0, v10, v26, v25, v12, v17)
        v32.setBarrier(v5, v2, v3, v12, v7, v8, v9, v17, v18, v13, l_cooldowns_0, v4, v26, v25, v19, v28, v21, v20)
        v17.setAbilityCooldowns(v28, l_cooldowns_0, v25, v27, script, nil)
    end
}