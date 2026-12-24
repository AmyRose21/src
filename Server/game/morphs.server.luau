local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local settingsDisplay = ReplicatedStorage:WaitForChild("settingsDisplay")
local dummies = ReplicatedStorage:WaitForChild("dummies")
local globalFolder = ServerScriptService:FindFirstChild("global")
local signalsFolder = globalFolder:WaitForChild("signals")
local displayPlayers = ReplicatedStorage:WaitForChild("displayPlayers")
local displayStatsService = ReplicatedStorage:WaitForChild("displayStats")
local assetsFolder = ServerStorage:FindFirstChild("assets")
local selectionDummies = dummies:WaitForChild("selection")
local remotes = ReplicatedStorage:WaitForChild("remotes")
local serverScript = ServerScriptService:FindFirstChild("game")
local gamemodeValue = settingsDisplay:FindFirstChild("gamemode")
local gameMessage = settingsDisplay:WaitForChild("message")
local roundEnded = signalsFolder:WaitForChild("roundEnded")

if workspace:FindFirstChild("characters") then
        workspace.characters.Parent = ServerStorage
end

local charactersServer = ServerStorage:FindFirstChild("characters")
local amySkinsFolder = ServerStorage:FindFirstChild("skins") and ServerStorage.skins:FindFirstChild("amy")
local shadySkinsFolder = ServerStorage:FindFirstChild("skins") and ServerStorage.skins:FindFirstChild("shadow")
local sallySkinsFolder = ServerStorage:FindFirstChild("skins") and ServerStorage.skins:FindFirstChild("sally")
local sonicSkinsFolder = ServerStorage:FindFirstChild("skins") and ServerStorage.skins:FindFirstChild("sonic")
local rougeSkinsFolder = ServerStorage:FindFirstChild("skins") and ServerStorage.skins:FindFirstChild("rouge")
local replication = require(serverScript:FindFirstChild("replication"))
local isStudio = RunService:IsStudio()
local morphsRemote = remotes:WaitForChild("morphs")

-- [NUEVO: PUENTE PURSUITCORE - SESION 14: diagnostico en vivo] ================
-- Carga el puente desde Server/game/misc/pursuitBridge en DOS formatos:
--   1) ModuleScript UNICO "pursuitBridge" (edicion Sesion 13, recomendado)
--   2) Carpeta "pursuitBridge" con los 7 ModuleScripts (sesiones 10-12)
-- La Sesion 13 imprimia el motivo exacto UNA sola vez al arrancar; si el
-- usuario no lo encontraba entre cientos de lineas, al elegir a Dante solo
-- veia "revisa los mensajes del arranque" (= "el error exacto no me sale").
-- La Sesion 14 agrega dos cosas:
--   a) RESUMEN DE ARRANQUE al final del bloque: la ultima linea del arranque,
--      imposible de perder entre el ruido de la consola.
--   b) Diagnostico EN VIVO al elegir a Dante: re-escaneo de game/misc +
--      reintento de require -> el motivo EXACTO aparece EN el momento del
--      fallo, al final de la consola, donde el usuario esta mirando.
-- Si no hay puente, pursuitBridge queda nil y el juego se comporta como
-- antes (rollback = borrar este bloque).
local pursuitBridge = nil
-- [SESION 14] Estado del arranque para responder "por que no cargo" con el
-- motivo EXACTO justo cuando el usuario lo necesita (al elegir a Dante).
local pursuitBridgeReason: string? = nil
local pursuitBridgeFix: string? = nil
local function bridgeOk(result: any): boolean
        return type(result) == "table"
                and type(result.character) == "table" and type(result.host) == "table"
                and type(result.health) == "table" and type(result.standard) == "table"
end
-- Razon legible cuando require devuelve algo con la forma equivocada (la
-- Sesion 13 mostraba "table: 0x..." que no le decia nada a nadie).
local function bridgeWhy(result: any): string
        if type(result) ~= "table" then
                return "require devolvio " .. type(result) .. " (se esperaba una table)"
        end
        for _, key in ipairs({ "character", "host", "health", "standard" }) do
                if type(result[key]) ~= "table" then
                        return "el modulo devolvio una table sin ." .. key .. " (ahi el valor es de tipo " .. type(result[key]) .. ")"
                end
        end
        return "la forma de la table no es la esperada"
end
-- [SESION 14] Diagnostico EN VIVO: re-escanea game/misc, reintenta el
-- require y devuelve un reporte linea por linea. Se llama al elegir a Dante
-- cuando el puente no cargo: el motivo EXACTO aparece en ese instante, al
-- final de la consola (no hay que revolver los mensajes del arranque).
local function livePursuitDiagnosis()
        local lines = {}
        local function add(text)
                table.insert(lines, text)
        end
        add("============================================================")
        add("PUENTE PURSUITCORE - DIAGNOSTICO EN VIVO (re-escaneo en este instante):")
        local miscFolder = serverScript and serverScript:FindFirstChild("misc")
        if not miscFolder then
                add("1. ServerScriptService/game/misc NO existe: el puente no tiene donde instalarse.")
                add("ARREGLO: crea la carpeta 'misc' dentro de ServerScriptService/game; el puente va ahi dentro.")
                add("============================================================")
                return lines
        end
        add("1. ServerScriptService/game/misc existe: SI")
        local encontrados = {}
        for _, child in ipairs(miscFolder:GetChildren()) do
                if string.find(string.lower(child.Name), "pursuit", 1, true) then
                        table.insert(encontrados, "   - se llama \"" .. child.Name .. "\" y es un " .. child.ClassName)
                end
        end
        if #encontrados == 0 then
                add("2. Dentro de misc NO hay NINGUN objeto con 'pursuit' en el nombre: el ModuleScript no se creo, o quedo en otra carpeta.")
        else
                add("2. Dentro de misc hay estos objetos con 'pursuit' en el nombre:")
                for _, encontrado in ipairs(encontrados) do
                        add(encontrado)
                end
        end
        local bridgeModule = nil
        for _, child in ipairs(miscFolder:GetChildren()) do
                if string.lower(child.Name) == "pursuitbridge" and child:IsA("ModuleScript") then
                        bridgeModule = child
                        break
                end
        end
        if not bridgeModule then
                add("3. No hay ningun ModuleScript llamado 'pursuitBridge' DIRECTO en misc. Mira la lista del punto 2: quizas se creo como Script (verde) en vez de ModuleScript, con otro nombre, o dentro de otra carpeta.")
                add("ARREGLO: clic derecho en misc -> Insert Object -> ModuleScript -> renombrarlo EXACTAMENTE 'pursuitBridge' -> pegar TODO el contenido de pursuitBridge.luau.")
        else
                local sourceChars = -1
                pcall(function()
                        sourceChars = #bridgeModule.Source
                end)
                if sourceChars >= 0 then
                        add("3. El ModuleScript 'pursuitBridge' existe y tiene " .. tostring(sourceChars) .. " caracteres de codigo (0 = vacio; en partida publicada Source no se puede leer, proba en Studio).")
                else
                        add("3. El ModuleScript 'pursuitBridge' existe (no se pudo leer cuantos caracteres tiene).")
                end
                local ok, result = pcall(function()
                        return require(bridgeModule)
                end)
                if ok and bridgeOk(result) then
                        add("4. require(pursuitBridge): EXITOSO y con la forma correcta. Si dante aun no se selecciona, el problema ya NO es el puente: mira el modelo 'Dante' en ServerStorage.characters.")
                elseif ok then
                        add("4. require(pursuitBridge): devolvio una table pero " .. bridgeWhy(result) .. ".")
                        add("ARREGLO: reemplaza el contenido del ModuleScript con el archivo pursuitBridge.luau COMPLETO (un solo pegado).")
                else
                        add("4. require(pursuitBridge): ERROR EXACTO -> " .. tostring(result))
                        add("ARREGLO: ese error de arriba es la causa (casi siempre un pegado vacio o cortado a la mitad). Reemplaza el contenido con el archivo COMPLETO y guarda (Ctrl+S).")
                end
        end
        if pursuitBridgeReason then
                add("5. Lo que dio el servidor AL ARRANCAR: " .. pursuitBridgeReason)
        end
        if pursuitBridgeFix then
                add("ARREGLO: " .. pursuitBridgeFix)
        end
        add("============================================================")
        return lines
end
-- [FIX SESION 20c] La declaracion de PURSUITCORE_NAMES vivia mas abajo,
-- DESPUES de los bloques de carga del puente que la indexaban ANTES de que
-- existiera -> "attempt to index nil with 'dante'" (linea 189 en vivo) y la
-- extension del registro se perdia en silencio dentro del pcall. Declarada
-- ANTES de todo uso: los 3 bloques de carga de abajo la llenan sin errores.
local PURSUITCORE_NAMES = { dante = true }
do
        local miscFolder = serverScript and serverScript:FindFirstChild("misc")
        if not miscFolder then
                pursuitBridgeReason = "ServerScriptService/game/misc no existe"
                pursuitBridgeFix = "crea la carpeta 'misc' dentro de ServerScriptService/game; el puente (y el resto de misc) van ahi."
                warn("[PursuitCore] No existe ServerScriptService/game/misc: el puente no puede instalarse ahi y Dante NO podra seleccionarse.")
        else
                -- Puede haber ModuleScript nuevo Y carpeta vieja a la vez: gana el
                -- ModuleScript (edicion unica) y se avisa para borrar la carpeta.
                local bridgeModule, bridgeFolder, otherBridge = nil, nil, nil
                for _, child in ipairs(miscFolder:GetChildren()) do
                        if string.lower(child.Name) == "pursuitbridge" then
                                if child:IsA("ModuleScript") and not bridgeModule then
                                        bridgeModule = child
                                elseif child:IsA("Folder") and not bridgeFolder then
                                        bridgeFolder = child
                                elseif not otherBridge then
                                        otherBridge = child
                                end
                        end
                end
                if bridgeModule and bridgeFolder then
                        print("[PursuitCore] Hay un ModuleScript Y una carpeta llamados pursuitBridge: se usa el ModuleScript (edicion unica). Puedes borrar la carpeta vieja.")
                end
                if bridgeModule then
                        local ok, result = pcall(function()
                                return require(bridgeModule)
                        end)
                        if ok and bridgeOk(result) then
                                pursuitBridge = result
                                print("[PursuitCore] pursuitBridge cargado (ModuleScript unico, Sesion 13): Dante disponible.")
                                -- [SESION 20 — MUNDO B] Registro central: si al lado del
                                -- ModuleScript unico esta la carpeta con pursuitWorld, usarlo.
                                do
                                        local worldModule = miscFolder:FindFirstChild("pursuitBridge")
                                        if worldModule and worldModule:IsA("Folder") then
                                                local w = worldModule:FindFirstChild("pursuitWorld")
                                                if w and w:IsA("ModuleScript") then
                                                        local okw, worldTable = pcall(function() return require(w) end)
                                                        if okw and type(worldTable) == "table" and worldTable.REGISTRY then
                                                                for name, entry in pairs(worldTable.REGISTRY) do
                                                                        if entry == nil or entry.membership ~= false then
                                                                                PURSUITCORE_NAMES[name] = true
                                                                        end
                                                                end
                                                        end
                                                end
                                        end
                                end
                        else
                                if ok then
                                        pursuitBridgeReason = "el ModuleScript cargo pero " .. bridgeWhy(result)
                                else
                                        pursuitBridgeReason = "el ModuleScript fallo al cargar: " .. tostring(result)
                                end
                                pursuitBridgeFix = "reemplaza el contenido del ModuleScript 'pursuitBridge' con el pursuitBridge.luau COMPLETO (quedo vacio o cortado al pegarlo)."
                                warn("[PursuitCore] El ModuleScript pursuitBridge EXISTE pero no cargo: " .. tostring(result) .. ". Quedo vacio o truncado al pegarlo? Reemplaza su contenido con el archivo COMPLETO Server/game/misc/pursuitBridge.luau.")
                        end
                elseif bridgeFolder then
                        -- FindFirstChild es case-sensitive: escaneo manual minuscula/
                        -- mayuscula para que "PursuitCharacter" tambien cuente.
                        local EXPECTED = { "pursuitCharacter", "pursuitHost", "healthBridge", "pursuitStandard", "statsProvider", "faceBridge", "rigAdapter" }
                        local found = {}
                        local problems = {}
                        for _, moduleName in ipairs(EXPECTED) do
                                local child = nil
                                for _, c in ipairs(bridgeFolder:GetChildren()) do
                                        if string.lower(c.Name) == string.lower(moduleName) then
                                                child = c
                                                break
                                        end
                                end
                                found[moduleName] = child
                                if not child then
                                        table.insert(problems, "'" .. moduleName .. "' falta")
                                elseif not child:IsA("ModuleScript") then
                                        table.insert(problems, "'" .. moduleName .. "' es " .. child.ClassName .. " (debe ser ModuleScript)")
                                end
                        end
                        if #problems > 0 then
                                pursuitBridgeReason = "la carpeta de 7 modulos esta incompleta: " .. table.concat(problems, "; ")
                                pursuitBridgeFix = "borra la carpeta y crea UN ModuleScript 'pursuitBridge' en game/misc con TODO el contenido de pursuitBridge.luau (Sesion 13)."
                                warn("[PursuitCore] La CARPETA pursuitBridge esta incompleta: " .. table.concat(problems, "; ") .. ". Recomendado (Sesion 13): borra la carpeta y crea UN ModuleScript 'pursuitBridge' en game/misc con el contenido de pursuitBridge.luau (un solo pegado).")
                        else
                                local ok, result = pcall(function()
                                        return {
                                                character = require(found.pursuitCharacter),
                                                host = require(found.pursuitHost),
                                                health = require(found.healthBridge),
                                                standard = require(found.pursuitStandard),
                                        }
                                end)
                                if ok and bridgeOk(result) then
                                        pursuitBridge = result
                                        print("[PursuitCore] pursuitBridge cargado (carpeta de 7 modulos): Dante disponible.")
                                        -- [SESION 20 — MUNDO B] Con la carpeta presente tambien
                                        -- puede estar pursuitWorld: mismo registro central.
                                        do
                                                -- Buscar la CARPETA pursuitBridge (no el ModuleScript
                                                -- unico: si ambos existen, FindFirstChild puede traer
                                                -- el modulo, que no tiene a pursuitWorld de hijo).
                                                local bridgeAsFolder = nil
                                                for _, c in ipairs(miscFolder:GetChildren()) do
                                                        if c:IsA("Folder") and string.lower(c.Name) == "pursuitbridge" then
                                                                bridgeAsFolder = c
                                                                break
                                                        end
                                                end
                                                local worldModule = bridgeAsFolder
                                                if worldModule and worldModule:IsA("Folder") then
                                                        local w = worldModule:FindFirstChild("pursuitWorld")
                                                        if w and w:IsA("ModuleScript") then
                                                                local okw, worldTable = pcall(function() return require(w) end)
                                                                if okw and type(worldTable) == "table" and worldTable.REGISTRY then
                                                                        for name, entry in pairs(worldTable.REGISTRY) do
                                                                                if entry == nil or entry.membership ~= false then
                                                                                        PURSUITCORE_NAMES[name] = true
                                                                                end
                                                                        end
                                                                end
                                                        end
                                                end
                                        end
                                else
                                        pursuitBridgeReason = "la carpeta tiene los 7 modulos pero uno fallo al cargar: " .. tostring(result)
                                        pursuitBridgeFix = "borra la carpeta y crea UN ModuleScript 'pursuitBridge' en game/misc con TODO el contenido de pursuitBridge.luau (Sesion 13)."
                                        warn("[PursuitCore] La carpeta pursuitBridge tiene los 7 modulos pero uno fallo al cargar: " .. tostring(result) .. ". Algo quedo vacio o truncado al pegarlo. Recomendado (Sesion 13): carpeta fuera, UN ModuleScript 'pursuitBridge' con el contenido de pursuitBridge.luau.")
                                end
                        end
                elseif otherBridge then
                        pursuitBridgeReason = "game/misc tiene 'pursuitBridge' pero es un " .. otherBridge.ClassName .. " (no un ModuleScript)"
                        pursuitBridgeFix = "elimina ese objeto y crea UN ModuleScript llamado 'pursuitBridge' (clic derecho en misc -> Insert Object -> ModuleScript)."
                        warn("[PursuitCore] game/misc tiene 'pursuitBridge' pero es un " .. otherBridge.ClassName .. "; debe ser UN ModuleScript (edicion Sesion 13) o una carpeta con los 7 ModuleScripts. Dante NO podra elegirse hasta corregirlo.")
                else
                        pursuitBridgeReason = "game/misc no tiene ningun 'pursuitBridge' (ni ModuleScript ni carpeta)"
                        pursuitBridgeFix = "clic derecho en game/misc -> Insert Object -> ModuleScript -> renombrar EXACTAMENTE 'pursuitBridge' -> pegar TODO el contenido de pursuitBridge.luau."
                        warn("[PursuitCore] Server/game/misc NO tiene pursuitBridge (ni ModuleScript ni carpeta). Dante aparece en la lista pero NO podra elegirse. Instala: UN ModuleScript llamado 'pursuitBridge' dentro de game/misc con TODO el contenido de pursuitBridge.luau (Sesion 13).")
                end
        end
        -- [SESION 14] RESUMEN final del arranque: si fallo, esta es la ULTIMA
        -- linea del bloque y la mas facil de encontrar. Si cargo, arriba ya
        -- se imprimio la linea de exito correspondiente.
        if not pursuitBridge then
                warn("[PursuitCore] RESUMEN DE ARRANQUE: el puente NO cargo. MOTIVO EXACTO: " .. tostring(pursuitBridgeReason) .. ". ARREGLO: " .. tostring(pursuitBridgeFix))
        end
end
-- ========================================================================

local characterNames = {
        "sonicexe", "kolossos", "tailsdoll",
        "tails", "knuckles", "eggman", "amy",
        "cream", "sally", "shadow", "rouge",
        "metalsonic", "silver", "blaze", "sallytrue", "sonic", "vanilla", "amylegacy", "amyrosefrontier", "fiona", "maria", "whisper", "tangle", "amyspectr", "sallyspect", "lilac",
        "dante" -- [NUEVO: PERSONAJES DE PURSUITCORE] Dante (rig R15 nativo)
}

-- [SESION 20 — MUNDO B] "Dos mundos, un server": la fuente de verdad de la
-- membresia del mundo B (PursuitCore) es pursuitWorld.REGISTRY. El set
-- PURSUITCORE_NAMES ya esta declarado ARRIBA (antes de los bloques de
-- carga del puente); este bloque lo extiende con el registro central:
-- agregar un personaje en pursuitWorld = morphs lo acepta solo.
do
        -- [SESION 20b] Orden de lectura del registro central: la copia de
        -- ReplicatedStorage primero (el host la publica ahi), despues la
        -- carpeta del puente. require(nil) no es error: pcall lo atrapa.
        local okw, worldModule = pcall(function()
                local rs = game:GetService("ReplicatedStorage")
                local w = rs:FindFirstChild("pursuitWorld")
                if w and w:IsA("ModuleScript") then return require(w) end
                local sss = game:GetService("ServerScriptService")
                local gameFolder = sss:FindFirstChild("game")
                if not gameFolder then return nil end
                local misc = gameFolder:FindFirstChild("misc")
                if not misc then return nil end
                local bridgeFolder = misc:FindFirstChild("pursuitBridge")
                if bridgeFolder and bridgeFolder:IsA("Folder") then
                        local w2 = bridgeFolder:FindFirstChild("pursuitWorld")
                        if w2 and w2:IsA("ModuleScript") then return require(w2) end
                end
                return nil
        end)
        if okw and worldModule and worldModule.REGISTRY then
                for name, entry in pairs(worldModule.REGISTRY) do
                        if entry == nil or entry.membership ~= false then
                                PURSUITCORE_NAMES[name] = true
                        end
                end
        end
end

local partsToHide = { "Head", "Torso", "HumanoidRootPart", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }
local selectionTimer = settingsDisplay:WaitForChild("selectionTimer")
local takenCharacters = {}

local function createDisplayFolder(player: any, characterName: string): ()
        if displayPlayers:FindFirstChild(player.Name) then
                return
        end
        local displayPlayer = Instance.new("Folder")
        displayPlayer.Name = player.Name
        displayPlayer.Parent = displayPlayers

        local cooldowns = Instance.new("Folder")
        cooldowns.Name = "cooldowns"
        cooldowns.Parent = displayPlayer

        local statFolder = Instance.new("Folder")
        statFolder.Name = "stats"
        statFolder.Parent = displayPlayer

        local characterVal = Instance.new("StringValue")
        characterVal.Name = "character"
        characterVal.Parent = statFolder
        characterVal.Value = "N\\A"

        local damage = Instance.new("NumberValue")
        damage.Name = "damage"
        damage.Parent = statFolder
        damage.Value = 0

        local dangerTime = Instance.new("NumberValue")
        dangerTime.Name = "dangerTime"
        dangerTime.Parent = statFolder
        dangerTime.Value = 0

        local revives = Instance.new("NumberValue")
        revives.Name = "revives"
        revives.Parent = statFolder
        revives.Value = 0

        local timeSurvived = Instance.new("NumberValue")
        timeSurvived.Name = "timeSurvived"
        timeSurvived.Parent = statFolder
        timeSurvived.Value = 0

        local wounds = Instance.new("Folder")
        wounds.Name = "wounds"
        wounds.Parent = displayPlayer

        local exeHits = Instance.new("NumberValue")
        exeHits.Name = "exeHits"
        exeHits.Parent = wounds
        exeHits.Value = 0

        local minionHits = Instance.new("NumberValue")
        minionHits.Name = "minionHits"
        minionHits.Parent = wounds
        minionHits.Value = 0

        local blood = Instance.new("NumberValue")
        blood.Name = "blood"
        blood.Parent = displayPlayer
        blood.Value = 0

        local health = Instance.new("NumberValue")
        health.Name = "health"
        health.Parent = displayPlayer

        if characterName == "sonicexe" then
                health.Value = 850
        elseif characterName == "kolossos" then
                health.Value = 1000
        elseif characterName == "tailsdoll" then
                health.Value = 800
        elseif characterName == "metalsonic" then
                health.Value = 150
        elseif characterName == "sallytrue" then
                health.Value = 250
        else
                health.Value = 100
        end

        if gamemodeValue.Value == "doubleTrouble" and not (characterName == "sonicexe" or characterName == "kolossos" or characterName == "tailsdoll") then
                health.Value += 65
        end

        health:SetAttribute("maxHealth", health.Value)

        if characterName == "sonicexe" or characterName == "kolossos" or characterName == "tailsdoll" then
                if isStudio then
                        if not player.Character:HasTag("exe") then
                                player.Character:AddTag("exe")
                        end
                end
        else
                if isStudio then
                        player.Character:AddTag("canHit")
                        player.Character:AddTag("canGrab")
                        player.Character:AddTag("in-game")
                end
        end
        health:SetAttribute("temporalHealth", 0)
end

local function hidePlayerParts(characterModel: any): ()
        for _, partName in ipairs(partsToHide) do
                local part = characterModel:FindFirstChild(partName, true)
                if part and part:IsA("BasePart") then
                        part.Transparency = 1
                end
        end
end

morphsRemote.OnServerEvent:Connect(function(player: Player | any, characterName: string): ()
        if not player or not player.Parent then
                return
        end
        local currentCharacter = player.Character
        if not currentCharacter then return end
        local humanoidRootPart = currentCharacter:FindFirstChild("HumanoidRootPart")
        if not humanoidRootPart then
                return
        end

        local isAmyPrimeForceSelect = (player.Name == "AmyRose_Dm0" and characterName == "amyrosefrontier")
        local isSallyForceSelect = (player.Name == "Galletita_rrellena" and characterName == "sally")
        local isSonicForceSelect = (player.Name == "SonicTheHedgehog_Dm0" and characterName == "sonic")
        local isRougeForceSelect = (player.Name == "AmigaRoblox1234" and characterName == "rouge") or (player.Name == "AmyRose_Dm0" and characterName == "rouge")
        local isForceSelect = isAmyPrimeForceSelect or isSallyForceSelect or isSonicForceSelect or isRougeForceSelect

        if isForceSelect and currentCharacter:HasTag("morphed") then
                print("[MORPHS] Force Select detectado para " .. player.Name .. ". Reseteando estado.")
                for _, name in ipairs(characterNames) do
                        if currentCharacter:HasTag(name) then
                                currentCharacter:RemoveTag(name)
                        end
                end
                currentCharacter:RemoveTag("morphed")
                for char, owner in pairs(takenCharacters) do
                        if owner == player then
                                takenCharacters[char] = nil
                                break
                        end
                end
        end

        local humanoid = currentCharacter:FindFirstChild("Humanoid")
        if not humanoid then
                return
        end

        local isValidGameCharacter = false
        for _, nameInList in ipairs(characterNames) do
                if nameInList == characterName then
                        isValidGameCharacter = true
                        break
                end
        end
        if not isValidGameCharacter then
                return
        end

        if characterName == "amyrosefrontier" and player.Name ~= "AmyRose_Dm0" then
                warn("[SECURITY] 🛡️ El jugador " .. player.Name .. " intentó usar un exploit para transformarse en Amy Prime.")
                return
        end

        local found = false
        for _, tagName in pairs(characterNames) do
                if currentCharacter:HasTag(tagName) then
                        found = true
                        break
                end
        end

        local alreadyMorphed = found or currentCharacter:HasTag("morphed")
        if alreadyMorphed then
                return
        end

        if selectionTimer.Value <= 1 then
                return
        end

        if not isStudio then
                if table.find({ "sonicexe", "kolossos", "tailsdoll" }, characterName) then
                        if not currentCharacter:HasTag("exe") then
                                return
                        end
                end
        end

        if not isForceSelect then
                if takenCharacters[characterName] and takenCharacters[characterName] ~= player then
                        return
                end
        end

        -- [SESION 17] Si este character venia jugando un PursuitCore (Dante) y
        -- ahora selecciona un personaje TD, quitar el tag "pursuitcore": si
        -- queda pegado, el RigConverter aplicaria prepareProxy en vez del
        -- estabilizador TD y el piso de velocidad del cliente seguiria activo
        -- para un personaje TD. (Si vuelve a elegir a Dante, attach lo re-agrega.)
        if currentCharacter:HasTag("pursuitcore") and not PURSUITCORE_NAMES[characterName] then
                currentCharacter:RemoveTag("pursuitcore")
        end

        local selectionDummy = charactersServer:FindFirstChild(characterName)
        -- [NUEVO: PUENTE PURSUITCORE] Resolucion case-insensitive: el modelo puede
        -- llamarse "Dante" mientras el sistema pide "dante" (FindFirstChild es
        -- case-sensitive y el usuario nombra sus modelos como en el juego original).
        if not selectionDummy then
                for _, child in ipairs(charactersServer:GetChildren()) do
                        if string.lower(child.Name) == string.lower(characterName) then
                                selectionDummy = child
                                break
                        end
                end
        end

        -- [FIX SESION 12: PURSUITCORE] Resolucion robusta del modelo ===============
        -- Estructuras aceptadas en ServerStorage.characters (la carpeta que el juego
        -- mueve desde workspace.characters al iniciar):
        --   A) Contenedor "Dante" { FacialExpressions + StarterCharacter (rig) }
        --   B) HERMANOS: Folder "Dante" { FacialExpressions } + Model "Dante" (rig)
        --      <- la estructura real del usuario en Studio (causa del bug Sesion 12)
        --   C) Model "Dante" (rig) con FacialExpressions adentro.
        -- Con DOS hijos llamados igual, el resolver de arriba tomaba el Folder (sin
        -- rig) y el morph dejaba un fantasma: tags puestos, avatar oculto, sin cuerpo.
        -- Para PursuitCore el dummy TD NO se usa: se inyecta el RIG COMPLETO como
        -- hijo directo del avatar (lo suelda/configura pursuitCharacter.attach).
        local pursuitRigClone = nil
        local isPursuitChar = false
        if PURSUITCORE_NAMES[characterName] or (pursuitBridge and pursuitBridge.standard and pursuitBridge.standard.isPursuitName(characterName)) then
                if pursuitBridge and pursuitBridge.standard then
                        isPursuitChar = true
                        local parts = nil
                        pcall(function()
                                parts = pursuitBridge.standard.resolveParts(characterName)
                        end)
                        if parts and parts.rig then
                                pursuitRigClone = parts.rig:Clone()
                                selectionDummy = nil -- jamas tratar el rig PursuitCore como dummy TD
                        end
                else
                        -- [SESION 14] Motivo EXACTO aqui y ahora: diagnostico en vivo
                        -- (re-escaneo de game/misc + reintento de require).
                        for _, diagnosticoLinea in ipairs(livePursuitDiagnosis()) do
                                warn("[PursuitCore] " .. diagnosticoLinea)
                        end
                        warn("[PursuitCore] " .. tostring(characterName) .. " no se selecciono: el puente NO cargo. El motivo EXACTO esta en el bloque de arriba.")
                        local selectionError = Instance.new("StringValue")
                        selectionError.Name = "selectionError"
                        selectionError.Value = "pursuit-bridge-missing: " .. tostring(pursuitBridgeReason)
                        selectionError.Parent = currentCharacter
                        game:GetService("Debris"):AddItem(selectionError, 2)
                        return
                end
        end
        if isPursuitChar and not pursuitRigClone then
                warn("[PursuitCore] No se encontro el rig de " .. tostring(characterName) .. " en ServerStorage.characters. Estructuras validas: (A) contenedor Dante { FacialExpressions + StarterCharacter }, (B) Folder Dante { FacialExpressions } + Model Dante (rig) como hermanos, (C) Model Dante (rig). Revisa nombre y ubicacion del modelo.")
                -- El cliente del TD restaura los botones al ver un hijo "selectionError"
                -- en el personaje (mecanismo nativo de seleccion del juego).
                local selectionError = Instance.new("StringValue")
                selectionError.Name = "selectionError"
                selectionError.Value = "pursuit-rig-missing"
                        selectionError.Parent = currentCharacter
                        game:GetService("Debris"):AddItem(selectionError, 2)
                        return
        end
        if characterName == "amyrosefrontier" and amySkinsFolder then
                local selectedSkin = player:GetAttribute("SelectedAmySkin")
                if selectedSkin then
                        local skinModel = amySkinsFolder:FindFirstChild(selectedSkin)
                        if skinModel then
                                selectionDummy = skinModel
                                print("[MORPHS] Cargando skin de Amy Frontier para " .. player.Name .. ": " .. selectedSkin)
                        end
                end
                if not selectionDummy then
                        selectionDummy = charactersServer:FindFirstChild("amyrosefrontier")
                end
        elseif characterName == "shadow" then
                if player.Name == "SophiaTH_Dm0" and shadySkinsFolder then
                        local selectedSkin = player:GetAttribute("SelectedShadySkin")
                        if selectedSkin then
                                local skinModel = shadySkinsFolder:FindFirstChild(selectedSkin)
                                if skinModel then
                                        selectionDummy = skinModel
                                        print("[MORPHS] Cargando skin de Shady para " .. player.Name .. ": " .. selectedSkin)
                                end
                        end
                end
        elseif characterName == "sonic" and sonicSkinsFolder then
                if player.Name == "SonicTheHedgehog_Dm0" then
                        local selectedSkin = player:GetAttribute("SelectedSonicSkin")
                        if selectedSkin then
                                local skinModel = sonicSkinsFolder:FindFirstChild(selectedSkin)
                                if skinModel then
                                        selectionDummy = skinModel
                                        print("[MORPHS] Cargando skin de Sonic para " .. player.Name .. ": " .. selectedSkin)
                                end
                        end
                end
        elseif characterName == "sally" and sallySkinsFolder then
                local selectedSkin = player:GetAttribute("SelectedSallySkin")
                if selectedSkin and selectedSkin ~= "sallyspect" then
                        local skinModel = sallySkinsFolder:FindFirstChild(selectedSkin)
                        if skinModel then
                                selectionDummy = skinModel
                                print("[MORPHS] Cargando skin de Sally para " .. player.Name .. ": " .. selectedSkin)
                        end
                end
        elseif characterName == "rouge" and rougeSkinsFolder then
                local selectedSkin = player:GetAttribute("SelectedRougeSkin")
                if selectedSkin then
                        local skinModel = rougeSkinsFolder:FindFirstChild(selectedSkin)
                        if skinModel then
                                selectionDummy = skinModel
                                print("[MORPHS] Cargando skin de Rouge para " .. player.Name .. ": " .. selectedSkin)
                        end
                end
        end

        if characterName == "tailsdoll" then
                local tailsDollSkinsFolder = ServerStorage:WaitForChild("skins"):FindFirstChild("tailsdoll")
                if tailsDollSkinsFolder then
                        local selectedSkin = player:GetAttribute("SelectedTailsDollSkin")
                        if selectedSkin then
                                local skinModel = tailsDollSkinsFolder:FindFirstChild(selectedSkin)
                                if skinModel then
                                        selectionDummy = skinModel
                                        print("[MORPHS] Cargando skin de Tails Doll para " .. player.Name .. ": " .. selectedSkin)
                                end
                        end
                end
        end

        if not selectionDummy and not pursuitRigClone then
                return
        end

        createDisplayFolder(player, characterName)
        local displayPlayerFolder = displayPlayers:FindFirstChild(player.Name)
        local statsFolder = displayPlayerFolder:FindFirstChild("stats")
        local characterValueHolder = statsFolder:FindFirstChild("character")

        local maxEvasion = 0
        if (characterName == "sally" or characterName == "sallytrue") and player:GetAttribute("GlobalSallyTrue") then
                maxEvasion = 200
        elseif (characterName == "amy" or characterName == "amyrosefrontier") and player:GetAttribute("GlobalAmyPrime") then
                maxEvasion = 200
        elseif characterName == "rouge" and player:GetAttribute("GlobalAmyPrime") then
                maxEvasion = 200
        elseif player:GetAttribute("GlobalSonicPrime") and (characterName == "sonic" or characterName == "shadow") then
                maxEvasion = 200
        elseif characterName == "sonic" then
                if player:GetAttribute("GlobalSallyTrue") or player:GetAttribute("GlobalAmyPrime") then
                        maxEvasion = 200
                else
                        maxEvasion = 50
                end
        end

        if maxEvasion > 0 then
                local evasion = displayPlayerFolder:FindFirstChild("evasionMeter")
                if not evasion then
                        evasion = Instance.new("NumberValue")
                        evasion.Name = "evasionMeter"
                        evasion.Parent = displayPlayerFolder
                end
                evasion.Value = maxEvasion
                evasion:SetAttribute("maxEvasion", maxEvasion)
        else
                local evasion = displayPlayerFolder:FindFirstChild("evasionMeter")
                if evasion then
                        evasion:Destroy()
                end
        end

        local newMorphedCharacter = nil
        if selectionDummy then
                newMorphedCharacter = selectionDummy:Clone()
        end
        if characterName == "amylegacy" then
                local tempHrp = newMorphedCharacter:FindFirstChild("HumanoidRootPart")
                if tempHrp then
                        local cWeld = tempHrp:FindFirstChild("Collision")
                        if cWeld then cWeld.Name = "collision" end
                        local mWeld = tempHrp:FindFirstChild("main_weld")
                        if mWeld then mWeld.Name = "main" end
                end
                local arm_1 = newMorphedCharacter:FindFirstChild("arm_1"); if arm_1 then arm_1.Name = "arm1" end
                local arm_2 = newMorphedCharacter:FindFirstChild("arm_2"); if arm_2 then arm_2.Name = "arm2" end
                local leg_1 = newMorphedCharacter:FindFirstChild("leg_1"); if leg_1 then leg_1.Name = "leg1" end
                local leg_2 = newMorphedCharacter:FindFirstChild("leg_2"); if leg_2 then leg_2.Name = "leg2" end
        end

        local mapsModule = require(game:GetService("ServerScriptService").game.maps)
        local currentMapInfo = mapsModule.get(false)
        local isOMMap = (currentMapInfo and currentMapInfo.category == "OM")
        -- [FIX SESION 12] PursuitCore: el rig NUNCA se escala (tamano nativo, fiel
        -- al juego de origen); el proxy ajusta su HipHeight x1.25 mas abajo.
        if isOMMap and newMorphedCharacter then
                if not newMorphedCharacter.PrimaryPart then
                        newMorphedCharacter.PrimaryPart = newMorphedCharacter:FindFirstChild("HumanoidRootPart")
                end
                newMorphedCharacter:ScaleTo(1.25)
        end

        local morphHumanoidRootPart = newMorphedCharacter and newMorphedCharacter:FindFirstChild("HumanoidRootPart") or nil

        -- [MIGRACIÓN MAESTRA DE JUNTAS Y MOTORES CUSTOM]
        -- Escanea y clona de forma segura todos los motores que unían al dummy de las partes estándar
        -- y los mueve hacia el cuerpo físico del jugador para que no se caiga al vacío por gravedad.
        local dummyTorso = newMorphedCharacter and newMorphedCharacter:FindFirstChild("Torso") or nil
        local realTorso = currentCharacter:FindFirstChild("Torso")

        local function migratePhysicalJoints(dummyPart, realPart)
                if not dummyPart or not realPart then return end
                for _, joint in ipairs(dummyPart:GetChildren()) do
                        if joint:IsA("Motor6D") or joint:IsA("Weld") or joint:IsA("WeldConstraint") then
                                local jName = string.lower(joint.Name)
                                -- Ignorar motores de Roblox R6 nativos para no romper las extremidades físicas básicas
                                if jName ~= "neck" and jName ~= "left shoulder" and jName ~= "right shoulder" and jName ~= "left hip" and jName ~= "right hip" and jName ~= "rootjoint" then
                                        joint.Part0 = realPart
                                        joint.Parent = realPart
                                end
                        end
                end
        end

        migratePhysicalJoints(morphHumanoidRootPart, humanoidRootPart)
        migratePhysicalJoints(dummyTorso, realTorso)

        local nametag = morphHumanoidRootPart and morphHumanoidRootPart:FindFirstChild("nametag")
        if nametag then
                nametag.Parent = humanoidRootPart
        end

        local characterHead = currentCharacter:FindFirstChild("Head")
        if characterHead then
                local faceDecal = characterHead:FindFirstChild("face")
                if faceDecal and faceDecal:IsA("Decal") then
                        faceDecal.Transparency = 1
                end
        end

        if pursuitRigClone then
                -- [FIX SESION 12: PURSUITCORE] El rig entra COMPLETO como hijo directo del
                -- avatar: sin renombres, sin migracion de juntas, sin escala. El attach lo
                -- posiciona, suelda (WeldConstraint) y configura (Humanoid, Hurtbox, caras).
                pursuitRigClone.Parent = currentCharacter
        else
                for _, child in pairs(newMorphedCharacter:GetChildren()) do
                        if child:IsA("Folder") or child:IsA("Configuration") or child:IsA("Model") then
                                child.Parent = currentCharacter
                        end
                end
        end

        hidePlayerParts(currentCharacter)
        player:ClearCharacterAppearance()
        currentCharacter:AddTag(characterName)
        currentCharacter:AddTag("morphed")
        characterValueHolder.Value = characterName

        if characterName == "shadow" then
                if player:GetAttribute("GlobalShady") then
                        currentCharacter:SetAttribute("IsShady", true)
                        replication.handleReplication(nil, "gamemodeMessage", "SHADY IS READY")
                end
        end
        if characterName == "sonic" then
                if player:GetAttribute("GlobalSonicPrime") then
                        currentCharacter:SetAttribute("IsSonicPrime", true)
                        replication.handleReplication(nil, "gamemodeMessage", "FRONTIERS SONIC IS READY")
                end
        end
        if characterName == "amyrosefrontier" then
                if player:GetAttribute("GlobalAmyPrime") then
                        currentCharacter:SetAttribute("IsAmyPrime", true)
                        replication.handleReplication(nil, "gamemodeMessage", "AMY ROSE FRONTIER IS READY")
                end
        end
        
        -- FIX: Asignar estatus de Amy Prime tanto a Frontier como a Spectr
        if characterName == "amyrosefrontier" or characterName == "amyspectr" then
                if player:GetAttribute("GlobalAmyPrime") then
                        currentCharacter:SetAttribute("IsAmyPrime", true)
                        replication.handleReplication(nil, "gamemodeMessage", string.upper(characterName) .. " IS READY")
                end
        end
        
        
        if characterName == "rouge" then
                if player:GetAttribute("GlobalAmyPrime") then
                        currentCharacter:SetAttribute("IsAmyPrime", true)
                        currentCharacter:SetAttribute("IsRougePrime", true)
                        currentCharacter:SetAttribute("DivaDoll", true)
                        replication.handleReplication(nil, "gamemodeMessage", "ROUGE DIVA DOLL IS READY")
                elseif player:GetAttribute("GlobalRougePrime") then
                        currentCharacter:SetAttribute("IsRougePrime", true)
                        replication.handleReplication(nil, "gamemodeMessage", "ROUGE THE BAT IS READY")
                end
        end
        if characterName == "sally" or characterName == "sallytrue" then
                if player:GetAttribute("GlobalSallyTrue") then
                        currentCharacter:SetAttribute("IsSallyTrue", true)
                        if not currentCharacter:HasTag("sallytrue") then
                                currentCharacter:AddTag("sallytrue")
                        end
                        replication.handleReplication(nil, "gamemodeMessage", "TRUE SALLY IS READY")
                end
        end

        local outlaikIsDumb = {
                ["tails"] = {
                        HipHeight = -0.25
                },
                ["eggman"] = {
                        HipHeight = 1
                },
                ["amy"] = {
                        HipHeight = -0.5
                },
                ["amylegacy"] = {
                        HipHeight = -0.5
                },
                ["amyrosefrontier"] = {
                        HipHeight = -0.5
                },
                ["cream"] = {
                        HipHeight = -0.3
                },
                ["vanilla"] = {
                        HipHeight = 1
                },
                ["shadow"] = {
                        HipHeight = -0.15
                },
                ["rouge"] = {
                        HipHeight = -0.15
                },
                ["fiona"] = {
                        HipHeight = -0.15
                },
                ["maria"] = {
                        HipHeight = -0.5
                },
                ["whisper"] = {
                        HipHeight = -0.15
                },
                ["tangle"] = {
                        HipHeight = -0.15
                },
                ["lilac"] = { HipHeight = -0.15 }, 
                ["dante"] = { HipHeight = 1.75 }, -- [NUEVO: PURSUITCORE] proxy del avatar (el rig anidado se conserva tal cual)
                ["amyspectr"] = {
                        HipHeight = 1.90
                },
                ["sallyspect"] = {
                        HipHeight = 1.90
                },
                ["metalsonic"] = {
                        HipHeight = -0.1
                },
                ["silver"] = {
                        HipHeight = -0.15
                },
                ["blaze"] = {
                        HipHeight = -0.15
                },
                ["kolossos"] = {
                        HipHeight = 0.95,
                        callback = function()
                                local torsoFolder = currentCharacter:FindFirstChild("torso")
                                if torsoFolder then
                                        local continueDummies = dummies:WaitForChild("continue")
                                        local kolossosDummy = continueDummies:FindFirstChild("kolossos")
                                        if kolossosDummy then
                                                local dummyTorsoFolder = kolossosDummy:FindFirstChild("torso")
                                                if dummyTorsoFolder then
                                                        local grabPartAsset = dummyTorsoFolder:FindFirstChild("grabPart")
                                                        local eggmanGrabPartAsset = dummyTorsoFolder:FindFirstChild("eggmanGrabPart")
                                                        local existingGrabPart = torsoFolder:FindFirstChild("grabPart")
                                                        if existingGrabPart then
                                                                existingGrabPart:Destroy()
                                                        end
                                                        local existingEggmanGrabPart = torsoFolder:FindFirstChild("eggmanGrabPart")
                                                        if existingEggmanGrabPart then
                                                                existingEggmanGrabPart:Destroy()
                                                        end
                                                        if grabPartAsset and eggmanGrabPartAsset then
                                                                local newGrabPart = grabPartAsset:Clone()
                                                                newGrabPart.Parent = torsoFolder
                                                                local newEggmanGrabPart = eggmanGrabPartAsset:Clone()
                                                                newEggmanGrabPart.Parent = torsoFolder

                                                                local newGrabMotor = Instance.new("Motor6D")
                                                                newGrabMotor.Name = "grabPart"
                                                                newGrabMotor.Part0 = humanoidRootPart
                                                                newGrabMotor.Part1 = newGrabPart
                                                                newGrabMotor.C0 = CFrame.new(0, 0, -2.2) * CFrame.Angles(math.rad(-90), 0, 0)
                                                                newGrabMotor.C1 = CFrame.new(0, 0, 0)
                                                                newGrabMotor.Enabled = true
                                                                newGrabMotor.Parent = humanoidRootPart

                                                                local newEggmanGrabMotor = Instance.new("Motor6D")
                                                                newEggmanGrabMotor.Name = "eggmanGrabPart"
                                                                newEggmanGrabMotor.Part0 = humanoidRootPart
                                                                newEggmanGrabMotor.Part1 = newEggmanGrabPart
                                                                newEggmanGrabMotor.C0 = CFrame.new(0, 0, 2.8) * CFrame.Angles(math.rad(-90), math.rad(-180), 0)
                                                                newEggmanGrabMotor.C1 = CFrame.new(0, 0, 0)
                                                                newEggmanGrabMotor.Enabled = true
                                                                newEggmanGrabMotor.Parent = humanoidRootPart
                                                        end
                                                end
                                        end
                                end
                        end,
                },
        }

        local dataShit = outlaikIsDumb[characterName]
        if dataShit ~= nil then
                if dataShit.HipHeight then
                        if isOMMap then
                                humanoid.HipHeight = dataShit.HipHeight * 1.25
                        else
                                humanoid.HipHeight = dataShit.HipHeight
                        end
                end
                if dataShit.callback ~= nil then
                        dataShit.callback()
                end
        end


        local torsoModelFolder = currentCharacter:FindFirstChild("torso")
        local actualTorsoPart = nil
        if torsoModelFolder then
                actualTorsoPart = torsoModelFolder:FindFirstChild("torso")
                if actualTorsoPart and not actualTorsoPart:IsA("BasePart") then
                        actualTorsoPart = nil
                end
        end

        if humanoidRootPart then
                local hitboxConfig = {
                        sonicexe = {
                                name = "spindashHitbox",
                                motorName = "spindashHitboxMotor",
                                part0Ref = actualTorsoPart,
                                alignWithRef = humanoidRootPart,
                                hitboxParentRef = torsoModelFolder
                        },
                        kolossos = {
                                name = "chargeHitbox",
                                motorName = "chargeHitboxMotor",
                                part0Ref = actualTorsoPart,
                                alignWithRef = actualTorsoPart,
                                hitboxParentRef = torsoModelFolder
                        },
                        amy = {
                                name = "hammerSpinHitbox",
                                motorName = "hammerSpinboxMotor",
                                part0Ref = humanoidRootPart,
                                alignWithRef = actualTorsoPart,
                                hitboxParentRef = torsoModelFolder
                        },
                        amylegacy = {
                                name = "hammerSpinHitbox",
                                motorName = "hammerSpinboxMotor",
                                part0Ref = humanoidRootPart,
                                alignWithRef = actualTorsoPart,
                                hitboxParentRef = torsoModelFolder
                        },
                        amyrosefrontier = {
                                name = "hammerSpinHitbox",
                                motorName = "hammerSpinboxMotor",
                                part0Ref = humanoidRootPart,
                                alignWithRef = actualTorsoPart,
                                hitboxParentRef = torsoModelFolder
                        },
                        amyspectr = {
                                name = "hammerSpinHitbox",
                                motorName = "hammerSpinboxMotor",
                                part0Ref = humanoidRootPart,
                                alignWithRef = actualTorsoPart,
                                hitboxParentRef = torsoModelFolder
                        },
                        lilac = { name = "homingAttackHitbox", motorName = "homingAttackMotor", part0Ref = actualTorsoPart, alignWithRef = actualTorsoPart, hitboxParentRef = torsoModelFolder }, 
                        
                        shadow = {
                                name = "homingAttackHitbox",
                                motorName = "homingAttackMotor",
                                part0Ref = actualTorsoPart,
                                alignWithRef = actualTorsoPart,
                                hitboxParentRef = torsoModelFolder
                        },
                        metalsonic = {
                                name = "pushHitbox",
                                motorName = "pushMotor",
                                part0Ref = actualTorsoPart,
                                alignWithRef = actualTorsoPart,
                                hitboxParentRef = torsoModelFolder
                        },
                        blaze = {
                                name = "fireTornadoHitbox",
                                motorName = "fireTornadoMotor",
                                part0Ref = actualTorsoPart,
                                alignWithRef = actualTorsoPart,
                                hitboxParentRef = torsoModelFolder
                        }
                }

                local config = hitboxConfig[characterName]
                if config then
                        if not config.part0Ref then
                                return
                        end
                        if not config.alignWithRef then
                                config.alignWithRef = config.part0Ref
                        end
                        if not config.hitboxParentRef then
                                config.hitboxParentRef = config.part0Ref
                        end

                        local clonedHitboxAsset = assetsFolder:FindFirstChild(config.name)
                        if clonedHitboxAsset then
                                local clonedHitbox = clonedHitboxAsset:Clone()
                                clonedHitbox.Parent = config.hitboxParentRef
                                clonedHitbox.CFrame = config.alignWithRef.CFrame

                                local clonedMotor = Instance.new("Motor6D")
                                clonedMotor.Name = config.motorName
                                clonedMotor.Part0 = config.part0Ref
                                clonedMotor.Part1 = clonedHitbox
                                clonedMotor.C0 = config.part0Ref.CFrame:ToObjectSpace(clonedHitbox.CFrame)
                                clonedMotor.C1 = CFrame.new()
                                clonedMotor.Parent = config.part0Ref
                        end
                end
        end

        if not currentCharacter:HasTag("exe") then
                currentCharacter:AddTag("alive")
        end

        for Index, Value: BasePart in currentCharacter:GetDescendants() do
                if Value:IsA('BasePart') then
                        Value.CollisionGroup = 'Player'
                        if Value.Name == "HumanoidRootPart" or string.find(string.lower(Value.Name), "leg") or Value.Name == "collision" then
                                Value.CustomPhysicalProperties = PhysicalProperties.new(
                                        0.7,
                                        2.0,
                                        0.0,
                                        100,
                                        1
                                )
                        end
                end
        end

        local playerGui = player:FindFirstChild("PlayerGui")
        local statsConfig = playerGui and playerGui:FindFirstChild("stats")
        if statsConfig then
                local jumpPowerVal = isOMMap and 75 or 60
                local jumpHeightVal = isOMMap and 10 or 8.5
                statsConfig:SetAttribute("jumpPower", jumpPowerVal)
                if humanoid then
                        humanoid.UseJumpPower = true
                        humanoid.JumpPower = jumpPowerVal
                        humanoid.JumpHeight = jumpHeightVal
                end
        end

        -- [NUEVO: PUENTE PURSUITCORE] ======================================
        -- 1) Para TODOS los morphs: espejo de vida (healthBridge) + valores
        --    LobbyGUI que los modulos PursuitCore copiados esperan leer en
        --    cualquier jugador que toquen. Para personajes TD puro esto es un
        --    no-op silencioso hasta que un movimiento PursuitCore los toca.
        -- 2) Para personajes del estandar PursuitCore (Dante y siguientes):
        --    attach completo del personaje (rig anclado, Stats, caras, host).
        if pursuitBridge then
                if pursuitBridge.host then
                        pursuitBridge.host.ensureLobbyGUI(player, characterName)
                end
                if pursuitBridge.health then
                        pursuitBridge.health.attach(player)
                end
                -- [FIX SESION 12] standard ya viene cargado en el bloque de carga superior;
                -- no se re-requiere aqui (WaitForChild infinito si la carpeta desaparece).
                if pursuitBridge.character and pursuitBridge.character.attach
                        and pursuitBridge.standard and pursuitBridge.standard.isPursuitName(characterName) then
                        pursuitBridge.character.attach(player, characterName)
                end
        end
        -- ==================================================================

        takenCharacters[characterName] = player
end)

roundEnded.Event:Connect(function()
        takenCharacters = {}
end)

Players.PlayerRemoving:Connect(function(player: Player): ()
        for charName, ownerPlayer in pairs(takenCharacters) do
                if ownerPlayer == player then
                        takenCharacters[charName] = nil
                        break
                end
        end
end)

local function handleCharacterDeathOrRemoval(playerInstance: Player, characterModel: Model, charNameKey: string): ()
        if takenCharacters[charNameKey] == playerInstance then
                takenCharacters[charNameKey] = nil
                local displayPlayer = displayPlayers:FindFirstChild(playerInstance.Name)
                if displayPlayer then
                        local statsFolder = displayPlayer:FindFirstChild("stats")
                        if statsFolder then
                                local characterValue = statsFolder:FindFirstChild("character")
                                if characterValue and characterValue.Value == charNameKey then
                                        characterValue.Value = "N\\A"
                                end
                        end
                end
        end
end

Players.PlayerAdded:Connect(function(player: Player): ()
        local cleanName = player.Name:gsub("%s+", "")
        if cleanName == "SonicTheHedgehog_Dm0" then
                player:SetAttribute("GlobalSonicPrime", true)
                task.spawn(function()
                        task.wait(4)
                        print("[JOIN] Sonic detectado. Asignando Prime Buff.")
                        replication.handleReplication(nil, "gamemodeMessage", "FRONTIERS SONIC HAS JOINED")
                end)
        end
        if cleanName == "SophiaTH_Dm0" or (isStudio and cleanName == "Player2") then
                player:SetAttribute("GlobalShady", true)
                task.spawn(function()
                        task.wait(4)
                        print("[JOIN] Sophia detectada. Asignando Shady Buff.")
                        replication.handleReplication(nil, "gamemodeMessage", "SHADY HAS JOINED")
                end)
        end
        if cleanName == "AmyRose_Dm0" or (isStudio and cleanName == "Player1") then
                player:SetAttribute("GlobalAmyPrime", true)
                task.spawn(function()
                        task.wait(4)
                        print("[JOIN] AmyRose detectada. Asignando Prime Buff.")
                        replication.handleReplication(nil, "gamemodeMessage", "AMY ROSE HAS JOINED")
                end)
        end
        if cleanName == "wxaa_flire" or (isStudio and cleanName == "Player3") then
                player:SetAttribute("GlobalRougePrime", true)
                task.spawn(function()
                        task.wait(4)
                        print("[JOIN] Rouge detectada. Asignando Rouge Prime Buff.")
                        replication.handleReplication(nil, "gamemodeMessage", "ROUGE PRIME HAS JOINED")
                end)
        end
        if cleanName == "Galletita_rrellena" or (isStudio and cleanName == "Player4") then
                player:SetAttribute("GlobalSallyTrue", true)
                task.spawn(function()
                        task.wait(4)
                        print("[JOIN] Galletita detectada. Asignando True Sally Buff.")
                        replication.handleReplication(nil, "gamemodeMessage", "TRUE SALLY HAS JOINED")
                end)
        end

        player.CharacterAdded:Connect(function(character: Model): ()
                local humanoid: any = character:WaitForChild("Humanoid", 10)
                if humanoid then
                        humanoid.Died:Connect(function(): ()
                                for charName, ownerPlayer in pairs(takenCharacters) do
                                        if ownerPlayer == player then
                                                handleCharacterDeathOrRemoval(player, character, charName)
                                                break
                                        end
                                end
                        end)
                end
        end)
end)
