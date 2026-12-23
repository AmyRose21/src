-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: EGGMAN
    
    v0  : Character (Model)
    v1  : GUI/HUD (abilitiesScreen)
    v2  : HumanoidRootPart
    v3  : AbilityRemote (FireServer)
    v5  : CooldownsModule
    v6  : DataStorage (Animaciones)
    v7  : Debris
    v8  : Torso (Parte Física)
    v9  : Player
    v11 : UserInputService
    v12 : Stats (Atributos)
    v14 : ShortcutsModule
    v17 : CollectionService
    v21 : DisplayPlayers
]]

return {
    setEggmanVariables = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, _, v11, v12, _, v14, v15, v16, v17, v18, v19, v20, v21, _, v23, v24, v25, v26, v27, v28) --[[ Line: 3 ]] --[[ Name: setEggmanVariables ]]
        local l_abilitiesScreen_0 = v4.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile
        local v32 = {
            turret = {
                l_regular_0:WaitForChild("turret"), 
                l_mobile_0:WaitForChild("turret")
            }, 
            jetpack = {
                l_regular_0:WaitForChild("jetpack"), 
                l_mobile_0:WaitForChild("jetpack")
            }, 
            zapper = {
                l_regular_0:WaitForChild("zapper"), 
                l_mobile_0:WaitForChild("zapper")
            }
        }
        local v33 = {
            jetpack = v6.createAnimation(v6.requestAsset("abilityAnimations", "eggmanJetpack")), 
            jetpackCharge = v6.createAnimation(v6.requestAsset("abilityAnimations", "eggmanJetpackCharge")), 
            turretPlaced = v6.createAnimation(v6.requestAsset("abilityAnimations", "eggmanPlaceTurret")), 
            repair = v6.createAnimation(v6.requestAsset("abilityAnimations", "eggmanRepair")), 
            repairing = v6.createAnimation(v6.requestAsset("abilityAnimations", "eggmanRepairing")), 
            zapperIdle = v6.createAnimation(112772141875766), 
            zapper = v6.createAnimation(136918620009482)
        }
        local v34 = {
            {
                "turret", 
                "eggmanTurretCooldown"
            }, 
            {
                "jetpack", 
                "eggmanJetpackCooldown"
            }, 
            {
                "zapper", 
                "eggmanZapperCooldown"
            }
        }
        local v35 = v21:WaitForChild(v9.Name)
        local l_health_0 = v35:WaitForChild("health")
        local l_cooldowns_0 = v35:WaitForChild("cooldowns")
        local v38 = require(script.turret)
        local v39 = require(script.jetpack)
        local v40 = require(script.zapper)
        v38.setTurret(v2, v9, v8, v1, l_cooldowns_0, l_health_0, v3, v33, v11, v12, v16, v15, v18, v17, v19, v5, v32, v23, v6, v7, v24)
        v39.setJetpack(v11, v14, v12, v20, v17, v15, v18, v16, l_cooldowns_0, v3, v8, v32, v33, v5, v23, v35, v6, v7)
        v40.setZapper(v0, v2, v9, v11, v12, v3, l_cooldowns_0, v35, v15, v19, v17, v8, v32, v33, v5, v25, v26, v27, v7, v28, v23)
        v5.setAbilityCooldowns(v35, l_cooldowns_0, v32, v34, script, nil)
    end
}