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
    v7  : DataStorage (Modulo) — no se usa aqui
    v8  : ShortcutsModule (abilities/shortcuts) — checkForCooldowns / setAbilityCooldowns
    pos.10: NO se usa. El router pasa ahi su PROPIO script (abilityBasics), que no tiene
          los hijos de Dante. quickSwing / wingbeat (y los cancelQuickSwing /
          cancelWingbeat que el framework exige) se resuelven desde el `script` de
          ESTE modulo — misma convencion que el resto de personajes (knuckles).
    v10 : CollectionService
]]

local v0 = {}

-- [S54 · FIX 1] Los hijos quickSwing / wingbeat se resuelven desde ESTE ModuleScript
-- (script.quickSwing / script.wingbeat), igual que el resto de personajes
-- (knuckles: require(script.punch), setAbilityCooldowns(..., script, nil)).
-- El router pasa su PROPIO script en la posicion 10 (abilityBasics, que NO tiene esos
-- hijos): si se usaba ahi, require(nil) abortaba el cableado, las funciones nunca se
-- registraban y cada pulsacion caia en "[Abilities] Nativa sin cablear: <nombre>"
-- (diagnostico del dispatcher, abilities/init.luau) sin que nada respondiera.
v0.setDanteVariables = function(v0hud, v1, v2, v3, v4, v5, v6, _, v8, _, v10)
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

        local quickSwing = require(script.quickSwing)
        local wingbeat = require(script.wingbeat)

        quickSwing.setQuickSwing(buttons, shared, v8, cooldownsFolder, v6, v2, v3, v4, v5, v10)
        wingbeat.setWingbeat(buttons, shared, v8, cooldownsFolder, v6, v2, v3, v4, v5, v10)

        -- iconos: cuenta atras + cancelado automatico (llama a los cancel de arriba:
        -- require(script[<boton>])["cancel"..Nombre] — por eso `script` y no otro)
        v8.setAbilityCooldowns(playerDisplayFolder, cooldownsFolder, buttons, cooldownPairs, script, nil)

        print("[DANTE-ABILITIES] Habilidades de Dante cableadas (quickSwing E + wingbeat Q) · S58 (tags de animacion, rebote local, impulso de camara, pasiva de velocidad)")
end

return v0
