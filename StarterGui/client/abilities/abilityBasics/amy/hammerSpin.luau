-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setHammerSpin = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11) --[[ Line: 3 ]] --[[ Name: setHammerSpin ]]
    -- upvalues: v0 (copy)
    v0.updateAbilityTable = function(v12) --[[ Line: 6 ]] --[[ Name: updateAbilityTable ]]
        -- upvalues: v8 (ref)
        v8 = v12
    end
    local v13 = {}
    local v14 = nil
    v0.hammerSpin = function(v15) --[[ Line: 18 ]] --[[ Name: hammerSpin ]]
        -- upvalues: v5 (copy), v11 (copy), v8 (ref), v0 (ref), v9 (copy)
        if v15 == Enum.UserInputState.Begin and v5.checkForCooldowns(v11, "amyHammerSpinCooldown") == false and v8.hammerThrow[1]:GetAttribute("active") == false and v8.hammerAttack[1]:GetAttribute("active") == false then
            v0.callHammerSpin()
            v5.secureLocalCooldowns(v11, "amyHammerSpinCooldown")
            v9:FireServer("hammerSpin")
        end
    end
    v0.callHammerSpin = function() --[[ Line: 39 ]] --[[ Name: callHammerSpin ]]
        -- upvalues: v2 (copy), v8 (ref), v7 (copy), v4 (copy), v5 (copy), v10 (copy), v3 (copy), v13 (copy), v0 (ref)
        
        -- [FIX SUPER AMY]: Si es Super, NO bloquear movimiento
        local isSuper = v1.Parent:GetAttribute("IsSuperForm") == true or v1.Parent:GetAttribute("IsAmyPrime") == true
        
        if not isSuper then
            v2.AutoRotate = false
            v4:SetAttribute("canRun", false)
            v4:SetAttribute("canJump", false)
        else
            -- Si es Super, asegurarnos que estén habilitados
            v4:SetAttribute("canRun", true)
            v4:SetAttribute("canJump", true)
        end
        
        v8.hammerSpin[1]:SetAttribute("active", true)
        v7.hammerSpin:Play(0.1, nil, 1.2)
        
        v5.setHitbox(v10, "mainHitbox", {
            v3.hammerSpinHitbox
        }, true, v13)
        task.delay(1.5, function() --[[ Line: 59 ]]
            -- upvalues: v8 (ref), v0 (ref)
            if v8.hammerSpin[1]:GetAttribute("active") == true then
                v0.cancelHammerSpin()
            end
        end)
    end
    v0.cancelHammerSpin = function() --[[ Line: 70 ]] --[[ Name: cancelHammerSpin ]]
        -- upvalues: v9 (copy), v2 (copy), v8 (ref), v7 (copy), v4 (copy), v5 (copy), v10 (copy)
        v9:FireServer("cancelHammerSpin")
        v2.AutoRotate = true
        v8.hammerSpin[1]:SetAttribute("active", false)
        v7.hammerSpin:Stop(0.3)
        
        -- Restaurar movimiento siempre al cancelar (por seguridad)
        v4:SetAttribute("canRun", true)
        v4:SetAttribute("canJump", true)
        
        v5.disconnectStuff({
            v10.mainHitbox
        })
    end
    v14 = v7.hammerSpin:GetMarkerReachedSignal("boost"):Connect(function() --[[ Line: 94 ]]
        -- upvalues: v1 (copy), v2 (copy), v6 (copy)
        local isSuper = v1.Parent:GetAttribute("IsSuperForm") or v1.Parent:GetAttribute("IsAmyPrime")
        
        -- En modo Super, quizás no quieras este pequeño impulso lineal si ya te estás moviendo libremente,
        -- o puedes dejarlo para dar una sensación de impacto. Lo dejaré pero solo si no se mueve mucho.
        if isSuper and v2.MoveDirection.Magnitude > 0.1 then
             return -- No aplicar boost forzado si ya corre
        end

        local l_LinearVelocity_0 = Instance.new("LinearVelocity")
        l_LinearVelocity_0.Name = "spinBoost"
        l_LinearVelocity_0.Attachment0 = v1:FindFirstChildOfClass("Attachment")
        l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        l_LinearVelocity_0.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
        if v2.MoveDirection ~= Vector3.new(0, 0, 0, 0) then
            l_LinearVelocity_0.VectorVelocity = v2.MoveDirection * 25
        else
            l_LinearVelocity_0.VectorVelocity = v1.CFrame.LookVector * 25
        end
        l_LinearVelocity_0.Parent = v1
        v6:AddItem(l_LinearVelocity_0, 0.15)
    end)
end
return v0