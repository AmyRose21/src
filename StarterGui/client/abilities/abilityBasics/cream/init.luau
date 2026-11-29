-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: CREAM THE RABBIT
    
    v1  : GUI/HUD (abilitiesScreen)
    v2  : CooldownsModule
    v3  : DataStorage (Animaciones)
    v4  : AbilityRemote (FireServer)
    v5  : Humanoid
    v6  : Character (Model)
    v7  : HumanoidRootPart
    v8  : CollectionService
    v9  : ShortcutsModule
    v11 : RunService
    v12 : UserInputService
    v13 : Stats (Atributos)
    v14 : Player
    v15 : DisplayPlayers
    v16 : Debris
]]

return {
    setCreamVariables = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, _, v11, v12, v13, v14, v15, v16) --[[ Line: 3 ]] --[[ Name: setCreamVariables ]]
        local l_abilitiesScreen_0 = v1.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile
        local v20 = {
            speedBoost = {
                l_regular_0:WaitForChild("speedBoost"), 
                l_mobile_0:WaitForChild("speedBoost")
            }, 
            overheal = {
                l_regular_0:WaitForChild("overheal"), 
                l_mobile_0:WaitForChild("overheal")
            }
        }
        local v21 = {
            boost = v3.createAnimation(v3.requestAsset("abilityAnimations", "creamBoosted")), 
            heal = v3.createAnimation(v3.requestAsset("abilityAnimations", "creamHeal"))
        }
        local v22 = {
            {
                "speedBoost", 
                "creamSpeedBoostCooldown"
            }, 
            {
                "overheal", 
                "creamOverhealCooldown"
            }
        }
        local v23 = v15:WaitForChild(v6.Name)
        local l_health_0 = v23:WaitForChild("health")
        local l_cooldowns_0 = v23:WaitForChild("cooldowns")
        local v26 = require(script.speedBoost)
        local v27 = require(script.overheal)
        v26.setSpeedBoost(v6, v7, v8, v9, v11, v13, l_cooldowns_0, v4, v20, v21, v0, v2)
        v27.setOverheal(v5, v6, v7, v8, v16, v13, v12, v23, v15, l_cooldowns_0, v14, v21, v20, v4, v2, l_health_0)
        v2.setAbilityCooldowns(v23, l_cooldowns_0, v20, v22, script, nil)
    end
}