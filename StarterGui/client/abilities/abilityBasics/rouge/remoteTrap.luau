-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setRemoteTrap = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12) --[[ Line: 3 ]] --[[ Name: setRemoteTrap ]]
    -- upvalues: v0 (copy)
    
    -- Limpiamos referencias a botones de detonación antiguos que ya no se usarán
    v10.remoteTrap[1].abilityText.Text = ""

    v0.remoteTrap = function(v18) --[[ Line: 22 ]] --[[ Name: remoteTrap ]]
        -- upvalues: v9 (copy), v0 (ref)
        if v18 == Enum.UserInputState.Begin and not v9.sensor.IsPlaying then
            v0.callRemoteTrap()
        end
    end

    v0.deactivateRemoteTrap = function() 
        -- Función vacía o limpieza simple por compatibilidad
    end

    v0.callRemoteTrap = function() --[[ Line: 68 ]] --[[ Name: callRemoteTrap ]]
        -- upvalues: v8 (copy), v5 (copy), v4 (copy), v12 (copy), v2 (copy), v6 (copy), v9 (copy), v3 (copy), v11 (copy), v10 (copy)
        
        -- Verificar si ya hay trampas activas (máximo 1 o lo que permita el juego, aquí parece ser por tag)
        if #v8:GetTagged(v5.Name .. "'s remote trap") <= 0 and v4.FloorMaterial ~= Enum.Material.Air then
            if v12.checkForCooldowns(v2, "rougeRemoteTrapCooldown") == false then
                
                -- Raycast para colocar en el suelo
                local v21 = RaycastParams.new()
                v21.FilterType = Enum.RaycastFilterType.Exclude
                v21.FilterDescendantsInstances = {
                    v5, 
                    v8:GetTagged("morphed")
                }
                
                local v22 = workspace:Raycast(v6.Position, Vector3.new(0, -5, 0, 0), v21)
                
                if v22 ~= nil then
                    -- Animación de colocar
                    local v23 = nil
                    
                    v23 = v9.sensor.Stopped:Connect(function() 
                        v23:Disconnect()
                        v23 = nil
                        v3:SetAttribute("canMove", true)
                        v3:SetAttribute("canJump", true)
                    end)
                    
                    v3:SetAttribute("canMove", false)
                    v3:SetAttribute("canJump", false)
                    
                    -- Conectar marcador de animación para enviar evento al servidor
                    local v24 = nil
                    v24 = v9.sensor:GetMarkerReachedSignal("placed"):Connect(function() 
                        v24:Disconnect()
                        v24 = nil
                        
                        -- Re-verificar suelo por si se movió
                        v21.FilterDescendantsInstances = {
                            v5, 
                            v8:GetTagged("morphed")
                        }
                        local v25 = workspace:Raycast(v6.Position, Vector3.new(0, -5, 0, 0), v21)
                        
                        if v25 ~= nil then
                            v11:FireServer("remoteTrap", v25.Position)
                        else
                            -- Fallback a posición original
                            v11:FireServer("remoteTrap", v22.Position)
                        end
                        
                        -- Aplicar cooldown local inmediatamente (simulación de éxito)
                        v12.secureLocalCooldowns(v2, "rougeRemoteTrapCooldown")
                    end)
                    
                    v9.sensor:Play(0.2)
                    
                    -- UI Feedback: Mostrar "ACTIVE" brevemente
                    v10.remoteTrap[1]:SetAttribute("active", true)
                    task.delay(1, function()
                         v10.remoteTrap[1]:SetAttribute("active", false)
                    end)
                    
                    return
                end
            else
                return
            end
        else
            -- Si ya hay una trampa, quizás destruir la anterior? 
            -- Por ahora no hacemos nada o podríamos disparar deactivate.
             return
        end
    end

    v0.cancelRemoteTrap = function() --[[ Line: 230 ]] --[[ Name: cancelRemoteTrap ]]
        -- upvalues: v9 (copy), v3 (copy)
        v9.sensor:Stop(0.2)
        v3:SetAttribute("canMove", true)
        v3:SetAttribute("canJump", true)
    end
end
return v0