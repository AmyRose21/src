-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: SALLY ACORN
    
    v0  : GUI/HUD
    v1  : CooldownsModule
    v2  : DataStorage
    v3  : SoundEffects
    v5  : Character (Model)
    v6  : Player
    v7  : ShortcutsModule
    v8  : AbilityRemote
    v9  : Humanoid
    v10 : Stats
    v11 : HumanoidRootPart
    v12 : RunService
    v13 : DisplayPlayers
    v14 : AbilityDetector (Indicators/Detectors)
]]

return {
    setSallyVariables = function(v0, v1, v2, v3, _, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14) --[[ Line: 3 ]] --[[ Name: setSallyVariables ]]
        local l_abilitiesScreen_0 = v0.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile
        local v18 = {
            shield = {
                l_regular_0:WaitForChild("shield"), 
                l_mobile_0:WaitForChild("shield")
            }, 
            shieldShare = {
                l_regular_0:WaitForChild("shieldShare"), 
                l_mobile_0:WaitForChild("shieldShare")
            }, 
            switchShields = {
                l_regular_0:WaitForChild("switchShields"), 
                l_mobile_0:WaitForChild("switchShields")
            }
        }
        local v19 = {
            shield = v2.createAnimation(v2.requestAsset("abilityAnimations", "sallyShield"))
        }
        local v20 = {
            {
                "shield", 
                "sallyShieldCooldown"
            }, 
            {
                "shieldShare", 
                "sallyShieldShareCooldown"
            }, 
            {
                "switchShields", 
                "sallySwitchShieldsCooldown"
            }
        }
        local v21 = v13:WaitForChild(v6.Name)
        local l_cooldowns_0 = v21:WaitForChild("cooldowns")
        local v23 = require(script.shield)
        local v24 = require(script.shieldShare)
        local v25 = require(script.switchShields)
        v23.setShield(v5, v6, v9, v7, v8, v11, v10, v21, v13, l_cooldowns_0, v12, v18, v19, v3, v1, v25)
        v24.setShieldShare(v6, v11, v23, v18, v3, l_cooldowns_0, v1, v25)
        v25.setSwitchShields(v18, v14)
        v1.setAbilityCooldowns(v21, l_cooldowns_0, v18, v20, script, nil)
    end
}