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

-- [S45] build visible: el debug del cliente compara este atributo con su
-- propia version y avisa si hay archivos de Dante mezclados (cliente nuevo
-- + morphs viejo = guardianes de servidor desactivados sin darse cuenta).
workspace:SetAttribute("DanteMorphsBuild", "S57")

-- [S57 · ESCALONES] GRUPO FANTASMA DEL CUERPO DE DANTE ======================
-- El motor de Roblox fuerza CanCollide=true CADA FRAME en el Torso, la
-- Cabeza y el HumanoidRootPart de TODO Humanoid, y el rig de Dante trae el
-- suyo propio (DanteRig.Humanoid). Ningun script puede ganarle a esa
-- escritura: el barrido de la S49 corria ANTES del paso de fisica y el motor
-- la deshacia dentro del paso. Resultado: el cuerpo del lobo chocaba con el
-- mundo -> se atascaba en escalones pequenos, se ladeaba a cada paso y
-- deslizaba inclinado en las escaleras.
-- Solucion a prueba de motor: TODAS las partes del rig van a un grupo de
-- colision que no choca con nada. El motor puede poner CanCollide=true mil
-- veces por segundo: el grupo manda.
-- LA HITBOX ("collision", la ex-Hurtbox) SE QUEDA FUERA del grupo: los
-- raycasts y overlaps del juego respetan los grupos (documentacion de
-- RaycastParams / OverlapParams.CollisionGroup) y en un grupo que no choca
-- con "Default" los ataques de los EXE no la verian. Ella no colisiona
-- porque no es una extremidad con nombre de rig: el motor no la toca.
local PhysicsService = game:GetService("PhysicsService")
local DANTE_GHOST_GROUP = "DanteBodyGhost"

local function refreshDanteGhostGroup(): boolean
        pcall(function()
                PhysicsService:RegisterCollisionGroup(DANTE_GHOST_GROUP)
        end)
        local groups = {}
        pcall(function()
                groups = PhysicsService:GetRegisteredCollisionGroups()
        end)
        local ready = false
        for _, group in ipairs(groups) do
                if group.name == DANTE_GHOST_GROUP then
                        ready = true
                end
        end
        if not ready then
                return false
        end
        -- no choca con NINGUN grupo (mundo "Default", "Player",
        -- "PlayersNoCollide"...). Se refresca en cada morph para cubrir los
        -- grupos que otros scripts registren despues del arranque.
        for _, group in ipairs(groups) do
                pcall(function()
                        PhysicsService:CollisionGroupSetCollidable(DANTE_GHOST_GROUP, group.name, false)
                end)
        end
        return true
end

local danteGhostGroupReady = refreshDanteGhostGroup()
if not danteGhostGroupReady then
        warn("[MORPHS][DANTE] [S57] No se pudo registrar el grupo de colision '" .. DANTE_GHOST_GROUP .. "': el cuerpo de Dante recae en el barrido por frame del cliente (menos a prueba del motor).")
end

local characterNames = {
        "sonicexe", "kolossos", "tailsdoll",
        "tails", "knuckles", "eggman", "amy",
        "cream", "sally", "shadow", "rouge",
        "metalsonic", "silver", "blaze", "sallytrue", "sonic", "vanilla", "amylegacy", "amyrosefrontier", "fiona", "maria", "whisper", "tangle", "amyspectr", "sallyspect", "lilac",
        "dante", -- [DANTE PARTE 1] personaje nativo R15 (viene de PursuitCore)
        "thekit" -- [THE KIT · S74] personaje proxy-rig de PursuitCore (rig propio, no R15)
}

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
        elseif characterName == "dante" then
                health.Value = 125 -- [DANTE · S72] vida maxima 125 (pedida por la duena; antes 165, la del rig original)
        elseif characterName == "thekit" then
                health.Value = 15 -- [THE KIT · S74] pasiva FRAGILE del juego de origen: 15 HP y no puede ser derribado (muere de un golpe)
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

-- [DANTE] excludeContainer: la busqueda es RECURSIVA y las piernas/cabeza del
-- rig R15 de Dante se llaman igual que las del avatar (Head, HumanoidRootPart):
-- sin exclusion, hidePlayerParts volveria invisible el cuerpo de Dante.
local function hidePlayerParts(characterModel: any, excludeContainer: Instance?): ()
        for _, partName in ipairs(partsToHide) do
                local part = characterModel:FindFirstChild(partName, true)
                if part and part:IsA("BasePart") then
                        if excludeContainer and part:IsDescendantOf(excludeContainer) then
                                continue
                        end
                        part.Transparency = 1
                end
        end
end

-- ==========================================================================
-- [DANTE PARTE 1 - PERSONAJE NATIVO R15]
-- Dante entra como rig R15 COMPLETO (MeshParts + Humanoid propio) hijo del
-- personaje del jugador (proxy TD, como el resto de morphs). El cuerpo
-- visible es el rig; la fisica la lleva el Humanoid del avatar.
-- PROTECCION ANTI-RIGCONVERTER: el parche anti-R15 destruye partes R15
-- (UpperTorso, Head, extremidades...) de forma RECURSIVA; sin la exclusion
-- el cuerpo de Dante se reduciria a 0.1 y acabaria en RigBuffer. El bypass
-- vive en RigConverter.server.luau y se activa con el tag "dante" + el
-- atributo DanteRigAttached + el hijo "DanteRig" (triple seguro).
-- ==========================================================================
-- Salud de Dante: 125 [S72, peticion de la duena; antes 165, la spec del rig original PursuitCore],
-- aplicada en createDisplayFolder.
-- [S42] LEGS TD: el flujo "morphed" del cliente (animator/init.luau ->
-- playerSounds.setPlayerSounds) hace character:WaitForChild("leg1") y
-- WaitForChild("leg2") ANTES de cablear el sprint (movement.
-- setRunningMechanic) y los listeners de stats (setMovementAttributes). Esas
-- partes solo existen en los dummy TD: sin ellas el flujo se CUELGA para
-- siempre y Dante queda sin poder correr y caminando a la velocidad vieja
-- de stats (bug reportado: "no entra en estado de correr, camina lento",
-- walkingSpeed 1.3 heredado). Se crean dos partes centinela invisibles con
-- la estructura legN.shoe.effectN.fire/.sparks (la que usan los efectos de
-- zapato del TD, apagados) soldadas al HRP del proxy.
local function createDanteCompatLeg(characterModel: any, rootPart: BasePart, legName: string, effectName: string, offsetX: number, footDropY: number): Part
        local leg = Instance.new("Part")
        leg.Name = legName
        leg.Size = Vector3.new(0.4, 0.4, 0.4)
        leg.Transparency = 1
        leg.CanCollide = false
        leg.CanTouch = false
        leg.CanQuery = false
        leg.Massless = true
        leg.Anchored = false
        leg.CastShadow = false
        leg.CFrame = rootPart.CFrame * CFrame.new(offsetX, -footDropY, 0)

        -- estructura de zapato TD (legN.shoe.effectN.fire + .sparks) para que
        -- setHomingAttack / setShoeEffectsState / playerSounds no exploten si
        -- algun sistema la toca; emisores apagados (Dante no usa esos efectos).
        local shoe = Instance.new("Folder")
        shoe.Name = "shoe"
        shoe.Parent = leg
        local effect = Instance.new("Folder")
        effect.Name = effectName
        effect.Parent = shoe
        local fire = Instance.new("ParticleEmitter")
        fire.Name = "fire"
        fire.Enabled = false
        fire.Rate = 0
        fire.Parent = effect
        local sparks = Instance.new("ParticleEmitter")
        sparks.Name = "sparks"
        sparks.Enabled = false
        sparks.Rate = 0
        sparks.Parent = effect

        local weld = Instance.new("WeldConstraint")
        weld.Name = "DanteCompatLegWeld"
        weld.Part0 = rootPart
        weld.Part1 = leg
        weld.Parent = leg

        leg.Parent = characterModel
        return leg
end

-- [DANTE PARTE 2 · S54] HURTBOX -> HITBOX VALIDA DEL TD ======================
-- PursuitCore detecta los golpes por la parte "Hurtbox" del rig
-- (Client/LocalHitboxHandler: GetPartsInPart + Name == "Hurtbox"). El TD
-- detecta por partes llamadas "collision"/"blockHitbox" cuyo Parent.Parent es
-- el personaje (25 sitios: M1 de los EXE, spindash, charge, homing, laser,
-- zapper, grapple, mecanismos de mapa...). Sin esta traduccion Dante era
-- INALCANZABLE: su proxy no tiene ninguna "collision".
-- El Hurtbox del rig ya esta bien colocado en el arbol (DanteRig.Hurtbox ->
-- Parent.Parent = personaje); solo le falta la identidad que el TD busca.
-- Reutilizable para el siguiente personaje PursuitCore (misma convencion).
local function validatePursuitCoreHurtbox(rigModel: Model, rigRoot: BasePart): BasePart?
        local hurtbox = rigModel:FindFirstChild("Hurtbox")
        if not hurtbox or not hurtbox:IsA("BasePart") then
                -- ya validada en una pasada anterior (este mismo helper la renombro)
                local previous = rigModel:FindFirstChild("collision")
                if previous and previous:IsA("BasePart") and previous:GetAttribute("PursuitCoreName") == "Hurtbox" then
                        hurtbox = previous
                else
                        return nil
                end
        end
        -- soldadura defensiva: si el rig no la une a nada, caeria al desanclar (bloque [3])
        local attached = false
        for _, obj in ipairs(rigModel:GetDescendants()) do
                if obj:IsA("WeldConstraint") or obj:IsA("Weld") or obj:IsA("Motor6D") then
                        if obj.Part0 == hurtbox or obj.Part1 == hurtbox then
                                attached = true
                                break
                        end
                end
        end
        if not attached then
                local weld = Instance.new("WeldConstraint")
                weld.Name = "HurtboxWeld"
                weld.Part0 = rigRoot
                weld.Part1 = hurtbox
                weld.Parent = hurtbox
        end
        hurtbox.Name = "collision" -- identidad que el sistema de daño del TD reconoce
        hurtbox:SetAttribute("PursuitCoreName", "Hurtbox")
        hurtbox.Transparency = 1
        hurtbox.CanCollide = false
        hurtbox.CanQuery = true
        -- [S57] CanTouch=true: las sierras/pinball del juego detectan al personaje
        -- por el evento Touched de una parte llamada "collision" (mechanics.luau),
        -- y Touched solo salta si AMBAS partes tienen CanTouch=true. Con false
        -- (valor heredado de S54) Dante era inmune a esos mecanismos.
        hurtbox.CanTouch = true
        hurtbox.Massless = true
        hurtbox.Anchored = false
        return hurtbox
end

-- [S57] Si un mismo personaje fue Dante (HRP del proxy acortado, bloque [7])
-- y luego se morfa en otro personaje sin respawn, el HRP vuelve a su alto
-- original: los demas personajes calculan su HipHeight con el root de 2.0.
local function restoreDanteProxyRoot(characterModel: any)
        local root = characterModel:FindFirstChild("HumanoidRootPart")
        local originalY = characterModel:GetAttribute("DanteRootOrigY")
        if root and root:IsA("BasePart") and typeof(originalY) == "number" and math.abs(root.Size.Y - originalY) > 0.01 then
                root.Size = Vector3.new(root.Size.X, originalY, root.Size.Z)
                print(string.format("[MORPHS][DANTE] [S57] HRP del proxy devuelto a %.2f de alto para el nuevo personaje (antes era Dante: root acortado).", originalY))
        end
        characterModel:SetAttribute("DanteRootOrigY", nil)
        characterModel:SetAttribute("DanteBodyGhost", nil)
        characterModel:SetAttribute("DanteGhostParts", nil)
end

local function resolveDanteRig(): Model?
        local charactersFolder = ServerStorage:FindFirstChild("characters")
        if not charactersFolder then
                return nil
        end
        for _, child in ipairs(charactersFolder:GetChildren()) do
                if string.lower(child.Name) == "dante" then
                        -- (A) contenedor "Dante" { FacialExpressions..., StarterCharacter = rig }
                        local inner = child:FindFirstChild("StarterCharacter")
                        if inner and inner:IsA("Model") and inner:FindFirstChildOfClass("Humanoid") then
                                return inner
                        end
                        -- (B) el propio "dante"/"Dante" es el rig R15 con Humanoid
                        if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
                                return child
                        end
                end
        end
        return nil
end

local function findDanteAnimateTemplate(): BaseScript?
        -- Busca el Animate nuevo (marcado con atributo DanteAnimate) dentro de
        -- cualquier hijo "dante"/"Dante" de ServerStorage.characters. Normalmente
        -- es el stub que sincroniza Rojo (Workspace/characters/dante/Animate).
        local charactersFolder = ServerStorage:FindFirstChild("characters")
        if not charactersFolder then
                return nil
        end
        for _, child in ipairs(charactersFolder:GetChildren()) do
                if string.lower(child.Name) == "dante" then
                        local animate = child:FindFirstChild("DanteAnimate", true)
                        if animate and animate:IsA("BaseScript") then
                                return animate
                        end
                end
        end
        return nil
end

local function reportSelectionError(targetCharacter: Model, code: string)
        local selectionError = Instance.new("StringValue")
        selectionError.Name = "selectionError"
        selectionError.Value = code
        selectionError.Parent = targetCharacter
        game:GetService("Debris"):AddItem(selectionError, 2)
end


-- ==========================================================================
-- [THE KIT · S74] PERSONAJE PROXY-RIG (misma arquitectura que Dante) ======
-- The Kit entra igual que Dante (S40-S57): su rig propio va COMPLETO dentro
-- del personaje del jugador como hijo "TheKitRig", soldado raiz a raiz al
-- HRP del proxy invisible. La fisica la sigue llevando el Humanoid del
-- avatar; el rig es un titere visual (Humanoid en Physics, cuerpo en el
-- grupo fantasma, Hurtbox = hitbox "collision" del TD).
--
-- POR QUE HACE FALTA EL BYPASS ANTI-R15 (RigConverter): el parche destruye
-- por NOMBRE las partes HumanoidRootPart / Head / LeftHand / RightHand /
-- LeftFoot / RightFoot. El rig de The Kit NO es un R15 (Torso + manos y
-- pies unidos por Motor6D propios "Head"/"LeftHand"/"RightHand"/"LeftFoot"/
-- "RightFoot" + "Cape" + "Weapon", tamano propio, HipHeight 1) pero sus
-- partes se llaman EXACTAMENTE como las de un R15 -> sin bypass el cuerpo
-- se reduciria a 0.1 y acabaria en RigBuffer.
--
-- TODO SE DERIVA DEL RIG (altura, hitbox, grupo fantasma, legs): el tamano
-- propio de The Kit se respeta solo; ninguna constante de Dante se copia.
-- Este bloque es el de Dante (pasos [0]-[9]) portado mecanicamente con los
-- nombres de The Kit: la fisica, el titere, el grupo fantasma y la altura
-- son el mismo codigo probado en las S40-S57.
-- ==========================================================================
local THEKIT_TAG = "thekit"
local THEKIT_RIG_CHILD = "TheKitRig"
local THEKIT_ATTACH_ATTR = "TheKitRigAttached"

local function normalizeCharKey(name: string): string
        local key = string.lower(name)
        key = string.gsub(key, "[%s_%-]", "")
        return key
end

local function resolveTheKitRig(): Model?
        local charactersFolder = ServerStorage:FindFirstChild("characters")
        if not charactersFolder then
                return nil
        end
        for _, child in ipairs(charactersFolder:GetChildren()) do
                if normalizeCharKey(child.Name) == THEKIT_TAG then
                        -- (A) contenedor "The Kit" { ... StarterCharacter = rig }
                        local inner = child:FindFirstChild("StarterCharacter")
                        if inner and inner:IsA("Model") and inner:FindFirstChildOfClass("Humanoid") then
                                return inner
                        end
                        -- (B) el propio modelo es el rig con Humanoid (caso de Studio: characters.thekit)
                        if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
                                return child
                        end
                end
        end
        return nil
end

-- [S57] Si un personaje fue The Kit (HRP del proxy acortado, bloque [7]) y
-- luego se morfa en otro sin respawn, el HRP vuelve a su alto original.
local function restoreTheKitProxyRoot(characterModel: any)
        local root = characterModel:FindFirstChild("HumanoidRootPart")
        local originalY = characterModel:GetAttribute("TheKitRootOrigY")
        if root and root:IsA("BasePart") and typeof(originalY) == "number" and math.abs(root.Size.Y - originalY) > 0.01 then
                root.Size = Vector3.new(root.Size.X, originalY, root.Size.Z)
                print(string.format("[MORPHS][THE KIT] [S74] HRP del proxy devuelto a %.2f de alto para el nuevo personaje (antes era The Kit: root acortado).", originalY))
        end
        characterModel:SetAttribute("TheKitRootOrigY", nil)
        characterModel:SetAttribute("TheKitBodyGhost", nil)
        characterModel:SetAttribute("TheKitGhostParts", nil)
end

-- [S75 · PASIVA DE VELOCIDAD] The Kit es un 20 % mas rapido que los demas
-- supervivientes (incluso que Dante), SIEMPRE. Va por el REGISTRO DE VELOCIDAD
-- del TD (ServerScriptService > modules > speedEffects, S72) y no tocando
-- walkingSpeed / runningSpeed: esos dos atributos los vigilan dos correctores
-- del cliente (speedBoosts los baja a 30 y el Heartbeat de movement.luau los
-- recorta a 16 / 30), asi que una base de 19.2 / 36 se desharía al instante.
-- El registro publica el multiplicador como atributos del personaje
-- (SpeedScaleWalk / SpeedScaleRun = 1.2) y el cliente los aplica al escribir
-- el WalkSpeed real: 16 x 1.2 = 19.2 al andar, 30 x 1.2 = 36 al correr.
-- duration = math.huge = sin caducidad; la entrada muere sola cuando el
-- personaje se reemplaza (respawn) y se quita a proposito si el mismo
-- personaje se morfa en otro (abajo, junto a restoreTheKitProxyRoot).
local THEKIT_SPEED_ID = "thekitPassive"
local THEKIT_SPEED_MULT = 1.2 -- +20 % (edita aqui)
local theKitSpeedEffects = nil
local theKitSpeedEffectsWarned = false

local function getTheKitSpeedEffects()
        if theKitSpeedEffects == nil then
                local ok, result = pcall(function()
                        return require(ServerScriptService:FindFirstChild("modules"):FindFirstChild("speedEffects"))
                end)
                if ok and type(result) == "table" and type(result.apply) == "function" then
                        theKitSpeedEffects = result
                else
                        theKitSpeedEffects = false
                        if not theKitSpeedEffectsWarned then
                                theKitSpeedEffectsWarned = true
                                warn("[MORPHS][THE KIT] [S75] Sin el modulo modules > speedEffects: la pasiva de velocidad va por atributos directos.")
                        end
                end
        end
        return theKitSpeedEffects or nil
end

local function applyTheKitSpeedPassive(player: any): boolean
        local character = player and player.Character
        if not character or not character.Parent then
                return false
        end
        local speedEffects = getTheKitSpeedEffects()
        if speedEffects then
                local ok, applied = pcall(function()
                        return speedEffects.apply(player, THEKIT_SPEED_ID, {
                                walk = THEKIT_SPEED_MULT,
                                run = THEKIT_SPEED_MULT,
                                duration = math.huge,
                        })
                end)
                if ok and applied then
                        return true
                end
        end
        -- respaldo (registro ausente o rechazado): los mismos atributos, escritos aqui
        character:SetAttribute("SpeedScaleWalk", THEKIT_SPEED_MULT)
        character:SetAttribute("SpeedScaleRun", THEKIT_SPEED_MULT)
        return false
end

local function removeTheKitSpeedPassive(player: any)
        local speedEffects = getTheKitSpeedEffects()
        if speedEffects then
                pcall(function() speedEffects.remove(player, THEKIT_SPEED_ID) end)
        end
        -- el respaldo por atributos directos solo se borra si todavia lleva NUESTRO valor
        local character = player and player.Character
        if character then
                if character:GetAttribute("SpeedScaleWalk") == THEKIT_SPEED_MULT then
                        character:SetAttribute("SpeedScaleWalk", nil)
                end
                if character:GetAttribute("SpeedScaleRun") == THEKIT_SPEED_MULT then
                        character:SetAttribute("SpeedScaleRun", nil)
                end
        end
end

-- Adjunta el rig de The Kit al personaje (pasos [0]-[9], mismo orden y
-- contrato que el bloque de Dante). Devuelve la densidad compensada del HRP
-- del proxy (o nil) para el bucle de friccion del final del morph.
local function attachTheKitRig(player: any, currentCharacter: Model, humanoid: Humanoid, humanoidRootPart: BasePart, theKitRigClone: Model): number?
        theKitRigClone.Name = THEKIT_RIG_CHILD
        local rigRoot = theKitRigClone:FindFirstChild("HumanoidRootPart")
        local rigHumanoid = theKitRigClone:FindFirstChildOfClass("Humanoid")
        if not rigRoot or not rigRoot:IsA("BasePart") or not rigHumanoid then
                warn("[MORPHS][THE KIT] El rig no tiene HumanoidRootPart/Humanoid validos: no se puede soldar.")
                reportSelectionError(currentCharacter, "thekit-rig-broken")
                return
        end

        -- [0] STATS TD (S42): PlayerGui.stats conserva valores entre rondas
        -- (ResetOnSpawn=false) y pueden quedar velocidades rotas de slows/
        -- bleedout de la ronda anterior (p.ej. el 1.3 reportado). El flujo
        -- "morphed" del cliente aplica stats.walkingSpeed al humanoid NADA
        -- MAS arrancar (linea de animator/init "humanoid.WalkSpeed =
        -- stats:GetAttribute('walkingSpeed')"), ANTES de que el sanitizador
        -- del servidor lo corrija, y si ese flujo se cuelga nadie lo corrige
        -- jamas: Dante caminaba a 1.3 para siempre. Se normalizan ANTES de
        -- añadir los tags (el cliente reacciona al tag "morphed" apenas
        -- replica): walk 16 / run 30 (spec PursuitCore).
        local playerGuiStats = player:FindFirstChild("PlayerGui")
        local statsGui = playerGuiStats and playerGuiStats:FindFirstChild("stats")
        if statsGui then
                local walkAttr = statsGui:GetAttribute("walkingSpeed")
                if typeof(walkAttr) ~= "number" or walkAttr < 10 or walkAttr > 16 then
                        statsGui:SetAttribute("walkingSpeed", 16)
                end
                local runAttr = statsGui:GetAttribute("runningSpeed")
                if typeof(runAttr) ~= "number" or runAttr < 20 or runAttr > 30 then
                        statsGui:SetAttribute("runningSpeed", 30)
                end
                if statsGui:GetAttribute("canRun") == nil then
                        statsGui:SetAttribute("canRun", true)
                end
                if statsGui:GetAttribute("canMove") == nil then
                        statsGui:SetAttribute("canMove", true)
                end
                if statsGui:GetAttribute("canJump") == nil then
                        statsGui:SetAttribute("canJump", true)
                end
                -- [S43] SALTO: el restaurador del juego (movement.luau, CLIENTE)
                -- hace JumpPower = stats.jumpPower al terminar un stun; si el
                -- atributo no existe, ese restore falla y el salto queda en 0
                -- para siempre (bug "jump_blocked", velY=-0.0 con estado
                -- Jumping). Se fija en 60 (spec del rig de PursuitCore).
                local jumpAttr = statsGui:GetAttribute("jumpPower")
                if typeof(jumpAttr) ~= "number" or jumpAttr <= 0 then
                        statsGui:SetAttribute("jumpPower", 60)
                end
                -- [S43] booleans de combate PEGADOS de una ronda anterior (los
                -- stats de PlayerGui SOBREVIVEN respawns): un isStunned/isDowned/
                -- isDead true heredado congela el heartbeat del cliente y
                -- ningun restaurador del juego vuelve a correr.
                for _, staleBool in ipairs({ "isStunned", "isDowned", "isDead" }) do
                        if statsGui:GetAttribute(staleBool) == true then
                                statsGui:SetAttribute(staleBool, false)
                        end
                end
        end

        -- [1] Tags: RigConverter escucha este mismo remote con 0.3s de
        -- retraso; este handler es sincrono (sin yields), asi que al
        -- despertar ya vera el tag y no destruira el cuerpo R15.
        currentCharacter:AddTag(THEKIT_TAG)
        currentCharacter:AddTag("morphed")
        currentCharacter:SetAttribute(THEKIT_ATTACH_ATTR, true)

        -- [2] SCRIPTS ORIGINALES DEL RIG: se conservan como datos, APAGADOS.
        --   Animate           -> "Animate_Drawers" (cajones de ids para TheKitAnimator)
        --   KitPassivesClient -> apagado: su codigo de PursuitCore escribe el CFrame
        --                         del rig y despertaria su Humanoid (= el pin del salto,
        --                         S44). Sus pasivas (doble salto, GUI de muerte) las
        --                         reimplementa StarterGui/client/TheKitPassives.client.luau,
        --                         que reutiliza su ScreenGui KitDeath y su Animation.
        --   KitPassivesServer -> apagado (stub del dump sin fuente).
        local oldAnimate = theKitRigClone:FindFirstChild("Animate")
        if oldAnimate then
                oldAnimate.Name = "Animate_Drawers"
                if oldAnimate:IsA("BaseScript") then
                        oldAnimate.Enabled = false
                end
        end
        for _, scriptName in ipairs({ "KitPassivesClient", "KitPassivesServer" }) do
                local rigScript = theKitRigClone:FindFirstChild(scriptName)
                if rigScript and rigScript:IsA("BaseScript") then
                        rigScript.Enabled = false
                end
        end

        -- [3] Cuerpo visible, fisica del proxy: SOLO el HRP del avatar
        -- colisiona. Cualquier parte del rig con CanCollide true es una cuna
        -- potencial en pendientes (bug S38: friccion 2.0 + colision en
        -- 'LeftUpperLeg'...). Se revierte al instante si algo la re-activa.
        for _, part in ipairs(theKitRigClone:GetDescendants()) do
                if part:IsA("BasePart") then
                        part.CanCollide = false
                        part.CanQuery = true
                        part.CanTouch = true
                        part.Massless = true
                        part.Anchored = false
                        local lastCollisionWarn = 0
                        part:GetPropertyChangedSignal("CanCollide"):Connect(function()
                                if part.CanCollide and part.Parent then
                                        part.CanCollide = false
                                        if os.clock() - lastCollisionWarn > 2 then
                                                lastCollisionWarn = os.clock()
                                                warn("[MORPHS][THE KIT] Colision re-activada en " .. part:GetFullName() .. " - revertida (guardia anti-cuna).")
                                        end
                                end
                        end)
                end
        end

        -- [4] Titere visual: el Humanoid del rig NO pelea con el del avatar
        -- (S16: dos Humanoids despiertos se traban mutuamente).
        rigHumanoid.BreakJointsOnDeath = false
        rigHumanoid.AutomaticScalingEnabled = false
        rigHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        rigHumanoid.WalkSpeed = 0
        rigHumanoid.AutoRotate = false
        rigHumanoid.MaxHealth = math.huge
        rigHumanoid.Health = math.huge
        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        -- [S44] FIN DEL "CAMINA PERO NO SALTA": el ChangeState(Physics) del
        -- servidor NO pega en un ensamblaje simulado por el CLIENTE (la
        -- maquina de estados del rig vive donde la fisica). Si el Humanoid
        -- del rig queda en Running, SU fuerza de mantenerse de pie ancla en Y
        -- el ensamblaje entero (proxy + rig soldados) y mata el salto del
        -- proxy aunque JumpPower sea 60 y el estado entre en Jumping con
        -- velY -0.0. Se desactivan tambien los estados de apoyo/salto (un
        -- titere no corre ni salta). Lo que de verdad pega es el mismo
        -- bloque EN CLIENTE (DanteMovementDebug S44); esto cubre cualquier
        -- momento en que el servidor simule (cutscenes) y fija el contrato
        -- del titere.
        for _, rigState in ipairs({
                Enum.HumanoidStateType.Running,
                Enum.HumanoidStateType.RunningNoPhysics,
                Enum.HumanoidStateType.StrafingNoPhysics,
                Enum.HumanoidStateType.GettingUp,
                Enum.HumanoidStateType.Jumping,
                Enum.HumanoidStateType.Freefall,
                Enum.HumanoidStateType.Landed,
                Enum.HumanoidStateType.Seated,
                Enum.HumanoidStateType.Swimming,
        }) do
                rigHumanoid:SetStateEnabled(rigState, false)
        end
        pcall(function()
                rigHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
        end)
        rigHumanoid.StateChanged:Connect(function(_, newState)
                if newState ~= Enum.HumanoidStateType.Physics and rigHumanoid.Parent then
                        pcall(function()
                                rigHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
                        end)
                end
        end)

        -- [5] Soldadura raiz-a-raiz: el rig JAMAS flota ni se queda atras
        theKitRigClone.Parent = currentCharacter
        rigRoot.CFrame = humanoidRootPart.CFrame
        local nativeWeld = rigRoot:FindFirstChild("NativeRigWeld")
        if not nativeWeld then
                nativeWeld = Instance.new("WeldConstraint")
                nativeWeld.Name = "NativeRigWeld"
                nativeWeld.Part0 = humanoidRootPart
                nativeWeld.Part1 = rigRoot
                nativeWeld.Parent = rigRoot
        end

        -- [6] Hurtbox (3x6x3 del rig original): consultable por los ataques,
        -- sin colision fisica. Si el rig ya trae la suya se respeta.
        local hurtbox = theKitRigClone:FindFirstChild("Hurtbox")
        if hurtbox and hurtbox:IsA("BasePart") then
                hurtbox.CanCollide = false
                hurtbox.CanQuery = true
                hurtbox.Massless = true
        elseif not hurtbox then
                -- (defensivo: la spec dice que el rig ya la trae soldada al cuerpo)
                local newHurtbox = Instance.new("Part")
                newHurtbox.Name = "Hurtbox"
                newHurtbox.Size = Vector3.new(3, 6, 3)
                newHurtbox.CFrame = rigRoot.CFrame
                newHurtbox.Transparency = 1
                newHurtbox.CanCollide = false
                newHurtbox.CanTouch = true -- [S57] ver validatePursuitCoreHurtbox
                newHurtbox.CanQuery = true
                newHurtbox.Massless = true
                local hurtWeld = Instance.new("WeldConstraint")
                hurtWeld.Name = "HurtboxWeld"
                hurtWeld.Part0 = rigRoot
                hurtWeld.Part1 = newHurtbox
                hurtWeld.Parent = newHurtbox
                newHurtbox.Parent = theKitRigClone
        end
        -- [6b · S54] VALIDACION: la Hurtbox pasa a ser la "collision" del TD
        -- (hitbox valida para M1/abilities/mapas; consultable, sin colision).
        local tdHitbox = validatePursuitCoreHurtbox(theKitRigClone, rigRoot)
        currentCharacter:SetAttribute("TheKitHitbox", tdHitbox and "collision" or "sin-hitbox")
        if tdHitbox then
                print(string.format("[MORPHS][THE KIT] [S54] Hurtbox de PursuitCore validada como hitbox del TD: %s (%.1fx%.1fx%.1x, soldada, consultable, sin colision). Los EXE ya pueden golpear a The Kit.", tdHitbox:GetFullName(), tdHitbox.Size.X, tdHitbox.Size.Y, tdHitbox.Size.Z))
        else
                warn("[MORPHS][THE KIT] [S54] El rig no trae Hurtbox y no se pudo crear: The Kit NO es golpeable. Revisa el rig en Studio.")
        end
        -- [6c · S57] CUERPO SIN COLISION A PRUEBA DEL MOTOR: todo el rig,
        -- menos la hitbox del TD, va al grupo fantasma (ver
        -- refreshDanteGhostGroup). El atributo DanteBodyGhost le dice al
        -- debug del cliente que proteccion esperar.
        danteGhostGroupReady = refreshDanteGhostGroup() or danteGhostGroupReady
        local ghostCount = 0
        for _, part in ipairs(theKitRigClone:GetDescendants()) do
                if part:IsA("BasePart") and part ~= tdHitbox and part.Name ~= "collision" then
                        if danteGhostGroupReady then
                                part.CollisionGroup = DANTE_GHOST_GROUP
                                ghostCount += 1
                        end
                end
        end
        if danteGhostGroupReady then
                -- piezas que aparezcan despues dentro del rig (FX, hitboxes
                -- de habilidad) entran al grupo en cuanto se parenten
                theKitRigClone.DescendantAdded:Connect(function(obj)
                        if obj:IsA("BasePart") and obj ~= tdHitbox and obj.Name ~= "collision" and theKitRigClone.Parent then
                                obj.CollisionGroup = DANTE_GHOST_GROUP
                        end
                end)
        end
        currentCharacter:SetAttribute("TheKitBodyGhost", danteGhostGroupReady and DANTE_GHOST_GROUP or nil)
        currentCharacter:SetAttribute("TheKitGhostParts", ghostCount)

        -- [7] HipHeight del PROXY: pies de Dante exactamente sobre el piso.
        -- pies (HRP del rig -> suelo) = Hip del CUERPO del rig + mitad del alto
        -- del root del rig (semantica R15). El proxy R15 apoya la BASE de su
        -- HRP a 'HipHeight' del piso; el proxy R6 apoya la BASE del Torso
        -- (su HRP queda a HipHeight + 1.0 del piso).
        -- [S41] NOTA para el dueño: este HipHeight es el del avatar INVISIBLE
        -- que lleva la fisica (no el del Humanoid del rig).
        -- [S57 · ESCALONES] "como si las piernas no alcanzaran": del personaje
        -- solo choca el HRP del proxy (el cuerpo del lobo va en el grupo
        -- fantasma) y el motor solo deja caminar por encima de lo que pasa
        -- por debajo de la BASE de ese HRP, que queda a HipHeight del piso.
        -- Con el HRP estandar (2.0 de alto, centro a 2.68) la base quedaba a
        -- 1.68: todo escalon entre 1.68 y la cadera real (2.2) frenaba a
        -- Dante aunque sus piernas visibles llegan a 2.68 (Amy 1.75,
        -- Knuckles 2.4: por eso "a los normales no les pasa").
        -- Fix: el HRP invisible toma el ALTO del root del rig (0.96) SIN
        -- mover su centro -> su base sube a la cadera real y HipHeight pasa
        -- a ser exactamente el Hip del CUERPO (2.2). Misma masa (densidad
        -- compensada en el bucle de friccion, al final del morph).
        local feetOffset = rigHumanoid.HipHeight + (rigRoot.Size.Y * 0.5)
        local proxyRoot = currentCharacter:FindFirstChild("HumanoidRootPart")
        if humanoid.RigType == Enum.HumanoidRigType.R15 and proxyRoot and proxyRoot:IsA("BasePart") then
                local targetRootY = math.clamp(rigRoot.Size.Y, 0.5, 2)
                if proxyRoot.Size.Y > targetRootY + 0.01 then
                        local oldVolume = proxyRoot.Size.X * proxyRoot.Size.Y * proxyRoot.Size.Z
                        currentCharacter:SetAttribute("TheKitRootOrigY", proxyRoot.Size.Y)
                        proxyRoot.Size = Vector3.new(proxyRoot.Size.X, targetRootY, proxyRoot.Size.Z)
                        local newVolume = proxyRoot.Size.X * proxyRoot.Size.Y * proxyRoot.Size.Z
                        if newVolume > 0 then
                                proxyRootDensity = 0.7 * (oldVolume / newVolume)
                        end
                end
        end
        local proxyRootY = (proxyRoot and proxyRoot.Size.Y) or 2
        local targetHip
        if humanoid.RigType == Enum.HumanoidRigType.R15 then
                -- R15: HipHeight = suelo -> base del HRP del proxy.
                targetHip = feetOffset - (proxyRootY * 0.5)
        else
                -- [S41 FIX] R6: HipHeight = suelo -> base del Torso; el HRP del R6
                -- queda a HipHeight + 1.0 del piso. La v1 usaba feetOffset - 3.0 y
                -- hundiria el cuerpo de Dante 2 studs bajo el piso en un proxy R6.
                targetHip = feetOffset - 1.0
        end
        humanoid.HipHeight = math.clamp(math.round(targetHip * 100) / 100, -1, 3)
        currentCharacter:SetAttribute("TheKitBaselineHip", humanoid.HipHeight)
        currentCharacter:SetAttribute("TheKitFeetOffset", math.round(feetOffset * 100) / 100)
        -- [S41] spec del CUERPO (el 2.2 del rig original) para que el debug
        -- cliente/servidor alerte CUERPO ALTERADO si algo lo toca.
        currentCharacter:SetAttribute("TheKitRigHipSpec", math.round(rigHumanoid.HipHeight * 1000) / 1000)

        -- [8] LEGS DE COMPATIBILIDAD TD (S42): playerSounds hace
        -- WaitForChild("leg1")/("leg2") sobre el personaje ANTES de que el
        -- flujo cablee el sprint y los listeners de stats. Son partes
        -- centinela (invisibles, sin colision, soldadas al HRP): solo existen
        -- para que el flujo del TD no se cuelgue y para los efectos de zapato.
        if not currentCharacter:FindFirstChild("leg1") then
                local footDrop = humanoid.HipHeight + (humanoidRootPart.Size.Y * 0.5) - 0.2
                createDanteCompatLeg(currentCharacter, humanoidRootPart, "leg1", "effect1", 0.45, footDrop)
                createDanteCompatLeg(currentCharacter, humanoidRootPart, "leg2", "effect2", -0.45, footDrop)
        end

        -- [9] Desbloquear el proxy (S17: PlatformStand/Sit heredados congelan
        -- al personaje dentro de la caja negra de seleccion)
        humanoid.PlatformStand = false
        humanoid.Sit = false
        humanoid.AutoRotate = true
        -- [S42] siempre 16 al nacer (spec): el flujo del cliente aplicara
        -- stats.walkingSpeed (ya normalizado a 16 en el paso [0]).
        humanoid.WalkSpeed = 16
        -- [S43] salto de la spec al nacer (60): el tail del morph TD tambien
        -- lo fijara (60, o 75 en mapas OM), esto es red de seguridad por si
        -- ese bloque no encuentra el PlayerGui a tiempo.
        humanoid.UseJumpPower = true
        humanoid.JumpPower = 60
        -- [S44] JumpHeight coherente por si algo voltea UseJumpPower a
        -- false: en modo JumpHeight el engine IGNORA el JumpPower y un
        -- JumpHeight 0 = salto muerto con estado Jumping y velY -0.0
        -- (ahora el debug S44 loguea ambas propiedades para verlo).
        humanoid.JumpHeight = 8.5

        print(string.format(
                "[MORPHS][THE KIT] [S74] Rig de The Kit adjuntado a %s: CUERPO Hip %.2f + root %.2f/2 = PIES %.2f | proxy %s (root %.2f de alto) -> Hip %.2f (= cadera real: el proxy sube escalones de hasta %.2f sin saltar, fiel a sus piernas cortas). Cuerpo en grupo fantasma '%s' (%s partes, sin colision a prueba del motor; hitbox fuera del grupo). Legs TD creadas + stats normalizados (walk 16 / run 30 / salto 60) + Hurtbox = hitbox del TD.",
                player.Name,
                rigHumanoid.HipHeight,
                rigRoot.Size.Y,
                feetOffset,
                tostring(humanoid.RigType),
                proxyRootY,
                humanoid.HipHeight,
                humanoid.HipHeight,
                danteGhostGroupReady and DANTE_GHOST_GROUP or "SIN GRUPO",
                tostring(currentCharacter:GetAttribute("TheKitGhostParts"))
        ))
        return proxyRootDensity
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

        -- [DANTE PARTE 1] Resolucion del rig R15 (no es un dummy TD normal):
        -- nunca pasa por la migracion de juntas ni por las tablas del TD.
        local danteRigClone = nil
        -- [S57] densidad compensada del HRP del proxy (se calcula en el bloque [7])
        local danteProxyRootDensity = nil
        if characterName ~= "dante" then
                restoreDanteProxyRoot(currentCharacter)
        end
        -- [THE KIT · S74] misma resolucion para The Kit (rig propio en
        -- ServerStorage.characters, nunca pasa por la migracion de juntas del TD)
        local theKitRigClone = nil
        -- [S57] densidad compensada del HRP del proxy para The Kit (bloque [7] de su attach)
        local theKitProxyRootDensity = nil
        if characterName ~= "thekit" then
                restoreTheKitProxyRoot(currentCharacter)
                removeTheKitSpeedPassive(player) -- [S75] la pasiva de velocidad es solo de The Kit
        end
        if characterName == "thekit" then
                local theKitRig = resolveTheKitRig()
                if not theKitRig then
                        warn("[MORPHS][THE KIT] No se encontro el rig de The Kit en ServerStorage.characters (Model 'thekit' / 'The Kit' con Humanoid, o contenedor con StarterCharacter dentro). Revisa nombre y ubicacion en Studio.")
                        reportSelectionError(currentCharacter, "thekit-rig-missing")
                        return
                end
                theKitRigClone = theKitRig:Clone()
        end
        if characterName == "dante" then
                local danteRig = resolveDanteRig()
                if not danteRig then
                        warn("[MORPHS][DANTE] No se encontro el rig R15 de Dante en ServerStorage.characters (Model 'Dante'/'dante' con Humanoid, o contenedor con StarterCharacter dentro). Revisa nombre y ubicacion en Studio.")
                        reportSelectionError(currentCharacter, "dante-rig-missing")
                        return
                end
                danteRigClone = danteRig:Clone()
        end

        -- [DANTE] para dante no existe dummy TD: todo vive en el rig R15.
        local selectionDummy = (danteRigClone or theKitRigClone) and nil or charactersServer:FindFirstChild(characterName)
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

        if not selectionDummy and not danteRigClone and not theKitRigClone then
                return
        end

        -- [DANTE PARTE 1 - ATTACH] El rig R15 entra COMPLETO dentro del
        -- personaje: sin renombres de partes, sin migracion de juntas y sin
        -- escala (los mapas OM escalan dummies: a Dante JAMAS, S38 lo hinchaba).
        if danteRigClone then
                danteRigClone.Name = "DanteRig"
                local rigRoot = danteRigClone:FindFirstChild("HumanoidRootPart")
                local rigHumanoid = danteRigClone:FindFirstChildOfClass("Humanoid")
                if not rigRoot or not rigRoot:IsA("BasePart") or not rigHumanoid then
                        warn("[MORPHS][DANTE] El rig no tiene HumanoidRootPart/Humanoid validos: no se puede soldar.")
                        reportSelectionError(currentCharacter, "dante-rig-broken")
                        return
                end

                -- [0] STATS TD (S42): PlayerGui.stats conserva valores entre rondas
                -- (ResetOnSpawn=false) y pueden quedar velocidades rotas de slows/
                -- bleedout de la ronda anterior (p.ej. el 1.3 reportado). El flujo
                -- "morphed" del cliente aplica stats.walkingSpeed al humanoid NADA
                -- MAS arrancar (linea de animator/init "humanoid.WalkSpeed =
                -- stats:GetAttribute('walkingSpeed')"), ANTES de que el sanitizador
                -- del servidor lo corrija, y si ese flujo se cuelga nadie lo corrige
                -- jamas: Dante caminaba a 1.3 para siempre. Se normalizan ANTES de
                -- añadir los tags (el cliente reacciona al tag "morphed" apenas
                -- replica): walk 16 / run 30 (spec PursuitCore).
                local playerGuiStats = player:FindFirstChild("PlayerGui")
                local statsGui = playerGuiStats and playerGuiStats:FindFirstChild("stats")
                if statsGui then
                        local walkAttr = statsGui:GetAttribute("walkingSpeed")
                        if typeof(walkAttr) ~= "number" or walkAttr < 10 or walkAttr > 16 then
                                statsGui:SetAttribute("walkingSpeed", 16)
                        end
                        local runAttr = statsGui:GetAttribute("runningSpeed")
                        if typeof(runAttr) ~= "number" or runAttr < 20 or runAttr > 30 then
                                statsGui:SetAttribute("runningSpeed", 30)
                        end
                        if statsGui:GetAttribute("canRun") == nil then
                                statsGui:SetAttribute("canRun", true)
                        end
                        if statsGui:GetAttribute("canMove") == nil then
                                statsGui:SetAttribute("canMove", true)
                        end
                        if statsGui:GetAttribute("canJump") == nil then
                                statsGui:SetAttribute("canJump", true)
                        end
                        -- [S43] SALTO: el restaurador del juego (movement.luau, CLIENTE)
                        -- hace JumpPower = stats.jumpPower al terminar un stun; si el
                        -- atributo no existe, ese restore falla y el salto queda en 0
                        -- para siempre (bug "jump_blocked", velY=-0.0 con estado
                        -- Jumping). Se fija en 60 (spec del rig de PursuitCore).
                        local jumpAttr = statsGui:GetAttribute("jumpPower")
                        if typeof(jumpAttr) ~= "number" or jumpAttr <= 0 then
                                statsGui:SetAttribute("jumpPower", 60)
                        end
                        -- [S43] booleans de combate PEGADOS de una ronda anterior (los
                        -- stats de PlayerGui SOBREVIVEN respawns): un isStunned/isDowned/
                        -- isDead true heredado congela el heartbeat del cliente y
                        -- ningun restaurador del juego vuelve a correr.
                        for _, staleBool in ipairs({ "isStunned", "isDowned", "isDead" }) do
                                if statsGui:GetAttribute(staleBool) == true then
                                        statsGui:SetAttribute(staleBool, false)
                                end
                        end
                end

                -- [1] Tags: RigConverter escucha este mismo remote con 0.3s de
                -- retraso; este handler es sincrono (sin yields), asi que al
                -- despertar ya vera el tag y no destruira el cuerpo R15.
                currentCharacter:AddTag(characterName)
                currentCharacter:AddTag("morphed")
                currentCharacter:SetAttribute("DanteRigAttached", true)

                -- [2] Animate: el animator nuevo se llama DanteAnimate (viene del repo,
                -- Workspace/characters/dante/DanteAnimate.client.luau). Si el rig ya lo
                -- trae (rig = stub de Rojo con el rig pegado dentro), solo se activa. El
                -- Animate original del dump (con los cajones de ids) se conserva
                -- renombrado (Animate_Drawers) como fuente de datos para el animator.
                local danteAnimate = danteRigClone:FindFirstChild("DanteAnimate")
                local oldAnimate = danteRigClone:FindFirstChild("Animate")
                if oldAnimate then
                        oldAnimate.Name = "Animate_Drawers"
                        if oldAnimate:IsA("BaseScript") then
                                oldAnimate.Enabled = false
                        end
                end
                if danteAnimate and danteAnimate:IsA("BaseScript") then
                        danteAnimate.Enabled = true
                else
                        local animateTemplate = findDanteAnimateTemplate()
                        if animateTemplate then
                                local newAnimate = animateTemplate:Clone()
                                newAnimate.Enabled = true
                                newAnimate.Parent = danteRigClone
                        else
                                warn("[MORPHS][DANTE] Sin plantilla de animador (falta Workspace/characters/dante/DanteAnimate.client.luau): el rig quedara sin animaciones propias.")
                        end
                end

                -- [3] Cuerpo visible, fisica del proxy: SOLO el HRP del avatar
                -- colisiona. Cualquier parte del rig con CanCollide true es una cuna
                -- potencial en pendientes (bug S38: friccion 2.0 + colision en
                -- 'LeftUpperLeg'...). Se revierte al instante si algo la re-activa.
                for _, part in ipairs(danteRigClone:GetDescendants()) do
                        if part:IsA("BasePart") then
                                part.CanCollide = false
                                part.CanQuery = true
                                part.CanTouch = true
                                part.Massless = true
                                part.Anchored = false
                                local lastCollisionWarn = 0
                                part:GetPropertyChangedSignal("CanCollide"):Connect(function()
                                        if part.CanCollide and part.Parent then
                                                part.CanCollide = false
                                                if os.clock() - lastCollisionWarn > 2 then
                                                        lastCollisionWarn = os.clock()
                                                        warn("[MORPHS][DANTE] Colision re-activada en " .. part:GetFullName() .. " - revertida (guardia anti-cuna).")
                                                end
                                        end
                                end)
                        end
                end

                -- [4] Titere visual: el Humanoid del rig NO pelea con el del avatar
                -- (S16: dos Humanoids despiertos se traban mutuamente).
                rigHumanoid.BreakJointsOnDeath = false
                rigHumanoid.AutomaticScalingEnabled = false
                rigHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                rigHumanoid.WalkSpeed = 0
                rigHumanoid.AutoRotate = false
                rigHumanoid.MaxHealth = math.huge
                rigHumanoid.Health = math.huge
                rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
                rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
                -- [S44] FIN DEL "CAMINA PERO NO SALTA": el ChangeState(Physics) del
                -- servidor NO pega en un ensamblaje simulado por el CLIENTE (la
                -- maquina de estados del rig vive donde la fisica). Si el Humanoid
                -- del rig queda en Running, SU fuerza de mantenerse de pie ancla en Y
                -- el ensamblaje entero (proxy + rig soldados) y mata el salto del
                -- proxy aunque JumpPower sea 60 y el estado entre en Jumping con
                -- velY -0.0. Se desactivan tambien los estados de apoyo/salto (un
                -- titere no corre ni salta). Lo que de verdad pega es el mismo
                -- bloque EN CLIENTE (DanteMovementDebug S44); esto cubre cualquier
                -- momento en que el servidor simule (cutscenes) y fija el contrato
                -- del titere.
                for _, rigState in ipairs({
                        Enum.HumanoidStateType.Running,
                        Enum.HumanoidStateType.RunningNoPhysics,
                        Enum.HumanoidStateType.StrafingNoPhysics,
                        Enum.HumanoidStateType.GettingUp,
                        Enum.HumanoidStateType.Jumping,
                        Enum.HumanoidStateType.Freefall,
                        Enum.HumanoidStateType.Landed,
                        Enum.HumanoidStateType.Seated,
                        Enum.HumanoidStateType.Swimming,
                }) do
                        rigHumanoid:SetStateEnabled(rigState, false)
                end
                pcall(function()
                        rigHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
                end)
                rigHumanoid.StateChanged:Connect(function(_, newState)
                        if newState ~= Enum.HumanoidStateType.Physics and rigHumanoid.Parent then
                                pcall(function()
                                        rigHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
                                end)
                        end
                end)

                -- [5] Soldadura raiz-a-raiz: el rig JAMAS flota ni se queda atras
                danteRigClone.Parent = currentCharacter
                rigRoot.CFrame = humanoidRootPart.CFrame
                local nativeWeld = rigRoot:FindFirstChild("NativeRigWeld")
                if not nativeWeld then
                        nativeWeld = Instance.new("WeldConstraint")
                        nativeWeld.Name = "NativeRigWeld"
                        nativeWeld.Part0 = humanoidRootPart
                        nativeWeld.Part1 = rigRoot
                        nativeWeld.Parent = rigRoot
                end

                -- [6] Hurtbox (3x6x3 del rig original): consultable por los ataques,
                -- sin colision fisica. Si el rig ya trae la suya se respeta.
                local hurtbox = danteRigClone:FindFirstChild("Hurtbox")
                if hurtbox and hurtbox:IsA("BasePart") then
                        hurtbox.CanCollide = false
                        hurtbox.CanQuery = true
                        hurtbox.Massless = true
                elseif not hurtbox then
                        -- (defensivo: la spec dice que el rig ya la trae soldada al cuerpo)
                        local newHurtbox = Instance.new("Part")
                        newHurtbox.Name = "Hurtbox"
                        newHurtbox.Size = Vector3.new(3, 6, 3)
                        newHurtbox.CFrame = rigRoot.CFrame
                        newHurtbox.Transparency = 1
                        newHurtbox.CanCollide = false
                        newHurtbox.CanTouch = true -- [S57] ver validatePursuitCoreHurtbox
                        newHurtbox.CanQuery = true
                        newHurtbox.Massless = true
                        local hurtWeld = Instance.new("WeldConstraint")
                        hurtWeld.Name = "HurtboxWeld"
                        hurtWeld.Part0 = rigRoot
                        hurtWeld.Part1 = newHurtbox
                        hurtWeld.Parent = newHurtbox
                        newHurtbox.Parent = danteRigClone
                end
                -- [6b · S54] VALIDACION: la Hurtbox pasa a ser la "collision" del TD
                -- (hitbox valida para M1/abilities/mapas; consultable, sin colision).
                local tdHitbox = validatePursuitCoreHurtbox(danteRigClone, rigRoot)
                currentCharacter:SetAttribute("DanteHitbox", tdHitbox and "collision" or "sin-hitbox")
                if tdHitbox then
                        print(string.format("[MORPHS][DANTE] [S54] Hurtbox de PursuitCore validada como hitbox del TD: %s (%.1fx%.1fx%.1x, soldada, consultable, sin colision). Los EXE ya pueden golpear a Dante.", tdHitbox:GetFullName(), tdHitbox.Size.X, tdHitbox.Size.Y, tdHitbox.Size.Z))
                else
                        warn("[MORPHS][DANTE] [S54] El rig no trae Hurtbox y no se pudo crear: Dante NO es golpeable. Revisa el rig en Studio.")
                end
                -- [6c · S57] CUERPO SIN COLISION A PRUEBA DEL MOTOR: todo el rig,
                -- menos la hitbox del TD, va al grupo fantasma (ver
                -- refreshDanteGhostGroup). El atributo DanteBodyGhost le dice al
                -- debug del cliente que proteccion esperar.
                danteGhostGroupReady = refreshDanteGhostGroup() or danteGhostGroupReady
                local ghostCount = 0
                for _, part in ipairs(danteRigClone:GetDescendants()) do
                        if part:IsA("BasePart") and part ~= tdHitbox and part.Name ~= "collision" then
                                if danteGhostGroupReady then
                                        part.CollisionGroup = DANTE_GHOST_GROUP
                                        ghostCount += 1
                                end
                        end
                end
                if danteGhostGroupReady then
                        -- piezas que aparezcan despues dentro del rig (FX, hitboxes
                        -- de habilidad) entran al grupo en cuanto se parenten
                        danteRigClone.DescendantAdded:Connect(function(obj)
                                if obj:IsA("BasePart") and obj ~= tdHitbox and obj.Name ~= "collision" and danteRigClone.Parent then
                                        obj.CollisionGroup = DANTE_GHOST_GROUP
                                end
                        end)
                end
                currentCharacter:SetAttribute("DanteBodyGhost", danteGhostGroupReady and DANTE_GHOST_GROUP or nil)
                currentCharacter:SetAttribute("DanteGhostParts", ghostCount)

                -- [7] HipHeight del PROXY: pies de Dante exactamente sobre el piso.
                -- pies (HRP del rig -> suelo) = Hip del CUERPO del rig + mitad del alto
                -- del root del rig (semantica R15). El proxy R15 apoya la BASE de su
                -- HRP a 'HipHeight' del piso; el proxy R6 apoya la BASE del Torso
                -- (su HRP queda a HipHeight + 1.0 del piso).
                -- [S41] NOTA para el dueño: este HipHeight es el del avatar INVISIBLE
                -- que lleva la fisica (no el del Humanoid del rig).
                -- [S57 · ESCALONES] "como si las piernas no alcanzaran": del personaje
                -- solo choca el HRP del proxy (el cuerpo del lobo va en el grupo
                -- fantasma) y el motor solo deja caminar por encima de lo que pasa
                -- por debajo de la BASE de ese HRP, que queda a HipHeight del piso.
                -- Con el HRP estandar (2.0 de alto, centro a 2.68) la base quedaba a
                -- 1.68: todo escalon entre 1.68 y la cadera real (2.2) frenaba a
                -- Dante aunque sus piernas visibles llegan a 2.68 (Amy 1.75,
                -- Knuckles 2.4: por eso "a los normales no les pasa").
                -- Fix: el HRP invisible toma el ALTO del root del rig (0.96) SIN
                -- mover su centro -> su base sube a la cadera real y HipHeight pasa
                -- a ser exactamente el Hip del CUERPO (2.2). Misma masa (densidad
                -- compensada en el bucle de friccion, al final del morph).
                local feetOffset = rigHumanoid.HipHeight + (rigRoot.Size.Y * 0.5)
                local proxyRoot = currentCharacter:FindFirstChild("HumanoidRootPart")
                if humanoid.RigType == Enum.HumanoidRigType.R15 and proxyRoot and proxyRoot:IsA("BasePart") then
                        local targetRootY = math.clamp(rigRoot.Size.Y, 0.5, 2)
                        if proxyRoot.Size.Y > targetRootY + 0.01 then
                                local oldVolume = proxyRoot.Size.X * proxyRoot.Size.Y * proxyRoot.Size.Z
                                currentCharacter:SetAttribute("DanteRootOrigY", proxyRoot.Size.Y)
                                proxyRoot.Size = Vector3.new(proxyRoot.Size.X, targetRootY, proxyRoot.Size.Z)
                                local newVolume = proxyRoot.Size.X * proxyRoot.Size.Y * proxyRoot.Size.Z
                                if newVolume > 0 then
                                        danteProxyRootDensity = 0.7 * (oldVolume / newVolume)
                                end
                        end
                end
                local proxyRootY = (proxyRoot and proxyRoot.Size.Y) or 2
                local targetHip
                if humanoid.RigType == Enum.HumanoidRigType.R15 then
                        -- R15: HipHeight = suelo -> base del HRP del proxy.
                        targetHip = feetOffset - (proxyRootY * 0.5)
                else
                        -- [S41 FIX] R6: HipHeight = suelo -> base del Torso; el HRP del R6
                        -- queda a HipHeight + 1.0 del piso. La v1 usaba feetOffset - 3.0 y
                        -- hundiria el cuerpo de Dante 2 studs bajo el piso en un proxy R6.
                        targetHip = feetOffset - 1.0
                end
                humanoid.HipHeight = math.clamp(math.round(targetHip * 100) / 100, -1, 3)
                currentCharacter:SetAttribute("DanteBaselineHip", humanoid.HipHeight)
                currentCharacter:SetAttribute("DanteFeetOffset", math.round(feetOffset * 100) / 100)
                -- [S41] spec del CUERPO (el 2.2 del rig original) para que el debug
                -- cliente/servidor alerte CUERPO ALTERADO si algo lo toca.
                currentCharacter:SetAttribute("DanteRigHipSpec", math.round(rigHumanoid.HipHeight * 1000) / 1000)

                -- [8] LEGS DE COMPATIBILIDAD TD (S42): playerSounds hace
                -- WaitForChild("leg1")/("leg2") sobre el personaje ANTES de que el
                -- flujo cablee el sprint y los listeners de stats. Son partes
                -- centinela (invisibles, sin colision, soldadas al HRP): solo existen
                -- para que el flujo del TD no se cuelgue y para los efectos de zapato.
                if not currentCharacter:FindFirstChild("leg1") then
                        local footDrop = humanoid.HipHeight + (humanoidRootPart.Size.Y * 0.5) - 0.2
                        createDanteCompatLeg(currentCharacter, humanoidRootPart, "leg1", "effect1", 0.45, footDrop)
                        createDanteCompatLeg(currentCharacter, humanoidRootPart, "leg2", "effect2", -0.45, footDrop)
                end

                -- [9] Desbloquear el proxy (S17: PlatformStand/Sit heredados congelan
                -- al personaje dentro de la caja negra de seleccion)
                humanoid.PlatformStand = false
                humanoid.Sit = false
                humanoid.AutoRotate = true
                -- [S42] siempre 16 al nacer (spec): el flujo del cliente aplicara
                -- stats.walkingSpeed (ya normalizado a 16 en el paso [0]).
                humanoid.WalkSpeed = 16
                -- [S43] salto de la spec al nacer (60): el tail del morph TD tambien
                -- lo fijara (60, o 75 en mapas OM), esto es red de seguridad por si
                -- ese bloque no encuentra el PlayerGui a tiempo.
                humanoid.UseJumpPower = true
                humanoid.JumpPower = 60
                -- [S44] JumpHeight coherente por si algo voltea UseJumpPower a
                -- false: en modo JumpHeight el engine IGNORA el JumpPower y un
                -- JumpHeight 0 = salto muerto con estado Jumping y velY -0.0
                -- (ahora el debug S44 loguea ambas propiedades para verlo).
                humanoid.JumpHeight = 8.5

                print(string.format(
                        "[MORPHS][DANTE] [S57] Rig R15 adjuntado a %s: CUERPO Hip %.2f + root %.2f/2 = PIES %.2f | proxy %s (root %.2f de alto) -> Hip %.2f (= cadera real: el proxy sube escalones de hasta %.2f sin saltar). Cuerpo en grupo fantasma '%s' (%s partes, sin colision a prueba del motor; hitbox fuera del grupo). Legs TD creadas + stats normalizados (walk 16 / run 30 / salto 60) + Hurtbox = hitbox del TD.",
                        player.Name,
                        rigHumanoid.HipHeight,
                        rigRoot.Size.Y,
                        feetOffset,
                        tostring(humanoid.RigType),
                        proxyRootY,
                        humanoid.HipHeight,
                        humanoid.HipHeight,
                        danteGhostGroupReady and DANTE_GHOST_GROUP or "SIN GRUPO",
                        tostring(currentCharacter:GetAttribute("DanteGhostParts"))
                ))
        end

        -- [THE KIT · S74] ATTACH (pasos [0]-[9], mismo contrato que Dante)
        if theKitRigClone then
                theKitProxyRootDensity = attachTheKitRig(player, currentCharacter, humanoid, humanoidRootPart, theKitRigClone)
                -- [S75] PASIVA DE VELOCIDAD (+20 % permanente). Va DESPUES del desbloqueo del proxy
                -- (paso [8], que escribe WalkSpeed 16): el atributo replicado hace que el cliente
                -- vuelva a aplicar la velocidad con el multiplicador.
                local viaLedger = applyTheKitSpeedPassive(player)
                print(string.format("[MORPHS][THE KIT] [S75] Pasiva de velocidad +%d%% aplicada (%s): andar %.1f, correr %.1f.",
                        math.round((THEKIT_SPEED_MULT - 1) * 100), viaLedger and "registro speedEffects" or "atributos directos",
                        16 * THEKIT_SPEED_MULT, 30 * THEKIT_SPEED_MULT))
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

        local newMorphedCharacter = selectionDummy and selectionDummy:Clone() or nil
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
        -- [DANTE] el rig R15 JAMAS se escala (tamano nativo fiel al original)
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

        for _, child in pairs(newMorphedCharacter and newMorphedCharacter:GetChildren() or {}) do
                if child:IsA("Folder") or child:IsA("Configuration") or child:IsA("Model") then
                        child.Parent = currentCharacter
                end
        end

        -- [DANTE] ocultar el avatar SIN tocar el rig anidado (busqueda recursiva);
        -- ClearCharacterAppearance arrancaria ropa/accesorios de TODO el arbol
        -- (incluido el rig): para Dante solo se limpia el nivel raiz del avatar.
        hidePlayerParts(currentCharacter, danteRigClone or theKitRigClone)
        if danteRigClone or theKitRigClone then
                for _, obj in ipairs(currentCharacter:GetChildren()) do
                        if obj:IsA("Accessory") or obj:IsA("Clothing") or obj:IsA("Shirt") or obj:IsA("Pants") or obj:IsA("ShirtGraphic") or obj:IsA("CharacterMesh") then
                                obj:Destroy()
                        end
                end
        else
                player:ClearCharacterAppearance()
        end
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

        -- [DANTE] el CollisionGroup Player se aplica a todo (incluido el rig);
        -- la friccion 2.0 del TD NO: en las piernas R15 del rig
        -- ('LeftUpperLeg'...) provoca la cuna en pendientes (bug S38).
        -- [THE KIT · S74] mismo trato para el rig de The Kit (TheKitRig)
        local proxyRigRef = (danteRigClone and currentCharacter:FindFirstChild("DanteRig"))
                or (theKitRigClone and currentCharacter:FindFirstChild("TheKitRig")) or nil
        for Index, Value: BasePart in currentCharacter:GetDescendants() do
                if Value:IsA('BasePart') then
                        local isDanteRigPart = proxyRigRef ~= nil and Value:IsDescendantOf(proxyRigRef)
                        -- [S57] el cuerpo de Dante se queda en su grupo fantasma (sin
                        -- colision a prueba del motor); solo su hitbox va a 'Player'
                        if not isDanteRigPart or Value.CollisionGroup ~= DANTE_GHOST_GROUP then
                                Value.CollisionGroup = 'Player'
                        end
                        if not isDanteRigPart and (Value.Name == "HumanoidRootPart" or string.find(string.lower(Value.Name), "leg") or Value.Name == "collision") then
                                -- [S57] HRP del proxy mas bajo (base en la cadera real):
                                -- densidad compensada para conservar la masa de siempre
                                Value.CustomPhysicalProperties = PhysicalProperties.new(
                                        danteProxyRootDensity or theKitProxyRootDensity or 0.7,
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