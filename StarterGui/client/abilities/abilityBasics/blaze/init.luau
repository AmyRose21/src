-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: BLAZE THE CAT
    
    v0  : SoundEffects
    v1  : Character (Model)
    v2  : Torso
    v3  : HumanoidRootPart
    v4  : Humanoid
    v5  : Stats (Atributos)
    v8  : RunService
    v9  : Debris
    v10 : CollectionService
    v11 : ShortcutsModule
    v12 : DisplayPlayers
    v13 : GUI/HUD
    v14 : CooldownsModule
    v15 : DataStorage (Animaciones)
    v16 : AbilityRemote (FireServer)
    v24 : Player
]]

return {
    setBlazeVariables = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, _, _, _, v20, v21, v22, v23, v24) --[[ Line: 3 ]] --[[ Name: setBlazeVariables ]]
        local l_abilitiesScreen_0 = v13.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile
        local v28 = {
            fireTornado = {
                l_regular_0:WaitForChild("fireTornado"), 
                l_mobile_0:WaitForChild("fireTornado")
            }, 
            heatWave = {
                l_regular_0:WaitForChild("heatWave"), 
                l_mobile_0:WaitForChild("heatWave")
            }
        }
        local v29 = {
            fireTornado = v15.createAnimation(v15.requestAsset("abilityAnimations", "blazeFireTornado")), 
            fireTornadoCharge = v15.createAnimation(v15.requestAsset("abilityAnimations", "blazeFireTornadoCharge")), 
            heatWave = v15.createAnimation(v15.requestAsset("abilityAnimations", "blazeHeatWave"))
        }
        local v30 = {
            {
                "fireTornado", 
                "blazeFireTornadoCooldown"
            }, 
            {
                "heatWave", 
                "blazeHeatWaveCooldown"
            }
        }
        local v31 = v12:WaitForChild(v2.Name)
        local l_cooldowns_0 = v31:WaitForChild("cooldowns")
        local v33 = require(script.fireTornado)
        local v34 = require(script.heatWave)
        v33.setFireTornado(v1, v2, v3, v4, l_cooldowns_0, v5, v8, v9, v10, v11, v28, v14, v29, v16, v22)
        v34.setHeatWave(v24, v0, v31, l_cooldowns_0, v5, v2, v4, v3, v29, v28, v14, v16, v20, v23, v11, v9, v6, v7, v21, v15)
        v16.setAbilityCooldowns(v31, l_cooldowns_0, v28, v30, script, nil)
    end
}