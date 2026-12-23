--[[
    [AMY LEGACY TD 1.0] DICCIONARIO NIVEL 3 — CABLEADO NATIVO
    GOLPE DE MARTILLO (F) exclusivo + AMY SPEED (C) heredado de Amy
    (pedido de la dueña). Sin giro (E), sin lanzamiento (Q): este último
    aún no está diseñado.

    El ataque REUTILIZA el módulo probado de Amy (hammerAttack.luau
    compartido): misma hitbox (arm1.hammer.hammerHitbox, auto-equipada por
    el servidor con la rama 3.5 Legacy), mismos markers (boost/end), mismo
    daño y validación. El boost también reutiliza el módulo de Amy
    (amyBoost.luau compartido): música, impulso, iframes y cooldown
    idénticos, el gate del servidor ya incluye a amylegacy (amy.luau L645).
    Solo cambian las tablas:
      * Botones: existen F (hammerAttack) y C (amyBoost) para amylegacy
        (el dispatcher no crea los otros). Giro/lanzamiento van como stub
        apuntando al propio botón F, porque el módulo compartido los
        consulta en su guarda anti-solapado (hammerAttack.luau L28) — con
        esto la guarda se vuelve anti-mash en vez de crashear.
      * Animación: requestAsset("abilityAnimations", "amyHammerAttack").
        La intercepción del dataStorage (tag amylegacy + slot
        amylegacyHammerAttack ≠ 0) devuelve SU animación (ya con el ID
        116435160993543 de "hammer attack animation 1.0").

    Mismos argumentos posicionales que setAmyVariables (ver su diccionario
    en abilityBasics/amy/init.luau). Solo se usan:
    v1  : Character          v4  : GUI/HUD (abilitiesScreen)
    v6  : Shortcuts (setAbilityCooldowns)  v7 : DataStorage (animaciones)
    v9  : AbilityRemote      v10 : Stats
    v11 : Player (LocalPlayer)
    v12 : Torso (Model)      v13 : Arm1 (Model)
    v14 : SoundEffects       v15 : CooldownsFolder (UI Display)
    v17 : Arm1 Part          v18 : DisplayPlayers (ReplicatedStorage)
    v20 : UserInputService
]]

local v0 = {}

v0.setLegacyVariables = function(v1, v2, v3, v4, v5, v6, v7, _, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, _, v28)
        local l_abilitiesScreen_0 = v4.abilitiesScreen
        local l_regular_0 = l_abilitiesScreen_0.regular
        local l_mobile_0 = l_abilitiesScreen_0.mobile

        -- Botones REALES de amylegacy: el golpe de martillo (F) y el Amy
        -- Speed heredado (C). El dispatcher (abilities/init.luau) NO crea
        -- giro/lanzamiento para ella.
        local attackButton = { l_regular_0:WaitForChild("hammerAttack"), l_mobile_0:WaitForChild("hammerAttack") }
        local boostButton = { l_regular_0:WaitForChild("amyBoost"), l_mobile_0:WaitForChild("amyBoost") }

        -- Tabla de BOTONES para setAbilityCooldowns: esa función itera TODAS las
        -- entradas de la tabla, así que solo lleva los botones REALES.
        local cdTable = {
                hammerAttack = attackButton,
                amyBoost = boostButton,
        }

        -- Tabla compartida para los MÓDULOS de Amy: la guarda L28 de
        -- hammerAttack consulta hammerThrow/hammerSpin (botones que no existen
        -- para Legacy -> stub al propio botón F, la guarda se vuelve anti-mash);
        -- amyBoost es el botón real (así el HUD marca el boost activo).
        local abilitiesTable = {
                hammerAttack = attackButton,
                hammerSpin = attackButton,
                hammerThrow = attackButton,
                amyBoost = boostButton,
        }

        -- Cooldowns del HUD: golpe + boost.
        local v33 = {
                { "hammerAttack", "amyHammerAttackCooldown" },
                { "amyBoost", "amyBoostCooldown" },
        }

        -- Animación del golpe: la intercepción de dataStorage.requestAsset
        -- (tag amylegacy + slot amylegacyHammerAttack = 116435160993543)
        -- devuelve LA SUYA ("hammer attack animation 1.0").
        local v34 = {
                hammerAttack = v7.createAnimation(v7.requestAsset("abilityAnimations", "amyHammerAttack")),
        }

        local v35 = v18:WaitForChild(v11.Name)
        local l_cooldowns_0 = v35:WaitForChild("cooldowns")

        -- Módulos compartidos de Amy (probados en juego): se configuran con las
        -- tablas exclusivas de Legacy. Los puentes (script.hammerAttack /
        -- script.amyBoost) re-exportan estas mismas tablas para el dispatcher
        -- nativo y para el cancel-path de setAbilityCooldowns.
        local v37 = require(script.Parent.amy.hammerAttack)
        v37.setHammerAttack(v17, l_cooldowns_0, v15, abilitiesTable, v34, v9, v14, v6)

        -- [AMY SPEED HEREDADO] Mismas posiciones que usa setAmyVariables
        -- (amy/init.luau L90): v11, v13, v12, tablaBotones, v10, cooldowns,
        -- remote, anims, shortcuts, inputService. El módulo se encarga de la
        -- música, el impulso y los iframes; el servidor (amy.luau amyBoost,
        -- gate L645) ya acepta a amylegacy.
        local v41 = require(script.Parent.amy.amyBoost)
        v41.setAmyBoost(v11, v13, v12, abilitiesTable, v10, l_cooldowns_0, v9, v34, v6, v20)

        -- Cableado del cooldown del HUD para los botones reales (mismo
        -- mecanismo que setAmyVariables). OJO: cdTable (solo botones reales),
        -- no abilitiesTable (que lleva stubs).
        v6.setAbilityCooldowns(v35, l_cooldowns_0, cdTable, v33, script, nil)
end

return v0
