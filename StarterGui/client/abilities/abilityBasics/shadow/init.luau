-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: SHADOW
    
    v1  : Character (Model)
    v2  : GUI/HUD
    v3  : HumanoidRootPart
    v4  : Humanoid
    v5  : CooldownsModule
    v6  : DataStorage (Animaciones)
    v7  : ShortcutsModule
    v10 : UserInputService
    v11 : RunService
    v12 : Stats (Atributos)
    v15 : Player
    v16 : AbilityRemote (FireServer)
    v17 : CollectionService
    v21 : DisplayPlayers
]]

return {
    setShadowVariables = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, _, v19, _, v21, _, v23, v24, v25, v26) --[[ Line: 3 ]] --[[ Name: setShadowVariables ]]
        local l_abilitiesScreen_0 = v2.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile
        local v30 = {
            boost = {
                l_regular_0:WaitForChild("boost"), 
                l_mobile_0:WaitForChild("boost")
            }, 
            homingAttack = {
                l_regular_0:WaitForChild("homingAttack"), 
                l_mobile_0:WaitForChild("homingAttack")
            }
        }
        local v31 = {
            homingAttack = v6.createAnimation(v6.requestAsset("abilityAnimations", "sonicExeSpindash")), 
            homingAttackStartUp = v6.createAnimation(v6.requestAsset("animations", "shadow", "jump", 1)), 
            boostAttackStartUp = v6.createAnimation(v6.requestAsset("animations", "shadow", "jump", 1)), 
            boost = v6.createAnimation(v6.requestAsset("abilityAnimations", "shadowBoost")), 
            boostLanding = v6.createAnimation(v6.requestAsset("abilityAnimations", "shadowBoostLanding")), 
            boostLanded = v6.createAnimation(v6.requestAsset("abilityAnimations", "shadowBoostLanded"))
        }
        local v32 = {
            {
                "boost", 
                "shadowBoostCooldown"
            }, 
            {
                "homingAttack", 
                "shadowHomingAttackCooldown"
            }
        }
        local v33 = v21:WaitForChild(v15.Name)
        local l_health_0 = v33:WaitForChild("health")
        local l_cooldowns_0 = v33:WaitForChild("cooldowns")
        local v36 = require(script.boost)
        local v37 = require(script.homingAttack)
        v36.setBoost(v15, v19, v17, v16, v11, v13, v10, v12, v3, v6, v5, v1, l_cooldowns_0, v30, v31, v7, v23, v26)
        v37.setHomingAttack(v0, v8, v15, v16, v17, v1, v30, v31, v6, v3, v4, v5, v9, v10, v14, v11, v13, v12, l_cooldowns_0, v33, l_health_0, v7, v24, v25, v23)
        v5.setAbilityCooldowns(v33, l_cooldowns_0, v30, v32, script, nil)
    end
}