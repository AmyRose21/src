--[[
    📖 DICCIONARIO NIVEL 3: THE KIT (port PursuitCore · SESION 74 · S76: Save & Load · S77)

    Configura los botones, los cooldowns y conecta los 2 movimientos de The Kit
    (Nivel 4: pistol.luau / chargeUp.luau) y, desde S76, su habilidad beta
    Save & Load (save.luau, Slot3, tecla E). [S77] la Pistola se activa y se dispara
    tambien con el click izquierdo (doble bind de abilities/init.luau); el guardado
    cuesta 1 s de enfriamiento y solo se mueve cada 5 s. Se llama desde el router
    (abilityBasics/init.luau) con una rama propia ANTES de la linea
    torso:WaitForChild("torso"): The Kit es un rig-proxy de PursuitCore (hijo
    "TheKitRig") y NO trae las carpetas de los dummies del TD (arm1/arm2/head/torso).

    abilitiesGui      : GUI/HUD (hud.abilities; su hijo abilitiesScreen)
    displayPlayers    : DisplayPlayers (ReplicatedStorage)
    character         : Character (Model) — el PROXY invisible del TD; el cuerpo visible es su
                        hijo "TheKitRig" (se resuelve al usar las habilidades, no al cablear)
    stats             : Stats (PlayerGui.stats)
    humanoid          : Humanoid (del proxy)
    humanoidRootPart  : HumanoidRootPart (Del proxy: la fisica)
    abilitiesRemote   : AbilityRemote (RemoteEvent "abilities")
    (pos.8, sin nombre): DataStorage (Modulo) — no se usa aqui
    shortcuts         : ShortcutsModule (abilities/shortcuts) — checkForCooldowns / setAbilityCooldowns
    pos.10: NO se usa. El router pasa ahi su PROPIO script (abilityBasics), que no tiene
          los hijos de The Kit. pistol / chargeUp / save (y los cancelPistol / cancelChargeUp /
          cancelSave que el framework exige) se resuelven desde el `script` de ESTE modulo — la leccion
          FIX 1 de S54 (require(nil) = "Nativa sin cablear" en cada pulsacion).
    collectionService : CollectionService
]]

local thekit = {}

thekit.setTheKitVariables = function(abilitiesGui, displayPlayers, character, stats, humanoid, humanoidRootPart, abilitiesRemote, _, shortcuts, _, collectionService)
        local abilitiesScreen = abilitiesGui.abilitiesScreen
        local regularHolder = abilitiesScreen.regular
        local mobileHolder = abilitiesScreen.mobile

        -- botones creados por setupAbilitySlot en abilities/init.luau (bloque thekit)
        local buttons = {
                pistol = {
                        regularHolder:WaitForChild("pistol"),
                        mobileHolder:WaitForChild("pistol")
                },
                chargeUp = {
                        regularHolder:WaitForChild("chargeUp"),
                        mobileHolder:WaitForChild("chargeUp")
                },
                -- [S76 · SAVE & LOAD] tercer boton (abilities/init.luau: Slot3, E / ButtonX)
                save = {
                        regularHolder:WaitForChild("save"),
                        mobileHolder:WaitForChild("save")
                }
        }

        -- [nombre del boton] -> [cooldown del servidor] (cooldowns.createCooldown)
        local cooldownPairs = {
                { "pistol", "thekitPistolCooldown" },
                { "chargeUp", "thekitChargeUpCooldown" },
                { "save", "thekitSaveCooldown" } -- [S77] 1 s despues de cada GUARDADO (cargar ya no tiene enfriamiento)
        }

        local localPlayer = game:GetService("Players").LocalPlayer
        local playerDisplayFolder = displayPlayers:WaitForChild(localPlayer.Name)
        local cooldownsFolder = playerDisplayFolder:WaitForChild("cooldowns")

        -- estado compartido entre los dos movimientos (en el original son
        -- Stats.Variables.Charging / Charged / Firing)
        local shared = {
                charging = false, -- la carga esta en curso (1 s): la Pistola no dispara
                charged = false   -- la carga esta lista: el proximo disparo sale "grande"
        }

        local pistol = require(script.pistol)
        local chargeUp = require(script.chargeUp)
        local save = require(script.save) -- [S76]

        pistol.setPistol(buttons, shared, shortcuts, cooldownsFolder, abilitiesRemote, character, stats, humanoid, humanoidRootPart, collectionService)
        chargeUp.setChargeUp(buttons, shared, shortcuts, cooldownsFolder, abilitiesRemote, character, stats, humanoid, humanoidRootPart, collectionService)
        save.setSave(buttons, shared, shortcuts, cooldownsFolder, abilitiesRemote, character, stats, humanoid, humanoidRootPart, collectionService)

        -- eco del servidor sobre la carga ("thekitChargeState": charging | charged | none).
        -- Las demas habilidades filtran por su propio nombre de accion (mismo patron
        -- que el danteWingbeatHit / danteWingbeatEnd de Dante): sin colisiones.
        abilitiesRemote.OnClientEvent:Connect(function(action, value)
                if action == "thekitChargeState" and type(value) == "string" then
                        chargeUp.onChargeState(value)
                end
        end)

        -- iconos: cuenta atras + cancelado automatico (llama a los cancel de arriba:
        -- require(script[<boton>])["cancel"..Nombre] — por eso `script` y no otro)
        shortcuts.setAbilityCooldowns(playerDisplayFolder, cooldownsFolder, buttons, cooldownPairs, script, nil)

        print("[THEKIT-ABILITIES] Habilidades de The Kit cableadas (pistol F + chargeUp Q + save E) · S76")
end

return thekit
