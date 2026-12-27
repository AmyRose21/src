local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService") -- [SESION 38c] hook post-stun del rig nativo (S21)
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

-- [SESION 38b · PURSUITCORE RETIRADO] ========================================
-- El loader del puente (sesiones 13-20) se ELIMINA por completo: sus archivos
-- fueron borrados por la limpieza S38 y, sin el, sus advertencias de arranque
-- ("el puente NO cargo", "Dante NO podra elegirse") quedaban obsoletas y
-- enganosas. Dante es un personaje nativo TD: el rig se resuelve DIRECTO en
-- ServerStorage.characters en el bloque [SESION 38 · DANTE NATIVO TD] del
-- manejador de morphs (mas abajo).
-- ============================================================================
-- [SESION 38b] La lista es FIJA: ya no hay puente ni pursuitWorld que la
-- rellenen en runtime. dante va directo: sin esta entrada, el bloque de
-- resolucion del rig es codigo muerto y Dante entra por el camino dummy TD
-- (cuerpo real oculto, ninguna parte visible movida = modelo INVISIBLE).
local PURSUITCORE_NAMES = { dante = true }
print("[MORPHS] PursuitCore retirado (limpieza S38): Dante nativo, rig directo desde ServerStorage.characters.")

local characterNames = {
        "sonicexe", "kolossos", "tailsdoll",
        "tails", "knuckles", "eggman", "amy",
        "cream", "sally", "shadow", "rouge",
        "metalsonic", "silver", "blaze", "sallytrue", "sonic", "vanilla", "amylegacy", "amyrosefrontier", "fiona", "maria", "whisper", "tangle", "amyspectr", "sallyspect", "lilac",
        "dante" -- [NUEVO: PERSONAJES DE PURSUITCORE] Dante (rig R15 nativo)
}

-- [SESION 38b] El registro del "mundo B" (S20: extension de
-- PURSUITCORE_NAMES desde pursuitWorld.REGISTRY) se retira junto con
-- pursuitWorld (borrado en la limpieza S38): ya no hay nada que registrar
-- y la lista PURSUITCORE_NAMES es fija (dante).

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
        if PURSUITCORE_NAMES[characterName] then
                -- [SESION 38 · DANTE NATIVO TD] Resolucion del rig SIN puente:
                -- se busca directo en ServerStorage.characters con la MISMA
                -- estructura que venia usando (contenedor Dante con
                -- StarterCharacter dentro, o Model Dante con Humanoid).
                isPursuitChar = true
                local charactersFolder = game:GetService("ServerStorage"):FindFirstChild("characters")
                local rig = nil
                if charactersFolder then
                        for _, child in ipairs(charactersFolder:GetChildren()) do
                                if string.lower(child.Name) == string.lower(characterName) then
                                        local inner = child:FindFirstChild("StarterCharacter")
                                        if inner and inner:IsA("Model") and inner:FindFirstChildOfClass("Humanoid") then
                                                rig = inner
                                                break
                                        end
                                        if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
                                                rig = child
                                                break
                                        end
                                end
                        end
                end
                if rig then
                        pursuitRigClone = rig:Clone()
                        selectionDummy = nil -- jamas tratar el rig R15 como dummy TD
                else
                        warn("[MORPHS] No se encontro el rig de " .. tostring(characterName) .. " en ServerStorage.characters (contenedor con StarterCharacter o Model con Humanoid). Revisa nombre y ubicacion del modelo.")
                        local selectionError = Instance.new("StringValue")
                        selectionError.Name = "selectionError"
                        selectionError.Value = "pursuit-rig-missing"
                        selectionError.Parent = currentCharacter
                        game:GetService("Debris"):AddItem(selectionError, 2)
                        return
                end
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
                -- avatar: sin renombres, sin migracion de juntas, sin escala.
                -- [SESION 38b · DANTE NATIVO] El attach que hacia pursuitCharacter.attach
                -- (pivotar + soldar + titere Physics + Hurtbox + etiqueta) vive AQUI
                -- inlineado, sin puente. Sin esto el rig quedaba parentado pero
                -- flotando en su posicion de plantilla: cuerpo real oculto y el
                -- modelo de Dante NO SE VEIA ni seguia al jugador.
                pursuitRigClone.Parent = currentCharacter
                local rigRoot = pursuitRigClone:FindFirstChild("HumanoidRootPart")
                local rigHumanoid = pursuitRigClone:FindFirstChildOfClass("Humanoid")
                if not rigRoot or not rigHumanoid then
                        warn("[MORPHS] El rig de " .. tostring(characterName) .. " no tiene Humanoid/HumanoidRootPart: se parenta sin soldar.")
                else
                        -- [1] posicion + soldadura: el rig sigue al avatar, nunca flota ni queda atras
                        pursuitRigClone:PivotTo(humanoidRootPart.CFrame)
                        local weld = rigRoot:FindFirstChild("NativeRigWeld")
                        if not weld then
                                weld = Instance.new("WeldConstraint")
                                weld.Name = "NativeRigWeld"
                                weld.Part0 = humanoidRootPart
                                weld.Part1 = rigRoot
                                weld.Parent = rigRoot
                        end
                        -- [2] partes del rig: cuerpo visible; la fisica la lleva el proxy
                        -- (S16: un rig anclado TRABA al personaje entero; el rig no debe pesar)
                        for _, part in ipairs(pursuitRigClone:GetDescendants()) do
                                if part:IsA("BasePart") then
                                        part.CanCollide = false
                                        part.CanQuery = true
                                        part.CanTouch = true
                                        part.Anchored = false
                                        part.Massless = true
                                        -- [v3 S38c] anti-cuña: si un stun/agarre del EXE
                                        -- re-activa colisiones en una parte del rig, revertir
                                        -- al instante. Con las suelas del rig tocando el piso
                                        -- (friccion 2.0 del TD en partes "leg") el salto se
                                        -- queda pegado al suelo, sobre todo en pendientes.
                                        part:GetPropertyChangedSignal("CanCollide"):Connect(function()
                                                if part.CanCollide and part.Parent then
                                                        part.CanCollide = false
                                                end
                                        end)
                                end
                        end
                        -- [v3 S38c] HipHeight fiel al sistema viejo (registry
                        -- pursuitStandard: hipHeight 1.75 directo, SIN pasar por la tabla
                        -- del TD): si entrara por la tabla, la regla de mapas OM lo
                        -- multiplicaria ×1.25 = 2.1875 y el rig flotaria medio stud
                        -- (el salto fallaba en pendientes; el max del juego es 1.75).
                        humanoid.HipHeight = 1.75
                        -- [3] titere visual: Physics = cero fuerzas de balance. Sin esto,
                        -- dos Humanoids soldados se pelean y el personaje queda trabado (S16)
                        rigHumanoid.BreakJointsOnDeath = false
                        rigHumanoid.AutomaticScalingEnabled = false
                        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
                        pcall(function()
                                rigHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
                        end)
                        rigHumanoid.WalkSpeed = 0
                        rigHumanoid.AutoRotate = false
                        rigHumanoid.JumpPower = 60
                        rigHumanoid.DisplayName = player.DisplayName
                        rigHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                        -- [S17] el estado Physics puede REVERTIR (aterrizajes, scripts que
                        -- lo despiertan): re-forzarlo en cada cambio para que el rig JAMAS
                        -- aplique fuerzas de balance sobre el proxy
                        rigHumanoid.StateChanged:Connect(function(_, newState)
                                if newState ~= Enum.HumanoidStateType.Physics then
                                        pcall(function()
                                                rigHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
                                        end)
                                end
                        end)
                        -- [4] Hurtbox: HitboxModule (GameModules) busca partes "Hurtbox"
                        -- para que los ataques de Dante encuentren victimas
                        if not pursuitRigClone:FindFirstChild("Hurtbox") then
                                local hurtbox = Instance.new("Part")
                                hurtbox.Name = "Hurtbox"
                                hurtbox.Size = Vector3.new(2, 2, 1)
                                hurtbox.CFrame = rigRoot.CFrame
                                hurtbox.Transparency = 1
                                hurtbox.CanCollide = false
                                hurtbox.CanTouch = false
                                hurtbox.CanQuery = true
                                hurtbox.Massless = true
                                hurtbox.CollisionGroup = "Player"
                                local hurtWeld = Instance.new("WeldConstraint")
                                hurtWeld.Name = "HurtboxWeld"
                                hurtWeld.Part0 = rigRoot
                                hurtWeld.Part1 = hurtbox
                                hurtWeld.Parent = hurtbox
                                hurtbox.Parent = pursuitRigClone
                        end
                        -- [5] etiqueta de nombre sobre la cabeza del rig (el cuerpo real queda oculto)
                        local rigHead = pursuitRigClone:FindFirstChild("Head")
                        if rigHead and rigHead:IsA("BasePart") and not rigHead:FindFirstChild("UsernameLabel") then
                                local label = Instance.new("BillboardGui")
                                label.Name = "UsernameLabel"
                                label.Size = UDim2.new(0, 200, 0, 50)
                                label.StudsOffset = Vector3.new(0, 2, 0)
                                label.MaxDistance = 90
                                label.Adornee = rigHead
                                local text = Instance.new("TextLabel")
                                text.Name = "TextLabel"
                                text.Size = UDim2.new(1, 0, 1, 0)
                                text.BackgroundTransparency = 1
                                text.Text = player.Name
                                text.TextColor3 = Color3.fromRGB(255, 255, 255)
                                text.TextStrokeTransparency = 0.5
                                text.TextScaled = true
                                text.Font = Enum.Font.GothamBold
                                text.Parent = label
                                label.Parent = rigHead
                        end
                        -- [6] [SESION 38c · T-POSE FIX] el Animate INTERNO del rig queda
                        -- ENCENDIDO: es el driver de locomocion CLIENTE (S33/34, el que
                        -- funciono meses — lee los estados del PROXY y reproduce los
                        -- cajones del rig desde el cliente del dueno). El driver servidor
                        -- (danteAnimator) no reproduce en pantalla los tracks de un rig
                        -- cuya animacion la gobierna el cliente: Dante quedaba en T-pose.
                        -- danteAnimator se auto-apaga como fallback si este Animate existe.
                        local rigAnimate = pursuitRigClone:FindFirstChild("Animate")
                        if rigAnimate and rigAnimate:IsA("BaseScript") then
                                rigAnimate.Disabled = false
                        end
                        -- [7] desbloquear el proxy (S17): PlatformStand/Sit heredados congelan a Dante
                        local proxyHumanoid = currentCharacter:FindFirstChildOfClass("Humanoid")
                        if proxyHumanoid then
                                proxyHumanoid.PlatformStand = false
                                proxyHumanoid.Sit = false
                                proxyHumanoid.AutoRotate = true
                                if proxyHumanoid.WalkSpeed <= 0 then
                                        proxyHumanoid.WalkSpeed = 16
                                end
                        end
                        -- [8] [SESION 38c · FIX DEL SALTO] Restauracion post-stun, puerto
                        -- fiel del hook S21 del viejo pursuitCharacter.attach. El stun del
                        -- TD (stunning.luau) deja WalkSpeed=0 y JumpPower=0 en el SERVIDOR;
                        -- su removeStunEffects solo devuelve AutoRotate y el restaurador
                        -- cliente (animator/movement.luau) solo reacciona a CAMBIOS de los
                        -- atributos, que aqui nunca ocurren. Resultado sin este hook:
                        -- "camina pero no salta" para siempre tras un solo stun (el bug
                        -- exacto reportado en S38b). Se restaura cada valor por su cuenta
                        -- (S21): WalkSpeed 16 y JumpPower oficial de PlayerGui.stats (60,
                        -- 75 en mapa OM; fallback 60), respetando los estados legitimos
                        -- del TD y los anclados intencionales del juego (Requiem/tortura).
                        if proxyHumanoid then
                                local legitHoldTags = { "downed", "stunned", "dead", "knocked", "grabbed", "ragdolled" }
                                local unstunConn
                                unstunConn = CollectionService:GetInstanceRemovedSignal("stunned"):Connect(function(unstunnedChar)
                                        if unstunnedChar ~= currentCharacter then
                                                return
                                        end
                                        task.wait(0.25)
                                        if not currentCharacter.Parent or not proxyHumanoid.Parent then
                                                return
                                        end
                                        local legitHold = proxyHumanoid.Health <= 0
                                        for _, holdTag in ipairs(legitHoldTags) do
                                                if currentCharacter:HasTag(holdTag) then
                                                        legitHold = true
                                                        break
                                                end
                                        end
                                        if not legitHold and not humanoidRootPart.Anchored then
                                                if proxyHumanoid.WalkSpeed <= 0 then
                                                        proxyHumanoid.WalkSpeed = 16
                                                        print("[MORPHS] Post-stun de " .. player.Name .. ": WalkSpeed restaurado a 16 (lo restaura el servidor).")
                                                end
                                                if proxyHumanoid.JumpPower <= 0 then
                                                        local jp = 60
                                                        local pg = player:FindFirstChild("PlayerGui")
                                                        local stf = pg and pg:FindFirstChild("stats")
                                                        if stf then
                                                                local attr = stf:GetAttribute("jumpPower")
                                                                if type(attr) == "number" and attr > 0 then
                                                                        jp = attr
                                                                end
                                                        end
                                                        proxyHumanoid.UseJumpPower = true
                                                        proxyHumanoid.JumpPower = jp
                                                        print("[MORPHS] Post-stun de " .. player.Name .. ": JumpPower restaurado a " .. tostring(jp) .. ".")
                                                end
                                        end
                                end)
                                currentCharacter.AncestryChanged:Connect(function()
                                        if not currentCharacter.Parent then
                                                unstunConn:Disconnect()
                                        end
                                end)
                        end
                        -- [9] [SESION 38c] Guardian de movimiento (puerto compacto del
                        -- S17 del viejo attach, 1 Hz, solo este personaje): libera un
                        -- PlatformStand/Sit atascado y desancla partes del rig (un rig
                        -- anclado + soldado TRABA al personaje entero). Respeta los
                        -- mismos estados legitimos y los anclados intencionales del HRP.
                        task.spawn(function()
                                while currentCharacter.Parent and proxyHumanoid and proxyHumanoid.Parent do
                                        task.wait(1)
                                        if not currentCharacter.Parent or not proxyHumanoid or not proxyHumanoid.Parent then
                                                break
                                        end
                                        local legitHold = proxyHumanoid.Health <= 0
                                        if not legitHold then
                                                for _, holdTag in ipairs({ "downed", "stunned", "dead", "knocked", "grabbed", "ragdolled" }) do
                                                        if currentCharacter:HasTag(holdTag) then
                                                                legitHold = true
                                                                break
                                                        end
                                                end
                                        end
                                        if not legitHold and not humanoidRootPart.Anchored then
                                                if proxyHumanoid.PlatformStand then
                                                        proxyHumanoid.PlatformStand = false
                                                        warn("[MORPHS] Guardian: PlatformStand atascado de " .. player.Name .. " liberado.")
                                                end
                                                if proxyHumanoid.Sit and not proxyHumanoid.SeatPart then
                                                        proxyHumanoid.Sit = false
                                                        warn("[MORPHS] Guardian: Sit atascado de " .. player.Name .. " liberado.")
                                                end
                                                -- [v4 S38c] stunning.luau deja JumpPower=0 en el
                                                -- SERVIDOR al soltar un stun ("como si no tuviera
                                                -- jump power y a la vez si"). Si la ficha dice que
                                                -- debe haber salto y no hay hold legitimo
                                                -- (downed/stunned/grabbed...), restaurarlo.
                                                local pg2 = player:FindFirstChild("PlayerGui")
                                                local stf2 = pg2 and pg2:FindFirstChild("stats")
                                                local jp2 = stf2 and stf2:GetAttribute("jumpPower")
                                                if proxyHumanoid.JumpPower <= 0 and type(jp2) == "number" and jp2 > 0 then
                                                        proxyHumanoid.UseJumpPower = true
                                                        proxyHumanoid.JumpPower = jp2
                                                        warn("[MORPHS] Guardian: JumpPower de " .. player.Name .. " estaba en 0 -> restaurado a " .. tostring(jp2) .. ".")
                                                end
                                        end
                                        if pursuitRigClone.Parent == currentCharacter then
                                                for _, part in ipairs(pursuitRigClone:GetDescendants()) do
                                                        if part:IsA("BasePart") and part.Anchored then
                                                                part.Anchored = false
                                                                part.Massless = true
                                                                warn("[MORPHS] Guardian: una parte del rig de " .. player.Name .. " estaba ANCLADA -> desanclada.")
                                                        end
                                                        -- [v3 S38c] el rig es SOLO cuerpo visual: si algo dejo
                                                        -- colisiones ON (agarres del EXE, estados de ragdoll),
                                                        -- las suelas se pegan al piso y el salto muere en
                                                        -- pendientes. Re-asegurar aqui tambien (el revert
                                                        -- instantaneo vive en el glue).
                                                        if part:IsA("BasePart") and part.CanCollide then
                                                                part.CanCollide = false
                                                                warn("[MORPHS] Guardian: una parte del rig de " .. player.Name .. " tenia colision ON -> desactivada (anti-cuna S38c).")
                                                        end
                                                end
                                        end
                                end
                        end)
                        print("[MORPHS] Rig nativo de " .. tostring(characterName) .. " montado: pivote, soldadura, titere Physics y Hurtbox listos.")
                end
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
                -- [v3 S38c] dante YA NO entra en esta tabla: la regla de mapas OM
                -- multiplica el valor ×1.25 y lo dejaba en 2.1875 (flotando medio
                -- stud: el salto fallaba en pendientes). El sistema viejo NUNCA lo
                -- metio aqui; el glue PursuitCore fija su HipHeight en 1.75 directo
                -- (fiel al registry viejo: pursuitStandard.hipHeight = 1.75).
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

        -- [SESION 38 · PURSUITCORE FUERA] El bloque del puente (ensureLobbyGUI/
        -- health.attach/character.attach por pursuitBridge) se RETIRA: Dante es
        -- un personaje nativo del TD (morph normal + abilities/dante.luau).
        -- Si la carpeta pursuitBridge sigue en misc, el diagnostico de abajo
        -- solo advierte; este bloque ya no la usa.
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
