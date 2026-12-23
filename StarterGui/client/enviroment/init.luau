-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setEnviromentSystem = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28) --[[ Line: 3 ]] --[[ Name: setEnviromentSystem ]]
    -- upvalues: v0 (copy)
    local v29 = require(script.solo)
    local v30 = require(script.shortcuts)
    v29.setSoloState(v5, v8, v18)
    v30.setShortcuts(v5, v1, v15, v10, v13, v12, v11, v16, v17, v14, v6, v8, v7, v26, v23, v24)
    local v31 = "lobby"
    local v32 = false
    local v33 = false
    local v34 = TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local v35 = nil
    local v36 = nil
    v0.requestEnviroment = function(v37, v38, v39) --[[ Line: 30 ]] --[[ Name: requestEnviroment ]]
        -- upvalues: v4 (copy), v19 (copy), v25 (copy), v35 (ref), v36 (ref), v30 (copy), v15 (copy), v24 (copy), v8 (copy), v3 (copy), v21 (copy), v20 (copy), v5 (copy), v23 (copy), v7 (copy), v32 (ref), v33 (ref), v28 (copy), v12 (copy), v18 (copy), v2 (copy), v16 (copy), v14 (copy), v9 (copy), v34 (copy), v27 (copy), v17 (copy), v10 (copy), v13 (copy)
        if (v4.Health > 0 and v19.Value == false or v38 == "bypass") and (v25.Visible == false or v38 == "bypass") then
            if v35 ~= nil then
                v35:Cancel()
                v35 = nil
            end
            if v36 ~= nil then
                v36:Cancel()
                v36 = nil
            end
            v30.setSoundAmbient(3.33, 1, "NoReverb")
            v30.stopAllEnviromentSfx()
            if v38 == "mute" then
                v15:Stop()
            else
                if v24.Visible == false and not v8:HasTag(v3, "in-game") and v21.Visible == false and v20.Visible == false then
                    v37 = "lobby"
                end
                if v5:GetAttribute("isDowned") == false and v5:GetAttribute("isDead") == false or v38 == "bypass" then
                    v30.setEnviroment(v37, v38)
                    if v24.Visible == false and #v8:GetTagged("exit") <= 0 or v38 == "regular" then
                        if v39 ~= true and v5:GetAttribute("solo") == false then
                            v30.changeCurrentAudio(v37)
                        end
                        if v5:GetAttribute("reactorZone") ~= "none" then
                            v30.callReactorTemplate(v5:GetAttribute("reactorZone"))
                        end
                    elseif #v8:GetTagged("exit") > 0 or v38 == "escape" then
                        if v39 ~= true and v30.changeCurrentAudio(v37 .. "_escape") ~= nil then
                            v30.changeCurrentAudio(v37 .. "_escape")
                        end
                        local l_SoundId_0 = v15.SoundId
                        local v41 = false
                        local v42 = 0
                        local v43 = nil
                        local v44 = nil
                        local l_l_SoundId_0_0 = l_SoundId_0 --[[ copy: 3 -> 11 ]]
                        do
                            local l_v41_0, l_v42_0, l_v43_0, l_v44_0 = v41, v42, v43, v44
                            l_v43_0 = v15:GetPropertyChangedSignal("SoundId"):Connect(function() --[[ Line: 125 ]]
                                -- upvalues: v15 (ref), l_l_SoundId_0_0 (copy), l_v43_0 (ref), l_v44_0 (ref)
                                if v15.SoundId == "rbxassetid://" .. l_l_SoundId_0_0 then
                                    l_v43_0:Disconnect()
                                    l_v43_0 = nil
                                    if l_v44_0 ~= nil then
                                        l_v44_0:Disconnect()
                                        l_v44_0 = nil
                                    end
                                end
                            end)
                            if l_SoundId_0 == "rbxassetid://" .. v23.requestAsset("soundtracks", "..._escape", 1) then
                                l_v44_0 = v7.RenderStepped:Connect(function() --[[ Line: 151 ]]
                                    -- upvalues: l_v41_0 (ref), l_v42_0 (ref), v15 (ref), v32 (ref), v33 (ref)
                                    if l_v41_0 == false then
                                        l_v41_0 = true
                                        l_v42_0 = math.round(v15.TimePosition * 10) / 10
                                        if l_v42_0 >= 12 and v32 == false then
                                            v32 = true
                                        elseif l_v42_0 >= 53 and v33 == false then
                                            v33 = true
                                        end
                                        task.wait(0.1)
                                        l_v41_0 = false
                                    end
                                end)
                            end
                        end
                    elseif (v38 == "selection" or v38 == "soloSelection") and v39 ~= true then
                        if v28.Value == "" then
                            if v38 == "selection" then
                                v30.changeCurrentAudio(v37 .. "_selection")
                            else
                                v30.changeCurrentAudio("solo_selection")
                                v12.Saturation = -1
                            end
                        else
                            v30.changeCurrentAudio(v28.Value)
                        end
                    end
                    if v5:GetAttribute("solo") == true and v39 ~= true then
                        v30.changeCurrentAudio("solo")
                    end
                end
            end
            if v18:FindFirstChild(v2.Name) and v19.Value == false then
                local v50 = v18[v2.Name]
                local l_blood_0 = v50:WaitForChild("blood")
                if v5:GetAttribute("isDead") == true and v21.Visible == false then
                    v15:Stop()
					v16.heartbeats:Stop() -- [FIX] Detener latidos al morir definitivamente
                    v30.setColorCorrection(v12.Brightness, 0, -1, Color3.fromRGB(255, 0, 0))
                    if v25.Visible == false and v28.Value ~= "doubleTrouble" then
                        v16.died:Play()
                        task.delay(4, function() --[[ Line: 241 ]]
                            -- upvalues: v16 (ref)
                            v16.laugh:Play()
                        end)
                    end
                elseif v5:GetAttribute("isDowned") == true and v15.SoundId ~= "rbxassetid://" .. v23.requestAsset("soundtracks", "downed", 1) then
                    v30.setColorCorrection(0, 0, -1, Color3.fromRGB(255, 255, 255))
                    local l_Size_0 = v14.Size
                    local l_Brightness_0 = v12.Brightness
                    local v54 = nil
                    local v55 = nil
                    local v56 = nil
                    local v57 = nil
                    do
                        local l_v54_0, l_v55_0, l_v56_0, l_v57_0 = v54, v55, v56, v57
                        l_v54_0 = v19:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 268 ]]
                            -- upvalues: v19 (ref), l_v54_0 (ref), l_v55_0 (ref), l_v57_0 (ref), l_v56_0 (ref)
                            if v19.Value == true then
                                if l_v54_0 ~= nil then
                                    l_v54_0:Disconnect()
                                    l_v54_0 = nil
                                end
                                if l_v55_0 ~= nil then
                                    l_v55_0:Disconnect()
                                    l_v55_0 = nil
                                end
                                if l_v57_0 ~= nil then
                                    l_v57_0:Disconnect()
                                    l_v57_0 = nil
                                end
                                if l_v56_0 ~= nil then
                                    l_v56_0:Disconnect()
                                    l_v56_0 = nil
                                end
                            end
                        end)
                        l_v55_0 = l_blood_0:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 308 ]]
                            -- upvalues: l_blood_0 (copy), l_Size_0 (copy), l_Brightness_0 (copy), v35 (ref), v9 (ref), v12 (ref), v34 (ref), v36 (ref), v14 (ref)
                            local v62 = l_blood_0.Value * 0.8
                            local v63 = l_blood_0.Value * 0.8
                            local v64 = 7 + (l_Size_0 - l_blood_0.Value / 30)
                            local v65 = -0.3 + (l_Brightness_0 + l_blood_0.Value / 100)
                            if v64 > 11 then
                                v64 = 11
                            elseif v64 < l_Size_0 then
                                v64 = l_Size_0
                            end
                            if l_Brightness_0 < v65 then
                                v65 = l_Brightness_0
                            end
                            if l_blood_0.Value > 100 then
                                v35 = v9:Create(v12, v34, {
                                    TintColor = Color3.fromRGB(255, v62, v63)
                                })
                            else
                                v35 = v9:Create(v12, v34, {
                                    TintColor = Color3.fromRGB(255, v62, v63), 
                                    Brightness = v65
                                })
                            end
                            v36 = v9:Create(v14, v34, {
                                Size = v64
                            })
                            v35:Play()
                            v36:Play()
                        end)
                        l_v57_0 = v8:GetInstanceRemovedSignal("downed"):Connect(function(v66) --[[ Line: 358 ]]
                            -- upvalues: v3 (ref), l_v57_0 (ref), l_v55_0 (ref), l_v54_0 (ref), l_v56_0 (ref)
                            if v66 == v3 then
                                if l_v57_0 ~= nil then
                                    l_v57_0:Disconnect()
                                    l_v57_0 = nil
                                end
                                if l_v55_0 ~= nil then
                                    l_v55_0:Disconnect()
                                    l_v55_0 = nil
                                end
                                if l_v54_0 ~= nil then
                                    l_v54_0:Disconnect()
                                    l_v54_0 = nil
                                end
                                if l_v56_0 ~= nil then
                                    l_v56_0:Disconnect()
                                    l_v56_0 = nil
                                end
                            end
                        end)
                        if v8:HasTag(v3, "metalsonic") then
                            v27.createImage("downedBorder", "rbxassetid://15629026059", Color3.fromRGB(0, 0, 0), 0, true)
                        else
                            v27.createImage("downedBorder", "rbxassetid://15629026059", Color3.fromRGB(85, 0, 0), 0, true)
                        end
                        if v50:FindFirstChild("grabbed") == nil then
                            v30.changeCurrentAudio("downed", true)
                        else
                            l_v56_0 = l_blood_0:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 413 ]]
                                -- upvalues: l_blood_0 (copy), v30 (ref)
                                if l_blood_0.Value >= 100 then
                                    v30.changeCurrentAudio("grabbed_stage_2", true)
                                    return
                                else
                                    v30.changeCurrentAudio("grabbed_stage_3", true)
                                    return
                                end
                            end)
                        end
                        v30.setSoundAmbient(1000, 1000, "UnderWater")
                    end
                elseif v50:FindFirstChild("hallucinations") then
                    v12.TintColor = Color3.fromRGB(255, 100, 100)
                    v30.changeCurrentAudio("hallucinating")
elseif v50:FindFirstChild("grabbed") or v50:FindFirstChild("grabbing") then
                    v30.changeCurrentAudio("grabbed", true)
                    v30.setLighting(Color3.fromRGB(0, 0, 0), 0, 1, 1, Color3.fromRGB(70, 70, 70), 12)
                
                -- [FIX LATIDOS] Atrapamos la condición de Sangre 0 + Vivo
                elseif l_blood_0.Value <= 0 and v8:HasTag(v3, "alive") then
                    -- Solo si tiene el tag "injured" (que te da el sistema al revivir) suenan los latidos
                    if v8:HasTag(v3, "injured") then
                        v16.heartbeats:Play()
                        if v12.Saturation > -0.6 then
                            v12.Saturation = -0.6
                        end
                    else
                        -- Si es el inicio de la partida (Sangre 0, Vivo, pero NO herido), CALLAMOS el sonido
                        v16.heartbeats:Stop()
                    end
                end
            end
            if v5:GetAttribute("inWater") == true then
                v30.setSoundAmbient(100, 2, "UnderWater")
                v12.Saturation = -0.8
                v12.TintColor = Color3.fromRGB(255, 44, 44)
                v14.Size = 11
                v17.underwater:Play()
            elseif #v8:GetTagged("blackout") > 0 and #v8:GetTagged("exit") <= 0 then
                v12.Brightness = 0.12
                v12.Saturation = -0.5
                v10.ClockTime = 0
                v15.SoundId = "rbxassetid://" .. 104149909232629
                v15.Volume = 1
                v17.wind:Play()
                v30.setSoundAmbient(300, 2, "StoneRoom")
                v13.Color = Color3.fromRGB(140, 140, 140)
                v13.Density = 0.7
            end
            v30.setSkybox(v37)
        end
    end
    v0.forceSoundtrack = function(v67) --[[ Line: 513 ]] --[[ Name: forceSoundtrack ]]
        -- upvalues: v30 (copy)
        v30.changeCurrentAudio(v67)
    end
    v0.findCurrentMap = function() --[[ Line: 519 ]] --[[ Name: findCurrentMap ]]
        -- upvalues: v22 (copy), v31 (ref)
        if v22:FindFirstChildOfClass("Folder") then
            v31 = v22:FindFirstChildOfClass("Folder").Name
        else
            v31 = "lobby"
        end
        return v31
    end
    local v68 = nil
    local v69 = nil
    local v70 = nil
    local v71 = nil
    local v72 = nil
    local v73 = nil
    local v74 = nil
    local v75 = nil
    local v76 = nil
    local v77 = nil
    local v78 = nil
    local v79 = nil
    local v80 = nil
    v0.findCurrentMap()
    v30.resetSoundFilters()
    v30.stopAllSfx()
    v0.requestEnviroment(v31)
    v68 = v5:GetAttributeChangedSignal("reactorZone"):Connect(function() --[[ Line: 577 ]]
        -- upvalues: v0 (ref), v31 (ref)
        v0.findCurrentMap()
        v0.requestEnviroment(v31)
    end)
    v69 = v20.screen:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 585 ]]
        -- upvalues: v20 (copy), v15 (copy), v23 (copy), v12 (copy)
        if v20.screen.Visible == true then
            if v15.SoundId == "rbxassetid://" .. v23.requestAsset("soundtracks", "worst_ending", 1) then
                v12.Saturation = -1
                return
            elseif v15.SoundId == "rbxassetid://" .. v23.requestAsset("soundtracks", "solo_ending", 1) then
                v12.Saturation = -1
            end
        end
    end)
    v70 = v19:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 606 ]]
        -- upvalues: v19 (copy), v0 (ref), v31 (ref), v30 (copy), v15 (copy)
        if v19.Value == true then
            v0.findCurrentMap()
            v0.requestEnviroment(v31, "bypass", true)
            v30.stopAllEnviromentSfx()
            v15.Looped = false
            return
        else
            v0.findCurrentMap()
            v0.requestEnviroment(v31)
            v15.Looped = true
            return
        end
    end)
    v71 = v21:GetPropertyChangedSignal("Visible"):Connect(function() --[[ Line: 634 ]]
        -- upvalues: v19 (copy), v0 (ref), v31 (ref)
        if v19.Value == false then
            v0.findCurrentMap()
            v0.requestEnviroment(v31, "bypass")
        end
    end)
    v72 = v5:GetAttributeChangedSignal("solo"):Connect(function() --[[ Line: 646 ]]
        -- upvalues: v0 (ref), v31 (ref)
        v0.findCurrentMap()
        v0.requestEnviroment(v31)
    end)
    v73 = v4.Died:Connect(function() --[[ Line: 654 ]]
        -- upvalues: v35 (ref), v36 (ref)
        if v35 ~= nil then
            v35:Cancel()
            v35 = nil
        end
        if v36 ~= nil then
            v36:Cancel()
            v36 = nil
        end
    end)
    v74 = v5:GetAttributeChangedSignal("isDowned"):Connect(function() --[[ Line: 674 ]]
        -- upvalues: v19 (copy), v0 (ref), v31 (ref)
        if v19.Value == false then
            v0.findCurrentMap()
            v0.requestEnviroment(v31)
        end
    end)
    v77 = v8:GetInstanceAddedSignal("exit"):Connect(function(_) --[[ Line: 686 ]]
        -- upvalues: v0 (ref), v5 (copy), v19 (copy), v31 (ref)
        v0.findCurrentMap()
        if v5:GetAttribute("isBeingChased") == true and v19.Value == false then
            v0.requestEnviroment(v31, "bypass", true)
            return
        else
            v0.requestEnviroment(v31)
            return
        end
    end)
    v75 = v5:GetAttributeChangedSignal("isDead"):Connect(function() --[[ Line: 703 ]]
        -- upvalues: v19 (copy), v0 (ref), v31 (ref)
        if v19.Value == false then
            v0.findCurrentMap()
            v0.requestEnviroment(v31, "bypass")
        end
    end)
    v76 = v5:GetAttributeChangedSignal("inWater"):Connect(function() --[[ Line: 715 ]]
        -- upvalues: v0 (ref), v31 (ref)
        v0.findCurrentMap()
        v0.requestEnviroment(v31)
    end)
    v78 = v22.ChildAdded:Connect(function(v82) --[[ Line: 723 ]]
        -- upvalues: v0 (ref), v31 (ref), v32 (ref), v33 (ref)
        if v82.ClassName == "Folder" then
            v0.findCurrentMap()
            v0.requestEnviroment(v31)
            local v83 = nil
            do
                local l_v83_0 = v83
                l_v83_0 = v82.Destroying:Connect(function() --[[ Line: 736 ]]
                    -- upvalues: l_v83_0 (ref), v32 (ref), v33 (ref), v0 (ref), v31 (ref)
                    l_v83_0:Disconnect()
                    l_v83_0 = nil
                    v32 = false
                    v33 = false
                    v0.findCurrentMap()
                    v0.requestEnviroment(v31)
                end)
            end
        end
    end)
    v79 = v8:GetInstanceAddedSignal("blackout"):Connect(function(v85) --[[ Line: 757 ]]
        -- upvalues: v0 (ref), v31 (ref), v16 (copy), v8 (copy)
        v0.findCurrentMap()
        v0.requestEnviroment(v31)
        task.delay(0.1, function() --[[ Line: 765 ]]
            -- upvalues: v16 (ref)
            v16.blackout:Play()
        end)
        local v86 = nil
        v86 = v8:GetInstanceRemovedSignal("blackout"):Connect(function(v87) --[[ Line: 775 ]]
            -- upvalues: v85 (copy), v86 (ref), v0 (ref), v31 (ref)
            if v85 == v87 then
                v86:Disconnect()
                v86 = nil
                v0.findCurrentMap()
                v0.requestEnviroment(v31)
            end
        end)
    end)
    v80 = v18.ChildAdded:Connect(function(v88) --[[ Line: 793 ]]
        -- upvalues: v2 (copy), v0 (ref), v31 (ref), v19 (copy), v5 (copy)
        if v88.Name == v2.Name then
            local v89 = nil
            local v90 = nil
            do
                local l_v89_0, l_v90_0 = v89, v90
                l_v89_0 = v88.Destroying:Connect(function() --[[ Line: 803 ]]
                    -- upvalues: l_v89_0 (ref), l_v90_0 (ref)
                    l_v89_0:Disconnect()
                    l_v89_0 = nil
                    l_v90_0:Disconnect()
                    l_v90_0 = nil
                end)
                l_v90_0 = v88.ChildAdded:Connect(function(v93) --[[ Line: 817 ]]
                    -- upvalues: v0 (ref), v31 (ref), v19 (ref), v5 (ref)
                    if v93.Name == "grabbed" or v93.Name == "grabbing" or v93.Name == "hallucinations" then
                        v0.findCurrentMap()
                        v0.requestEnviroment(v31)
                        local v94 = nil
                        do
                            local l_v94_0 = v94
                            l_v94_0 = v93.Destroying:Connect(function() --[[ Line: 832 ]]
                                -- upvalues: v19 (ref), v0 (ref), v93 (copy), v5 (ref), v31 (ref), l_v94_0 (ref)
                                if v19.Value == false then
                                    v0.findCurrentMap()
                                    if v93.Name == "grabbed" or v93.Name == "grabbing" or v93.Name == "hallucinations" then
                                        if v5:GetAttribute("isBeingChased") == true then
                                            v0.requestEnviroment(v31, "bypass", true)
                                        else
                                            v0.requestEnviroment(v31)
                                        end
                                    else
                                        v0.requestEnviroment(v31)
                                    end
                                end
                                l_v94_0:Disconnect()
                                l_v94_0 = nil
                            end)
                        end
                    end
                end)
            end
        end
    end)
end
return v0