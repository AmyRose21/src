-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setRedRingDetector = function(v0, v1, v2, v3, v4) --[[ Line: 3 ]] --[[ Name: setRedRingDetector ]]
        local v5 = Color3.fromRGB(255, 255, 255)
        local function v16(v6) --[[ Line: 9 ]] --[[ Name: setTarget ]]
            -- upvalues: v2 (copy), v0 (copy), v5 (copy), v4 (copy)
            if v6 ~= nil then
                local v7 = workspace:WaitForChild(v6.Name)
                if v7 ~= v2 then
                    if v6:FindFirstChild("hallucinations") then
                        v0.setHighlightColors(v7, v5)
                        v0.showHighlight(v7, 0)
                        v0.createTag(v7, v5, nil)
                        v0.removeArrowTag(v7)
                        if v4:FindFirstChild(v6.Name) then
                            v0.changeDirectionalIndicatorColor(v7, v5)
                        else
                            v0.createDirectionalIndicator(v7, v5)
                        end
                        local l_hallucinations_0 = v6.hallucinations
                        local v9 = nil
                        do
                            local l_v9_0 = v9
                            l_v9_0 = l_hallucinations_0.Destroying:Connect(function() --[[ Line: 47 ]]
                                -- upvalues: l_v9_0 (ref), v0 (ref), v7 (copy), v5 (ref)
                                l_v9_0:Disconnect()
                                l_v9_0 = nil
                                if v0.getHighlightColor(v7) == v5 then
                                    v0.hideHighlight(v7, 1)
                                    v0.removeTag(v7)
                                    v0.removeSpecificDirectionalIndicator(v7)
                                end
                            end)
                        end
                    end
                    local v11 = nil
                    v11 = v6.ChildAdded:Connect(function(v12) --[[ Line: 72 ]]
                        -- upvalues: v0 (ref), v7 (copy), v5 (ref), v4 (ref), v6 (copy)
                        if v12.Name == "hallucinations" then
                            v0.setHighlightColors(v7, v5)
                            v0.showHighlight(v7, 0)
                            v0.createTag(v7, v5, nil)
                            v0.removeArrowTag(v7)
                            if v4:FindFirstChild(v6.Name) then
                                v0.changeDirectionalIndicatorColor(v7, v5)
                            else
                                v0.createDirectionalIndicator(v7, v5)
                            end
                            local l_hallucinations_1 = v6.hallucinations
                            local v14 = nil
                            do
                                local l_v14_0 = v14
                                l_v14_0 = l_hallucinations_1.Destroying:Connect(function() --[[ Line: 101 ]]
                                    -- upvalues: l_v14_0 (ref), v0 (ref), v7 (ref), v5 (ref)
                                    l_v14_0:Disconnect()
                                    l_v14_0 = nil
                                    if v0.getHighlightColor(v7) == v5 then
                                        v0.hideHighlight(v7, 1)
                                        v0.removeTag(v7)
                                        v0.removeSpecificDirectionalIndicator(v7)
                                    end
                                end)
                            end
                        end
                    end)
                end
            end
        end
        local function v21() --[[ Line: 128 ]]
            -- upvalues: v3 (copy), v16 (copy)
            local v17 = nil
            for _, v19 in pairs(v3:GetChildren()) do
                v16(v19)
            end
            v17 = v3.ChildAdded:Connect(function(v20) --[[ Line: 142 ]]
                -- upvalues: v16 (ref)
                v16(v20)
            end)
        end
        if v1:HasTag(v2, "exe") then
            v21()
            return
        else
            local v22 = nil
            v22 = v1:GetInstanceAddedSignal("exe"):Connect(function(v23) --[[ Line: 156 ]]
                -- upvalues: v2 (copy), v21 (copy)
                if v23 == v2 then
                    v21()
                end
            end)
            return
        end
    end
}