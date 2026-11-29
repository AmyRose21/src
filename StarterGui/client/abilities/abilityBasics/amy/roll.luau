-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setRoll = function(v1, v2, _, v4, v5, v6, v7, v8, v9) --[[ Line: 3 ]] --[[ Name: setRoll ]]
    -- upvalues: v0 (copy)
    v0.updateAbilityTable = function(v10) --[[ Line: 6 ]] --[[ Name: updateAbilityTable ]]
        -- upvalues: v7 (ref)
        v7 = v10
    end
    v0.roll = function(v11) --[[ Line: 12 ]] --[[ Name: roll ]]
        -- upvalues: v9 (copy), v5 (copy), v1 (copy), v0 (ref), v6 (copy)
        if v11 == Enum.UserInputState.Begin and v9.checkForCooldowns(v5, "amyRollCooldown") == false and v1.FloorMaterial ~= Enum.Material.Air then
            v0.callRoll()
            v9.secureLocalCooldowns(v5, "amyRollCooldown")
            v6:FireServer("roll")
        end
    end
    v0.callRoll = function() --[[ Line: 31 ]] --[[ Name: callRoll ]]
        -- upvalues: v7 (ref), v1 (copy), v8 (copy), v2 (copy), v9 (copy), v4 (copy), v6 (copy), v0 (ref)
        if v7.roll ~= nil and v7.roll[1] ~= nil and v1.FloorMaterial ~= Enum.Material.Air then
            v7.roll[1]:SetAttribute("active", true)
            v8.roll:Play(0.1, nil, 1.1)
            local l_LinearVelocity_0 = Instance.new("LinearVelocity")
            local l_Attachment_0 = v2:FindFirstChildOfClass("Attachment")
            local l_AlignOrientation_0 = Instance.new("AlignOrientation")
            local v15 = false
            local v16 = nil
            local v17 = nil
            local v18 = nil
            local v19 = nil
            local v20 = nil
            l_LinearVelocity_0.Name = "rollBoost"
            l_LinearVelocity_0.Attachment0 = v2:FindFirstChildOfClass("Attachment")
            l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
            -- [FIX] Aseguramos fuerza horizontal sólida y 0 en Y para que la gravedad actúe
            l_LinearVelocity_0.MaxAxesForce = Vector3.new(40000, 0, 40000)
            
            l_AlignOrientation_0.Name = "rollOrientation"
            l_AlignOrientation_0.Mode = Enum.OrientationAlignmentMode.OneAttachment
            l_AlignOrientation_0.RigidityEnabled = true
            
            v16 = v7.roll[1]:GetAttributeChangedSignal("enabled"):Connect(function() --[[ Line: 80 ]]
                -- upvalues: v7 (ref), l_LinearVelocity_0 (copy), l_AlignOrientation_0 (copy)
                if v7.roll[1]:GetAttribute("enabled") == false then
                    l_LinearVelocity_0:Destroy()
                    l_AlignOrientation_0:Destroy()
                end
            end)
            v17 = v8.roll:GetMarkerReachedSignal("sound"):Connect(function() --[[ Line: 94 ]]
                -- upvalues: v2 (ref), v9 (ref), v17 (ref)
                v2.land:Play()
                v9.disconnectStuff({
                    v17
                })
            end)
            v18 = v8.roll:GetMarkerReachedSignal("boost"):Connect(function() --[[ Line: 104 ]]
                -- upvalues: l_LinearVelocity_0 (copy), v2 (ref), l_Attachment_0 (copy), l_AlignOrientation_0 (copy), v9 (ref), v18 (ref), v20 (ref), v4 (ref), v15 (ref)
                l_LinearVelocity_0.Parent = v2
                
                -- [FIX CRITICO] Aplanar el vector de velocidad para evitar volar/subir artificialmente
                local lookDir = v2.CFrame.LookVector
                local flatDir = Vector3.new(lookDir.X, 0, lookDir.Z).Unit
                l_LinearVelocity_0.VectorVelocity = flatDir * 60
                
                l_Attachment_0.Orientation = -v2.Orientation
                l_AlignOrientation_0.Attachment0 = l_Attachment_0
                l_AlignOrientation_0.Parent = v2
                v9.disconnectStuff({
                    v18
                })
                v20 = v4.Stepped:Connect(function() --[[ Line: 122 ]]
                    -- upvalues: v15 (ref), l_LinearVelocity_0 (ref)
                    if v15 == false then
                        v15 = true
                        local l_l_LinearVelocity_0_0 = l_LinearVelocity_0
                        -- [FIX] Mantener Y en 0 durante la desaceleración
                        local currentVel = l_l_LinearVelocity_0_0.VectorVelocity
                        l_l_LinearVelocity_0_0.VectorVelocity = Vector3.new(currentVel.X * 0.85, 0, currentVel.Z * 0.85)
                        task.wait(0.2)
                        v15 = false
                    end
                end)
            end)
            v19 = l_LinearVelocity_0.Destroying:Connect(function() --[[ Line: 142 ]]
                -- upvalues: v6 (ref), v9 (ref), v19 (ref), v16 (ref), v20 (ref), v17 (ref), v18 (ref), v7 (ref), v8 (ref)
                v6:FireServer("cancelRoll")
                v9.disconnectStuff({
                    v19, 
                    v16, 
                    v20, 
                    v17, 
                    v18
                })
                if v7.roll ~= nil and v7.roll[1] ~= nil then
                    v7.roll[1]:SetAttribute("active", false)
                end
                v8.roll:Stop(0.2)
            end)
            task.delay(1, function() --[[ Line: 161 ]]
                -- upvalues: l_AlignOrientation_0 (copy), l_LinearVelocity_0 (copy)
                if l_AlignOrientation_0 then l_AlignOrientation_0:Destroy() end
                if l_LinearVelocity_0 then l_LinearVelocity_0:Destroy() end
            end)
            return
        else
            v0.cancelRoll()
            return
        end
    end
    v0.cancelRoll = function() --[[ Line: 174 ]] --[[ Name: cancelRoll ]]
        -- upvalues: v6 (copy), v2 (copy)
        v6:FireServer("cancelRoll")
        if v2:FindFirstChild("rollBoost") then
            v2.rollBoost:Destroy()
        end
        if v2:FindFirstChild("rollOrientation") then
            v2.rollOrientation:Destroy()
        end
    end
end
return v0