-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {}
v0.setShortcuts = function(v1, v2, v3, v4, v5, v6, _, v8, v9, v10) --[[ Line: 3 ]] --[[ Name: setShortcuts ]]
    -- upvalues: v0 (copy)
    local v11 = nil
    local v12 = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    v0.setHighlightColors = function(v13, v14, v15) --[[ Line: 11 ]] --[[ Name: setHighlightColors ]]
        -- upvalues: v2 (copy), v1 (copy), v0 (ref)
        local v16 = v2:HasTag(v1, "team1") and "team1" or v2:HasTag(v1, "team2") and "team2" or nil
        local v17 = v2:HasTag(v13, "team1") and "team1" or v2:HasTag(v13, "team2") and "team2" or nil
        if v0.checkFunctionState(v16, v17, v15) == true and v13:FindFirstChildOfClass("Highlight") then
            local l_Highlight_0 = v13:FindFirstChildOfClass("Highlight")
            l_Highlight_0.OutlineColor = v14
            l_Highlight_0.FillColor = v14
        end
    end
    v0.showHighlight = function(v19, v20, v21) --[[ Line: 36 ]] --[[ Name: showHighlight ]]
        -- upvalues: v2 (copy), v1 (copy), v0 (ref), v11 (ref), v8 (copy), v12 (copy)
        local v22 = v2:HasTag(v1, "team1") and "team1" or v2:HasTag(v1, "team2") and "team2" or nil
        local v23 = v2:HasTag(v19, "team1") and "team1" or v2:HasTag(v19, "team2") and "team2" or nil
        if v0.checkFunctionState(v22, v23, v21) == true and v19:FindFirstChildOfClass("Highlight") then
            local l_Highlight_1 = v19:FindFirstChildOfClass("Highlight")
            local l_v20_0 = v20
            if v23 == v22 and v22 ~= nil then
                l_v20_0 = 1
            elseif v20 < 0.8 then
                l_v20_0 = 0.8
            end
            v11 = v8:Create(l_Highlight_1, v12, {
                OutlineTransparency = v20, 
                FillTransparency = l_v20_0
            })
            v11:Play()
        end
    end
    v0.hideHighlight = function(v26) --[[ Line: 81 ]] --[[ Name: hideHighlight ]]
        -- upvalues: v2 (copy), v1 (copy), v11 (ref)
        local v27 = v2:HasTag(v1, "team1") and "team1" or v2:HasTag(v1, "team2") and "team2" or nil
        local v28 = v2:HasTag(v26, "team1") and "team1" or v2:HasTag(v26, "team2") and "team2" or nil
        if v26:FindFirstChildOfClass("Highlight") then
            if v11 ~= nil then
                v11:Cancel()
                v11 = nil
            end
            local l_Highlight_2 = v26:FindFirstChildOfClass("Highlight")
            if v27 == v28 and v27 ~= nil then
                l_Highlight_2.OutlineColor = Color3.fromRGB(222, 222, 222)
                l_Highlight_2.FillTransparency = 1
                return
            else
                l_Highlight_2.OutlineTransparency = 0.999
                l_Highlight_2.FillTransparency = 0.999
            end
        end
    end
    v0.getHighlightColor = function(v30) --[[ Line: 121 ]] --[[ Name: getHighlightColor ]]
        local v31 = nil
        if v30:FindFirstChildOfClass("Highlight") then
            v31 = v30:FindFirstChildOfClass("Highlight").OutlineColor
        end
        return v31
    end
    v0.createHighlight = function(v32) --[[ Line: 141 ]] --[[ Name: createHighlight ]]
        -- upvalues: v4 (copy)
        if v32:FindFirstChildOfClass("Highlight") == nil then
            v4:Clone().Parent = v32
        end
    end
    v0.createDirectionalIndicator = function(v33, v34, v35, v36) --[[ Line: 155 ]] --[[ Name: createDirectionalIndicator ]]
        -- upvalues: v2 (copy), v1 (copy), v0 (ref), v10 (copy), v9 (copy)
        local v37 = v2:HasTag(v1, "team1") and "team1" or v2:HasTag(v1, "team2") and "team2" or nil
        local v38 = v2:HasTag(v33, "team1") and "team1" or v2:HasTag(v33, "team2") and "team2" or nil
        if v0.checkFunctionState(v37, v38, v36) == true and v10:FindFirstChild(v33.Name) == nil then
            local v39 = v9:Clone()
            local l_arrow_0 = v39.radar.arrow
            v39.Name = v33.Name
            v39.Visible = false
            v39.Parent = v10
            l_arrow_0.TextColor3 = v34
            l_arrow_0.TextStrokeColor3 = v35 or Color3.fromRGB(0, 0, 0)
        end
    end
    v0.changeDirectionalIndicatorColor = function(v41, v42) --[[ Line: 191 ]] --[[ Name: changeDirectionalIndicatorColor ]]
        -- upvalues: v10 (copy)
        if v10:FindFirstChild(v41.Name) then
            v10[v41.Name].radar.arrow.TextColor3 = v42
        end
    end
    v0.getDirectionalIndicatorColor = function(v43) --[[ Line: 209 ]] --[[ Name: getDirectionalIndicatorColor ]]
        -- upvalues: v10 (copy)
        local v44 = nil
        if v10:FindFirstChild(v43.Name) then
            v44 = v10[v43.Name].radar.arrow.TextColor3
        end
        return v44
    end
    v0.removeSpecificDirectionalIndicator = function(v45) --[[ Line: 233 ]] --[[ Name: removeSpecificDirectionalIndicator ]]
        -- upvalues: v10 (copy)
        if v10:FindFirstChild(v45.Name) then
            v10[v45.Name]:Destroy()
        end
    end
    v0.removeAllDirectionalIndicators = function() --[[ Line: 244 ]] --[[ Name: removeAllDirectionalIndicators ]]
        -- upvalues: v10 (copy)
        for _, v47 in pairs(v10:GetChildren()) do
            v47:Destroy()
        end
    end
    v0.createTag = function(v48, v49, v50, v51) --[[ Line: 255 ]] --[[ Name: createTag ]]
        -- upvalues: v2 (copy), v1 (copy), v0 (ref), v5 (copy), v3 (copy)
        local v52 = v2:HasTag(v1, "team1") and "team1" or v2:HasTag(v1, "team2") and "team2" or nil
        local v53 = v2:HasTag(v48, "team1") and "team1" or v2:HasTag(v48, "team2") and "team2" or nil
        if v0.checkFunctionState(v52, v53, v51) == true and v48:FindFirstChild("tag") == nil then
            local v54 = v5:Clone()
            local l_username_0 = v54:WaitForChild("username")
            local l_Name_0 = v48.Name
            local l_v3_FirstChild_0 = v3:FindFirstChild(v48.Name)
            if l_v3_FirstChild_0 ~= nil then
                local l_adminSettings_0 = l_v3_FirstChild_0:FindFirstChild("adminSettings")
                if l_adminSettings_0 ~= nil then
                    local l_fakeUsername_0 = l_adminSettings_0:WaitForChild("fakeUsername")
                    if l_fakeUsername_0.Value ~= "" then
                        l_Name_0 = l_fakeUsername_0.Value
                    end
                end
            end
            l_username_0.TextColor3 = v49
            l_username_0.Text = v50 or l_Name_0
            v54.Parent = v48
        end
    end
    v0.changeTag = function(v60, v61, v62) --[[ Line: 313 ]] --[[ Name: changeTag ]]
        if v60:FindFirstChild("tag") then
            local l_username_1 = v60.tag:WaitForChild("username")
            l_username_1.TextColor3 = v61 or l_username_1.TextColor3
            l_username_1.Text = v62 or l_username_1.Text
        end
    end
    v0.removeTag = function(v64) --[[ Line: 331 ]] --[[ Name: removeTag ]]
        -- upvalues: v2 (copy), v1 (copy)
        local v65 = v2:HasTag(v1, "team1") and "team1" or v2:HasTag(v1, "team2") and "team2" or nil
        local v66 = v2:HasTag(v64, "team1") and "team1" or v2:HasTag(v64, "team2") and "team2" or nil
        if v64:FindFirstChild("tag") then
            local l_tag_0 = v64.tag
            local l_username_2 = l_tag_0.username
            if v65 == v66 and v65 ~= nil then
                l_username_2.Text = v64.Name
                l_username_2.TextColor3 = Color3.fromRGB(255, 255, 255)
                return
            else
                l_tag_0:Destroy()
            end
        end
    end
    v0.createArrowTag = function(v69, v70, v71) --[[ Line: 363 ]] --[[ Name: createArrowTag ]]
        -- upvalues: v2 (copy), v1 (copy), v0 (ref), v6 (copy)
        local v72 = v2:HasTag(v1, "team1") and "team1" or v2:HasTag(v1, "team2") and "team2" or nil
        local v73 = v2:HasTag(v69, "team1") and "team1" or v2:HasTag(v69, "team2") and "team2" or nil
        if v0.checkFunctionState(v72, v73, v71) == true and v69:FindFirstChild("arrow") == nil then
            local v74 = v6:Clone()
            v74:WaitForChild("arrow").ImageColor3 = v70
            v74.Parent = v69
        end
    end
    v0.removeArrowTag = function(v75) --[[ Line: 391 ]] --[[ Name: removeArrowTag ]]
        if v75:FindFirstChild("arrow") then
            v75.arrow:Destroy()
        end
    end
    v0.checkFunctionState = function(v76, v77, v78) --[[ Line: 402 ]] --[[ Name: checkFunctionState ]]
        local v79 = false
        if v76 == v77 and v78 == false then
            return true
        elseif v76 == nil or v77 == nil then
            return true
        elseif v76 ~= v77 and v78 == true then
            return true
        else
            if v78 == nil then
                v79 = true
            end
            return v79
        end
    end
end
return v0