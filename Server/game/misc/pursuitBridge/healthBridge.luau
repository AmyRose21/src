--!strict
-- [PUENTE PURSUITCORE] healthBridge ==========================================
-- SINGLE SOURCE OF TRUTH (Sesion 10 design, do not change the direction):
--   displayPlayers.<player>.health  (NumberValue)  = THE real health (TD owns it)
--   Humanoid.Health                                = read/write MIRROR
--
-- What it does:
--   * applyMirror(): keeps Humanoid.Health in sync with the TD truth
--     (health.Value + temporalHealth absorbed, so copied PursuitCore modules
--     that read Humanoid.Health see the total, like in their game of origin).
--   * Capture: if anything (a copied PursuitCore moveset calling
--     DamageModule.Damage -> Humanoid:TakeDamage) writes the Humanoid WITHOUT
--     us having caused it, the delta is re-injected into the TD chain through
--     the "pursuitDamageRequested" signal (hitReg.server.luau listens to it
--     and applies evasion -> shield -> temporalHealth -> health + wounds +
--     setHurtFrame, the SAME chain as every TD hit).
--   * Anti-loop: __tdMirrorBusy flag + max 6 mirror events per hit window
--     (after that, extra mirror writes are dropped until the window cools,
--     so a feedback loop can never run away).
--   * Applies to EVERY morphed character (pursuit AND TD natives): TD
--     natives never touch Humanoid.Health themselves, so for them the bridge
--     is a silent no-op until a PursuitCore move writes their Humanoid.
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")

local healthBridge = {}

local MAX_EVENTS_PER_HIT = 6
local HIT_WINDOW = 0.5 -- seconds of quiet before the event counter resets

local active = {} -- [player] = state

local function getSignal(): BindableEvent?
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

local function effectiveHealth(displayFolder: Instance): number
        local healthValue = displayFolder:FindFirstChild("health")
        if not healthValue or not healthValue:IsA("NumberValue") then
                return -1
        end
        local total = healthValue.Value
        local temporal = healthValue:GetAttribute("temporalHealth")
        if type(temporal) == "number" and temporal > 0 then
                total += temporal
        end
        -- [FIX SESION 21c] DOWNED: health llega a 0 ANTES de que el servidor
        -- ponga blood=300 (handlePlayerDowned escribe health primero). Sin
        -- esto, el espejo mataba al proxy al entrar en downed (muerte +
        -- respawn no deseados: "el humanoid se resetea"). Con blood>0 el
        -- personaje sigue vivo, igual que un TD nativo downeado.
        if total <= 0 then
                local bloodValue = displayFolder:FindFirstChild("blood")
                if bloodValue and bloodValue:IsA("NumberValue") and bloodValue.Value > 0 then
                        return bloodValue.Value
                end
        end
        return math.max(0, total)
end

-- Write the TD truth into the Humanoid mirror.
local function applyMirror(state: any): boolean
        -- [SESION 16] Guardia de muerte: despues de Died el espejo se apaga
        -- (no revivamos a un muerto si algo escribe la vida TD mas tarde).
        if state.dead then
                return false
        end
        local humanoid = state.humanoid
        if not humanoid or not humanoid.Parent then
                return false
        end
        local displayFolder = state.displayFolder
        if not displayFolder or not displayFolder.Parent then
                return false
        end

        local target = effectiveHealth(displayFolder)
        if target < 0 then
                return false
        end

        -- anti-loop budget
        local now = os.clock()
        if now - state.windowAt > HIT_WINDOW then
                state.windowAt = now
                state.events = 0
        end
        if state.events >= MAX_EVENTS_PER_HIT then
                return false
        end

        if humanoid.MaxHealth < target then
                humanoid.MaxHealth = target
        end

        -- [FIX SESION 21c] VENTANA DOWNED: handlePlayerDowned escribe
        -- health=0 y LUEGO blood=300 (mismo frame, secuencial). Este
        -- callback corre en el instante intermedio (blood aún 0) y sin
        -- esta guardia escribiriamos proxy.Health=0 -> el proxy muere al
        -- ENTRAR en downed y Roblox lo respawnea ("el humanoid se resetea").
        -- Con isDowned activo (o blood a punto de llegar), re-leemos 0.2 s
        -- después: si para entonces blood>0 el espejo toma ese valor; si
        -- sigue todo en 0 es una muerte real y se escribe normalmente.
        if target <= 0 then
                local downedNow = displayFolder:GetAttribute("isDowned") == true
                local bloodNow = displayFolder:FindFirstChild("blood")
                local bloodVal = bloodNow and bloodNow:IsA("NumberValue") and bloodNow.Value or 0
                if downedNow or bloodVal > 0 then
                        task.delay(0.2, function()
                                if state.dead or state.busy then
                                        return
                                end
                                local reTarget = effectiveHealth(displayFolder)
                                if reTarget <= 0 then
                                        state.busy = true
                                        state.events += 1
                                        humanoid:SetAttribute("__tdMirrorBusy", true)
                                        pcall(function()
                                                humanoid.Health = 0
                                        end)
                                        humanoid:SetAttribute("__tdMirrorBusy", false)
                                        state.busy = false
                                else
                                        applyMirror(state)
                                end
                        end)
                        return true
                end
        end

        state.busy = true
        state.events += 1
        state.lastMirror = target
        humanoid:SetAttribute("__tdMirrorBusy", true)

        local ok = pcall(function()
                humanoid.Health = target
        end)

        humanoid:SetAttribute("__tdMirrorBusy", false)
        state.busy = false
        return ok
end

-- Something else wrote the Humanoid (a copied PursuitCore module did
-- TakeDamage on the victim). Convert that into TD-side damage.
local function onForeignHealthChange(state: any, newHealth: number)
        if state.busy then
                return
        end
        local humanoid = state.humanoid
        if not humanoid or not humanoid.Parent then
                return
        end
        if humanoid:GetAttribute("__tdMirrorBusy") then
                return
        end

        -- [SESION 16] Escritura externa que pone la vida en <= 0 = intencion de MATAR
        -- (TD mata asi para resetear: rounds.luau pone Health=0 al final de la zona;
        -- tambien el kill test). NO la reinyectamos como dano y NO restauramos el
        -- espejo (antes lo 'revivia' 0.1s despues y el reseteo nunca ocurria):
        -- bajamos la vida TD a 0 para que la muerte fluya por la via nativa
        -- (downed + Died + respawn automatico de Roblox).
        if newHealth <= 0 then
                local displayFolder = state.displayFolder
                if displayFolder and displayFolder.Parent then
                        local healthValue = displayFolder:FindFirstChild("health")
                        if healthValue and healthValue:IsA("NumberValue") and healthValue.Value > 0 then
                                healthValue.Value = 0
                        end
                end
                state.dead = true
                print("[PursuitCore] healthBridge: muerte externa aceptada (vida TD -> 0). El respawn de TD puede ocurrir con normalidad.")
                return
        end
        local last = state.lastMirror
        if last == nil then
                return
        end

        local delta = last - newHealth
        if delta > 0 then
                local signal = getSignal()
                local player = state.player
                local character = humanoid.Parent
                if signal and player and player.Parent and character then
                        -- re-inject through the official TD damage chain
                        signal:Fire(player, character, delta)
                end
        end

        -- re-sync the mirror afterwards (the chain may absorb part of the delta)
        task.delay(0.1, function()
                applyMirror(state)
        end)
end

function healthBridge.attach(player: Player)
        if not player or not player.Parent then
                return
        end
        healthBridge.detach(player)

        local character = player.Character
        if not character then
                return
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid then
                return
        end
        local displayFolder = displayPlayers and displayPlayers:FindFirstChild(player.Name)
        if not displayFolder then
                return
        end
        local healthValue = displayFolder:FindFirstChild("health")
        if not healthValue or not healthValue:IsA("NumberValue") then
                return
        end

        humanoid.BreakJointsOnDeath = false

        local state = {
                player = player,
                humanoid = humanoid,
                character = character,
                displayFolder = displayFolder,
                lastMirror = effectiveHealth(displayFolder),
                events = 0,
                windowAt = 0,
                busy = false,
                dead = false,
                conns = {},
        }

        state.conns[#state.conns + 1] = healthValue.Changed:Connect(function()
                applyMirror(state)
        end)
        -- [FIX SESION 21c] DESANGRADO: durante el downed el espejo vive de
        -- blood (effectiveHealth). Sin esta conexión, bajar la sangre no
        -- movía el espejo y la muerte por desangrado (blood->0) dejaba al
        -- proxy vivo para siempre. El revivedown tambien re-applya (health
        -- vuelve >0 y blood deja de contar).
        local bloodMirror = displayFolder:FindFirstChild("blood")
        if bloodMirror and bloodMirror:IsA("NumberValue") then
                state.conns[#state.conns + 1] = bloodMirror.Changed:Connect(function()
                        applyMirror(state)
                end)
        end
        state.conns[#state.conns + 1] = healthValue:GetAttributeChangedSignal("temporalHealth"):Connect(function()
                applyMirror(state)
        end)
        state.conns[#state.conns + 1] = humanoid.HealthChanged:Connect(function(newHealth)
                onForeignHealthChange(state, newHealth)
        end)
        -- if the character model is replaced or dies, stop listening
        state.conns[#state.conns + 1] = humanoid.Died:Connect(function()
                state.dead = true -- [SESION 16] el espejo se apaga al morir
        end)
        state.conns[#state.conns + 1] = character.AncestryChanged:Connect(function()
                if not character.Parent then
                        healthBridge.detach(player)
                end
        end)

        active[player] = state

        -- initial sync (skip the very first write if it would look like a foreign
        -- hit: we set lastMirror BEFORE connecting, so applyMirror just writes)
        applyMirror(state)
end

function healthBridge.detach(player: Player)
        local state = active[player]
        if not state then
                return
        end
        active[player] = nil
        for _, conn in ipairs(state.conns) do
                pcall(function()
                        conn:Disconnect()
                end)
        end
        state.conns = {}
end

function healthBridge.getMirror(player: Player): number?
        local state = active[player]
        if state then
                return state.lastMirror
        end
        return nil
end

Players.PlayerRemoving:Connect(function(player)
        healthBridge.detach(player)
end)

return healthBridge
