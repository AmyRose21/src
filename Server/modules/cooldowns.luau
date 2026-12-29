--!strict 

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local displayPlayers = ReplicatedStorage:FindFirstChild("displayPlayers")  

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
        return
    end

    local cooldownInstance = Instance.new("NumberValue")
    cooldownInstance.Name = cooldownName
    cooldownInstance.Value = duration
    cooldownInstance.Parent = plrCooldowns

    task.spawn(function() 
        while cooldownInstance.Parent and cooldownInstance.Value > 0 do
            -- [FIX RENDIMIENTO] Tick a 10Hz (antes cada frame): cada escritura del
            -- Value se replica a todos los clientes y el cliente solo muestra
            -- math.ceil() del valor, asi que 60 escrituras/seg eran 6x mas trafico.
            local dt = task.wait(0.1)
            
            -- [FIX ACELERACIÓN] Leemos el valor actual directamente.
            -- Esto permite que si otro script usa 'decreaseCooldown', el bucle respete ese cambio.
            local current = cooldownInstance.Value
            
            if workspace:GetAttribute("NoCd") then
                cooldownInstance.Value = 0
                break
            end

            -- [S60 · THE WORLD] Con el tiempo detenido por un stand los cooldowns
            -- tampoco corren (ReplicatedStorage.TimeStopped lo pone StandPowers).
            if ReplicatedStorage:GetAttribute("TimeStopped") then
                continue
            end

            -- Restamos el tiempo transcurrido
            cooldownInstance.Value = math.max(0, current - dt)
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
            cooldowns[v.Name] = v.Value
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
            cooldownInstance.Value = math.max(0, cooldownInstance.Value - amountToDecrease)
            -- Si llega a 0, el bucle lo destruirá en el siguiente tick, o podemos forzarlo aquí si queremos instantaneidad
        end
    else
        for i, v in plrCooldowns:GetChildren() do
            if v:IsA("NumberValue") then
                v.Value = math.max(0, v.Value - amountToDecrease)
            end
        end
    end
end

return {
    createCooldown = createCooldown,
    forceEndCooldown = forceDestroyCooldown,
    getPlrCooldowns = getPlrCooldowns, 
    isOnCooldown = isOnCooldown,
    decreaseCooldown = decreaseCooldown
}