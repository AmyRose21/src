--[[
    📖 DICCIONARIO NIVEL 3: DANTE (port PursuitCore · SESION 54 · PARTE 2)

    Configura los botones, los cooldowns y conecta los 2 movimientos de Dante
    (Nivel 4: quickSwing.luau / wingbeat.luau). Se llama desde el router
    (abilityBasics/init.luau) con una rama propia ANTES de la linea
    torso:WaitForChild("torso"): Dante es un rig-proxy de PursuitCore y NO trae
    las carpetas de los dummies del TD (arm1/arm2/head/torso).

    v0  : GUI/HUD (abilitiesScreen)
    v1  : DisplayPlayers (ReplicatedStorage)
    v2  : Character (Model) — el PROXY invisible del TD; el cuerpo visible es su
          hijo "DanteRig" (se resuelve al usar las habilidades, no al cablear)
    v3  : Stats (PlayerGui.stats)
    v4  : Humanoid (del proxy)
    v5  : HumanoidRootPart (Del proxy: la fisica)
    v6  : AbilityRemote (RemoteEvent "abilities")
    v7  : DataStorage (Modulo)
    v8  : ShortcutsModule (abilities/shortcuts)
    v9  : este ModuleScript — cancelQuickSwing / cancelWingbeat viven en sus hijos
          (el framework del TD los llama al quedar downed/dead/stunned/grabbed)
    v10 : CollectionService
]]

local v0 = {}

v0.setDanteVariables = function(v0hud, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10)
        local l_abilitiesScreen_0 = v0hud.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile

        -- botones creados por setupAbilitySlot en abilities/init.luau (bloque dante)
        local buttons = {
                quickSwing = {
                        l_regular_0:WaitForChild("quickSwing"),
                        l_mobile_0:WaitForChild("quickSwing")
                },
                wingbeat = {
                        l_regular_0:WaitForChild("wingbeat"),
                        l_mobile_0:WaitForChild("wingbeat")
                }
        }

        -- [nombre del boton] -> [cooldown del servidor] (cooldowns.createCooldown)
        local cooldownPairs = {
                { "quickSwing", "danteQuickSwingCooldown" },
                { "wingbeat", "danteWingbeatCooldown" }
        }

        local localPlayer = game:GetService("Players").LocalPlayer
        local playerDisplayFolder = v1:WaitForChild(localPlayer.Name)
        local cooldownsFolder = playerDisplayFolder:WaitForChild("cooldowns")

        -- estado compartido entre los dos movimientos: en el original es
        -- Stats.Variables.WingbeatReady (Quick Swing no entra mientras vuela)
        local shared = {
                wingbeatActive = false
        }

        local quickSwing = require(v9.quickSwing)
        local wingbeat = require(v9.wingbeat)

        quickSwing.setQuickSwing(buttons, shared, v8, cooldownsFolder, v6, v2, v3, v4, v5, v10)
        wingbeat.setWingbeat(buttons, shared, v8, cooldownsFolder, v6, v2, v3, v4, v5, v10)

        -- iconos: cuenta atras + cancelado automatico (llama a los cancel de arriba)
        v8.setAbilityCooldowns(playerDisplayFolder, cooldownsFolder, buttons, cooldownPairs, v9, nil)

        print("[DANTE-ABILITIES] Habilidades de Dante cableadas (quickSwing E + wingbeat Q) · S54")
end

return v0
