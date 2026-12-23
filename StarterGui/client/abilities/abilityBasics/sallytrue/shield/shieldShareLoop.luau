-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setShieldShareLoop = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12) --[[ Line: 3 ]] --[[ Name: setShieldShareLoop ]]
    -- upvalues: v0 (copy)
    local v13 = nil
    local v14 = false
    local v15 = nil
    local v16 = nil
    v0.requestClosestTarget = function() --[[ Line: 21 ]] --[[ Name: requestClosestTarget ]]
        -- upvalues: v13 (ref)
        return v13
    end
    v15 = v6.Stepped:Connect(function() --[[ Line: 27 ]]
        -- upvalues: v14 (ref), v5 (copy), v2 (copy), v9 (copy), v7 (copy), v13 (ref), v11 (copy), v8 (copy), v1 (copy), v4 (copy), v10 (copy), v12 (copy), v6 (copy)
        if v14 == false and v5:HasTag(v2, "alive") and v9:FindFirstChild("sallyShieldShareCooldown") == nil and v7:FindFirstChild("grabbed") == nil and v13 == nil and v11:GetAttribute("enabled") == true and not v5:HasTag(v2, "stunned") then
            v14 = true
            local v17 = 80
            local v18 = v5:HasTag(v2, "team1") and "team1" or v5:HasTag(v2, "team2") and "team2" or nil
            for _, v20 in pairs(v5:GetTagged("alive")) do
                if v20 ~= v2 and v20:FindFirstChild("HumanoidRootPart") and v8:FindFirstChild(v20.Name) then
                    local v21 = v8[v20.Name]
                    local l_HumanoidRootPart_0 = v20.HumanoidRootPart
                    local _, v24 = v1:WorldToScreenPoint(l_HumanoidRootPart_0.Position)
                    local v25 = v5:HasTag(v20, "team1") and "team1" or v5:HasTag(v20, "team2") and "team2" or nil
                    local l_Magnitude_0 = (v4.Position - l_HumanoidRootPart_0.Position).Magnitude
                    if v24 == true and l_Magnitude_0 < v17 and v5:HasTag(v20, "alive") and (v18 == v25 or v25 == nil) and v21:FindFirstChild("shieldHealth") == nil then
                        if v20 ~= v13 then
                            v13 = v20
                        end
                        v17 = (v4.Position - l_HumanoidRootPart_0.Position).Magnitude
                    end
                end
            end
            if v13 ~= nil then
                if v13:FindFirstChild("shieldTag") == nil then
                    v10.shieldTag:Clone().Parent = v13
                end
                local l_HumanoidRootPart_1 = v13.HumanoidRootPart
                local v28 = v8[v13.Name]
                local v29 = false
                local v30 = false
                local l_v17_0 = v17
                local v32 = nil
                local v33 = nil
                local v34 = nil
                local v35 = nil
                local v36 = nil
                local v37 = nil
                do
                    local l_v29_0, l_v30_0, l_l_v17_0_0, l_v32_0, l_v33_0, l_v34_0, l_v35_0, l_v36_0, l_v37_0 = v29, v30, l_v17_0, v32, v33, v34, v35, v36, v37
                    local function v47() --[[ Line: 132 ]]
                        -- upvalues: v12 (ref), l_v32_0 (ref), l_v33_0 (ref), l_v34_0 (ref), l_v37_0 (ref), l_v36_0 (ref), l_v35_0 (ref), v13 (ref)
                        v12.disconnectStuff({
                            l_v32_0,
                            l_v33_0,
                            l_v34_0,
                            l_v37_0,
                            l_v36_0,
                            l_v35_0
                        })
                        if v13:FindFirstChild("shieldTag") then
                            v13.shieldTag:Destroy()
                        end
                        v13 = nil
                    end
                    l_v32_0 = v7.ChildAdded:Connect(function(v48) --[[ Line: 148 ]]
                        -- upvalues: l_v29_0 (ref), v47 (ref)
                        if v48.Name == "grabbed" and l_v29_0 == false then
                            v47()
                            v47 = nil
                        end
                    end)
                    l_v33_0 = v5:GetInstanceAddedSignal("stunned"):Connect(function(v49) --[[ Line: 159 ]]
                        -- upvalues: v2 (ref), l_v29_0 (ref), v47 (ref)
                        if v49 == v2 and l_v29_0 == false then
                            v47()
                            v47 = nil
                        end
                    end)
                    l_v34_0 = v11:GetAttributeChangedSignal("enabled"):Connect(function() --[[ Line: 170 ]]
                        -- upvalues: v11 (ref), l_v29_0 (ref), v47 (ref)
                        if v11:GetAttribute("enabled") == false and l_v29_0 == false then
                            v47()
                            v47 = nil
                        end
                    end)
                    l_v35_0 = v28.ChildAdded:Connect(function(v50) --[[ Line: 181 ]]
                        -- upvalues: l_v29_0 (ref), v12 (ref), v47 (ref)
                        if v50.Name == "shieldHealth" then
                            l_v29_0 = true
                            local v51 = nil
                            do
                                local l_v51_0 = v51
                                l_v51_0 = v50.Destroying:Connect(function() --[[ Line: 192 ]]
                                    -- upvalues: v12 (ref), l_v51_0 (ref), l_v29_0 (ref), v47 (ref)
                                    v12.disconnectStuff({
                                        l_v51_0
                                    })
                                    l_v29_0 = false
                                    if v47 ~= nil then
                                        v47()
                                        v47 = nil
                                    end
                                end)
                            end
                        end
                    end)
                    l_v36_0 = v5:GetInstanceRemovedSignal("alive"):Connect(function(v53) --[[ Line: 212 ]]
                        -- upvalues: v13 (ref), v2 (ref), l_v29_0 (ref), v47 (ref)
                        if (v53 == v13 or v53 == v2) and (v53 == v2 and l_v29_0 == false or v53 == v13) then
                            v47()
                            v47 = nil
                        end
                    end)
                    l_v37_0 = v6.Stepped:Connect(function() --[[ Line: 228 ]]
                        -- upvalues: l_v30_0 (ref), l_v29_0 (ref), l_l_v17_0_0 (ref), v4 (ref), l_HumanoidRootPart_1 (copy), v1 (ref), v9 (ref), v47 (ref), v5 (ref), v2 (ref), v13 (ref), v8 (ref), v18 (copy)
                        if l_v30_0 == false and l_v29_0 == false then
                            l_v30_0 = true
                            l_l_v17_0_0 = (v4.Position - l_HumanoidRootPart_1.Position).Magnitude
                            local _, v55 = v1:WorldToScreenPoint(l_HumanoidRootPart_1.Position)
                            if l_l_v17_0_0 > 80 or v55 == false or v9:FindFirstChild("sallyShieldShareCooldown") then
                                v47()
                                v47 = nil
                            else
                                for _, v57 in pairs(v5:GetTagged("alive")) do
                                    if v57 ~= v2 and v57 ~= v13 and v57:FindFirstChild("HumanoidRootPart") then
                                        local v58 = v8[v57.Name]
                                        local l_HumanoidRootPart_2 = v57.HumanoidRootPart
                                        local _, v61 = v1:WorldToScreenPoint(l_HumanoidRootPart_2.Position)
                                        local v62 = v5:HasTag(v57, "team1") and "team1" or v5:HasTag(v57, "team2") and "team2" or nil
                                        local l_Magnitude_1 = (v4.Position - l_HumanoidRootPart_2.Position).Magnitude
                                        if v61 == true and l_Magnitude_1 < l_l_v17_0_0 and (v18 == v62 or v62 == nil) and v58:FindFirstChild("shieldHealth") == nil and v47 ~= nil then
                                            v47()
                                            v47 = nil
                                        end
                                    end
                                end
                            end
                            task.wait(0.1)
                            l_v30_0 = false
                        end
                    end)
                end
            end
            task.wait(0.1)
            v14 = false
        end
    end)
    v16 = v3.Died:Connect(function() --[[ Line: 309 ]]
        -- upvalues: v12 (copy), v15 (ref), v5 (copy)
        v12.disconnectStuff({
            v15
        })
        for _, v65 in pairs(v5:GetTagged("alive")) do
            if v65:FindFirstChild("shieldTag") then
                v65.shieldTag:Destroy()
            end
        end
    end)
end
return v0