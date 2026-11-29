-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setCharge = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, _, v16)
    local v17 = false
    local v18 = 30
    local v19 = {}
    local v20 = nil
    
    -- [FIX MÓVIL] Sistema de dirección inteligente (Obtenemos el Humanoide desde v1)
    -- Prioridad 1: Joystick / Teclas de Movimiento (MoveDirection)
    -- Prioridad 2: Dirección de la Cámara
    -- Prioridad 3: Hacia donde mira el personaje
    local function getChargeDirection()
        local humanoid = v1:FindFirstChild("Humanoid")
        if humanoid and humanoid.MoveDirection.Magnitude > 0.1 then
            return humanoid.MoveDirection.Unit
        end
        
        local camera = workspace.CurrentCamera
        if camera then
            local lookVector = camera.CFrame.LookVector
            local flatDir = Vector3.new(lookVector.X, 0, lookVector.Z)
            if flatDir.Magnitude > 0.001 then
                return flatDir.Unit
            end
        end
        
        return v2.CFrame.LookVector
    end
    
    v0.charge = function(v21)
        if v21 == Enum.UserInputState.Begin and v12.checkForCooldowns(v4, "kolossosChargeCooldown") == false and v6.attack[1]:GetAttribute("active") == false and v6.grab[1]:GetAttribute("active") == false and v6.block[1]:GetAttribute("active") == false and v2:FindFirstChild("knockback") == nil then
            v0.callCharge()
            v12.secureLocalCooldowns(v4, "kolossosChargeCooldown")
            v5:FireServer("charge")
        end
    end
    
    v0.callCharge = function()
        for _, v23 in pairs(v2:GetChildren()) do
            if v23.ClassName == "LinearVelocity" then
                v23:Destroy()
            end
        end
        
        local l_LinearVelocity_0 = Instance.new("LinearVelocity")
        local l_Attachment_0 = v2:FindFirstChildOfClass("Attachment")
        local l_AlignOrientation_0 = Instance.new("AlignOrientation")
        local v27 = nil
        local v28 = nil
        local v29 = nil
        
        v3:SetAttribute("canJump", true)
        v3:SetAttribute("canMove", false)
        
        local humanoid = v1:FindFirstChild("Humanoid")
        local originalAutoRotate = humanoid and humanoid.AutoRotate or true
        if humanoid then
            humanoid.AutoRotate = false
        end
        
        v6.charge[1]:SetAttribute("active", true)
        l_AlignOrientation_0.Name = "chargeOrientation"
        l_AlignOrientation_0.Mode = Enum.OrientationAlignmentMode.OneAttachment
        l_AlignOrientation_0.RigidityEnabled = true
        
        -- [FIX FÍSICAS MÓVIL] Fuerza extrema para asegurar que venza cualquier fricción
        l_LinearVelocity_0.Name = "chargeBoost"
        l_LinearVelocity_0.Attachment0 = v2:FindFirstChildOfClass("Attachment")
        l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
        l_LinearVelocity_0.MaxAxesForce = Vector3.new(100000, 0, 100000) 
        l_LinearVelocity_0.RelativeTo = Enum.ActuatorRelativeTo.World 
        l_LinearVelocity_0.Parent = v2
        
        local chargeDirection = getChargeDirection()
        l_LinearVelocity_0.VectorVelocity = chargeDirection * 100
        
        l_Attachment_0.Orientation = Vector3.new(0, 0, 0)
        l_AlignOrientation_0.Attachment0 = l_Attachment_0
        l_AlignOrientation_0.Parent = v2
        
        local v30 = RaycastParams.new()
        v30.FilterType = Enum.RaycastFilterType.Exclude
        v30.FilterDescendantsInstances = {
            v1, 
            v10:GetTagged("morphed"), 
            v10:GetTagged("turret")
        }
        
        v29 = v9.RenderStepped:Connect(function()
            local l_workspace_PartsInPart_0 = workspace:GetPartsInPart(v13.torso.chargeHitbox)
            for _, v33 in pairs(l_workspace_PartsInPart_0) do
                if v1:IsAncestorOf(v33) == false and v33.Parent.Parent then
                    local l_Parent_0 = v33.Parent.Parent
                    if (v33.Name == "collision" or v33.Name == "blockHitbox" and v10:HasTag(l_Parent_0, "blocking")) and (v10:HasTag(l_Parent_0, "alive") and not v10:HasTag(l_Parent_0, "iframes") or v10:HasTag(l_Parent_0, "turret")) and table.find(v19, l_Parent_0) == nil then
                        table.insert(v19, l_Parent_0)
                        v11.shakeScreen(6, 5, 15)
                        
                        if v10:HasTag(l_Parent_0, "alive") then
                            local hitPlayer = v10:GetPlayerFromCharacter(l_Parent_0)
                            if hitPlayer and hitPlayer.Character then
                                hitPlayer.Character:AddTag("iframes")
                                hitPlayer.Character:AddTag("invincibility")
                                
                                local hum = hitPlayer.Character:FindFirstChildOfClass("Humanoid")
                                if hum then
                                    hum.WalkSpeed = 45
                                end
                                
                                task.delay(3, function()
                                    if hitPlayer.Character and hitPlayer.Character.Parent then
                                        hitPlayer.Character:RemoveTag("iframes")
                                        hitPlayer.Character:RemoveTag("invincibility")
                                        local human = hitPlayer.Character:FindFirstChildOfClass("Humanoid")
                                        if human then
                                            human.WalkSpeed = 30
                                        end
                                    end
                                end)
                            end
                        end
                        
                        v14:FireServer(l_Parent_0)
                    end
                end
            end
        end)
        
        v27 = v9.RenderStepped:Connect(function()
            if v17 == false then
                v17 = true
                
                -- Actualizar dirección dinámicamente (Permite girar con Joystick en celular)
                local currentChargeDir = getChargeDirection()
                
                if l_LinearVelocity_0 and l_LinearVelocity_0.Parent then
                    l_LinearVelocity_0.VectorVelocity = currentChargeDir * 100
                end
                
                if l_AlignOrientation_0 and l_AlignOrientation_0.Parent then
                    local targetCFrame = CFrame.lookAt(v2.Position, v2.Position + currentChargeDir)
                    l_AlignOrientation_0.CFrame = targetCFrame
                end
                
                local v35 = workspace:Raycast(v2.Position, currentChargeDir * 2, v30)
                local v36 = workspace:Raycast(v2.Position, currentChargeDir * 12, v30)
                
                if v35 ~= nil or v36 ~= nil then
                    if v36 ~= nil and v36.Instance.Transparency == 1 then
                        v7.stop:Play(0.2, nil, 1.5)
                        v5:FireServer("chargeImpact", v36.Position, v36.Instance, false)
                        
                        local l_LinearVelocity_1 = Instance.new("LinearVelocity")
                        local l_LookVector_0 = currentChargeDir
                        local v39 = nil
                        do
                            local l_v39_0 = v39
                            l_v39_0 = l_LinearVelocity_1.Destroying:Connect(function()
                                l_v39_0:Disconnect()
                                l_v39_0 = nil
                                v7.stop:Stop(0.2)
                                v3:SetAttribute("canJump", true)
                                v3:SetAttribute("canMove", true)
                            end)
                            l_LinearVelocity_1.Name = "chargeKnockback"
                            l_LinearVelocity_1.Attachment0 = v2:FindFirstChildOfClass("Attachment")
                            l_LinearVelocity_1.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                            l_LinearVelocity_1.MaxAxesForce = Vector3.new(100000, 0, 100000)
                            l_LinearVelocity_1.RelativeTo = Enum.ActuatorRelativeTo.World
                            l_LinearVelocity_1.Parent = v2
                            l_LinearVelocity_1.VectorVelocity = l_LookVector_0 * 5
                            
                            require(v16.shortcuts).setSmokeCharge(v1)
                            l_LinearVelocity_0:Destroy()
                            v8:AddItem(l_LinearVelocity_1, 0.7)
                        end
                    elseif v35 ~= nil and v35.Instance.Transparency ~= 1 then
                        v7.chargeHit:Play(0.2, nil, 1)
                        v11.shakeScreen(6, 10, 20)
                        
                        if v35 ~= nil then
                            require(v16.shortcuts).setChargeEffect(v1, { v35.Position, v35.Instance })
                            v5:FireServer("chargeImpact", v35.Position, v35.Instance, true)
                        else
                            require(v16.shortcuts).setChargeEffect(v1, { v36.Position, v36.Instance })
                            v5:FireServer("chargeImpact", v36.Position, v36.Instance, true)
                        end
                        
                        local l_LookVector_1 = currentChargeDir
                        local l_LinearVelocity_2 = Instance.new("LinearVelocity")
                        local v43 = nil
                        local v44 = nil
                        local v45 = false
                        
                        l_LinearVelocity_2.Name = "knockback"
                        l_LinearVelocity_2.Attachment0 = v2:FindFirstChildOfClass("Attachment")
                        l_LinearVelocity_2.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                        l_LinearVelocity_2.MaxAxesForce = Vector3.new(100000, 0, 100000)
                        l_LinearVelocity_2.RelativeTo = Enum.ActuatorRelativeTo.World
                        l_LinearVelocity_2.Parent = v2
                        
                        do
                            local l_v43_0, l_v44_0, l_v45_0 = v43, v44, v45
                            l_v43_0 = l_LinearVelocity_2.Destroying:Connect(function()
                                v0.cancelCharge()
                                v18 = 30
                                l_v43_0:Disconnect()
                                l_v43_0 = nil
                                l_v44_0:Disconnect()
                                l_v44_0 = nil
                            end)
                            l_v44_0 = v9.RenderStepped:Connect(function()
                                if l_v45_0 == false then
                                    l_v45_0 = true
                                    if v18 > 0 then
                                        v18 = v18 - 1
                                    end
                                    l_LinearVelocity_2.VectorVelocity = -l_LookVector_1 * v18
                                    task.wait(0.03)
                                    l_v45_0 = false
                                end
                            end)
                            l_LinearVelocity_0:Destroy()
                            v8:AddItem(l_LinearVelocity_2, 1.5)
                        end
                    end
                end
                task.wait(0.05)
                v17 = false
            end
        end)
        
        v28 = l_LinearVelocity_0.Destroying:Connect(function()
            if l_AlignOrientation_0 then l_AlignOrientation_0:Destroy() end
            
            local hum = v1:FindFirstChildOfClass("Humanoid")
            if hum and originalAutoRotate ~= nil then
                hum.AutoRotate = originalAutoRotate
            end
            
            if v2:FindFirstChild("knockback") then
                task.delay(1.5, function()
                    if v2:FindFirstChild("knockback") then
                        v3:SetAttribute("canJump", true)
                        v3:SetAttribute("canMove", true)
                    end
                end)
            else
                v3:SetAttribute("canJump", true)
                v3:SetAttribute("canMove", true)
            end
            
            v6.charge[1]:SetAttribute("active", false)
            -- [FIX SONIDO ALTERNO] Apagar cualquier sonido de embestida que esté sonando localmente
            if v1.torso and v1.torso:FindFirstChild("torso") then
                local actualTorso = v1.torso.torso
                if actualTorso:FindFirstChild("charging") then actualTorso.charging:Stop() end
                if actualTorso:FindFirstChild("chargingalt") then actualTorso.chargingalt:Stop() end
            end
            v7.charge:Stop(0.2)
            
            if v28 then v28:Disconnect() v28 = nil end
            if v29 then v29:Disconnect() v29 = nil end
            if v27 then v27:Disconnect() v27 = nil end
            
            table.clear(v19)
        end)
        
        v7.charge:Play(0.1, nil, 5.5)
        v8:AddItem(l_LinearVelocity_0, 5.5)
    end
    
    v0.cancelCharge = function(wasKnocked)
        v7.charge:Stop(0.2)
        if v2:FindFirstChild("chargeBoost") then
            v2.chargeBoost:Destroy()
        end
        if v2:FindFirstChild("chargeOrientation") then
            v2.chargeOrientation:Destroy()
        end
        
        local hum = v1:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.AutoRotate = true
        end
        
        v3:SetAttribute("canJump", true)
        v3:SetAttribute("canMove", true)
        if not wasKnocked then
            v5:FireServer("cancelCharge")
        end
    end
    
    v20 = v2.ChildAdded:Connect(function(v49)
        if v49.Name == "knockback" then
            v0.cancelCharge(true)
        end
    end)
end

return v0