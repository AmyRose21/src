-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setHitIndicator = function(v1, v2, v3, v4) --[[ Line: 3 ]] --[[ Name: setHitIndicator ]]
    -- upvalues: v0 (copy)
    local v5 = Color3.fromRGB(254, 254, 254)
    local v6 = v2.requestSpeedRadiusBoostColor()
    local v7 = nil
    v0.requestTeammateOutlineColor = function() --[[ Line: 14 ]] --[[ Name: requestTeammateOutlineColor ]]
        -- upvalues: v5 (copy)
        return v5
    end
    v7 = v4:GetInstanceAddedSignal("damagedTarget"):Connect(function(v8) --[[ Line: 21 ]]
        -- upvalues: v4 (copy), v3 (copy), v1 (copy), v5 (copy), v6 (copy)
        if #v4:GetTagged("blackout") <= 0 and v8 ~= v3 and v4:HasTag(v3, "alive") and not v4:HasTag(v3, "hallucinations") and v4:HasTag(v8, "alive") and v8:FindFirstChild("hitIndicator") == nil then
            if v8:FindFirstChild("shieldTag") == nil and v8:FindFirstChild("healTag") == nil then
                v1.setHighlightColors(v8, v5)
                v1.showHighlight(v8, 0, false)
                v1.createTag(v8, v5, nil, false)
                v1.changeTag(v8, v5, nil)
            end
            local v9 = nil
            local v10 = nil
            v9 = v8.ChildRemoved:Connect(function(v11) --[[ Line: 51 ]]
                -- upvalues: v8 (copy), v1 (ref), v5 (ref)
                if (v11.Name == "shieldTag" or v11.Name == "healTag") and v8:FindFirstChild("shieldTag") == nil and v8:FindFirstChild("healTag") == nil then
                    v1.setHighlightColors(v8, v5)
                    v1.showHighlight(v8, 0, false)
                    v1.createTag(v8, v5, nil, false)
                    v1.changeTag(v8, v5, nil)
                end
            end)
            do
                local l_v9_0, l_v10_0 = v9, v10
                l_v10_0 = v4:GetInstanceRemovedSignal("alive"):Connect(function(v14) --[[ Line: 73 ]]
                    -- upvalues: v8 (copy), v3 (ref), l_v10_0 (ref), l_v9_0 (ref), v1 (ref)
                    if v14 == v8 or v14 == v3 then
                        l_v10_0:Disconnect()
                        l_v10_0 = nil
                        l_v9_0:Disconnect()
                        l_v9_0 = nil
                        v1.hideHighlight(v8)
                        v1.removeTag(v8)
                    end
                end)
                task.delay(4, function() --[[ Line: 96 ]]
                    -- upvalues: l_v10_0 (ref), l_v9_0 (ref), v1 (ref), v8 (copy), v5 (ref), v4 (ref), v3 (ref), v6 (ref)
                    if l_v10_0 ~= nil then
                        l_v10_0:Disconnect()
                        l_v10_0 = nil
                        l_v9_0:Disconnect()
                        l_v9_0 = nil
                        if v1.getHighlightColor(v8) == v5 then
                            if v4:HasTag(v3, "speedRadius") and v4:HasTag(v8, "speedRadiusBoost") then
                                v1.setHighlightColors(v8, v6)
                            else
                                v1.hideHighlight(v8)
                            end
                        end
                        v1.removeTag(v8)
                    end
                end)
            end
        end
    end)
end
return v0