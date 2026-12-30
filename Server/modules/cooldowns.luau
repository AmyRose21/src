--!strict

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")

-- [S69 · RENDIMIENTO] Tiempo EXACTO restante de cada cooldown, en el servidor.
-- Los clientes solo muestran math.ceil(Value) del NumberValue (abilities/
-- shortcuts.luau · updateCooldownText), pero el Value se escribia 10 veces por
-- segundo y cada escritura se replica a TODOS los clientes (con 10 jugadores y
-- 4-6 cooldowns activos eran cientos de paquetes por segundo que no cambiaban
-- nada en pantalla). Ahora:
--   · el tiempo exacto vive en `state` (clave debil: se borra solo al destruir);
--   · el Value replicado solo se escribe cuando cambia el numero que se ve
--     (math.ceil), o al llegar a 0: la cuenta del jugador es identica;
--   · isOnCooldown sigue mirando si existe la instancia (sin cambios);
--   · getPlrCooldowns / decreaseCooldown usan el tiempo exacto (antes leian el
--     Value cada tick), asi que la logica del servidor no cambia;
--   · si otro script escribe el Value a mano se adopta como tiempo exacto
--     (StandPowers lo hace al rebobinar; mejor todavia: usar setCooldown).
type CooldownState = { exact: number, shown: number }
local state = setmetatable({} :: { [any]: CooldownState }, { __mode = "k" })

local function stateOf(cooldownInstance: NumberValue): CooldownState
    local st = state[cooldownInstance]
    local current = cooldownInstance.Value
    if st == nil then
        st = { exact = current, shown = current }
        state[cooldownInstance] = st
    elseif current ~= st.shown then
        -- escritura externa del Value: se adopta
        st.exact = current
        st.shown = current
    end
    return st
end

-- Fija el tiempo exacto; el Value replicado solo cambia si cambia math.ceil(value).
local function setExact(cooldownInstance: NumberValue, value: number)
    local st = stateOf(cooldownInstance)
    st.exact = value
    if value <= 0 or math.ceil(value) ~= math.ceil(st.shown) then
        cooldownInstance.Value = value
        st.shown = value
    end
end

local function createCooldown(player: Player, cooldownName: string, duration: number)
    assert(typeof(player) == "Instance" and player:IsA("Player"))
    assert(typeof(cooldownName) == "string")
    assert(typeof(duration) == "number" and duration >= 0)
    local displayPlr = displayPlayers:FindFirstChild(player.Name)
    if not displayPlr then return end

    local plrCooldowns = displayPlr:FindFirstChild("cooldowns")
    if not plrCooldowns then return end

    if workspace:GetAttribute("NoCd") then duration = 0.15 end

    -- Si ya existe, actualizamos el valor y salimos (el bucle existente manejará el nuevo tiempo)
    local existing = plrCooldowns:FindFirstChild(cooldownName)
    if existing and existing:IsA("NumberValue") then
        existing.Value = duration
        -- [S69] el bucle debe tomar `duration` como tiempo exacto aunque coincida
        -- con el ultimo Value que el propio bucle escribio
        state[existing] = { exact = duration, shown = duration }
        return
    end

    local cooldownInstance = Instance.new("NumberValue")
    cooldownInstance.Name = cooldownName
    cooldownInstance.Value = duration
    cooldownInstance.Parent = plrCooldowns
    state[cooldownInstance] = { exact = duration, shown = duration }

    task.spawn(function()
        while cooldownInstance.Parent do
            -- el bucle acaba en cuanto el tiempo exacto llega a 0 (tambien si
            -- otro script lo bajo a 0 con decreaseCooldown / setCooldown)
            if stateOf(cooldownInstance).exact <= 0 then break end

            -- [FIX RENDIMIENTO] Tick a 10Hz (antes cada frame): el cliente solo
            -- muestra math.ceil() del valor. [S69] ademas el Value ya no se
            -- escribe en cada tick: ver setExact.
            local dt = task.wait(0.1)

            -- [FIX ACELERACIÓN] Leemos el valor actual directamente.
            -- Esto permite que si otro script usa 'decreaseCooldown', el bucle respete ese cambio.
            local st = stateOf(cooldownInstance)

            if workspace:GetAttribute("NoCd") then
                setExact(cooldownInstance, 0)
                break
            end

            -- [S60 · THE WORLD] Con el tiempo detenido por un stand los cooldowns
            -- tampoco corren (ReplicatedStorage.TimeStopped lo pone StandPowers).
            if ReplicatedStorage:GetAttribute("TimeStopped") then
                continue
            end

            -- Restamos el tiempo transcurrido
            setExact(cooldownInstance, math.max(0, st.exact - dt))
        end

        if cooldownInstance and cooldownInstance.Parent then
            cooldownInstance:Destroy()
        end
    end)
end

local function forceDestroyCooldown(player: Player, cooldownName: string)
    assert(typeof(player) == "Instance" and player:IsA("Player"))
    assert(typeof(cooldownName) == "string")
    local displayPlr = displayPlayers:FindFirstChild(player.Name)
    if not displayPlr then
        return
    end

    local plrCooldowns = displayPlr:FindFirstChild("cooldowns")
    if not plrCooldowns then
        return
    end

    local cooldownInstance = plrCooldowns:FindFirstChild(cooldownName)
    if cooldownInstance then
        cooldownInstance:Destroy()
    end
end

-- [S69] Fija el tiempo exacto de un cooldown que YA existe (StandPowers.rewind
-- al restaurar los cooldowns de hace unos segundos). No crea nada.
local function setCooldown(player: Player, cooldownName: string, value: number)
    assert(typeof(player) == "Instance" and player:IsA("Player"))
    assert(typeof(cooldownName) == "string")
    assert(typeof(value) == "number")
    local displayPlr = displayPlayers:FindFirstChild(player.Name)
    if not displayPlr then
        return
    end

    local plrCooldowns = displayPlr:FindFirstChild("cooldowns")
    if not plrCooldowns then
        return
    end

    local cooldownInstance = plrCooldowns:FindFirstChild(cooldownName)
    if cooldownInstance and cooldownInstance:IsA("NumberValue") then
        setExact(cooldownInstance, math.max(0, value))
    end
end

local function getPlrCooldowns(player: Player): { [string]: number }?
    assert(typeof(player) == "Instance" and player:IsA("Player"))
    local displayPlr = displayPlayers:FindFirstChild(player.Name)
    if not displayPlr then
        return nil
    end

    local plrCooldowns = displayPlr:FindFirstChild("cooldowns")
    if not plrCooldowns then
        return nil
    end

    local cooldowns = {}
    for i, v in plrCooldowns:GetChildren() do
        if v:IsA("NumberValue") then
            -- [S69] tiempo exacto (el Value replicado puede ir hasta 1 s por detras)
            cooldowns[v.Name] = stateOf(v :: NumberValue).exact
        end
    end

    return cooldowns
end

local function isOnCooldown(player: Player, cooldownName: string)
    assert(typeof(cooldownName) == 'string')
    assert(typeof(player) == "Instance" and player:IsA("Player"))
    local displayPlr = displayPlayers:FindFirstChild(player.Name)
    if not displayPlr then
        return true
    end

    local plrCooldowns = displayPlr:FindFirstChild("cooldowns")
    if not plrCooldowns then
        return true
    end

    return plrCooldowns:FindFirstChild(cooldownName) ~= nil
end

local function decreaseCooldown(player: Player, cooldownName: string?, amountToDecrease: number)
    assert(typeof(player) == "Instance" and player:IsA("Player"))
    assert(typeof(amountToDecrease) == "number" and amountToDecrease >= 0)
    local displayPlr = displayPlayers:FindFirstChild(player.Name)
    if not displayPlr then
        return
    end

    local plrCooldowns = displayPlr:FindFirstChild("cooldowns")
    if not plrCooldowns then
        return
    end

    if cooldownName then
        assert(typeof(cooldownName) == "string")
        local cooldownInstance = plrCooldowns:FindFirstChild(cooldownName)
        if cooldownInstance and cooldownInstance:IsA("NumberValue") then
            -- Reducimos el valor directamente. El bucle 'while' leerá este nuevo valor.
            -- [S69] se resta sobre el tiempo EXACTO (antes sobre el Value, que era
            -- el mismo numero porque se escribia en cada tick)
            setExact(cooldownInstance :: NumberValue, math.max(0, stateOf(cooldownInstance :: NumberValue).exact - amountToDecrease))
            -- Si llega a 0, el bucle lo destruirá en el siguiente tick, o podemos forzarlo aquí si queremos instantaneidad
        end
    else
        for i, v in plrCooldowns:GetChildren() do
            if v:IsA("NumberValue") then
                setExact(v :: NumberValue, math.max(0, stateOf(v :: NumberValue).exact - amountToDecrease))
            end
        end
    end
end

return {
    createCooldown = createCooldown,
    forceEndCooldown = forceDestroyCooldown,
    setCooldown = setCooldown,
    getPlrCooldowns = getPlrCooldowns,
    isOnCooldown = isOnCooldown,
    decreaseCooldown = decreaseCooldown
}