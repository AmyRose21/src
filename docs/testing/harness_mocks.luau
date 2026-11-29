--!strict
-- harness_mocks.luau — Mock del API de Roblox para testear ChaosEmeralds V5
-- con el interprete oficial de Luau (sin Studio). Se concatena ANTES del script.

-- El CLI de Luau congela _G: el script escribe _G.globalEmeraldsCollected,
-- asi que lo sustituimos por una tabla escribible (asignar la global SI funciona).
_G = {}

-- ============ captura de salida ============
local CAPTURED_PRINTS = {}
local CAPTURED_WARNS = {}
local function mockPrint(...)
        local parts = {}
        for i = 1, select("#", ...) do
                parts[#parts + 1] = tostring(select(i, ...))
        end
        CAPTURED_PRINTS[#CAPTURED_PRINTS + 1] = table.concat(parts, " ")
end
local function mockWarn(...)
        local parts = {}
        for i = 1, select("#", ...) do
                parts[#parts + 1] = tostring(select(i, ...))
        end
        CAPTURED_WARNS[#CAPTURED_WARNS + 1] = table.concat(parts, " ")
end
print = mockPrint
warn = mockWarn

-- ============ reloj virtual + scheduler de tasks ============
local clockNow = 0
tick = function() return clockNow end

local SCHED = {} -- {co, wake, dead}
local DEAD_CO = {} -- hilos cancelados de forma permanente (task.cancel real)
local task = {}
task = {
        spawn = function(fn)
                local co = coroutine.create(fn)
                SCHED[#SCHED + 1] = { co = co, wake = clockNow, dead = false }
                return co
        end,
        wait = function(t)
                return coroutine.yield(t or 0.03)
        end,
        delay = function(t, fn)
                local co = coroutine.create(function()
                        task.wait(t)
                        fn()
                end)
                SCHED[#SCHED + 1] = { co = co, wake = clockNow, dead = false }
                return co
        end,
        defer = function(fn)
                return task.spawn(fn)
        end,
        cancel = function(co)
                DEAD_CO[co] = true
                for _, e in ipairs(SCHED) do
                        if e.co == co then
                                e.dead = true
                        end
                end
        end,
        spawnId = 0,
}
task.spawnId = 0

local function stepUntil(target)
        while true do
                local bestIdx, best = nil, nil
                for i, e in ipairs(SCHED) do
                        if not e.dead and not DEAD_CO[e.co] and e.wake <= target and (best == nil or e.wake < best.wake) then
                                bestIdx, best = i, e
                        end
                end
                if not bestIdx then
                        break
                end
                table.remove(SCHED, bestIdx)
                if clockNow < best.wake then
                        clockNow = best.wake
                end
                local ok, res = coroutine.resume(best.co)
                if not ok then
                        error("TASK RUNTIME ERROR: " .. tostring(res), 0)
                end
                if coroutine.status(best.co) ~= "dead" and not DEAD_CO[best.co] then
                        local delayT = (type(res) == "number") and res or 0.03
                        SCHED[#SCHED + 1] = { co = best.co, wake = clockNow + delayT, dead = false }
                end
        end
        if clockNow < target then
                clockNow = target
        end
end

-- ============ señales ============
local function newSignal()
        local s = {}
        s._conns = {}
        local sig = setmetatable({}, {
                __index = s,
        })
        function s.Connect(_, fn)
                local conn = { Connected = true, _fn = fn }
                function conn.Disconnect(_self)
                        conn.Connected = false
                end
                s._conns[#s._conns + 1] = conn
                return conn
        end
        function s.Fire(_, ...)
                for _, c in ipairs(s._conns) do
                        if c.Connected then
                                c._fn(...)
                        end
                end
        end
        return sig
end

-- ============ Vector3 / CFrame / Color3 / Enum / TweenInfo ============
local V3MT = {}
V3MT.__add = function(a, b)
        return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
V3MT.__sub = function(a, b)
        return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
V3MT.__index = function(t, k)
        if k == "Magnitude" then
                return math.sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z)
        end
        return nil
end
Vector3 = {}
Vector3.new = function(x, y, z)
        return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V3MT)
end
Vector3.zero = Vector3.new(0, 0, 0)

CFrame = {}
local CFMT = {}
CFMT.__mul = function(a, _b)
        return a
end
CFMT.__add = function(a, b)
        return CFrame.new(a.Position + b)
end
CFrame.new = function(x, y, z)
        local pos
        if type(x) == "table" then
                pos = x
        else
                pos = Vector3.new(x, y, z)
        end
        return setmetatable({ Position = pos }, CFMT)
end
CFrame.Angles = function(_x, _y, _z)
        return CFrame.new(0, 0, 0)
end

Color3 = {}
Color3.fromRGB = function(r, g, b)
        return { R = r, G = g, B = b }
end
Color3.new = function(r, g, b)
        return { R = r or 0, G = g or 0, B = b or 0 }
end

Enum = setmetatable({}, {
        __index = function(_t, key)
                local lvl = setmetatable({}, {
                        __index = function(_t2, key2)
                                return key .. "." .. key2
                        end,
                })
                return lvl
        end,
})

TweenInfo = {}
TweenInfo.new = function(...)
        return { args = ... }
end

-- secuencias para ParticleEmitter (applySuper*Visuals)
ColorSequence = {}
ColorSequence.new = function(...) return { _seq = ... } end
NumberSequence = {}
NumberSequence.new = function(...) return { _seq = ... } end
NumberSequenceKeypoint = {}
NumberSequenceKeypoint.new = function(...) return { _kp = ... } end
NumberRange = {}
NumberRange.new = function(...) return { _rng = ... } end
Vector2 = {}
Vector2.new = function(...) return { _v2 = ... } end

-- ============ typeof ============
typeof = function(v)
        if type(v) == "table" and rawget(v, "_mockInstance") then
                return "Instance"
        end
        return type(v)
end

-- ============ CollectionService + tag store ============
local TAGSTORE = setmetatable({}, { __mode = "k" })
local CollectionService = {
        -- firma estilo Roblox: se invocan con DOS PUNTOS (self implicito)
        AddTag = function(_self, inst, tag)
                local t = TAGSTORE[inst]
                if not t then
                        t = {}
                        TAGSTORE[inst] = t
                end
                t[tag] = true
        end,
        RemoveTag = function(_self, inst, tag)
                local t = TAGSTORE[inst]
                if t then
                        t[tag] = nil
                end
        end,
        HasTag = function(_self, inst, tag)
                local t = TAGSTORE[inst]
                return (t and t[tag] == true) or false
        end,
        GetTagged = function(_self, _tag)
                return {}
        end,
}

-- ============ MockInstance ============
local BASEPART_CLASSNAMES = { Part = true }

local InstanceMT
local function newInst(className)
        local inst = {}
        inst._mockInstance = true
        inst._className = className
        inst._children = {}
        inst._attrs = {}
        inst._destroyed = false
        inst._pivot = nil
        inst._signals = {}
        inst.Name = className

        if BASEPART_CLASSNAMES[className] then
                inst.CanTouch = true
                inst.CanQuery = true
                inst.CanCollide = true
                inst.Anchored = false
                inst.Massless = false
                inst.Position = Vector3.new(0, 0, 0)
                inst.Size = Vector3.new(1, 1, 1)
                inst.Transparency = 0
        end
        if className == "Sound" then
                inst.SoundId = ""
                inst.Volume = 0.5
                inst.Looped = false
                inst.PlaybackSpeed = 1
                inst.RollOffMode = "Linear"
                function inst.Play(_self) end
                function inst.Stop(_self) end
        end
        if className == "Humanoid" then
                inst.Health = 100
                inst.WalkSpeed = 16
                inst.JumpPower = 50
                inst.HipHeight = 2
        end
        if className == "Motor6D" or className == "Weld" then
                inst.C0 = CFrame.new(0, 0, 0)
                inst.Part0 = nil
                inst.Part1 = nil
        end

        local self = setmetatable(inst, InstanceMT)
        return self
end

InstanceMT = {
        __index = function(t, k)
                if k == "Parent" then
                        return rawget(t, "_parent")
                end
                if k == "Touched" then
                        local sig = t._signals.Touched
                        if not sig then
                                sig = newSignal()
                                t._signals.Touched = sig
                        end
                        return sig
                end
                if k == "ClassName" then
                        return t._className
                end
                -- metodos
                local methods = rawget(getmetatable(t), "_methods")
                if methods and methods[k] then
                        return methods[k]
                end
                -- acceso a hijos por nombre (instance.hijo, como en Roblox)
                local ch = rawget(t, "_children")
                if ch then
                        for _, c in ipairs(ch) do
                                if c.Name == k then
                                        return c
                                end
                        end
                end
                return nil
        end,
        __newindex = function(t, k, v)
                if k == "Parent" then
                        -- [FIX] el padre se guarda en _parent interno: asignar
                        -- Parent=nil borra la clave y perdia el padre anterior
                        local old = rawget(t, "_parent")
                        if old and rawget(old, "_children") then
                                local ch = rawget(old, "_children")
                                for i, c in ipairs(ch) do
                                        if c == t then
                                                table.remove(ch, i)
                                                break
                                        end
                                end
                        end
                        rawset(t, "_parent", v)
                        if v and rawget(v, "_children") then
                                table.insert(rawget(v, "_children"), t)
                        end
                        return
                end
                rawset(t, k, v)
        end,
}

local METHODS = {}
InstanceMT._methods = METHODS

function METHODS.IsA(t, cls)
        local cn = t._className
        if cn == cls then
                return true
        end
        if cls == "BasePart" and BASEPART_CLASSNAMES[cn] then
                return true
        end
        return false
end

function METHODS.GetChildren(t)
        -- Roblox devuelve un snapshot: devolver copia para que destruir durante
        -- la iteracion no salte elementos (bug del mock: ipairs sobre tabla viva)
        return table.clone(t._children)
end

function METHODS.GetDescendants(t)
        local out = {}
        local function walk(node)
                for _, c in ipairs(node._children) do
                        out[#out + 1] = c
                        walk(c)
                end
        end
        walk(t)
        return out
end

function METHODS.FindFirstChild(t, name, recursive)
        for _, c in ipairs(t._children) do
                if c.Name == name then
                        return c
                end
        end
        if recursive then
                for _, c in ipairs(t._children) do
                        local r = c:FindFirstChild(name, true)
                        if r then
                                return r
                        end
                end
        end
        return nil
end

function METHODS.FindFirstChildOfClass(t, cls)
        for _, c in ipairs(t._children) do
                if c._className == cls then
                        return c
                end
        end
        return nil
end

function METHODS.FindFirstChildWhichIsA(t, cls)
        for _, c in ipairs(t._children) do
                if c:IsA(cls) then
                        return c
                end
        end
        return nil
end

function METHODS.Clone(t)
        local copy = newInst(t._className)
        copy.Name = t.Name
        for k, v in pairs(t._attrs) do
                copy._attrs[k] = v
        end
        for _, prop in ipairs({ "CanTouch", "CanQuery", "CanCollide", "Anchored", "Massless", "Position", "Size", "Transparency", "SoundId", "Volume", "Looped", "PlaybackSpeed", "RollOffMode", "Health", "WalkSpeed", "JumpPower", "HipHeight", "C0", "Part0", "Part1", "Color", "Material", "Range", "Brightness", "AnimationId", "Priority" }) do
                if rawget(t, prop) ~= nil then
                        rawset(copy, prop, rawget(t, prop))
                end
        end
        local newPrimary = nil
        for _, c in ipairs(t._children) do
                local cc = c:Clone()
                cc.Parent = copy
                if t.PrimaryPart == c then
                        newPrimary = cc
                end
        end
        copy.PrimaryPart = newPrimary or t.PrimaryPart
        return copy
end

function METHODS.Destroy(t)
        t._destroyed = true
        local old = rawget(t, "_parent")
        if old and rawget(old, "_children") then
                local ch = rawget(old, "_children")
                for i, c in ipairs(ch) do
                        if c == t then
                                table.remove(ch, i)
                                break
                        end
                end
        end
        rawset(t, "_parent", nil)
end

function METHODS.PivotTo(t, cf)
        t._pivot = cf
end

function METHODS.GetPivot(t)
        return t._pivot or CFrame.new(Vector3.new(0, 0, 0))
end

function METHODS.GetExtentsSize(_t)
        return Vector3.new(240, 60, 240)
end

function METHODS.SetAttribute(t, k, v)
        t._attrs[k] = v
end

function METHODS.GetAttribute(t, k)
        return t._attrs[k]
end

function METHODS.AddTag(t, tag)
        CollectionService:AddTag(t, tag)
end

function METHODS.RemoveTag(t, tag)
        CollectionService:RemoveTag(t, tag)
end

function METHODS.HasTag(t, tag)
        return CollectionService:HasTag(t, tag)
end

function METHODS.GetFullName(t)
        if t.Parent and t.Parent.GetFullName then
                return t.Parent:GetFullName() .. "." .. t.Name
        end
        return t.Name
end

function METHODS.LoadAnimation(_t, _anim)
        local markers = {}
        local track = {}
        track.Priority = nil
        -- [SIMULACION] Play() reproduce la 'animacion': a +1s el marcador
        -- 'No music', a +2s el 'Super' y a +3s el track se detiene (Stopped),
        -- que es donde el original ejecuta el unfreeze + watcher + limpieza.
        function track.Play(_self)
                task.delay(1, function()
                        local m = track._markers["No music"]
                        if m then m:Fire() end
                end)
                task.delay(2, function()
                        local m = track._markers["Super"]
                        if m then m:Fire() end
                end)
                task.delay(3, function()
                        track.Stopped:Fire()
                end)
        end
        function track.Stop(_self)
                track.Stopped:Fire()
        end
        track.Stopped = newSignal()
        track._markers = markers
        function track.GetMarkerReachedSignal(_self, name)
                local sig = markers[name]
                if not sig then
                        sig = newSignal()
                        markers[name] = sig
                end
                return sig
        end
        return track
end

Instance = {}
Instance.new = function(className)
        return newInst(className)
end

-- ============ servicios y tree raiz ============
local function folder(name)
        local f = newInst("Folder")
        f.Name = name
        return f
end

-- workspace
local workspaceInst = newInst("Folder")
workspaceInst.Name = "Workspace"
workspaceInst.RayHit = nil
function METHODS.Raycast(_t, origin, _dir)
        if workspaceInst.RayHit then
                return { Position = workspaceInst.RayHit }
        end
        return { Position = origin - Vector3.new(0, 4, 0) }
end
workspace = workspaceInst

-- Players
local PlayersMock
PlayersMock = {
        _players = {},
        GetPlayers = function(t)
                return t._players
        end,
        GetPlayerFromCharacter = function(_t, char)
                for _, p in ipairs(PlayersMock._players) do
                        if p.Character == char then
                                return p
                        end
                end
                return nil
        end,
}
local function newPlayer(name)
        local p = {
                Name = name,
                Character = nil,
                UserId = 1,
                Parent = nil,
        }
        PlayersMock._players[#PlayersMock._players + 1] = p
        return p
end

-- RunService
local RunServiceMock = { Heartbeat = newSignal() }

-- SoundService
local soundService = folder("SoundService")
soundService.Name = "SoundService"
local soundEffectsGroup = folder("soundEffects")
soundEffectsGroup.Parent = soundService
local mainSounds = folder("mainSounds")
mainSounds.Parent = soundService
local superTheme = newInst("Sound")
superTheme.Name = "Super_Amy_Theme"
superTheme.Parent = mainSounds

-- TweenService
local TweenServiceMock = {
        Create = function(_self, _inst, _info, _props)
                return { Play = function() end, Cancel = function() end }
        end,
}

-- Debris
local DebrisMock = { AddItem = function(_self, _item, _t) end }

-- ReplicatedStorage
local replicatedStorage = folder("ReplicatedStorage")
local remotesFolder = folder("remotes")
remotesFolder.Parent = replicatedStorage
local actionsRemote = folder("RemoteEvent")
actionsRemote.Name = "actions"
actionsRemote.OnServerEvent = newSignal()
actionsRemote._fire = function(...) actionsRemote.OnServerEvent:Fire(...) end
actionsRemote.Parent = remotesFolder

-- ServerStorage con assets
local serverStorage = folder("ServerStorage")
local assetsFolder = folder("assets")
assetsFolder.Parent = serverStorage

local EMERALD_NAMES_MOCK = { "blue_emerald", "cyan_emerald", "green_emerald", "purple_emerald", "red_emerald", "silver_emerald", "yellow_emerald" }
for _, emName in ipairs(EMERALD_NAMES_MOCK) do
        local m = newInst("Model")
        m.Name = emName
        local primary = newInst("Part")
        primary.Name = "ChaosEmerald"
        primary.Position = Vector3.new(0, 3, 0)
        primary.Parent = m
        local aura = newInst("Part")
        aura.Name = "PulsingAura"
        aura.Position = Vector3.new(0, 3, 0)
        aura.Parent = m
        local deco = newInst("Part")
        deco.Name = "Shard"
        deco.Parent = m
        m.PrimaryPart = primary
        m.Parent = assetsFolder
end
local redRingAsset = newInst("Model")
redRingAsset.Name = "red ring"
local ringPart = newInst("Part")
ringPart.Name = "Ring"
ringPart.Parent = redRingAsset
redRingAsset.PrimaryPart = ringPart
redRingAsset.Parent = assetsFolder

-- ServerScriptService
local sss = folder("ServerScriptService")
sss.Name = "ServerScriptService"

local globalF = folder("global")
globalF.Parent = sss
local signalsF = folder("signals")
signalsF.Parent = globalF
local roundStartedSig = newSignal()
local roundStartedBE = folder("BindableEvent")
roundStartedBE.Name = "roundStarted"
roundStartedBE.Event = roundStartedSig
roundStartedBE._fire = function(...) roundStartedSig:Fire(...) end
roundStartedBE.Parent = signalsF
local roundEndedSig = newSignal()
local roundEndedBE = folder("BindableEvent")
roundEndedBE.Name = "roundEnded"
roundEndedBE.Event = roundEndedSig
roundEndedBE._fire = function(...) roundEndedSig:Fire(...) end
roundEndedBE.Parent = signalsF

local gameF = folder("game")
gameF.Name = "game"
gameF.Parent = sss

-- modulo maps (controlado por el driver)
local currentMapMock = nil
local currentMapNameMock = "N/A"
local mapsModuleMock = {
        get = function(_self, _fromWorkspace)
                return currentMapMock
        end,
        getName = function()
                return currentMapNameMock
        end,
}
local soundEffectsModuleMock = {}
local replicationModuleMock
replicationModuleMock = {
        _replicated = {},
        -- el script llama replication.handleReplication(nil, "gamemodeMessage", msg)
        -- con PUNTO: recibimos (nil, kind, msg)
        handleReplication = function(_nil, kind, msg, _extra)
                replicationModuleMock._replicated[#replicationModuleMock._replicated + 1] = tostring(kind) .. " :: " .. tostring(msg)
        end,
}
local roundsModuleMock = {
        inProgress = function()
                return true
        end,
}

local function moduleScript(name, value)
        local m = newInst("ModuleScript")
        m.Name = name
        m._moduleValue = value
        return m
end

local mapsMS = moduleScript("maps", mapsModuleMock)
mapsMS.Parent = gameF
local soundEffectsMS = moduleScript("soundEffects", soundEffectsModuleMock)
soundEffectsMS.Parent = gameF
local replicationMS = moduleScript("replication", replicationModuleMock)
replicationMS.Parent = gameF
local roundsMS = moduleScript("rounds", roundsModuleMock)
roundsMS.Parent = gameF

local modulesF = folder("modules")
modulesF.Parent = sss
local amyMusicMS = moduleScript("AmyMusicManager", {
        triggerSuperMode = function() end,
        deactivateSuperMode = function() end,
        onRoundStart = function() end,
        onRoundEnd = function() end,
        startMonitoring = function() end,
})
amyMusicMS.Parent = modulesF

-- require mock
require = function(target)
        if type(target) == "table" and rawget(target, "_moduleValue") ~= nil then
                return target._moduleValue
        end
        error("mock require: no es un ModuleScript mock: " .. tostring(target), 0)
end

-- game
local services = {
        RunService = RunServiceMock,
        Players = PlayersMock,
        ServerStorage = serverStorage,
        ServerScriptService = sss,
        CollectionService = CollectionService,
        TweenService = TweenServiceMock,
        Debris = DebrisMock,
        ReplicatedStorage = replicatedStorage,
        SoundService = soundService,
}
game = {
        GetService = function(_self, name)
                return services[name] or error("mock: servicio desconocido " .. name, 0)
        end,
}

-- ============ utilidades del driver ============
local HARNESS = {
        stepUntil = stepUntil,
        newPlayer = newPlayer,
        Players = PlayersMock,
        workspace = workspaceInst,
        ServerStorage = serverStorage,
        assets = assetsFolder,
        actionsRemote = actionsRemote,
        replicated = replicationModuleMock._replicated,
        roundStarted = roundStartedBE,
        roundEnded = roundEndedBE,
        CollectionService = CollectionService,
        prints = CAPTURED_PRINTS,
        warns = CAPTURED_WARNS,
        now = function()
                return clockNow
        end,
        setMap = function(mapModel, name)
                currentMapMock = mapModel
                currentMapNameMock = name
        end,
        newInst = newInst,
        folder = folder,
}

-- construye un mapa con slots de anillos
function HARNESS.makeMap(name, securedCount, randomizedCount, emeraldSpawnsCount, withRings)
        local map = newInst("Model")
        map.Name = name
        local default = folder("default")
        default.Parent = map
        local rings = folder("rings")
        rings.Parent = default
        local secured = folder("secured")
        secured.Parent = rings
        for i = 1, (securedCount or 0) do
                local sp = newInst("Part")
                sp.Name = "SecuredSpot" .. i
                sp.Position = Vector3.new(i * 10, 1, 0)
                sp.Parent = secured
                if withRings then
                        local r = redRingAsset:Clone()
                        r.Parent = sp
                end
        end
        local randomized = folder("randomized")
        randomized.Parent = rings
        for i = 1, (randomizedCount or 0) do
                local sp = newInst("Part")
                sp.Name = "RandomSpot" .. i
                sp.Position = Vector3.new(0, 1, i * 10)
                sp.Parent = randomized
                if withRings then
                        local r = redRingAsset:Clone()
                        r.Parent = sp
                end
        end
        if emeraldSpawnsCount and emeraldSpawnsCount > 0 then
                local esp = folder("emeraldSpawns")
                esp.Parent = default
                for i = 1, emeraldSpawnsCount do
                        local sp = newInst("Part")
                        sp.Name = "EmeraldSpot" .. i
                        sp.Position = Vector3.new(-i * 10, 1, 0)
                        sp.Parent = esp
                end
        end
        return map
end

-- construye un personaje de jugador
function HARNESS.makeCharacter(player, tags)
        local char = newInst("Model")
        char.Name = player.Name
        local hrp = newInst("Part")
        hrp.Name = "HumanoidRootPart"
        hrp.Position = Vector3.new(5, 5, 5)
        hrp.Parent = char
        local humanoid = newInst("Humanoid")
        humanoid.Name = "Humanoid"
        humanoid.Parent = char
        local animator = newInst("Animator")
        animator.Name = "Animator"
        animator.Parent = humanoid
        char.PrimaryPart = hrp
        char.Parent = workspaceInst
        player.Character = char
        for _, t in ipairs(tags or {}) do
                CollectionService:AddTag(char, t)
        end
        return char
end

-- dispara el Touched de una esmeralda con la parte del jugador
function HARNESS.touchEmerald(emeraldModel, character)
        local primary = emeraldModel.PrimaryPart or emeraldModel:FindFirstChildWhichIsA("BasePart")
        local hrp = character:FindFirstChild("HumanoidRootPart")
        primary.Touched:Fire(hrp)
end

function HARNESS.countWorkspaceEmeralds()
        local n = 0
        for _, c in ipairs(workspaceInst._children) do
                for _, name in ipairs(EMERALD_NAMES_MOCK) do
                        if c.Name == name then
                                n = n + 1
                        end
                end
        end
        return n
end

function HARNESS.getWorkspaceEmeralds()
        local out = {}
        for _, c in ipairs(workspaceInst._children) do
                for _, name in ipairs(EMERALD_NAMES_MOCK) do
                        if c.Name == name then
                                out[#out + 1] = c
                        end
                end
        end
        return out
end

function HARNESS.printHas(substr)
        for _, p in ipairs(CAPTURED_PRINTS) do
                if string.find(p, substr, 1, true) then
                        return true
                end
        end
        return false
end

function HARNESS.warnHas(substr)
        for _, w in ipairs(CAPTURED_WARNS) do
                if string.find(w, substr, 1, true) then
                        return true
                end
        end
        return false
end

function HARNESS.noScriptErrors()
        for _, w in ipairs(CAPTURED_WARNS) do
                if string.find(w, "[ChaosEmeralds] ERROR", 1, true) then
                        return false, w
                end
        end
        return true
end

HARNESS._G = _G
