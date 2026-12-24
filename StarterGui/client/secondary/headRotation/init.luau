-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setHeadRotation = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10) --[[ Line: 4 ]] --[[ Name: setHeadRotation ]]
    -- upvalues: v0 (copy)
    local v11 = nil
    local v12 = false
    local v13 = false
    local v14 = false
    local v15 = nil
    local v16 = nil
    local v17 = nil
    local v18 = nil
    local v19 = nil
    local v20 = nil
    local v21 = nil
    local v22 = require(script.shortcuts)
    v22.setShortcuts()
    local v23 = {
        yMultiplier = 0.3, 
        runningRotationPenalty = 0.6, 
        sprintRotationPenalty = 0.9, 
        downedRotationPenalty = 0.7, 
        lookingUp = 0.4, 
        lookingDown = -0.4, 
        lookingRight = 0.4, 
        lookingLeft = -0.4, 
        rotationCooldown = 0.15
    }
    local v24 = {
        playLookUp = v10.createAnimation(97635494953252, v1), 
        playLookDown = v10.createAnimation(133942113675965, v1), 
        playLookRight = v10.createAnimation(84025931354221, v1), 
        playLookLeft = v10.createAnimation(74191668981239, v1)
    }
    v0.updateAnimations = function(v25, v26) --[[ Line: 75 ]] --[[ Name: updateAnimations ]]
        -- upvalues: v15 (ref), v16 (ref)
        v15 = v25
        v16 = v26
    end
    v0.stopLooking = function() --[[ Line: 83 ]] --[[ Name: stopLooking ]]
        -- upvalues: v11 (ref)
        v11 = nil
    end
    v0.lookHere = function(v27) --[[ Line: 89 ]] --[[ Name: lookHere ]]
        -- upvalues: v11 (ref)
        if v11 == nil then
            v11 = v27
        end
    end
    v0.checkAnimations = function(v28) --[[ Line: 98 ]] --[[ Name: checkAnimations ]]
        local v29 = false
        for _, v31 in pairs(v28) do
            if v29 == false and v31.IsPlaying then
                v29 = true
            end
        end
        return v29
    end
    v17 = v7:GetInstanceAddedSignal("morphed"):Connect(function(v32) --[[ Line: 117 ]]
        -- upvalues: v3 (copy), v17 (ref), v0 (ref), v18 (ref), v6 (copy), v12 (ref), v11 (ref), v5 (copy), v4 (copy), v23 (copy), v22 (copy), v24 (copy), v20 (ref), v13 (ref), v15 (ref), v16 (ref), v2 (copy), v19 (ref), v9 (copy), v21 (ref), v14 (ref), v8 (copy)
        if v32 == v3 then
            v17:Disconnect()
            v17 = nil
            -- [SESION 17 — PURSUITCORE] Guard: rigs PursuitCore (Dante, R15)
            -- no tienen las carpetas R6 "torso"/"head" del TD. Antes los dos
            -- WaitForChild sin timeout colgaban este callback para siempre.
            -- Con FindFirstChild: si no hay estructura R6, se salta la
            -- rotacion de cabeza TD (Dante la trae del juego de origen) y el
            -- resto del cableado del cliente sigue.
            local l_torso_0 = v3:FindFirstChild("torso")
            local l_head_0 = v3:FindFirstChild("head")
            if not (l_torso_0 and l_head_0) then
                return
            end
                        local l_head_2 = l_torso_0:FindFirstChild("main") and l_torso_0.main:FindFirstChild("head")

                        if not l_head_2 then
                                -- Plan B: Buscar en la nueva jerarquía (torso > neck > head)
                                local neckPart = l_torso_0:FindFirstChild("neck")
                                if neckPart then
                                        l_head_2 = neckPart:FindFirstChild("head")
                                end
                        end

                        if not l_head_2 then
                                -- Plan C: Buscar de forma recursiva cualquier Motor6D llamado "head"
                                l_head_2 = l_torso_0:FindFirstChild("head", true) or v3:FindFirstChild("head", true)
                        end

                        if not l_head_2 then
                                -- Fallback con timeout para evitar congelar el script si el personaje no tiene cabeza
                                l_head_2 = l_torso_0:WaitForChild("main", 5) and l_torso_0.main:WaitForChild("head", 5)
                        end

                        if not l_head_2 then
                                -- [SESION 17 — PURSUITCORE] Sin Motor6D de cabeza
                                -- (rig R15 como Dante): saltar la rotacion de
                                -- cabeza del TD sin romper el resto del callback.
                                return
                        end
            local v37 = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
            local l_C0_0 = l_head_2.C0
            local l_Y_0 = l_C0_0.Y
            local l_new_0 = CFrame.new
            local l_Angles_0 = CFrame.Angles
            local l_asin_0 = math.asin
            v0.requestDefaultC0 = function() --[[ Line: 148 ]] --[[ Name: requestDefaultC0 ]]
                -- upvalues: l_C0_0 (copy)
                return l_C0_0
            end
            v18 = v6.Stepped:Connect(function() --[[ Line: 154 ]]
                -- upvalues: v12 (ref), v11 (ref), v5 (ref), v4 (ref), l_head_0 (copy), v23 (ref), v22 (ref), v24 (ref)
                if v12 == false then
                    v12 = true
                    local v43 = nil
                    if v11 == nil then
                        v43 = v5.CFrame:ToObjectSpace(v4.CFrame).LookVector
                    else
                        local v44 = CFrame.lookAt(l_head_0.head.Position, v11.Position)
                        v43 = v5.CFrame:ToObjectSpace(v44).LookVector
                    end
                    if v43.X >= v23.lookingRight then
                        v22.playLookAnimation(v24.playLookRight, {
                            v24.playLookLeft
                        })
                    elseif v43.X <= v23.lookingLeft then
                        v22.playLookAnimation(v24.playLookLeft, {
                            v24.playLookRight
                        })
                    elseif v43.X > v23.lookingLeft and v43.X < v23.lookingRight then
                        v22.playLookAnimation(nil, {
                            v24.playLookRight, 
                            v24.playLookLeft
                        })
                    end
                    -- [AMY LEGACY TD 1.0] Las animaciones de look up/down son de
                    -- los rigs modernos; sobre el rig legacy inclinarian la cabeza
                    -- al reves (mismo problema de pitch invertido). Para legacy no
                    -- se reproducen (la cabeza sigue a la camara igualmente via el
                    -- sistema C0 de abajo, ya corregido). Look left/right se dejan:
                    -- el eje horizontal funciona bien en legacy.
                    local l_isLegacyLook_0 = v3.Name == "amylegacy" or v3:HasTag("amylegacy") or string.find(string.lower(v3.Name), "legacy") ~= nil
                    if l_isLegacyLook_0 then
                        v22.playLookAnimation(nil, {
                            v24.playLookUp, 
                            v24.playLookDown
                        })
                    elseif v43.Y >= v23.lookingUp then
                        v22.playLookAnimation(v24.playLookUp, {
                            v24.playLookDown
                        })
                    elseif v43.Y <= v23.lookingDown then
                        v22.playLookAnimation(v24.playLookDown, {
                            v24.playLookUp
                        })
                    elseif v43.Y < v23.lookingUp and v43.Y > v23.lookingDown then
                        v22.playLookAnimation(nil, {
                            v24.playLookUp, 
                            v24.playLookDown
                        })
                    end
                    task.wait(0.2)
                    v12 = false
                end
            end)
            v20 = v6.Stepped:Connect(function() --[[ Line: 216 ]]
                -- upvalues: v13 (ref), v15 (ref), v16 (ref), l_head_2 (copy), v2 (ref), v0 (ref), v11 (ref), v5 (ref), v4 (ref), v23 (ref), l_new_0 (copy), l_Y_0 (copy), l_Angles_0 (copy), l_asin_0 (copy), l_C0_0 (copy), v19 (ref), v9 (ref), v37 (copy)
                if v13 == false and v15 ~= nil and v16 ~= nil then
                    v13 = true
                    local l_C0_1 = l_head_2.C0
                    -- [AMY LEGACY TD 1.0] El rig legacy tiene el joint de la cabeza
                    -- orientado al reves que los rigs modernos (su Motor6D "head" en
                    -- torso/main/head tiene C0/C1 sin rotacion): el mismo pitch que a
                    -- los modernos les sube la cabeza, a Legacy se la bajaba (camara
                    -- arriba -> cabeza abajo y viceversa). Invertimos SOLO el pitch
                    -- (eje Y del LookVector); el giro izquierda/derecha (eje X) usa
                    -- el eje Y del rig, que NO esta invertido, y se deja igual.
                    local l_isLegacyHead_0 = v3.Name == "amylegacy" or v3:HasTag("amylegacy") or string.find(string.lower(v3.Name), "legacy") ~= nil
                    local l_pitchSign_0 = -1
                    if l_isLegacyHead_0 then
                        l_pitchSign_0 = 1
                    end
                    if l_head_2 ~= nil and v2:GetAttribute("isDead") == false and v0.checkAnimations({
                        v15.jump, 
                        v15.fall, 
                        v16.downedMove
                    }) == false then
                        local l_l_C0_1_0 = l_C0_1
                        if v11 == nil and v2:GetAttribute("enableHeadRotation") == true then
                            local l_LookVector_0 = v5.CFrame:ToObjectSpace(v4.CFrame).LookVector
                            if v15.run.IsPlaying or v15.injuredRun.IsPlaying or v15.exeRun.IsPlaying then
                                l_LookVector_0 = l_LookVector_0 * v23.runningRotationPenalty
                            elseif v2:GetAttribute("isDowned") == true then
                                l_LookVector_0 = l_LookVector_0 * v23.downedRotationPenalty
                            elseif v15.sprint.IsPlaying then
                                l_LookVector_0 = l_LookVector_0 * v23.sprintRotationPenalty
                            end
                            l_l_C0_1_0 = l_new_0(0, l_Y_0, 0) * l_Angles_0(0, -l_asin_0(l_LookVector_0.X), 0) * l_Angles_0(l_asin_0(l_pitchSign_0 * l_LookVector_0.Y * v23.yMultiplier), 0, 0)
                        elseif v11 ~= nil and v2:GetAttribute("enableHeadRotation") == true then
                            local v48 = CFrame.lookAt(v5.Position, v11.Position)
                            local l_LookVector_1 = v5.CFrame:ToObjectSpace(v48).LookVector
                            local v50 = l_new_0(0, l_Y_0, 0) * l_Angles_0(0, -l_asin_0(l_LookVector_1.X), 0) * l_Angles_0(l_asin_0(l_pitchSign_0 * l_LookVector_1.Y * 0.3), 0, 0)
                            l_Angles_0(0, 0, 0)
                            l_l_C0_1_0 = v50
                        elseif v2:GetAttribute("enableHeadRotation") == false then
                            l_l_C0_1_0 = l_C0_0
                        end
                        if v19 ~= nil then
                            v19:Cancel()
                        end
                        v19 = v9:Create(l_head_2, v37, {
                            C0 = l_l_C0_1_0
                        })
                        v19:Play()
                    else
                        v19 = v9:Create(l_head_2, v37, {
                            C0 = l_C0_0
                        })
                        v19:Play()
                    end
                    task.wait(0.1)
                    v13 = false
                end
            end)
            v21 = v6.Stepped:Connect(function() --[[ Line: 298 ]]
                -- upvalues: v14 (ref), v8 (ref), l_head_2 (copy), v23 (ref)
                if v14 == false then
                    v14 = true
                    v8:FireServer(l_head_2.C0)
                    task.wait(v23.rotationCooldown)
                    v14 = false
                end
            end)
        end
    end)
end
v0.replicateOtherHeadRotations = function(v51, v52, v53) --[[ Line: 319 ]] --[[ Name: replicateOtherHeadRotations ]]
    local v54 = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v55 = nil
    v55 = v51.OnClientEvent:Connect(function(v56, v57) --[[ Line: 327 ]]
        -- upvalues: v52 (copy), v53 (copy), v54 (copy)
        if v56 ~= nil and v56 ~= v52 and v56:FindFirstChild("torso") and v56.torso:FindFirstChild("main") and v56.torso.main:FindFirstChild("head") then
            local l_head_3 = v56.torso.main.head
            v53:Create(l_head_3, v54, {
                C0 = v57
            }):Play()
        end
    end)
end
return v0