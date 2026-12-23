-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setRunningBobble = function(_, v1, _, v3, v4, v5, v6, v7, v8) --[[ Line: 4 ]]
        -- Función desactivada para dar prioridad al motor de cámara OM
        if true then return end -- Cambio realizado aquí para evitar el error de sintaxis
        
        local v14 = nil
        local v15 = nil
        local function _(v16) --[[ Line: 45 ]] --[[ Name: checkRunningAnimation ]]
            -- upvalues: v4 (copy), v15 (ref), v8 (copy), v14 (ref), v5 (copy), v13 (copy), v1 (copy), v3 (copy)
            local l_runningBobble_0 = v4:WaitForChild("runningBobble")
            v15 = v16.Changed:Connect(function() --[[ Line: 51 ]]
                -- upvalues: v16 (copy), v8 (ref), v14 (ref), l_runningBobble_0 (copy), v5 (ref), v13 (ref), v1 (ref), v3 (ref)
                if v16.IsPlaying and v8.Value == false then
                    if v14 ~= nil then
                        v14:Disconnect()
                        v14 = nil
                    end
                    if l_runningBobble_0.Value == true then
                        v14 = v5.RenderStepped:Connect(v13)
                        return
                    end
                elseif not v16.IsPlaying or v8.Value == false then
                    if v14 ~= nil then
                        v14:Disconnect()
                        v14 = nil
                    end
                    v1.CameraOffset = Vector3.new(0, v3:GetAttribute("playerOffset"), 0)
                end
            end)
        end
        for _, v20 in pairs(v6) do
            local l_runningBobble_1 = v4:WaitForChild("runningBobble")
            v15 = v20.Changed:Connect(function() --[[ Line: 51 ]]
                -- upvalues: v20 (copy), v8 (copy), v14 (ref), l_runningBobble_1 (copy), v5 (copy), v13 (copy), v1 (copy), v3 (copy)
                if v20.IsPlaying and v8.Value == false then
                    if v14 ~= nil then
                        v14:Disconnect()
                        v14 = nil
                    end
                    if l_runningBobble_1.Value == true then
                        v14 = v5.RenderStepped:Connect(v13)
                        return
                    end
                elseif not v20.IsPlaying or v8.Value == false then
                    if v14 ~= nil then
                        v14:Disconnect()
                        v14 = nil
                    end
                    v1.CameraOffset = Vector3.new(0, v3:GetAttribute("playerOffset"), 0)
                end
            end)
        end
    end, -- Cierre correcto de la función 
    setRunningFov = function(v22, v23, v24, v25, v26, v27) --[[ Line: 97 ]] --[[ Name: setRunningFov ]]
        local v28 = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
        local v29 = nil
        local function v39(v30) --[[ Line: 110 ]] --[[ Name: setRunningAnimation ]]
            -- upvalues: v26 (copy), v29 (ref), v25 (copy), v23 (copy), v28 (copy), v27 (copy), v22 (copy), v24 (copy)
            local v31 = nil
            local v32 = nil
            local v33 = nil
            local v34 = false
            v31 = v26:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 123 ]]
                -- upvalues: v26 (ref), v29 (ref), v25 (ref), v23 (ref), v28 (ref)
                if v26.Value == true then
                    v29 = v25:Create(v23, v28, {
                        FieldOfView = 70
                    })
                    v29:Play()
                end
            end)
            v32 = v30.Changed:Connect(function() --[[ Line: 136 ]]
                -- upvalues: v30 (copy), v26 (ref), v27 (ref), v29 (ref), v25 (ref), v23 (ref), v28 (ref), v22 (ref), v34 (ref), v24 (ref)
                if v30.IsPlaying and v26.Value == false and v27.Visible == false then
                    v29 = v25:Create(v23, v28, {
                        FieldOfView = 85
                    })
                    v29:Play()
                    return
                else
                    if not v30.IsPlaying and v22.FloorMaterial ~= Enum.Material.Air or v26.Value == true or v27.Visible == true then
                        v34 = false
                        for _, v36 in pairs(v24) do
                            if v34 == false and v36.IsPlaying then
                                v34 = true
                            end
                        end
                        if v34 == false then
                            v29 = v25:Create(v23, v28, {
                                FieldOfView = 70
                            })
                            v29:Play()
                        end
                    end
                    return
                end
            end)
            v33 = v22:GetPropertyChangedSignal("FloorMaterial"):Connect(function() --[[ Line: 172 ]]
                -- upvalues: v22 (ref), v34 (ref), v24 (ref), v29 (ref), v25 (ref), v23 (ref), v28 (ref)
                if v22.FloorMaterial ~= Enum.Material.Air then
                    v34 = false
                    for _, v38 in pairs(v24) do
                        if v34 == false and v38.IsPlaying then
                            v34 = true
                        end
                    end
                    if v34 == false then
                        v29 = v25:Create(v23, v28, {
                            FieldOfView = 70
                        })
                        v29:Play()
                    end
                end
            end)
        end
        for _, v41 in pairs(v24) do
            v39(v41)
        end
    end
}