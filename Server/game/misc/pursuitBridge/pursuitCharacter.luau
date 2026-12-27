--!strict
-- [PUENTE PURSUITCORE] pursuitCharacter =======================================
-- The morph completion for PursuitCore characters, called from
-- morphs.server.luau AFTER the standard TD graft. This is the piece that was
-- missing when Dante got "wrecked": the TD graft only re-parents the inner
-- rig Model into the player's avatar and walks away. Here we finish the job
-- following the ORIGINAL PursuitCore CharModule.SetChar, adapted to the TD
-- proxy architecture (avatar = physics driver, nested rig = visible body):
--
--   1. find the nested rig (container > StarterCharacter, R15 native)
--   2. position it on the avatar and weld it (it will never float again)
--   3. rig.Humanoid setup exactly like CharModule (states, jump, display)
--   4. Hurtbox part (transparent, query-able) welded to the rig HRP
--   5. UsernameLabel billboard on the rig Head (like the original)
--   6. applyCharacterScripts: container's CharacterScripts cloned INTO the
--      rig (Enabled = true) — the original addScript pattern
--   7. InputControl folder cloned into the Backpack (idempotent per morph)
--   8. Stats provision (statsProvider) + face system (faceBridge)
--      + health mirror (healthBridge) + compat host (pursuitHost)
--   9. tag "pursuitcore" -> RigConverter will call prepareProxy (anti-R15
--      standard) instead of wrecking the rig
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")

local characterBridge = {}

local function siblings()
        local bridgeFolder = script.Parent :: Instance
        local function get(name: string): any
                local module = bridgeFolder:FindFirstChild(name)
                if not module then
                        return nil
                end
                local ok, result = pcall(function()
                        return require(module)
                end)
                if ok then
                        return result
                end
                return nil
        end
        return get
end

-- Find the character container in ServerStorage.characters (case-insensitive,
-- TD names are lowercase but the user's model is "Dante").
local function findContainer(tdName: string): Model?
        local charactersFolder = ServerStorage:FindFirstChild("characters")
        if not charactersFolder then
                return nil
        end
        local container = charactersFolder:FindFirstChild(tdName)
        if container then
                return container :: any
        end
        for _, child in ipairs(charactersFolder:GetChildren()) do
                if string.lower(child.Name) == string.lower(tdName) then
                        return child :: any
                end
        end
        return nil
end

-- The original addScript: clone + Enabled = true.
local function addScript(template: Instance, parent: Instance)
        local clone = template:Clone()
        clone.Parent = parent
        if clone:IsA("BaseScript") then
                (clone :: any).Enabled = true
        end
end

-- The original applyCharacterScripts: copy the container's CharacterScripts
-- children into the target (here: the RIG, so script.Parent = the rig,
-- exactly the context those scripts were written for).
local function applyCharacterScripts(container: Instance?, target: Instance)
        if not container or not target then
                return
        end
        local characterScripts = container:FindFirstChild("CharacterScripts")
        if characterScripts then
                for _, child in ipairs(characterScripts:GetChildren()) do
                        if not target:FindFirstChild(child.Name) then
                                addScript(child, target)
                        end
                end
        end
end

-- Idempotent InputControl clone into the Backpack (the original CharModule
-- did this on every SetChar; we replace stale clones to avoid duplicates).
-- [SESION 35] despues de clonar, conecta los RemoteEvents de los movesets
-- (MightAswellJump del Wingbeat/Leap) por si el host expone el helper.
local function deployInputControl(player: Player)
        local movesetsRoot = ReplicatedStorage:FindFirstChild("CharacterMovesets")
        if not movesetsRoot then
                return
        end
        local inputControl = movesetsRoot:FindFirstChild("InputControl")
        if not inputControl then
                return -- user has not copied the PursuitCore InputControl yet
        end
        local backpack = player:FindFirstChild("Backpack")
        if not backpack then
                return
        end
        local stale = backpack:FindFirstChild("InputControl")
        if stale then
                stale:Destroy()
        end
        local clone = inputControl:Clone()
        clone.Parent = backpack
        -- [SESION 35] enlazar los remotes de los movesets copiados
        local getHost = siblings()
        local hostModule = getHost("pursuitHost")
        if hostModule and hostModule.connectMovesetRemotes then
                local okBind, errBind = pcall(function()
                        hostModule.connectMovesetRemotes(player)
                end)
                if not okBind then
                        warn("[PursuitCore] connectMovesetRemotes fallo: " .. tostring(errBind))
                end
        end
end

function characterBridge.attach(player: Player, tdName: string)
        if not player or not player.Parent then
                return
        end
        local get = siblings()
        local standard = get("pursuitStandard")
        local host = get("pursuitHost")
        local statsProvider = get("statsProvider")
        local faceBridge = get("faceBridge")
        local healthBridge = get("healthBridge")
        local animateBridge = get("pursuitAnimate")
        if not standard then
                warn("[PursuitCore] pursuitStandard no disponible; morph de " .. tdName .. " cancelado.")
                return
        end

        local config = standard.getConfig(tdName)
        if not config then
                return
        end
        local displayName = config.displayName or tdName

        local character = player.Character
        if not character or not character.Parent then
                return
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not rootPart or not rootPart:IsA("BasePart") then
                return
        end

        -- [1] the nested rig ------------------------------------------------------
        local rig = standard.findPursuitRig(character)
        if not rig then
                warn("[PursuitCore] " .. tdName .. ": no se encontro el rig anidado dentro del avatar (esperado " ..
                        tostring(config.containerChild) .. " o cualquier hijo Model con Humanoid R15). " ..
                        "El morph debio inyectarlo (bloque FIX SESION 12 de morphs.server.luau); revisa que ServerStorage.characters contenga el rig (Model con Humanoid).")
                return
        end
        local rigHumanoid = rig:FindFirstChildOfClass("Humanoid")
        local rigRoot = rig:FindFirstChild("HumanoidRootPart")
        if not rigHumanoid or not rigRoot or not rigRoot:IsA("BasePart") then
                warn("[PursuitCore] " .. tdName .. ": el rig no tiene Humanoid/HumanoidRootPart.")
                return
        end

        -- [2] position + weld (the rig never floats or gets left behind ----------
        rig:PivotTo(rootPart.CFrame * CFrame.new(0, config.rigYOffset or 0, 0))
        local weld = rigRoot:FindFirstChild("PursuitCoreWeld")
        if not weld then
                weld = Instance.new("WeldConstraint")
                weld.Name = "PursuitCoreWeld"
                (weld :: any).Part0 = rootPart;
                (weld :: any).Part1 = rigRoot
                weld.Parent = rigRoot
        end
        (weld :: any).Enabled = true

        -- rig parts: visible body (as authored), physics handled by the proxy
        for _, part in ipairs(rig:GetDescendants()) do
                if part:IsA("BasePart") then
                        part.CanCollide = false
                        part.CanQuery = true
                        part.CanTouch = true
                        part.Anchored = false -- [SESION 16] por si el modelo llego con partes ancladas: un rig anclado y soldado TRABA el personaje entero
                        part.Massless = true -- [SESION 16] el rig no debe pesar sobre el proxy (fisica la lleva el proxy)
                end
        end

        -- [3] rig humanoid setup (faithful to the original CharModule) ------------
        rigHumanoid.BreakJointsOnDeath = false
        rigHumanoid.AutomaticScalingEnabled = false
        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        rigHumanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
        -- [SESION 16] El rig es un titere VISUAL: su Humanoid no debe pelear con la
        -- fisica del proxy (dos humanoides soldados = personaje trabado: no corre
        -- durante la seleccion ni al empezar la partida). Physics = cero fuerzas
        -- de balance; el rig solo sigue al soldado que lo une al avatar.
        pcall(function()
                rigHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
        end)
        rigHumanoid.WalkSpeed = 0
        rigHumanoid.AutoRotate = false
        local customJump = rigHumanoid:GetAttribute("CustomJumpPower")
        if type(customJump) == "number" then
                rigHumanoid.JumpPower = customJump
        else
                rigHumanoid.JumpPower = 60
        end
        rigHumanoid.DisplayName = player.DisplayName
        rigHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        -- Downs lifecycle attributes (faceBridge + copied modules read them)
        if rigHumanoid:GetAttribute("Downs") == nil then
                rigHumanoid:SetAttribute("Downs", 1)
        end
        if rigHumanoid:GetAttribute("Downed") == nil then
                rigHumanoid:SetAttribute("Downed", false)
        end


        -- [SESION 17] DESCONGELAR EL PROXY =====================================
        -- Cualquier PlatformStand/Sit heredado (fin de ronda, knockback sin
        -- limpiar) dejaria a Dante clavado en el piso "como anclado". Y si algo
        -- dejo el WalkSpeed en 0, restauramos el base del registro (16, fiel al
        -- origen). El proxy es quien mueve: debe arrancar saneado en cada morph.
        humanoid.PlatformStand = false
        humanoid.Sit = false
        humanoid.AutoRotate = true
        if humanoid.WalkSpeed <= 0 then
                humanoid.WalkSpeed = config.walkSpeed or 16
        end

        -- [SESION 17] El estado Physics del titere puede REVERTIR (aterrizajes,
        -- scripts copiados que lo despiertan): re-forzarlo en cada cambio de
        -- estado para que el rig JAMAS aplique fuerzas de balance sobre el
        -- proxy (dos humanoides peleando = personaje trabado, bug Sesion 16).
        rigHumanoid.StateChanged:Connect(function(_, newState)
                if newState ~= Enum.HumanoidStateType.Physics then
                        pcall(function()
                                rigHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
                        end)
                end
        end)

        -- [4] Hurtbox (like the original CharModule: transparent hitbox part) -----
        if not rig:FindFirstChild("Hurtbox") then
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
                hurtbox.Parent = rig
        end

        -- [5] UsernameLabel billboard on the rig Head (like the original) ---------
        local rigHead = rig:FindFirstChild("Head")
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

        -- [6] CharacterScripts: los del contenedor ORIGINAL se clonan al rig;
        -- el graft generico de morphs tambien habra copiado la CARPETA al avatar
        -- (contexto equivocado: script.Parent = avatar). La eliminamos para que
        -- solo existan las copias dentro del rig (el contexto original).
        -- [FIX SESION 12] resolveParts encuentra el contenedor correcto en CUALQUIER
        -- estructura (contenedor unico, hermanos con el mismo nombre — la estructura
        -- real del usuario — o el propio rig). Fallback al lookup directo heredado.
        local container2 = nil
        if standard.resolveParts then
                local okParts, parts = pcall(function()
                        return standard.resolveParts(tdName)
                end)
                if okParts and parts and parts.container then
                        container2 = parts.container
                end
        end
        if not container2 then
                container2 = findContainer(tdName)
        end
        applyCharacterScripts(container2, rig)
        local graftedScripts = character:FindFirstChild("CharacterScripts")
        if graftedScripts then
                graftedScripts:Destroy()
        end

        -- [7] Bridges ANTES del InputControl: los atributos (HasPursuitAdapter,
        -- PursuitTeam) y valores LobbyGUI deben existir cuando el InputControl
        -- copiado arranque y los lea (carrera evitada).
        if statsProvider then
                statsProvider.attach(player, "Users", displayName)
        end
        if faceBridge then
                faceBridge.attach(player, tdName, rig)
        end
        if healthBridge then
                healthBridge.attach(player)
        end
        if host then
                host.attachPlayer(player, tdName, displayName)
        end

        -- [SESION 30] Driver de locomocion (psur-fiel): el Animate interno
        -- del rig nunca dispara (su Humanoid esta forzado a Physics y quien
        -- camina es el PROXY), por eso Dante se deslizaba en T-pose. Este
        -- bridge escucha el proxy y reproduce los cajones del rig (idle/
        -- walk/run/jump/fall/climb/sit/die/downed). Debe ir DESPUES de los
        -- demas bridges (el rig ya esta soldado) y ANTES del InputControl.
        if animateBridge then
                (animateBridge :: any).attach(player, rig, humanoid)
        end

        -- [8] InputControl al Backpack al final (idempotente) ---------------------
        deployInputControl(player)


        -- [SESION 17] GUARDIAN DE MOVIMIENTO (servidor, 1 Hz, solo PursuitCore) ==
        -- Red de seguridad definitiva contra "Dante no se puede mover": si por
        -- CUALQUIER razon (script viejo, InputControl copiado, estado heredado,
        -- partes del rig re-ancladas) el proxy queda congelado — PlatformStand,
        -- Sit atascado o rig anclado — se restaura, respetando los estados
        -- legitimos del TD (downed/stunned/dead/knocked/grabbed/ragdolled) y
        -- los anclados intencionales del juego (tortura/Requiem/KingCrimson
        -- anclan el HRP del proxy a proposito: si el HRP esta anclado, no se
        -- toca NADA). Cada correccion se anuncia en consola (max 1 aviso / 5 s
        -- por tema): si ese warn aparece, la CAUSA original esta justo antes en
        -- el log — ver GUIA_SESION17.md.
        task.spawn(function()
                local lastWarnT = 0
                local function announce(msg)
                        if os.clock() - lastWarnT > 5 then
                                lastWarnT = os.clock()
                                warn("[PursuitCore] Guardián de movimiento: " .. msg)
                        end
                end
                while character.Parent and humanoid.Parent do
                        task.wait(1)
                        if not character.Parent or not humanoid.Parent then
                                break
                        end
                        if character:HasTag("pursuitcore") then
                                local legitHold = character:HasTag("downed")
                                        or character:HasTag("stunned")
                                        or character:HasTag("dead")
                                        or character:HasTag("knocked")
                                        or character:HasTag("grabbed")
                                        or character:HasTag("ragdolled")
                                        or humanoid.Health <= 0
                                if not legitHold and not rootPart.Anchored then
                                        if humanoid.PlatformStand then
                                                humanoid.PlatformStand = false
                                                announce("PlatformStand atascado de " .. displayName .. " liberado.")
                                        end
                                        if humanoid.Sit and not humanoid.SeatPart then
                                                humanoid.Sit = false
                                                announce("Sit atascado de " .. displayName .. " liberado.")
                                        end
                                end
                                -- el rig soldado JAMAS debe quedar anclado:
                                -- rig anclado + soldadura = personaje trabado entero
                                if rig.Parent == character then
                                        for _, part in ipairs(rig:GetDescendants()) do
                                                if part:IsA("BasePart") and part.Anchored then
                                                        part.Anchored = false
                                                        part.Massless = true
                                                        announce("una parte del rig de " .. displayName .. " estaba ANCLADA -> desanclada.")
                                                end
                                        end
                                end
                        end
                end
        end)

        -- [SESION 18] RESTAURACIÓN POST-STUN (servidor, instantánea) ========
        -- Causa raíz del "golpeado y congelado para siempre": ApplyStun
        -- (stunning.luau) deja WalkSpeed=0 y JumpPower=0; al TERMINAR el
        -- stun, removeStunEffects solo devuelve AutoRotate — la velocidad
        -- la debe restaurar el CLIENTE (movement.luau via stats.isStunned),
        -- cadena que para personajes pursuit puede no correr. Resultado con
        -- WalkSpeed=0: el forzador de velocidad del juego CLAVA al personaje
        -- en el piso (solo cede ante el LinearVelocity del knockback — por
        -- eso el EXE/clon te EMPUJA pero las teclas no te mueven).
        -- Este hook restaura la velocidad DEL LADO SERVIDOR en el instante
        -- en que el tag "stunned" se quita. Intro-safe: el congelado del
        -- intro usa stats.canMove (cliente), nunca este tag.
        local unstunConn
        unstunConn = CollectionService:GetInstanceRemovedSignal("stunned"):Connect(function(unstunnedChar)
                if unstunnedChar ~= character then
                        return
                end
                task.wait(0.25)
                if not character.Parent or not humanoid.Parent then
                        return
                end
                local legitHold = character:HasTag("downed")
                        or character:HasTag("stunned")
                        or character:HasTag("dead")
                        or character:HasTag("knocked")
                        or character:HasTag("grabbed")
                        or character:HasTag("ragdolled")
                        or humanoid.Health <= 0
                if not legitHold and not rootPart.Anchored then
                        -- [FIX SESION 21] Restauracion INDEPENDIENTE: antes ambas
                        -- valores vivian en condiciones separadas PERO el bug real
                        -- era que el guard cliente (0.5 s) restauraba el WalkSpeed
                        -- antes que este hook (0.25 s tras el tag, pero con espera
                        -- de replicacion) y el JumpPower=0 del stun quedaba vivo
                        -- para siempre ("camina pero no salta"). Ahora cada valor
                        -- se restaura por su cuenta, sin importar el otro.
                        if humanoid.WalkSpeed <= 0 then
                                humanoid.WalkSpeed = config.walkSpeed or 16
                                print("[PursuitCore] Post-stun de " .. displayName .. ": WalkSpeed restaurado a " .. tostring(humanoid.WalkSpeed) .. " (lo restaura el servidor porque el cliente no lo hizo).")
                        end
                        -- [FIX SESION 21] El salto SIEMPRE se restaura tras un stun:
                        -- el stun lo pone en 0 (stunning.luau) y el restaurador TD
                        -- (movement.luau) solo reacciona a CAMBIOS de canJump/jumpPower,
                        -- que no ocurren aqui. Usamos el jumpPower oficial de stats
                        -- (morphs lo setea: 60, o 75 en mapa OM) con fallback 60.
                        if humanoid.JumpPower <= 0 then
                                local jp = 60
                                local pg = player:FindFirstChild("PlayerGui")
                                local stf = pg and pg:FindFirstChild("stats")
                                if stf then
                                        local attr = stf:GetAttribute("jumpPower")
                                        if type(attr) == "number" and attr > 0 then
                                                jp = attr
                                        end
                                end
                                humanoid.UseJumpPower = true
                                humanoid.JumpPower = jp
                                print("[PursuitCore] Post-stun de " .. displayName .. ": JumpPower restaurado a " .. tostring(jp) .. ".")
                        end
                end
        end)
        -- limpieza: el hook muere con el personaje
        character.AncestryChanged:Connect(function(_, newParent)
                if not newParent and unstunConn then
                        unstunConn:Disconnect()
                        unstunConn = nil
                end
        end)

        -- [SESION 17] Diagnóstico de movimiento 3 s después del attach: una
        -- línea clara en consola para saber EXACTAMENTE en qué estado quedó el
        -- proxy (si Dante sigue sin moverse, copia esta línea al chat).
        task.delay(3, function()
                if character.Parent and humanoid.Parent and rootPart.Parent then
                        local anchoredParts = 0
                        if rig.Parent == character then
                                for _, part in ipairs(rig:GetDescendants()) do
                                        if part:IsA("BasePart") and part.Anchored then
                                                anchoredParts += 1
                                        end
                                end
                        end
                        print(string.format(
                                "[PursuitCore] Diagnóstico de movimiento de %s: WalkSpeed=%.1f | JumpPower=%.1f | PlatformStand=%s | Sit=%s | HRP del proxy anclado=%s | partes del rig ancladas=%d | vida=%.0f | tags=[%s]",
                                displayName, humanoid.WalkSpeed, humanoid.JumpPower, tostring(humanoid.PlatformStand),
                                tostring(humanoid.Sit), tostring(rootPart.Anchored), anchoredParts, humanoid.Health,
                                table.concat(CollectionService:GetTags(character), ",")))
                end
        end)

        -- [9] the standard: RigConverter will prepare the proxy, never wreck us ---
        standard.markPursuitCharacter(character)

        print("[PursuitCore] " .. displayName .. " attach completo (rig R15 nativo + puente).")
end

function characterBridge.detach(player: Player)
        local get = siblings()
        local host = get("pursuitHost")
        local faceBridge = get("faceBridge")
        local healthBridge = get("healthBridge")
        local animateBridge = get("pursuitAnimate")
        if host then
                host.detachPlayer(player)
        end
        if faceBridge then
                (faceBridge :: any).detach(player)
        end
        if healthBridge then
                (healthBridge :: any).detach(player)
        end
        -- [SESION 30] cortar el driver de locomocion del rig del jugador
        if animateBridge then
                (animateBridge :: any).stopForPlayer(player)
        end
end

Players.PlayerRemoving:Connect(function(player)
        characterBridge.detach(player)
end)

return characterBridge
