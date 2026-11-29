-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setTexts = function(v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11) --[[ Line: 3 ]] --[[ Name: setTexts ]]
        local l_message_0 = v9:WaitForChild("message")
        local l_ingameTimer_0 = v9:WaitForChild("ingameTimer")
        local _ = v8.background
        local l_icon_0 = v8.icon
        local l_tick_0 = l_icon_0.tick
        local l_objective_0 = v8.objective
        local l_secondary_0 = l_objective_0.secondary
        local l_counter_0 = v8.counter
        local l_shadow_0 = l_counter_0.shadow
        local v21 = require(script.shortcuts)
        local v22 = require(script.objectives)
        local v23 = nil
        local v24 = nil
        local v25 = nil
        local v26 = nil
        local v27 = nil
        local v28 = nil
        local v29 = nil
        local v30 = nil
        local v31 = nil
        local v32 = TweenInfo.new(0.3, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out, 0, false, 0)
        local v33 = TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
        local v34 = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, math.huge, true, 0)
        local _ = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
        local v36 = TweenInfo.new(0.03, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
        
        local v37 = false
        local l_Value_0 = l_ingameTimer_0.Value
        local v39 = false
        local v40 = 1
        local v41 = nil
        local l_Position_0 = l_counter_0.Position

		--[INYECCIÓN HORROR TEXT GLITCH]
        local isFearObjectiveActive = false
		game:GetService("RunService").RenderStepped:Connect(function()
            -- [SPECTATOR FIX] Detectamos si especta o juega
            local cam = workspace.CurrentCamera
            local viewChar = cam and cam.CameraSubject and cam.CameraSubject:IsA("Humanoid") and cam.CameraSubject.Parent or game.Players.LocalPlayer.Character

            -- LÓGICA GLITCH TEXT (La lógica de FearHUD fue movida a AmyPrimeVisuals para evitar conflictos)
            if viewChar and v5:HasTag(viewChar, "HorrorLMS") then
                isFearObjectiveActive = true
                local glyphs = "∆∇ΩΨ¥$£%*+!?☠☠Ẋ̵̧X̶̼̑@̶̹̊"
                local randomGltich1 = glyphs:sub(math.random(1,#glyphs), math.random(1,#glyphs))
                local randomGltich2 = glyphs:sub(math.random(1,#glyphs), math.random(1,#glyphs))

                if math.random() > 0.65 then
					local curseWords = { "RENDICIÓN", "TODOS MURIERON", "CÚLPO A AMY", "ERROR CATASTRÓFICO", "SUICÍDIO APROX", "CORRE CORRE" }
                    l_objective_0.Text = " " .. randomGltich1 .. " " .. curseWords[math.random(1, #curseWords)] .. " " .. randomGltich2
                else
					l_objective_0.Text = "SURV" .. randomGltich1 .. " VE UNT" .. randomGltich2 .. " THE TRAP CLO S" .. randomGltich1 .. " S!"
                end
                
                l_objective_0.TextColor3 = Color3.fromRGB(math.random(150, 255), 0, 0)
                if l_objective_0:FindFirstChild("secondary") then l_objective_0.secondary.TextColor3 = Color3.fromRGB(math.random(100,200), 0, 0) end
            elseif isFearObjectiveActive then
                isFearObjectiveActive = false
                l_objective_0.TextColor3 = Color3.fromRGB(255, 255, 255)
                if l_objective_0:FindFirstChild("secondary") then l_objective_0.secondary.TextColor3 = Color3.fromRGB(0,0,0) end
            end
		end)

        local v43 = {
            exitTimerTween = v6:Create(l_counter_0.shadow, v34, {
                TextColor3 = Color3.fromRGB(255, 0, 0)
            }), 
            exitTimerIconTween = v6:Create(l_icon_0.shadow, v34, {
                ImageColor3 = Color3.fromRGB(255, 0, 0)
            }), 
            exitTimericonTweenB = v6:Create(l_icon_0.tick.shadow, v34, {
                ImageColor3 = Color3.fromRGB(255, 0, 0)
            }), 
            dullRingTimerTween = v6:Create(l_counter_0.shadow, v34, {
                TextColor3 = Color3.fromRGB(255, 0, 191)
            }), 
            dullRingTimerIconTween = v6:Create(l_icon_0.shadow, v34, {
                ImageColor3 = Color3.fromRGB(255, 0, 191)
            }), 
            dullTimericonTweenB = v6:Create(l_icon_0.tick.shadow, v34, {
                ImageColor3 = Color3.fromRGB(255, 0, 191)
            }), 
            timerSkipTween = v6:Create(l_shadow_0, v33, {
                TextColor3 = Color3.fromRGB(255, 255, 255)
            })
        }
        v21.setShortcuts(l_counter_0, l_Position_0, l_shadow_0, l_icon_0, v43)
        v22.setObjectives(l_objective_0, v5, v3, v2, v0)
        v23 = v5:GetInstanceAddedSignal("exit"):Connect(function(v44) --[[ Line: 109 ]]
            -- upvalues: v37 (ref), v21 (copy), v43 (copy), v5 (copy)
            if v37 == false then
                v37 = true
                v21.resetTimer()
                v43.exitTimerTween:Play()
                v43.exitTimerIconTween:Play()
                v43.exitTimericonTweenB:Play()
                local v45 = nil
                do
                    local l_v45_0 = v45
                    l_v45_0 = v5:GetInstanceRemovedSignal("exit"):Connect(function(v47) --[[ Line: 131 ]]
                        -- upvalues: v44 (copy), l_v45_0 (ref), v37 (ref), v21 (ref)
                        if v44 == v47 then
                            l_v45_0:Disconnect()
                            l_v45_0 = nil
                            v37 = false
                            v21.resetTimer()
                        end
                    end)
                end
            end
        end)
        v24 = v5:GetInstanceAddedSignal("dullRing"):Connect(function(v48) --[[ Line: 151 ]]
            -- upvalues: v43 (copy), v1 (copy), v5 (copy), v21 (copy), v37 (ref)
            v43.dullRingTimerTween:Play()
            v43.dullRingTimerIconTween:Play()
            v43.dullTimericonTweenB:Play()
            local v49 = nil
			local v50 = nil
            v49 = v1:GetAttributeChangedSignal("reactorZone"):Connect(function() --[[ Line: 166 ]]
                -- upvalues: v5 (ref), v1 (ref), v21 (ref), v43 (ref)
                if #v5:GetTagged("exit") <= 0 then
                    if v1:GetAttribute("reactorZone") == "not perfect stage 2" then
                        v21.resetTimer()
                        return
                    else
                        v43.dullRingTimerTween:Play()
                        v43.dullRingTimerIconTween:Play()
                        v43.dullTimericonTweenB:Play()
                    end
                end
            end)
            v50 = v5:GetInstanceRemovedSignal("dullRing"):Connect(function(v51) --[[ Line: 190 ]]
                -- upvalues: v48 (copy), v50 (ref), v49 (ref), v37 (ref), v21 (ref)
                if v48 == v51 then
                    v50:Disconnect()
                    v50 = nil
                    v49:Disconnect()
                    v49 = nil
                    v37 = false
                    v21.resetTimer()
                end
            end)
        end)
        v25 = l_message_0:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 214 ]]
            -- upvalues: v7 (copy), l_message_0 (copy), v11 (copy)
            v7.Text = l_message_0.Value
            if tonumber(string.split(l_message_0.Value, "in")[2]) ~= nil then
                v11.tick:Play()
            end
        end)
        v26 = l_ingameTimer_0:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 230 ]]
            -- upvalues: v37 (ref), l_Value_0 (ref), l_ingameTimer_0 (copy), l_shadow_0 (copy), v43 (copy), v5 (copy), v3 (copy), l_counter_0 (copy), v40 (ref), l_tick_0 (copy), v41 (ref), v6 (copy), v32 (copy), v11 (copy), v28 (ref), v4 (copy), v39 (ref), l_Position_0 (copy), v29 (ref), v36 (copy)
            if v37 == false and l_Value_0 - l_ingameTimer_0.Value >= 15 then
                l_shadow_0.TextColor3 = Color3.fromRGB(255, 0, 0)
                v43.timerSkipTween:Play()
            end

            if not v5:HasTag(v3, "hallucinating") then
				-- CONDICION ALTA A CÓMPUTOS PSÍQUICOS Y TRAUMAS FANTASMAS RELOJ!!! 
                -- [SPECTATOR FIX] Reflejar en el reloj
                local cam = workspace.CurrentCamera
                local targetMyCharacterVerify = cam and cam.CameraSubject and cam.CameraSubject:IsA("Humanoid") and cam.CameraSubject.Parent or game.Players.LocalPlayer.Character
                
                if targetMyCharacterVerify and v5:HasTag(targetMyCharacterVerify, "HorrorLMS") then
                    local locuraDesenfrenosRandomThemsListTxt = {
                        "YA ESTAS MUERTA", "SIN ESCAPE", "EL TE DESPEDAZARÁ",
                        "TE ATRAPARÁ...", "RINDETE AMY", "NO TIENES ESPERANZA",
                        "TODO ES TU CULPA", "LOS DEJASTE MORIR"
                    }
                    -- Cambia estáticamente de vez en vez simulado!
                    l_counter_0.Text = locuraDesenfrenosRandomThemsListTxt[math.random(1, #locuraDesenfrenosRandomThemsListTxt)]
                    l_shadow_0.TextColor3 = Color3.fromRGB(255, 0, 0)
                else
                    l_counter_0.Text = l_ingameTimer_0.Value
                end
				
                l_shadow_0.Text = l_counter_0.Text
                if v40 < 8 then
                    v40 = v40 + 1
                else
                    v40 = 0
                end
            end
            if l_tick_0.Rotation == 360 then
                l_tick_0.Rotation = 0
                v40 = 1
            end
            v41 = v6:Create(l_tick_0, v32, {
                Rotation = v40 * 45
            })
            v41:Play()
            if l_ingameTimer_0.Value <= 10 then
                v11.countdown:Play()
                if v28 == nil then
                    v28 = v4.RenderStepped:Connect(function() --[[ Line: 284 ]]
                        -- upvalues: v39 (ref), l_ingameTimer_0 (ref), l_Position_0 (ref), v29 (ref), v6 (ref), l_counter_0 (ref), v36 (ref)
                        if v39 == false then
                            v39 = true
                            local v52 = math.random(-30, 30) / 1000
                            local v53 = math.random(-10, 10) / 1000
                            local v54 = 0 + v52 * (11 - l_ingameTimer_0.Value) / 10
                            local v55 = 0 + v53 * (11 - l_ingameTimer_0.Value) / 10
                            local v56 = UDim2.new(l_Position_0.X.Scale + v54, 0, l_Position_0.Y.Scale + v55, 0)
                            v29 = v6:Create(l_counter_0, v36, {
                                Position = v56
                            })
                            v29:Play()
                            task.wait(0.03)
                            v39 = false
                        end
                    end)
                end
            elseif v28 ~= nil then
                v28:Disconnect()
                v28 = nil
                if v29 ~= nil then
                    v29:Cancel()
                    v29 = nil
                end
                l_counter_0.Position = l_Position_0
            end
            l_Value_0 = l_ingameTimer_0.Value
        end)
        v27 = v10:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 347 ]]
            -- upvalues: v10 (copy), v7 (copy), v5 (copy), v3 (copy)
            if v10.Visible == true then
                v7.Visible = false
                return
            else
                if v10.Visible == false and not v5:HasTag(v3, "in-game") then
                    v7.Visible = true
                end
                return
            end
        end)
        v30 = v5:GetInstanceAddedSignal("hallucinating"):Connect(function(v57) --[[ Line: 362 ]]
            -- upvalues: v3 (copy), v4 (copy), l_counter_0 (copy), l_shadow_0 (copy), v40 (ref), v41 (ref), v6 (copy), l_tick_0 (copy), v32 (copy), v5 (copy), l_ingameTimer_0 (copy)
            if v57 == v3 then
                local v58 = nil
                local v59 = nil
                local v60 = false
                do
                    local l_v58_0, l_v59_0, l_v60_0 = v58, v59, v60
                    l_v58_0 = v4.RenderStepped:Connect(function() --[[ Line: 377 ]]
                        -- upvalues: l_v60_0 (ref), l_counter_0 (ref), l_shadow_0 (ref), v40 (ref), v41 (ref), v6 (ref), l_tick_0 (ref), v32 (ref)
                        if l_v60_0 == false then
                            l_v60_0 = true
                            l_counter_0.Text = math.random(10, 400)
                            l_shadow_0.Text = l_counter_0.Text
                            v40 = math.random(1, 4)
                            v41 = v6:Create(l_tick_0, v32, {
                                Rotation = math.random(0, 360)
                            })
                            v41:Play()
                            task.wait(0.1)
                            l_v60_0 = false
                        end
                    end)
                    l_v59_0 = v5:GetInstanceRemovedSignal("hallucinating"):Connect(function(v64) --[[ Line: 405 ]]
                        -- upvalues: v3 (ref), l_v59_0 (ref), l_v58_0 (ref), l_counter_0 (ref), l_ingameTimer_0 (ref), l_shadow_0 (ref)
                        if v64 == v3 then
                            l_v59_0:Disconnect()
                            l_v59_0 = nil
                            l_v58_0:Disconnect()
                            l_v58_0 = nil
                            l_counter_0.Text = l_ingameTimer_0.Value
                            l_shadow_0.Text = l_counter_0.Text
                        end
                    end)
                end
            end
        end)
        v31 = l_objective_0:GetPropertyChangedSignal("Text"):Connect(function() --[[ Line: 429 ]]
            -- upvalues: l_secondary_0 (copy), l_objective_0 (copy)
            l_secondary_0.Text = l_objective_0.Text
        end)
        v7.Text = l_message_0.Value
        l_counter_0.Text = l_ingameTimer_0.Value
        l_shadow_0.Text = l_counter_0.Text
    end
}