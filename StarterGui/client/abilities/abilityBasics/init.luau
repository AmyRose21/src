-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

--[[ 
    📖 DICCIONARIO MAESTRO DE VARIABLES (ROOT ROUTER)
    Este script distribuye la lógica a cada personaje. Usa esta tabla para entender los argumentos:

    ARGUMENTOS PRINCIPALES:
    v0  : ModuleTable (La tabla que se retorna)
    v1  : CurrentCamera (Workspace.CurrentCamera)
    v2  : HumanoidRootPart (Parte física principal del personaje)
    v4  : CharacterName (String) -> Ej: "sonicexe", "tails", "amy" (CRÍTICO: Define qué lógica cargar)
    v5  : Character (Model) -> El modelo del jugador
    v6  : Stats (Configuration) -> PlayerGui.stats (Controla si puede correr, saltar, etc.)
    v7  : DataStorage / Cooldowns -> Dependiendo el contexto, suele ser la tabla de datos
    v8  : Debris (Service) -> Para limpieza de objetos
    v9  : BodyParts (Table) -> {arm1, arm2, leg1, leg2, head, torso}
    v10 : StatsModule / Utils
    v11 : Player (LocalPlayer)
    v12 : RunService
    v13 : ReplicatedStorage
    v14 : Script/Folder Context -> Donde están los módulos hijos (shortcuts, etc.)
    v15 : SoundEffects (Module/Service)
    v16 : Torso (Parte Física)
    v25 : LocalPlayer (Referencia directa)
    
    VARIABLES INTERNAS:
    v43 : Shortcuts Module -> require(v14.shortcuts) -> Funciones comunes (Stun, Dash, etc.)
    v44 : Character Specific Module -> require(script[v4]) -> El script de la habilidad del personaje (Ej: amy.luau)
    v45 : Hitbox Table -> {mainHitbox, secondaryHitbox}
]]

return {
    setAbilityBasics = function(v0, v1, v2, _, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41) --[[ Line: 3 ]] --[[ Name: setAbilityBasics ]]
        
        -- [SESION 38 · DANTE NATIVO TD] Guard: Dante ya NO es PursuitCore —
        -- es un personaje nativo del TD con rig R15. Los rigs R15 no traen
        -- la carpeta R6 "torso": en vez de saltarlo (viejo return S17), el
        -- router monta SUS habilidades ANTES del camino R6 (el torso solo
        -- lo usan las abilityBasics R6 de los demas personajes).
        if not (v9 and v9.torso) then
            if v4 == "dante" then
                local v43a = require(v14.shortcuts)
                local v44a = require(script["dante"])
                -- mismas posiciones que la rama dante de abajo (S38):
                -- [FIX SESION 38] v24 = remotes.abilities (RemoteEvent) y
                -- v25 = Frame del HUD: estaban intercambiados, lo que rompia
                -- wingbeat/quickSwing (OnClientEvent sobre un Frame -> error).
                v44a.setDanteVariables(v5, v6, v8, v7, v2, v15, v1, v18, v17, v19, v20, v24, v25, v10, v43a, { mainHitbox = nil, secondaryHitbox = nil })
                return
            end
            return
        end
        -- [REFERENCIA] Parte del torso real para atachear efectos
        local l_torso_0 = v9.torso:WaitForChild("torso")

        -- [FIX MAPEO DE VARIANTES] Convertimos la variante a su clase base para evitar errores de require
        local baseClass = v4
                if baseClass == "amyrosefrontier" or baseClass == "amyspectr" then -- [AMY LEGACY TD 1.0] ya NO se mapea a amy: tiene su propio módulo nativo mínimo (solo golpe F)
            baseClass = "amy"
        elseif baseClass == "sallytrue" then
            baseClass = "sally"
        elseif baseClass == "fiona" then
            baseClass = "rouge" -- Fiona usa el sistema de animaciones de Rouge
        elseif baseClass == "maria" then
            baseClass = "amy" -- Maria usa el sistema de animaciones de Amy
        elseif baseClass == "whisper" then
            baseClass = "silver" -- Whisper usa el sistema de animaciones de Silver
        elseif baseClass == "tangle" then
            baseClass = "silver" -- Tangle usa el sistema de animaciones de Silver
                elseif baseClass == "lilac" then
                        baseClass = "shadow" -- Lilac usa el sistema de habilidades de Shadow
                end
                

        -- [MODULOS] Carga de utilidades 
        local v43 = require(v14.shortcuts) 
        local v44 = require(script[baseClass])    

        -- [TABLA] Contenedor de Hitboxes para pasar a las habilidades
        local v45 = {
            mainHitbox = nil,
            secondaryHitbox = nil
        }
        
        -- [INIT] Inicializar atajos comunes
        v43.setShortcuts(v5, v2, v6, v7, v8, l_torso_0, v16, v21, v17, v20, v18, v19, v22, v10, v26, v28, v24)
        
        -- [ROUTER] Distribución de lógica según el nombre del personaje (v4)
        if v4 == "sonicexe" then
            -- v30: AbilityScreen, v11: Player, v34: Animations...
            v44.setSonicExeVariables(v30, v11, v34, v13, v5, v25, v0, v43, v10, v26, v27, v24, v45, v6, v8, v7, v9, l_torso_0, v15, v16, v17, v21, v19, v20, v18, v1, v31, v2, v23, v33, v35, v38, v29, v40)
            return
        elseif v4 == "kolossos" then
            v44.setKolossosVariables(v11, v34, v13, v5, v25, v43, v10, v26, v27, v24, v45, v6, v8, v7, v9, l_torso_0, v15, v16, v17, v21, v19, v20, v18, v1, v31, v2, v23, v33, v35, v38, v36, v12)
            return
        elseif v4 == "tailsdoll" then
            v44.setTailsDollVariables(v5, v2, v6, v7, v8, v9, l_torso_0, v20, v18, v21, v25, v1, v10, v34, v33, v35, v43, v31, v24, v45, v23, v16)
            return
        elseif v4 == "tails" then
            v44.setTailsVariables(v5, v11, v25, v43, v10, v12, v24, v6, v9.arm1, v7, v8, v15, l_torso_0, v17, v21, v16, v19, v20, v18, v26, v30, v23, v1, v2, v32, v37, v39, v29, v0)
            return
        elseif v4 == "knuckles" then
            v44.setKnucklesVariables(v25, v43, v6, v10, v24, v45, v9.arm1, v9.torso, l_torso_0, v20, v1)
            return
        elseif v4 == "eggman" then
            v44.setEggmanVariables(v5, v0, v15, v2, v25, v43, v10, v11, v24, v6, l_torso_0, v7, v8, v45, v9.torso, v17, v18, v19, v21, v20, v16, v1, v24, v23, v29, v12, v37, v30, v39)
            return
                elseif v4 == "amylegacy" then
            -- [AMY LEGACY TD 1.0] Cableado nativo mínimo: SOLO el golpe de
            -- martillo (F), como la Amy de TD 1.0. Misma posición de
            -- argumentos que setAmyVariables (el módulo interno los mapea
            -- igual, ver su diccionario). Giro/lanzamiento/boost retirados.
            v44.setLegacyVariables(v5, v15, v0, v25, v11, v43, v10, v34, v24, v2, v6, v7, v8, v45, v9.arm1, v9.torso, l_torso_0, v1, v30, v16, v18, v19, v17, v20, v23, v37, v36, v39)
            return
        elseif v4 == "amy" or v4 == "amyrosefrontier" or v4 == "amyspectr" then
            v44.setAmyVariables(v5, v15, v0, v25, v11, v43, v10, v34, v24, v2, v6, v7, v8, v45, v9.arm1, v9.torso, l_torso_0, v1, v30, v16, v18, v19, v17, v20, v23, v37, v36, v39)
            return
        elseif v4 == "cream" then
            v44.setCreamVariables(v36, v25, v43, v10, v24, v5, v6, v7, v8, l_torso_0, v21, v16, v18, v20, v29, v1, v2)
            return
                elseif v4 == "sally" then
                        v44.setSallyVariables(v25, v43, v10, v24, v9, v5, v6, v7, v8, l_torso_0, v18, v20, v29, v1, v41)
                        return
                elseif v4 == "sallytrue" or v4 == "sallyspect" then
                        v44.setSallyVariables(v25, v43, v10, v24, v9, v5, v6, v7, v8, l_torso_0, v18, v20, v29, v1, v41)
                        return
                elseif v4 == "shadow" or v4 == "lilac" then
            v44.setShadowVariables(v15, v2, v25, v11, v30, v43, v10, v24, v5, v16, v17, v18, v19, v20, v21, v6, v8, v7, v45, v9, l_torso_0, v1, v36, v23, v29, v32, v12)
            return
        elseif v4 == "rouge" then
            v44.setRougeVariables(v0, v16, v6, v7, v25, v43, v10, v24, v8, l_torso_0, v1, v2, v19, v20, v23, v32, v37)
            return
        elseif v4 == "fiona" then
            -- [FIONA] Placeholder - Sin setup de habilidades nativas (sistema personalizado)
            return
        elseif v4 == "maria" then
            -- [MARIA] Placeholder - Sin setup de habilidades nativas (sistema personalizado)
            return
        elseif v4 == "whisper" then
            -- [WHISPER] Placeholder - Sin setup de habilidades nativas (sistema personalizado)
            return
        elseif v4 == "tangle" then
            -- [TANGLE] Placeholder - Sin setup de habilidades nativas (sistema personalizado)
            return
        elseif v4 == "metalsonic" then
            v44.setMetalSonicVariables(v2, v45, v9, v5, v15, v24, v26, v21, v20, v17, v19, v16, v6, v8, v7, v25, v39, v10, v43, v30, v11, v1, v37, v12, v23, v0)
            return
        elseif v4 == "sonic" then
            -- Pasamos las variables exactas que Sonic necesita (Limpias y seguras)
            v44.setSonicVariables(v6, v8, v7, v25, v24, v43, v10, v16, v2, v1)
            return
                        elseif v4 == "vanilla" then
            -- v25=AbilitiesHUD, v1=DisplayPlayers, v10=DataStorage, v43=Shortcuts, v17=UserInputService, v11=MobileButtons, v24=AbilityRemote, v6=Character, v8=HRP, v7=Humanoid, v2=Stats, v9=bodyParts
            v44.setVanillaVariables(v25, v1, v10, v43, v17, v11, v24, v6, v8, v7, v2, v9)
            return
        elseif v4 == "silver" then
            v44.setSilverVariables(v5, v6, v8, v7, v2, v15, v1, v18, v17, v19, v20, v25, v24, v10, v11, v39, v12, v43, v30, v23, v37, v29)
            return
        elseif v4 == "dante" then
            -- [SESION 38 · DANTE NATIVO TD] PursuitCore fuera: Dante monta
            -- quickSwing/wingbeat por este router como cualquier personaje
            -- TD (abilities/init.luau crea los botones; el modulo dante/
            -- define la ejecucion de cliente y el servidor la valida en
            -- Server/game/abilities/dante.luau).
            v44.setDanteVariables(v5, v6, v8, v7, v2, v15, v1, v18, v17, v19, v20, v25, v24, v10, v43, v45)
            return
        else
            if v4 == "blaze" then
                v44.setBlazeVariables(v15, v5, v6, v7, v8, v2, v19, v17, v21, v18, v16, v20, v1, v25, v24, v10, v43, v45, v34, v11, v30, v23, v26, v12, v29)
            end
            return
        end
    end
}