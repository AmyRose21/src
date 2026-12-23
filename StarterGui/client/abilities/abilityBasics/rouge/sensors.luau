-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setSensors = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10) --[[ Line: 3 ]] --[[ Name: setSensors ]]
    -- upvalues: v0 (copy)
    local v11 = RaycastParams.new()
    v11.FilterType = Enum.RaycastFilterType.Exclude
    v11.FilterDescendantsInstances = {
        v1
    }
    local v12 = 10 - #v4:GetTagged(v1.Name .. "'s sensor")
    v0.sensors = function(v13) --[[ Line: 18 ]] --[[ Name: sensors ]]
        -- upvalues: v10 (copy), v6 (copy), v0 (ref)
        if v13 == Enum.UserInputState.Begin and v10.checkForCooldowns(v6, "rougeSensorCooldown") == false then
            v0.callSensors()
        end
    end
    v0.callSensors = function() --[[ Line: 28 ]] --[[ Name: callSensors ]]
        -- upvalues: v3 (copy), v9 (copy), v4 (copy), v1 (copy), v2 (copy), v11 (copy), v10 (copy), v6 (copy), v7 (copy), v8 (copy), v5 (copy)
        if v3.FloorMaterial ~= Enum.Material.Air and not v9.sensor.IsPlaying then
            if #v4:GetTagged(v1.Name .. "'s sensor") < 10 then
                local v14 = workspace:Raycast(v2.Position, v2.CFrame.LookVector * 4 + Vector3.new(0, -8, 0, 0), v11)
                if v14 ~= nil then
                    if v9.slide.IsPlaying then
                        v10.secureLocalCooldowns(v6, "rougeSensorCooldown")
                        v7:FireServer("sensors", v14.Position)
                        return
                    else
                        -- [FIX] Aplicar cooldown INMEDIATAMENTE antes de animar/validar
                        -- Esto evita que se congele si la animación falla o el evento no dispara
                        v10.secureLocalCooldowns(v6, "rougeSensorCooldown")

                        v8.sensors[1]:SetAttribute("active", true)
                        v5:SetAttribute("canMove", false)
                        v9.sensor:Play(0.1, nil, 2)
                        
                        local v15 = nil
                        local v16 = nil
                        local v17 = nil
                        v16 = v9.sensor:GetMarkerReachedSignal("placed"):Connect(function() --[[ Line: 69 ]]
                            -- upvalues: v10 (ref), v16 (ref), v2 (ref), v6 (ref), v7 (ref)
                            v10.disconnectStuff({
                                v16
                            })
                            local v18 = workspace:Raycast(v2.CFrame.Position, v2.CFrame.LookVector * 4 + Vector3.new(0, -8, 0, 0))
                            if v18 ~= nil then
                                -- [FIX] Eliminamos secureLocalCooldowns de aquí porque ya lo llamamos arriba
                                v7:FireServer("sensors", v18.Position)
                            end
                        end)
                        v15 = v9.sensor.Stopped:Connect(function() --[[ Line: 88 ]]
                            -- upvalues: v8 (ref), v10 (ref), v15 (ref), v16 (ref), v17 (ref), v5 (ref)
                            v8.sensors[1]:SetAttribute("active", false)
                            v10.disconnectStuff({
                                v15, 
                                v16, 
                                v17
                            })
                            v5:SetAttribute("canMove", true)
                        end)
                        v17 = v3:GetPropertyChangedSignal("FloorMaterial"):Connect(function() --[[ Line: 101 ]]
                            -- upvalues: v3 (ref), v10 (ref), v17 (ref), v9 (ref)
                            if v3.FloorMaterial == Enum.Material.Air then
                                v10.disconnectStuff({
                                    v17
                                })
                                v9.sensor:Stop(0.1)
                            end
                        end)
                        return
                    end
                end
            end
        end
    end
    local v19 = nil
    local v20 = nil
    v19 = v4:GetInstanceAddedSignal(v1.Name .. "'s sensor"):Connect(function() --[[ Line: 126 ]]
        -- upvalues: v12 (ref), v4 (copy), v1 (copy), v8 (copy)
        v12 = 10 - #v4:GetTagged(v1.Name .. "'s sensor")
        v8.sensors[1].abilityText.Text = v12
    end)
    v20 = v4:GetInstanceRemovedSignal(v1.Name .. "'s sensor"):Connect(function() --[[ Line: 135 ]]
        -- upvalues: v12 (ref), v4 (copy), v1 (copy), v8 (copy)
        v12 = 10 - #v4:GetTagged(v1.Name .. "'s sensor")
        v8.sensors[1].abilityText.Text = v12
    end)
    v8.sensors[1].abilityText.Text = v12
    v0.cancelSensors = function() --[[ Line: 147 ]] --[[ Name: cancelSensors ]]
        -- upvalues: v9 (copy)
        v9.sensor:Stop(0.1)
    end
end
return v0