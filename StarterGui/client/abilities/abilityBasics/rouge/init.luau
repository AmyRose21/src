-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: ROUGE THE BAT
    
    v0  : ModuleTable
    v1  : Torso (Parte Física)
    v2  : Character (Model)
    v3  : HumanoidRootPart
    v4  : GUI/HUD (abilitiesScreen)
    v5  : CooldownsModule
    v6  : DataStorage (Animaciones)
    v7  : AbilityRemote (FireServer)
    v8  : ShortcutsModule
    v9  : Stats (Atributos)
    v10 : DisplayPlayers
    v11 : Player
    v12 : RunService
    v13 : CollectionService
]]

return {
    setRougeVariables = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, _, _, v16) --[[ Line: 3 ]] --[[ Name: setRougeVariables ]]
        local l_abilitiesScreen_0 = v4.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile
        local v20 = {
            slide = {
                l_regular_0:WaitForChild("slide"), 
                l_mobile_0:WaitForChild("slide")
            }, 
            sensors = {
                l_regular_0:WaitForChild("sensors"), 
                l_mobile_0:WaitForChild("sensors")
            }, 
            flashbang = {
                l_regular_0:WaitForChild("flashbang"), 
                l_mobile_0:WaitForChild("flashbang")
            }, 
            remoteTrap = {
                l_regular_0:WaitForChild("remoteTrap"), 
                l_mobile_0:WaitForChild("remoteTrap")
            }
        }
        local v21 = {
            slide = v6.createAnimation(v6.requestAsset("abilityAnimations", "rougeSlide")), 
            slideUp = v6.createAnimation(v6.requestAsset("abilityAnimations", "rougeSlideUp")), 
            sensor = v6.createAnimation(v6.requestAsset("abilityAnimations", "rougeSensor")), 
            flashbang = v6.createAnimation(v6.requestAsset("abilityAnimations", "rougeFlashbang"))
        }
        local v22 = {
            {
                "slide", 
                "rougeSlideCooldown"
            }, 
            {
                "sensors", 
                "rougeSensorCooldown"
            }, 
            {
                "flashbang", 
                "rougeFlashbangCooldown"
            }, 
            {
                "remoteTrap", 
                "rougeRemoteTrapCooldown"
            }
        }
        local v23 = v10:WaitForChild(v2.Name)
        local l_cooldowns_0 = v23:WaitForChild("cooldowns")
        local v25 = require(script.slide)
        local v26 = require(script.sensors)
        local v27 = require(script.flashbang)
        local v28 = require(script.remoteTrap)
        v25.setSlide(v3, v8, v9, v1, v23, v11, l_cooldowns_0, v7, v20, v21, v5)
        v26.setSensors(v2, v8, v3, v13, v11, l_cooldowns_0, v7, v20, v21, v5)
        v27.setFlashbang(v2, v8, v3, l_cooldowns_0, v7, v20, v21, v5, v16)
        v28.setRemoteTrap(v0, l_cooldowns_0, v11, v3, v2, v8, v12, v13, v21, v20, v7, v5)
        v5.setAbilityCooldowns(v23, l_cooldowns_0, v20, v22, script, nil)
    end
}