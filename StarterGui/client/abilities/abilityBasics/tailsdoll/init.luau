-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: TAILS DOLL
    
    v1  : HumanoidRootPart
    v2  : Player
    v3  : Humanoid
    v4  : AbilityRemote (FireServer)
    v5  : Torso
    v6  : Stats (Atributos)
    v7  : ShortcutsModule
    v8  : Debris
    v10 : GUI/HUD
    v11 : DisplayPlayers
    v12 : DataStorage (Animaciones)
    v16 : CooldownsModule
    v18 : CollectionService
    v20 : UserInputService
]]

return {
    setTailsDollVariables = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21) --[[ Line: 3 ]] --[[ Name: setTailsDollVariables ]]
        local l_abilitiesScreen_0 = v10.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile
        local v25 = {
            attack = {
                l_regular_0:WaitForChild("attack"), 
                l_mobile_0:WaitForChild("attack")
            }, 
            fly = {
                l_regular_0:WaitForChild("fly"), 
                l_mobile_0:WaitForChild("fly")
            }, 
            -- [TD-TORTURA] Slot custom 1 (antes la risa): ahora Tortura Mental.
            torture = {
                l_regular_0:WaitForChild("torture"), 
                l_mobile_0:WaitForChild("torture")
            }, 
            indicator = {
                l_regular_0:WaitForChild("indicator"), 
                l_mobile_0:WaitForChild("indicator")
            }, 
            trap = {
                l_regular_0:WaitForChild("trap"), 
                l_mobile_0:WaitForChild("trap")
            }, 
            slash = {
                l_regular_0:WaitForChild("slash"), 
                l_mobile_0:WaitForChild("slash")
            }
        }
        local v26 = {
            attack = v12.createAnimation(v12.requestAsset("abilityAnimations", "sonicExeAttack")), 
            laugh = v12.createAnimation(v12.requestAsset("abilityAnimations", "sonicExeLaugh")), 
            fly = v12.createAnimation(v12.requestAsset("abilityAnimations", "tailsDollFly")), 
            slash = v12.createAnimation(v12.requestAsset("abilityAnimations", "tailsDollSlash"))
        }
        local v27 = {
            {
                "attack", 
                "tailsdollAttackCooldown"
            }, 
            {
                "fly", 
                "tailsdollFlyCooldown"
            }, 
            {
                "torture", 
                "tailsdollTortureCooldown"
            }, 
            {
                "indicator", 
                "tailsdollIndicatorCooldown"
            }, 
            {
                "trap", 
                "tailsdollTrapCooldown"
            }, 
            {
                "slash", 
                "tailsdollSlashCooldown"
            }
        }
        local v28 = v11:WaitForChild(v2.Name)
        local l_cooldowns_0 = v28:WaitForChild("cooldowns")
        local v30 = require(script.attack)
        local v31 = require(script.laugh)
        local v36 = require(script.torture) -- [TD-TORTURA] slot custom 1
        local v32 = require(script.fly)
        local v33 = require(script.trap)
        local v34 = require(script.slash)
        local v35 = require(script.indicator)
        v30.setAttack(v6, v2, v3, v4, v7, v8, v1, l_cooldowns_0, v18, v25, v26, v19, v16, v17, v5)
        -- [TD-TORTURA] El botón Q lanza Tortura Mental. Para restaurar la risa:
        -- volver a poner v31.setLaugh(v2, v7, l_cooldowns_0, v18, v25, v26, v16)
        -- y deshacer los cambios 'torture' de arriba (laugh.luau sigue en el juego).
        v36.setTorture(v2, v4, v16, v7, l_cooldowns_0, v18)
        v32.setFly(v0, v2, v3, v4, v16, v7, v8, l_cooldowns_0, v26, v25, v18)
        v33.setTrap(v2, v4, v16, v7, l_cooldowns_0, v18)
        v34.setSlash(v3, v4, v5.arm1, v5.arm2, v6, l_cooldowns_0, v16, v26, v25, v18, v19, v21, v8)
        v35.setIndicator(v2, v9, v7, v25, v18, v13, v16, l_cooldowns_0, v1, v14, v15, v20)
        v16.setAbilityCooldowns(v28, l_cooldowns_0, v25, v27, script, nil)
    end
}