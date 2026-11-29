-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setExeDetector = function(v0, v1, v2, v3, v4) --[[ Line: 3 ]] --[[ Name: setExeDetector ]]
        local v5 = Color3.fromRGB(255, 0, 0)
        local _ = Color3.fromRGB(0, 0, 0)
        local v7 = Color3.fromRGB(255, 0, 0)
        local v8 = Color3.fromRGB(170, 255, 255)
        local v9 = nil
        v9 = v2:GetInstanceAddedSignal("exe"):Connect(function(v10) --[[ Line: 18 ]]
            -- upvalues: v3 (copy), v9 (ref), v2 (copy), v0 (copy), v5 (copy), v7 (copy), v1 (copy), v8 (copy), v4 (copy)
            if v10 == v3 then
                v9:Disconnect()
                v9 = nil
                local v11 = nil
                local v12 = nil
                local v13 = nil
                local v14 = nil
                v11 = v2:GetInstanceAddedSignal("exe"):Connect(function(v15) --[[ Line: 37 ]]
                    -- upvalues: v3 (ref), v0 (ref), v5 (ref), v7 (ref)
                    if v15 ~= v3 then
                        v0.createTag(v15, v5, nil)
                        v0.setHighlightColors(v15, v7)
                        v0.showHighlight(v15, 0)
                        v0.createDirectionalIndicator(v15, v5)
                    end
                end)
                v12 = v2:GetInstanceAddedSignal("invisible"):Connect(function(v16) --[[ Line: 52 ]]
                    -- upvalues: v3 (ref), v1 (ref)
                    if v16 ~= v3 then
                        v1.hideTarget(v16, 2, 0.999)
                    end
                end)
                v13 = v2:GetInstanceAddedSignal("decoy"):Connect(function(v17) --[[ Line: 62 ]]
                    -- upvalues: v0 (ref), v8 (ref), v4 (ref), v2 (ref), v3 (ref)
                    local l_Highlight_0 = Instance.new("Highlight")
                    l_Highlight_0.Parent = v17
                    l_Highlight_0.FillTransparency = 1
                    v0.createTag(v17, v8, nil)
                    v0.setHighlightColors(v17, v8)
                    local v19 = nil
                    local v20 = nil
                    v19 = v4.Died:Connect(function() --[[ Line: 82 ]]
                        -- upvalues: l_Highlight_0 (copy), v17 (copy)
                        l_Highlight_0:Destroy()
                        if v17:FindFirstChild("tag") then
                            v17.tag:Destroy()
                        end
                    end)
                    v20 = v2:GetInstanceRemovedSignal("decoy"):Connect(function(v21) --[[ Line: 95 ]]
                        -- upvalues: v3 (ref), l_Highlight_0 (copy), v17 (copy), v20 (ref), v19 (ref)
                        if v21 == v3 then
                            l_Highlight_0:Destroy()
                            if v17:FindFirstChild("tag") then
                                v17.tag:Destroy()
                            end
                            v20:Disconnect()
                            v20 = nil
                            v19:Disconnect()
                            v19 = nil
                        end
                    end)
                end)
                v14 = v2:GetInstanceRemovedSignal("exe"):Connect(function(v22) --[[ Line: 122 ]]
                    -- upvalues: v3 (ref), v0 (ref)
                    if v22 ~= v3 then
                        v0.removeSpecificDirectionalIndicator(v22)
                    end
                end)
                for _, v24 in pairs(v2:GetTagged("exe")) do
                    if v24 ~= v3 then
                        v0.createTag(v24, v5, nil)
                        v0.setHighlightColors(v24, v7)
                        v0.showHighlight(v24, 0)
                        v0.createDirectionalIndicator(v24, v5)
                    end
                end
            end
        end)
    end
}