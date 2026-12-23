-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setFly = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11) --[[ Line: 3 ]] --[[ Name: setFly ]]
    -- upvalues: v0 (copy)
    local v12 = nil
    local v13 = nil
    local v14 = nil
    
    -- [FIX] Debounce local para evitar spam de la tecla
    local isFlyingLocal = false

    v0.fly = function(v15) --[[ Line: 13 ]] --[[ Name: fly ]]
        -- upvalues: v5 (copy), v8 (copy), v4 (copy), v0 (ref)
        if v15 == Enum.UserInputState.Begin then
            -- [FIX] Verificaciones estrictas antes de volar
            if isFlyingLocal then return end -- Si ya estamos intentando volar, no hacer nada
            if v4:FindFirstChild("knockback") then return end -- Si tenemos knockback, no volar
            if v6:HasTag(v2, "stunned") then return end -- Si estamos stuneados, no volar
            if v10.fly[1]:GetAttribute("active") == true then v0.cancelFly() return end -- Si ya está activo, cancelar
            
            if v5.checkForCooldowns(v8, "tailsdollFlyCooldown") == false then
                isFlyingLocal = true -- Bloquear input
                v0.callFly()
                v5.secureLocalCooldowns(v8, "tailsdollFlyCooldown")
            end
        end
    end

    v0.callFly = function() --[[ Line: 29 ]] --[[ Name: callFly ]]
        -- upvalues: v11 (copy), v9 (copy), v10 (copy), v12 (ref), v7 (copy), v1 (ref), v3 (ref), v4 (ref)
        v11:FireServer("fly")
        v9.fly:Play(0.2)
        v10.fly[1]:SetAttribute("active", true)
        
        -- [FIX] Limpiar conexión anterior si existe por seguridad
        if v12 then v12:Disconnect() v12 = nil end

        v12 = v7.RenderStepped:Connect(function() --[[ Line: 41 ]]
            -- upvalues: v1 (ref), v3 (ref), v4 (ref), v9 (ref)
            
            -- [FIX CRÍTICO] Si el jugador es stuneado, muerto o noqueado, CORTAR EL VUELO INMEDIATAMENTE
            if v6:HasTag(v2, "stunned") or v6:HasTag(v2, "knocked") or v4:FindFirstChild("knockback") then
                v0.cancelFly(true)
                return
            end
            
            local l_Y_0 = v1.CFrame.LookVector.Y
            local l_MoveDirection_0 = v3.MoveDirection
            local v18 = Vector3.new(l_MoveDirection_0.X, l_Y_0, l_MoveDirection_0.Z)
            
            if v3.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
                v4.Velocity = v18 * 78 + Vector3.new(0, 5, 0, 0) -- [DOLL-V2] buff: 70 -> 78
                if not v9.fly.IsPlaying then
                    v9.fly:Play(0.2)
                end
            else
                v4.Velocity = v18 * 6 -- [DOLL-V2] QoL: control vertical en reposo 2 -> 6
                if v9.fly.IsPlaying then
                    v9.fly:Stop(0.2)
                end
            end
        end)
    end

    v0.cancelFly = function(isForced) --[[ Line: 77 ]] --[[ Name: cancelFly ]] -- [DOLL-V2] isForced: solo el corte por stun/knock frena en seco
        -- upvalues: v11 (copy), v9 (copy), v10 (copy), v12 (ref)
        v11:FireServer("cancelFly")
        v9.fly:Stop(0.2)
        v10.fly[1]:SetAttribute("active", false)
        
        if v12 ~= nil then
            v12:Disconnect()
            v12 = nil
        end
        
        -- [FIX] Liberar debounce local
        isFlyingLocal = false
        
        -- [DOLL-V2] Liberación suave: si el corte NO es forzado (cancelado a mano
        -- o fin natural del vuelo), se conserva el impulso para un planeo natural.
        -- Solo el corte forzado (stun/knockback/knockback del golpe) frena en seco.
        if isForced then
            v4.Velocity = Vector3.new(0,0,0)
        end
    end

    v13 = v6:GetInstanceAddedSignal("knocked"):Connect(function(v19) --[[ Line: 98 ]]
        -- upvalues: v2 (copy), v0 (ref)
        if v19 == v2 then
            v0.cancelFly(true) -- [DOLL-V2] corte forzado
        end
    end)
    
    -- [FIX] Detectar stun también
    local stunConn = v6:GetInstanceAddedSignal("stunned"):Connect(function(v19)
        if v19 == v2 then
            v0.cancelFly(true) -- [DOLL-V2] corte forzado
        end
    end)

    v14 = v6:GetInstanceRemovedSignal("flying"):Connect(function(v20) --[[ Line: 108 ]]
        -- upvalues: v2 (copy), v0 (ref)
        if v20 == v2 then
            v0.cancelFly()
        end
    end)
end
return v0