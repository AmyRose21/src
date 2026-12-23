-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setHealLoop = function(v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12) --[[ Line: 3 ]] --[[ Name: setHealLoop ]]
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
        if v14 == false and v5:HasTag(v2, "alive") and v9:FindFirstChild("creamOverhealCooldown") == nil and v7:FindFirstChild("grabbed") == nil and v13 == nil and v11:GetAttribute("enabled") == true and not v5:HasTag(v2, "stunned") then
            v14 = true
            local v17 = 50
            local v18 = v5:HasTag(v2, "team1") and "team1" or v5:HasTag(v2, "team2") and "team2" or nil
            for _, v20 in pairs(v5:GetTagged("alive")) do
                if v20 ~= v2 and v20:FindFirstChild("HumanoidRootPart") and v8:FindFirstChild(v20.Name) then
                    local l_health_0 = v8[v20.Name].health
                    local l_HumanoidRootPart_0 = v20.HumanoidRootPart
                    local _, v24 = v1:WorldToScreenPoint(l_HumanoidRootPart_0.Position)
                    local v25 = v5:HasTag(v20, "team1") and "team1" or v5:HasTag(v20, "team2") and "team2" or nil
                    local l_Magnitude_0 = (v4.Position - l_HumanoidRootPart_0.Position).Magnitude
                    local currentTemp = l_health_0:GetAttribute("temporalHealth") or 0
                    local needsShield = currentTemp < 50 -- Cap de escudo preventivo
                    local needsHealth = l_health_0.Value < l_health_0:GetAttribute("maxHealth")

                    if v24 == true and l_Magnitude_0 < v17 and (v18 == v25 or v25 == nil) and (needsHealth or needsShield) then
                        if v20 ~= v13 then
                            v13 = v20
                        end
                        v17 = (v4.Position - l_HumanoidRootPart_0.Position).Magnitude
                    end
                end
            end
            if v13 ~= nil then
                if v13:FindFirstChild("healTag") == nil then
                    v10.healTag:Clone().Parent = v13
                end
                local l_HumanoidRootPart_1 = v13.HumanoidRootPart
                local _ = v8[v13.Name]
                local v29 = false
                local l_v17_0 = v17
                local v31 = nil
                local v32 = nil
                local v33 = nil
                local v34 = nil
                local v35 = nil
                do
                    local l_v29_0, l_l_v17_0_0, l_v31_0, l_v32_0, l_v33_0, l_v34_0, l_v35_0 = v29, l_v17_0, v31, v32, v33, v34, v35
                    local function v43() --[[ Line: 130 ]]
                        -- upvalues: v12 (ref), l_v31_0 (ref), l_v32_0 (ref), l_v33_0 (ref), l_v35_0 (ref), l_v34_0 (ref), v13 (ref)
                        v12.disconnectStuff({
                            l_v31_0, 
                            l_v32_0, 
                            l_v33_0, 
                            l_v35_0, 
                            l_v34_0
                        })
                        if v13:FindFirstChild("healTag") then
                            v13.healTag:Destroy()
                        end
                        v13 = nil
                    end
                    l_v31_0 = v5:GetInstanceAddedSignal("stunned"):Connect(function(v44) --[[ Line: 146 ]]
                        -- upvalues: v2 (ref), v43 (ref)
                        if v44 == v2 then
                            v43()
                            v43 = nil
                        end
                    end)
                    l_v32_0 = v7.ChildAdded:Connect(function(v45) --[[ Line: 157 ]]
                        -- upvalues: v43 (ref)
                        if v45.Name == "grabbed" then
                            v43()
                            v43 = nil
                        end
                    end)
                    l_v33_0 = v11:GetAttributeChangedSignal("enabled"):Connect(function() --[[ Line: 168 ]]
                        -- upvalues: v11 (ref), v43 (ref)
                        if v11:GetAttribute("enabled") == false then
                            v43()
                            v43 = nil
                        end
                    end)
                    l_v34_0 = v5:GetInstanceRemovedSignal("alive"):Connect(function(v46) --[[ Line: 179 ]]
                        -- upvalues: v13 (ref), v2 (ref), v43 (ref)
                        if v46 == v13 or v46 == v2 then
                            v43()
                            v43 = nil
                        end
                    end)
                    l_v35_0 = v6.Stepped:Connect(function() --[[ Line: 191 ]]
                        -- upvalues: l_v29_0 (ref), v11 (ref), l_l_v17_0_0 (ref), v4 (ref), l_HumanoidRootPart_1 (copy), v1 (ref), v9 (ref), v43 (ref), v5 (ref), v2 (ref), v13 (ref), v8 (ref)
                        if l_v29_0 == false and v11:GetAttribute("active") == false then
                            l_v29_0 = true
                            l_l_v17_0_0 = (v4.Position - l_HumanoidRootPart_1.Position).Magnitude
                            local _, v48 = v1:WorldToScreenPoint(l_HumanoidRootPart_1.Position)
                            if l_l_v17_0_0 > 50 or v48 == false or v9:FindFirstChild("creamOverhealCooldown") then
                                v43()
                                v43 = nil
                            else
                                local v49 = v5:HasTag(v2, "team1") and "team1" or v5:HasTag(v2, "team2") and "team2" or nil
                                for _, v51 in pairs(v5:GetTagged("alive")) do
                                    if v51 ~= v2 and v51 ~= v13 and v51:FindFirstChild("HumanoidRootPart") and v8:FindFirstChild(v51.Name) then
                                        local l_health_1 = v8[v51.Name].health
                                        local l_HumanoidRootPart_2 = v51.HumanoidRootPart
                                        local _, v55 = v1:WorldToScreenPoint(l_HumanoidRootPart_2.Position)
                                        local v56 = v5:HasTag(v51, "team1") and "team1" or v5:HasTag(v51, "team2") and "team2" or nil
                                        local l_Magnitude_1 = (v4.Position - l_HumanoidRootPart_2.Position).Magnitude
                                        if v55 == true and l_Magnitude_1 < l_l_v17_0_0 and (v49 == v56 or v56 == nil) and l_health_1.Value <= l_health_1:GetAttribute("maxHealth") - 15 and v43 ~= nil then
                                            v43()
                                            v43 = nil
                                        end
                                    end
                                end
                            end
                            task.wait(0.1)
                            l_v29_0 = false
                        end
                    end)
                end
            end
            task.wait(0.2)
            v14 = false
        end
    end)
    v16 = v3.Died:Connect(function() --[[ Line: 282 ]]
        -- upvalues: v12 (copy), v15 (ref), v5 (copy)
        v12.disconnectStuff({
            v15
        })
        for _, v59 in pairs(v5:GetTagged("alive")) do
            if v59:FindFirstChild("healTag") then
                v59.healTag:Destroy()
            end
        end
    end)
end
return v0