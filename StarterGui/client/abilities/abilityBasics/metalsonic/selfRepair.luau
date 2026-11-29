--!strict
local v0 = {}

v0.setSelfRepair = function(v1, v2, v3, v4, v5, v6, v7)
    -- v1: displayPlayers, v2: abilities (ui), v3: remote, v4: userInput, v5: cooldowns folder, v6: mobile buttons, v7: gui module
    
    -- Crear botón móvil (reutilizamos template, posición 3 o 4 según preferencia, aquí usamos una custom)
    local mobileBtn = v6.createMobileButton("selfRepair", "metalsonicGrapple", "button3", false, nil, true)
    
    -- Configurar UI de PC (Tercer botón, letra C)
    local buttonUI = v2.selfRepair[1]
    
    -- Usamos una animación genérica o reutilizamos una existente para el cliente
    -- (La lógica visual fuerte está en el servidor/replication)
    
    v0.selfRepair = function(inputState)
        if inputState == Enum.UserInputState.Begin then
            -- Verificar cooldowns y estados bloqueantes
            if v5:FindFirstChild("metalsonicSelfRepairCooldown") == nil 
               and v2.grapple[1]:GetAttribute("active") == false 
               and v2.push[1]:GetAttribute("active") == false then
                
                v3:FireServer("selfRepair")
                -- No aplicamos cooldown local inmediato aquí porque el servidor valida la salud
            end
        end
    end
    
    -- Conectar Input
    v4:BindActionAtPriority("selfRepair", function(_, state, _)
        v0.selfRepair(state)
    end, false, 2003, Enum.KeyCode.C, Enum.KeyCode.ButtonL1)
    
    -- Conectar Botón Móvil
    mobileBtn.button.MouseButton1Click:Connect(function()
        v0.selfRepair(Enum.UserInputState.Begin)
    end)
    
    -- Ocultar/Mostrar según dispositivo (Gestionado por init, pero aseguramos visibilidad si es mobile)
    if v4.TouchEnabled then
        mobileBtn.Visible = true
    end
    
    -- [VISUAL] Escuchar evento para saber cuándo activar el UI de "Active"
    local connection
    connection = v3.OnClientEvent:Connect(function(action, status)
        if action == "selfRepairState" then
            if status == true then
                v2.selfRepair[1]:SetAttribute("active", true)
            else
                v2.selfRepair[1]:SetAttribute("active", false)
            end
        end
    end)
end

return v0