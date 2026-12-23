-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

return {
    setTeamsDetector = function(v0, v1, v2) --[[ Line: 3 ]] --[[ Name: setTeamsDetector ]]
        local v3 = Color3.fromRGB(222, 222, 222)
        local function v15(v4) --[[ Line: 9 ]] --[[ Name: setTeammates ]]
            -- upvalues: v1 (copy), v0 (copy), v2 (copy), v3 (copy)
            local v5 = nil
            local v6 = nil
            for _, v8 in pairs(v1:GetTagged(v4)) do
                if v8 ~= v0 then
                    v2.setHighlightColors(v8, v3)
                    v2.showHighlight(v8, 0, nil)
                    v2.createTag(v8, Color3.fromRGB(255, 255, 255), v8.Name, false)
                end
            end
            v5 = v1:GetInstanceAddedSignal(v4):Connect(function(v9) --[[ Line: 31 ]]
                -- upvalues: v1 (ref), v2 (ref), v3 (ref), v0 (ref), v4 (copy)
                if not v1:HasTag(v9, "turret") and not v1:HasTag(v9, "sensor") then
                    v2.setHighlightColors(v9, v3)
                    v2.showHighlight(v9, 0, nil)
                    v2.createTag(v9, Color3.fromRGB(255, 255, 255), v9.Name, false)
                    return
                else
                    if v1:HasTag(v0, "exe") then
                        local l_Highlight_0 = Instance.new("Highlight")
                        local v11 = nil
                        l_Highlight_0.FillTransparency = 1
                        l_Highlight_0.OutlineTransparency = 0
                        l_Highlight_0.Parent = v9
                        do
                            local l_v11_0 = v11
                            l_v11_0 = v1:GetInstanceRemovedSignal(v4):Connect(function(v13) --[[ Line: 59 ]]
                                -- upvalues: v9 (copy), l_v11_0 (ref), l_Highlight_0 (copy)
                                if v13 == v9 then
                                    l_v11_0:Disconnect()
                                    l_v11_0 = nil
                                    l_Highlight_0:Destroy()
                                end
                            end)
                        end
                    end
                    return
                end
            end)
            v6 = v1:GetInstanceRemovedSignal(v4):Connect(function(v14) --[[ Line: 76 ]]
                -- upvalues: v0 (ref), v6 (ref), v5 (ref)
                if v14 == v0 then
                    v6:Disconnect()
                    v6 = nil
                    v5:Disconnect()
                    v5 = nil
                end
            end)
        end
        local function v19(v16) --[[ Line: 94 ]] --[[ Name: indicateTeammates ]]
            -- upvalues: v1 (copy), v0 (copy), v15 (copy)
            if v1:HasTag(v0, v16) then
                v15(v16)
                return
            else
                local v17 = nil
                v17 = v1:GetInstanceAddedSignal(v16):Connect(function(v18) --[[ Line: 107 ]]
                    -- upvalues: v0 (ref), v17 (ref), v15 (ref), v16 (copy)
                    if v18 == v0 then
                        v17:Disconnect()
                        v17 = nil
                        v15(v16)
                    end
                end)
                return
            end
        end
        v19("team1")
        v19("team2")
    end
}