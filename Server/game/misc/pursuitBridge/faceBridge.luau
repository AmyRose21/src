--!strict
-- [PUENTE PURSUITCORE] faceBridge ============================================
-- TD-native FacialExpressions system (TD had none). Faithful to the ORIGINAL
-- PursuitCore FacialExpressionsModule + DamageModule behaviour:
--
--   * On damage > 0  -> "Hurt" face for 3 seconds.
--   * After the 3s   -> revert: Humanoid attribute "Downs" > 0  -> Neutral
--                                          "Downs" == 0         -> LastLife
--     ("Downs" = remaining downs. 1 = never downed yet. 0 = used the down /
--     on the last stretch, exactly like the original's kill/down award logic
--     in DamageModule line ~290.)
--   * First time downed (TD isDowned) -> "Downs" 1 -> 0.
--   * Dead (TD isDead / health 0)      -> "Dead" face, permanently.
--   * On attach                       -> "Neutral".
--
-- Face target: the nested PursuitCore rig's "Face" part, whose child Decal
-- "Face" has its .Texture swapped (Character.Face.Face in the original).
--
-- Faces table source (first hit wins, like the original reading
-- ServerStorage.CharacterFolders.Users.<Char>):
--   1. ServerStorage.characters.<tdname>.FacialExpressions (ModuleScript)
--   2. pursuitStandard.REGISTRY[<tdname>].faces (the user-provided table)
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")

local Bridge = {} -- faceBridge
local active = {} -- [player] = state

local function loadStandard(): any
        local ServerScriptService = game:GetService("ServerScriptService")
        local gameFolder = ServerScriptService:FindFirstChild("game")
        if not gameFolder then
                return nil
        end
        local misc = gameFolder:FindFirstChild("misc")
        if not misc then
                return nil
        end
        local bridgeFolder = misc:FindFirstChild("pursuitBridge")
        if not bridgeFolder then
                return nil
        end
        local standardModule = bridgeFolder:FindFirstChild("pursuitStandard")
        if not standardModule then
                return nil
        end
        local ok, standard = pcall(function()
                return require(standardModule)
        end)
        if ok then
                return standard
        end
        return nil
end

-- Load the faces table for a character (ModuleScript in the container first).
local function loadFaces(tdName: string): {[string]: string}?
        local standard = loadStandard()
        local config = standard and standard.getConfig(tdName)
        if not config then
                return nil
        end
        -- [FIX SESION 12] resolveParts encuentra el ModuleScript FacialExpressions en
        -- CUALQUIER estructura: contenedor unico, hermano con el mismo nombre (la
        -- estructura real del usuario) o dentro del propio rig.
        if standard and standard.resolveParts then
                local okParts, parts = pcall(function()
                        return standard.resolveParts(tdName)
                end)
                if okParts and parts and parts.facesModule then
                        local ok, faces = pcall(function()
                                return require(parts.facesModule)
                        end)
                        if ok and type(faces) == "table" and faces.Neutral then
                                return faces
                        end
                end
        end
        local charactersFolder = ServerStorage:FindFirstChild("characters")
        if charactersFolder then
                local container = charactersFolder:FindFirstChild(tdName)
                if not container then
                        -- case-insensitive fallback
                        for _, child in ipairs(charactersFolder:GetChildren()) do
                                if string.lower(child.Name) == string.lower(tdName) then
                                        container = child
                                        break
                                end
                        end
                end
                if container then
                        local module = container:FindFirstChild("FacialExpressions")
                        if module and module:IsA("ModuleScript") then
                                local ok, faces = pcall(function()
                                        return require(module)
                                end)
                                if ok and type(faces) == "table" and faces.Neutral then
                                        return faces
                                end
                        end
                end
        end
        return config.faces
end

-- Find the Face part + Decal inside the rig (Character.Face.Face in origin).
local function findFaceDecal(rig: Instance?): (BasePart?, Decal?)
        if not rig then
                return nil, nil
        end
        local facePart = rig:FindFirstChild("Face")
        if not facePart or not facePart:IsA("BasePart") then
                facePart = rig:FindFirstChild("Face", true) :: any
        end
        if not facePart or not facePart:IsA("BasePart") then
                return nil, nil
        end
        local decal = facePart:FindFirstChild("Face")
        if decal and decal:IsA("Decal") then
                return facePart, decal
        end
        -- fallback: any Decal child
        for _, child in ipairs(facePart:GetChildren()) do
                if child:IsA("Decal") then
                        return facePart, child
                end
        end
        return facePart, nil
end

local function setFace(state: any, faceName: string, reason: string)
        local decal = state.decal
        if not decal or not decal.Parent then
                return
        end
        local textureId = state.faces and state.faces[faceName]
        if not textureId or textureId == decal.Texture then
                return
        end
        decal.Texture = textureId
        state.currentState = faceName
end

-- Schedule the post-Hurt revert exactly like the original module:
-- task.delay(3) -> if Downs > 0 then Neutral else LastLife.
local function scheduleRevert(state: any, delaySeconds: number)
        state.revertToken += 1
        local myToken = state.revertToken
        task.delay(delaySeconds, function()
                if not state or state.revertToken ~= myToken then
                        return -- a newer face event superseded us
                end
                local humanoid = state.humanoid
                local downs = 1
                if humanoid then
                        local attr = humanoid:GetAttribute("Downs")
                        if type(attr) == "number" then
                                downs = attr
                        end
                end
                if downs > 0 then
                        setFace(state, "Neutral", "revert")
                else
                        setFace(state, "LastLife", "revert-lastlife")
                end
        end)
end

function Bridge.attach(player: Player, tdName: string, rig: Model?)
        if not player or not player.Parent then
                return
        end
        Bridge.detach(player)

        local character = player.Character
        if not character then
                return
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local displayFolder = displayPlayers and displayPlayers:FindFirstChild(player.Name)
        if not displayFolder or not humanoid then
                return
        end
        local healthValue = displayFolder:FindFirstChild("health")
        if not healthValue or not healthValue:IsA("NumberValue") then
                return
        end

        local faces = loadFaces(tdName)
        if not faces then
                return -- this character has no FacialExpressions (bridge stays off)
        end

        local facePart, decal = findFaceDecal(rig or character)
        if not decal then
                warn("[PursuitCore][faceBridge] " .. tdName .. " tiene tabla de caras pero el rig no tiene Face/Face Decal. Revisa el modelo.")
                return
        end

        local state = {
                player = player,
                character = character,
                humanoid = humanoid,
                rig = rig,
                decal = decal,
                faces = faces,
                displayFolder = displayFolder,
                currentState = "Neutral",
                revertToken = 0,
                conns = {},
        }

        -- 1) damage -> Hurt 3s (any decrease of the REAL health; covers TD hits
        --    and pursuit-reinjected damage alike, one single trigger surface)
        state.conns[#state.conns + 1] = healthValue.Changed:Connect(function(newValue: number)
                if newValue >= (state.lastHealth or newValue) then
                        state.lastHealth = newValue
                        return
                end
                state.lastHealth = newValue
                if newValue <= 0 then
                        setFace(state, "Dead", "health0")
                        return
                end
                setFace(state, "Hurt", "damaged")
                scheduleRevert(state, 3) -- same duration as DamageModule (line 266)
        end)
        state.lastHealth = healthValue.Value

        -- 2) first downed -> Downs 1 -> 0 (the "used the down" moment)
        state.conns[#state.conns + 1] = displayFolder:GetAttributeChangedSignal("isDowned"):Connect(function()
                local isDownedNow = displayFolder:GetAttribute("isDowned")
                if isDownedNow == true then
                        local downs = humanoid:GetAttribute("Downs")
                        if type(downs) == "number" and downs > 0 then
                                humanoid:SetAttribute("Downs", 0)
                                -- original behaviour: after a Hurt, a player with Downs == 0
                                -- rests on LastLife; refresh while he is on the floor
                                setFace(state, "Hurt", "downed")
                                scheduleRevert(state, 3)
                        end
                end
        end)

        -- 3) dead -> Dead face, permanently (cancel pending reverts)
        state.conns[#state.conns + 1] = displayFolder:GetAttributeChangedSignal("isDead"):Connect(function()
                if displayFolder:GetAttribute("isDead") == true then
                        state.revertToken += 1
                        setFace(state, "Dead", "isDead")
                end
        end)

        state.conns[#state.conns + 1] = character.AncestryChanged:Connect(function()
                if not character.Parent then
                        Bridge.detach(player)
                end
        end)

        active[player] = state
        setFace(state, "Neutral", "attach")
end

function Bridge.detach(player: Player)
        local state = active[player]
        if not state then
                return
        end
        active[player] = nil
        for _, conn in ipairs(state.conns) do
                pcall(function()
                        (conn :: any):Disconnect()
                end)
        end
        state.conns = {}
end

function Bridge.getFaceState(player: Player): string?
        local state = active[player]
        if state then
                return state.currentState
        end
        return nil
end

Players.PlayerRemoving:Connect(function(player)
        Bridge.detach(player)
end)

return Bridge
