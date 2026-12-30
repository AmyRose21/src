--[[
    📖 DICCIONARIO NIVEL 3: DANTE (port PursuitCore · SESION 54 · PARTE 2)

    Configura los botones, los cooldowns y conecta los 2 movimientos de Dante
    (Nivel 4: quickSwing.luau / wingbeat.luau). Se llama desde el router
    (abilityBasics/init.luau) con una rama propia ANTES de la linea
    torso:WaitForChild("torso"): Dante es un rig-proxy de PursuitCore y NO trae
    las carpetas de los dummies del TD (arm1/arm2/head/torso).

    abilitiesGui      : GUI/HUD (hud.abilities; su hijo abilitiesScreen)
    displayPlayers    : DisplayPlayers (ReplicatedStorage)
    character         : Character (Model) — el PROXY invisible del TD; el cuerpo visible es su
                        hijo "DanteRig" (se resuelve al usar las habilidades, no al cablear)
    stats             : Stats (PlayerGui.stats)
    humanoid          : Humanoid (del proxy)
    humanoidRootPart  : HumanoidRootPart (Del proxy: la fisica)
    abilitiesRemote   : AbilityRemote (RemoteEvent "abilities")
    (pos.8, sin nombre): DataStorage (Modulo) — no se usa aqui
    shortcuts         : ShortcutsModule (abilities/shortcuts) — checkForCooldowns / setAbilityCooldowns
    pos.10: NO se usa. El router pasa ahi su PROPIO script (abilityBasics), que no tiene
          los hijos de Dante. quickSwing / wingbeat (y los cancelQuickSwing /
          cancelWingbeat que el framework exige) se resuelven desde el `script` de
          ESTE modulo — misma convencion que el resto de personajes (knuckles).
    collectionService : CollectionService
]]

local dante = {}

-- [S54 · FIX 1] Los hijos quickSwing / wingbeat se resuelven desde ESTE ModuleScript
-- (script.quickSwing / script.wingbeat), igual que el resto de personajes
-- (knuckles: require(script.punch), setAbilityCooldowns(..., script, nil)).
-- El router pasa su PROPIO script en la posicion 10 (abilityBasics, que NO tiene esos
-- hijos): si se usaba ahi, require(nil) abortaba el cableado, las funciones nunca se
-- registraban y cada pulsacion caia en "[Abilities] Nativa sin cablear: <nombre>"
-- (diagnostico del dispatcher, abilities/init.luau) sin que nada respondiera.
dante.setDanteVariables = function(abilitiesGui, displayPlayers, character, stats, humanoid, humanoidRootPart, abilitiesRemote, _, shortcuts, _, collectionService)
        local abilitiesScreen = abilitiesGui.abilitiesScreen
        local regularHolder = abilitiesScreen.regular
        local mobileHolder = abilitiesScreen.mobile

        -- botones creados por setupAbilitySlot en abilities/init.luau (bloque dante)
        local buttons = {
                quickSwing = {
                        regularHolder:WaitForChild("quickSwing"),
                        mobileHolder:WaitForChild("quickSwing")
                },
                wingbeat = {
                        regularHolder:WaitForChild("wingbeat"),
                        mobileHolder:WaitForChild("wingbeat")
                }
        }

        -- [nombre del boton] -> [cooldown del servidor] (cooldowns.createCooldown)
        local cooldownPairs = {
                { "quickSwing", "danteQuickSwingCooldown" },
                { "wingbeat", "danteWingbeatCooldown" }
        }

        local localPlayer = game:GetService("Players").LocalPlayer
        local playerDisplayFolder = displayPlayers:WaitForChild(localPlayer.Name)
        local cooldownsFolder = playerDisplayFolder:WaitForChild("cooldowns")

        -- estado compartido entre los dos movimientos: en el original es
        -- Stats.Variables.WingbeatReady (Quick Swing no entra mientras vuela)
        local shared = {
                wingbeatActive = false
        }

        local quickSwing = require(script.quickSwing)
        local wingbeat = require(script.wingbeat)

        quickSwing.setQuickSwing(buttons, shared, shortcuts, cooldownsFolder, abilitiesRemote, character, stats, humanoid, humanoidRootPart, collectionService)
        wingbeat.setWingbeat(buttons, shared, shortcuts, cooldownsFolder, abilitiesRemote, character, stats, humanoid, humanoidRootPart, collectionService)

        -- iconos: cuenta atras + cancelado automatico (llama a los cancel de arriba:
        -- require(script[<boton>])["cancel"..Nombre] — por eso `script` y no otro)
        shortcuts.setAbilityCooldowns(playerDisplayFolder, cooldownsFolder, buttons, cooldownPairs, script, nil)

        print("[DANTE-ABILITIES] Habilidades de Dante cableadas (quickSwing E + wingbeat Q) · S58 (tags de animacion, rebote local, impulso de camara, pasiva de velocidad)")
end

return dante
