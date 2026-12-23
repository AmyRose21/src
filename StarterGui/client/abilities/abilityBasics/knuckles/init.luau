-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: KNUCKLES
    
    v0  : GUI/HUD (abilitiesScreen)
    v1  : CooldownsModule
    v2  : Player
    v3  : DataStorage (Animaciones)
    v4  : AbilityRemote (FireServer)
    v5  : ShortcutsModule
    v6  : Arm1 (Parte Física)
    v8  : Torso (Parte Física)
    v9  : HumanoidRootPart
    v10 : DisplayPlayers
]]

return {
    setKnucklesVariables = function(v0, v1, v2, v3, v4, v5, v6, _, v8, v9, v10) --[[ Line: 3 ]] --[[ Name: setKnucklesVariables ]]
        local l_abilitiesScreen_0 = v0.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile
        local v14 = {
            punch = {
                l_regular_0:WaitForChild("punch"), 
                l_mobile_0:WaitForChild("punch")
            }, 
            block = {
                l_regular_0:WaitForChild("block"), 
                l_mobile_0:WaitForChild("block")
            }
        }
        local v15 = {
            punch = v3.createAnimation(v3.requestAsset("abilityAnimations", "knucklesPunch")), 
            block = v3.createAnimation(v3.requestAsset("abilityAnimations", "knucklesBlock")),
			blockUsed = v3.createAnimation(v3.requestAsset("abilityAnimations", "knucklesBlockUsed"))
        }
        local v16 = {
            {
                "punch", 
                "knucklesPunchCooldown"
            }, 
            {
                "block", 
                "knucklesBlockCooldown"
            }
        }
        local v17 = v10:WaitForChild(v2.Name)
        local l_cooldowns_0 = v17:WaitForChild("cooldowns")
        local v19 = require(script.punch)
        local v20 = require(script.block)
        v19.setPunch(v6, v8, l_cooldowns_0, v4, v15, v14, v1, v5)
        v20.setBlock(v2, v8, v9, l_cooldowns_0, v4, v14, v15, v1)
        v1.setAbilityCooldowns(v17, l_cooldowns_0, v14, v16, script, nil)
    end
}