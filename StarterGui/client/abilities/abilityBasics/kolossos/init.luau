-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: KOLOSSOS
    
    v1  : Player
    v2  : Character (Model)
    v4  : GUI/HUD
    v5  : CooldownsModule
    v6  : DataStorage
    v7  : UserInputService
    v9  : AbilityRemote (FireServer)
    v11 : ShortcutsModule
    v12 : Stats (Atributos)
    v13 : Torso/Root
    v15 : Arm1/Hitbox
    v23 : DisplayPlayers
    v25 : Arm2/Hitbox
    v29 : CollectionService
]]

return {
    setKolossosVariables = function(v0, v1, v2, _, v4, v5, v6, v7, _, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31) --[[ Line: 3 ]] --[[ Name: setKolossosVariables ]]
        local l_abilitiesScreen_0 = v4.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile
        local v35 = {
            attack = {
                l_regular_0:WaitForChild("attack"), 
                l_mobile_0:WaitForChild("attack")
            }, 
            laugh = {
                l_regular_0:WaitForChild("laugh"), 
                l_mobile_0:WaitForChild("laugh")
            }, 
            grab = {
                l_regular_0:WaitForChild("grab"), 
                l_mobile_0:WaitForChild("grab")
            }, 
            charge = {
                l_regular_0:WaitForChild("charge"), 
                l_mobile_0:WaitForChild("charge")
            }, 
            block = {
                l_regular_0:WaitForChild("block"), 
                l_mobile_0:WaitForChild("block")
            }, 
            indicator = {
                l_regular_0:WaitForChild("indicator"), 
                l_mobile_0:WaitForChild("indicator")
            }
        }
        local v36 = {
            attack = v6.createAnimation(v6.requestAsset("abilityAnimations", "sonicExeAttack")), 
            grab = v6.createAnimation(v6.requestAsset("abilityAnimations", "kolossosGrab")), 
            grabPunch = v6.createAnimation(v6.requestAsset("abilityAnimations", "kolossosGrabPunch")), 
            grabPunchEggman = v6.createAnimation(v6.requestAsset("abilityAnimations", "kolossosEggmanGrabPunch")), 
            grabbing = v6.createAnimation(v6.requestAsset("abilityAnimations", "kolossosGrabbing")), 
            grabbingEggman = v6.createAnimation(v6.requestAsset("abilityAnimations", "kolossosEggmanGrabbing")), 
            laugh = v6.createAnimation(v6.requestAsset("abilityAnimations", "sonicExeLaugh")), 
            block = v6.createAnimation(v6.requestAsset("abilityAnimations", "kolossosBlock")), 
            blockUsed = v6.createAnimation(v6.requestAsset("abilityAnimations", "kolossosBlockUsed")), 
            charge = v6.createAnimation(v6.requestAsset("abilityAnimations", "kolossosCharge")), 
            chargeHit = v6.createAnimation(v6.requestAsset("abilityAnimations", "kolossosChargeHit")), 
            stop = v6.createAnimation(v6.requestAsset("abilityAnimations", "kolossosStop")), 
            revertedGrapple = v6.createAnimation(81703098607107)
        }
        local v37 = {
            {
                "attack", 
                "kolossosAttackCooldown"
            }, 
            {
                "laugh", 
                "kolossosLaughCooldown"
            }, 
            {
                "grab", 
                "kolossosGrabCooldown"
            }, 
            {
                "charge", 
                "kolossosChargeCooldown"
            }, 
            {
                "block", 
                "kolossosBlockCooldown"
            }, 
            {
                "indicator", 
                "kolossosIndicatorCooldown"
            }
        }
        local v38 = v23:WaitForChild(v11.Name)
        local l_cooldowns_0 = v38:WaitForChild("cooldowns")
        local v40 = require(script.attack)
        local v41 = require(script.laugh)
        local v42 = require(script.grab)
        local v43 = require(script.charge)
        local v44 = require(script.block)
        local v45 = require(script.indicator)
        v40.setAttack(v15, v11, v13, v12, v21, v22, v25, l_cooldowns_0, v9, v35, v36, v10, v5, v24, v14)
        v41.setLaugh(v11, v21, l_cooldowns_0, v9, v35, v36, v5)
        v42.setGrab(v26, v15, v16, v11, v12, v13, v19, v22, v18, v20, v21, v35, v36, v25, l_cooldowns_0, v9, v7, v14, v5, v0, v10)
        v43.setCharge(v11, v12, v25, l_cooldowns_0, v9, v35, v36, v17, v22, v21, v1, v5, v14, v7, v30, v31)
        v44.setBlock(v11, v12, v5, v25, v38, l_cooldowns_0, v9, v35, v36, v21, v17)
        v45.setIndicator(v11, v29, v19, v21, v35, v9, v1, v5, v2, l_cooldowns_0, v25, v27, v28, v26)
        v5.setAbilityCooldowns(v38, l_cooldowns_0, v35, v37, script, nil)
    end
}