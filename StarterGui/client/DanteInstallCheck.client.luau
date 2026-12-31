-- ============================================================================
-- [DANTE S41 - CENTINELA DE INSTALACION] DanteInstallCheck (CLIENTE)
-- ============================================================================
-- Diagnostico automatico de por que DANTE puede no aparecer en la seleccion
-- de personajes. Se ejecuta solo al entrar y no toca nada del juego: solo
-- LEE y REPORTA en la consola (F9) que archivo falta o quedo viejo.
--
-- Que comprueba (en orden de culpabilidad real):
--   A. dataStorage (ModuleScript hermano de este script):
--      - Error de sintaxis = pegado truncado/incompleto.
--      - 'dante' en characters.survivors  -> si falta: EL CARRUSEL DE
--        SELECCION TERMINA EN AMY LEGACY Y DANTE NO APARECE (sintoma exacto
--        reportado por la duena). Causa casi segura de cualquier fallo.
--      - 'dante' en characters.names      -> sin esto el animator no
--        encuentra al personaje tras el morph (movimiento roto).
--      - characters.dante (stats de velocidad) / animations.dante /
--        characterIcons.dante -> faltan = pegaste una version vieja.
--   B. Errores de seleccion rechazada por el SERVIDOR: el morphs nuevo
--      reporta un StringValue "selectionError" en tu personaje
--      (ej. "dante-rig-missing" = falta pegar/crear el rig R15 de Dante en
--      Workspace.characters). Este centinela lo traduce a instrucciones.
--
-- Como leerlo: busca las lineas [DANTE-INSTALL] en la consola.
-- Si todo esta bien veras: "[DANTE-INSTALL] TODO LISTO".
-- ============================================================================

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local LocalPlayer = Players.LocalPlayer
local PREFIX = "[DANTE-INSTALL]"

local function listHas(list, value)
        if type(list) ~= "table" then
                return false
        end
        for _, item in ipairs(list) do
                if item == value then
                        return true
                end
        end
        return false
end

-- --------------------------------------------------------------- diagnostico --
task.spawn(function()
        -- margen para que el resto del cliente replique sin competir
        task.wait(3)

        local folder = script.Parent
        if not folder then
                warn(PREFIX .. " este script no esta dentro de la carpeta 'client' (ubicacion incorrecta en Studio).")
                return
        end

        local dsModule = folder:WaitForChild("dataStorage", 30)
        if not dsModule then
                warn(PREFIX .. " no se encontro el ModuleScript 'dataStorage' junto a este script. Debe vivir en StarterGui > client > dataStorage.")
                return
        end

        -- A.0: sintaxis
        local ok, dataStorage = pcall(function()
                return require(dsModule)
        end)
        if not ok then
                warn(PREFIX .. " dataStorage tiene ERROR DE SINTAXIS (pegado incompleto o corrupto): " .. tostring(dataStorage))
                warn(PREFIX .. " SOLUCION: volver a copiar TODO el contenido de StarterGui/client/dataStorage.luau (S41) y pegarlo de nuevo.")
                return
        end

        local failures = 0

        local function report(name, isOk, fixHint)
                if isOk then
                        print(PREFIX .. " OK  " .. name)
                else
                        failures += 1
                        warn(PREFIX .. " FALTA  " .. name)
                        warn(PREFIX .. "   FIX:  " .. fixHint)
                end
        end

        -- A.1: survivors (LA causa del sintoma "termina en amy legacy")
        local survivors = nil
        pcall(function()
                survivors = dataStorage.requestAsset("characters", "survivors")
        end)
        local danteInSurvivors = listHas(survivors, "dante")
        report(
                "characters.survivors contiene 'dante' (carrusel de seleccion)",
                danteInSurvivors,
                "pegar la version S41 de StarterGui/client/dataStorage.luau (es el archivo mas grande del zip; verificar que el pegado no quedo corto)."
        )

        -- A.2: names (animator / findCurrentCharacter)
        local names = nil
        pcall(function()
                names = dataStorage.requestAsset("characters", "names")
        end)
        report(
                "characters.names contiene 'dante' (sistema de animaciones)",
                listHas(names, "dante"),
                "mismo archivo: StarterGui/client/dataStorage.luau version S41."
        )

        -- A.3: stats de velocidad del personaje
        local statsOk = false
        pcall(function()
                local stats = dataStorage.requestAsset("characters", "dante")
                statsOk = type(stats) == "table" and #stats >= 4
        end)
        report(
                "characters.dante (stats: offset/walk/jump/run)",
                statsOk,
                "mismo archivo: StarterGui/client/dataStorage.luau version S41."
        )

        -- A.4: animaciones
        local animsOk = false
        pcall(function()
                local anims = dataStorage.requestAsset("animations", "dante")
                animsOk = type(anims) == "table" and anims.idle ~= nil
        end)
        report(
                "animations.dante (idle/walk/run/jump/fall...)",
                animsOk,
                "mismo archivo: StarterGui/client/dataStorage.luau version S41."
        )

        -- A.5: iconos
        local iconsOk = false
        pcall(function()
                local icons = dataStorage.requestAsset("characterIcons", "dante")
                iconsOk = type(icons) == "table" and #icons >= 1
        end)
        report(
                "characterIcons.dante (icono de la lista de jugadores)",
                iconsOk,
                "mismo archivo: StarterGui/client/dataStorage.luau version S41."
        )

        -- resumen
        if failures == 0 then
                print(PREFIX .. " TODO LISTO en el CLIENTE: Dante integrado. Si no aparece en el carrusel, revisa la consola del SERVIDOR.")
        else
                warn(PREFIX .. " " .. tostring(failures) .. " punto(s) fallido(s): Dante NO va a aparecer/moverse bien hasta arreglarlos.")
        end

        -- B.0: ¿esta el servidor actualizado? (el DanteDebug.server S41 deja marca)
        task.delay(7, function()
                local ReplicatedStorage = game:GetService("ReplicatedStorage")
                local serverMark = ReplicatedStorage:GetAttribute("DanteDebugS41")
                if serverMark then
                        print(PREFIX .. " servidor: DanteDebug.server S41 detectado (monitor de servidor activo).")
                else
                        warn(PREFIX .. " no se puede confirmar la version del SERVIDOR (falta la marca de DanteDebug.server S41).")
                        warn(PREFIX .. "   Asegurate de pegar TAMBIEN: Server/game/morphs.server.luau (S40/S41) y Server/game/misc/DanteDebug.server.luau (S41).")
                        warn(PREFIX .. "   Sin el morphs nuevo, elegir a Dante en el carrusel no hara nada (el servidor lo ignora en silencio).")
                end
        end)
end)

-- -------------------------------------------- errores de seleccion (servidor) --
-- El morphs.server nuevo rechaza la seleccion de Dante y deja un StringValue
-- "selectionError" con el codigo del problema; aqui lo traducimos.
local SELECTION_ERROR_HELP = {
        ["dante-rig-missing"] = "El servidor NO encontro el rig R15 de Dante. Debe existir en Workspace.characters un Model llamado 'Dante' (o 'dante') con Humanoid dentro (o un contenedor 'Dante' con un hijo 'StarterCharacter' que sea el rig). Recuerda: morphs.server mueve Workspace.characters a ServerStorage al arrancar; el nombre debe quedar EXACTO.",
        -- [THE KIT · S74] mismo trato para el rig propio de The Kit (no es R15, pero usa el mismo bypass)
        ["thekit-rig-missing"] = "El servidor NO encontro el rig de The Kit. Debe existir en Workspace.characters un Model llamado 'thekit' (o 'The Kit') con Humanoid dentro (o un contenedor 'The Kit' con un hijo 'StarterCharacter' que sea el rig). Recuerda: morphs.server mueve Workspace.characters a ServerStorage al arrancar; el nombre debe quedar EXACTO.",
        ["thekit-rig-broken"] = "El servidor encontro el rig de The Kit pero le falta el HumanoidRootPart o el Humanoid. Revisa que el modelo este completo.",
}

local function hookCharacter(character)
        character.ChildAdded:Connect(function(child)
                if child.Name == "selectionError" and child:IsA("StringValue") then
                        local code = child.Value
                        local help = SELECTION_ERROR_HELP[code]
                        warn(PREFIX .. " el SERVIDOR rechazo la seleccion de Dante / The Kit (" .. code .. ").")
                        warn(PREFIX .. " " .. (help or "Codigo desconocido: revisa la consola del servidor para mas detalle."))
                end
        end)
end

if LocalPlayer.Character then
        hookCharacter(LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(hookCharacter)
