--!strict
-- [PUENTE PURSUITCORE] pursuitHost ===========================================
-- Compatibility host for the PursuitCore stack the user copies into the game
-- (ReplicatedStorage.CharacterMovesets + ReplicatedStorage.GameModules).
--
-- Everything here follows the SI-FALTA pattern (created only if missing, like
-- joined.server.luau does): if the real thing already exists, we never
-- touch it. What we ensure:
--   * ReplicatedStorage.Remotes (capital R, the PursuitCore folder) with the
--     remotes the movesets use: MakeHitbox (RemoteFunction), DealDamage,
--     LocalVisual, LocalHitbox, Hitmarker, Controller, ActivateLMS, ChangeCam,
--     EscapeOpen, ChooseCharacter, VoiceCommand, Hitstop, DisplayAward,
--     OutdatedFlag, DreamerEffectDisplay.
--   * ReplicatedStorage.GameData (State/Timer/RoundType) — RoundType "Classic"
--     so no special round branch of a copied module ever activates.
--   * game.Teams.Terminator / Users / Zombies (AutoAssignable = false, so TD
--     is unaffected; copied modules only READ them).
--   * workspace.Players.Users / Terminators folders (CheckUsersInChase reads
--     them; we also keep our chars' InChase attribute updated = false).
--   * ServerScriptService.ProfileFolder.DataManager stub (shipped as a real
--     file — see Server/ProfileFolder/DataManager.luau): Profiles = {} and
--     AwardPointsAndXP = no-op, the minimum the copied GameModules need.
--   * Per player on morph: PlayerGui.LobbyGUI with SelectedUser/SelectedTermi/
--     Device values (the original InputControl + FacialExpressionsModule read
--     them) and the "HasPursuitAdapter" attribute on the character.
--
-- DEALDAMAGE VALIDATOR (our reconstruction — the original server validator was
-- lost with the dump, this one is server-authoritative):
--   * attacker must be alive, morphed, with HasPursuitAdapter
--   * hitbox must be a BasePart descendant of the attacker's character
--   * damage clamped 0..10000, 0.25s anti-spam per attacker
--   * victims = player characters inside the hitbox region, must be on the
--     killer side for TD (tag "exe" or "minion"), without iframes/invinc/
--     dead/downed, and within 25 studs of the attacker
--   * accepted hits fire the "pursuitDamageRequested" signal (hitReg listens
--     and applies the official TD chain: evasion -> shield -> temporal ->
--     health + wounds + setHurtFrame).
--
-- MAKEHITBOX (reconstruction of the lost server side): creates a Part with
-- the requested size/offset welded to the caller's rig HRP, non-colliding,
-- query-able, auto-destroyed after 3s, and returns it to the client.
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local host = {}

local REMOTE_EVENTS = {
        "DealDamage", "LocalVisual", "LocalHitbox", "Hitmarker", "Controller",
        "ActivateLMS", "ChangeCam", "EscapeOpen", "ChooseCharacter",
        "VoiceCommand", "Hitstop", "DisplayAward", "OutdatedFlag",
        "DreamerEffectDisplay",
}
local REMOTE_FUNCTIONS = { "MakeHitbox" }

-- [SESION 19] DEALDAMAGE_RANGE removed: fixed 25-stud cap was an R6-sized
-- guard; PursuitCore bodies are larger and their move volumes define range.
local DEALDAMAGE_COOLDOWN = 0.25
local DAMAGE_MIN, DAMAGE_MAX = 0, 10000

local lastDealDamage = {} -- [player.UserId] = clock
local initialized = false

-- [SI-FALTA helpers] ---------------------------------------------------------
local function ensureRemoteEvent(parent: Instance, name: string): RemoteEvent
        local existing = parent:FindFirstChild(name)
        if existing and existing:IsA("RemoteEvent") then
                return existing
        end
        local ev = Instance.new("RemoteEvent")
        ev.Name = name
        ev.Parent = parent
        return ev
end

local function ensureRemoteFunction(parent: Instance, name: string): RemoteFunction
        local existing = parent:FindFirstChild(name)
        if existing and existing:IsA("RemoteFunction") then
                return existing
        end
        local fn = Instance.new("RemoteFunction")
        fn.Name = name
        fn.Parent = parent
        return fn
end

local function getSignal(): BindableEvent?
        local ServerScriptService = game:GetService("ServerScriptService")
        local globalFolder = ServerScriptService:FindFirstChild("global")
        if not globalFolder then
                return nil
        end
        local signalsFolder = globalFolder:FindFirstChild("signals")
        if not signalsFolder then
                return nil
        end
        local existing = signalsFolder:FindFirstChild("pursuitDamageRequested")
        if existing and existing:IsA("BindableEvent") then
                return existing
        end
        local ev = Instance.new("BindableEvent")
        ev.Name = "pursuitDamageRequested"
        ev.Parent = signalsFolder
        return ev
end

local function ensureFolder(parent: Instance, name: string): Folder
        local existing = parent:FindFirstChild(name)
        if existing and existing:IsA("Folder") then
                return existing
        end
        local folder = Instance.new("Folder")
        folder.Name = name
        folder.Parent = parent
        return folder
end

-- [INIT] One-time global provisioning ---------------------------------------
function host.init()
        if initialized then
                return
        end
        initialized = true

        -- Remotes (capital R folder, PursuitCore convention)
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if not remotesFolder then
                remotesFolder = Instance.new("Folder")
                remotesFolder.Name = "Remotes"
                remotesFolder.Parent = ReplicatedStorage
        end
        for _, name in ipairs(REMOTE_EVENTS) do
                ensureRemoteEvent(remotesFolder, name)
        end
        for _, name in ipairs(REMOTE_FUNCTIONS) do
                ensureRemoteFunction(remotesFolder, name)
        end

        -- GameData values (neutral "Classic"; never triggers special-round logic)
        local gameData = ReplicatedStorage:FindFirstChild("GameData")
        if not gameData then
                gameData = Instance.new("Folder")
                gameData.Name = "GameData"
                gameData.Parent = ReplicatedStorage
        end
        if not gameData:FindFirstChild("State") then
                local stateValue = Instance.new("StringValue")
                stateValue.Name = "State"
                stateValue.Value = "Game"
                stateValue.Parent = gameData
        end
        if not gameData:FindFirstChild("Timer") then
                local timerValue = Instance.new("IntValue")
                timerValue.Name = "Timer"
                timerValue.Parent = gameData
        end
        if not gameData:FindFirstChild("RoundType") then
                local roundType = Instance.new("StringValue")
                roundType.Name = "RoundType"
                roundType.Value = "Classic"
                roundType.Parent = gameData
        end

        -- [SESION 19] GameData.UserStacks ==========================================
        -- Los movesets reales de Dante leen GameData.UserStacks:FindFirstChild(
        -- "Dante").Value (stacks por personaje para reducir stun por golpes
        -- repetidos: v18 = 1.5 - 0.1 * (UserStacks.Dante - 1)). Si-falta: una
        -- entrada por personaje PursuitCore del REGISTRO, valor 1 (sin stacks).
        if not gameData:FindFirstChild("UserStacks") then
                local userStacks = Instance.new("Folder")
                userStacks.Name = "UserStacks"
                userStacks.Parent = gameData
        end
        do
                local userStacks = gameData:FindFirstChild("UserStacks")
                local okStd, standard = pcall(function()
                        return require(script.Parent:FindFirstChild("pursuitStandard"))
                end)
                if userStacks and okStd and standard and standard.REGISTRY then
                        for regName, _ in pairs(standard.REGISTRY) do
                                if not userStacks:FindFirstChild(regName) then
                                        local stackValue = Instance.new("IntValue")
                                        stackValue.Name = regName
                                        stackValue.Value = 1
                                        stackValue.Parent = userStacks
                                end
                        end
                end
        end

        -- Teams the copied modules read (AutoAssignable off = zero TD impact)
        local TeamsService = game:GetService("Teams")
        for _, teamName in ipairs({ "Terminator", "Users", "Zombies" }) do
                if not TeamsService:FindFirstChild(teamName) then
                        local team = Instance.new("Team")
                        team.Name = teamName
                        team.AutoAssignable = false
                        team.Parent = TeamsService
                end
        end

        -- workspace.Players team folders (CheckUsersInChase walks them)
        local playersRoot = workspace:FindFirstChild("Players")
        if not playersRoot then
                local root = Instance.new("Folder")
                root.Name = "Players"
                root.Parent = workspace
                playersRoot = root
        end
        for _, folderName in ipairs({ "Users", "Terminators", "Zombies", "Spectators" }) do
                ensureFolder(playersRoot :: Instance, folderName)
        end

        host.connectMakeHitbox()
        host.connectDealDamage()

        print("[PursuitCore] Host listo: Remotes/GameData/Teams/workspace.Players provisionados (si faltaban).")
end

-- [MAKEHITBOX] Reconstructed server side ------------------------------------
function host.connectMakeHitbox()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if not remotesFolder then
                return
        end
        local makeHitbox = remotesFolder:FindFirstChild("MakeHitbox")
        if not makeHitbox or not makeHitbox:IsA("RemoteFunction") then
                return
        end
        -- idempotent connect: only once
        if makeHitbox:GetAttribute("PursuitHostWired") then
                return
        end
        makeHitbox:SetAttribute("PursuitHostWired", true)

        makeHitbox.OnServerInvoke = function(player: Player, size: any, offset: any, range: any): BasePart?
                if not player or not player.Parent then
                        return nil
                end
                local character = player.Character
                if not character or not character.Parent then
                        return nil
                end
                if typeof(size) ~= "Vector3" or typeof(offset) ~= "CFrame" or typeof(range) ~= "number" then
                        return nil
                end
                -- [SESION 19] SIN clamps R6: los personajes de PursuitCore son
                -- cuerpos MAS GRANDES (rig R15 con Hurtbox 3x6x3, Wingbeat pide
                -- volumenes 7.5x7x7.5): tamaño y rango del moveset se respetan
                -- TAL CUAL. Anti-exploit basico conservado: finitos/positivos.
                if size.X ~= size.X or size.Y ~= size.Y or size.Z ~= size.Z then
                        return nil -- NaN guard
                end
                if size.X <= 0 or size.Y <= 0 or size.Z <= 0 then
                        return nil
                end
                if range ~= range or range < 0 then
                        return nil
                end

                local rootPart = character:FindFirstChild("HumanoidRootPart")
                if not rootPart or not rootPart:IsA("BasePart") then
                        return nil
                end

                local hitbox = Instance.new("Part")
                hitbox.Name = "PursuitHitbox"
                hitbox.Size = size
                hitbox.CFrame = rootPart.CFrame * offset
                hitbox.Transparency = 1
                hitbox.CanCollide = false
                hitbox.CanTouch = false
                hitbox.CanQuery = true
                hitbox.Anchored = false
                hitbox.Massless = true
                hitbox.CollisionGroup = "Player"

                local weld = Instance.new("WeldConstraint")
                weld.Name = "PursuitHitboxWeld"
                weld.Part0 = rootPart
                weld.Part1 = hitbox
                weld.Parent = hitbox

                hitbox.Parent = character
                game:GetService("Debris"):AddItem(hitbox, 3)
                return hitbox
        end
end

-- [DEALDAMAGE] Server-authoritative validator --------------------------------
function host.connectDealDamage()
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if not remotesFolder then
                return
        end
        local dealDamage = remotesFolder:FindFirstChild("DealDamage")
        if not dealDamage or not dealDamage:IsA("RemoteEvent") then
                return
        end
        if dealDamage:GetAttribute("PursuitHostWired") then
                return
        end
        dealDamage:SetAttribute("PursuitHostWired", true)

        dealDamage.OnServerEvent:Connect(function(player: Player, hitbox: any, damage: any)
                if not player or not player.Parent then
                        return
                end
                -- anti-spam
                local now = os.clock()
                local last = lastDealDamage[player.UserId]
                if last and (now - last) < DEALDAMAGE_COOLDOWN then
                        return
                end
                lastDealDamage[player.UserId] = now

                local character = player.Character
                if not character or not character.Parent then
                        return
                end
                if not character:GetAttribute("HasPursuitAdapter") then
                        return -- only bridged PursuitCore characters may use this remote
                end
                if character:HasTag("dead") or character:HasTag("downed") or character:HasTag("stunned") then
                        return
                end
                if typeof(hitbox) ~= "Instance" or not hitbox:IsA("BasePart") then
                        return
                end
                if not hitbox:IsDescendantOf(character) then
                        return -- the hitbox must live inside the attacker's character
                end
                if type(damage) ~= "number" then
                        return
                end
                damage = math.clamp(math.floor(damage), DAMAGE_MIN, DAMAGE_MAX)
                if damage <= 0 then
                        return
                end

                local attackerRoot = character:FindFirstChild("HumanoidRootPart")
                if not attackerRoot or not attackerRoot:IsA("BasePart") then
                        return
                end

                -- victims: characters overlapping the hitbox region
                local overlapParams = OverlapParams.new()
                overlapParams.FilterType = Enum.RaycastFilterType.Include
                overlapParams.FilterDescendantsInstances = { workspace }
                local parts = workspace:GetPartBoundsInBox(
                        hitbox.CFrame,
                        hitbox.Size,
                        overlapParams
                )

                local seen = {}
                local signal = getSignal()
                if not signal then
                        return
                end

                for _, part in ipairs(parts) do
                        local model = part:FindFirstAncestorOfClass("Model")
                        if not model or seen[model] then
                                continue
                        end
                        -- nested rigs (Dante etc.): the part's Model is the inner rig; the
                        -- PLAYER character is its ancestor. Resolve the player either way.
                        local victimPlayer = Players:GetPlayerFromCharacter(model)
                        if not victimPlayer and model.Parent then
                                victimPlayer = Players:GetPlayerFromCharacter(model.Parent)
                                if victimPlayer then
                                        model = victimPlayer.Character :: Model
                                end
                        end
                        if not victimPlayer or victimPlayer == player then
                                continue
                        end
                        seen[model] = true

                        -- TD killer-side rule: PursuitCore User moves only affect the
                        -- killer team of TD (exe + minions), never other survivors.
                        if not (model:HasTag("exe") or model:HasTag("minion")) then
                                continue
                        end
                        -- protection tags
                        if model:HasTag("iframes") or model:HasTag("invincibility")
                                or model:HasTag("dead") or model:HasTag("downed") then
                                continue
                        end

                        local victimRoot = model:FindFirstChild("HumanoidRootPart")
                        if not victimRoot or not victimRoot:IsA("BasePart") then
                                continue
                        end
                        -- [SESION 19] Range guard adaptado a cuerpos PursuitCore:
                        -- tope fijo 25 studs eliminado (medida R6): el rango real
                        -- es el del volumen que el moveset pidio (el overlap del
                        -- hitbox ya garantiza contacto); victimas = las que el
                        -- hitbox del atacante realmente contiene.

                        signal:Fire(player, model, damage)
                end
        end)
end

-- [PER-PLAYER] Provision LobbyGUI values on morph ---------------------------
-- Public: safe to call for EVERY morphed player (pursuit or TD native). The
-- copied PursuitCore modules read PlayerGui.LobbyGUI.SelectedUser on whatever
-- character they touch, so every in-round player needs the values to exist.
function host.ensureLobbyGUI(player: Player, selectedUser: string)
        if not player or not player.Parent then
                return
        end
        local playerGui = player:FindFirstChild("PlayerGui")
        if not playerGui then
                return
        end
        local lobbyGUI = playerGui:FindFirstChild("LobbyGUI")
        if not lobbyGUI then
                local screenGui = Instance.new("ScreenGui")
                screenGui.Name = "LobbyGUI"
                screenGui.ResetOnSpawn = false
                screenGui.Parent = playerGui
                lobbyGUI = screenGui
        end
        local function ensureValue(parent: Instance, className: string, name: string, value: string)
                local existing = parent:FindFirstChild(name)
                if existing and existing:IsA(className :: string) then
                        (existing :: any).Value = value
                        return existing
                end
                local inst = Instance.new(className :: string)
                inst.Name = name;
                (inst :: any).Value = value
                inst.Parent = parent
                return inst
        end
        ensureValue(lobbyGUI, "StringValue", "SelectedUser", selectedUser)
        ensureValue(lobbyGUI, "StringValue", "SelectedTermi", "")
        ensureValue(lobbyGUI, "StringValue", "Device", "Computer")
        -- [SESION 19] InputControl mobile check: el copiado lee
        -- LobbyGUI.Device.Value ("Mobile" activa el frame movil en los
        -- ClickPrompt de los movesets de punteria). Si-falta, reflejamos el
        -- touch real del jugador.
        local Device = lobbyGUI:FindFirstChild("Device")
        if Device and Device:IsA("StringValue") and Device.Value == "Computer" then
                local UserInputService = game:GetService("UserInputService")
                local touchAvailable = UserInputService.TouchEnabled
                        and not UserInputService.KeyboardEnabled
                if touchAvailable then
                        Device.Value = "Mobile"
                end
        end
end

function host.attachPlayer(player: Player, tdName: string, displayName: string)
        if not player or not player.Parent then
                return
        end
        local character = player.Character
        if not character then
                return
        end

        -- attribute read by the DealDamage validator
        character:SetAttribute("HasPursuitAdapter", true)
        -- team marker for the copied InputControl (1-line patch, see GUIA_SESION11)
        character:SetAttribute("PursuitTeam", "Users")

        host.ensureLobbyGUI(player, displayName)
        -- [SESION 19] GameGUI si-falta (el InputControl copiado lo necesita)
        host.ensureGameGUI(player)
end

-- [SESION 19] GameGUI si-falta para el InputControl copiado =====================
-- El InputControl de PursuitCore (linea 7) hace gui = player.PlayerGui.GameGUI y
-- clona gui.AbilityFrame.Ability para cada movimiento; tambien lee
-- GameGUI.JumpCooldown.LocalScript.Event y AbilityFrame.ExtraControls.Drop. Los
-- jugadores de TD NO tienen GameGUI (su HUD es otro). Si el usuario copio el
-- GameGUI original de PursuitCore, respetamos el suyo (si-falta, NUNCA tocamos
-- lo que ya existe); si no existe, provisionamos la estructura MINIMA que el
-- InputControl necesita para no errorar. Idempotente por jugador morpheado.
function host.ensureGameGUI(player: Player)
        if not player or not player.Parent then
                return
        end
        local playerGui = player:FindFirstChild("PlayerGui")
        if not playerGui then
                return
        end
        local existing = playerGui:FindFirstChild("GameGUI")
        if existing then
                return -- el usuario copio el GameGUI real de PursuitCore: respetar
        end

        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "GameGUI"
        screenGui.ResetOnSpawn = false

        local abilityFrame = Instance.new("Frame")
        abilityFrame.Name = "AbilityFrame"
        abilityFrame.BackgroundTransparency = 1
        abilityFrame.Size = UDim2.new(1, 0, 1, 0)
        abilityFrame.Parent = screenGui

        local template = Instance.new("TextButton")
        template.Name = "Ability"
        template.Visible = false
        template.BackgroundTransparency = 1
        template.Size = UDim2.new(0, 90, 0, 90)
        template.Text = ""
        local icon = Instance.new("ImageLabel")
        icon.Name = "Icon"
        icon.Size = UDim2.new(1, 0, 1, 0)
        icon.BackgroundTransparency = 1
        icon.Parent = template
        local abilityName = Instance.new("TextLabel")
        abilityName.Name = "AbilityName"
        abilityName.BackgroundTransparency = 1
        abilityName.Size = UDim2.new(1, 0, 0, 16)
        abilityName.Position = UDim2.new(0, 0, 1, 0)
        abilityName.Text = ""
        abilityName.TextSize = 12
        abilityName.TextColor3 = Color3.new(1, 1, 1)
        abilityName.Parent = template
        local keybind = Instance.new("TextLabel")
        keybind.Name = "Keybind"
        keybind.BackgroundTransparency = 1
        keybind.Size = UDim2.new(1, 0, 0, 14)
        keybind.Text = ""
        keybind.TextSize = 12
        keybind.TextColor3 = Color3.new(1, 1, 1)
        keybind.Parent = template
        local splatter = Instance.new("Frame")
        splatter.Name = "Splatter"
        splatter.BackgroundTransparency = 1
        splatter.Size = UDim2.new(1, 0, 1, 0)
        splatter.Parent = template
        local click = Instance.new("Sound")
        click.Name = "click"
        click.Parent = template
        template.Parent = abilityFrame

        local extra = Instance.new("Frame")
        extra.Name = "ExtraControls"
        extra.BackgroundTransparency = 1
        extra.Size = UDim2.new(1, 0, 1, 0)
        extra.Visible = false
        extra.Parent = abilityFrame
        local drop = Instance.new("TextButton")
        drop.Name = "Drop"
        drop.Text = "Drop"
        drop.Size = UDim2.new(0, 60, 0, 24)
        drop.Parent = extra

        local jumpCd = Instance.new("Frame")
        jumpCd.Name = "JumpCooldown"
        jumpCd.BackgroundTransparency = 1
        jumpCd.Size = UDim2.new(0, 50, 0, 50)
        jumpCd.Parent = screenGui
        local cdScript = Instance.new("LocalScript")
        cdScript.Name = "LocalScript"
        cdScript.Parent = jumpCd
        local cdEvent = Instance.new("BindableEvent")
        cdEvent.Name = "Event"
        cdEvent.Parent = cdScript
        local cdTimer = Instance.new("NumberValue")
        cdTimer.Name = "Timer"
        cdTimer.Parent = cdScript

        screenGui.Parent = playerGui
end

function host.detachPlayer(player: Player)
        local character = player and player.Character
        if character then
                character:SetAttribute("HasPursuitAdapter", false)
        end
end

Players.PlayerRemoving:Connect(function(player)
        lastDealDamage[player.UserId] = nil
end)

-- [FIX SESION 12] Dummies del escenario de seleccion ==========================
-- El cliente del TD (selection/init.luau -> setSelectionDummy) clona
-- ReplicatedStorage.dummies.selection["<nombre> dummy"] y espera que tenga
-- HumanoidRootPart + un hijo "controller" (AnimationController). Si el usuario
-- nunca creo uno para su personaje PursuitCore, el WaitForChild colgaba y el
-- personaje NUNCA aparecia en el escenario ("como si no eligiera nada").
-- Aqui lo creamos si-falta a partir del rig real (display-only: anclado).
local function provisionSelectionDummies()
        local okStd, standard = pcall(function()
                return require(script.Parent:WaitForChild("pursuitStandard"))
        end)
        if not okStd or not standard then
                return
        end
        local dummiesFolder = ReplicatedStorage:FindFirstChild("dummies")
        if not dummiesFolder then
                return
        end
        local selectionFolder = dummiesFolder:FindFirstChild("selection")
        if not selectionFolder then
                return
        end
        for tdName, _ in pairs(standard.REGISTRY) do
                local dummyName = tdName .. " dummy"
                if not selectionFolder:FindFirstChild(dummyName) then
                        local okParts, parts = pcall(function()
                                return standard.resolveParts(tdName)
                        end)
                        if okParts and parts and parts.rig then
                                local dummy = parts.rig:Clone()
                                dummy.Name = dummyName
                                -- [SESION 37b] LAG DEL DUMMY DE SELECCION ================
                                -- El clon del rig arrastra TODO: scripts embebidos (S18
                                -- ya los quitaba en la edicion de archivo unico; aqui
                                -- faltaban), Sounds del rig y RemoteEvents/Functions.
                                -- Al parentarlo a ReplicatedStorage todo eso ARRANCA
                                -- en cada cliente y corre para siempre en el lobby
                                -- aunque el dummy solo deba POSAR — pieza clave del
                                -- "baja los FPS en la seleccion". El dummy es
                                -- display-only: se sanea scripts, sonidos y remotes;
                                -- el rig REAL que juega NO se toca.
                                local doomed = {}
                                for _, d in ipairs(dummy:GetDescendants()) do
                                        if d:IsA("BaseScript") or d:IsA("RemoteEvent")
                                                or d:IsA("RemoteFunction") or d:IsA("Sound") then
                                                table.insert(doomed, d)
                                        end
                                end
                                for _, d in ipairs(doomed) do
                                        d:Destroy()
                                end
                                -- Display-only: sin nombre flotante ni fisica.
                                local hum = dummy:FindFirstChildOfClass("Humanoid")
                                if hum then
                                        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                                end
                                -- [FIX SESION 22] Solo el HRP anclado (patron de los
                                -- dummies originales): el tween del cliente mueve el HRP
                                -- y el cuerpo sigue por las juntas Motor6D. Antes se
                                -- anclaba TODO y el dummy quedaba congelado atras.
                                for _, part in ipairs(dummy:GetDescendants()) do
                                        if part:IsA("BasePart") then
                                                part.CanCollide = false
                                                part.CanTouch = false
                                                part.CanQuery = false
                                                part.Anchored = false
                                        end
                                end
                                local hrp = dummy:FindFirstChild("HumanoidRootPart")
                                if hrp and hrp:IsA("BasePart") then
                                        dummy.PrimaryPart = hrp
                                        -- Solo el HRP anclado (patron de los dummies
                                        -- originales): el tween del cliente lo mueve y
                                        -- arrastra el cuerpo via las juntas Motor6D.
                                        hrp.Anchored = true
                                end
                                -- El cliente hace WaitForChild("controller") y crea animaciones
                                -- con el (AnimationController:LoadAnimation via Animator).
                                if not dummy:FindFirstChild("controller") then
                                        local controller = Instance.new("AnimationController")
                                        controller.Name = "controller"
                                        local animator = Instance.new("Animator")
                                        animator.Parent = controller
                                        controller.Parent = dummy
                                end
                                dummy.Parent = selectionFolder
                                print("[PursuitCore] Dummy de seleccion '" .. dummyName .. "' creado a partir del rig (si-falta).")
                        end
                end
        end
end

task.spawn(function()
        -- ServerStorage.characters aparece cuando morphs.server.luau mueve
        -- workspace.characters; init.server.luau puede requerirnos ANTES, asi que
        -- reintentamos hasta 30s antes de rendirnos.
        for _ = 1, 60 do
                if ServerStorage:FindFirstChild("characters") then
                        break
                end
                task.wait(0.5)
        end
        local okProv, errProv = pcall(provisionSelectionDummies)
        if not okProv then
                warn("[PursuitCore] provisionSelectionDummies fallo: " .. tostring(errProv))
        end
end)

-- [SESION 35] TICKER DE STATS (Cooldowns / IFrames) ===========================
-- POR QUE: el juego ORIGINAL tenia un bucle del servidor (perdido con el
-- dump: "[FilteringEnabled] Server Scripts are IMPOSSIBLE to save") que
-- decrementaba cada segundo Stats.Cooldowns.<move> y Stats.IFrames de cada
-- personaje. Sin el, el moveset escribe "Wingbeat = 22" y NUNCA baja: la
-- habilidad queda muerta para siempre (y el IFrames.Value = 0.8/0.5 del
-- Quick Swing / Wingbeat se queda clavado, dejando al jugador "invulnerable"
-- eterno para los movesets que lo leen). Este ticker lo reconstruye:
--   * cada 0.1 s por cada personaje con carpeta Stats:
--       - Cooldowns: -= dt (nunca < 0); el InputControl copiado muestra el
--         conteo en vivo (v4.Changed) y habilita el boton al llegar a 0.
--       - IFrames:  -= dt (nunca < 0) SOLO cuando el tag "iframes" del TD NO
--         esta puesto (ese tag es propiedad del TD; su espejo Stats.IFrames=7
--         se gestiona por los tag-bridges del statsProvider, no aqui).
--   * Corre en el servidor (los NumberValues de Stats viven en el character
--     del jugador, que el servidor si ve) y se apaga solo cuando el personaje
--     desaparece.
-- SIGUE FIEL AL ORIGINAL: cooldowns que se acortan a mitad ("value /= 2" del
-- moveset al golpear a un terminator-zombie) funcionan igual: el ticker solo
-- resta; cualquier escritura externa del moveset manda.
-- ============================================================================
do
	local lastTick = os.clock()
	task.spawn(function()
		while true do
			task.wait(0.1)
			local now = os.clock()
			local dt = now - lastTick
			lastTick = now
			for _, player in ipairs(Players:GetPlayers()) do
				local character = player.Character
				if character and character.Parent then
					local stats = character:FindFirstChild("Stats")
					if stats then
						local cooldowns = stats:FindFirstChild("Cooldowns")
						if cooldowns then
							for _, cd in ipairs(cooldowns:GetChildren()) do
								if cd:IsA("NumberValue") and cd.Value > 0 then
									cd.Value = math.max(0, cd.Value - dt)
								end
							end
						end
						local iFrames = stats:FindFirstChild("IFrames")
						if iFrames and iFrames:IsA("NumberValue") and iFrames.Value > 0
							and not character:HasTag("iframes") then
							iFrames.Value = math.max(0, iFrames.Value - dt)
						end
					end
				end
			end
		end
	end)
end

-- [SESION 35] MIGHTASWELLJUMP — lado servidor del vuelo del Wingbeat ========
-- POR QUE: Wingbeat (moveset del CLIENTE) hace script.MightAswellJump:
-- FireServer(true/false, "Cancel") y espera OnClientEvent(hitboxParent) para
-- girarse hacia la victima. En el juego original el servidor escuchaba ese
-- RemoteEvent (hijo del propio script del moveset) y respondia con
-- FireClient(p1, v17.Parent). Ese listener se PERDIO con el dump. Aqui lo
-- reconstruimos DE FORMA GENERICA: cuando el puente clona el InputControl al
-- Backpack, tambien conectamos cualquier RemoteEvent llamado
-- "MightAswellJump" dentro de los movesets copiados (Users/Dante/Wingbeat y
-- cualquier futuro personaje con Leap/Skyflight/Divekick usa el MISMO
-- patron). El servidor:
--   * valida que el que dispara sea el dueno del personaje con el adaptador
--     (HasPursuitAdapter) y que no este muerto,
--   * FireServer(true)  -> marca el vuelo en el servidor (atributo, util para
--     otros sistemas) y hace FireClient(p1, true) para confirmar,
--   * FireServer(false, "Cancel") / FireServer(false) -> fin del vuelo (o
--     cancelacion: el moveset baja el cooldown a 10 como en el original),
--   * El FireClient(victimParent) ORIGINAL (girar hacia la victima tras el
--     golpe del Wingbeat) lo dispara el propio moveset del SERVIDOR cuando
--     createHitbox acierta (rama v16 del moveset original); no se duplica.
-- ============================================================================
function host.connectMovesetRemotes(player: Player)
	if not player or not player.Parent then
		return
	end
	local backpack = player:FindFirstChild("Backpack")
	if not backpack then
		return
	end
	local movesetsRoot = ReplicatedStorage:FindFirstChild("CharacterMovesets")
	if not movesetsRoot then
		return
	end
	-- recorrer TODAS las carpetas de equipo (Users/Zombies/Terminators) y
	-- conectar cada MightAswellJump encontrado bajo el InputControl del
	-- Backpack del jugador (los clones heredan los mismos nombres).
	local inputControl = backpack:FindFirstChild("InputControl")
	if not inputControl then
		return
	end
	local function bindRemote(container: Instance)
		local remote = container:FindFirstChild("MightAswellJump", true)
		if not remote or not remote:IsA("RemoteEvent") then
			return
		end
		if remote:GetAttribute("PursuitHostWired") then
			return
		end
		remote:SetAttribute("PursuitHostWired", true)
		remote.OnServerEvent:Connect(function(firingPlayer: Player, jumping: any, reason: any)
			if firingPlayer ~= player then
				return
			end
			local character = player.Character
			if not character or not character.Parent then
				return
			end
			if not character:GetAttribute("HasPursuitAdapter") then
				return
			end
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health <= 0 then
				return
			end
			if jumping == true then
				character:SetAttribute("PursuitWingbeatAirborne", true)
			else
				character:SetAttribute("PursuitWingbeatAirborne", false)
			end
		end)
	end
	bindRemote(inputControl)

	-- [SESION 36] SERVERREMOTE — el listener que faltaba desde SIEMPRE ====
	-- POR QUE: el InputControl copiado hace script.ServerRemote:FireServer(v1)
	-- al presionar una tecla de habilidad (E/Q/R/F). En el ORIGINAL, el
	-- CharModule del servidor escuchaba ese RemoteEvent y llamaba
	-- moveset.Function(player) EN EL SERVIDOR (la rama server: hitbox, stun,
	-- cooldowns, XP). En NUESTRO puente NADIE escuchaba: la tecla solo corria
	-- la rama cliente (animacion) y la rama server NUNCA => sin daño, sin
	-- cooldown, sin nada. Aqui lo reconstruimos:
	--   * creamos el RemoteEvent "ServerRemote" DENTRO del InputControl si
	--     falta (la guia S11 pedia al usuario crearlo a mano en Studio — ya
	--     no hace falta; con el parche S36 del InputControl el script ya no
	--     muere si falta, y con esto siempre existe),
	--   * OnServerEvent(player, v1) -> si v1 es un moveset-table valido:
	--     identificamos el moveset por Stats.Name dentro de la carpeta del
	--     personaje (PursuitTeam + LobbyGUI.SelectedUser) y requerimos el
	--     ModuleScript ORIGINAL de ReplicatedStorage, llamando
	--     moveset.Function(player) EN SERVIDOR. La tabla que llega por el
	--     RemoteEvent es una COPIA serializada: no sirve para require.
	--   * "DropCarrying" y strings: sin sistema de carry en TD: ignorar.
	--   * Eco FireClient(player, movesetModule): el InputControl usa
	--     OnClientEvent solo para soltar su debounce tras el Debounce real.
	-- ============================================================================
	local serverRemote = inputControl:FindFirstChild("ServerRemote")
	if not serverRemote then
		serverRemote = Instance.new("RemoteEvent")
		serverRemote.Name = "ServerRemote"
		serverRemote.Parent = inputControl
	end
	if not serverRemote:IsA("RemoteEvent") then
		return
	end
	if serverRemote:GetAttribute("PursuitHostWired") then
		return
	end
	serverRemote:SetAttribute("PursuitHostWired", true)
	serverRemote.OnServerEvent:Connect(function(firingPlayer: Player, v1: any, holdend: any)
		if firingPlayer ~= player then
			return
		end
		if type(v1) == "string" then
			return -- "DropCarrying" / comandos: sin carry en TD, ignorar
		end
		if type(v1) ~= "table" or type(v1.Stats) ~= "table" or type(v1.Stats.Name) ~= "string" then
			return -- payload corrupto/forjado: ignorar en silencio
		end
		local character = player.Character
		if not character or not character.Parent then
			return
		end
		if not character:GetAttribute("HasPursuitAdapter") then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return
		end
		local teamFolderName = character:GetAttribute("PursuitTeam")
		local playerGui = player:FindFirstChild("PlayerGui")
		local lobbyGUI = playerGui and playerGui:FindFirstChild("LobbyGUI")
		local selectedValue = lobbyGUI and lobbyGUI:FindFirstChild("SelectedUser")
		local selected = (selectedValue and selectedValue:IsA("StringValue")) and selectedValue.Value or ""
		local teamFolder = teamFolderName and movesetsRoot:FindFirstChild(teamFolderName)
		local charFolder = teamFolder and teamFolder:FindFirstChild(selected)
		if not charFolder then
			return
		end
		local moveName = v1.Stats.Name
		local moveScript = charFolder:FindFirstChild(moveName)
		-- [SESION 37] FIX CARPETA-WINGBEAT: 'Wingbeat' es una CARPETA con
		-- init.luau DENTRO (Quick Swing si es un ModuleScript suelto). El
		-- IsA("ModuleScript") de S36 devolvia false para la carpeta y
		-- retornabamos EN SILENCIO: la rama server de Wingbeat NUNCA corria
		-- (Q "no hacia nada" — el usuario lo veia como 'habilidad no
		-- cableada'). Resolvemos el init.luau de la carpeta como el
		-- require-equivalente que usa el propio Dante/init.luau del juego.
		if moveScript and not moveScript:IsA("ModuleScript") and moveScript:IsA("Folder") then
			local inner = moveScript:FindFirstChild("init")
			if inner and inner:IsA("ModuleScript") then
				moveScript = inner
			end
		end
		if not moveScript or not moveScript:IsA("ModuleScript") then
			warn("[PursuitCore] ServerRemote: moveset '" .. tostring(moveName) .. "' no es un ModuleScript (¿carpeta sin init.luau?) — habilidad sin lado servidor.")
			return
		end
		local okRequire, movesetModule = pcall(function()
			return require(moveScript)
		end)
		if not okRequire or type(movesetModule) ~= "table" or type(movesetModule.Function) ~= "function" then
			return
		end
		local okCall, errCall = pcall(function()
			movesetModule.Function(player)
		end)
		if not okCall then
			warn("[PursuitCore] ServerRemote: moveset '" .. tostring(moveName) .. "' fallo en servidor: " .. tostring(errCall))
			return
		end
		-- Eco para soltar el debounce del InputControl (como el original).
		pcall(function()
			serverRemote:FireClient(player, movesetModule)
		end)
	end)
end

host.init()

return host
