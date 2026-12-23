-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: TAILS
    
    v0  : Camera
    v1  : Character (Model)
    v2  : GUI/HUD (abilitiesScreen)
    v3  : CooldownsModule
    v4  : DataStorage (Animaciones)
    v5  : UserInputService
    v6  : Stats (Atributos)
    v7  : Player
    v8  : ShortcutsModule
    v9  : Torso (Parte Física)
    v10 : Arm1 (Parte Física)
    v11 : AbilityRemote (FireServer)
    v12 : SoundEffects
    v13 : Debris
    v14 : RunService
    v15 : CollectionService
    v16 : HumanoidRootPart
    v17 : ReplicatedStorage
    v18 : Humanoid
    v22 : DisplayPlayers
]]

return {
    setTailsVariables = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28) --[[ Line: 3 ]] --[[ Name: setTailsVariables ]]
        local l_abilitiesScreen_0 = v2.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile
        local v32 = {
            armCannon = {
                l_regular_0:WaitForChild("armCannon"), 
                l_mobile_0:WaitForChild("armCannon")
            }, 
            glide = {
                l_regular_0:WaitForChild("glide"), 
                l_mobile_0:WaitForChild("glide")
            }
        }
        local v33 = {
            glide = v4.createAnimation(v4.requestAsset("abilityAnimations", "tailsGlide")), 
            glideUpwards = v4.createAnimation(v4.requestAsset("abilityAnimations", "tailsGlideUpwards")), 
            cannonIdle = v4.createAnimation(v4.requestAsset("abilityAnimations", "tailsCannonIdle")), 
            cannonCharge = v4.createAnimation(v4.requestAsset("abilityAnimations", "tailsCannonCharge")), 
            cannonShoot = v4.createAnimation(v4.requestAsset("abilityAnimations", "tailsCannonShoot")), 
            cannonAim = v4.createAnimation(v4.requestAsset("abilityAnimations", "tailsCannonAim")), 
            repair = v4.createAnimation(v4.requestAsset("abilityAnimations", "eggmanRepair")), 
            repairing = v4.createAnimation(v4.requestAsset("abilityAnimations", "eggmanRepairing"))
        }
        local v34 = {
            {
                "glide", 
                "tailsGlideCooldown"
            }, 
            {
                "armCannon", 
                "tailsArmCannonCooldown"
            }
        }
        local v35 = v22:WaitForChild(v7.Name)
        local l_health_0 = v35:WaitForChild("health")
        local l_cooldowns_0 = v35:WaitForChild("cooldowns")
        local v38 = require(script.armCannon)
        local v39 = require(script.glide)
        local v40 = require(script.turretRepair)
        v38.setArmCannon(v0, v1, v11, v7, v9, v10, v13, v16, v17, v15, v23, v35, l_cooldowns_0, v6, v32, v33, v8, v12, v21, v20, v3, v5, v24, v25, v26, v4, v19)
        v39.setGlide(v23, v1, v7, v9, v10, v4, v13, v14, v16, v18, v35, l_health_0, l_cooldowns_0, v6, v32, v33, v21, v12, v3)
        v40.turretRepair(v11, v23, l_health_0, v7, v10, v9, v16, v18, v14, v17, v13, v27, v33, v32, v6, v21, v4, v3, v28)
        v3.setAbilityCooldowns(v35, l_cooldowns_0, v32, v34, script, nil)
    end
}