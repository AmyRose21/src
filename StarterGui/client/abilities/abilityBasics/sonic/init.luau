local v0 = {}

v0.setSonicVariables = function(character, hrp, humanoid, gui, abilityRemote, shortcuts, dataStorage, debris, stats, displayPlayers)
    local l_abilitiesScreen_0 = gui.abilitiesScreen
    local l_regular_0 = l_abilitiesScreen_0.regular
    local l_mobile_0 = l_abilitiesScreen_0.mobile
    
    local abilitiesUI = {
        dropDash = { l_regular_0:WaitForChild("dropDash"), l_mobile_0:WaitForChild("dropDash") },
        peelOut = { l_regular_0:WaitForChild("peelOut"), l_mobile_0:WaitForChild("peelOut") } -- [NUEVO]
    }
    
    local cooldownsConfig = {
        { "dropDash", "sonicDropDashCooldown" },
        { "peelOut", "sonicPeelOutCooldown" }
    }
    
    local animations = {
        dropDash = dataStorage.createAnimation(79108798189399),
        peelOutRun = dataStorage.createAnimation(118502482099031) -- [NUEVO] Animación de correr
    }

    v0.updateAbilitiesTable = function()
        return abilitiesUI
    end

    local displayFolder = displayPlayers:WaitForChild(character.Name)
    local cooldownsFolder = displayFolder:WaitForChild("cooldowns")
    
    local dropDashModule = require(script:WaitForChild("dropDash"))
    local peelOutModule = require(script:WaitForChild("peelOut"))
    
    -- Iniciar Habilidades
    dropDashModule.setDropDash(character, hrp, humanoid, cooldownsFolder, abilityRemote, abilitiesUI, animations, shortcuts, debris, stats)
    peelOutModule.setPeelOut(character, hrp, humanoid, cooldownsFolder, abilityRemote, abilitiesUI, animations, shortcuts, debris, stats)
    
    shortcuts.setAbilityCooldowns(displayFolder, cooldownsFolder, abilitiesUI, cooldownsConfig, script, nil)
end

return v0