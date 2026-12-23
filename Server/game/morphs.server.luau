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

-- [NUEVO: PUENTE PURSUITCORE — SESION 13: cargador diagnostico] =========
-- Carga el puente desde Server/game/misc/pursuitBridge en DOS formatos:
--   1) ModuleScript UNICO "pursuitBridge" (edicion Sesion 13, recomendado)
--   2) Carpeta "pursuitBridge" con los 7 ModuleScripts (sesiones 10-12)
-- Si algo falta o falla, imprime en consola EXACTAMENTE que paso. (La
-- Sesion 12 fallaba en silencio: el pcall se tragaba el error y solo se
-- veia un aviso generico al elegir a Dante, sin saber la causa.)
-- Si no hay puente, pursuitBridge queda nil y el juego se comporta como
-- antes (rollback = borrar este bloque).
local pursuitBridge = nil
do
        local function bridgeOk(result: any): boolean
                return type(result) == "table"
                        and type(result.character) == "table" and type(result.host) == "table"
                        and type(result.health) == "table" and type(result.standard) == "table"
        end
        local miscFolder = serverScript and serverScript:FindFirstChild("misc")
        if not miscFolder then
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
                        else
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
                                else
                                        warn("[PursuitCore] La carpeta pursuitBridge tiene los 7 modulos pero uno fallo al cargar: " .. tostring(result) .. ". Algo quedo vacio o truncado al pegarlo. Recomendado (Sesion 13): carpeta fuera, UN ModuleScript 'pursuitBridge' con el contenido de pursuitBridge.luau.")
                                end
                        end
                elseif otherBridge then
                        warn("[PursuitCore] game/misc tiene 'pursuitBridge' pero es un " .. otherBridge.ClassName .. "; debe ser UN ModuleScript (edicion Sesion 13) o una carpeta con los 7 ModuleScripts. Dante NO podra elegirse hasta corregirlo.")
                else
                        warn("[PursuitCore] Server/game/misc NO tiene pursuitBridge (ni ModuleScript ni carpeta). Dante aparece en la lista pero NO podra elegirse. Instala: UN ModuleScript llamado 'pursuitBridge' dentro de game/misc con TODO el contenido de pursuitBridge.luau (Sesion 13).")
                end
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

-- [FIX SESION 12: PURSUITCORE] Nombres SIEMPRE protegidos: si uno de estos
-- nombres se selecciona y el puente NO esta instalado, la seleccion se cancela
-- con feedback visible (antes: el morph quedaba a medias = jugador fantasma).
-- Mantener sincronizado con pursuitStandard.REGISTRY.
local PURSUITCORE_NAMES = { dante = true }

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
                        warn("[PursuitCore] " .. tostring(characterName) .. " no se selecciono: el puente NO cargo. Mira el mensaje [PursuitCore] que aparecio AL INICIAR el servidor (dice exactamente que falta o que fallo).")
                        local selectionError = Instance.new("StringValue")
                        selectionError.Name = "selectionError"
                        selectionError.Value = "pursuit-bridge-missing"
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