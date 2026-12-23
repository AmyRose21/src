--!strict
local v0 = {}

-- [FIX] Variables de control local
local isBoosting = false
local lastUsageTime = 0 -- Evita el doble input en el mismo frame/segundo

v0.setSpeedBoost = function(v1, v2, v3, _, v5, v6, v7, v8, v9, v10, v11, v12) --[[ Line: 3 ]] --[[ Name: setSpeedBoost ]]
    -- upvalues: v0 (copy)
    local v13 = nil
    local v14 = nil
    
    v0.speedBoost = function(v15) --[[ Line: 11 ]] --[[ Name: speedBoost ]]
        -- upvalues: v12 (copy), v7 (copy), v0 (ref), v8 (copy), v3 (copy)
        if v15 == Enum.UserInputState.Begin then
            local currentTime = tick()
            
            -- [FIX 1] Bloqueo por tiempo (Hard Debounce)
            -- Si ha pasado menos de 0.5s desde el último uso, ignorar totalmente.
            if (currentTime - lastUsageTime) < 0.5 then
                return
            end

            -- [FIX 2] Verificaciones de estado físico y lógico
            if isBoosting or v3:FindFirstChild("startBoost") then
                return
            end

            -- [FIX 3] Verificar si ya tiene el tag (por si el servidor ya lo replicó)
            if v6:HasTag(v1, "speedBoostEnabled") or v6:HasTag(v1, "boostedSpeedEnabled") then
                return
            end

            if v12.checkForCooldowns(v7, "creamSpeedBoostCooldown") == false then
                -- Bloqueo inmediato
                isBoosting = true
                lastUsageTime = currentTime
                
                v0.callSpeedBoost()
                v12.secureLocalCooldowns(v7, "creamSpeedBoostCooldown")
                v8:FireServer("speedBoost")
            end
        end
    end

    v0.callSpeedBoost = function() --[[ Line: 29 ]] --[[ Name: callSpeedBoost ]]
        -- upvalues: v10 (copy), v11 (copy), v3 (copy), v2 (copy), v12 (copy), v6 (copy), v1 (copy), v5 (copy)
        
        -- [FIX 4] Limpieza preventiva agresiva
        -- Si por milagro del lag se creó uno anterior, lo destruimos antes de crear el nuevo.
        local oldBoost = v3:FindFirstChild("startBoost")
        if oldBoost then
            oldBoost:Destroy()
        end
        
        v10.boost:Play(0.1)
        local v16 = v11.fastWoosh:Clone()
        v16.Parent = v3
        v16.Enabled = true
        
        task.delay(0.3, function() --[[ Line: 42 ]]
            -- upvalues: v16 (copy)
            if v16 then
                v16.Enabled = false
                task.delay(1, function() --[[ Line: 47 ]]
                    -- upvalues: v16 (ref)
                    if v16 then v16:Destroy() end
                end)
            end
        end)
        
        local l_LinearVelocity_0 = Instance.new("LinearVelocity")
        l_LinearVelocity_0.Name = "startBoost"
        l_LinearVelocity_0.Attachment0 = v3:FindFirstChildOfClass("Attachment")
        l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        l_LinearVelocity_0.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
        
        -- Configurar velocidad
        if v2.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
            if v2.FloorMaterial == Enum.Material.Air then
                l_LinearVelocity_0.VectorVelocity = v2.MoveDirection * 90
            else
                l_LinearVelocity_0.VectorVelocity = v2.MoveDirection * 100
            end
        elseif v2.FloorMaterial == Enum.Material.Air then
            l_LinearVelocity_0.VectorVelocity = v3.CFrame.LookVector * 90
        else
            l_LinearVelocity_0.VectorVelocity = v3.CFrame.LookVector * 100
        end

        l_LinearVelocity_0.Parent = v3
        
        local function v18() --[[ Line: 67 ]]
            -- upvalues: v2 (ref), l_LinearVelocity_0 (copy), v3 (ref)
            if not l_LinearVelocity_0 or not l_LinearVelocity_0.Parent then return end -- Safety check

            if v2.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
                if v2.FloorMaterial == Enum.Material.Air then
                    l_LinearVelocity_0.VectorVelocity = v2.MoveDirection * 90
                else
                    l_LinearVelocity_0.VectorVelocity = v2.MoveDirection * 100
                end
            elseif v2.FloorMaterial == Enum.Material.Air then
                l_LinearVelocity_0.VectorVelocity = v3.CFrame.LookVector * 90
            else
                l_LinearVelocity_0.VectorVelocity = v3.CFrame.LookVector * 100
            end
        end
        
        local v19 = nil
        local v20 = nil
        local v21 = nil
        local v22 = nil
        
        v19 = l_LinearVelocity_0.Destroying:Connect(function() --[[ Line: 106 ]]
            -- upvalues: v18 (ref), v10 (ref), v12 (ref), v19 (ref), v21 (ref), v22 (ref), v20 (ref)
            v18 = nil
            v10.boost:Stop(0.2)
            v12.disconnectStuff({
                v19, 
                v21, 
                v22, 
                v20
            })
            
            -- [FIX 5] Liberar el bloqueo lógico SOLO cuando el impulso termina
            -- Añadimos un pequeño delay extra de seguridad
            task.delay(0.1, function()
                isBoosting = false
            end)
        end)
        
        v20 = v6:GetInstanceRemovedSignal("alive"):Connect(function(v23) --[[ Line: 119 ]]
            -- upvalues: v1 (ref), v16 (copy), l_LinearVelocity_0 (copy)
            if v23 == v1 then
                if v16 then v16.Enabled = false end
                if l_LinearVelocity_0 then l_LinearVelocity_0:Destroy() end
            end
        end)
        
        v21 = v2:GetPropertyChangedSignal("MoveDirection"):Connect(function() --[[ Line: 132 ]]
            -- upvalues: v18 (ref)
            if v18 then v18() end
        end)
        
        v22 = v2:GetPropertyChangedSignal("FloorMaterial"):Connect(function() --[[ Line: 138 ]]
            -- upvalues: v18 (ref)
            if v18 then v18() end
        end)
        
        -- Añadir al sistema de limpieza
        v5:AddItem(l_LinearVelocity_0, 0.3)
    end

    v0.cancelSpeedBoost = function() --[[ Line: 150 ]] --[[ Name: cancelSpeedBoost ]]
        -- upvalues: v6 (copy), v1 (copy), v8 (copy)
        if v6:HasTag(v1, "boostedSpeedEnabled") or v6:HasTag(v1, "speedBoostEnabled") then
            v8:FireServer("cancelSpeedBoost")
        end
    end

    v13 = v8.OnClientEvent:Connect(function(_, v25) --[[ Line: 159 ]]
        -- upvalues: v9 (copy)
        if v25 == "activateSpeedBoost" then
            v9.speedBoost[1]:SetAttribute("active", true)
            return
        else
            if v25 == "deactivateSpeedBoost" then
                v9.speedBoost[1]:SetAttribute("active", false)
            end
            return
        end
    end)

    v14 = v9.overheal[1]:GetAttributeChangedSignal("active"):Connect(function() --[[ Line: 174 ]]
        -- upvalues: v9 (copy)
        if v9.overheal[1]:GetAttribute("active") == true then
            v9.speedBoost[1].abilityName.Text = "dash"
            v9.speedBoost[2].abilityName.Text = "dash"
            return
        else
            v9.speedBoost[1].abilityName.Text = "speedboost"
            v9.speedBoost[2].abilityName.Text = "speedboost"
            return
        end
    end)
end
return v0