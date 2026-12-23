-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[
    📖 DICCIONARIO NIVEL 3: SONIC.EXE
    
    v0  : ModuleTable
    v1  : Character (Model)
    v2  : HumanoidRootPart
    v3  : Humanoid
    v5  : GUI/HUD
    v6  : RunService
    v7  : CooldownsModule
    v8  : DataStorage (Animaciones)
    v9  : AbilityRemote (FireServer)
    v11 : ShortcutsModule
    v12 : SoundEffects
    v13 : Player
    v14 : Stats (Atributos)
    v15 : Torso (Folder/Model)
    v16 : UserInputService
    v17 : Arm1/Hitbox
    v25 : DisplayPlayers (Folder)
    v27 : CollectionService
]]

local v0 = {}

v0.setSonicExeVariables = function(v0, v1, v2, v3, _, v5, v6, v7, v8, v9, _, v11, v12, v13, v14, v15, v16, v17, _, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33)
    local l_abilitiesScreen_0 = v5.abilitiesScreen
    local l_regular_0 = l_abilitiesScreen_0.regular
    local l_mobile_0 = l_abilitiesScreen_0.mobile

    local v37 = {
        attack = { l_regular_0:WaitForChild("attack"), l_mobile_0:WaitForChild("attack") },
        invisibility = { l_regular_0:WaitForChild("invisibility"), l_mobile_0:WaitForChild("invisibility") },
        chargeChoke = { l_regular_0:WaitForChild("chargeChoke"), l_mobile_0:WaitForChild("chargeChoke") },
        decoy = { l_regular_0:WaitForChild("decoy"), l_mobile_0:WaitForChild("decoy") },
        teleport = { l_regular_0:WaitForChild("teleport"), l_mobile_0:WaitForChild("teleport") },
        spindash = { l_regular_0:WaitForChild("spindash"), l_mobile_0:WaitForChild("spindash") }
    }

    local v38 = {
        attack = v8.createAnimation(v8.requestAsset("abilityAnimations", "sonicExeAttack")),
        chargeChoke = v8.createAnimation(v8.requestAsset("abilityAnimations", "sonicExeChargeChoke")),
        teleport = v8.createAnimation(v8.requestAsset("abilityAnimations", "sonicExeTeleport")),
        spindash = v8.createAnimation(v8.requestAsset("abilityAnimations", "sonicExeSpindash"))
    }

    local v39 = {
        { "attack", "sonicExeAttackCooldown" },
        { "invisibility", "sonicExeInvisibilityCooldown" },
        { "chargeChoke", "sonicExeChargeChokeCooldown" },
        { "decoy", "sonicExeDecoyCooldown" },
        { "teleport", "sonicExeTeleportCooldown" },
        { "spindash", "sonicExeSpindashCooldown" }
    }

    local v40 = v25:WaitForChild(v13.Name)
    local l_cooldowns_0 = v40:WaitForChild("cooldowns")

    local v42 = require(script.attack)
    local v43 = require(script.chargeChoke)
    local v44 = require(script.invisibility)
    local v45 = require(script.decoy)
    local v46 = require(script.teleport)
    local v47 = require(script.spindash)

    v42.setAttack(v17, v13, v15, v14, v23, v24, v27, l_cooldowns_0, v11, v37, v38, v12, v7, v26, v16)
    v43.setChargeChoke(v13, v23, l_cooldowns_0, v11, v37, v38, v7)
    v44.setInvisibility(v13, v14, v21, v23, l_cooldowns_0, v40, v11, v37, v2, v3, v30, v29, v7, v31)
    v45.setDecoy(v13, v23, l_cooldowns_0, v11, v37, v7)
    v46.setTeleport(v13, v17, v15, v14, v20, v23, v22, v27, l_cooldowns_0, v38, v37, v11, v6, v8, v7, v28, v32, v33, v42)
    v47.setSpindash(v13, v15, v14, v16, v8, v1, v19, v38, v37, v21, v20, v24, v22, v23, v27, v0, v7, v2, l_cooldowns_0, v11, v9, v28)
    
    v7.setAbilityCooldowns(v40, l_cooldowns_0, v37, v39, script, nil)
end

return v0