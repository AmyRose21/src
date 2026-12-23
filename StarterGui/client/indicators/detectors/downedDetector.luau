-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setDownedDetector = function(v0, v1, v2, v3, v4, v5) --[[ Line: 3 ]] --[[ Name: setDownedDetector ]]
        local v6 = Color3.fromRGB(255, 255, 255)
        local v7 = Color3.fromRGB(255, 85, 0)
        local v8 = Color3.fromRGB(255, 30, 0)
        local v9 = Color3.fromRGB(150, 0, 0)
        local v10 = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
        local v11 = nil
        local v12 = nil
        local function v15(v13) --[[ Line: 23 ]] --[[ Name: checkOutlineColor ]]
            -- upvalues: v0 (copy), v6 (copy), v1 (copy), v3 (copy)
            if v13:FindFirstChild("shieldTag") == nil then
                v0.setHighlightColors(v13, v6)
                return
            else
                local v14 = nil
                v14 = v13.shieldTag.Destroying:Connect(function() --[[ Line: 38 ]]
                    -- upvalues: v14 (ref), v1 (ref), v13 (copy), v3 (ref), v0 (ref), v6 (ref)
                    v14:Disconnect()
                    v14 = nil
                    if v1:HasTag(v13, "alive") and v1:HasTag(v3, "downed") then
                        v0.setHighlightColors(v13, v6)
                    end
                end)
                return
            end
        end
        local function v46(v16) --[[ Line: 55 ]] --[[ Name: setDownedTarget ]]
            -- upvalues: v0 (copy), v7 (copy), v4 (copy), v1 (copy), v5 (copy), v8 (copy), v9 (copy), v2 (copy), v10 (copy), v3 (copy)
            v0.setHighlightColors(v16, v7)
            v0.showHighlight(v16, 0, false)
            v0.createTag(v16, v7, nil, false)
            local l_v4_FirstChild_0 = v4:FindFirstChild(v16.Name)
            local v18 = nil
            local v19 = nil
            local v20 = nil
            local v21 = nil
            if l_v4_FirstChild_0 ~= nil then
                local l_blood_0 = l_v4_FirstChild_0:FindFirstChild("blood")
                if l_blood_0 ~= nil then
                    local v23 = nil
                    local v24 = nil
                    if #v1:GetTagged("blackout") > 0 then
                        v0.changeTag(v16, v7, "???")
                        v0.hideHighlight(v16)
                        local v25 = nil
                        do
                            local l_v25_0 = v25
                            l_v25_0 = v1:GetInstanceRemovedSignal("blackout"):Connect(function() --[[ Line: 105 ]]
                                -- upvalues: l_v25_0 (ref), v1 (ref), v16 (copy), v0 (ref), v7 (ref)
                                l_v25_0:Disconnect()
                                l_v25_0 = nil
                                if v1:HasTag(v16, "downed") then
                                    v0.changeTag(v16, v7, v16.Name)
                                    v0.showHighlight(v16, 0, false)
                                end
                            end)
                        end
                    end
                    v23 = v1:GetInstanceAddedSignal("blackout"):Connect(function(_) --[[ Line: 127 ]]
                        -- upvalues: v0 (ref), v16 (copy), v7 (ref), v1 (ref)
                        v0.changeTag(v16, v7, "???")
                        v0.hideHighlight(v16)
                        local v28 = nil
                        v28 = v1:GetInstanceRemovedSignal("blackout"):Connect(function() --[[ Line: 141 ]]
                            -- upvalues: v28 (ref), v1 (ref), v16 (ref), v0 (ref), v7 (ref)
                            v28:Disconnect()
                            v28 = nil
                            if v1:HasTag(v16, "downed") then
                                v0.changeTag(v16, v7, v16.Name)
                                v0.showHighlight(v16, 0, false)
                            end
                        end)
                    end)
                    do
                        local l_v23_0, l_v24_0 = v23, v24
                        l_v24_0 = l_blood_0:GetPropertyChangedSignal("Value"):Connect(function() --[[ Line: 163 ]]
                            -- upvalues: l_blood_0 (copy), v5 (ref), v16 (copy), v0 (ref), v8 (ref), v9 (ref), l_v24_0 (ref), l_v23_0 (ref)
                            if l_blood_0.Value <= 100 and l_blood_0.Value > 0 and v5:FindFirstChild(v16.Name) == nil then
                                v0.setHighlightColors(v16, v8)
                                v0.changeTag(v16, v8, nil)
                                v0.createDirectionalIndicator(v16, v8, v9)
                            end
                            if l_blood_0.Value <= 0 then
                                v0.removeSpecificDirectionalIndicator(v16)
                                l_v24_0:Disconnect()
                                l_v24_0 = nil
                                l_v23_0:Disconnect()
                                l_v23_0 = nil
                            end
                        end)
                    end
                elseif l_v4_FirstChild_0:FindFirstChild("grabbed") then
                    local l_grabbed_0 = l_v4_FirstChild_0.grabbed
                    for _, v33 in pairs(v4:GetChildren()) do
                        if v33:FindFirstChild("grabbing") then
                            v20 = v33
                            v21 = workspace:FindFirstChild(v20.Name)
                        end
                    end
                    if v20 ~= nil and v21 ~= nil then
                        v0.setHighlightColors(v21, v9)
                        v0.showHighlight(v21, 0, false)
                        local v34 = nil
                        do
                            local l_v34_0 = v34
                            l_v34_0 = l_grabbed_0.Destroying:Connect(function() --[[ Line: 226 ]]
                                -- upvalues: l_v34_0 (ref), v16 (copy), v21 (ref), v0 (ref)
                                l_v34_0:Disconnect()
                                l_v34_0 = nil
                                local l_Highlight_0 = v21:FindFirstChildOfClass("Highlight")
                                if v0.getHighlightColor(v21) == l_Highlight_0.OutlineColor then
                                    v0.hideHighlight(v21)
                                end
                            end)
                        end
                    end
                end
            end
            v18 = v1:GetInstanceRemovedSignal("downed"):Connect(function(v37) --[[ Line: 256 ]]
                -- upvalues: v16 (copy), v1 (ref), v9 (ref), v2 (ref), v10 (ref), v0 (ref), v18 (ref), v19 (ref)
                if v37 == v16 then
                    if not v1:HasTag(v16, "alive") then
                        local l_tag_0 = v16:FindFirstChild("tag")
                        local l_Highlight_1 = v16:FindFirstChildOfClass("Highlight")
                        if l_tag_0 ~= nil and l_Highlight_1 ~= nil then
                            l_tag_0.dead.Visible = true
                            l_tag_0.username.TextColor3 = Color3.fromRGB(255, 255, 255)
                            l_Highlight_1.OutlineColor = v9
                            l_Highlight_1.FillColor = v9
                            local v40 = v2:Create(l_tag_0.dead, v10, {
                                ImageTransparency = 1
                            })
                            local v41 = v2:Create(l_tag_0.username, v10, {
                                TextTransparency = 1
                            })
                            local v42 = v2:Create(l_tag_0.username.stroke, v10, {
                                Transparency = 1
                            })
                            local v43 = v2:Create(l_Highlight_1, v10, {
                                OutlineTransparency = 1
                            })
                            local v44 = v2:Create(l_Highlight_1, v10, {
                                FillTransparency = 1
                            })
                            task.delay(2, function() --[[ Line: 296 ]]
                                -- upvalues: v40 (copy), v41 (copy), v42 (copy), v43 (copy), v44 (copy), v0 (ref), v37 (copy)
                                v40:Play()
                                v41:Play()
                                v42:Play()
                                v43:Play()
                                v44:Play()
                                task.delay(3, function() --[[ Line: 310 ]]
                                    -- upvalues: v0 (ref), v37 (ref)
                                    v0.removeTag(v37)
                                    v0.hideHighlight(v37)
                                end)
                            end)
                        else
                            v0.removeTag(v37)
                            v0.hideHighlight(v37)
                        end
                    else
                        v0.removeTag(v37)
                        v0.hideHighlight(v37)
                    end
                    v18:Disconnect()
                    v18 = nil
                    v19:Disconnect()
                    v19 = nil
                end
            end)
            v19 = v1:GetInstanceRemovedSignal("alive"):Connect(function(v45) --[[ Line: 351 ]]
                -- upvalues: v3 (ref), v19 (ref), v18 (ref), v0 (ref), v16 (copy)
                if v45 == v3 then
                    v19:Disconnect()
                    v19 = nil
                    v18:Disconnect()
                    v18 = nil
                    v0.removeTag(v16)
                    v0.hideHighlight(v16)
                end
            end)
        end
        v11 = v1:GetInstanceAddedSignal("alive"):Connect(function(v47) --[[ Line: 375 ]]
            -- upvalues: v3 (copy), v1 (copy), v46 (copy)
            if v47 == v3 then
                for _, v49 in pairs(v1:GetTagged("downed")) do
                    v46(v49)
                end
            end
        end)
        v12 = v1:GetInstanceAddedSignal("downed"):Connect(function(v50) --[[ Line: 388 ]]
            -- upvalues: v3 (copy), v1 (copy), v46 (copy), v15 (copy), v0 (copy), v6 (copy)
            if v50 ~= v3 and v1:HasTag(v3, "alive") then
                v46(v50)
                return
            else
                if v50 == v3 then
                    local v51 = nil
                    local v52 = nil
                    local v53 = nil
                    v51 = v1:GetInstanceAddedSignal("alive"):Connect(function(v54) --[[ Line: 406 ]]
                        -- upvalues: v3 (ref), v15 (ref), v0 (ref), v6 (ref)
                        if v54 ~= v3 then
                            v15(v54)
                            v0.createTag(v54, v6, nil, false)
                            v0.showHighlight(v54, 0, false)
                        end
                    end)
                    v52 = v1:GetInstanceRemovedSignal("alive"):Connect(function(v55) --[[ Line: 421 ]]
                        -- upvalues: v0 (ref)
                        v0.removeTag(v55)
                        v0.hideHighlight(v55)
                    end)
                    for _, v57 in pairs(v1:GetTagged("alive")) do
                        v15(v57)
                        v0.createTag(v57, v6, nil, false)
                        v0.showHighlight(v57, 0, false)
                    end
                    do
                        local l_v51_0, l_v52_0, l_v53_0 = v51, v52, v53
                        l_v53_0 = v1:GetInstanceRemovedSignal("downed"):Connect(function(v61) --[[ Line: 443 ]]
                            -- upvalues: v3 (ref), v1 (ref), v0 (ref), v6 (ref), l_v53_0 (ref), l_v51_0 (ref), l_v52_0 (ref)
                            if v61 == v3 then
                                for _, v63 in pairs(v1:GetTagged("alive")) do
                                    if v63:FindFirstChildOfClass("Highlight") then
                                        local l_Highlight_2 = v63:FindFirstChildOfClass("Highlight")
                                        v0.removeTag(v63)
                                        if l_Highlight_2.OutlineColor == v6 then
                                            v0.hideHighlight(v63)
                                        end
                                    end
                                end
                                l_v53_0:Disconnect()
                                l_v53_0 = nil
                                l_v51_0:Disconnect()
                                l_v51_0 = nil
                                l_v52_0:Disconnect()
                                l_v52_0 = nil
                            end
                        end)
                    end
                end
                return
            end
        end)
    end
}