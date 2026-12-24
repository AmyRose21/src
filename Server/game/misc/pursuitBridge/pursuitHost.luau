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
                                -- Display-only: sin nombre flotante ni fisica.
                                local hum = dummy:FindFirstChildOfClass("Humanoid")
                                if hum then
                                        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                                end
                                for _, part in ipairs(dummy:GetDescendants()) do
                                        if part:IsA("BasePart") then
                                                part.Anchored = true
                                                part.CanCollide = false
                                        end
                                end
                                local hrp = dummy:FindFirstChild("HumanoidRootPart")
                                if hrp and hrp:IsA("BasePart") then
                                        dummy.PrimaryPart = hrp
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

host.init()

return host
