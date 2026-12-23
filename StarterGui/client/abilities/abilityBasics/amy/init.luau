-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw
--[[
    📖 DICCIONARIO NIVEL 3: AMY ROSE
    Configura animaciones, cooldowns y conecta las habilidades (Nivel 4).

    v1  : Character (Model)
    v2  : HumanoidRootPart
    v3  : Humanoid
    v4  : GUI/HUD (abilitiesScreen, buttons)
    v5  : AbilityRemote (RemoteEvent)
    v6  : CooldownsModule
    v7  : DataStorage (Animation Loader)
    v9  : ShortcutsModule
    v10 : Stats (PlayerGui.stats)
    v11 : Player (LocalPlayer)
    v12 : Torso (Folder/Model)
    v13 : Arm1 (Folder/Model)
    v14 : SoundEffects (Service/Module)
    v15 : CooldownsFolder (UI Display)
    v16 : Torso Part (Mesh)
    v17 : Arm1 Part (Mesh)
    v18 : DisplayPlayers (ReplicatedStorage)
    v19 : CollectionService
    v20 : UserInputService
    v21 : Debris
    v22 : RunService
    v23 : ReplicatedStorage
    v25 : LocalPlayer (Ref)
    v28 : ReplicationModule
]]

local v0 = {}
v0.setAmyVariables = function(v1, v2, v3, v4, v5, v6, v7, _, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, _, v28)
    local l_abilitiesScreen_0 = v4.abilitiesScreen
    local l_regular_0 = l_abilitiesScreen_0.regular
    local l_mobile_0 = l_abilitiesScreen_0.mobile
    local v32 = {
        hammerAttack = { l_regular_0:WaitForChild("hammerAttack"), l_mobile_0:WaitForChild("hammerAttack") }, 
        hammerSpin = { l_regular_0:WaitForChild("hammerSpin"), l_mobile_0:WaitForChild("hammerSpin") }, 
        hammerThrow = { l_regular_0:WaitForChild("hammerThrow"), l_mobile_0:WaitForChild("hammerThrow") },
        amyBoost = { l_regular_0:WaitForChild("amyBoost"), l_mobile_0:WaitForChild("amyBoost") }
    }
    
    -- [AISLAMIENTO PRIME] Ocultar Boost para Amy normal
    local isPrime = v25:GetAttribute("GlobalAmyPrime") == true
    if not isPrime then
        v32.amyBoost[1].Visible = false
        v32.amyBoost[2].Visible = false
        v32.amyBoost[1]:SetAttribute("enabled", false)
    end
    local v33 = {
        { "hammerAttack", "amyHammerAttackCooldown" }, 
        { "hammerThrow", "amyHammerThrowCooldown" }, 
        { "hammerSpin", "amyHammerSpinCooldown" },
        { "amyBoost", "amyBoostCooldown" }
    }
	local _character = game.Players.LocalPlayer.Character
	local isSpectr = _character and _character:HasTag("amyspectr")
	local v34 = {
		hammerAttack = v7.createAnimation(v7.requestAsset("abilityAnimations", isSpectr and "amySpectrHammerAttack" or "amyHammerAttack")),
		hammerSpin = v7.createAnimation(v7.requestAsset("abilityAnimations", isSpectr and "amySpectrHammerSpin" or "amyHammerSpin")),
		hammerThrow = v7.createAnimation(v7.requestAsset("abilityAnimations", isSpectr and "amySpectrHammerThrow" or "amyHammerThrow")),
		hammerThrowLoop = v7.createAnimation(v7.requestAsset("abilityAnimations", "amyHammerThrowLoop")), -- Ignoramos a Spectr aquí, no usa Loop
		roll = v7.createAnimation(isSpectr and 70734495891506 or v7.requestAsset("abilityAnimations", "amyRoll")) -- <-- ASIGNACIÓN DIRECTA 
	}
    v0.updateAbilitiesTable = function()
        v32 = {
            hammerAttack = { l_regular_0:WaitForChild("hammerAttack"), l_mobile_0:WaitForChild("hammerAttack") }, 
            hammerSpin = { l_regular_0:WaitForChild("hammerSpin"), l_mobile_0:WaitForChild("hammerSpin") }, 
            hammerThrow = { l_regular_0:WaitForChild("hammerThrow"), l_mobile_0:WaitForChild("hammerThrow") },
            amyBoost = { l_regular_0:WaitForChild("amyBoost"), l_mobile_0:WaitForChild("amyBoost") }
        }
        return v32
    end
    local v35 = v18:WaitForChild(v11.Name)
    local l_cooldowns_0 = v35:WaitForChild("cooldowns")
    
    local v37 = require(script.hammerAttack)
    local v38 = require(script.hammerThrow)
    local v39 = require(script.hammerSpin)
    local v40 = require(script.roll)
    local v41 = require(script.amyBoost) -- NUEVO MÓDULO
    
    v37.setHammerAttack(v17, l_cooldowns_0, v15, v32, v34, v9, v14, v6)
    v38.setHammerThrow(v1, v2, v3, v4, v11, v13, v12, v17, v21, v22, v24, v23, v10, v35, l_cooldowns_0, v19, v5, v6, v9, v33, v32, v34, v25, v26, _, v28)
    v39.setHammerSpin(v13, v12, v16, v10, v6, v20, v34, v32, v9, v14, l_cooldowns_0)
    v40.setRoll(v12, v13, v17, v21, l_cooldowns_0, v9, v32, v34, v6)
    
    -- Argumentos 100% seguros y mapeados para la nueva habilidad
    v41.setAmyBoost(v11, v13, v12, v32, v10, l_cooldowns_0, v9, v34, v6, v20)
    
    v6.setAbilityCooldowns(v35, l_cooldowns_0, v32, v33, script, nil)
end
return v0