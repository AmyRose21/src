-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setAbilityDetector = function(v1, v2, v3, v4, v5) --[[ Line: 3 ]] --[[ Name: setAbilityDetector ]]
    -- upvalues: v0 (copy)
    local v6 = "shield"
    local v7 = Color3.fromRGB(0, 250, 0)
    local v8 = Color3.fromRGB(255, 255, 127)
    local v9 = Color3.fromRGB(0, 255, 179)
    local v10 = Color3.fromRGB(0, 85, 255)
    local v11 = Color3.fromRGB(255, 66, 3)
    local v12 = nil
    local v13 = nil
    v0.requestSpeedRadiusBoostColor = function() --[[ Line: 26 ]] --[[ Name: requestSpeedRadiusBoostColor ]]
        -- upvalues: v8 (copy)
        return v8
    end
    v0.updateCurrentShieldType = function(v14) --[[ Line: 33 ]] --[[ Name: updateCurrentShieldType ]]
        -- upvalues: v6 (ref), v2 (copy), v5 (copy), v1 (copy), v0 (ref)
        v6 = v14
        for _, v16 in pairs(v2:GetTagged("alive")) do
            if v16:FindFirstChild("shieldTag") then
                local l_shieldTag_0 = v16.shieldTag
                if v5:FindFirstChild(v16.Name):FindFirstChild("shieldHealth") == nil then
                    v1.setHighlightColors(v16, v0.getShieldColor(v16))
                    l_shieldTag_0.icon.ImageColor3 = v0.getShieldColor(v16)
                end
            end
        end
    end
    v0.getShieldColor = function(_) --[[ Line: 63 ]] --[[ Name: getShieldColor ]]
        -- upvalues: v9 (copy), v6 (ref), v10 (copy), v11 (copy)
        local l_v9_0 = v9
        if v6 == "waterShield" then
            return v10
        else
            if v6 == "fireShield" then
                l_v9_0 = v11
            end
            return l_v9_0
        end
    end
    local function v46(v20) --[[ Line: 84 ]] --[[ Name: setAbilityOutlines ]]
        -- upvalues: v1 (copy), v2 (copy), v3 (copy), v7 (copy), v0 (ref), v9 (copy), v10 (copy), v11 (copy), v4 (copy)
        local v21 = nil
        local v22 = nil
        local v23 = nil
        v21 = v20.ChildAdded:Connect(function(v24) --[[ Line: 94 ]]
            -- upvalues: v1 (ref), v20 (copy), v2 (ref), v3 (ref), v7 (ref), v0 (ref), v9 (ref), v10 (ref), v11 (ref)
            if v24.Name == "shieldTag" or v24.Name == "healTag" then
                local v25 = nil
                local v26 = nil
                local v27 = nil
                v1.removeTag(v20)
                v1.showHighlight(v20, 0)
                if v2:HasTag(v3, "beingHealed") and v2:HasTag(v20, "healing") then
                    v1.setHighlightColors(v20, v7)
                    if v24.Name == "shieldTag" then
                        v24.StudsOffset = Vector3.new(0, 13, 0, 0)
                        v24.icon.ImageColor3 = v7
                    end
                elseif v24.Name == "shieldTag" then
                    v1.setHighlightColors(v20, v0.getShieldColor(v20))
                    v24.icon.ImageColor3 = v0.getShieldColor(v20)
                elseif v24.Name == "healTag" then
                    v1.setHighlightColors(v20, v7)
                end
                v25 = v2:GetInstanceAddedSignal("beingHealed"):Connect(function(v28) --[[ Line: 144 ]]
                    -- upvalues: v3 (ref), v2 (ref), v20 (ref), v1 (ref), v7 (ref), v24 (copy)
                    if v28 == v3 and v2:HasTag(v3, "beingHealed") and v2:HasTag(v20, "healing") then
                        v1.setHighlightColors(v20, v7)
                        if v24.Name == "shieldTag" then
                            v24.StudsOffset = Vector3.new(0, 13, 0, 0)
                            v24.icon.ImageColor3 = v7
                        end
                    end
                end)
                v26 = v2:GetInstanceRemovedSignal("beingHealed"):Connect(function(v29) --[[ Line: 166 ]]
                    -- upvalues: v3 (ref), v24 (copy), v1 (ref), v20 (ref), v0 (ref), v7 (ref)
                    if v29 == v3 then
                        if v24.Name == "shieldTag" then
                            v1.setHighlightColors(v20, v0.getShieldColor(v20))
                            v24.icon.ImageColor3 = v0.getShieldColor(v20)
                            v24.StudsOffset = Vector3.new(0, 8, 0, 0)
                            return
                        elseif v24.Name == "healTag" then
                            v1.setHighlightColors(v20, v7)
                            v24.icon.ImageColor3 = v7
                        end
                    end
                end)
                do
                    local l_v25_0, l_v26_0, l_v27_0 = v25, v26, v27
                    l_v27_0 = v24.Destroying:Connect(function() --[[ Line: 194 ]]
                        -- upvalues: l_v27_0 (ref), l_v25_0 (ref), l_v26_0 (ref), v1 (ref), v20 (ref), v7 (ref), v9 (ref), v10 (ref), v11 (ref), v2 (ref), v3 (ref)
                        l_v27_0:Disconnect()
                        l_v27_0 = nil
                        l_v25_0:Disconnect()
                        l_v25_0 = nil
                        l_v26_0:Disconnect()
                        l_v26_0 = nil
                        local v33 = v1.getHighlightColor(v20)
                        local v34 = false
                        for _, v36 in pairs({
                            v7, 
                            v9, 
                            v10, 
                            v11
                        }) do
                            if v33 == v36 then
                                v34 = true
                            end
                        end
                        if v34 == true then
                            if v2:HasTag(v3, "beingHealed") and v2:HasTag(v20, "healing") then
                                v1.createTag(v20, v7, "")
                                return
                            else
                                v1.hideHighlight(v20)
                            end
                        end
                    end)
                end
            end
        end)
        v22 = v2:GetInstanceAddedSignal("beingHealed"):Connect(function(_) --[[ Line: 251 ]]
            -- upvalues: v2 (ref), v3 (ref), v4 (ref), v1 (ref), v7 (ref)
            if v2:HasTag(v3, "alive") then
                for _, v39 in pairs(v2:GetTagged("healing")) do
                    if v39 ~= v3 then
                        v4:WaitForChild("creamTag"):Clone().Parent = v39
                        v1.setHighlightColors(v39, v7)
                        v1.showHighlight(v39, 0, false)
                        v1.createDirectionalIndicator(v39, Color3.fromRGB(0, 255, 0), nil, false)
                        local v40 = nil
                        do
                            local l_v40_0 = v40
                            l_v40_0 = v2:GetInstanceRemovedSignal("healing"):Connect(function(v42) --[[ Line: 280 ]]
                                -- upvalues: v39 (copy), l_v40_0 (ref), v1 (ref), v7 (ref)
                                if v42 == v39 then
                                    l_v40_0:Disconnect()
                                    l_v40_0 = nil
                                    local v43 = v1.getHighlightColor(v39)
                                    v1.removeSpecificDirectionalIndicator(v39)
                                    if v39:FindFirstChild("creamTag") then
                                        v39.creamTag:Destroy()
                                    end
                                    if v43 == v7 and v39:FindFirstChild("shieldTag") == nil and v39:FindFirstChild("healTag") == nil then
                                        v1.hideHighlight(v39)
                                    end
                                end
                            end)
                        end
                    end
                end
            end
        end)
        v23 = v2:GetInstanceRemovedSignal("alive"):Connect(function(v44) --[[ Line: 321 ]]
            -- upvalues: v20 (copy), v1 (ref), v7 (ref), v9 (ref), v23 (ref), v21 (ref), v22 (ref)
            if v44 == v20 then
                local v45 = v1.getHighlightColor(v20)
                if v45 == v7 or v45 == v9 then
                    v1.hideHighlight(v20)
                end
                v23:Disconnect()
                v23 = nil
                v21:Disconnect()
                v21 = nil
                v22:Disconnect()
                v22 = nil
            end
        end)
    end
    local _ = function() --[[ Line: 357 ]] --[[ Name: setSpeedRadiusOutlines ]]
        -- upvalues: v12 (ref), v2 (copy), v3 (copy), v1 (copy), v8 (copy)
        v12 = v2:GetInstanceAddedSignal("speedRadius"):Connect(function(v47) --[[ Line: 360 ]]
            -- upvalues: v3 (ref), v2 (ref), v1 (ref), v8 (ref)
            if v47 == v3 then
                local v48 = nil
                local v49 = nil
                for _, v51 in pairs(v2:GetTagged("speedRadiusBoost")) do
                    v1.showHighlight(v51, 0)
                    v1.setHighlightColors(v51, v8)
                    v1.changeTag(v51, v8, nil)
                    local v52 = nil
                    do
                        local l_v52_0 = v52
                        l_v52_0 = v2:GetInstanceRemovedSignal("speedRadiusBoost"):Connect(function(v54) --[[ Line: 384 ]]
                            -- upvalues: v51 (copy), v1 (ref), v8 (ref), l_v52_0 (ref)
                            if v51 == v54 then
                                if v1.getHighlightColor(v54) == v8 then
                                    v1.hideHighlight(v51)
                                    v1.removeTag(v51)
                                end
                                l_v52_0:Disconnect()
                                l_v52_0 = nil
                            end
                        end)
                    end
                end
                v48 = v2:GetInstanceAddedSignal("speedRadiusBoost"):Connect(function(v55) --[[ Line: 410 ]]
                    -- upvalues: v1 (ref), v8 (ref), v2 (ref)
                    v1.showHighlight(v55, 0)
                    v1.setHighlightColors(v55, v8)
                    v1.changeTag(v55, v8, nil)
                    local v56 = nil
                    v56 = v2:GetInstanceRemovedSignal("speedRadiusBoost"):Connect(function(v57) --[[ Line: 424 ]]
                        -- upvalues: v55 (copy), v1 (ref), v8 (ref), v56 (ref)
                        if v55 == v57 then
                            if v1.getHighlightColor(v55) == v8 then
                                v1.hideHighlight(v55)
                                v1.removeTag(v55)
                            end
                            v56:Disconnect()
                            v56 = nil
                        end
                    end)
                end)
                do
                    local l_v48_0, l_v49_0 = v48, v49
                    l_v49_0 = v2:GetInstanceRemovedSignal("speedRadius"):Connect(function(v60) --[[ Line: 450 ]]
                        -- upvalues: v3 (ref), l_v49_0 (ref), l_v48_0 (ref)
                        if v60 == v3 then
                            l_v49_0:Disconnect()
                            l_v49_0 = nil
                            l_v48_0:Disconnect()
                            l_v48_0 = nil
                        end
                    end)
                end
            end
        end)
    end
    v13 = v2:GetInstanceAddedSignal("alive"):Connect(function(v62) --[[ Line: 473 ]]
        -- upvalues: v46 (copy)
        v46(v62)
    end)
    for _, v64 in pairs(v2:GetTagged("alive")) do
        v46(v64)
    end
    v12 = v2:GetInstanceAddedSignal("speedRadius"):Connect(function(v65) --[[ Line: 360 ]]
        -- upvalues: v3 (copy), v2 (copy), v1 (copy), v8 (copy)
        if v65 == v3 then
            local v66 = nil
            local v67 = nil
            for _, v69 in pairs(v2:GetTagged("speedRadiusBoost")) do
                v1.showHighlight(v69, 0)
                v1.setHighlightColors(v69, v8)
                v1.changeTag(v69, v8, nil)
                local v70 = nil
                do
                    local l_v70_0 = v70
                    l_v70_0 = v2:GetInstanceRemovedSignal("speedRadiusBoost"):Connect(function(v72) --[[ Line: 384 ]]
                        -- upvalues: v69 (copy), v1 (ref), v8 (ref), l_v70_0 (ref)
                        if v69 == v72 then
                            if v1.getHighlightColor(v72) == v8 then
                                v1.hideHighlight(v69)
                                v1.removeTag(v69)
                            end
                            l_v70_0:Disconnect()
                            l_v70_0 = nil
                        end
                    end)
                end
            end
            v66 = v2:GetInstanceAddedSignal("speedRadiusBoost"):Connect(function(v73) --[[ Line: 410 ]]
                -- upvalues: v1 (ref), v8 (ref), v2 (ref)
                v1.showHighlight(v73, 0)
                v1.setHighlightColors(v73, v8)
                v1.changeTag(v73, v8, nil)
                local v74 = nil
                v74 = v2:GetInstanceRemovedSignal("speedRadiusBoost"):Connect(function(v75) --[[ Line: 424 ]]
                    -- upvalues: v73 (copy), v1 (ref), v8 (ref), v74 (ref)
                    if v73 == v75 then
                        if v1.getHighlightColor(v73) == v8 then
                            v1.hideHighlight(v73)
                            v1.removeTag(v73)
                        end
                        v74:Disconnect()
                        v74 = nil
                    end
                end)
            end)

            do
                local l_v66_0, l_v67_0 = v66, v67
                l_v67_0 = v2:GetInstanceRemovedSignal("speedRadius"):Connect(function(v78) --[[ Line: 450 ]]
                    -- upvalues: v3 (ref), l_v67_0 (ref), l_v66_0 (ref)
                    if v78 == v3 then
                        -- FIX: Limpiar visuales de aliados restantes manualmente antes de desconectar
                        for _, ally in pairs(v2:GetTagged("speedRadiusBoost")) do
                            if v1.getHighlightColor(ally) == v8 then
                                v1.hideHighlight(ally)
                                v1.removeTag(ally)
                            end
                        end
                        
                        l_v67_0:Disconnect()
                        l_v67_0 = nil
                        l_v66_0:Disconnect()
                        l_v66_0 = nil
                    end
                end)
            end
        end
    end)
end
return v0