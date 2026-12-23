-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setIndicatedDetector = function(v0, v1, v2, v3, _) --[[ Line: 3 ]] --[[ Name: setIndicatedDetector ]]
        local v5 = Color3.fromRGB(255, 255, 0)
        local v6 = nil
        local v7 = nil
        local function v11(v8) --[[ Line: 14 ]] --[[ Name: disconnectConnections ]]
            for _, v10 in pairs(v8) do
                if v10 ~= nil then
                    v10:Disconnect()
                    v10 = nil
                end
            end
        end
        local function v29(v12) --[[ Line: 31 ]] --[[ Name: setTarget ]]
            -- upvalues: v3 (copy), v1 (copy), v2 (copy), v0 (copy), v5 (copy), v11 (copy)
			
			--[NUEVA INMUNIDAD - DIVA DOLL ROUGE]
			if v12:GetAttribute("DivaDoll") then return end
			if v12:HasTag("TimeEraseActive") then return end -- [AÑADIDO] Evitar ser indicada por la habilidad global
			
			
            if v3:FindFirstChild(v12.Name) then
                local v13 = v3:WaitForChild(v12.Name)
                local v14 = nil
                local v15 = nil
                local v16 = nil
                local v17 = nil
                local v18 = nil
                if v13:FindFirstChild("hallucinations") == nil and not v1:HasTag(v2, "blinded") then
                    v0.setHighlightColors(v12, v5, true)
                    v0.showHighlight(v12, 0, true)
                    v0.createDirectionalIndicator(v12, v5, nil, true)
                    v0.createArrowTag(v12, v5, true)
                end
                v14 = v1:GetInstanceAddedSignal("blinded"):Connect(function(v19) --[[ Line: 63 ]]
                    -- upvalues: v2 (ref), v0 (ref), v12 (copy), v5 (ref)
                    if v19 == v2 and v0.getHighlightColor(v12) == v5 then
                        v0.hideHighlight(v12)
                        v0.removeSpecificDirectionalIndicator(v12)
                        v0.removeArrowTag(v12)
                    end
                end)
                v15 = v1:GetInstanceRemovedSignal("blinded"):Connect(function(v20) --[[ Line: 84 ]]
                    -- upvalues: v2 (ref), v1 (ref), v12 (copy), v13 (copy), v0 (ref), v5 (ref)
                    if v20 == v2 and v1:HasTag(v12, "alive") and v1:HasTag(v2, "canIndicate") and v13:FindFirstChild("hallucinations") == nil then
                        v0.setHighlightColors(v12, v5, true)
                        v0.showHighlight(v12, 0, true)
                        v0.createDirectionalIndicator(v12, v5, nil, true)
                        v0.createArrowTag(v12, v5, true)
                    end
                end)
                v16 = v13.ChildRemoved:Connect(function(v21) --[[ Line: 108 ]]
                    -- upvalues: v1 (ref), v12 (copy), v2 (ref), v0 (ref), v5 (ref)
                    if v21.Name == "hallucinations" and v1:HasTag(v12, "alive") and v1:HasTag(v2, "canIndicate") and not v1:HasTag(v2, "blinded") then
                        v0.setHighlightColors(v12, v5, true)
                        v0.showHighlight(v12, 0, true)
                        v0.createDirectionalIndicator(v12, v5, nil, true)
                        v0.createArrowTag(v12, v5, true)
                    end
                end)
                do
                    local l_v14_0, l_v15_0, l_v16_0, l_v17_0, l_v18_0 = v14, v15, v16, v17, v18
                    l_v17_0 = v1:GetInstanceRemovedSignal("alive"):Connect(function(v27) --[[ Line: 132 ]]
                        -- upvalues: v12 (copy), v11 (ref), l_v17_0 (ref), l_v14_0 (ref), l_v15_0 (ref), l_v16_0 (ref), l_v18_0 (ref), v0 (ref), v5 (ref)
                        if v27 == v12 then
                            v11({
                                l_v17_0, 
                                l_v14_0, 
                                l_v15_0, 
                                l_v16_0, 
                                l_v18_0
                            })
                            if v0.getHighlightColor(v12) == v5 then
                                v0.hideHighlight(v27)
                                v0.removeSpecificDirectionalIndicator(v27)
                                v0.removeArrowTag(v27)
                            end
                        end
                    end)
                    l_v18_0 = v1:GetInstanceRemovedSignal("canIndicate"):Connect(function(v28) --[[ Line: 155 ]]
                        -- upvalues: v2 (ref), v11 (ref), l_v17_0 (ref), l_v14_0 (ref), l_v15_0 (ref), l_v16_0 (ref), l_v18_0 (ref)
                        if v28 == v2 then
                            v11({
                                l_v17_0, 
                                l_v14_0, 
                                l_v15_0, 
                                l_v16_0, 
                                l_v18_0
                            })
                        end
                    end)
                end
            end
        end
        v6 = v1:GetInstanceAddedSignal("invisible"):Connect(function(v30) --[[ Line: 167 ]]
            -- upvalues: v2 (copy), v1 (copy), v0 (copy), v11 (copy)
            
            -- [FIX] REFRESCAR ESTADO VISUAL
            if v30 ~= v2 then
                -- Caso A: Exe marcado se vuelve INVISIBLE
                if v1:HasTag(v30, "indicated") then
                    task.delay(0.05, function()
                        -- Forzamos actualización: Cuerpo -> 0.999, Sangre -> 1
                        v0.hideTarget(v30, 2, 1) 
                    end)
                end

                -- Caso B: Detectar cuando se vuelve VISIBLE para restaurar la sangre
                local v31 = nil
                v31 = v1:GetInstanceRemovedSignal("invisible"):Connect(function(v33)
                    if v33 == v30 then
                        if v31 then v31:Disconnect() v31 = nil end
                        
                        -- Si sigue marcado al volverse visible, restauramos: Cuerpo -> 0, Sangre -> 0
                        if v1:HasTag(v33, "indicated") then
                             v0.hideTarget(v33, 2, 0)
                        end
                    end
                end)
            end

            -- Lógica Original del Cliente Local (Mantener intacta)
            if v30 == v2 and v1:HasTag(v2, "invisible") then
                v0.showHighlight(v2, 0)
                local v32 = nil -- Renombrado para evitar conflicto con v31 de arriba
                do
                    local l_v32_0 = v32
                    l_v32_0 = v1:GetInstanceRemovedSignal("invisible"):Connect(function(v34) --[[ Line: 181 ]]
                        if v34 == v2 then
                            v0.hideHighlight(v2)
                            v11({
                                l_v32_0
                            })
                        end
                    end)
                end
            end
        end)
        v7 = v1:GetInstanceAddedSignal("canIndicate"):Connect(function(v34) --[[ Line: 197 ]]
            -- upvalues: v2 (copy), v1 (copy), v29 (copy), v5 (copy), v0 (copy), v11 (copy)
			
			--[NUEVO] MENSAJE DE ADVERTENCIA EXCLUSIVO PARA DIVA DOLL
            if v34 ~= v2 and v2:GetAttribute("DivaDoll") then
                local playerGui = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
                local hud = playerGui and playerGui:FindFirstChild("gui") and playerGui.gui:FindFirstChild("hud")
                local msgLabel = hud and hud:FindFirstChild("gamemodeMessage")
                
                if msgLabel then
                    msgLabel.Text = "EL EXE ESTA TRATANDO DE INDICARTE"
                    msgLabel.Visible = true
                    msgLabel.TextTransparency = 0
                    if msgLabel:FindFirstChild("stroke") then
                        msgLabel.stroke.Transparency = 0
                    end
                    
                    local sfx = game.SoundService:FindFirstChild("soundEffects")
                    if sfx and sfx:FindFirstChild("regularSoundEffects") and sfx.regularSoundEffects:FindFirstChild("heartbeat") then
                        sfx.regularSoundEffects.heartbeat:Play()
                    end
                    
                    task.delay(4, function()
                        local ts = game:GetService("TweenService")
                        local ti = TweenInfo.new(0.5)
                        ts:Create(msgLabel, ti, {TextTransparency = 1}):Play()
                        if msgLabel:FindFirstChild("stroke") then
                            ts:Create(msgLabel.stroke, ti, {Transparency = 1}):Play()
                        end
                        task.delay(0.5, function() msgLabel.Visible = false end)
                    end)
                end
            end
			
			
            if v34 == v2 and v1:HasTag(v2, "canIndicate") then
                local v35 = nil
                local v36 = nil
                do
                    local l_v35_0, l_v36_0 = v35, v36
                    task.delay(3, function() --[[ Line: 210 ]]
                        -- upvalues: v1 (ref), v2 (ref), l_v35_0 (ref), v29 (ref)
                        if v1:HasTag(v2, "canIndicate") then
                            l_v35_0 = v1:GetInstanceAddedSignal("alive"):Connect(function(v39) --[[ Line: 216 ]]
                                -- upvalues: v2 (ref), v29 (ref)
                                if v39 ~= v2 then
                                    v29(v39)
                                end
                            end)
                            for _, v41 in pairs(v1:GetTagged("alive")) do
                                if v41 ~= v2 then
                                    v29(v41)
                                end
                            end
                        end
                    end)
                    l_v36_0 = v1:GetInstanceRemovedSignal("canIndicate"):Connect(function(v42) --[[ Line: 236 ]]
                        -- upvalues: v2 (ref), v1 (ref), v5 (ref), v0 (ref), v11 (ref), l_v36_0 (ref), l_v35_0 (ref)
                        if v42 == v2 then
                            for _, v44 in pairs(v1:GetTagged("alive")) do
                                if v44:FindFirstChildOfClass("Highlight") and v44:FindFirstChildOfClass("Highlight").OutlineColor == v5 then
                                    v0.hideHighlight(v44)
                                    v0.removeSpecificDirectionalIndicator(v44)
                                    v0.removeArrowTag(v44)
                                end
                            end
                            v11({
                                l_v36_0, 
                                l_v35_0
                            })
                        end
                    end)
                end
            end
        end)
    end
}