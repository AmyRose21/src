local v0 = {}

-- [CONFIGURACIÓN ROUGE]
local SLIDE_SPEED = 85 -- Velocidad Sónica
local SLIDE_DURATION = 0.8 -- Duración

-- Servicios Globales
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris") -- Usamos el servicio directamente para evitar errores de argumentos

v0.setSlide = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11) 
    -- v1: Humanoid, v2: HRP, v3: Torso, v4: Ignored, v5: Display, v6: Stats, v7: Cooldowns...

    local function checkCanSlide() 
        local canSlide = true
        if v6:GetAttribute("isDowned") == true or v6:GetAttribute("isDead") == true then
            return false
        elseif v9.slide[1]:GetAttribute("enabled") == false then
            return false
        elseif v6:GetAttribute("isStunned") == true then
            return false
        elseif v5:FindFirstChild("grabbed") then
            return false
        else
            if v1.FloorMaterial == Enum.Material.Air then
                canSlide = false
            end
            return canSlide
        end
    end

    v0.slide = function(v14) 
        if v14 == Enum.UserInputState.Begin and v11.checkForCooldowns(v7, "rougeSlideCooldown") == false and v1.FloorMaterial ~= Enum.Material.Air then
            v0.callSlide()
            v11.secureLocalCooldowns(v7, "rougeSlideCooldown")
            v8:FireServer("slide")
        end
    end

    v0.callSlide = function() 
        if v1.FloorMaterial ~= Enum.Material.Air then
            -- 1. Efectos
            v10.slide:Play(0.1)
            v10.sensor:Stop(0.1)
            if v3 and v3:FindFirstChild("slide") then
                 v3.slide:Play()
            end
            v9.slide[1]:SetAttribute("active", true)
            v6:SetAttribute("muteFootstepSounds", true)

            -- 2. I-Frames
            local char = v2.Parent
            if char then
                char:AddTag("invincibility")
                char:AddTag("iframes")
            end

            -- 3. Velocidad Lineal
            local l_LinearVelocity_0 = Instance.new("LinearVelocity")
            l_LinearVelocity_0.Name = "slideBoost"
            l_LinearVelocity_0.Attachment0 = v2:FindFirstChildOfClass("Attachment")
            l_LinearVelocity_0.ForceLimitMode = Enum.ForceLimitMode.PerAxis
            l_LinearVelocity_0.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
            
            -- Impulso inicial frontal
            l_LinearVelocity_0.VectorVelocity = v2.CFrame.LookVector * SLIDE_SPEED
            l_LinearVelocity_0.Parent = v2

            -- 4. Orientación (FIX DIRECCIÓN)
            local l_Attachment_0 = v2:FindFirstChildOfClass("Attachment")
            local l_AlignOrientation_0 = Instance.new("AlignOrientation")
            
            -- [FIX] No invertimos la orientación. Usamos 0,0,0 para control absoluto.
            l_Attachment_0.Orientation = Vector3.new(0,0,0) 
            
            l_AlignOrientation_0.Name = "slideOrientation"
            l_AlignOrientation_0.Mode = Enum.OrientationAlignmentMode.OneAttachment
            l_AlignOrientation_0.Attachment0 = l_Attachment_0
            l_AlignOrientation_0.RigidityEnabled = true
            
            -- Establecer orientación inicial (hacia donde mira el personaje ahora)
            l_AlignOrientation_0.CFrame = v2.CFrame 
            l_AlignOrientation_0.Parent = v2

            local connectionSteering = nil
            local connectionEnabled = nil
            local connectionDestroy = nil
            
            -- [FIX] Loop de Dirección Correcta
            connectionSteering = RunService.RenderStepped:Connect(function()
                if not l_LinearVelocity_0 or not l_LinearVelocity_0.Parent then return end
                
                -- Si hay input de movimiento (WASD/Stick)
                if v1.MoveDirection.Magnitude > 0.1 then
                    -- Actualizar velocidad hacia donde apunta el input
                    l_LinearVelocity_0.VectorVelocity = v1.MoveDirection * SLIDE_SPEED
                    
                    -- Actualizar rotación hacia donde apunta el input
                    -- Usamos CFrame.lookAt para asegurar que la "cara" del personaje mire al destino
                    local targetRotation = CFrame.lookAt(Vector3.zero, v1.MoveDirection)
                    l_AlignOrientation_0.CFrame = targetRotation
                else
                    -- Si no hay input, seguir deslizándose hacia donde mira el modelo actualmente
                    l_LinearVelocity_0.VectorVelocity = v2.CFrame.LookVector * SLIDE_SPEED
                    l_AlignOrientation_0.CFrame = v2.CFrame
                end
            end)

            connectionEnabled = v9.slide[1]:GetAttributeChangedSignal("enabled"):Connect(function() 
                if v9.slide[1]:GetAttribute("enabled") == false then
                    l_LinearVelocity_0:Destroy()
                    l_AlignOrientation_0:Destroy()
                end
            end)

            connectionDestroy = l_LinearVelocity_0.Destroying:Connect(function() 
                if connectionSteering then connectionSteering:Disconnect() connectionSteering = nil end
                v11.disconnectStuff({ connectionEnabled, connectionDestroy })

                if l_AlignOrientation_0 ~= nil then l_AlignOrientation_0:Destroy() end

                v8:FireServer("stopSlideSound")
                if v3 and v3:FindFirstChild("slide") then v3.slide:Stop() end
                v10.slide:Stop(0.1)
                
                if char then
                    if char:HasTag("invincibility") then char:RemoveTag("invincibility") end
                    if char:HasTag("iframes") then char:RemoveTag("iframes") end
                end

                if checkCanSlide() == true then
                    v10.slideUp:Play(0.1)
                    local connTouched, connFloor, connMarker, connStopped = nil, nil, nil, nil

                    connTouched = v10.slideUp:GetMarkerReachedSignal("touchedGround"):Connect(function() 
                        if connTouched then connTouched:Disconnect() end
                        local l_land_0 = v2.land
                        if l_land_0 then
                            local l_Volume_0 = l_land_0.Volume
                            local connEnded
                            connEnded = l_land_0.Ended:Connect(function() 
                                l_land_0.Volume = l_Volume_0
                                if connEnded then connEnded:Disconnect() end
                            end)
                            l_land_0:Play()
                            l_land_0.Volume = l_land_0.Volume * 0.4
                        end
                    end)

                    connFloor = v1:GetPropertyChangedSignal("FloorMaterial"):Connect(function() 
                        if v1.FloorMaterial == Enum.Material.Air then
                            v10.slideUp:Stop(0.1)
                        end
                    end)

                    connMarker = v10.slideUp:GetMarkerReachedSignal("up"):Connect(function() 
                        local l_LinearVelocity_1 = Instance.new("LinearVelocity")
                        l_LinearVelocity_1.Name = "upBoost"
                        l_LinearVelocity_1.Attachment0 = v2:FindFirstChildOfClass("Attachment")
                        l_LinearVelocity_1.ForceLimitMode = Enum.ForceLimitMode.PerAxis
                        l_LinearVelocity_1.MaxAxesForce = Vector3.new(20000, 0, 20000, 0)
                        l_LinearVelocity_1.VectorVelocity = v2.CFrame.LookVector * 25
                        l_LinearVelocity_1.Parent = v2
                        Debris:AddItem(l_LinearVelocity_1, 0.1)
                    end)

                    connStopped = v10.slideUp.Stopped:Connect(function() 
                        v6:SetAttribute("muteFootstepSounds", false)
                        v11.disconnectStuff({ connTouched, connFloor, connMarker, connStopped })
                        v9.slide[1]:SetAttribute("active", false)
                        v8:FireServer("cancelSlide")
                        if v2:FindFirstChild("upBoost") then
                            v2.upBoost:Destroy()
                        end
                    end)
                    return
                else
                    v0.cancelSlide()
                    v9.slide[1]:SetAttribute("active", false)
                    return
                end
            end)
            
            task.delay(SLIDE_DURATION, function() 
                if l_AlignOrientation_0 then l_AlignOrientation_0:Destroy() end
                if l_LinearVelocity_0 then l_LinearVelocity_0:Destroy() end
            end)
            return
        else
            v0.cancelSlide()
            return
        end
    end

    v0.cancelSlide = function() 
        v6:SetAttribute("muteFootstepSounds", false)
        v8:FireServer("cancelSlide")
        
        local char = v2.Parent
        if char then
            if char:HasTag("invincibility") then char:RemoveTag("invincibility") end
            if char:HasTag("iframes") then char:RemoveTag("iframes") end
        end
        
        if v2:FindFirstChild("slideBoost") then
            v2.slideBoost:Destroy()
        end
        if v2:FindFirstChild("slideOrientation") then
            v2.slideOrientation:Destroy()
        end
    end
end

return v0