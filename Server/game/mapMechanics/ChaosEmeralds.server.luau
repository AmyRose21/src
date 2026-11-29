--!strict
-- Server/game/mapMechanics/ChaosEmeralds.server.luau
-- Sistema de Spawneo, Colección y Transformación (Super Forma)
-- V3 RING-SLOT: el SERVIDOR detecta la recolección con Touched (no requiere
-- ningún script en el cliente), la esmeralda nace en un slot de rings (quita
-- el ring de ese slot y lo repone un tiempo después de recogerla) y el remote
-- "emeraldCollected" queda como respaldo 100% validado (solo esmeraldas reales).

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

-- ============================================================================
-- [V4 ARRANQUE BLINDADO] El arranque original usaba FindFirstChild encadenados:
-- si "global"/"signals" (instancias del place file, no del repo) todavía no
-- existían al bootear este script, moría con "attempt to index nil" sin decir
-- qué faltaba. Ahora cada pieza se espera con timeout: si falta algo, se
-- explica en el Output y el script queda DORMANTE sin romper el resto del
-- juego. Busca "[ChaosEmeralds]" en el Output para ver el estado del arranque.
-- ============================================================================
local function waitFor(parent: Instance?, childName: string, timeout: number): Instance?
        if not parent then return nil end
        local existing = parent:FindFirstChild(childName)
        if existing then return existing end
        local found = parent:WaitForChild(childName, timeout)
        if not found then
                warn("[ChaosEmeralds] ARRANQUE: falta '" .. childName .. "' dentro de " .. parent:GetFullName() .. " (esperé " .. timeout .. "s).")
        end
        return found
end

local globalFolder = waitFor(ServerScriptService, "global", 10)
local signalsFolder = waitFor(globalFolder, "signals", 10)
local roundStarted = waitFor(signalsFolder, "roundStarted", 10)
local roundEnded = waitFor(signalsFolder, "roundEnded", 10)

local gameFolder = waitFor(ServerScriptService, "game", 10)
local mapsModule = waitFor(gameFolder, "maps", 10)
local soundEffectsModule = waitFor(gameFolder, "soundEffects", 10)
local replicationModule = waitFor(gameFolder, "replication", 10)
local roundsModule = waitFor(gameFolder, "rounds", 10)

if not (roundStarted and roundEnded and mapsModule and soundEffectsModule and replicationModule and roundsModule) then
        warn("[ChaosEmeralds] ARRANQUE INCOMPLETO: falta una señal o módulo esencial (ver avisos de arriba). El sistema de esmeraldas queda INACTIVO pero el JUEGO SIGUE FUNCIONANDO.")
        return
end

local maps = require(mapsModule)
local soundEffects = require(soundEffectsModule)
local replication = require(replicationModule)
local rounds = require(roundsModule)

-- [NUEVO] Referencia a remotes para el sistema de recolección rápida
local remotes = waitFor(game:GetService("ReplicatedStorage"), "remotes", 60)
local actionsRemote = waitFor(remotes, "actions", 60)
if not actionsRemote then
        warn("[ChaosEmeralds] ARRANQUE INCOMPLETO: no aparece el remote 'actions'. Sistema de esmeraldas INACTIVO; el juego sigue funcionando.")
        return
end

-- ============================================================================
-- CONFIGURACIÓN DE SISTEMA DE ESMERALDAS
-- ============================================================================
local TEST_MODE = false             -- Si es true: Siempre salen y no hay mensajes
local ENABLE_ROOM_MECHANIC = true   -- [V3 ACTIVADO] el sistema de esmeraldas vuelve a funcionar
local SPAWN_CHANCE = 100            
local EMERALD_COLLECT_SOUND = "rbxassetid://850177790" 
local EMERALD_PROXIMITY_SOUND = "rbxassetid://106659650063895"
local RING_RESPAWN_DELAY = 10          -- [V3 RING-SLOT] seg. tras recoger la esmeralda para reponer el ring del slot
local SLOT_MEMORY_SIZE = 3             -- [V3] no repetir los últimos N slots usados (en Test Zone da igual)
local SLOT_TAG = "EmeraldSlotOccupied" -- [V3] tag que bloquea el spawner de rings (ver rounds.luau)

-- ============================================================================
-- MÚSICA LMS PARA SUPER FORMAS
-- ============================================================================
local SUPER_LMS_MUSIC = {
        ["amy"] = {
                { id = "rbxassetid://129769059732788", volume = 1.2, speed = 1 }, 
                { id = "rbxassetid://81345238673947", volume = 2, speed = 1 }
        },
        ["cream"] = {
                { id = "rbxassetid://79184013191062", volume = 2, speed = 1 }
        },
        ["shadow"] = {
                { id = "rbxassetid://94385000996942", volume = 1.5, speed = 1 } 
        },
        ["metalsonic"] = {
                { id = "rbxassetid://71309663985913", volume = 2, speed = 1 } 
        },
        ["eggman"] = {
                { id = "rbxassetid://111583944298145", volume = 2, speed = 1 } 
        },
        ["tails"] = {
                { id = "rbxassetid://85725669235829", volume = 2, speed = 1 } 
        },
        ["sally"] = {
                { id = "rbxassetid://107736428480238", volume = 2, speed = 1 } 
        },
        ["silver"] = {
                { id = "rbxassetid://78464412165424", volume = 1, speed = 1 } 
        },
        ["rouge"] = {
                { id = "rbxassetid://122756540676651", volume = 1.5, speed = 1 } 
        },
        ["blaze"] = {
                { id = "rbxassetid://124914914179446", volume = 2, speed = 1 } 
        },
        ["knuckles"] = {
                { id = "rbxassetid://85541079446520", volume = 1, speed = 1 } 
        },
        ["sonic"] = { 
                { id = "rbxassetid://107521640597029", volume = 2, speed = 0.5 } 
        },["vanilla"] = { 
                { id = "rbxassetid://79184013191062", volume = 2, speed = 1 } 
        },
        ["fiona"] = { 
                { id = "rbxassetid://122756540676651", volume = 1.5, speed = 1 } 
        },
        ["whisper"] = { 
                { id = "rbxassetid://124914914179446", volume = 2, speed = 1 } -- Usa música de Blaze (placeholder)
        },
        ["tangle"] = { 
                { id = "rbxassetid://124914914179446", volume = 2, speed = 1 } -- Usa música de Blaze (placeholder)
        }
}

local EMERALD_NAMES = {
        "blue_emerald", "cyan_emerald", "green_emerald", "purple_emerald",
        "red_emerald", "silver_emerald", "yellow_emerald"
}

local ORBIT_RADIUS = 4.5
local ORBIT_SPEED = 2.5
local SPAWN_DELAY = 5

-- ANIMACIÓN
local TRANSFORM_ANIM_ID = "rbxassetid://89611855781597"
local SOUND_TRANSFORM_START = "rbxassetid://78482169223608"
local SOUND_NO_MUSIC = "rbxassetid://116656719670647"

-- ============================================================================
-- CONFIGURACIONES DE PERSONAJES (PART LISTS & COLORS)
-- ============================================================================

-- SUPER SONIC
local SONIC_SUPER_COLOR = Color3.fromRGB(255, 230, 0) -- Dorado Brillante
local SONIC_EYE_COLOR = Color3.fromRGB(255, 0, 0) -- Rojo Neón

local SONIC_FUR_PART_NAMES = {
        "head", "ears", "spines", "spine1", "spine2", "hair1", "hair2",
        "torso", "back",
        "arm1", "arm2", "upperArm", "lowerArm", 
        "leg1", "leg2", "upperLeg", "lowerLeg" 
}

-- SUPER SHADOW
local SHADOW_SUPER_COLOR = Color3.fromRGB(255, 255, 0) -- Amarillo
local SHADOW_FUR_PART_NAMES = {
        "head", "hair1", "hair2", "hair3", "ear1", "ear2", "ears", "spines",
        "spine1", "spine2", "spine3", "spine4", "spine5", "spine6", 
        "headDeco1", "headDeco2", "headDeco3", 
        "upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
        "upperLeg", "middleLeg", "lowerLeg", "upperLeg2", "middleLeg2", "lowerLeg2", 
        "torso", "tail", "back"
}

-- SUPER ROUGE
local ROUGE_BODY_COLOR_1 = Color3.fromRGB(110, 0, 155)
local ROUGE_BODY_COLOR_2 = Color3.fromRGB(160, 90, 210)
local ROUGE_HEART_COLOR_1 = Color3.fromRGB(255, 0, 128)
local ROUGE_HEART_COLOR_2 = Color3.fromRGB(255, 150, 200)
local ROUGE_FUR_PART_NAMES = {
        "head", "hair1", "hair2", "hair3", "hair4", "ears", "ear1", "ear2",
        "upperArm", "upperArm2", "upperLeg", "tail", "wing1", "wing2",
        "heart", "heartBorder" 
}

-- SUPER TAILS
local TAILS_SUPER_COLOR = Color3.fromRGB(255, 230, 80)
local TAILS_FUR_PART_NAMES = {
        "head", "hair1", "hair2", "hair3", "ears", "ear1", "ear2", "torso", 
        "upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
        "upperLeg", "middleLeg", "upperLeg2", "middleLeg2", "lowerTail", "lowerTail2"
}

-- SUPER CREAM
local CREAM_SUPER_COLOR = Color3.fromRGB(255, 230, 100)
local CREAM_FUR_PART_NAMES = {
        "head", "ears", "ear1", "ear2", "torso", "torsoFur", 
        "upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
        "upperLeg", "middleLeg", "upperLeg2", "middleLeg2", "tail"
}

-- SUPER BLAZE
local BLAZE_SUPER_COLOR = Color3.fromRGB(255, 100, 130)
local BLAZE_COAT_COLOR = Color3.fromRGB(255, 0, 0)
local BLAZE_TRIM_COLOR = Color3.fromRGB(255, 255, 0)
local BLAZE_FUR_PART_NAMES = {
        "head", "ears", "ear1", "ear2", "hair1", "hair2", "hair3", "torso", "torsoFur",
        "upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
        "upperLeg", "middleLeg", "upperLeg2", "middleLeg2", "tail", "upperTail"
}

-- SUPER KNUCKLES
local KNUCKLES_SUPER_COLOR = Color3.fromRGB(255, 105, 180)
local KNUCKLES_FUR_PART_NAMES = {
        "head", "hair1", "hair2", "hair3", "hair4", "hair5", "hair6", "hair7", "hair8", "hair9",
        "ears", "ear1", "ear2", "torso", "torsoFur", 
        "upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
        "upperLeg", "middleLeg", "upperLeg2", "middleLeg2", "tail"
}

-- SUPER SILVER
local SILVER_SUPER_COLOR = Color3.fromRGB(255, 240, 120)
local SILVER_FUR_PART_NAMES = {
        "head", "hair1", "hair2", "hair3", "spine1", "spine2", "ears", "ear1", "ear2",
        "torso", "upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
        "upperLeg", "middleLeg", "upperLeg2", "middleLeg2", "tail"
}

-- SUPER METAL SONIC
local METALSONIC_SUPER_COLOR = Color3.fromRGB(255, 230, 0)
local METALSONIC_FUR_PART_NAMES = {
        "head", "hair1", "hair2", "hair3", "spine1", "spines2", "torso", 
        "upperArm", "middleArm", "lowerArm", "upperArm2", "middleArm2", "lowerArm2",
        "upperLeg", "middleLeg", "lowerLeg", "upperLeg2", "middleLeg2", "lowerLeg2"
}

-- ESTADO
local unspawnedEmeralds = {}
local activeSpawns = {}
local spawnerThread = nil
local orbitThread = nil
local currentSpawnedEmerald = nil 
local globalEmeraldsCollected = 0 

-- [V3 RING-SLOT] estado de slots + anti-exploit
local occupiedSlots: {[Instance]: boolean} = {}       -- spawnPoint -> true mientras viva su esmeralda
local emeraldSlotOf: {[Instance]: Instance} = {}      -- esmeralda -> slot que ocupa
local activeWorldEmeralds: {[Instance]: boolean} = {} -- SOLO esmeraldas reales creadas/devueltas por este script
local recentSlots: {Instance} = {}                    -- últimos slots usados (anti-repetición)

-- forward: tryCollect se define tras collectEmerald (se llaman mutuamente)
local tryCollect: ((player: Player, emerald: Instance) -> boolean)? = nil

local function getEmeraldAsset(name)
        local assets = ServerStorage:FindFirstChild("assets")
        if assets and assets:FindFirstChild(name) then return assets[name] end
        return ServerStorage:FindFirstChild(name)
end

-- ============================================================================
-- [V3] HELPERS: física segura, detección por Touched, slots de rings
-- ============================================================================

local function resolvePrimary(m: Instance): BasePart?
        if m:IsA("BasePart") then
                return m
        end
        if m:IsA("Model") then
                return m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
        end
        return nil
end

-- [FIX HITBOX DE RED] Prepara una esmeralda del mundo para que NUNCA pueda
-- bugear la física ni las queries espaciales de otros sistemas:
--   - CanQuery = false en TODAS las partes -> no interfiere con raycasts ni
--     GetPartsInPart/GetPartBoundsInRadius (sensores, hazards, hitboxes).
--     Este era el bug caótico original: la hitbox de red de la esmeralda se
--     quedaba pegada en el mapa y dejaba inservibles esas queries.
--   - CanCollide solo en la principal y solo cuando se pide -> no atrapa
--     jugadores ni deja hitboxes fantasma.
--   - CanTouch solo en la principal y en el PulsingAura -> esas dos partes
--     son las que detectan la recolección (radio generoso del aura).
local function hardenWorldEmerald(emerald: Instance, anchored: boolean, collide: boolean): BasePart?
        local primary = resolvePrimary(emerald)
        if not primary then return nil end

        local parts: {BasePart} = {}
        if emerald:IsA("BasePart") then
                table.insert(parts, emerald)
        else
                for _, desc in ipairs(emerald:GetDescendants()) do
                        if desc:IsA("BasePart") then
                                table.insert(parts, desc)
                        end
                end
        end

        for _, part in ipairs(parts) do
                part.CanQuery = false
                part.CanCollide = (collide and part == primary)
                part.CanTouch = (part == primary) or (part.Name == "PulsingAura")
                part.Massless = true
                if part ~= primary then
                        local weld = Instance.new("WeldConstraint")
                        weld.Part0 = primary
                        weld.Part1 = part
                        weld.Parent = part
                end
        end

        primary.Anchored = anchored
        return primary
end

-- [FIX E3] Detección 100% servidor: conecta Touched en la parte principal y
-- en el aura. Sube por los Models anidados (morphs) hasta dar con el
-- personaje de un jugador real. Elimina la dependencia de un script cliente
-- que ni siquiera existía en el repositorio.
local function armEmeraldTouch(emerald: Instance)
        local primary = resolvePrimary(emerald)
        if not primary then return end

        local touchParts: {BasePart} = {primary}
        if emerald:IsA("Model") then
                local aura = emerald:FindFirstChild("PulsingAura")
                if aura and aura:IsA("BasePart") then
                        table.insert(touchParts, aura)
                end
        end

        for _, part in ipairs(touchParts) do
                part.Touched:Connect(function(hit)
                        -- [V4] pcall: un error aquí no puede propagarse fuera del evento
                        local ok, err = pcall(function()
                                local model = hit:FindFirstAncestorOfClass("Model")
                                while model do
                                        local plr = Players:GetPlayerFromCharacter(model)
                                        if plr then
                                                if tryCollect then
                                                        tryCollect(plr, emerald)
                                                end
                                                return
                                        end
                                        model = model:FindFirstAncestorOfClass("Model")
                                end
                        end)
                        if not ok then
                                warn("[ChaosEmeralds] ERROR en Touched de esmeralda (ignorado): " .. tostring(err))
                        end
                end)
        end
end

-- [V3 RING-SLOT] Libera el slot cuando su esmeralda se recoge: quita el tag
-- y devuelve el ring al slot tras RING_RESPAWN_DELAY (clonando el asset
-- "red ring" igual que hace el spawner de rounds.luau).
local function releaseSlot(emerald: Instance)
        local spawnPoint = emeraldSlotOf[emerald]
        emeraldSlotOf[emerald] = nil
        if not spawnPoint then return end

        occupiedSlots[spawnPoint] = nil
        if spawnPoint.Parent and spawnPoint:HasTag(SLOT_TAG) then
                spawnPoint:RemoveTag(SLOT_TAG)
        end

        task.delay(RING_RESPAWN_DELAY, function()
                -- [V4] pcall: la reposición del ring jamás puede romper nada
                local ok, err = pcall(function()
                        if not rounds.inProgress() then return end
                        if not spawnPoint or not spawnPoint.Parent then return end
                        if occupiedSlots[spawnPoint] then return end
                        if spawnPoint:FindFirstChild("red ring") then return end -- el spawner ya lo repuso

                        local assetsFolder = ServerStorage:FindFirstChild("assets")
                        local ringAsset = assetsFolder and assetsFolder:FindFirstChild("red ring")
                        if ringAsset then
                                local ring = ringAsset:Clone()
                                ring.Parent = spawnPoint
                                -- misma altura que usa el spawner: secured +1, randomized +5
                                local offset = 5
                                local map = maps.get(true)
                                local default = map and map:FindFirstChild("default")
                                local ringsFolder = default and default:FindFirstChild("rings")
                                local secured = ringsFolder and ringsFolder:FindFirstChild("secured")
                                if secured and secured:IsAncestorOf(spawnPoint) then
                                        offset = 1
                                end
                                ring:PivotTo(CFrame.new(spawnPoint.Position + Vector3.new(0, offset, 0)))
                        end
                end)
                if not ok then
                        warn("[ChaosEmeralds] ERROR reponiendo ring del slot (ignorado): " .. tostring(err))
                end
        end)
end

-- [V3 RING-SLOT] Slots candidatos: puntos de rings (randomized + secured) y,
-- si el mapa los tiene, los emeraldSpawns dedicados. Todos entran al mismo
-- sistema de ocupar/liberar.
local function getRingSlots(currentMap: Instance): {BasePart}
        local slots: {BasePart} = {}

        local default = currentMap:FindFirstChild("default")
        if not default then return slots end

        local function collectFrom(folder: Instance?)
                if not folder then return end
                for _, child in ipairs(folder:GetChildren()) do
                        if child:IsA("BasePart") and not occupiedSlots[child] then
                                table.insert(slots, child)
                        end
                end
        end

        local ringsFolder = default:FindFirstChild("rings")
        if ringsFolder then
                collectFrom(ringsFolder:FindFirstChild("randomized"))
                collectFrom(ringsFolder:FindFirstChild("secured"))
        end
        collectFrom(default:FindFirstChild("emeraldSpawns"))

        return slots
end

local function isTestZone(currentMap: Instance): boolean
        -- en la Test Zone da igual repetir lugar
        return string.find(string.lower(currentMap.Name), "test", 1, true) ~= nil
end

-- [V3 ANTI-REPETICIÓN] elige slot al azar evitando los últimos
-- SLOT_MEMORY_SIZE usados (salvo Test Zone o que no quede alternativa).
local function pickSlot(slots: {BasePart}, currentMap: Instance): BasePart?
        if #slots == 0 then return nil end

        if isTestZone(currentMap) then
                return slots[math.random(1, #slots)]
        end

        local fresh: {BasePart} = {}
        for _, slot in ipairs(slots) do
                local isRecent = false
                for _, recent in ipairs(recentSlots) do
                        if recent == slot then
                                isRecent = true
                                break
                        end
                end
                if not isRecent then
                        table.insert(fresh, slot)
                end
        end

        if #fresh == 0 then
                fresh = slots
        end

        local chosen = fresh[math.random(1, #fresh)]
        table.insert(recentSlots, chosen)
        while #recentSlots > SLOT_MEMORY_SIZE do
                table.remove(recentSlots, 1)
        end

        return chosen
end

-- [FIX DEVOLUCIÓN V2] Suelta las 7 esmeraldas al mundo como esmeraldas
-- NUEVAS listas para recoger (física segura + Touched armado). Se usa al
-- terminar una Super Forma y cuando la 7ª la toma alguien sin transformación.
local function spawnThrownEmeralds(originPos: Vector3)
        for _, emName in ipairs(EMERALD_NAMES) do
                local asset = getEmeraldAsset(emName)
                if asset then
                        local em = asset:Clone()
                        local primary = hardenWorldEmerald(em, false, true)
                        if primary then
                                em:PivotTo(CFrame.new(originPos + Vector3.new(
                                        math.random(-4, 4), math.random(2, 5), math.random(-4, 4))))
                                em.Parent = workspace
                                primary.AssemblyLinearVelocity = Vector3.new(
                                        math.random(-50, 50), math.random(50, 90), math.random(-50, 50))
                                em:SetAttribute("Collected", nil)
                                activeWorldEmeralds[em] = true
                                table.insert(activeSpawns, em)
                                armEmeraldTouch(em)

                                local proxSound = Instance.new("Sound")
                                proxSound.Name = "ProximitySound"
                                proxSound.SoundId = EMERALD_PROXIMITY_SOUND
                                proxSound.Volume = 1
                                proxSound.Looped = true
                                proxSound.RollOffMode = Enum.RollOffMode.Linear
                                proxSound.RollOffMinDistance = 5
                                proxSound.RollOffMaxDistance = 25
                                local soundEffectsGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
                                if soundEffectsGroup then proxSound.SoundGroup = soundEffectsGroup end
                                proxSound.Parent = primary
                                proxSound:Play()
                        end
                end
        end
end

-- Destruye los clones orbitales de TODOS los jugadores, reinicia el contador
-- global y devuelve las 7 esmeraldas al mundo desde originPos.
local function scatterAllOrbitEmeralds(originPos: Vector3?)
        for _, p in ipairs(Players:GetPlayers()) do
                local c = p.Character
                if c then
                        for _, child in ipairs(c:GetChildren()) do
                                if table.find(EMERALD_NAMES, child.Name) then
                                        child:Destroy()
                                end
                        end
                end
        end

        if not _G.globalEmeraldsCollected then _G.globalEmeraldsCollected = 0 end
        _G.globalEmeraldsCollected = 0

        if originPos then
                spawnThrownEmeralds(originPos)
        end
end

-- Limpia el estado de slots entre rondas (desbloquea los tags).
local function resetSlotState()
        for spawnPoint in pairs(occupiedSlots) do
                if spawnPoint and spawnPoint.Parent and spawnPoint:HasTag(SLOT_TAG) then
                        spawnPoint:RemoveTag(SLOT_TAG)
                end
        end
        occupiedSlots = {}
        emeraldSlotOf = {}
        recentSlots = {}
end

local function arrangeEmeralds(character)
        local orbitCenter = character:FindFirstChild("OrbitCenter")
        if not orbitCenter then return end
        
        local emeralds = {}
        for _, child in ipairs(character:GetChildren()) do
                if table.find(EMERALD_NAMES, child.Name) then
                        table.insert(emeralds, child)
                end
        end
        
        local count = #emeralds
        if count == 0 then return end
        
        for i, emerald in ipairs(emeralds) do
                local primary = emerald.PrimaryPart or emerald:FindFirstChildWhichIsA("BasePart")
                if primary then
                        local weld = primary:FindFirstChild("OrbitWeld")
                        if weld then
                                local angle = (i / count) * math.pi * 2
                                local x = math.cos(angle) * ORBIT_RADIUS
                                local z = math.sin(angle) * ORBIT_RADIUS
                                weld.C0 = CFrame.new(x, 0, z) * CFrame.Angles(0, -angle, 0)
                        end
                end
        end
end

-- ============================================================================
-- FUNCIONES DE TRANSFORMACIÓN VISUAL
-- ============================================================================

local function processColorChange(part: BasePart, targetColor: Color3, targetMaterial: Enum.Material?)
        local mat = targetMaterial or Enum.Material.Neon
        if not part:GetAttribute("OriginalColor") then
                part:SetAttribute("OriginalColor", part.Color)
        end
        if not part:GetAttribute("OriginalMaterial") then
                part:SetAttribute("OriginalMaterial", part.Material.Name)
        end
        part.Color = targetColor
        part.Material = mat
end

local function applySuperSonicVisuals(character: Model)
        character:SetAttribute("IsSuperForm", true)
        if not character:HasTag("Super") then character:AddTag("Super") end
        local rootPart = character:FindFirstChild("HumanoidRootPart")

        for _, descendant in ipairs(character:GetDescendants()) do
                if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
                        if table.find(SONIC_FUR_PART_NAMES, descendant.Name) then
                                processColorChange(descendant, SONIC_SUPER_COLOR, Enum.Material.SmoothPlastic)
                        elseif string.find(descendant.Name, "iris") or descendant.Name == "pupil" or descendant.Name == "eyes" then
                                processColorChange(descendant, SONIC_EYE_COLOR, Enum.Material.Neon)
                        end
                end
        end

        if rootPart then
                local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
                highlight.Name = "SuperGlow"
                highlight.FillColor = SONIC_SUPER_COLOR
                highlight.OutlineColor = Color3.new(1, 1, 1)
                highlight.FillTransparency = 0.5
                highlight.OutlineTransparency = 0
                highlight.Parent = character

                local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
                emitter.Name = "SuperSparkles"
                emitter.Texture = "rbxassetid://243666070"
                emitter.Color = ColorSequence.new(SONIC_SUPER_COLOR)
                emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.5), NumberSequenceKeypoint.new(1, 0)})
                emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
                emitter.Lifetime = NumberRange.new(1, 1.5)
                emitter.Rate = 25
                emitter.Speed = NumberRange.new(5, 8)
                emitter.SpreadAngle = Vector2.new(360, 0)
                emitter.Acceleration = Vector3.new(0, 10, 0)
                emitter.LightEmission = 0.8
                emitter.Parent = rootPart

                local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
                light.Name = "SuperLight"
                light.Color = SONIC_SUPER_COLOR
                light.Range = 15
                light.Brightness = 2
                light.Parent = rootPart
        end
end

local function applySuperShadowVisuals(character: Model)
        character:SetAttribute("IsSuperForm", true)
        if not character:HasTag("Super") then character:AddTag("Super") end
        local rootPart = character:FindFirstChild("HumanoidRootPart")

        for _, descendant in ipairs(character:GetDescendants()) do
                if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
                        if table.find(SHADOW_FUR_PART_NAMES, descendant.Name) then
                                processColorChange(descendant, SHADOW_SUPER_COLOR, Enum.Material.SmoothPlastic)
                        end
                end
        end

        if rootPart then
                local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
                highlight.Name = "SuperGlow"
                highlight.FillColor = SHADOW_SUPER_COLOR
                highlight.OutlineColor = Color3.new(1, 1, 1)
                highlight.FillTransparency = 0.5
                highlight.OutlineTransparency = 0
                highlight.Parent = character

                local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
                emitter.Name = "SuperSparkles"
                emitter.Texture = "rbxassetid://243666070"
                emitter.Color = ColorSequence.new(SHADOW_SUPER_COLOR)
                emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.5), NumberSequenceKeypoint.new(1, 0)})
                emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
                emitter.Lifetime = NumberRange.new(1, 1.5)
                emitter.Rate = 25
                emitter.Speed = NumberRange.new(5, 8)
                emitter.SpreadAngle = Vector2.new(360, 0)
                emitter.Acceleration = Vector3.new(0, 10, 0)
                emitter.LightEmission = 0.8
                emitter.Parent = rootPart

                local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
                light.Name = "SuperLight"
                light.Color = SHADOW_SUPER_COLOR
                light.Range = 15
                light.Brightness = 2
                light.Parent = rootPart
        end
end

local function applySuperRougeVisuals(character: Model)
        character:SetAttribute("IsSuperForm", true)
        if not character:HasTag("Super") then character:AddTag("Super") end
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        
        local pulseTweenInfo = TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
        local heartTweenInfo = TweenInfo.new(1.2, Enum.EasingStyle.Circular, Enum.EasingDirection.Out, -1, true)

        for _, descendant in ipairs(character:GetDescendants()) do
                if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
                        if table.find(ROUGE_FUR_PART_NAMES, descendant.Name) then
                                if not descendant:GetAttribute("OriginalColor") then
                                        descendant:SetAttribute("OriginalColor", descendant.Color)
                                        descendant:SetAttribute("OriginalMaterial", descendant.Material.Name)
                                end
                                
                                descendant.Material = Enum.Material.Neon
                                
                                if descendant.Name == "heart" or descendant.Name == "heartBorder" then
                                        descendant.Color = ROUGE_HEART_COLOR_1
                                        TweenService:Create(descendant, heartTweenInfo, {Color = ROUGE_HEART_COLOR_2}):Play()
                                else
                                        descendant.Color = ROUGE_BODY_COLOR_1
                                        TweenService:Create(descendant, pulseTweenInfo, {Color = ROUGE_BODY_COLOR_2}):Play()
                                end
                        end
                end
        end

        if rootPart then
                local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
                emitter.Name = "SuperSparkles"
                emitter.Texture = "rbxassetid://7336968051"
                emitter.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), 
                        ColorSequenceKeypoint.new(0.5, ROUGE_BODY_COLOR_1), 
                        ColorSequenceKeypoint.new(1, ROUGE_HEART_COLOR_1)
                })
                emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 2.5), NumberSequenceKeypoint.new(1, 0)})
                emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
                emitter.Lifetime = NumberRange.new(1.5, 3)
                emitter.Rate = 35
                emitter.Speed = NumberRange.new(4, 9)
                emitter.SpreadAngle = Vector2.new(360, 360)
                emitter.Acceleration = Vector3.new(0, 6, 0)
                emitter.LightEmission = 1
                emitter.Parent = rootPart

                local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
                light.Name = "SuperLight"
                light.Color = ROUGE_BODY_COLOR_1
                light.Range = 18
                light.Brightness = 3
                light.Parent = rootPart
                
                TweenService:Create(light, pulseTweenInfo, {Color = ROUGE_BODY_COLOR_2}):Play()
        end
end

local function applySuperTailsVisuals(character: Model)
        character:SetAttribute("IsSuperForm", true)
        if not character:HasTag("Super") then character:AddTag("Super") end
        local rootPart = character:FindFirstChild("HumanoidRootPart")

        for _, descendant in ipairs(character:GetDescendants()) do
                if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
                        if table.find(TAILS_FUR_PART_NAMES, descendant.Name) then
                                if not descendant:GetAttribute("OriginalColor") then
                                        descendant:SetAttribute("OriginalColor", descendant.Color)
                                        descendant:SetAttribute("OriginalMaterial", descendant.Material.Name)
                                        descendant:SetAttribute("OriginalReflectance", descendant.Reflectance)
                                end
                                
                                descendant.Material = Enum.Material.SmoothPlastic
                                descendant.Color = TAILS_SUPER_COLOR
                                descendant.Reflectance = 0.4
                        end
                end
        end

        if rootPart then
                local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
                highlight.Name = "SuperGlow"
                highlight.FillColor = TAILS_SUPER_COLOR
                highlight.OutlineColor = Color3.new(1, 1, 1)
                highlight.FillTransparency = 1 
                highlight.OutlineTransparency = 0
                highlight.Parent = character

                local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
                emitter.Name = "SuperSparkles"
                emitter.Texture = "rbxassetid://243666070" 
                emitter.Color = ColorSequence.new(TAILS_SUPER_COLOR)
                emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.2), NumberSequenceKeypoint.new(1, 0)})
                emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
                emitter.Lifetime = NumberRange.new(1, 1.5)
                emitter.Rate = 30
                emitter.Speed = NumberRange.new(5, 8)
                emitter.SpreadAngle = Vector2.new(360, 0)
                emitter.Acceleration = Vector3.new(0, 10, 0)
                emitter.LightEmission = 0.8
                emitter.Parent = rootPart

                local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
                light.Name = "SuperLight"
                light.Color = TAILS_SUPER_COLOR
                light.Range = 16
                light.Brightness = 2
                light.Parent = rootPart
        end
end

local function applySuperCreamVisuals(character: Model)
        character:SetAttribute("IsSuperForm", true)
        if not character:HasTag("Super") then character:AddTag("Super") end
        local rootPart = character:FindFirstChild("HumanoidRootPart")

        for _, descendant in ipairs(character:GetDescendants()) do
                if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
                        if table.find(CREAM_FUR_PART_NAMES, descendant.Name) then
                                processColorChange(descendant, CREAM_SUPER_COLOR, Enum.Material.SmoothPlastic)
                        end
                end
        end

        if rootPart then
                local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
                highlight.Name = "SuperGlow"
                highlight.FillColor = CREAM_SUPER_COLOR
                highlight.OutlineColor = Color3.new(1, 1, 1)
                highlight.FillTransparency = 0.5 
                highlight.OutlineTransparency = 0
                highlight.Parent = character

                local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
                emitter.Name = "SuperSparkles"
                emitter.Texture = "rbxassetid://243666070" 
                emitter.Color = ColorSequence.new(CREAM_SUPER_COLOR)
                emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.2), NumberSequenceKeypoint.new(1, 0)})
                emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
                emitter.Lifetime = NumberRange.new(1, 1.5)
                emitter.Rate = 30
                emitter.Speed = NumberRange.new(5, 8)
                emitter.SpreadAngle = Vector2.new(360, 0)
                emitter.Acceleration = Vector3.new(0, 10, 0)
                emitter.LightEmission = 0.8
                emitter.Parent = rootPart

                local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
                light.Name = "SuperLight"
                light.Color = CREAM_SUPER_COLOR
                light.Range = 16
                light.Brightness = 2
                light.Parent = rootPart
        end
end

local function applySuperBlazeVisuals(character: Model)
        character:SetAttribute("IsSuperForm", true)
        if not character:HasTag("Super") then character:AddTag("Super") end
        local rootPart = character:FindFirstChild("HumanoidRootPart")

        for _, descendant in ipairs(character:GetDescendants()) do
                if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
                        if table.find(BLAZE_FUR_PART_NAMES, descendant.Name) then
                                processColorChange(descendant, BLAZE_SUPER_COLOR, Enum.Material.SmoothPlastic)
                        elseif descendant.Name == "coat" then
                                processColorChange(descendant, BLAZE_COAT_COLOR, Enum.Material.SmoothPlastic)
                        elseif descendant.Name == "lowerCoat" or descendant.Name == "coatNeck" then
                                processColorChange(descendant, BLAZE_TRIM_COLOR, Enum.Material.SmoothPlastic)
                        end
                end
        end

        if rootPart then
                local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
                highlight.Name = "SuperGlow"
                highlight.FillColor = BLAZE_SUPER_COLOR
                highlight.OutlineColor = Color3.fromRGB(255, 50, 50) 
                highlight.FillTransparency = 0.5 
                highlight.OutlineTransparency = 0
                highlight.Parent = character

                local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
                emitter.Name = "SuperSparkles"
                emitter.Texture = "rbxassetid://243666070" 
                emitter.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), 
                        ColorSequenceKeypoint.new(0.5, BLAZE_SUPER_COLOR), 
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
                })
                emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.5), NumberSequenceKeypoint.new(1, 0)})
                emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
                emitter.Lifetime = NumberRange.new(1, 1.5)
                emitter.Rate = 35
                emitter.Speed = NumberRange.new(6, 10)
                emitter.SpreadAngle = Vector2.new(360, 0)
                emitter.Acceleration = Vector3.new(0, 15, 0) 
                emitter.LightEmission = 0.9
                emitter.Parent = rootPart

                local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
                light.Name = "SuperLight"
                light.Color = BLAZE_SUPER_COLOR
                light.Range = 18
                light.Brightness = 3
                light.Parent = rootPart
        end
end

local function applySuperKnucklesVisuals(character: Model)
        character:SetAttribute("IsSuperForm", true)
        if not character:HasTag("Super") then character:AddTag("Super") end
        local rootPart = character:FindFirstChild("HumanoidRootPart")

        for _, descendant in ipairs(character:GetDescendants()) do
                if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
                        if table.find(KNUCKLES_FUR_PART_NAMES, descendant.Name) then
                                processColorChange(descendant, KNUCKLES_SUPER_COLOR, Enum.Material.SmoothPlastic)
                        end
                end
        end

        if rootPart then
                local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
                highlight.Name = "SuperGlow"
                highlight.FillColor = KNUCKLES_SUPER_COLOR
                highlight.OutlineColor = Color3.new(1, 1, 1) 
                highlight.FillTransparency = 0.5 
                highlight.OutlineTransparency = 0
                highlight.Parent = character

                local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
                emitter.Name = "SuperSparkles"
                emitter.Texture = "rbxassetid://243666070" 
                emitter.Color = ColorSequence.new(KNUCKLES_SUPER_COLOR)
                emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.5), NumberSequenceKeypoint.new(1, 0)})
                emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
                emitter.Lifetime = NumberRange.new(1, 1.5)
                emitter.Rate = 30
                emitter.Speed = NumberRange.new(5, 8)
                emitter.SpreadAngle = Vector2.new(360, 0)
                emitter.Acceleration = Vector3.new(0, 10, 0) 
                emitter.LightEmission = 0.8
                emitter.Parent = rootPart

                local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
                light.Name = "SuperLight"
                light.Color = KNUCKLES_SUPER_COLOR
                light.Range = 16
                light.Brightness = 2
                light.Parent = rootPart
        end
end

local function applySuperSilverVisuals(character: Model)
        character:SetAttribute("IsSuperForm", true)
        if not character:HasTag("Super") then character:AddTag("Super") end
        local rootPart = character:FindFirstChild("HumanoidRootPart")

        for _, descendant in ipairs(character:GetDescendants()) do
                if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
                        if table.find(SILVER_FUR_PART_NAMES, descendant.Name) then
                                processColorChange(descendant, SILVER_SUPER_COLOR, Enum.Material.SmoothPlastic)
                        end
                end
        end

        if rootPart then
                local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
                highlight.Name = "SuperGlow"
                highlight.FillColor = SILVER_SUPER_COLOR
                highlight.OutlineColor = Color3.new(1, 1, 1) 
                highlight.FillTransparency = 0.5 
                highlight.OutlineTransparency = 0
                highlight.Parent = character

                local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
                emitter.Name = "SuperSparkles"
                emitter.Texture = "rbxassetid://243666070" 
                emitter.Color = ColorSequence.new(SILVER_SUPER_COLOR)
                emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1.5), NumberSequenceKeypoint.new(1, 0)})
                emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
                emitter.Lifetime = NumberRange.new(1, 1.5)
                emitter.Rate = 30
                emitter.Speed = NumberRange.new(5, 8)
                emitter.SpreadAngle = Vector2.new(360, 0)
                emitter.Acceleration = Vector3.new(0, 10, 0) 
                emitter.LightEmission = 0.8
                emitter.Parent = rootPart

                local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
                light.Name = "SuperLight"
                light.Color = SILVER_SUPER_COLOR
                light.Range = 16
                light.Brightness = 2
                light.Parent = rootPart
        end
end

local function applySuperMetalSonicVisuals(character: Model)
        character:SetAttribute("IsSuperForm", true)
        if not character:HasTag("Super") then character:AddTag("Super") end
        local rootPart = character:FindFirstChild("HumanoidRootPart")

        for _, descendant in ipairs(character:GetDescendants()) do
                if descendant:IsA("BasePart") or descendant:IsA("MeshPart") then
                        if table.find(METALSONIC_FUR_PART_NAMES, descendant.Name) then
                                processColorChange(descendant, METALSONIC_SUPER_COLOR, Enum.Material.SmoothPlastic)
                        end
                end
        end

        if rootPart then
                local highlight = character:FindFirstChild("SuperGlow") or Instance.new("Highlight")
                highlight.Name = "SuperGlow"
                highlight.FillColor = METALSONIC_SUPER_COLOR
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255) 
                highlight.FillTransparency = 0.4 
                highlight.OutlineTransparency = 0
                highlight.Parent = character

                local emitter = rootPart:FindFirstChild("SuperSparkles") or Instance.new("ParticleEmitter")
                emitter.Name = "SuperSparkles"
                emitter.Texture = "rbxassetid://243666070" 
                emitter.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), 
                        ColorSequenceKeypoint.new(0.5, METALSONIC_SUPER_COLOR), 
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 0))
                })
                emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 2.0), NumberSequenceKeypoint.new(1, 0)})
                emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
                emitter.Lifetime = NumberRange.new(0.8, 1.5)
                emitter.Rate = 40
                emitter.Speed = NumberRange.new(8, 12)
                emitter.SpreadAngle = Vector2.new(360, 360)
                emitter.Acceleration = Vector3.new(0, 5, 0) 
                emitter.LightEmission = 1
                emitter.Parent = rootPart

                local light = rootPart:FindFirstChild("SuperLight") or Instance.new("PointLight")
                light.Name = "SuperLight"
                light.Color = METALSONIC_SUPER_COLOR
                light.Range = 20
                light.Brightness = 3
                light.Parent = rootPart
        end
end

-- ============================================================================

local function triggerSuperForm(player: Player, character: Model, emeralds: {Instance})
        if _G.LogGameEvent then
                _G.LogGameEvent("SuperForm", player, "Activada con las 7 esmeraldas")
        end

        local rootPart = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
        if not rootPart or not humanoid or not animator then return end

        humanoid.WalkSpeed = 0
        humanoid.JumpPower = 0

        local orbitCenter = character:FindFirstChild("OrbitCenter")
        if orbitCenter then
                local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                for _, emerald in ipairs(emeralds) do
                        local primary = emerald.PrimaryPart or emerald:FindFirstChildWhichIsA("BasePart")
                        if primary then
                                local weld = primary:FindFirstChild("OrbitWeld")
                                if weld then
                                        TweenService:Create(weld, tweenInfo, {C0 = CFrame.new(0,0,0)}):Play()
                                end
                        end
                        for _, p in ipairs(emerald:GetDescendants()) do
                                if p:IsA("BasePart") or p:IsA("Decal") then
                                        TweenService:Create(p, tweenInfo, {Transparency = 1}):Play()
                                end
                        end
                end
        end

        local startSfx = Instance.new("Sound")
        startSfx.Name = "TransformStart"
        startSfx.SoundId = SOUND_TRANSFORM_START
        startSfx.Volume = 2
        startSfx.Parent = rootPart
        startSfx:Play()
        Debris:AddItem(startSfx, 5)

        local anim = Instance.new("Animation")
        anim.AnimationId = TRANSFORM_ANIM_ID
        local track = animator:LoadAnimation(anim)
        track.Priority = Enum.AnimationPriority.Action4
        track:Play()

        local transformed = false

        track:GetMarkerReachedSignal("No music"):Connect(function()
                local mainSounds = game:GetService("SoundService"):FindFirstChild("mainSounds")
                if mainSounds then
                        for _, s in ipairs(mainSounds:GetChildren()) do
                                if s:IsA("Sound") then s.Volume = 0 end
                        end
                end
                local silenceSfx = Instance.new("Sound")
                silenceSfx.Name = "SilenceSfx"
                silenceSfx.SoundId = SOUND_NO_MUSIC
                silenceSfx.Volume = 2.5
                silenceSfx.Parent = rootPart
                silenceSfx:Play()
                Debris:AddItem(silenceSfx, 6)
        end)

        track:GetMarkerReachedSignal("Super"):Connect(function()
                if not transformed then
                        transformed = true
                        
                        local charType = "amy"
                        
                        if CollectionService:HasTag(character, "shadow") then charType = "shadow" applySuperShadowVisuals(character)
                        elseif CollectionService:HasTag(character, "rouge") then charType = "rouge" applySuperRougeVisuals(character)
                        elseif CollectionService:HasTag(character, "fiona") then charType = "fiona"
                        elseif CollectionService:HasTag(character, "tails") then charType = "tails" applySuperTailsVisuals(character)
                        elseif CollectionService:HasTag(character, "cream") then charType = "cream" applySuperCreamVisuals(character)
                        elseif CollectionService:HasTag(character, "blaze") then charType = "blaze" applySuperBlazeVisuals(character)
                        elseif CollectionService:HasTag(character, "knuckles") then charType = "knuckles" applySuperKnucklesVisuals(character)
                        elseif CollectionService:HasTag(character, "whisper") then charType = "silver" applySuperSilverVisuals(character) -- Whisper usa super visuals de Silver
                        elseif CollectionService:HasTag(character, "tangle") then charType = "silver" applySuperSilverVisuals(character) -- Tangle usa super visuals de Silver
                        elseif CollectionService:HasTag(character, "silver") then charType = "silver" applySuperSilverVisuals(character)
                        elseif CollectionService:HasTag(character, "metalsonic") then charType = "metalsonic" applySuperMetalSonicVisuals(character)
                        elseif CollectionService:HasTag(character, "sally") or CollectionService:HasTag(character, "sallytrue") or CollectionService:HasTag(character, "sallyspect") then charType = "sally"
                        elseif CollectionService:HasTag(character, "eggman") then charType = "eggman"
                        elseif CollectionService:HasTag(character, "sonic") then charType = "sonic" applySuperSonicVisuals(character)
                        end

                        local AmyMusicManager = require(ServerScriptService.modules:FindFirstChild("AmyMusicManager"))
                        if AmyMusicManager then
                                AmyMusicManager.triggerSuperMode(player, character)
                                
                                local mainSounds = game:GetService("SoundService"):FindFirstChild("mainSounds")
                                local soundService = game:GetService("SoundService")
                                local superTheme = (mainSounds and mainSounds:FindFirstChild("Super_Amy_Theme")) or soundService:FindFirstChild("Super_Amy_Theme")
                                
                                if superTheme then
                                        local choices = SUPER_LMS_MUSIC[charType] or SUPER_LMS_MUSIC["amy"]
                                        local selectedMusic = choices[math.random(1, #choices)]
                                        
                                        superTheme:Stop()
                                        superTheme.SoundId = selectedMusic.id
                                        superTheme.Volume = selectedMusic.volume
                                        superTheme.PlaybackSpeed = selectedMusic.speed or 1
                                        superTheme:Play()
                                end
                        end
                end
        end)

        track.Stopped:Connect(function()
                if not transformed then
                        transformed = true
                        local charType = "amy"
                        
                        if CollectionService:HasTag(character, "shadow") then charType = "shadow" applySuperShadowVisuals(character)
                        elseif CollectionService:HasTag(character, "rouge") then charType = "rouge" applySuperRougeVisuals(character)
                        elseif CollectionService:HasTag(character, "fiona") then charType = "fiona"
                        elseif CollectionService:HasTag(character, "tails") then charType = "tails" applySuperTailsVisuals(character)
                        elseif CollectionService:HasTag(character, "cream") then charType = "cream" applySuperCreamVisuals(character)
                        elseif CollectionService:HasTag(character, "blaze") then charType = "blaze" applySuperBlazeVisuals(character)
                        elseif CollectionService:HasTag(character, "knuckles") then charType = "knuckles" applySuperKnucklesVisuals(character)
                        elseif CollectionService:HasTag(character, "whisper") then charType = "silver" applySuperSilverVisuals(character) -- [FIX E5] Whisper usa super visuals de Silver
                        elseif CollectionService:HasTag(character, "tangle") then charType = "silver" applySuperSilverVisuals(character) -- [FIX E5] Tangle usa super visuals de Silver
                        elseif CollectionService:HasTag(character, "silver") then charType = "silver" applySuperSilverVisuals(character)
                        elseif CollectionService:HasTag(character, "metalsonic") then charType = "metalsonic" applySuperMetalSonicVisuals(character)
                        elseif CollectionService:HasTag(character, "sally") or CollectionService:HasTag(character, "sallytrue") or CollectionService:HasTag(character, "sallyspect") then charType = "sally"
                        elseif CollectionService:HasTag(character, "eggman") then charType = "eggman"
                        elseif CollectionService:HasTag(character, "sonic") then charType = "sonic" applySuperSonicVisuals(character)
                        end
                        
                        local AmyMusicManager = require(ServerScriptService.modules:FindFirstChild("AmyMusicManager"))
                        if AmyMusicManager then 
                                AmyMusicManager.triggerSuperMode(player, character) 
                                
                                local mainSounds = game:GetService("SoundService"):FindFirstChild("mainSounds")
                                local soundService = game:GetService("SoundService")
                                local superTheme = (mainSounds and mainSounds:FindFirstChild("Super_Amy_Theme")) or soundService:FindFirstChild("Super_Amy_Theme")
                                
                                if superTheme then
                                        local choices = SUPER_LMS_MUSIC[charType] or SUPER_LMS_MUSIC["amy"]
                                        local selectedMusic = choices[math.random(1, #choices)]
                                        
                                        superTheme:Stop()
                                        superTheme.SoundId = selectedMusic.id
                                        superTheme.Volume = selectedMusic.volume
                                        superTheme.PlaybackSpeed = selectedMusic.speed or 1
                                        superTheme:Play()
                                end
                        end
                end
                
                if anim then anim:Destroy() end

                humanoid.WalkSpeed = 36
                humanoid.JumpPower = 75
                
                task.spawn(function()
                        while character and character.Parent and humanoid and humanoid.Health > 0 and not character:HasTag("dead") do
                                task.wait(0.5)
                        end
                        
                        if character and character:HasTag("Super") then
                                character:RemoveTag("Super")
                                character:SetAttribute("IsSuperForm", nil)
                                
                                local glow = character:FindFirstChild("SuperGlow")
                                if glow then glow:Destroy() end
                                if rootPart then
                                        local sparkles = rootPart:FindFirstChild("SuperSparkles")
                                        local light = rootPart:FindFirstChild("SuperLight")
                                        if sparkles then sparkles:Destroy() end
                                        if light then light:Destroy() end
                                end
                                
                                local AmyMusicManager = require(ServerScriptService.modules:FindFirstChild("AmyMusicManager"))
                                if AmyMusicManager then
                                        AmyMusicManager.deactivateSuperMode()
                                end
                                
                                -- [FIX DEVOLUCIÓN V2] Al terminar la Super Forma las 7 esmeraldas
                                -- vuelven al mundo como esmeraldas NUEVAS (los clones absorbidos se
                                -- destruyen justo después). La versión antigua re-parentaba esos
                                -- clones ya fundidos, pero como se destruían al instante ese código
                                -- estaba muerto y las esmeraldas jamás regresaban de verdad.
                                if not _G.globalEmeraldsCollected then _G.globalEmeraldsCollected = 0 end
                                _G.globalEmeraldsCollected = 0
                                
                                if rounds.inProgress() then
                                        local scatterPos = (rootPart and rootPart.Position)
                                                or (character.PrimaryPart and character.PrimaryPart.Position)
                                        if scatterPos then
                                                spawnThrownEmeralds(scatterPos)
                                        end
                                end
                        end
                end)
                
                for _, emerald in ipairs(emeralds) do
                        emerald:Destroy()
                end
                if orbitCenter then orbitCenter:Destroy() end
        end)
end

local function collectEmerald(player, character, emerald): boolean
        if not emerald or not emerald.Parent then return false end
        if emerald:GetAttribute("Collected") then return false end
        
        if character:GetAttribute("IsAmyPrime") then return false end
        
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if not rootPart then return false end
        
        emerald:SetAttribute("Collected", true)
        
        --[FIX ANTI-CHEAT & HITBOX DESYNC]
        -- Guardamos el nombre y destruimos la esmeralda real de Workspace INMEDIATAMENTE.
        -- Esto evita que el servidor congele tu posición física al intentar soldar un objeto externo a ti.
        local emeraldName = emerald.Name
        emerald:Destroy()
        activeWorldEmeralds[emerald] = nil
        
        if not _G.globalEmeraldsCollected then _G.globalEmeraldsCollected = 0 end
        _G.globalEmeraldsCollected += 1
        
        if _G.LogGameEvent then
                _G.LogGameEvent("Emerald", player, emeraldName .. " (" .. _G.globalEmeraldsCollected .. "/7)")
        end
        
        local emSound = Instance.new("Sound")
        emSound.SoundId = EMERALD_COLLECT_SOUND
        emSound.Volume = 2
        local soundEffectsGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
        if soundEffectsGroup then
                emSound.SoundGroup = soundEffectsGroup
        end
        emSound.Parent = rootPart
        emSound:Play()
        Debris:AddItem(emSound, 4)
        
        local orbitCenter = character:FindFirstChild("OrbitCenter")
        if not orbitCenter then
                orbitCenter = Instance.new("Part")
                orbitCenter.Name = "OrbitCenter"
                orbitCenter.Size = Vector3.new(0.1, 0.1, 0.1)
                orbitCenter.Transparency = 1
                orbitCenter.CanCollide = false
                orbitCenter.Massless = true
                orbitCenter.Parent = character
                
                local centerWeld = Instance.new("Motor6D")
                centerWeld.Name = "CenterWeld"
                centerWeld.Part0 = rootPart
                centerWeld.Part1 = orbitCenter
                centerWeld.Parent = orbitCenter
        end
        
        -- [CLON VISUAL]: Creamos una copia inofensiva desde los Assets para que orbite
        local asset = getEmeraldAsset(emeraldName)
        if asset then
                local fakeEmerald = asset:Clone()
                fakeEmerald.Parent = character
                
                local emeraldPrimary = fakeEmerald.PrimaryPart or fakeEmerald:FindFirstChildWhichIsA("BasePart")
                
                -- Limpiamos scripts de sonido en el clon visual
                if emeraldPrimary then
                        local proxSound = emeraldPrimary:FindFirstChild("ProximitySound")
                        if proxSound then proxSound:Destroy() end
                end
                
                for _, part in ipairs(fakeEmerald:GetDescendants()) do
                        if part:IsA("BasePart") then
                                if emeraldPrimary and part ~= emeraldPrimary then
                                        local w = Instance.new("WeldConstraint")
                                        w.Part0 = emeraldPrimary
                                        w.Part1 = part
                                        w.Parent = part
                                end
                                
                                -- Forzamos propiedades inofensivas a todas las partes de la copia
                                part.Anchored = false
                                part.CanCollide = false
                                part.Massless = true
                                part.CanTouch = false 
                                part.CanQuery = false
                        end
                end
                
                if emeraldPrimary then
                        local emeraldWeld = Instance.new("Weld")
                        emeraldWeld.Name = "OrbitWeld"
                        emeraldWeld.Part0 = orbitCenter
                        emeraldWeld.Part1 = emeraldPrimary
                        emeraldWeld.Parent = emeraldPrimary
                end
                
                arrangeEmeralds(character)
        end

        if _G.globalEmeraldsCollected >= 7 then
                -- [FIX E10] whisper y tangle tienen visuals y música de super: ahora
                -- también pueden transformarse (antes quedaban fuera por accidente).
                local canTransform = CollectionService:HasTag(character, "shadow") or 
                   CollectionService:HasTag(character, "rouge") or 
                   CollectionService:HasTag(character, "tails") or
                   CollectionService:HasTag(character, "cream") or
                   CollectionService:HasTag(character, "blaze") or
                   CollectionService:HasTag(character, "knuckles") or
                   CollectionService:HasTag(character, "silver") or
                   CollectionService:HasTag(character, "metalsonic") or
                   CollectionService:HasTag(character, "eggman") or
                   CollectionService:HasTag(character, "whisper") or
                   CollectionService:HasTag(character, "tangle") or
                   CollectionService:HasTag(character, "sonic")
                
                if canTransform then
                        for _, p in ipairs(Players:GetPlayers()) do
                                local c = p.Character
                                if c then
                                        for _, child in ipairs(c:GetChildren()) do
                                                if table.find(EMERALD_NAMES, child.Name) then
                                                        child:Destroy()
                                                end
                                        end
                                end
                        end
                        
                        local fakeEmeraldsToAbsorb = {}
                        for i, emName in ipairs(EMERALD_NAMES) do
                                local fAsset = getEmeraldAsset(emName)
                                if fAsset then
                                        local fakeEm = fAsset:Clone()
                                        local fakePrimary = fakeEm.PrimaryPart or fakeEm:FindFirstChildWhichIsA("BasePart")
                                        
                                        for _, p in ipairs(fakeEm:GetDescendants()) do
                                                if p:IsA("BasePart") then
                                                        if fakePrimary and p ~= fakePrimary then
                                                                local w = Instance.new("WeldConstraint")
                                                                w.Part0 = fakePrimary
                                                                w.Part1 = p
                                                                w.Parent = p
                                                        end
                                                        p.Anchored = false
                                                        p.CanCollide = false
                                                        p.Massless = true
                                                        p.CanTouch = false
                                                end
                                        end
                                        
                                        fakeEm.Parent = character
                                        if fakePrimary then
                                                local weld = Instance.new("Weld")
                                                weld.Name = "OrbitWeld"
                                                weld.Part0 = orbitCenter
                                                weld.Part1 = fakePrimary
                                                
                                                local angle = (i / 7) * math.pi * 2
                                                local x = math.cos(angle) * ORBIT_RADIUS
                                                local z = math.sin(angle) * ORBIT_RADIUS
                                                weld.C0 = CFrame.new(x, 0, z) * CFrame.Angles(0, -angle, 0)
                                                weld.Parent = fakePrimary
                                        end
                                        table.insert(fakeEmeraldsToAbsorb, fakeEm)
                                end
                        end
                        
                        triggerSuperForm(player, character, fakeEmeraldsToAbsorb)
                else
                        -- [V3] La 7ª la tomó alguien que NO puede transformarse: las
                        -- esmeraldas vuelan de vuelta al mundo para que otro las intente
                        -- (el contador global se reinicia dentro de scatterAllOrbitEmeralds).
                        scatterAllOrbitEmeralds(rootPart.Position)
                end
        end
        
        return true
end

-- ============================================================================
-- RECOLECCIÓN (Touched del servidor + remote validado como respaldo)
-- ============================================================================

tryCollect = function(player: Player, emerald: Instance): boolean
        if not emerald or not emerald.Parent then return false end
        if emerald:GetAttribute("Collected") then return false end
        
        -- [FIX EXPLOIT E1] Solo acepta esmeraldas REALES registradas por este
        -- script: el remote ya no puede destruir modelos arbitrarios ni inflar
        -- el contador con clones orbitales de otros jugadores.
        if not activeWorldEmeralds[emerald] then return false end
        if not table.find(EMERALD_NAMES, emerald.Name) then return false end
        
        local char = player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return false end
        
        -- Validaciones de estado
        if char:HasTag("exe") or char:HasTag("minion") or char:HasTag("dead") or char:HasTag("downed") then return false end
        if not CollectionService:HasTag(char, "alive") then return false end
        
        -- CHECK DE SEGURIDAD (Distancia, margen por lag)
        local root = char.HumanoidRootPart
        local primary = resolvePrimary(emerald)
        local emeraldPos = (primary and primary.Position) or emerald:GetPivot().Position
        local distance = (root.Position - emeraldPos).Magnitude
        if distance > 20 then return false end
        
        if collectEmerald(player, char, emerald) then
                releaseSlot(emerald)
                return true
        end
        return false
end

-- ============================================================================
-- SPAWN DE ESMERALDAS
-- ============================================================================

local function spawnEmerald(): boolean
        if #unspawnedEmeralds == 0 then return false end
        
        local currentMap = maps.get(true)
        if not currentMap then return false end
        
        local slots = getRingSlots(currentMap)
        local spawnPoint = pickSlot(slots, currentMap)
        if not spawnPoint then return false end
        
        local emeraldIndex = math.random(1, #unspawnedEmeralds)
        local emeraldName = unspawnedEmeralds[emeraldIndex]
        
        local asset = getEmeraldAsset(emeraldName)
        if not asset then return false end
        
        table.remove(unspawnedEmeralds, emeraldIndex)
        
        -- [V3 RING-SLOT] La esmeralda TOMA el slot del ring: los rings que estén
        -- en ese spawn se destruyen (el spawner de rounds.luau no repone nada ahí
        -- mientras viva la esmeralda gracias al tag) y al recogerla se clona un
        -- "red ring" nuevo tras RING_RESPAWN_DELAY.
        for _, child in ipairs(spawnPoint:GetChildren()) do
                if child:IsA("Model") then
                        child:Destroy()
                end
        end
        CollectionService:AddTag(spawnPoint, SLOT_TAG)
        occupiedSlots[spawnPoint] = true
        
        local emeraldClone = asset:Clone()
        local primary = hardenWorldEmerald(emeraldClone, true, false)
        if not primary then
                -- sin parte física no hay esmeralda: devolver el slot y el nombre
                CollectionService:RemoveTag(spawnPoint, SLOT_TAG)
                occupiedSlots[spawnPoint] = nil
                table.insert(unspawnedEmeralds, emeraldName)
                return false
        end
        
        emeraldClone:PivotTo(CFrame.new(spawnPoint.Position + Vector3.new(0, 3, 0)))
        emeraldClone.Parent = workspace
        table.insert(activeSpawns, emeraldClone)
        activeWorldEmeralds[emeraldClone] = true
        emeraldSlotOf[emeraldClone] = spawnPoint
        
        currentSpawnedEmerald = emeraldClone 
        
        armEmeraldTouch(emeraldClone)
        
        local proxSound = Instance.new("Sound")
        proxSound.Name = "ProximitySound"
        proxSound.SoundId = EMERALD_PROXIMITY_SOUND
        proxSound.Volume = 1
        proxSound.Looped = true
        proxSound.RollOffMode = Enum.RollOffMode.Linear
        proxSound.RollOffMinDistance = 5
        proxSound.RollOffMaxDistance = 25
        
        local soundEffectsGroup = game:GetService("SoundService"):FindFirstChild("soundEffects")
        if soundEffectsGroup then
                proxSound.SoundGroup = soundEffectsGroup
        end
        
        proxSound.Parent = primary
        proxSound:Play()
        
        return true
end

-- ============================================================================
-- LISTENER REMOTO (VALIDACIÓN SERVIDOR)
-- ============================================================================

-- [FIX EXPLOIT E1] El remote queda solo como RESPALDO (la detección real es
-- el Touched del servidor). Antes aceptaba CUALQUIER instancia: un exploiter
-- podía pasar cualquier modelo cercano y el servidor lo destruía. Ahora
-- tryCollect exige que sea una esmeralda real registrada por este script.
actionsRemote.OnServerEvent:Connect(function(player, action, emeraldInstance)
    -- [V4] pcall: ni un payload explotador puede tumbar el handler del remote
    local ok, err = pcall(function()
        if action == "emeraldCollected" then
            if typeof(emeraldInstance) ~= "Instance" or not emeraldInstance:IsA("Model") then return end
            if not emeraldInstance.Parent then return end
            
            if not activeWorldEmeralds[emeraldInstance] then
                warn("[ANTICHEAT] " .. player.Name .. " intentó recoger '" .. tostring(emeraldInstance.Name) .. "' (no es una esmeralda activa).")
                return
            end
            
            tryCollect(player, emeraldInstance)
        end
    end)
    if not ok then
        warn("[ChaosEmeralds] ERROR en remote actions (ignorado): " .. tostring(err))
    end
end)

local function onRoundStarted()
        if spawnerThread then task.cancel(spawnerThread) spawnerThread = nil end
        if orbitThread then orbitThread:Disconnect() orbitThread = nil end
        
        for _, obj in ipairs(workspace:GetChildren()) do
                if table.find(EMERALD_NAMES, obj.Name) then
                        obj:Destroy()
                end
        end

        unspawnedEmeralds = table.clone(EMERALD_NAMES)
        activeSpawns = {}
        activeWorldEmeralds = {}
        emeraldSlotOf = {}
        currentSpawnedEmerald = nil
        globalEmeraldsCollected = 0 
        
        -- [FIX E2] El contador GLOBAL también se resetea entre rondas: antes solo
        -- se reseteaba la variable local y una ronda que terminara 4/7 hacía que
        -- la siguiente empezara en 4/7.
        _G.globalEmeraldsCollected = 0
        resetSlotState()
        
        local willSpawn = false
        
        if TEST_MODE then
                willSpawn = true
        elseif ENABLE_ROOM_MECHANIC then
                local roll = math.random(1, 100)
                if roll <= SPAWN_CHANCE then
                        willSpawn = true
                end
                
                task.delay(25, function()
                        if rounds.inProgress() then
                                if willSpawn then
                                        replication.handleReplication(nil, "gamemodeMessage", "THE CHAOS EMERALDS HAVE APPEARED!")
                                else
                                        replication.handleReplication(nil, "gamemodeMessage", "THE EMERALDS REMAIN DORMANT...")
                                end
                        end
                end)
        end
        
        if not willSpawn then return end
        
        spawnerThread = task.spawn(function()
                -- [V4] pcall: el bucle de spawn no puede morir en silencio
                local ok, err = pcall(function()
                        task.wait(5) 
                        
                        while #unspawnedEmeralds > 0 do
                                local spawned = spawnEmerald()
                                
                                if spawned == false then
                                        if #activeSpawns == 0 then
                                                warn("[ChaosEmeralds] Este mapa no tiene slots de rings/emeraldSpawns: sistema en reposo esta ronda.")
                                                break
                                        end
                                        -- todos los slots ocupados: esperar a que una esmeralda se recoja
                                        task.wait(SPAWN_DELAY)
                                        continue
                                end
                                
                                while currentSpawnedEmerald and currentSpawnedEmerald.Parent and not currentSpawnedEmerald:GetAttribute("Collected") do
                                        task.wait(0.5)
                                end
                                
                                task.wait(SPAWN_DELAY)
                        end
                end)
                if not ok then
                        warn("[ChaosEmeralds] ERROR en el spawner (detenido, la ronda sigue): " .. tostring(err))
                end
        end)
        
        orbitThread = RunService.Heartbeat:Connect(function()
                -- [V4] pcall: este callback corre cada frame; un error aquí no debe spamear ni romper nada
                local ok, err = pcall(function()
                        for _, player in ipairs(Players:GetPlayers()) do
                                local char = player.Character
                                if char then
                                        local orbitCenter = char:FindFirstChild("OrbitCenter")
                                        if orbitCenter then
                                                local centerWeld = orbitCenter:FindFirstChild("CenterWeld")
                                                if centerWeld and centerWeld:IsA("Motor6D") then
                                                        local currentAngle = tick() * ORBIT_SPEED
                                                        local bobbing = math.sin(tick() * 3) * 0.6
                                                        centerWeld.C0 = CFrame.new(0, 1.5 + bobbing, 0) * CFrame.Angles(0, currentAngle, 0)
                                                end
                                        end
                                end
                        end
                end)
                if not ok then
                        warn("[ChaosEmeralds] ERROR en orbit Heartbeat (ignorado): " .. tostring(err))
                end
        end)
end

-- [V4] Conexión blindada: cualquier error del sistema de esmeraldas queda
-- atrapado y reportado SIN romper la ronda ni el resto del juego.
roundStarted.Event:Connect(function()
        local ok, err = pcall(onRoundStarted)
        if not ok then
                warn("[ChaosEmeralds] ERROR en roundStarted (la ronda NO se rompe): " .. tostring(err))
        end
end)

local function onRoundEnded()
        if spawnerThread then task.cancel(spawnerThread) spawnerThread = nil end
        if orbitThread then orbitThread:Disconnect() orbitThread = nil end
        
        for _, emerald in ipairs(activeSpawns) do
                if emerald and emerald.Parent then
                        emerald:Destroy()
                end
        end
        
        for _, obj in ipairs(workspace:GetChildren()) do
                if table.find(EMERALD_NAMES, obj.Name) then
                        obj:Destroy()
                end
        end
        
        activeSpawns = {}
        activeWorldEmeralds = {}
        emeraldSlotOf = {}
        currentSpawnedEmerald = nil
        globalEmeraldsCollected = 0 
        
        -- [FIX E2] reset del contador global también al terminar la ronda
        _G.globalEmeraldsCollected = 0
        resetSlotState()
end

roundEnded.Event:Connect(function()
        local ok, err = pcall(onRoundEnded)
        if not ok then
                warn("[ChaosEmeralds] ERROR en roundEnded (ignorado): " .. tostring(err))
        end
end)

print("[ChaosEmeralds] V4 listo — handlers conectados, esperando roundStarted. ENABLE_ROOM_MECHANIC=" .. tostring(ENABLE_ROOM_MECHANIC))